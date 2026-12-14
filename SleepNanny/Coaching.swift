import Foundation

enum CoachingMode: String, Codable, CaseIterable {
    case active = "Active"
    case halfHour = "Delay 30 minutes"
    case hour = "Delay 1 hour"
    case silence = "Silence tonight"
    case skip = "Skip tonight"
    case suspend = "Suspend until resumed"
}

struct PauseInterval: Codable, Equatable {
    let id: UUID
    let mode: CoachingMode
    let start: Date
    var sessionID: UUID?
    var end: Date?
}

struct Coaching: Codable, Equatable {
    enum Effect: Equatable { case cancel, hold, request(String) }

    private(set) var pause: PauseInterval?
    private(set) var intervals: [PauseInterval] = []
    private(set) var anchor: UUID?
    private(set) var count = 0
    private(set) var lastRequest: Date?
    private(set) var identifier: String?
    private(set) var reason = "Waiting for a live Wind Down"
    private var evaluatedAt: Date?
    private var evaluatedID: UUID?
    var outcome: String?
    var mode: CoachingMode { pause?.mode ?? .active }

    func excludes(_ time: Date) -> Bool {
        if mode == .skip || mode == .suspend { return true }
        return intervals.contains {
            ($0.mode == .skip || $0.mode == .suspend) && $0.start <= time && time < ($0.end ?? .distantFuture)
        }
    }

    private mutating func endPause(at time: Date) {
        guard var previous = pause else { return }
        previous.end = time
        intervals.append(previous)
        if intervals.count > 100 { intervals.removeFirst() }
        pause = nil
    }

    mutating func change(_ mode: CoachingMode, id: UUID, at time: Date, session: UUID?) {
        endPause(at: time)
        if mode != .active {
            let duration: TimeInterval? = mode == .halfHour ? 1800 : mode == .hour ? 3600 : nil
            pause = PauseInterval(id: id, mode: mode, start: time, sessionID: session,
                                  end: duration.map { time.addingTimeInterval($0) })
        }
        reason = mode == .active ? "Resumed · awaiting fresh evidence" : mode.rawValue
    }

    mutating func expire(at time: Date) {
        if let end = pause?.end, time >= end { endPause(at: end) }
    }

    // A pause selected before the evening belongs to the first session it encounters.
    mutating func associate(_ session: SleepSession, distinct: Bool) {
        guard let pause, session.start.timestamp >= pause.start else { return }
        if pause.sessionID == nil {
            self.pause?.sessionID = session.id
        } else if distinct, pause.sessionID != session.id, pause.mode == .skip || pause.mode == .silence {
            endPause(at: session.start.timestamp)
        }
    }

    mutating func suppress(_ message: String) -> Effect {
        reason = message
        return .cancel
    }

    // Only live inputs can establish the anchor. No future notification is scheduled.
    mutating func decide(session: SleepSession?, gap: Bool, live: DiagnosticEvent?,
                         now: Date, ready: Bool, fresh: PowerReading.State?) -> Effect {
        guard evaluatedAt.map({ now >= $0 }) ?? true, pause.map({ now >= $0.start }) ?? true else {
            return suppress("Clock uncertain")
        }
        expire(at: now)
        evaluatedAt = now
        guard !gap, let session, !session.uncertain, session.bedtime == nil,
              session.start.kind == .windDown, session.status == .open else {
            anchor = nil
            return suppress(gap ? "History gap · coaching paused" : "No unambiguous Wind Down window")
        }
        guard let event = live else {
            return suppress(mode == .active ? "No live input · no replay" : mode.rawValue)
        }
        guard event.timestamp <= now, event.timestamp >= session.start.timestamp else {
            return suppress("Timing uncertain")
        }
        if evaluatedID == event.id { return .hold }
        evaluatedID = event.id
        let initial = event.kind == .windDown && event.id == session.id
        if initial && anchor == session.id { return .hold }
        if initial {
            anchor = session.id
            count = 0
            lastRequest = nil
        }
        guard ready else { return suppress("Notification permission unavailable") }
        guard mode == .active else { return suppress(mode.rawValue) }
        guard anchor == session.id else { return suppress("No live Wind Down anchor") }
        let elapsed = now.timeIntervalSince(session.start.timestamp)
        guard elapsed <= 1200 else { return suppress("20-minute window closed") }
        if event.kind == .connected { return suppress("Charger reported · coaching suppressed") }
        guard initial || event.kind == .powerSample || event.kind == .disconnected else {
            return suppress("No fresh power sample")
        }
        guard let observed = event.power?.state, observed != .unknown, observed == fresh else {
            return suppress("Power unknown or conflicting")
        }
        guard observed == .unplugged else { return suppress("Connected power · silent") }
        guard count < 3 else { return suppress("Reminder limit reached") }
        guard initial || event.timestamp.timeIntervalSince(session.start.timestamp) >= 600 else {
            reason = "Waiting for a fresh sample at 10 minutes"
            return .hold
        }
        if let lastRequest, now.timeIntervalSince(lastRequest) < 600 {
            reason = "Minimum spacing · no request"
            return .hold
        }
        count += 1
        lastRequest = now
        let id = "SleepNanny.parking.\(session.id.uuidString).\(count)"
        identifier = id
        outcome = "Request reserved · delivery unknown"
        reason = "Fresh unplugged observation"
        return .request(id)
    }
}
