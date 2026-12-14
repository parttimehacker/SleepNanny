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
        do {
            try LifecycleStore.shared.record(event, clock: SystemClock())
        } catch {
            throw LifecycleError.saveFailed
        }
        return .result()
    }
}
