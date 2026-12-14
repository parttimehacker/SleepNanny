import SwiftUI

@main
struct SleepNannyApp: App {
    @Environment(\.scenePhase) private var phase
    @State private var events: [DiagnosticEvent] = []
    @State private var readFailed = false

    private let reminders = LocalReminders.shared

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                List {
                    PowerStatus()
                    ReminderExperiment(service: reminders)
                    #if DEBUG
                    NavigationLink("Test Bench") { TestBench() }
                    #endif
                    Section {
                        if readFailed {
                            Text("Unable to read events. Unlock and pull to refresh.")
                        } else if events.isEmpty {
                            Text("No events received")
                        }
                        ForEach(events.reversed()) { event in
                            VStack(alignment: .leading) {
                                Text(event.kind.rawValue).font(.headline)
                                Text("Received \(event.timestamp.formatted(date: .abbreviated, time: .standard))")
                                Text("App Intent · Trigger time unknown")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            .privacySensitive()
                        }
                    } header: {
                        Text("Lifecycle receipts")
                    } footer: {
                        Text("Last 100 invocations. Manual runs and automations look alike. Apple Sleep trigger and scheduled time are unverified.")
                    }
                }
                .navigationTitle("SleepNanny")
                .refreshable { refresh() }
                .onChange(of: phase, initial: true) {
                    if phase == .active { refresh() }
                }
            }
        }
    }

    @MainActor
    private func refresh() {
        do {
            events = try LifecycleStore.shared.events()
            readFailed = false
        } catch {
            events = []
            readFailed = true
        }
    }
}
