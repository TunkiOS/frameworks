/// Whether text is a query: the words `true` and `false`, and comparisons of an attribute with a value, joined with `&&` and `||` and grouped
/// with parentheses, as the query expression syntax describes.
///
/// A comparison is a name, one of `==`, `!=`, `<`, `>`, `<=`, `>=`, and a value: quoted text (with letters such
/// as `c` and `d` after the closing quote), a number, or a word such as `$time.now(-3600)`. `InRange(name, a, b)`
/// is a comparison too. Either side may be the value, and `!` negates a group.
public enum QueryText {
    /// True for text that starts with a query. Empty text is none.
    // QUIRK: what follows a query that reads is ignored: `x == "a")` and `x == "a" AND y == 5` are taken, while
    // `x == "a" &&`, a bare name and `*` are not, and the word `true` alone is a query. Observed on macOS 27.0
    // through whether MDQueryCreate answers a query. Pinned by QueryTextTests and TestQueryText in Tests/main.m.
    public static func isValid(_ text: String) -> Bool {
        var parser = Parser(Array(text.unicodeScalars))
        return parser.expression()
    }

    private struct Parser {
        let text: [Unicode.Scalar]
        var at = 0

        init(_ text: [Unicode.Scalar]) { self.text = text }

        var atEnd: Bool { at >= text.count }
        var next: Unicode.Scalar? { atEnd ? nil : text[at] }

        mutating func skipSpace() {
            while let scalar = next, scalar.properties.isWhitespace { at += 1 }
        }

        mutating func take(_ word: String) -> Bool {
            let scalars = Array(word.unicodeScalars)
            guard at + scalars.count <= text.count, Array(text[at..<at + scalars.count]) == scalars else { return false }
            at += scalars.count
            return true
        }

        mutating func expression() -> Bool {
            guard term() else { return false }
            while true {
                skipSpace()
                guard take("&&") || take("||") else { return true }
                guard term() else { return false }
            }
        }

        mutating func term() -> Bool {
            skipSpace()
            if take("!") { return term() }
            if take("(") {
                guard expression() else { return false }
                skipSpace()
                return take(")")
            }
            let start = at
            if take("true") || take("false"), next.map({ !isWord($0) }) ?? true { return true }
            at = start
            return comparison()
        }

        mutating func comparison() -> Bool {
            guard operand() else { return false }
            if lastWasCall { return true }
            skipSpace()
            guard take("==") || take("!=") || take("<=") || take(">=") || take("<") || take(">") || take("=") else { return false }
            skipSpace()
            guard operand() else { return false }
            return true
        }

        var lastWasCall = false

        /// A quoted text with its modifiers, or a word: a name, a number, or a call with its arguments.
        mutating func operand() -> Bool {
            lastWasCall = false
            guard let first = next else { return false }
            if first == "\"" || first == "'" {
                at += 1
                while let scalar = next, scalar != first {
                    at += scalar == "\\" ? 2 : 1
                }
                guard take(String(first)) else { return false }
                while let scalar = next, scalar.properties.isAlphabetic { at += 1 }
                return true
            }
            let start = at
            while let scalar = next, isWord(scalar) { at += 1 }
            guard at > start else { return false }
            if next == "(" {
                var depth = 0
                while let scalar = next {
                    at += 1
                    if scalar == "(" { depth += 1 }
                    if scalar == ")" {
                        depth -= 1
                        if depth == 0 { break }
                    }
                }
                guard depth == 0 else { return false }
                lastWasCall = !String(String.UnicodeScalarView(text[start..<at])).hasPrefix("$")
            }
            return true
        }

        func isWord(_ scalar: Unicode.Scalar) -> Bool {
            scalar.properties.isAlphabetic || scalar.properties.numericType != nil || "_.$*-+:".unicodeScalars.contains(scalar)
        }
    }
}
