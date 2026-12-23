import Foundation

/// The time of day of an alarm, and its days of the week: bit 0 is Monday, and bit 6 Sunday. Without any, it goes off once.
public struct AlarmTime: Codable, Equatable, Sendable {
    public var hour: UInt
    public var minute: UInt
    public var days: UInt

    public init(hour: UInt, minute: UInt, days: UInt = 0) { (self.hour, self.minute, self.days) = (hour, minute, days) }

    /// The next time after a date. If the clocks skip it that day, it is as much later.
    public func next(after date: Date, calendar: Calendar) -> Date? {
        guard hour < 24, minute < 60 else { return nil }
        func next(weekday: Int?) -> Date? {
            calendar.nextDate(after: date, matching: DateComponents(hour: Int(hour), minute: Int(minute), second: 0, weekday: weekday),
                              matchingPolicy: .nextTimePreservingSmallerComponents, repeatedTimePolicy: .first)
        }
        // For Foundation, Sunday is 1 and Monday 2.
        let weekdays = (0..<7).filter { days >> UInt($0) & 1 != 0 }.map { ($0 + 1) % 7 + 1 }
        return weekdays.isEmpty ? next(weekday: nil) : weekdays.compactMap(next).min()
    }
}
