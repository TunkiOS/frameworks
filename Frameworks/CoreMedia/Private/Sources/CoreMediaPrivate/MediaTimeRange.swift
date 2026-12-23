import Foundation

/// The times from a start up to, but without, an end.
public struct MediaTimeRange: Sendable, Equatable {
    public var start: MediaTime
    public var duration: MediaTime

    /// A range as it is, without a check.
    public init(uncheckedStart start: MediaTime, duration: MediaTime) { (self.start, self.duration) = (start, duration) }

    /// A range, which is invalid if the duration has an epoch.
    public init(start: MediaTime, duration: MediaTime) {
        self = duration.epoch == 0 ? MediaTimeRange(uncheckedStart: start, duration: duration) : .invalid
    }

    /// The range between two times, which is invalid if they aren't in order or are of different epochs.
    public init(from start: MediaTime, to end: MediaTime) {
        guard end.compare(start) >= 0, !(start.isNumeric && end.isNumeric && start.epoch != end.epoch) else { self = .invalid; return }
        self.init(uncheckedStart: start, duration: Self.distance(from: start, to: end))
    }

    public static let invalid = MediaTimeRange(uncheckedStart: .invalid, duration: .invalid)
    public static let zero = MediaTimeRange(uncheckedStart: .zero, duration: .zero)

    /// Whether the range has a start and a duration that isn't negative.
    public var isValid: Bool { start.isValid && duration.isValid && duration.epoch == 0 && duration.value >= 0 }
    /// The end, which is invalid if the duration has an epoch.
    public var end: MediaTime { duration.epoch == 0 ? start + duration : .invalid }

    /// The time between two, which has no epoch.
    private static func distance(from start: MediaTime, to end: MediaTime) -> MediaTime {
        var distance = end - start
        distance.epoch = 0
        return distance
    }
}

// MARK: - Sets of times

extension MediaTimeRange {
    public func isEqual(to other: MediaTimeRange) -> Bool { start.compare(other.start) == 0 && duration.compare(other.duration) == 0 }

    /// Whether a time is at or after the start, and before the end. A range without a valid end has none.
    public func contains(_ time: MediaTime) -> Bool {
        guard start.isValid, time.isValid, time.compare(start) >= 0 else { return false }
        return time.compare(end) < 0
    }

    public func contains(_ other: MediaTimeRange) -> Bool {
        guard start.epoch == other.start.epoch, contains(other.start) else { return false }
        return other.end.compare(end) <= 0 && other.end.compare(start) >= 0
    }

    /// The least range that has both, with what is between them.
    public func union(_ other: MediaTimeRange) -> MediaTimeRange {
        guard start.epoch == other.start.epoch else { return .invalid }
        let start = MediaTime.minimum(start, other.start)
        return MediaTimeRange(uncheckedStart: start, duration: Self.distance(from: start, to: .maximum(end, other.end)))
    }

    /// The times in both ranges, or an empty range at 0 if there are none.
    public func intersection(_ other: MediaTimeRange) -> MediaTimeRange {
        guard start.epoch == other.start.epoch else { return .invalid }
        let start = MediaTime.maximum(start, other.start), end = MediaTime.minimum(end, other.end)
        guard start.compare(end) < 0 else { return .zero }
        return MediaTimeRange(uncheckedStart: start, duration: Self.distance(from: start, to: end))
    }
}

// MARK: - Times and ranges

extension MediaTimeRange {
    /// The nearest time in the range, or its end.
    public func clamp(_ time: MediaTime) -> MediaTime {
        let end = end
        guard isValid, start.isNumeric, duration.compare(.zero) > 0, time.isValid else { return .invalid }
        if time.kind == .indefinite { return time }
        return time.compare(start) <= 0 ? start : time.compare(end) >= 0 ? end : time
    }

    /// The time in the range that is a whole number of durations away.
    public func fold(_ time: MediaTime) -> MediaTime {
        guard start.isNumeric, duration.isNumeric, duration.value != 0, time.isNumeric else { return .invalid }
        var offset = time - start
        let sum = offset + duration
        guard sum.isNumeric, let whole = offset.value(in: sum.scale)?.value, let period = duration.value(in: sum.scale)?.value, period != 0
        else { return .invalid }
        offset = MediaTime(value: whole % period, scale: sum.scale, flags: sum.flags, epoch: offset.epoch)
        if offset.compare(.zero) < 0, period > 0 { offset.value += period }
        if offset.epoch == 0 { offset.epoch = duration.epoch }
        return offset + start
    }

    /// A duration, made longer or shorter as one range is to be another.
    public func mapDuration(_ time: MediaTime, to target: MediaTimeRange) -> MediaTime {
        guard time.epoch == 0, canMap(to: target), time.isValid else { return .invalid }
        return duration.compare(target.duration) == 0 ? time : time.multiplied(by: target.duration.seconds / duration.seconds)
    }

    /// The time in another range that is as far into it as a time is into this one.
    public func map(_ time: MediaTime, to target: MediaTimeRange) -> MediaTime {
        guard canMap(to: target), time.isValid else { return .invalid }
        guard time.isNumeric else { return time }
        guard time.epoch == start.epoch else { return .invalid }
        if isEqual(to: target) { return time }
        return mapDuration(Self.distance(from: start, to: time), to: target) + target.start
    }

    private func canMap(to target: MediaTimeRange) -> Bool {
        start.isNumeric && target.start.isNumeric && isValid && target.isValid && duration.compare(.zero) > 0
            && target.duration.compare(.zero) > 0 && duration.isNumeric == target.duration.isNumeric
    }
}

/// How the times of one range become those of another.
public struct MediaTimeMapping: Sendable, Equatable {
    public var source: MediaTimeRange
    public var target: MediaTimeRange
    public init(source: MediaTimeRange, target: MediaTimeRange) { (self.source, self.target) = (source, target) }
}

// MARK: - Descriptions

extension MediaTime: CustomStringConvertible {
    public var description: String {
        switch kind {
        case .invalid: return "{INVALID}"
        case .indefinite: return "{INDEFINITE}"
        case .positiveInfinity: return "{+INFINITY}"
        case .negativeInfinity: return "{-INFINITY}"
        case .numeric:
            let rounded = flags.contains(.rounded) ? ", rounded" : "", epoch = epoch == 0 ? "" : ", epoch=\(epoch)"
            return "{\(value)/\(scale) = \(String(format: "%.3f", seconds))\(rounded)\(epoch)}"
        }
    }
}

extension MediaTimeRange: CustomStringConvertible {
    public var description: String { "{\(start), \(duration)}" }
}

extension MediaTimeMapping: CustomStringConvertible {
    public var description: String { "{\(source), \(target)}" }
}
