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

    func record(_ choice: SleepLifecycleChoice, clock: some EventClock) throws {
        let receipt = ReceiptClock(now: clock.now)
        let context = try context()
        var (snapshot, log) = try read(in: context)
        log.record(choice.kind, source: .appIntent, clock: receipt)
        let data = try JSONEncoder().encode(log)
        if let snapshot {
            snapshot.versionOne = data
        } else {
            context.insert(LifecycleSnapshot(versionOne: data))
        }
        try context.save()
    }
}
