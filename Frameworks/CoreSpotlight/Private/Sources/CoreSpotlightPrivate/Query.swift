import Foundation

/// A predicate on the attributes of items, from the text that a search is made with: `title == "ab*"c && pageCount > 3`.
public indirect enum Query: Equatable, Sendable {
    public enum Comparison: String, Sendable {
        case equal = "==", notEqual = "!=", less = "<", greater = ">", lessOrEqual = "<=", greaterOrEqual = ">="
    }

    /// How texts are compared.
    public struct Modifiers: OptionSet, Sendable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public static let ignoresCase = Modifiers(rawValue: 1), ignoresDiacritics = Modifiers(rawValue: 2), words = Modifiers(rawValue: 4)
    }

    case compare(attribute: String, Comparison, AttributeValue, Modifiers)
    /// Whether an item has an attribute.
    case exists(attribute: String)
    case range(attribute: String, Double, Double)
    case both(Query, Query)
    case either(Query, Query)
    case not(Query)

    /// Reads a query. It is nil if it isn't one. `$time` is relative to `now`.
    public init?(_ text: String, now: Date = Date(), calendar: Calendar = .current) {
        guard let tokens = QueryToken.tokens(of: text) else { return nil }
        var parser = QueryParser(tokens: tokens, now: now, calendar: calendar)
        guard let query = parser.query(), parser.isAtEnd else { return nil }
        self = query
    }

    /// Whether an item with these attributes is found.
    public func matches(_ attributes: [String: AttributeValue]) -> Bool {
        switch self {
        case .both(let first, let second): return first.matches(attributes) && second.matches(attributes)
        case .either(let first, let second): return first.matches(attributes) || second.matches(attributes)
        case .not(let query): return !query.matches(attributes)
        case .exists(let name): return !(attributes[name]?.elements.isEmpty ?? true)
        case .range(let name, let low, let high):
            return attributes[name]?.elements.contains { if case .number(let number) = $0 { low <= number && number <= high } else { false } } ?? false
        case .compare(let name, .notEqual, let value, let modifiers):
            return !Query.compare(attribute: name, .equal, value, modifiers).matches(attributes)
        case .compare(let name, let comparison, let value, let modifiers):
            return attributes[name]?.elements.contains { Query.holds($0, comparison, value, modifiers) } ?? false
        }
    }

    private static func holds(_ left: AttributeValue, _ comparison: Comparison, _ right: AttributeValue, _ modifiers: Modifiers) -> Bool {
        switch (left, right) {
        case (.text(let text), .text(let pattern)):
            if comparison == .equal { return TextPattern(pattern, modifiers).matches(text) }
            return holds(TextPattern.fold(text, modifiers), comparison, TextPattern.fold(pattern, modifiers))
        case (.number(let first), .number(let second)): return holds(first, comparison, second)
        // A quoted number is compared with a number, and a number with a text of digits.
        case (.number(let number), .text(let text)): return Double(text).map { holds(number, comparison, $0) } ?? false
        case (.text(let text), .number(let number)): return Double(text).map { holds($0, comparison, number) } ?? false
        default: return false
        }
    }

    private static func holds<T: Comparable>(_ left: T, _ comparison: Comparison, _ right: T) -> Bool {
        switch comparison {
        case .equal: return left == right
        case .notEqual: return left != right
        case .less: return left < right
        case .greater: return left > right
        case .lessOrEqual: return left <= right
        case .greaterOrEqual: return left >= right
        }
    }
}

/// A text in which `*` stands for any characters.
struct TextPattern {
    /// The parts between the stars.
    private let parts: [[Character]]
    private let modifiers: Query.Modifiers

    init(_ pattern: String, _ modifiers: Query.Modifiers) {
        self.modifiers = modifiers
        parts = Self.fold(pattern, modifiers).split(separator: "*", omittingEmptySubsequences: false).map(Array.init)
    }

    static func fold(_ text: String, _ modifiers: Query.Modifiers) -> String {
        var options: String.CompareOptions = []
        if modifiers.contains(.ignoresCase) { options.insert(.caseInsensitive) }
        if modifiers.contains(.ignoresDiacritics) { options.insert(.diacriticInsensitive) }
        return options.isEmpty ? text : text.folding(options: options, locale: nil)
    }

    static func words(_ text: String) -> [String] { text.split { !$0.isLetter && !$0.isNumber }.map(String.init) }

    func matches(_ text: String) -> Bool {
        let text = Self.fold(text, modifiers)
        guard modifiers.contains(.words) else { return matches(Array(text)) }
        // The words of the pattern are to be found one after the other.
        let wanted = parts.map { String($0) }.joined(separator: "*").split { !$0.isLetter && !$0.isNumber && $0 != "*" }
            .map { TextPattern(String($0), []) }
        let words = Self.words(text)
        guard !wanted.isEmpty, wanted.count <= words.count else { return false }
        return (0...words.count - wanted.count).contains { start in
            wanted.indices.allSatisfy { wanted[$0].matches(words[start + $0]) }
        }
    }

    private func matches(_ text: [Character]) -> Bool {
        guard parts.count > 1 else { return text == parts[0] }
        let first = parts[0], last = parts[parts.count - 1]
        guard text.count >= first.count + last.count, text.starts(with: first), text.suffix(last.count).elementsEqual(last) else { return false }
        // The parts between are found as early as they can be.
        var rest = text[first.count..<(text.count - last.count)]
        for part in parts.dropFirst().dropLast() where !part.isEmpty {
            guard let start = rest.indices.first(where: { rest[$0...].starts(with: part) }) else { return false }
            rest = rest[(start + part.count)...]
        }
        return true
    }
}
