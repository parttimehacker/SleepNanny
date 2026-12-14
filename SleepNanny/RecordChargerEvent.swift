import AppIntents

enum ChargerChoice: String, AppEnum {
    case connected, disconnected

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Charger event"
    static let caseDisplayRepresentations: [Self: DisplayRepresentation] = [
        .connected: "Connected", .disconnected: "Disconnected"
    ]
}

struct RecordChargerEvent: AppIntent {
    static let title: LocalizedStringResource = "Record Charger Event"
    static var supportedModes: IntentModes { .background }

    @Parameter(title: "Event")
    var event: ChargerChoice

    static var parameterSummary: some ParameterSummary {
        Summary("Record charger \(\.$event) in SleepNanny")
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        let live: DiagnosticEvent
        let receipt = ReceiptClock(now: SystemClock().now)
        let reading = BatteryMonitor.current()
        let available = reading.state != .unknown || reading.percentage != nil
        do {
            live = try LifecycleStore.charger.recordCharger(event, receipt: receipt, power: available ? reading : nil)
        } catch {
            CoachingCoordinator.shared.storageFailure()
            throw LifecycleError.saveFailed
        }
        do {
            let work = try CoachingCoordinator.shared.update(receipt: live)
            await work.value
            if CoachingCoordinator.shared.engine == nil { throw SessionSaveError() }
        } catch {
            throw SessionSaveError()
        }
        return .result()
    }
}
