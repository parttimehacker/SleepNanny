import Foundation

struct DiagnosticEvent: Identifiable, Equatable, Codable {
    enum Kind: String, Codable {
        case connected = "Connected"
        case disconnected = "Disconnected"
        case powerSample = "Power sample"
        case permissionRequested = "Permission requested"
        case immediateAccepted = "Immediate request accepted"
        case scheduled = "Schedule accepted"
        case cancellation = "Cancellation requested"
        case reminderError = "Reminder request failed"
        case simulatedDue = "Simulated reminder due"
        case parked = "Canceled after simulated parking"
        case overridden = "Canceled by simulated override"
        case parkingReport = "Parking report"
        case marker
        case windDown = "Wind Down"
        case bedtime = "Bedtime"
        case wakeUp = "Wake Up"
    }
    enum Source: String, Codable { case application, synthetic, appIntent, user, uiKit }

    let id: UUID
    let timestamp: Date
    let kind: Kind
    let source: Source
    let power: PowerReading?
    var zone: String?
    var occurredAt: Date?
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

    mutating func record(_ kind: DiagnosticEvent.Kind, source: DiagnosticEvent.Source, clock: some EventClock, power: PowerReading? = nil, zone: String? = nil) {
        events.append(DiagnosticEvent(id: UUID(), timestamp: clock.now, kind: kind, source: source, power: power, zone: zone))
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
