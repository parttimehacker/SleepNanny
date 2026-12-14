import Foundation

struct DiagnosticEvent: Identifiable, Equatable, Codable {
    enum Kind: String, Codable {
        case connected = "Connected"
        case disconnected = "Disconnected"
        case powerSample = "Power sample"
        case marker
        case windDown = "Wind Down"
        case bedtime = "Bedtime"
        case wakeUp = "Wake Up"
    }
    enum Source: String, Codable { case application, synthetic, appIntent }

    let id: UUID
    let timestamp: Date
    let kind: Kind
    let source: Source
    let power: PowerReading?
}

protocol EventClock {
    var now: Date { get }
}

struct ReceiptClock: EventClock {
    let now: Date
}

struct EventLog: Codable {
    private static let capacity = 100
    private(set) var events: [DiagnosticEvent] = []

    mutating func record(_ kind: DiagnosticEvent.Kind, source: DiagnosticEvent.Source, clock: some EventClock, power: PowerReading? = nil) {
        events.append(DiagnosticEvent(id: UUID(), timestamp: clock.now, kind: kind, source: source, power: power))
        if events.count > Self.capacity {
            events.removeFirst()
        }
    }
}

struct SystemClock: EventClock {
    var now: Date { Date.now }
}

struct PowerReading: Codable, Equatable {
    enum State: String, CaseIterable, Codable {
        case charging = "Charging"
        case full = "Full"
        case unplugged = "Unplugged"
        case unknown = "Unknown"
    }

    let state: State
    let percentage: Int?

    var summary: String {
        let level = percentage.map { "\($0)%" } ?? "Level unknown"
        return "\(state.rawValue) · \(level)"
    }
}
