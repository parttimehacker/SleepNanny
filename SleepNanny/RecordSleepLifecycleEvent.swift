import AppIntents

enum SleepLifecycleChoice: String, AppEnum {
    case windDown, bedtime, wakeUp

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Sleep lifecycle event"
    static let caseDisplayRepresentations: [Self: DisplayRepresentation] = [
        .windDown: "Wind Down", .bedtime: "Bedtime", .wakeUp: "Wake Up"
    ]

    var kind: DiagnosticEvent.Kind {
        switch self {
        case .windDown: .windDown
        case .bedtime: .bedtime
        case .wakeUp: .wakeUp
        }
    }
}

struct RecordSleepLifecycleEvent: AppIntent {
    static let title: LocalizedStringResource = "Record Sleep Lifecycle Event"
    static var supportedModes: IntentModes { .background }

    @Parameter(title: "Event")
    var event: SleepLifecycleChoice

    static var parameterSummary: some ParameterSummary {
        Summary("Record \(\.$event) in SleepNanny")
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        let live: DiagnosticEvent
        do {
            let receipt = ReceiptClock(now: SystemClock().now)
            live = try LifecycleStore.shared.record(event, clock: receipt, power: BatteryMonitor.current())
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
