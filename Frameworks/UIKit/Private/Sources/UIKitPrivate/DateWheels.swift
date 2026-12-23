import Foundation

/// The wheels of a date picker in the wheels style: which columns a mode and locale show, the titles of
/// their rows, the rows a date puts in the middle, and the date the middle rows make.
public struct DateWheels: Sendable {
    /// What a column chooses.
    public enum Kind: Equatable, Sendable {
        /// The month of the year.
        case month
        /// The day of the month.
        case day
        /// The year.
        case year
        /// A whole day, named by weekday, month and day, for the date and time mode.
        case date
        /// The hour, on a 12 or 24 hour clock.
        case hour
        /// The minute, in steps of the minute interval.
        case minute
        /// Before or after noon, on a 12 hour clock.
        case period
        /// The hours of a count-down.
        case countDownHours
        /// The minutes of a count-down, in steps of the minute interval.
        case countDownMinutes
    }

    /// The modes, by their raw values in the picker.
    public enum Mode: Int, Sendable {
        case time = 0, date = 1, dateAndTime = 2, countDownTimer = 3, yearAndMonth = 4
    }

    /// The rows of every column but the count-down hours and the half of the day: the values that repeat
    /// follow each other again and again, so that the wheel seems to go round.
    /// QUIRK: the month, day, year, date, hour and minute columns have 10000 rows, the count-down hours 24 and the
    /// half of the day 2; a repeating column starts near its middle, the date column's middle row is today and
    /// the year column's rows are the years from 1; observed on Mac Catalyst 27.0, pinned by dateWheelRows and
    /// runDateWheelTests.
    public static let wheelRows = 10_000
    /// The row of the date column that is the reference day.
    public static let dateReach = wheelRows / 2

    public let mode: Mode
    public let calendar: Calendar
    public let locale: Locale
    public let minuteInterval: Int
    /// The middle day of the date column, at the start of its day.
    public let referenceDay: Date
    /// The columns, in the order the locale writes them.
    public let columns: [Kind]

    /// The wheels of a mode. The calendar carries the time zone; the reference date, today, centers the date column.
    public init(mode: Mode, calendar: Calendar, locale: Locale, minuteInterval: Int, reference: Date) {
        self.mode = mode
        var calendar = calendar
        calendar.locale = locale
        self.calendar = calendar
        self.locale = locale
        self.minuteInterval = max(minuteInterval, 1)
        referenceDay = calendar.startOfDay(for: reference)
        columns = DateWheels.columns(mode: mode, locale: locale)
    }

