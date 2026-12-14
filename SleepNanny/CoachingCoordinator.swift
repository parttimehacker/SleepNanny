import SwiftUI
import UserNotifications

@MainActor
final class CoachingCoordinator: ObservableObject {
    static let shared = CoachingCoordinator()
    private let reminders = LocalReminders.shared
    @Published private(set) var engine: SessionEngine?
    @Published private(set) var permission = "Checking…"
    @Published private(set) var pending = "Checking…"
    @Published private(set) var failure: String?
    private var generation = 0
    private var work: Task<Void, Never>?
    private var unsavedMode = false

    // Save incoming facts and overrides synchronously, even if iOS is still
    // handling the prior submission. Only the latest generation can submit.
    @discardableResult
    func update(receipt: DiagnosticEvent? = nil, input: DiagnosticEvent? = nil,
                confirm: UUID? = nil, mode: CoachingMode? = nil,
                recovery: Bool = false) throws -> Task<Void, Never> {
        generation += 1
        let token = generation
        let now = SystemClock().now
        let event = recovery ? nil : (receipt ?? input)
        if mode != nil || recovery || event?.power?.state != .unplugged ||
            event?.kind == .connected || event?.kind == .bedtime || event?.kind == .wakeUp {
            cancelKnown()
        }
        do {
            engine = try LifecycleStore.sessions.reconcile(input: input, confirm: confirm) { state in
                if let mode { state.changeMode(mode, id: UUID(), at: now) }
                state.coaching.expire(at: now)
            }
            if mode != nil { unsavedMode = false }
        } catch {
            if mode != nil { unsavedMode = true }
            storageFailure()
            throw error
        }

        let previous = work
        let next = Task {
            await previous?.value
            guard token == generation else { return }
            await reconcile(event, token: token)
            if token == generation { work = nil }
        }
        work = next
        return next
    }

    private func cancelKnown() {
        if let id = engine?.coaching.identifier {
            reminders.cancelParking([id])
            pending = "Cancellation requested"
        }
    }

    func storageFailure() {
        generation += 1
        cancelKnown()
        engine = nil
        failure = "Storage unavailable. Coaching paused. Retry after unlocking."
        let token = generation
        Task {
            let ids = await reminders.parkingIDs()
            guard token == generation else { return }
            if !ids.isEmpty { reminders.cancelParking(ids) }
        }
    }

    private func reconcile(_ event: DiagnosticEvent?, token: Int) async {
        let status = await reminders.authorization()
        let ids = await reminders.parkingIDs()
        guard token == generation else { return }
        permission = status.label
        if !ids.isEmpty {
            reminders.cancelParking(ids)
            pending = "Cancellation requested"
            let remaining = await reminders.parkingIDs()
            guard token == generation else { return }
            guard remaining.isEmpty else {
                failure = "Cancellation unconfirmed. Coaching paused."
                return
            }
        }
        pending = "None observed"
        guard !unsavedMode else {
            failure = "Override not saved. Select a mode again to recover."
            return
        }
        failure = nil
        let now = SystemClock().now
        let sample = event == nil ? nil : BatteryMonitor.current().state
        var decision = Coaching.Effect.cancel
        do {
            engine = try LifecycleStore.sessions.reconcile { state in
                decision = state.evaluate(event, at: now, ready: status.allowsTest, fresh: sample)
            }
            guard case let .request(id) = decision else { return }
            // Reservation and cap were committed above. Never retry a reservation.
            let submitting = SystemClock().now
            guard let session = engine?.current, submitting >= now,
                  submitting <= session.start.timestamp.addingTimeInterval(1200),
                  BatteryMonitor.current().state == .unplugged else {
                try finish(id, "Suppressed before submission · power or timing changed")
                return
            }
            let result: String
            do {
                try await reminders.submitParking(id)
                result = "OS accepted · delivery unknown"
            } catch {
                result = "Submission failed · no retry"
            }
            if token != generation {
                reminders.cancelParking([id])
                try finish(id, result + " · cancellation requested")
                return
            }
            try finish(id, result)
            let remaining = await reminders.parkingIDs()
            if token == generation { pending = remaining.isEmpty ? "None observed" : "Pending at last check" }
        } catch {
            storageFailure()
        }
    }

    private func finish(_ id: String, _ status: String) throws {
        engine = try LifecycleStore.sessions.reconcile { state in
            if state.coaching.identifier == id { state.coaching.outcome = status }
        }
    }

    func select(_ mode: CoachingMode) {
        let input = mode == .active ? DiagnosticEvent(id: UUID(), timestamp: SystemClock().now,
            kind: .powerSample, source: .uiKit, power: BatteryMonitor.current()) : nil
        _ = try? update(input: input, mode: mode)
    }
}

struct CoachingControls: View {
    let coaching: Coaching
    let select: (CoachingMode) -> Void

    var body: some View {
        LabeledContent("Mode", value: coaching.mode.rawValue)
        if let end = coaching.pause?.end {
            Text("Expires \(end.formatted()) · Checked on next activity")
        } else if coaching.mode == .silence || coaching.mode == .skip {
            Text("Until the next distinct evening or Resume")
        }
        Text(coaching.reason).font(.subheadline)
        if let outcome = coaching.outcome { Text("Last request · \(outcome)").font(.caption) }
        Menu("Change coaching") {
            ForEach(CoachingMode.allCases.filter { $0 != .active }, id: \.self) { mode in
                Button(mode.rawValue) { select(mode) }
            }
        }
        Button("Resume") { select(.active) }
    }
}

struct CoachingStatus: View {
    @ObservedObject var coordinator: CoachingCoordinator

    var body: some View {
        Section {
            if let failure = coordinator.failure { Text(failure).foregroundStyle(.red) }
            if let engine = coordinator.engine {
                CoachingControls(coaching: engine.coaching, select: coordinator.select)
            }
            LabeledContent("Permission", value: coordinator.permission)
            LabeledContent("Parking reminders", value: coordinator.pending)
        } header: {
            Text("Parking coaching")
        } footer: {
            Text("Prototype · Up to 3 silent requests, at least 10 minutes apart within 20 minutes of live Wind Down. Fresh evidence required. No scheduled follow-ups. Manual shortcuts can also trigger coaching. Focus may delay delivery.")
        }
    }
}
