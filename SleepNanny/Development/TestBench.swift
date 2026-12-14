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
        engine.coaching.expire(at: clock.now)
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

    private(set) var recordedRequests: [String] = []
    private(set) var simulatedPending: String?

    private var sample: PowerReading {
        PowerReading(state: powerState, percentage: levelKnown ? level : nil)
    }

    private mutating func coach(_ event: DiagnosticEvent?) {
        switch engine.evaluate(event, at: clock.now, ready: true, fresh: event?.power?.state) {
        case .request(let id):
            recordedRequests.append(id)
            if recordedRequests.count > 100 { recordedRequests.removeFirst() }
            simulatedPending = id
            engine.coaching.outcome = "Simulated request · \(engine.coaching.count) of 3"
        case .cancel:
            if simulatedPending != nil { engine.coaching.outcome = "Simulated cancellation" }
            simulatedPending = nil
        case .hold: break
        }
    }

    mutating func select(_ mode: CoachingMode) {
        engine.changeMode(mode, id: UUID(), at: clock.now)
        if mode == .active { emitPower() } else { coach(nil) }
    }

    mutating func advanceTenMinutes(fresh: Bool) {
        for _ in 0..<10 { advanceMinute() }
        if fresh { emitPower() } else { emit(.powerSample) }
    }

    mutating func advanceHours(_ hours: Int) {
        clock.advance(hours: hours)
        engine.coaching.expire(at: clock.now)
        if reminders.advance(to: clock.now) { emit(.simulatedDue) }
    }

    mutating func replay() {
        if let event = log.events.last { engine.receive(event) }
    }

    var clock = VirtualClock()
    private(set) var log = EventLog()

    mutating func emit(_ kind: DiagnosticEvent.Kind = .marker, distinctEvening: Bool = false) {
        log.record(kind, source: .synthetic, clock: clock, power: kind == .windDown ? sample : nil, zone: "UTC")
        if let event = log.events.last {
            engine.receive(event, distinctEvening: distinctEvening)
            switch kind {
            case .windDown, .bedtime, .wakeUp, .powerSample, .connected, .disconnected: coach(event)
            default: break
            }
        }
    }

    var powerState = PowerReading.State.unknown
    var levelKnown = false
    var level = 50

    mutating func emitPower() {
        let power = sample
        log.record(.powerSample, source: .synthetic, clock: clock, power: power, zone: "UTC")
        replay()
        coach(log.events.last)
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
            Section("Simulated coaching · No device requests") {
                CoachingControls(coaching: simulation.engine.coaching) { simulation.select($0) }
                Button("Advance 10 min · Fresh power") { simulation.advanceTenMinutes(fresh: true) }
                Button("Advance 10 min · No sample") { simulation.advanceTenMinutes(fresh: false) }
                Button("Simulate charger connected") { simulation.emit(.connected) }
                Text("Wind Down uses the selected synthetic power state below.").font(.caption)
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
