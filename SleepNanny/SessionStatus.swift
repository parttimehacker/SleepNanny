import SwiftUI

struct SessionStatus: View {
    let engine: SessionEngine

    var body: some View {
        if let session = engine.current {
            Text("Open · \(session.phase)").font(.headline)
            summary(session)
        } else {
            Text("No open session")
        }
        if let session = engine.latest {
            Text("Latest · \(session.status.rawValue)").font(.headline)
            summary(session)
        }
        if let event = engine.unresolved {
            Text("Unmatched or ambiguous: \(event.kind.rawValue) · \(event.timestamp.formatted())")
        }
        if engine.historyGap {
            Text("Receipt history or clock gap. Earlier coverage is uncertain.")
        }
    }

    @ViewBuilder
    private func summary(_ session: SleepSession) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(session.start.kind.rawValue) · \(session.start.timestamp.formatted())")
            if session.start.kind == .bedtime { Text("Wind Down missing") }
            if let bedtime = session.bedtime, bedtime.id != session.id {
                Text("Bedtime · \(bedtime.timestamp.formatted())")
            }
            if let end = session.end { Text("Wake Up · \(end.timestamp.formatted())") }
            if session.status == .incomplete { Text("No matching Wake Up") }
            if session.suspended != true, let prior = session.priorSample, prior.timestamp < session.start.timestamp {
                Text("Prior sample · \(prior.power?.state.rawValue ?? "Unknown") · Historical only")
            }
            if let positive = session.positive {
                Text("Connected power observed · \(positive.timestamp.formatted())")
            }
            if session.unplugged != nil { Text("Disconnection observed · Removal unknown") }
            if session.report != nil { Text("User reported parking · Power assessed separately") }
            if session.excused == true { Text("Skipped interval · Excused") }
            if session.suspended == true { Text("Tracking suspended · Coverage gap") }
            if session.uncertain { Text("Boundary association uncertain") }
            if session.positive == nil && session.unplugged == nil { Text("Power evidence unknown") }
            Text("Coverage between samples unknown").foregroundStyle(.secondary)
        }
        .font(.subheadline)
        .privacySensitive()
    }
}
