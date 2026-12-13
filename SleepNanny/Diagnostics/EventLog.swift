import Foundation

struct DiagnosticEvent: Identifiable, Equatable {
    enum Kind: String { case marker }
    enum Source: String { case application, synthetic }

    let id = UUID()
    let timestamp: Date
    let kind: Kind
    let source: Source
}

protocol EventClock {
    var now: Date { get }
}

struct SystemClock: EventClock {
    var now: Date { Date.now }
}

struct EventLog {
    private static let capacity = 100
    private(set) var events: [DiagnosticEvent] = []

    mutating func record(_ kind: DiagnosticEvent.Kind, source: DiagnosticEvent.Source, clock: some EventClock) {
        events.append(DiagnosticEvent(timestamp: clock.now, kind: kind, source: source))
        if events.count > Self.capacity {
            events.removeFirst()
        }
    }
}
