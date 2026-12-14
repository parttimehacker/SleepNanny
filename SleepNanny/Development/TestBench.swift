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

    var powerState = PowerReading.State.unknown
    var levelKnown = false
    var level = 50

    mutating func emitPower() {
        let power = PowerReading(state: powerState, percentage: levelKnown ? level : nil)
        log.record(.powerSample, source: .synthetic, clock: clock, power: power)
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
            Section("Synthetic power") {
                Picker("State", selection: $simulation.powerState) {
                    ForEach(PowerReading.State.allCases, id: \.self) { Text($0.rawValue) }
                }
                Toggle("Known battery level", isOn: $simulation.levelKnown)
                if simulation.levelKnown {
                    Stepper("Battery: \(simulation.level)%", value: $simulation.level, in: 0...100)
                }
                Button("Record synthetic power") { simulation.emitPower() }
            }
            Section("Diagnostic log") {
                if simulation.log.events.isEmpty {
                    Text("No events").foregroundStyle(.secondary)
                }
                ForEach(simulation.log.events.reversed()) { event in
                    VStack(alignment: .leading) {
                        Text("\(event.source.rawValue) · \(event.kind.rawValue)")
                        if let power = event.power { Text(power.summary) }
                        Text(event.timestamp.ISO8601Format()).monospacedDigit()
                    }
                }
            }
        }
        .navigationTitle("Test Bench")
    }
}
#endif
