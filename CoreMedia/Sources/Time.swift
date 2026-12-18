// Swift API for CMTime and CMTimeRange (initializers, properties, operators
// and the C header macros as functions) over Core Media's C functions.

extension CMTime {
    /// Creates a time from a duration in seconds, rounded to the given timescale.
    public init(seconds: Double, preferredTimescale: CMTimeScale) {
        self = CMTimeMakeWithSeconds(seconds, preferredTimescale: preferredTimescale)
    }

    /// Creates a time from a tick count and the number of ticks per second.
    public init(value: CMTimeValue, timescale: CMTimeScale) {
        self = CMTimeMake(value: value, timescale: timescale)
    }
}

extension CMTime {
    /// Whether the time is a usable value rather than an invalid placeholder.
    public var isValid: Bool { flags.contains(.valid) }
    /// Whether the time is positive infinity.
    public var isPositiveInfinity: Bool { isValid && flags.contains(.positiveInfinity) }
    /// Whether the time is negative infinity.
    public var isNegativeInfinity: Bool { isValid && flags.contains(.negativeInfinity) }
    /// Whether the time is valid but not yet known.
    public var isIndefinite: Bool { isValid && flags.contains(.indefinite) }

    /// Whether the time is a finite number (valid, not infinite, not indefinite).
    public var isNumeric: Bool {
        flags.intersection([.valid, .impliedValueFlagsMask]) == .valid
    }

    /// Whether the time is numeric and was rounded when it was computed.
    public var hasBeenRounded: Bool { isNumeric && flags.contains(.hasBeenRounded) }
    /// The time expressed in seconds.
    public var seconds: Double { CMTimeGetSeconds(self) }

    /// Returns this time expressed in another timescale, rounded by the given method.
    public func convertScale(_ newTimescale: Int32, method: CMTimeRoundingMethod) -> CMTime {
        CMTimeConvertScale(self, timescale: newTimescale, method: method)
    }
}

/// Function form of the `isValid` check.
public func CMTIME_IS_VALID(_ time: CMTime) -> Bool { time.isValid }
/// Whether the time is not valid.
public func CMTIME_IS_INVALID(_ time: CMTime) -> Bool { !time.isValid }
/// Function form of the `isPositiveInfinity` check.
public func CMTIME_IS_POSITIVEINFINITY(_ time: CMTime) -> Bool { time.isPositiveInfinity }
/// Function form of the `isNegativeInfinity` check.
public func CMTIME_IS_NEGATIVEINFINITY(_ time: CMTime) -> Bool { time.isNegativeInfinity }
/// Function form of the `isIndefinite` check.
public func CMTIME_IS_INDEFINITE(_ time: CMTime) -> Bool { time.isIndefinite }
/// Function form of the `isNumeric` check.
public func CMTIME_IS_NUMERIC(_ time: CMTime) -> Bool { time.isNumeric }
/// Function form of the `hasBeenRounded` check.
public func CMTIME_HAS_BEEN_ROUNDED(_ time: CMTime) -> Bool { time.hasBeenRounded }

extension CMTime {
    /// Sum of two times.
    public static func + (addend1: CMTime, addend2: CMTime) -> CMTime {
        CMTimeAdd(addend1, addend2)
    }

    /// Difference of two times.
    public static func - (minuend: CMTime, subtrahend: CMTime) -> CMTime {
        CMTimeSubtract(minuend, subtrahend)
    }
}

extension CMTime: Equatable, Comparable {
    /// Whether the first time is earlier than the second.
    public static func < (time1: CMTime, time2: CMTime) -> Bool { CMTimeCompare(time1, time2) < 0 }
    /// Whether the first time is earlier than or equal to the second.
    public static func <= (time1: CMTime, time2: CMTime) -> Bool { CMTimeCompare(time1, time2) <= 0 }
    /// Whether the first time is later than the second.
    public static func > (time1: CMTime, time2: CMTime) -> Bool { CMTimeCompare(time1, time2) > 0 }
    /// Whether the first time is later than or equal to the second.
    public static func >= (time1: CMTime, time2: CMTime) -> Bool { CMTimeCompare(time1, time2) >= 0 }
    /// Whether the two times compare equal.
    public static func == (time1: CMTime, time2: CMTime) -> Bool { CMTimeCompare(time1, time2) == 0 }
    /// Whether the two times compare unequal.
    public static func != (time1: CMTime, time2: CMTime) -> Bool { CMTimeCompare(time1, time2) != 0 }
}

