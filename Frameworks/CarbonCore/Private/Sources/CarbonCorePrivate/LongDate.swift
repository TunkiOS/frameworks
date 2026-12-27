// The Date, Time and Measurement Utilities' long dates: their record of
// fourteen numbers, whether its fields make sense, and changing one of them.

import GraphiteCore

public struct LongDate: Equatable, Sendable {

    public static let fieldCount = 14

    /// The numbers of the fields.
    public enum Field: Int, CaseIterable, Sendable {
        case era, year, month, day, hour, minute, second, dayOfWeek, dayOfYear, weekOfYear, half
    }

    /// The bit that keeps dates to those that 32 bits of seconds have.
    public static let smallDates: UInt32 = 1 << 31

    /// What changing a field comes to.
    public enum Change: Int16, Sendable {
        case done = 1, badField = 2, outOfRange = 7
    }

    public var fields: [Int16]

    /// The fields as a record has them, the last three of which mean nothing.
    public init(fields: [Int16]) { self.fields = Array((fields + Array(repeating: 0, count: Self.fieldCount)).prefix(Self.fieldCount)) }

    public init(_ date: MacDate) {
        let parts = date.longParts
        self.init(fields: [parts.era, parts.year, parts.month, parts.day, parts.hour, parts.minute, parts.second,
                           parts.dayOfWeek, parts.dayOfYear, parts.weekOfYear, parts.pm])
    }

    public subscript(field: Field) -> Int16 {
        get { fields[field.rawValue] }
        set { fields[field.rawValue] = newValue }
    }

    /// The moment, by the year, month, day and time.
    public var date: MacDate {
        MacDate(DateParts(year: self[.year], month: self[.month], day: self[.day], hour: self[.hour], minute: self[.minute], second: self[.second]))
    }

    private func isValid(_ field: Field, smallDates: Bool) -> Bool {
        let value = Int(self[field]), year = Int(self[.year])
        switch field {
        case .era: return value == 0 || value == -1
        case .year: return !smallDates || (0 ... Int64(UInt32.max)).contains(date.seconds)
        case .month: return (1 ... 12).contains(value)
        case .day: return (1 ... DateText.days(inMonth: Int(self[.month]), of: year)).contains(value)
        case .hour: return (0 ... 23).contains(value)
        case .minute, .second: return (0 ... 59).contains(value)
        case .dayOfWeek: return (1 ... 7).contains(value)
        case .dayOfYear: return (1 ... 337 + DateText.days(inMonth: 2, of: year)).contains(value)
        case .weekOfYear: return (1 ... 53).contains(value)
        case .half: return (0 ... 1).contains(value)
        }
    }

    /// The last field of those that the flags name that makes no sense, or nil.
    public func invalidField(checking flags: UInt32) -> Field? {
        Field.allCases.last { flags & 1 << UInt32($0.rawValue) != 0 && !isValid($0, smallDates: flags & Self.smallDates != 0) }
    }

    /// Changes one field by one, or to a value where the step is 0. A date that makes no sense then stays as it was.
    public static func change(_ date: inout MacDate, _ number: Int, by step: Int, to value: Int16, checking flags: UInt32) -> Change {
        guard let field = Field(rawValue: number) else { return .badField }
        var long = LongDate(date)
        let before = long[field], after = step == 0 ? value : before &+ Int16(step.signum())
        var changed = date
        switch field {
        case .era:
            return .badField
        case .half:
            // The other half of the day.
            let wanted = step == 0 ? value : 1 - before
            guard (0 ... 1).contains(wanted) else { return .outOfRange }
            changed.seconds += Int64(wanted - before) * 43200
        case .dayOfWeek, .dayOfYear, .weekOfYear:
            long[field] = after
            guard long.isValid(field, smallDates: false) else { return .outOfRange }
            changed.seconds += Int64(after - before) * (field == .weekOfYear ? 7 : 1) * 86400
        default:
            long[field] = after
            guard long.invalidField(checking: 1 << UInt32(field.rawValue) | 1 << UInt32(Field.day.rawValue) | flags & 0x7F) == nil else { return .outOfRange }
            changed = long.date
        }
        if flags & smallDates != 0, !(0 ... Int64(UInt32.max)).contains(changed.seconds) { return .outOfRange }
        date = changed
        return .done
    }
}
