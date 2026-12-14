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
