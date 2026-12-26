// The markers of text lists. A marker format is text with tokens in braces,
// such as "{decimal}" or "({lower-roman})": each token is replaced by the
// item's number in that style, or by a bullet character. What each token gives
// was read from the system's NSTextList on macOS 27.0.1 and Mac Catalyst 27.0,
// which agree, and is pinned by TextListTests.

enum TextListMarkers {
    /// The bullet each bullet token stands for.
    private static let bullets: [Substring: String] = [
        "box": "\u{25AB}", "check": "\u{2713}", "circle": "\u{25E6}", "diamond": "\u{25C6}",
        "disc": "\u{2022}", "hyphen": "\u{2043}", "square": "\u{25AA}", "none": "",
    ]

    /// A piece of a format: text as it stands, or what is between braces.
    private enum Piece {
        case text(Substring)
        case token(Substring)
    }

    /// The pieces of a format. A brace that is not closed holds the rest of the format.
    private static func pieces(of format: String) -> [Piece] {
        var pieces: [Piece] = []
        var rest = format[...]
        while let open = rest.firstIndex(of: "{") {
            pieces.append(.text(rest[..<open]))
            let inside = rest[rest.index(after: open)...]
            let close = inside.firstIndex(of: "}")
            pieces.append(.token(inside[..<(close ?? inside.endIndex)]))
            rest = close.map { inside[inside.index(after: $0)...] } ?? ""
        }
        return pieces + [.text(rest)]
    }

    /// Whether the format numbers its items: whether any of its tokens is not a bullet's.
    static func isOrdered(_ format: String) -> Bool {
        pieces(of: format).contains { if case .token(let token) = $0 { bullets[token] == nil } else { false } }
    }

    /// The marker of an item: the format with its tokens replaced. A format without one is its own marker.
    static func marker(format: String, number: Int) -> String {
        pieces(of: format).map {
            switch $0 {
            case .text(let text): String(text)
            case .token(let token): bullets[token] ?? numeral(token, number)
            }
        }.joined()
    }

    /// A number in a token's style.
    /// QUIRK: a token that names no style numbers in decimal; the bits of a negative number are what the octal and
    /// hexadecimal styles write. Observed on macOS 27.0.1 and Mac Catalyst 27.0, pinned by TextListTests.
    private static func numeral(_ token: Substring, _ number: Int) -> String {
        switch token {
        case "octal": String(UInt(bitPattern: number), radix: 8)
        case "lower-hexadecimal": String(UInt(bitPattern: number), radix: 16)
        case "upper-hexadecimal": String(UInt(bitPattern: number), radix: 16, uppercase: true)
        case "lower-alpha", "lower-latin": letter(number, first: "a")
        case "upper-alpha", "upper-latin": letter(number, first: "A")
        case "lower-roman": roman(number)
        case "upper-roman": roman(number).uppercased()
        default: String(number)
        }
    }

    /// QUIRK: letters start again after z (27 is a), and 0 and the numbers under it are the characters before a.
    /// Observed on macOS 27.0.1 and Mac Catalyst 27.0, pinned by TextListTests.
    private static func letter(_ number: Int, first: Unicode.Scalar) -> String {
        String(Character(Unicode.Scalar(UInt8(Int(first.value) + (number &- 1) % 26))))
    }

    /// QUIRK: numbers under 1 stay in decimal, and numerals start again after 3999: 4000 has none, 4001 is i. Observed on
    /// macOS 27.0.1 and Mac Catalyst 27.0, pinned by TextListTests.
    private static func roman(_ number: Int) -> String {
        guard number > 0 else { return String(number) }
        // The digit of each decimal place, written with the place's one, five and ten.
        let places: [(value: Int, one: String, five: String, ten: String)] = [(1000, "m", "", ""), (100, "c", "d", "m"), (10, "x", "l", "c"), (1, "i", "v", "x")]
        return places.map { place in
            let digit = number % 4000 / place.value % 10
            return switch digit {
            case 9: place.one + place.ten
            case 5...8: place.five + String(repeating: place.one, count: digit - 5)
            case 4: place.one + place.five
            default: String(repeating: place.one, count: digit)
            }
        }.joined()
    }
}
