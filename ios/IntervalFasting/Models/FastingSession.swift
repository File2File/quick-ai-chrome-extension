import Foundation

/// A single completed or in-progress fasting session.
struct FastingSession: Identifiable, Codable, Hashable {
    let id: UUID
    /// The protocol that was targeted when the fast started.
    let protocolName: String
    /// The goal duration in seconds.
    let goalDuration: TimeInterval
    let startDate: Date
    /// `nil` while the fast is still running.
    var endDate: Date?

    init(id: UUID = UUID(),
         protocolName: String,
         goalDuration: TimeInterval,
         startDate: Date,
         endDate: Date? = nil) {
        self.id = id
        self.protocolName = protocolName
        self.goalDuration = goalDuration
        self.startDate = startDate
        self.endDate = endDate
    }

    var isActive: Bool { endDate == nil }

    /// Planned moment the goal is reached.
    var goalDate: Date { startDate.addingTimeInterval(goalDuration) }

    /// Elapsed fasting time, measured against `now` for active fasts.
    func elapsed(asOf now: Date = Date()) -> TimeInterval {
        let end = endDate ?? now
        return max(0, end.timeIntervalSince(startDate))
    }

    /// Progress toward the goal in the range 0...1.
    func progress(asOf now: Date = Date()) -> Double {
        guard goalDuration > 0 else { return 0 }
        return min(1, elapsed(asOf: now) / goalDuration)
    }

    /// Whether the goal was reached by the time the fast ended (or now).
    func reachedGoal(asOf now: Date = Date()) -> Bool {
        elapsed(asOf: now) >= goalDuration
    }
}
