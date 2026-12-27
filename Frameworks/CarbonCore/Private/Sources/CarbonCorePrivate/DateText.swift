// The Date, Time and Measurement Utilities' text: dates and times as a Roman
// system for the United States writes and reads them.

import GraphiteCore

/// How long a date is written.
public enum DateLength: Int8, Sendable {
    case short = 0
    case long = 1
    case abbreviated = 2
}

/// How much what was read is as it was expected: bits, which add up.
public struct DateReadStatus: OptionSet, Sendable {
    public var rawValue: UInt16
    public init(rawValue: UInt16) { self.rawValue = rawValue }
    public static let hasMonthName = DateReadStatus(rawValue: 1)
    public static let hasMoreText = DateReadStatus(rawValue: 2)
    public static let otherSeparator = DateReadStatus(rawValue: 4)
    public static let otherOrder = DateReadStatus(rawValue: 8)
    public static let mixedSeparators = DateReadStatus(rawValue: 64)
    public static let notFound = DateReadStatus(rawValue: 0x8400)
    public static let invalid = DateReadStatus(rawValue: 0x8800)
}

public enum DateText {

    static let months = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
    static let weekdays = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]

    private static func twoDigits(_ number: Int16) -> String { (number < 10 ? "0" : "") + String(number) }

    // MARK: Writing

    /// A date, such as 1/31/92, Fri, Jan 31, 1992 or Friday, January 31, 1992.
    public static func date(_ date: MacDate, _ length: DateLength) -> String {
        let parts = date.parts
        if length == .short { return "\(parts.month)/\(parts.day)/\(twoDigits(abs(parts.year % 100)))" }
        let weekday = weekdays[Int(parts.dayOfWeek) - 1], month = months[Int(parts.month) - 1], size = length == .long ? 9 : 3
        return "\(weekday.prefix(size)), \(month.prefix(size)) \(parts.day), \(parts.year)"
    }

    /// A time, such as 1:05 PM or 1:05:09 PM.
    public static func time(_ date: MacDate, seconds: Bool) -> String {
        let parts = date.parts
        return "\((parts.hour + 11) % 12 + 1):\(twoDigits(parts.minute))\(seconds ? ":" + twoDigits(parts.second) : "") \(parts.hour < 12 ? "AM" : "PM")"
    }

    // MARK: Reading

    private enum Token: Equatable {
        case number(Int, digits: Int)
        case word(String)
        case separator(UInt8)
        case spaces
    }

    /// The text's parts, each with the place where it ends.
    private static func tokens(_ text: [UInt8]) -> [(token: Token, end: Int)] {
        var found: [(Token, Int)] = [], index = 0
        func run(_ isWanted: (UInt8) -> Bool) -> ArraySlice<UInt8> {
            let run = text[index...].prefix(while: isWanted)
            index = run.endIndex
            return run
        }
        let isDigit = { (byte: UInt8) in (0x30 ... 0x39).contains(byte) }
        let isLetter = { (byte: UInt8) in (0x41 ... 0x5A).contains(byte & 0xDF) }
        let isSpace = { (byte: UInt8) in byte == 0x20 || byte == 0x09 || byte == 0xCA }
        while index < text.count {
            let byte = text[index]
            if isDigit(byte) {
                let digits = run(isDigit)
                found.append((.number(Int(String(decoding: digits.prefix(9), as: UTF8.self)) ?? 0, digits: digits.count), index))
            } else if isLetter(byte) {
                found.append((.word(String(decoding: run(isLetter), as: UTF8.self).lowercased()), index))
            } else if isSpace(byte) {
                _ = run(isSpace)
                found.append((.spaces, index))
            } else {
                index += 1
                found.append((.separator(byte), index))
            }
        }
        return found
    }

    /// The number from 1 of the name that a word is, or starts with three letters or more.
    private static func number(of word: String, in names: [String]) -> Int? {
        guard word.count >= 3 else { return nil }
        return names.firstIndex { $0.lowercased().hasPrefix(word) }.map { $0 + 1 }
    }

    /// The days of a month.
    static func days(inMonth month: Int, of year: Int) -> Int {
        if month == 2 { return year % 4 == 0 && (year % 100 != 0 || year % 400 == 0) ? 29 : 28 }
        return [4, 6, 9, 11].contains(month) ? 30 : 31
    }

    /// The date at the start of a text, how much of the text it takes, and how it was written. What a date leaves out is
    /// today's. A year of two digits is the one nearest to this year.
    public static func readDate(_ text: [UInt8], today: MacDate = .now) -> (date: DateParts, length: Int, status: DateReadStatus) {
        var numbers: [(value: Int, digits: Int)] = [], month: Int?, daysFirst = false
        var separators: Set<UInt8> = [], pending: Set<UInt8> = [], end = 0
        let all = tokens(text)
        reading: for (index, item) in all.enumerated() {
            switch item.token {
            case .number(let value, let digits):
                guard numbers.count + (month == nil ? 0 : 1) < 3 else { break reading }
                // A number with a colon after it is of a time.
                if index + 1 < all.count, all[index + 1].token == .separator(UInt8(ascii: ":")) { break reading }
                numbers.append((value, digits))
            case .word(let word):
                if month == nil, numbers.count < 3, let found = number(of: word, in: months) {
                    month = found
                    daysFirst = !numbers.isEmpty
                } else if !numbers.isEmpty || month != nil || number(of: word, in: weekdays) == nil {
                    break reading
                }
            case .separator(let byte):
                pending.insert(byte)
                continue
            case .spaces:
                continue
            }
            if !numbers.isEmpty { separators.formUnion(pending) }
            pending = []
            end = item.end
        }

        let now = today.parts
        guard !numbers.isEmpty, month != nil || numbers.count > 1 else { return (now, 0, .notFound) }
        var status: DateReadStatus = [], day = numbers[0], year: (value: Int, digits: Int)?
        if month != nil {
            status.insert(.hasMonthName)
            if daysFirst { status.insert(.otherOrder) }
            year = numbers.count > 1 ? numbers[1] : nil
            if day.digits > 2 {
                (day, year) = (year ?? (1, 1), day)
                status.insert(.otherOrder)
            }
        } else {
            if numbers[0].digits > 2, numbers.count > 2 {
                (month, day, year) = (numbers[1].value, numbers[2], numbers[0])
                status.insert(.otherOrder)
            } else {
                (month, day, year) = (numbers[0].value, numbers[1], numbers.count > 2 ? numbers[2] : nil)
                if month! > 12, day.value <= 12 {
                    (month, day) = (day.value, (month!, 2))
                    status.insert(.otherOrder)
                }
            }
            if separators != [UInt8(ascii: "/")] { status.insert(.otherSeparator) }
            if separators.count > 1 { status.insert(.mixedSeparators) }
        }
        var wholeYear = year?.value ?? Int(now.year)
        if let year, year.digits <= 2 {
            let century = Int(now.year) / 100 * 100
            wholeYear = [-100, 0, 100].map { century + $0 + year.value }.min { abs($0 - Int(now.year)) < abs($1 - Int(now.year)) }!
        }
        if end < text.count { status.insert(.hasMoreText) }
        guard let wholeMonth = month, (1 ... 12).contains(wholeMonth), wholeYear <= 29940,
              (1 ... days(inMonth: wholeMonth, of: wholeYear)).contains(day.value) else { return (now, end, .invalid) }
        let date = MacDate(DateParts(year: Int16(wholeYear), month: Int16(wholeMonth), day: Int16(day.value)))
        return (date.parts, end, status)
    }

    /// The time at the start of a text, how much of the text it takes, and how it was written.
    public static func readTime(_ text: [UInt8]) -> (hour: Int16, minute: Int16, second: Int16, length: Int, status: DateReadStatus) {
        var numbers: [Int] = [], half: Int?, separators: Set<UInt8> = [], pending: UInt8?, end = 0
        reading: for item in tokens(text) {
            switch item.token {
            case .number(let value, _):
                guard numbers.isEmpty || pending != nil && numbers.count < 3 else { break reading }
                numbers.append(value)
                if numbers.count > 1, let pending { separators.insert(pending) }
                pending = nil
                end = item.end
            case .separator(let byte):
                guard !numbers.isEmpty, pending == nil, [UInt8(ascii: ":"), UInt8(ascii: "."), UInt8(ascii: "-")].contains(byte) else { break reading }
                pending = byte
            case .word(let word):
                if !numbers.isEmpty, ["am", "a", "pm", "p"].contains(word) {
                    half = word.hasPrefix("p") ? 12 : 0
                    end = item.end
                }
                break reading
            case .spaces:
                if pending != nil { break reading }
            }
        }
        guard !numbers.isEmpty else { return (0, 0, 0, 0, .notFound) }
        var status: DateReadStatus = end < text.count ? .hasMoreText : [], hour = numbers[0]
        if !separators.isEmpty, separators != [UInt8(ascii: ":")] { status.insert(.otherSeparator) }
        if separators.count > 1 { status.insert(.mixedSeparators) }
        if let half, (1 ... 12).contains(hour) { hour = hour % 12 + half }
        numbers += [0, 0]
        guard hour < 24, numbers[1] < 60, numbers[2] < 60 else { return (0, 0, 0, end, .invalid) }
        return (Int16(hour), Int16(numbers[1]), Int16(numbers[2]), end, status)
    }
}
