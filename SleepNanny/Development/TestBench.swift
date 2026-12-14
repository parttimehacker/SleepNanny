#if DEBUG
import SwiftUI

struct VirtualClock: EventClock {
    private(set) var now = Date(timeIntervalSince1970: 1_767_225_600)

    mutating func advance(hours: Int) {
        now.addTimeInterval(Double(hours) * 3600)
    }

    mutating func advanceMinute() {
        now.addTimeInterval(60)
    }
}

struct RecordingReminders: ReminderService {
    enum State: Equatable {
        case idle, pending(Date), canceled, due
    }

    private(set) var state = State.idle

    mutating func schedule(at date: Date) {
        state = .pending(date)
    }

    mutating func cancel() {
        if case .pending = state { state = .canceled }
    }

    mutating func advance(to date: Date) -> Bool {
        guard case let .pending(target) = state, date >= target else { return false }
        state = .due
        return true
    }
}

struct Simulation {
    enum Cancellation { case manual, parking, override }

    private(set) var reminders = RecordingReminders()

    mutating func scheduleReminder() {
        reminders.schedule(at: clock.now.addingTimeInterval(60))
        emit(.scheduled)
    }

    mutating func advanceMinute() {
        clock.advanceMinute()
        if reminders.advance(to: clock.now) { emit(.simulatedDue) }
    }

    mutating func cancelReminder(_ reason: Cancellation) {
        guard case .pending = reminders.state else { return }
        reminders.cancel()
        switch reason {
        case .manual: emit(.cancellation)
        case .parking: emit(.parked)
        case .override: emit(.overridden)
        }
    }

    private(set) var engine = SessionEngine()

    mutating func advanceHours(_ hours: Int) {
        clock.advance(hours: hours)
        if reminders.advance(to: clock.now) { emit(.simulatedDue) }
    }

    mutating func replay() {
        if let event = log.events.last { engine.receive(event) }
    }

    var clock = VirtualClock()
    private(set) var log = EventLog()

    mutating func emit(_ kind: DiagnosticEvent.Kind = .marker, distinctEvening: Bool = false) {
        log.record(kind, source: .synthetic, clock: clock, zone: "UTC")
        if let event = log.events.last {
            engine.receive(event, distinctEvening: distinctEvening)
        }
    }

    var powerState = PowerReading.State.unknown
    var levelKnown = false
    var level = 50

    mutating func emitPower() {
        let power = PowerReading(state: powerState, percentage: levelKnown ? level : nil)
        log.record(.powerSample, source: .synthetic, clock: clock, power: power, zone: "UTC")
        replay()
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
                Button("Advance 1 minute") { simulation.advanceMinute() }
                Button("Emit synthetic event") { simulation.emit() }
                ForEach([DiagnosticEvent.Kind.windDown, .bedtime, .wakeUp], id: \.self) { kind in
                    Button("Emit synthetic \(kind.rawValue)") { simulation.emit(kind) }
                }
                Button("Reset simulation", role: .destructive) { simulation.reset() }
            }
            Section("Synthetic session") {
                SessionStatus(engine: simulation.engine)
                    .environment(\.timeZone, TimeZone.gmt)
                Text("Parking now · \(simulation.engine.parking(at: simulation.clock.now))")
                Button("Advance 23 hours") { simulation.advanceHours(23) }
                Button("Advance 1 hour") { simulation.advanceHours(1) }
                Button("Replay last event") { simulation.replay() }
                    .disabled(simulation.log.events.isEmpty)
                Button("Next evening · Wind Down") {
                    simulation.advanceHours(24)
                    simulation.emit(.windDown, distinctEvening: true)
                }
                Button("Simulate parking report") { simulation.emit(.parkingReport) }
                    .disabled(simulation.engine.current == nil)
            }
            Section("Simulated reminder · No device notifications") {
                switch simulation.reminders.state {
                case .idle: Text("No reminder")
                case let .pending(date): Text("Pending until \(date.ISO8601Format())")
                case .canceled: Text("Canceled")
                case .due: Text("Simulated reminder due")
                }
                Button("Schedule in 1 virtual minute") { simulation.scheduleReminder() }
                if case .pending = simulation.reminders.state {
                    Button("Cancel simulated reminder") { simulation.cancelReminder(.manual) }
                    Button("Simulate parking") { simulation.cancelReminder(.parking) }
                    Button("Simulate override") { simulation.cancelReminder(.override) }
                }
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
