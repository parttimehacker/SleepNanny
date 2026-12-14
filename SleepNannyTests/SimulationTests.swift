import UIKit
import Foundation
import SwiftData
import Testing
@testable import SleepNanny

@Test func syntheticMarkerUsesAdvancedTime() throws {
    var simulation = Simulation()
    let start = simulation.clock.now
    simulation.clock.advanceMinute()
    simulation.emit()

    #expect(simulation.clock.now == start.addingTimeInterval(60))
    let event = try #require(simulation.log.events.first)
    #expect(event.timestamp == simulation.clock.now)
    #expect(event.source == .synthetic)
    #expect(event.kind == .marker)
}

@Test func simulationResetIsIsolated() {
    var application = EventLog()
    application.record(.marker, source: .application, clock: SystemClock())
    let original = application.events
    var simulation = Simulation()
    let start = simulation.clock.now
    simulation.clock.advanceMinute()
    simulation.emit()
    #expect(application.events == original)
    simulation.reset()
    #expect(simulation.clock.now == start)
    #expect(simulation.log.events.isEmpty)
    #expect(application.events == original)
}

@MainActor
struct LifecycleTests {
    @Test func receiptsSurviveReopening() throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let configuration = ModelConfiguration(url: directory.appending(path: "test.store"), cloudKitDatabase: .none)
        let store = LifecycleStore(configuration: configuration)
        var clock = VirtualClock()
        for choice in [SleepLifecycleChoice.windDown, .bedtime, .wakeUp] {
            try store.record(choice, clock: clock)
            clock.advanceMinute()
        }
        let receipts = try store.events()
        #expect(receipts.map(\.kind) == [.windDown, .bedtime, .wakeUp])
        #expect(receipts.allSatisfy { $0.source == .appIntent })
        #expect(receipts.map(\.timestamp) == [0.0, 60, 120].map { VirtualClock().now.addingTimeInterval($0) })
        let reopened = try LifecycleStore(configuration: configuration).events()
        #expect(reopened == receipts)
    }

    @Test func syntheticLifecycleIsIsolated() throws {
        let store = LifecycleStore(configuration: ModelConfiguration(isStoredInMemoryOnly: true))
        var simulation = Simulation()
        simulation.clock.advanceMinute()
        let kinds: [DiagnosticEvent.Kind] = [.windDown, .bedtime, .wakeUp]
        for kind in kinds { simulation.emit(kind) }
        #expect(simulation.log.events.map(\.kind) == kinds)
        #expect(simulation.log.events.allSatisfy { $0.source == .synthetic && $0.timestamp == simulation.clock.now })
        #expect(try store.events().isEmpty)
        simulation.reset()
        #expect(simulation.log.events.isEmpty)
        #expect(simulation.clock.now == VirtualClock().now)
    }
}

@MainActor
struct PowerTests {
    @Test func readingsAndVirtualPower() {
        let cases: [(UIDevice.BatteryState, Float, PowerReading.State, Int?)] = [
            (.charging, 0.42, .charging, 42), (.full, -1, .full, nil),
            (.unplugged, 1, .unplugged, 100), (.unknown, 0.64, .unknown, 64),
            (.unknown, .nan, .unknown, nil), (.charging, 2, .charging, nil)
        ]
        var simulation = Simulation()
        simulation.clock.advanceMinute()
        for (state, level, expected, percent) in cases {
            let reading = PowerReading(state: expected, percentage: percent)
            #expect(BatteryMonitor.reading(state: state, level: level) == reading)
            simulation.powerState = expected
            simulation.levelKnown = percent != nil
            simulation.level = percent ?? 0
            simulation.emitPower()
            let last = simulation.log.events.last
            #expect(last?.power == reading)
            #expect(last?.source == .synthetic)
            #expect(last?.timestamp == simulation.clock.now)
        }
        simulation.reset()
        #expect(simulation.log.events.isEmpty)
        #expect(simulation.powerState == .unknown)
        #expect(!simulation.levelKnown)
    }

