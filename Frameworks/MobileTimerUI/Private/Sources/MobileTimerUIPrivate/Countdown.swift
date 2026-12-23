/// What a ring for a timer is doing.
public struct Countdown: Equatable {
    public enum State: Int { case stopped, running, paused }
    public enum Change { case none, begin, hold, goOn, end }

    public private(set) var state = State.stopped
    public var remaining = 0.0
    public var duration = 0.0

    public init() {}

    /// Where the bar ends, in degrees from the right. The whole ring begins and ends at the top.
    public static func angle(_ value: Double, of total: Double) -> Double { (total > 0 ? min(max(value / total, 0), 1) * 360 : 0) - 90 }

    public mutating func start() -> Change {
        state = .running
        return .begin
    }
    public mutating func pause() -> Change {
        guard state == .running else { return .none }
        state = .paused
        return .hold
    }
    public mutating func resume() -> Change {
        defer { state = .running }
        return state == .paused ? .goOn : state == .stopped ? .begin : .none
    }
    public mutating func stop() -> Change {
        state = .stopped
        return .end
    }
}
