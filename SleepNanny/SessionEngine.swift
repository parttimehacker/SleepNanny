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
    var excused: Bool?
    var suspended: Bool?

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
    // Optional storage keeps pre-coaching checkpoint payloads decodable.
    private var storedCoaching: Coaching?
    var coaching: Coaching {
        get { storedCoaching ?? Coaching() }
        set { storedCoaching = newValue }
    }

    mutating func changeMode(_ mode: CoachingMode, id: UUID, at time: Date) {
        coaching.change(mode, id: id, at: time, session: current?.id)
        markException()
    }

    private mutating func markException() {
        if coaching.mode == .skip { current?.excused = true }
        if coaching.mode == .suspend { current?.suspended = true }
    }

    private mutating func track(_ event: DiagnosticEvent) {
        guard !coaching.excludes(event.timestamp) else { return }
        current?.observe(event)
    }

    mutating func evaluate(_ event: DiagnosticEvent?, at time: Date, ready: Bool,
                           fresh: PowerReading.State?) -> Coaching.Effect {
        if let event, recentIDs.last != event.id {
            return coaching.suppress("Superseded input")
        }
        let session = current
        let gap = historyGap
        return coaching.decide(session: session, gap: gap, live: event, now: time, ready: ready, fresh: fresh)
    }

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
        if let session = current, coaching.pause != nil {
            coaching.associate(session, distinct: !historyGap && event.kind == .windDown && candidate == nil)
            markException()
        }
        if event.power == nil, let sample = lastSample, sample.timestamp == event.timestamp {
            track(sample)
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
        track(event)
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
            track(event)
            current?.end = event
            current?.status = .completed
            latest = current
            current = nil
        case .parkingReport:
            if !coaching.excludes(event.timestamp) { current?.report = event }
        case .connected, .disconnected:
            lastCharger = event
        default: break
        }

        if event.power != nil {
            lastSample = event
            if candidate == nil { track(event) }
        }
    }
}