    @Test func chargerHistoryIsIndependent() throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let lifecycle = ModelConfiguration(url: directory.appending(path: "lifecycle.store"), cloudKitDatabase: .none)
        let charger = ModelConfiguration(url: directory.appending(path: "charger.store"), cloudKitDatabase: .none)
        let original = LifecycleStore(configuration: lifecycle)
        let clock = VirtualClock()
        try original.record(.bedtime, clock: clock)
        let before = try original.events()
        let store = LifecycleStore(configuration: charger)
        let receipt = ReceiptClock(now: clock.now)
        let reading = PowerReading(state: .unplugged, percentage: 77)
        try store.recordCharger(.connected, receipt: receipt, power: reading)
        try store.recordCharger(.disconnected, receipt: receipt, power: nil)
        var simulation = Simulation()
        simulation.emitPower()
        simulation.reset()
        let saved = try store.events()
        #expect(saved.map(\.kind) == [.connected, .disconnected])
        #expect(saved.allSatisfy { $0.source == .appIntent && $0.timestamp == receipt.now })
        #expect(saved.map(\.power) == [reading, nil])
        #expect(try LifecycleStore(configuration: charger).events() == saved)
        #expect(try LifecycleStore(configuration: lifecycle).events() == before)
    }
}

struct ReminderTests {
    @Test func replacementAndDueAreIsolated() {
        var simulation = Simulation()
        let other = Simulation()
        simulation.scheduleReminder()
        simulation.scheduleReminder()
        #expect(simulation.reminders.state == .pending(simulation.clock.now.addingTimeInterval(60)))
        simulation.advanceMinute()
        #expect(simulation.reminders.state == .due)
        simulation.advanceMinute()
        #expect(simulation.log.events.filter { $0.kind == .simulatedDue }.count == 1)
        #expect(other.reminders.state == .idle)
        #expect(other.log.events.isEmpty)
        simulation.reset()
        #expect(simulation.reminders.state == .idle)
        #expect(simulation.log.events.isEmpty)
    }

    @Test func cancellationSuppressesDue() {
        for reason in [Simulation.Cancellation.manual, .parking, .override] {
            var simulation = Simulation()
            simulation.scheduleReminder()
            simulation.cancelReminder(reason)
            simulation.advanceMinute()
            #expect(simulation.reminders.state == .canceled)
            #expect(!simulation.log.events.contains { $0.kind == .simulatedDue })
        }
    }
}

@MainActor
struct SessionTests {
    @Test func replayAcrossMidnight() throws {
        var sim = Simulation()
        sim.advanceHours(23)
        sim.emit(.windDown)
        let start = try #require(sim.engine.current?.start)
        sim.emit(.bedtime)
        sim.advanceHours(1)
        #expect(sim.engine.current?.phase == "Overnight")
        sim.advanceHours(7)
        sim.emit(.wakeUp)
        let completed = try #require(sim.engine.latest)
        #expect(completed.id == start.id && start.zone == "UTC")
        #expect(completed.end?.timestamp == sim.clock.now && completed.end?.occurredAt == nil)
        #expect(completed.status == .completed && sim.engine.current == nil)
        var replay = SessionEngine()
        // Replay the same live inputs and virtual decision times as the Test Bench.
        for event in sim.log.events {
            replay.receive(event)
            _ = replay.evaluate(event, at: event.timestamp, ready: true, fresh: event.power?.state)
        }
        replay.receive(start)
        sim.replay()
        #expect(replay == sim.engine)
        sim.reset()
        #expect(sim.engine == SessionEngine() && replay.latest == completed)
    }