    /// Whether the locale writes times on a 12 hour clock.
    public static func usesTwelveHours(locale: Locale) -> Bool {
        (DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: locale) ?? "h").contains("a")
    }

    /// The columns of a mode, ordered as the locale's date and time formats order their fields.
    public static func columns(mode: Mode, locale: Locale) -> [Kind] {
        func ordered(_ template: String, _ fields: [(Character, Kind)]) -> [Kind] {
            let format = DateFormatter.dateFormat(fromTemplate: template, options: 0, locale: locale) ?? template
            let positions = fields.map { field in (format.firstIndex(of: field.0).map { format.distance(from: format.startIndex, to: $0) } ?? Int.max, field.1) }
            return positions.sorted { $0.0 < $1.0 }.map(\.1)
        }
        let twelve = usesTwelveHours(locale: locale)
        let time = twelve ? ordered("hma", [("h", .hour), ("m", .minute), ("a", .period)]) : [.hour, .minute]
        switch mode {
        case .time: return time
        case .date: return ordered("MMMMdy", [("M", .month), ("d", .day), ("y", .year)])
        case .yearAndMonth: return ordered("MMMMy", [("M", .month), ("y", .year)])
        case .dateAndTime: return [.date] + time
        case .countDownTimer: return [.countDownHours, .countDownMinutes]
        }
    }

    private var twelveHours: Bool { DateWheels.usesTwelveHours(locale: locale) }

    /// The values a column goes through before they repeat; nil for a column that does not repeat.
    public func cycle(of kind: Kind) -> Int? {
        switch kind {
        case .month: return calendar.maximumRange(of: .month)?.count ?? 12
        case .day: return calendar.maximumRange(of: .day)?.count ?? 31
        case .hour: return twelveHours ? 12 : 24
        case .minute, .countDownMinutes: return 60 / minuteInterval
        case .year, .date, .period, .countDownHours: return nil
        }
    }

    /// The rows of a column.
    public func rowCount(of kind: Kind) -> Int {
        switch kind {
        case .period: return 2
        case .countDownHours: return 24
        default: return DateWheels.wheelRows
        }
    }

    /// The value a row stands for: its place in the cycle, or the row itself for a column that does not repeat.
    public func value(of kind: Kind, row: Int) -> Int {
        guard let cycle = cycle(of: kind), cycle > 0 else { return row }
        return ((row % cycle) + cycle) % cycle
    }

    /// The row near the middle of a repeating column that stands for a value; the row itself elsewhere.
    public func row(of kind: Kind, value: Int) -> Int {
        guard let cycle = cycle(of: kind), cycle > 0 else { return value }
        return (DateWheels.wheelRows / 2 / cycle) * cycle + value
    }

    /// The text of a row.
    public func title(of kind: Kind, row: Int, today: Date? = nil) -> String {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        let row = value(of: kind, row: row)
        switch kind {
        case .month:
            let names = formatter.standaloneMonthSymbols ?? []
            return names.indices.contains(row) ? names[row] : "\(row + 1)"
        case .day: return "\(row + 1)"
        case .year: return "\(row + 1)"
        case .date:
            let day = calendar.date(byAdding: .day, value: row - DateWheels.dateReach, to: referenceDay) ?? referenceDay
            if let today, calendar.isDate(day, inSameDayAs: today) {
                // The locale's word for the current day, measured against the day given rather than the
                // system clock, so the row reads the same on every platform and at any time.
                var relative = Date.AnchoredRelativeFormatStyle(anchor: day, presentation: .named, unitsStyle: .wide,
                                                                locale: locale, calendar: calendar,
                                                                capitalizationContext: .beginningOfSentence)
                relative.allowedFields = [.day]
                return relative.format(day)
            }
            formatter.setLocalizedDateFormatFromTemplate("EEEMMMd")
            return formatter.string(from: day)
        case .hour: return twelveHours ? "\(row + 1)" : String(format: "%02d", row)
        case .minute: return String(format: "%02d", row * minuteInterval)
        case .period: return row == 0 ? formatter.amSymbol : formatter.pmSymbol
        case .countDownHours: return "\(row)"
        case .countDownMinutes: return "\(row * minuteInterval)"
        }
    }

    /// The row of each column that shows a date; minutes between steps show the step below.
    public func rows(for date: Date) -> [Int] {
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let hour = parts.hour ?? 0
        return columns.map { kind in
            switch kind {
            case .month: return row(of: kind, value: (parts.month ?? 1) - 1)
            case .day: return row(of: kind, value: (parts.day ?? 1) - 1)
            case .year: return min(max((parts.year ?? 1) - 1, 0), DateWheels.wheelRows - 1)
            case .date:
                let days = calendar.dateComponents([.day], from: referenceDay, to: calendar.startOfDay(for: date)).day ?? 0
                return min(max(days + DateWheels.dateReach, 0), DateWheels.wheelRows - 1)
            case .hour: return row(of: kind, value: twelveHours ? (hour + 11) % 12 : hour)
            case .minute: return row(of: kind, value: (parts.minute ?? 0) / minuteInterval)
            case .period: return hour < 12 ? 0 : 1
            case .countDownHours, .countDownMinutes: return 0
            }
        }
    }

    /// The rows of each column that show a count-down of a length.
    public func rows(forCountDown duration: Double) -> [Int] {
        let minutes = Int(max(duration, 0)) / 60
        return columns.map { kind in
            switch kind {
            case .countDownHours: return min(minutes / 60, 23)
            case .countDownMinutes: return row(of: kind, value: (minutes % 60) / minuteInterval)
            default: return 0
            }
        }
    }

    /// The date the rows make, the fields no column shows taken from a date; a day past the end of its
    /// month becomes the month's last day.
    public func date(rows: [Int], keeping base: Date) -> Date {
        var parts = calendar.dateComponents([.era, .year, .month, .day, .hour, .minute, .second], from: base)
        var day: Date?
        var hour12: Int?
        var pm: Bool?
        for (kind, wheelRow) in zip(columns, rows) {
            let row = value(of: kind, row: wheelRow)
            switch kind {
            case .month: parts.month = row + 1
            case .day: parts.day = row + 1
            case .year: parts.year = row + 1
            case .date: day = calendar.date(byAdding: .day, value: row - DateWheels.dateReach, to: referenceDay)
            case .hour: if twelveHours { hour12 = row + 1 } else { parts.hour = row }
            case .minute: parts.minute = row * minuteInterval
            case .period: pm = row == 1
            case .countDownHours, .countDownMinutes: break
            }
        }
        if let day {
            let picked = calendar.dateComponents([.era, .year, .month, .day], from: day)
            parts.era = picked.era
            parts.year = picked.year
            parts.month = picked.month
            parts.day = picked.day
        }
        if twelveHours, hour12 != nil || pm != nil {
            let current = parts.hour ?? 0
            let hour = (hour12 ?? ((current + 11) % 12 + 1)) % 12
            parts.hour = hour + ((pm ?? (current >= 12)) ? 12 : 0)
        }
        if let month = parts.month, let year = parts.year, let wanted = parts.day {
            var first = DateComponents()
            first.era = parts.era
            first.year = year
            first.month = month
            first.day = 1
            if let start = calendar.date(from: first), let days = calendar.range(of: .day, in: .month, for: start) {
                parts.day = min(wanted, days.upperBound - 1)
            }
        }
        return calendar.date(from: parts) ?? base
    }

    /// The count-down length the rows make, in seconds.
    public func countDown(rows: [Int]) -> Double {
        var minutes = 0
        for (kind, row) in zip(columns, rows) {
            if kind == .countDownHours { minutes += row * 60 }
            if kind == .countDownMinutes { minutes += value(of: kind, row: row) * minuteInterval }
        }
        return Double(minutes * 60)
    }
}
