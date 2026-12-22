import Foundation

enum QueryToken: Equatable {
    /// A name, a number or `$time` with what follows it.
    case word(String)
    case text(String, Query.Modifiers)
    /// An operator, a parenthesis or a comma.
    case symbol(String)

    /// The tokens of a text, or nil if there is something else in it.
    static func tokens(of text: String) -> [QueryToken]? {
        let text = Array(text)
        var result: [QueryToken] = [], index = 0
        func isPartOfWord(_ character: Character) -> Bool { character.isLetter || character.isNumber || "_$.-+*:".contains(character) }
        while index < text.count {
            let character = text[index]
            if character.isWhitespace {
                index += 1
            } else if character == "\"" || character == "'" {
                var value = ""
                index += 1
                while index < text.count, text[index] != character {
                    if text[index] == "\\", index + 1 < text.count { index += 1 }
                    value.append(text[index])
                    index += 1
                }
                guard index < text.count else { return nil }
                index += 1
                var modifiers: Query.Modifiers = []
                while index < text.count, text[index].isLetter {
                    switch text[index] {
                    case "c": modifiers.insert(.ignoresCase)
                    case "d": modifiers.insert(.ignoresDiacritics)
                    case "w": modifiers.insert(.words)
                    default: return nil
                    }
                    index += 1
                }
                result.append(.text(value, modifiers))
            } else if isPartOfWord(character) {
                let start = index
                while index < text.count, isPartOfWord(text[index]) { index += 1 }
                result.append(.word(String(text[start..<index])))
            } else {
                let pair = String(text[index...].prefix(2))
                let symbol = ["==", "!=", "<=", ">=", "&&", "||"].contains(pair) ? pair : String(character)
                guard symbol.count == 2 || "<>(),!=".contains(symbol) else { return nil }
                result.append(.symbol(symbol))
                index += symbol.count
            }
        }
        return result
    }
}

struct QueryParser {
    private let tokens: [QueryToken], now: Date, calendar: Calendar
    private var index = 0

    init(tokens: [QueryToken], now: Date, calendar: Calendar) {
        (self.tokens, self.now, self.calendar) = (tokens, now, calendar)
    }

    var isAtEnd: Bool { index == tokens.count }

    private mutating func next() -> QueryToken? {
        guard index < tokens.count else { return nil }
        index += 1
        return tokens[index - 1]
    }

    /// Goes past a symbol if it is next.
    private mutating func skip(_ symbol: String) -> Bool {
        guard index < tokens.count, tokens[index] == .symbol(symbol) else { return false }
        index += 1
        return true
    }

    /// `&&` binds more than `||`.
    mutating func query() -> Query? {
        guard var result = conjunction() else { return nil }
        while skip("||") {
            guard let other = conjunction() else { return nil }
            result = .either(result, other)
        }
        return result
    }

    private mutating func conjunction() -> Query? {
        guard var result = term() else { return nil }
        while skip("&&") {
            guard let other = term() else { return nil }
            result = .both(result, other)
        }
        return result
    }

    private mutating func term() -> Query? {
        if skip("!") { return term().map(Query.not) }
        if skip("(") {
            guard let result = query(), skip(")") else { return nil }
            return result
        }
        guard case .word(let name)? = next() else { return nil }
        if name == "InRange" {
            guard skip("("), case .word(let attribute)? = next(), skip(","), let low = number(), skip(","), let high = number(), skip(")") else { return nil }
            return .range(attribute: attribute, low, high)
        }
        guard let first = name.first, first.isLetter || first == "_", case .symbol(let symbol)? = next(),
              let comparison = Query.Comparison(rawValue: symbol == "=" ? "==" : symbol),
              let value = value() else { return nil }
        if value.0 == .text("*") {
            switch comparison {
            case .equal: return .exists(attribute: name)
            case .notEqual: return .not(.exists(attribute: name))
            default: return nil
            }
        }
        return .compare(attribute: name, comparison, value.0, value.1)
    }

    private mutating func number() -> Double? {
        guard let value = value()?.0 else { return nil }
        switch value {
        case .number(let number): return number
        case .text(let text): return Double(text)
        case .list: return nil
        }
    }

    private mutating func value() -> (AttributeValue, Query.Modifiers)? {
        switch next() {
        case .text(let text, let modifiers): return (.text(text), modifiers)
        case .word(let word):
            if word == "*" { return (.text(word), []) }
            if word.hasPrefix("$time") { return time(word).map { (.number($0), []) } }
            if let number = Double(word) { return (.number(number), []) }
            return ["true": 1, "false": 0][word.lowercased()].map { (.number($0), []) }
        default: return nil
        }
    }

    /// `$time.now`, `$time.today`, `$time.this_week`, `$time.this_month` and `$time.this_year`, with an offset in their unit
    /// in parentheses, and `$time.iso(…)` with a date.
    private mutating func time(_ word: String) -> Double? {
        var argument: String?
        if skip("(") {
            switch next() {
            case .word(let text), .text(let text, _): argument = text
            default: return nil
            }
            guard skip(")") else { return nil }
        }
        if word == "$time.iso" {
            return argument.flatMap { ISO8601DateFormatter().date(from: $0) }?.timeIntervalSinceReferenceDate
        }
        guard let offset = argument.map({ Int($0) }) ?? 0 else { return nil }
        let unit: Calendar.Component
        switch word {
        case "$time", "$time.now": return now.timeIntervalSinceReferenceDate + Double(offset)
        case "$time.today": unit = .day
        case "$time.this_week": unit = .weekOfYear
        case "$time.this_month": unit = .month
        case "$time.this_year": unit = .year
        default: return nil
        }
        let start = calendar.dateInterval(of: unit, for: now)?.start ?? now
        return calendar.date(byAdding: unit, value: offset, to: start)?.timeIntervalSinceReferenceDate
    }
}
