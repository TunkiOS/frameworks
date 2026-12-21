import Foundation

/// The dates a date picker accepts: any, or between optional limits.
public struct DateRange: Equatable {
    /// The earliest date, or none.
    public var earliest: Date?
    /// The latest date, or none.
    public var latest: Date?

    /// Makes a range; with no limits every date is accepted.
    public init(earliest: Date? = nil, latest: Date? = nil) {
        self.earliest = earliest
        self.latest = latest
    }

    /// The date brought inside the limits: the latest caps it after the earliest lifts it.
    ///
    /// QUIRK: a date picker given a date outside its limits keeps the nearest limit, and keeps a date inside them to within a microsecond; observed on macOS 27.0.1 through NSDatePicker.dateValue, pinned by DatePickerTests.
    public func clamped(_ date: Date) -> Date {
        var result = date
        if let earliest, result < earliest { result = earliest }
        if let latest, result > latest { result = latest }
        return result
    }
}
