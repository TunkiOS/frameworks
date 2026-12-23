/// The course of a game activity: whether it runs, for how long it has, and what the player has reached in it.
public struct ActivityProgress: Sendable {
    /// The states, with the values of `GKGameActivityState`.
    @frozen public enum State: Int, Sendable { case initialized = 0, active = 1, paused = 2, ended = 4 }

    /// A score for a leaderboard.
    public struct Score: Equatable, Sendable {
        public var value: Int
        public var context: UInt
        public init(value: Int, context: UInt) {
            self.value = value
            self.context = context
        }
    }

    public private(set) var state = State.initialized
    /// Times are seconds from any fixed point.
    public private(set) var started: Double?
    public private(set) var resumed: Double?
    public private(set) var ended: Double?
    private var elapsed = 0.0

    /// The scores by leaderboard.
    public private(set) var scores: [String: Score] = [:]
    /// The percentage of each achievement.
    public private(set) var achievements: [String: Double] = [:]

    public init() {}

    /// Starts an activity that hasn't been started.
    public mutating func start(at time: Double) {
        guard state == .initialized else { return }
        (state, started, resumed) = (.active, time, time)
    }

    /// Stops the clock of an activity that runs.
    public mutating func pause(at time: Double) {
        guard state == .active else { return }
        elapsed = duration(at: time)
        state = .paused
    }

    /// Goes on with a paused activity.
    public mutating func resume(at time: Double) {
        guard state == .paused else { return }
        (state, resumed) = (.active, time)
    }

    /// Ends an activity that was started. Returns whether it did.
    public mutating func end(at time: Double) -> Bool {
        guard state == .active || state == .paused else { return false }
        elapsed = duration(at: time)
        (state, ended) = (.ended, time)
        return true
    }

    /// The time the activity has run, without its pauses.
    public func duration(at time: Double) -> Double {
        guard state == .active, let resumed else { return elapsed }
        return elapsed + max(0, time - resumed)
    }

    public mutating func setScore(_ score: Score, for leaderboard: String) { scores[leaderboard] = score }
    public mutating func removeScore(for leaderboard: String) { scores[leaderboard] = nil }

    /// Keeps the progress of an achievement, from 0 to 100 percent.
    public mutating func setProgress(_ percent: Double, for achievement: String) {
        achievements[achievement] = min(max(percent, 0), 100)
    }
    public mutating func removeProgress(for achievement: String) { achievements[achievement] = nil }
}
