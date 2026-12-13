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
