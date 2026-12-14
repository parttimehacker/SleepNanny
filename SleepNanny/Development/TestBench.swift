#if DEBUG
import SwiftUI

struct VirtualClock: EventClock {
    private(set) var now = Date(timeIntervalSince1970: 1_767_225_600)

    mutating func advanceMinute() {
        now.addTimeInterval(60)
    }
}

struct Simulation {
    var clock = VirtualClock()
    private(set) var log = EventLog()

    mutating func emit(_ kind: DiagnosticEvent.Kind = .marker) {
        log.record(kind, source: .synthetic, clock: clock)
    }

    mutating func reset() {
        self = Simulation()
    }
}

struct TestBench: View {
    @State private var simulation = Simulation()

    var body: some View {
        List {
            Section("Simulation · Virtual time (UTC)") {
                Text(simulation.clock.now.ISO8601Format()).monospacedDigit()
                Button("Advance 1 minute") { simulation.clock.advanceMinute() }
                Button("Emit synthetic event") { simulation.emit() }
                ForEach([DiagnosticEvent.Kind.windDown, .bedtime, .wakeUp], id: \.self) { kind in
                    Button("Emit synthetic \(kind.rawValue)") { simulation.emit(kind) }
                }
                Button("Reset simulation", role: .destructive) { simulation.reset() }
            }
            Section("Diagnostic log") {
                if simulation.log.events.isEmpty {
                    Text("No events").foregroundStyle(.secondary)
                }
                ForEach(simulation.log.events.reversed()) { event in
                    VStack(alignment: .leading) {
                        Text("\(event.source.rawValue) · \(event.kind.rawValue)")
                        Text(event.timestamp.ISO8601Format()).monospacedDigit()
                    }
                }
            }
        }
        .navigationTitle("Test Bench")
    }
}
#endif
