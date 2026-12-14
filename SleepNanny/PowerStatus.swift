import Combine
import SwiftUI
import UIKit

enum BatteryMonitor {
    static func reading(state: UIDevice.BatteryState, level: Float) -> PowerReading {
        let value: PowerReading.State = switch state {
        case .charging: .charging
        case .full: .full
        case .unplugged: .unplugged
        case .unknown: .unknown
        @unknown default: .unknown
        }
        let percent = (0...1).contains(level) ? Int((level * 100).rounded()) : nil
        return PowerReading(state: value, percentage: percent)
    }

    @MainActor
    static func current() -> PowerReading {
        let device = UIDevice.current
        device.isBatteryMonitoringEnabled = true
        return reading(state: device.batteryState, level: device.batteryLevel)
    }
}

struct PowerStatus: View {
    @Environment(\.scenePhase) private var phase
    @State private var sample: (reading: PowerReading, time: Date)?
    @State private var receipts: [DiagnosticEvent] = []
    @State private var failed = false

    var body: some View {
        Section {
            if let sample, phase == .active {
                Text(sample.reading.summary).font(.headline)
                Text("UIKit · Observed \(sample.time.formatted(date: .omitted, time: .standard))")
                    .font(.caption)
            } else {
                Text("Power status unavailable")
            }
        } header: {
            Text("Current power")
        } footer: {
            Text("Location, charger identity and wired or wireless connection are unverified.")
        }
        .onChange(of: phase, initial: true) {
            if phase == .active { refresh() } else { sample = nil }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.batteryStateDidChangeNotification)) { _ in observe() }
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.batteryLevelDidChangeNotification)) { _ in observe() }

        Section {
            if failed {
                Text("Unable to read charger receipts. Unlock and refresh.")
            } else if receipts.isEmpty {
                Text("No charger receipts")
            }
            ForEach(receipts.reversed().prefix(5)) { event in
                VStack(alignment: .leading) {
                    Text("\(event.kind.rawValue) · App Intent").font(.headline)
                    Text("Received \(event.timestamp.formatted(date: .abbreviated, time: .standard))")
                    if let power = event.power {
                        Text("UIKit at receipt · \(power.summary)").font(.caption)
                    }
                }
                .privacySensitive()
            }
            Button("Refresh power and receipts") { refresh() }
        } header: {
            Text("Recent charger receipts")
        } footer: {
            Text("Last five calls. Caller and trigger time unknown. Manual calls are possible. Receipts cannot confirm a power change or physical removal.")
        }
    }

    private func observe() {
        guard phase == .active else { return }
        sample = (BatteryMonitor.current(), SystemClock().now)
    }

    private func refresh() {
        observe()
        do {
            receipts = try LifecycleStore.charger.events()
            failed = false
        } catch {
            receipts = []
            failed = true
        }
    }
}
