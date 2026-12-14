import SwiftUI
import UserNotifications

protocol ReminderService {
    mutating func schedule(at date: Date) async throws
    mutating func cancel()
}

extension UNAuthorizationStatus {
    var allowsTest: Bool {
        switch self {
        case .authorized, .provisional, .ephemeral: true
        default: false
        }
    }

    var label: String {
        switch self {
        case .notDetermined: "Not requested"
        case .denied: "Denied · Review in Settings"
        case .authorized: "Authorized"
        case .provisional: "Provisional · Quiet delivery"
        case .ephemeral: "Temporary"
        @unknown default: "Unavailable"
        }
    }
}

final class LocalReminders: NSObject, UNUserNotificationCenterDelegate, ReminderService, Sendable {
    static let shared = LocalReminders()
    static let productionPrefix = "SleepNanny.parking."

    func submitParking(_ id: String) async throws {
        let content = UNMutableNotificationContent()
        content.body = "Time to park your iPhone at its overnight charging station."
        content.interruptionLevel = .active
        try await center.add(UNNotificationRequest(identifier: id, content: content, trigger: nil))
    }

    func parkingIDs() async -> [String] {
        await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(Self.productionPrefix) }
    }

    func cancelParking(_ ids: [String]) {
        center.removePendingNotificationRequests(withIdentifiers: ids.filter { $0.hasPrefix(Self.productionPrefix) })
    }

    private static let immediate = "SleepNanny.test.immediate"
    private static let scheduled = "SleepNanny.test.scheduled"
    private var center: UNUserNotificationCenter { .current() }

    override init() {
        super.init()
        center.delegate = self
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        let id = notification.request.identifier
        completionHandler(id == Self.immediate || id == Self.scheduled || id.hasPrefix(Self.productionPrefix) ? [.banner, .list] : [])
    }

    func authorization() async -> UNAuthorizationStatus {
        await center.notificationSettings().authorizationStatus
    }

    func requestPermission() async throws {
        guard await authorization() == .notDetermined else { return }
        _ = try await center.requestAuthorization(options: [.alert])
    }

    func pending() async -> (exists: Bool, due: Date?) {
        let requests = await center.pendingNotificationRequests()
        guard let request = requests.first(where: { $0.identifier == Self.scheduled }) else {
            return (false, nil)
        }
        let seconds = request.content.userInfo["due"] as? Double
        return (true, seconds.map(Date.init(timeIntervalSince1970:)))
    }

    func schedule(at date: Date) async throws {
        try await submit(due: date)
    }

    func submit(due: Date? = nil) async throws {
        guard await authorization().allowsTest else { throw ReminderError.permission }
        let content = UNMutableNotificationContent()
        content.body = "SleepNanny test: Time to park your phone."
        var trigger: UNTimeIntervalNotificationTrigger?
        if let due {
            let delay = due.timeIntervalSinceNow
            guard delay > 0 else { throw ReminderError.expired }
            content.userInfo = ["due": due.timeIntervalSince1970]
            trigger = UNTimeIntervalNotificationTrigger(timeInterval: delay, repeats: false)
        }
        let id = due == nil ? Self.immediate : Self.scheduled
        try await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    func cancel() {
        center.removePendingNotificationRequests(withIdentifiers: [Self.scheduled])
    }

    private enum ReminderError: LocalizedError {
        case permission, expired

        var errorDescription: String? {
            switch self {
            case .permission: "Notification permission is unavailable."
            case .expired: "The test time has already passed."
            }
        }
    }
}

struct ReminderExperiment: View {
    let service: LocalReminders
    @Environment(\.scenePhase) private var phase
    @State private var status: UNAuthorizationStatus?
    @State private var pending: Bool?
    @State private var due: Date?
    @State private var busy = false
    @State private var log = EventLog()
    @State private var failure: String?

    var body: some View {
        Section {
            LabeledContent("Permission", value: status?.label ?? "Checking…")
            Button("Request Permission") {
                run(.permissionRequested) { try await service.requestPermission() }
            }
            .disabled(status != .notDetermined)
            Group {
                Button("Send Test Reminder") {
                    run(.immediateAccepted) { try await service.submit() }
                }
                Button("Schedule Test Reminder (60 seconds)") {
                    run(.scheduled) { try await service.schedule(at: SystemClock().now.addingTimeInterval(60)) }
                }
            }
            .disabled(status?.allowsTest != true)
            LabeledContent("Pending test", value: pending.map { $0 ? "Yes" : "No" } ?? "Checking…")
            if let due {
                Text("Target time \(due.formatted(date: .omitted, time: .standard))")
            }
            Button("Cancel Pending Test Reminder") {
                run(.cancellation) { service.cancel() }
            }
            Button("Refresh Test Status") { Task { await refresh() } }
            if let failure { Text(failure).foregroundStyle(.red) }
            ForEach(log.events.reversed().prefix(3)) { event in
                Text("\(event.timestamp.formatted(date: .omitted, time: .standard)) · \(event.kind.rawValue)")
                    .font(.caption)
            }
        } header: {
            Text("Test notifications · Real device requests")
        } footer: {
            Text("Silent tests only. Scheduling replaces the pending test. Focus may delay or hide it. Pending status cannot confirm delivery. Cancellation may be too late.")
        }
        .disabled(busy)
        .task(id: phase) {
            if phase == .active { await refresh() }
        }
        .task(id: due) {
            guard let due, due > .now else { return }
            do {
                try await Task.sleep(for: .seconds(max(0, due.timeIntervalSinceNow) + 1))
                await refresh()
            } catch { /* A replacement or cancellation ends this wait. */ }
        }
    }

    private func refresh() async {
        let permission = await service.authorization()
        let request = await service.pending()
        guard !Task.isCancelled else { return }
        status = permission
        pending = request.exists
        due = request.due
    }

    private func run(_ kind: DiagnosticEvent.Kind, action: @escaping @MainActor () async throws -> Void) {
        guard !busy else { return }
        busy = true
        Task {
            defer { busy = false }
            do {
                try await action()
                log.record(kind, source: .application, clock: SystemClock())
                failure = nil
            } catch {
                log.record(.reminderError, source: .application, clock: SystemClock())
                failure = error.localizedDescription
            }
            await refresh()
        }
    }
}