    @Test func unresolvedBoundaries() throws {
        var sim = Simulation()
        sim.emit(.wakeUp)
        #expect(sim.engine.latest == nil && sim.engine.unresolved?.kind == .wakeUp)
        sim.emit(.bedtime)
        let partial = try #require(sim.engine.current)
        #expect(partial.start.kind == .bedtime)
        sim.advanceHours(24)
        sim.emit(.windDown)
        #expect(sim.engine.current?.id == partial.id && sim.engine.current?.uncertain == true)
        let candidate = try #require(sim.engine.candidate)
        sim.emit(.bedtime)
        var engine = sim.engine
        engine.confirmEvening(candidate.id)
        #expect(engine.latest?.status == .incomplete && engine.latest?.end == nil)
        #expect(engine.current?.id == candidate.id && engine.current?.bedtime != nil)
        var late = EventLog()
        late.record(.wakeUp, source: .synthetic, clock: VirtualClock())
        engine.receive(try #require(late.events.last))
        #expect(engine.current?.status == .open && engine.historyGap)
    }

    @Test func powerIsPointEvidence() {
        var sim = Simulation()
        sim.powerState = .full
        sim.emitPower()
        #expect(sim.engine.parking(at: sim.clock.now) == "Inferred parked")
        sim.advanceMinute()
        sim.emit(.windDown)
        sim.emit(.parkingReport)
        #expect(sim.engine.current?.priorSample?.power?.state == .full)
        #expect(sim.engine.current?.positive == nil && sim.engine.current?.report != nil)
        #expect(sim.engine.parking(at: sim.clock.now) == "Unknown")
        sim.powerState = .charging
        sim.emitPower()
        sim.level = 100
        sim.levelKnown = true
        sim.powerState = .unplugged
        sim.emitPower()
        #expect(sim.engine.parking(at: sim.clock.now) == "Power disconnected")
        sim.powerState = .unknown
        sim.emitPower()
        #expect(sim.engine.parking(at: sim.clock.now) == "Unknown")
        #expect(sim.engine.current?.positive != nil && sim.engine.current?.unplugged != nil)
    }

    @Test func durableReceiptCheckpoints() throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        func store(_ name: String) -> LifecycleStore {
            LifecycleStore(configuration: ModelConfiguration(url: directory.appending(path: name), cloudKitDatabase: .none))
        }
        let lifecycle = store("life.store")
        let charger = store("charger.store")
        var clock = VirtualClock()
        try lifecycle.record(.windDown, clock: clock)
        clock.advanceMinute()
        try charger.recordCharger(.connected, receipt: ReceiptClock(now: clock.now),
                                  power: PowerReading(state: .unplugged, percentage: 100))
        let receipts = try lifecycle.events()
        let first = try store("session.store").reconcile(lifecycle: lifecycle, charger: charger)
        #expect(first.current?.id == receipts.first?.id && first.lastCharger?.kind == .connected)
        #expect(first.current?.positive == nil && first.current?.unplugged != nil)
        let recovered = try store("session.store").reconcile(lifecycle: lifecycle, charger: charger)
        #expect(recovered == first && recovered.parking(at: clock.now.addingTimeInterval(1)) == "Unknown")
        #expect(try lifecycle.events() == receipts)
        var checkpoint = SessionCheckpoint()
        checkpoint.ingest(lifecycle: receipts, charger: [])
        var tail = EventLog()
        tail.record(.wakeUp, source: .synthetic, clock: clock)
        checkpoint.ingest(lifecycle: tail.events, charger: [])
        #expect(checkpoint.engine.historyGap && checkpoint.engine.latest?.status == .incomplete)
    }
}

@MainActor
struct CoachingTests {
    @Test func initialEvidenceAndReadiness() throws {
        for state in PowerReading.State.allCases {
            var sim = Simulation()
            sim.powerState = state
            sim.emit(.windDown)
            #expect(sim.recordedRequests.count == (state == .unplugged ? 1 : 0))
            let wind = try #require(sim.log.events.last)
            var engine = SessionEngine()
            engine.receive(wind)
            let denied = engine.evaluate(wind, at: sim.clock.now, ready: false, fresh: state)
            #expect(denied == .cancel && engine.coaching.count == 0)
            var conflict = SessionEngine()
            conflict.receive(wind)
            let effect = conflict.evaluate(wind, at: sim.clock.now, ready: true, fresh: .charging)
            #expect(effect == .cancel && conflict.coaching.count == 0)
        }
    }

