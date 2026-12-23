import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// The layout of one month in a calendar view: a header with the month's name and buttons to move,
/// a row of weekday names, and six rows of seven days.
///
/// Sizes were measured on Mac Catalyst 27.0: the view is between 280 and 391 points wide, and its
/// height grows with its width, 0.7125 points for each point, from 303.5 points at the narrowest,
/// rounded up to half a point.
public struct CalendarGrid: Equatable, Sendable {
    /// The narrowest and widest a calendar view is.
    public static let minimumWidth: CGFloat = 280
    public static let maximumWidth: CGFloat = 391
    /// The header's height.
    public static let headerHeight: CGFloat = 56
    /// The weekday row's height.
    public static let weekdayHeight: CGFloat = 24
    /// The number of rows of days shown, whatever the month.
    public static let rows = 6
    /// The number of days in a week.
    public static let columns = 7

    /// The size a calendar view takes for a width it is offered.
    public static func size(fittingWidth width: CGFloat) -> CGSize {
        let w = min(max(width.isFinite ? width : maximumWidth, minimumWidth), maximumWidth)
        let height = (0.7125 * w + 104) * 2
        return CGSize(width: w, height: (height - 1e-9).rounded(.up) / 2)
    }

    /// The month's first day's weekday, 1 for Sunday as in the Gregorian calendar.
    public var firstWeekdayOfMonth: Int
    /// The weekday the calendar's weeks start on.
    public var firstWeekday: Int
    /// How many days the month has.
    public var days: Int

    /// Makes the layout of a month.
    public init(firstWeekdayOfMonth: Int, firstWeekday: Int, days: Int) {
        self.firstWeekdayOfMonth = firstWeekdayOfMonth
        self.firstWeekday = firstWeekday
        self.days = max(0, days)
    }

    /// Makes the layout of a month of a calendar, nil when the calendar cannot place it.
    public init?(year: Int, month: Int, era: Int? = nil, calendar: Calendar) {
        var components = DateComponents()
        components.era = era
        components.year = year
        components.month = month
        components.day = 1
        guard let first = calendar.date(from: components),
              let range = calendar.range(of: .day, in: .month, for: first) else { return nil }
        self.init(firstWeekdayOfMonth: calendar.component(.weekday, from: first), firstWeekday: calendar.firstWeekday, days: range.count)
    }

    /// How many empty places come before the first day in its week.
    public var leadingBlanks: Int { ((firstWeekdayOfMonth - firstWeekday) % 7 + 7) % 7 }

    /// The row and column of a day of the month, counted from 1; nil for a day the month lacks.
    public func place(ofDay day: Int) -> (row: Int, column: Int)? {
        guard day >= 1, day <= days else { return nil }
        let index = leadingBlanks + day - 1
        return (index / Self.columns, index % Self.columns)
    }

    /// The day at a row and column, nil for an empty place.
    public func day(row: Int, column: Int) -> Int? {
        guard row >= 0, row < Self.rows, column >= 0, column < Self.columns else { return nil }
        let day = row * Self.columns + column - leadingBlanks + 1
        return day >= 1 && day <= days ? day : nil
    }

    /// The weekday shown in a column, 1 for Sunday.
    public func weekday(ofColumn column: Int) -> Int { (firstWeekday - 1 + column) % 7 + 1 }

    /// The rectangle of a row and column's day in `bounds`.
    public static func cellRect(row: Int, column: Int, in bounds: CGRect) -> CGRect {
        let width = bounds.width / CGFloat(columns)
        let top = bounds.minY + headerHeight + weekdayHeight
        let height = max(bounds.height - headerHeight - weekdayHeight, 0) / CGFloat(rows)
        return CGRect(x: bounds.minX + width * CGFloat(column), y: top + height * CGFloat(row), width: width, height: height)
    }

    /// The rectangle of a column's weekday name.
    public static func weekdayRect(column: Int, in bounds: CGRect) -> CGRect {
        let width = bounds.width / CGFloat(columns)
        return CGRect(x: bounds.minX + width * CGFloat(column), y: bounds.minY + headerHeight, width: width, height: weekdayHeight)
    }

    /// The row and column under a point, nil outside the days.
    public static func cell(at point: CGPoint, in bounds: CGRect) -> (row: Int, column: Int)? {
        let top = bounds.minY + headerHeight + weekdayHeight
        let height = max(bounds.height - headerHeight - weekdayHeight, 0) / CGFloat(rows)
        guard height > 0, bounds.width > 0, point.y >= top, point.x >= bounds.minX, point.x < bounds.maxX else { return nil }
        let row = Int((point.y - top) / height)
        let column = Int((point.x - bounds.minX) / (bounds.width / CGFloat(columns)))
        guard row < rows, column < columns else { return nil }
        return (row, column)
    }

    /// Which header button is under a point: -1 for the previous month, 1 for the next, nil for none.
    /// The buttons are 44 points square at the header's right end, the next one last.
    public static func headerButton(at point: CGPoint, in bounds: CGRect) -> Int? {
        guard point.y >= bounds.minY, point.y < bounds.minY + headerHeight else { return nil }
        if point.x >= bounds.maxX - 44 && point.x < bounds.maxX { return 1 }
        if point.x >= bounds.maxX - 88 && point.x < bounds.maxX - 44 { return -1 }
        return nil
    }

    /// The year and month `offset` months after a year and month.
    public static func month(_ month: Int, ofYear year: Int, movedBy offset: Int) -> (year: Int, month: Int) {
        let index = year * 12 + (month - 1) + offset
        let y = Int((Double(index) / 12).rounded(.down))
        return (y, index - y * 12 + 1)
    }
}
