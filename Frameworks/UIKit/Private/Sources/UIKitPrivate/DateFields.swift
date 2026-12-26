import Foundation

/// The fields of a compact date picker: its value written in the locale's short numeric format, cut into
/// the parts that can be edited, each a number or the half of the day, and the text between them.
public enum DateFields {
    /// What a part of the format is.
    public enum Part: Equatable, Sendable {
        /// A field, by its format pattern, such as "M", "dd", "y", "h", "HH", "mm" or "a".
        case field(String)
        /// Text between fields.
        case literal(String)
    }

    /// The modes, by their raw values in the picker.
    public enum Mode: Int, Sendable {
        case time = 0, date = 1, dateAndTime = 2, countDownTimer = 3, yearAndMonth = 4
    }

    /// The format a mode writes its value in.
    /// QUIRK: in the compact style the year and month mode shows the time, the count-down shows the date's hours
    /// and minutes followed by a space, and the date and time are joined by a comma and a space; observed with
    /// the en_US, en_GB and de_DE locales on Mac Catalyst 27.0, pinned by dateFields and runDateFieldTests.
    public static func format(mode: Mode, locale: Locale) -> String {
        let date = DateFormatter.dateFormat(fromTemplate: "yMd", options: 0, locale: locale) ?? "M/d/y"
        let time = DateFormatter.dateFormat(fromTemplate: "jmm", options: 0, locale: locale) ?? "h:mm a"
        switch mode {
        case .date: return date
        case .time, .yearAndMonth: return time
        case .dateAndTime: return date + ", " + time
        case .countDownTimer: return "H:mm "
        }
    }

    /// The parts of a format: runs of a pattern letter are fields, quoted and other text is literal, and
    /// literals next to each other are joined.
    public static func parts(of format: String) -> [Part] {
        var parts: [Part] = []
        func addLiteral(_ text: String) {
            guard !text.isEmpty else { return }
            if case let .literal(previous)? = parts.last {
                parts[parts.count - 1] = .literal(previous + text)
            } else {
                parts.append(.literal(text))
            }
        }
        let characters = Array(format)
        var index = 0
        while index < characters.count {
            let character = characters[index]
            if character == "'" {
                var end = index + 1
                var text = ""
                while end < characters.count {
                    if characters[end] == "'" {
                        if end + 1 < characters.count, characters[end + 1] == "'" { text.append("'"); end += 2; continue }
                        break
                    }
                    text.append(characters[end])
                    end += 1
                }
                addLiteral(index + 1 == end ? "'" : text)
                index = end + 1
            } else if character.isLetter, character.isASCII {
                var end = index
                while end < characters.count, characters[end] == character { end += 1 }
                parts.append(.field(String(characters[index..<end])))
                index = end
            } else {
                addLiteral(String(character))
                index += 1
            }
        }
        return parts
    }

    /// The calendar unit a field pattern edits, if any.
    public static func unit(of pattern: String) -> Calendar.Component? {
        switch pattern.first {
        case "y", "Y", "u": return .year
        case "M", "L": return .month
        case "d": return .day
        case "h", "H", "k", "K": return .hour
        case "m": return .minute
        case "a", "b", "B": return .hour
        default: return nil
        }
    }

    /// Whether a field pattern is the half of the day.
    public static func isPeriod(_ pattern: String) -> Bool { pattern.first == "a" || pattern.first == "b" || pattern.first == "B" }

    /// The most digits a number field takes before typing moves on.
    public static func maximumDigits(of pattern: String) -> Int {
        unit(of: pattern) == .year ? 4 : 2
    }

    /// The values a field goes through, with its step; the hour's depend on the clock the pattern uses.
    public static func range(of pattern: String, minuteInterval: Int) -> (low: Int, high: Int, step: Int) {
        switch pattern.first {
        case "y", "Y", "u": return (1, 9_999, 1)
        case "M", "L": return (1, 12, 1)
        case "d": return (1, 31, 1)
        case "h": return (1, 12, 1)
        case "K": return (0, 11, 1)
        case "k": return (1, 24, 1)
        case "H": return (0, 23, 1)
        case "m": return (0, 60 - max(minuteInterval, 1), max(minuteInterval, 1))
        default: return (0, 1, 1)
        }
    }

    /// The value a field takes when it is moved up or down by one of its steps from the one it has in a date, going
    /// round from the last to the first.
    public static func stepped(_ pattern: String, from parts: DateComponents, up: Bool, minuteInterval: Int) -> Int {
        let range = range(of: pattern, minuteInterval: minuteInterval)
        let hour = parts.hour ?? 0
        let value: Int
        switch pattern.first {
        case "h": value = hour % 12 == 0 ? 12 : hour % 12
        case "K": value = hour % 12
        case "k": value = hour == 0 ? 24 : hour
        case "H": value = hour
        case "y", "Y", "u": value = parts.year ?? 1
        case "M", "L": value = parts.month ?? 1
        case "d": value = parts.day ?? 1
        case "m": value = parts.minute ?? 0
        default: value = hour < 12 ? 0 : 1
        }
        // A minute between two steps goes to the next one that way.
        let count = (range.high - range.low) / range.step + 1
        let offset = value - range.low
        let place = up ? offset / range.step + 1 : (offset + range.step - 1) / range.step - 1
        return range.low + (place + count) % count * range.step
    }

    /// The value typed digits give a field, or nil when it is past the field's values.
    public static func typed(_ digits: String, pattern: String, minuteInterval: Int) -> Int? {
        guard let value = Int(digits) else { return nil }
        let range = range(of: pattern, minuteInterval: minuteInterval)
        if unit(of: pattern) == .year { return value >= 1 ? value : nil }
        guard value <= range.high else { return nil }
        return max(value, range.low)
    }

    /// The hour of the day a field's value gives, keeping the half of the day for a 12 hour field.
    public static func hourOfDay(_ value: Int, pattern: String, current: Int) -> Int {
        switch pattern.first {
        case "h": return value % 12 + (current >= 12 ? 12 : 0)
        case "K": return value + (current >= 12 ? 12 : 0)
        case "k": return value % 24
        default: return value
        }
    }
}