    @Test func boundedLiveRequests() throws {
        var sim = Simulation()
        sim.powerState = .unplugged
        sim.emit(.windDown)
        sim.replay()
        sim.emitPower()
        #expect(sim.recordedRequests.count == 1)
        sim.advanceTenMinutes(fresh: true)
        sim.advanceTenMinutes(fresh: true)
        sim.emitPower()
        #expect(Set(sim.recordedRequests).count == 3 && sim.recordedRequests.count == 3)
        #expect(sim.recordedRequests.allSatisfy { $0.hasPrefix("SleepNanny.parking.") })
        sim.emit(.connected)
        #expect(sim.simulatedPending == nil)
        sim.reset()
        sim.powerState = .unplugged
        sim.emit(.windDown)
        var delayed = sim
        delayed.advanceTenMinutes(fresh: false)
        #expect(delayed.recordedRequests.count == 1 && delayed.simulatedPending == nil)
        delayed.advanceTenMinutes(fresh: false)
        delayed.advanceMinute()
        delayed.emitPower()
        #expect(delayed.recordedRequests.count == 1)
        for kind in [DiagnosticEvent.Kind.windDown, .bedtime, .wakeUp, .connected] {
            var copy = sim
            copy.emit(kind)
            #expect(copy.simulatedPending == nil)
        }
        sim.powerState = .charging
        sim.emitPower()
        #expect(sim.simulatedPending == nil)
    }

    @Test func pausesAndTracking() throws {
        var sim = Simulation()
        sim.powerState = .unplugged
        sim.advanceHours(23)
        sim.select(.skip)
        sim.emit(.windDown)
        sim.advanceHours(1)
        #expect(sim.engine.coaching.mode == .skip && sim.engine.current?.excused == true)
        #expect(sim.engine.current?.unplugged == nil && sim.recordedRequests.isEmpty)
        sim.emit(.wakeUp)
        sim.advanceHours(23)
        sim.emit(.windDown)
        #expect(sim.engine.coaching.mode == .active && sim.recordedRequests.count == 1)
        sim.select(.suspend)
        sim.powerState = .full
        sim.advanceTenMinutes(fresh: true)
        #expect(sim.engine.current?.suspended == true && sim.engine.current?.positive == nil)
        #expect(sim.engine.current?.unplugged != nil && sim.simulatedPending == nil)
        sim.select(.silence)
        sim.powerState = .unplugged
        sim.emitPower()
        #expect(sim.recordedRequests.count == 1)
        sim.select(.active)
        #expect(sim.recordedRequests.count == 2)
        for mode in [CoachingMode.halfHour, .hour] {
            var paused = sim
            paused.select(mode)
            paused.emit(.bedtime)
            paused.advanceHours(1)
            paused.emitPower()
            paused.select(.active)
            #expect(paused.engine.coaching.mode == .active && paused.recordedRequests.count == 2)
        }
    }

    @Test func checkpointAndIsolation() throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        func store(_ file: String) -> LifecycleStore {
            LifecycleStore(configuration: ModelConfiguration(url: directory.appending(path: file), cloudKitDatabase: .none))
        }
        let life = store("life.store")
        let power = store("power.store")
        let clock = VirtualClock()
        let wind = try life.record(.windDown, clock: clock, power: PowerReading(state: .unplugged, percentage: 55))
        let legacy = try store("session.store").reconcile(lifecycle: life, charger: power)
        var recovery = try JSONDecoder().decode(SessionEngine.self, from: JSONEncoder().encode(legacy))
        let quiet = recovery.evaluate(nil, at: clock.now, ready: true, fresh: .unplugged)
        #expect(quiet == .cancel && recovery.coaching.count == 0)
        let saved = try store("session.store").reconcile(lifecycle: life, charger: power) { state in
            _ = state.evaluate(wind, at: clock.now, ready: true, fresh: .unplugged)
            state.changeMode(.suspend, id: UUID(), at: clock.now)
        }
        var simulation = Simulation()
        simulation.select(.active)
        simulation.reset()
        let reopened = try store("session.store").reconcile(lifecycle: life, charger: power)
        #expect(reopened == saved && reopened.coaching.mode == .suspend)
        #expect(reopened.coaching.identifier != nil && reopened.coaching.count == 1)
        #expect(try life.events() == [wind])
    }
}
