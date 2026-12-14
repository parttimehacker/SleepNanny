import Foundation

struct SleepSession: Codable, Equatable, Identifiable {
    enum Status: String, Codable { case open, completed, incomplete }

    let start: DiagnosticEvent
    let priorSample: DiagnosticEvent?
    var id: UUID { start.id }
    var bedtime: DiagnosticEvent?
    var end: DiagnosticEvent?
    var status = Status.open
    var positive: DiagnosticEvent?
    var unplugged: DiagnosticEvent?
    var report: DiagnosticEvent?
    var uncertain = false

    var phase: String {
        switch status {
        case .completed: "Morning"
        case .incomplete: "Incomplete"
        case .open: bedtime == nil ? "Wind Down" : "Overnight"
        }
    }

    mutating func observe(_ event: DiagnosticEvent) {
        switch event.power?.state {
        case .charging, .full: positive = event
        case .unplugged: unplugged = event
        case .unknown, nil: break
        }
    }
}

// No implicit time windows. Each power reading describes one instant only.
struct SessionEngine: Codable, Equatable {
    private(set) var current: SleepSession?
    private(set) var latest: SleepSession?
    private(set) var lastSample: DiagnosticEvent?
    private(set) var lastCharger: DiagnosticEvent?
    private(set) var unresolved: DiagnosticEvent?
    private(set) var candidate: DiagnosticEvent?
    private(set) var historyGap = false
    private var awaitingAssociation: [DiagnosticEvent] = []
    private var lastTime: Date?
    private var recentIDs: [UUID] = []

    func parking(at time: Date) -> String {
        guard let sample = lastSample, sample.timestamp == time else { return "Unknown" }
        switch sample.power?.state {
        case .charging, .full: return "Inferred parked"
        case .unplugged: return "Power disconnected"
        default: return "Unknown"
        }
    }

    mutating func gap(lifecycle: Bool) {
        historyGap = true
        if lifecycle {
            finishIncomplete()
            candidate = nil
            awaitingAssociation = []
        }
    }

    private mutating func finishIncomplete() {
        guard var session = current else { return }
        session.status = .incomplete
        latest = session
        current = nil
    }

    private mutating func start(_ event: DiagnosticEvent) {
        current = SleepSession(start: event, priorSample: lastSample,
                               bedtime: event.kind == .bedtime ? event : nil)
        if event.power == nil, let sample = lastSample, sample.timestamp == event.timestamp {
            current?.observe(sample)
        }
        candidate = nil
        awaitingAssociation = []
    }

    // Only an explicit distinction can turn a second Wind Down into a new evening.
    mutating func confirmEvening(_ id: UUID) {
        guard let event = candidate, event.id == id else { return }
        let later = awaitingAssociation
        finishIncomplete()
        // Never carry a later reading backward to the confirmed start.
        lastSample = nil
        start(event)
        if event.power != nil { lastSample = event }
        current?.observe(event)
        unresolved = nil
        for receipt in later { apply(receipt, distinctEvening: false) }
    }

    mutating func receive(_ event: DiagnosticEvent, distinctEvening: Bool = false) {
        guard !recentIDs.contains(event.id) else { return }
        recentIDs.append(event.id)
        if recentIDs.count > 200 { recentIDs.removeFirst() }

        if let lastTime, event.timestamp < lastTime {
            historyGap = true
            unresolved = event
            current?.uncertain = true
            candidate = nil
            awaitingAssociation = []
            return
        }
        lastTime = event.timestamp
        apply(event, distinctEvening: distinctEvening)
    }

    private mutating func apply(_ event: DiagnosticEvent, distinctEvening: Bool) {
        if candidate != nil && event.kind != .windDown {
            if awaitingAssociation.count == 100 {
                gap(lifecycle: true)
            } else {
                awaitingAssociation.append(event)
                if event.power != nil { lastSample = event }
                if event.kind == .connected || event.kind == .disconnected { lastCharger = event }
                return
            }
        }
        switch event.kind {
        case .windDown:
            if current == nil || distinctEvening {
                finishIncomplete()
                start(event)
            } else {
                awaitingAssociation = []
                candidate = event
                unresolved = event
                current?.uncertain = true
            }
        case .bedtime:
            if current == nil {
                start(event)
            } else if current?.bedtime == nil {
                current?.bedtime = event
            } else {
                unresolved = event
                current?.uncertain = true
            }
        case .wakeUp:
            guard current != nil else {
                unresolved = event
                if event.power != nil { lastSample = event }
                return
            }
            current?.observe(event)
            current?.end = event
            current?.status = .completed
            latest = current
            current = nil
        case .parkingReport:
            current?.report = event
        case .connected, .disconnected:
            lastCharger = event
        default: break
        }

        if event.power != nil {
            lastSample = event
            if candidate == nil { current?.observe(event) }
        }
    }
}
