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