@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, visionOS 1.0, *)
extension CMTime: Hashable {
    /// Equal times hash alike: a numeric time as its epoch and its value
    /// over its timescale in lowest terms (1/2 equals 2/4), any other by
    /// the flags that make it what it is.
    public func hash(into hasher: inout Hasher) {
        if isNumeric {
            var a = value.magnitude, b = UInt64(timescale.magnitude)
            while b != 0 { (a, b) = (b, a % b) }
            let divisor = Int64(max(a, 1))
            hasher.combine(epoch)
            hasher.combine(value / divisor)
            hasher.combine(Int64(timescale) / divisor)
        } else {
            hasher.combine(flags.intersection([.valid, .impliedValueFlagsMask]).rawValue)
        }
    }

    /// The hash as a single integer.
    public var hashValue: Int {
        var hasher = Hasher()
        hash(into: &hasher)
        return hasher.finalize()
    }
}

extension CMTimeRange {
    /// Creates the range that runs from a start time to an end time.
    public init(start: CMTime, end: CMTime) {
        self = CMTimeRangeFromTimeToTime(start: start, end: end)
    }

    /// Whether the range has a valid start and a valid, non-negative duration.
    public var isValid: Bool {
        start.isValid && duration.isValid && duration.epoch == 0 && duration.value >= 0
    }

    /// Whether the range is valid but its start or duration is not yet known.
    public var isIndefinite: Bool {
        isValid && (start.isIndefinite || duration.isIndefinite)
    }

    /// Whether the range is valid and has zero duration.
    public var isEmpty: Bool {
        isValid && duration == .zero
    }

    /// The time at which the range ends.
    public var end: CMTime { CMTimeRangeGetEnd(self) }

    /// The smallest range covering both ranges.
    public func union(_ otherRange: CMTimeRange) -> CMTimeRange {
        CMTimeRangeGetUnion(self, otherRange: otherRange)
    }

    /// The range both ranges share.
    public func intersection(_ otherRange: CMTimeRange) -> CMTimeRange {
        CMTimeRangeGetIntersection(self, otherRange: otherRange)
    }

    /// Whether the time lies within the range.
    public func containsTime(_ time: CMTime) -> Bool {
        CMTimeRangeContainsTime(self, time: time)
    }

    /// Whether the other range lies entirely within this one.
    public func containsTimeRange(_ range: CMTimeRange) -> Bool {
        CMTimeRangeContainsTimeRange(self, otherRange: range)
    }
}

/// Function form of the range's `isValid` check.
public func CMTIMERANGE_IS_VALID(_ range: CMTimeRange) -> Bool { range.isValid }
/// Whether the range is not valid.
public func CMTIMERANGE_IS_INVALID(_ range: CMTimeRange) -> Bool { !range.isValid }
/// Function form of the range's `isIndefinite` check.
public func CMTIMERANGE_IS_INDEFINITE(_ range: CMTimeRange) -> Bool { range.isIndefinite }
/// Function form of the range's `isEmpty` check.
public func CMTIMERANGE_IS_EMPTY(_ range: CMTimeRange) -> Bool { range.isEmpty }

extension CMTimeRange: Equatable {
    /// Whether the two ranges are equal.
    public static func == (range1: CMTimeRange, range2: CMTimeRange) -> Bool {
        CMTimeRangeEqual(range1, range2)
    }

    /// Whether the two ranges differ.
    public static func != (range1: CMTimeRange, range2: CMTimeRange) -> Bool {
        !CMTimeRangeEqual(range1, range2)
    }
}

@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, visionOS 1.0, *)
extension CMTimeRange: Hashable {
    /// Hashes the range from its start and duration.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(start)
        hasher.combine(duration)
    }

    /// The hash as a single integer.
    public var hashValue: Int {
        var hasher = Hasher()
        hash(into: &hasher)
        return hasher.finalize()
    }
}
