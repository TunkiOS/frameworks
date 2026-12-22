/// A range of times: from `start`, included, to `start + duration`, left out.
public struct MovieTimeRange: Equatable, Sendable {
    public var start: MovieTime
    public var duration: MovieTime

    public init(uncheckedStart start: MovieTime, duration: MovieTime) {
        self.start = start
        self.duration = duration
    }

    /// A range counted in the units of its start. A duration that cannot be converted, or
    /// a start with no units, leaves both as they are.
    public init(start: MovieTime, duration: MovieTime) {
        self.start = start
        self.duration = start.isNumeric && duration.isNumeric ? duration.scaled(to: start.scale) : duration
    }

    public var end: MovieTime { start + duration }

    public func contains(_ time: MovieTime) -> Bool {
        time.isNumeric && start.isNumeric && time >= start && time < end
    }

    /// The smallest range that covers both, in the units of this one's start.
    public func union(_ other: MovieTimeRange) -> MovieTimeRange {
        let first = min(start, other.start).scaled(to: start.scale)
        return MovieTimeRange(start: first, duration: max(end, other.end) - first)
    }

    /// The part both cover, in the units of this one's start, or an empty range at zero.
    public func intersection(_ other: MovieTimeRange) -> MovieTimeRange {
        let first = max(start, other.start), last = min(end, other.end)
        guard first < last else { return MovieTimeRange(uncheckedStart: .zero, duration: .zero) }
        let converted = first.scaled(to: start.scale)
        return MovieTimeRange(start: converted, duration: last - converted)
    }
}
