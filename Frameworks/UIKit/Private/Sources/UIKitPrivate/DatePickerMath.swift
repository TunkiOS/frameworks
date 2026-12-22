/// The date arithmetic of a date picker, in seconds since a reference date.
public struct DateRange: Equatable {
    /// The date as set, before limits apply.
    public var raw: Double
    /// The earliest date, if any.
    public var minimum: Double?
    /// The latest date, if any.
    public var maximum: Double?

    /// Makes a range around a date.
    public init(raw: Double, minimum: Double? = nil, maximum: Double? = nil) {
        self.raw = raw
        self.minimum = minimum
        self.maximum = maximum
    }

    /// The date shown: the set date moved inside the limits, or the set date itself when the limits cross.
    /// QUIRK: limits apply when the date is read, so the date set comes back once they allow it, and a minimum above the maximum leaves the date as set; observed on Mac Catalyst 27.0, pinned by dateRange.
    public var value: Double {
        if let minimum, let maximum, minimum > maximum { return raw }
        var value = raw
        if let minimum, value < minimum { value = minimum }
        if let maximum, value > maximum { value = maximum }
        return value
    }
}

/// Minute intervals, rounding and count-down durations.
public enum DatePickerMath {
    /// The longest count-down: 23 hours and 59 minutes.
    public static let longestCountDown = 23.0 * 3600 + 59 * 60

    /// Whether a minute interval is allowed: from 1 to 30, dividing an hour evenly.
    /// QUIRK: an interval that is not allowed is ignored and the old one kept; observed with 0, 7 and 60 on Mac Catalyst 27.0, pinned by datePickerMath.
    public static func isValidMinuteInterval(_ interval: Int) -> Bool {
        interval >= 1 && interval <= 30 && 60 % interval == 0
    }

    /// How many seconds to take off a time whose minute is a number to land on the interval; the seconds stay.
    /// QUIRK: with an interval of 30, 17 minutes 13 seconds past the hour reads back as 13 seconds past it; observed on Mac Catalyst 27.0, pinned by datePickerMath.
    public static func secondsToRoundDown(minute: Int, interval: Int) -> Double {
        guard interval > 1 else { return 0 }
        return Double(minute % interval) * 60
    }

    /// A count-down duration kept from 0 to 23:59, in whole steps of the minute interval.
    public static func countDown(_ duration: Double, interval: Int) -> Double {
        guard duration.isFinite, duration > 0 else { return 0 }
        let step = Double(max(interval, 1)) * 60
        let clamped = min(duration, longestCountDown)
        return (clamped / step).rounded(.down) * step
    }
}
