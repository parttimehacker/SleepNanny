import Foundation
import SwiftData

enum LifecycleError: LocalizedError {
    case saveFailed

    var errorDescription: String? {
        "SleepNanny could not save the event. Check storage access after unlocking."
    }
}

// One bounded snapshot preserves receipt order even if the device clock changes.
@Model
private final class LifecycleSnapshot {
    var versionOne: Data

    init(versionOne: Data) {
        self.versionOne = versionOne
    }
}

// The app and its intent share one process. Serialize read-modify-save without suspension.
@MainActor
final class LifecycleStore {
    static let shared = LifecycleStore(configuration: ModelConfiguration(cloudKitDatabase: .none))

    // A separate file keeps the lifecycle schema and its 100 receipts untouched.
    static let charger = LifecycleStore(configuration: ModelConfiguration("Charger", cloudKitDatabase: .none))

    private let configuration: ModelConfiguration
    private var container: ModelContainer?

    init(configuration: ModelConfiguration) {
        self.configuration = configuration
    }

    private func context() throws -> ModelContext {
        if let container { return ModelContext(container) }
        let opened = try ModelContainer(for: LifecycleSnapshot.self, configurations: configuration)
        container = opened
        return ModelContext(opened)
    }

    private func read(in context: ModelContext) throws -> (LifecycleSnapshot?, EventLog) {
        guard let snapshot = try context.fetch(FetchDescriptor<LifecycleSnapshot>()).first else {
            return (nil, EventLog())
        }
        return (snapshot, try JSONDecoder().decode(EventLog.self, from: snapshot.versionOne))
    }

    func events() throws -> [DiagnosticEvent] {
        try read(in: context()).1.events
    }

    @discardableResult
    func record(_ choice: SleepLifecycleChoice, clock: some EventClock, power: PowerReading? = nil) throws -> DiagnosticEvent {
        try save(choice.kind, receipt: ReceiptClock(now: clock.now), power: power)
    }

    @discardableResult
    func recordCharger(_ choice: ChargerChoice, receipt: ReceiptClock, power: PowerReading?) throws -> DiagnosticEvent {
        try save(choice == .connected ? .connected : .disconnected, receipt: receipt, power: power)
    }

    private func save(_ kind: DiagnosticEvent.Kind, receipt: ReceiptClock, power: PowerReading?) throws -> DiagnosticEvent {
        let context = try context()
        var (snapshot, log) = try read(in: context)
        log.record(kind, source: .appIntent, clock: receipt, power: power, zone: TimeZone.current.identifier)
        guard let receiptEvent = log.events.last else { throw LifecycleError.saveFailed }
        let data = try JSONEncoder().encode(log)
        if let snapshot {
            snapshot.versionOne = data
        } else {
            context.insert(LifecycleSnapshot(versionOne: data))
        }
        try context.save()
        return receiptEvent
    }
}

// Separate versioned snapshot. Neither of the two receipt stores is migrated.
// Receipt commits come first. An interrupted projection resumes from the same IDs.
struct SessionCheckpoint: Codable {
    var version = 1
    var engine = SessionEngine()
    private var lifecycleID: UUID?
    private var chargerID: UUID?

    private func suffix(_ events: [DiagnosticEvent], after id: UUID?) -> (ArraySlice<DiagnosticEvent>, Bool) {
        if let id, let index = events.lastIndex(where: { $0.id == id }) {
            return (events.suffix(from: index + 1), false)
        }
        return (events[...], id != nil || events.count == 100)
    }

    mutating func ingest(lifecycle: [DiagnosticEvent], charger: [DiagnosticEvent]) {
        var (boundaries, lostLifecycle) = suffix(lifecycle, after: lifecycleID)
        var (power, lostPower) = suffix(charger, after: chargerID)
        if lostLifecycle || lostPower { engine.gap(lifecycle: lostLifecycle) }
        // Preserve each log's append order even when the wall clock moves back.
        while let boundary = boundaries.popFirst() {
            while let sample = power.first, sample.timestamp < boundary.timestamp {
                engine.receive(sample)
                power.removeFirst()
            }
            engine.receive(boundary)
        }
        for sample in power { engine.receive(sample) }
        lifecycleID = lifecycle.last?.id
        chargerID = charger.last?.id
    }
}

extension LifecycleStore {
    static let sessions = LifecycleStore(configuration: ModelConfiguration("Sessions", cloudKitDatabase: .none))

    @discardableResult
    func reconcile(lifecycle: LifecycleStore = .shared, charger: LifecycleStore = .charger,
                   input: DiagnosticEvent? = nil, confirm: UUID? = nil,
                   edit: (inout SessionEngine) -> Void = { _ in }) throws -> SessionEngine {
        let context = try context()
        let snapshot = try context.fetch(FetchDescriptor<LifecycleSnapshot>()).first
        var state = try snapshot.map { try JSONDecoder().decode(SessionCheckpoint.self, from: $0.versionOne) }
            ?? SessionCheckpoint()
        guard state.version == 1 else { throw LifecycleError.saveFailed }
        state.ingest(lifecycle: try lifecycle.events(), charger: try charger.events())
        if let confirm { state.engine.confirmEvening(confirm) }
        if let input { state.engine.receive(input) }
        edit(&state.engine)
        let data = try JSONEncoder().encode(state)
        if let snapshot {
            snapshot.versionOne = data
        } else {
            context.insert(LifecycleSnapshot(versionOne: data))
        }
        try context.save()
        return state.engine
    }
}

struct SessionSaveError: LocalizedError {
    var errorDescription: String? {
        "Receipt saved. Session update failed. Reopen SleepNanny to retry."
    }
}
