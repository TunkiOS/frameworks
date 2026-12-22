// The markers of text lists. A marker format is text with one token in
// braces, such as "{decimal}" or "({lower-roman})": the token is replaced by
// the item's number in that style, or by a bullet character. The bullets and
// numbering styles are what the system's NSTextList gives (Mac Catalyst 27.0).

public enum TextListMarkers {
    /// The bullet each bullet token stands for.
    static let bullets: [String: String] = [
        "box": "\u{25AB}", "check": "\u{2713}", "circle": "\u{25E6}", "diamond": "\u{25C6}",
        "disc": "\u{2022}", "hyphen": "\u{2043}", "square": "\u{25AA}",
    ]

    /// The numbering tokens.
    static let numbering: Set<String> = [
        "decimal", "octal", "lower-hexadecimal", "upper-hexadecimal", "lower-alpha", "upper-alpha",
        "lower-latin", "upper-latin", "lower-roman", "upper-roman",
    ]

    /// The token of a format, without its braces, if it has one.
    static func token(in format: String) -> (token: String, range: Range<String.Index>)? {
        guard let open = format.firstIndex(of: "{"), let close = format[open...].firstIndex(of: "}") else { return nil }
        return (String(format[format.index(after: open)..<close]), open..<format.index(after: close))
    }

    /// Whether the format numbers its items.
    public static func isOrdered(_ format: String) -> Bool {
        guard let (token, _) = token(in: format) else { return false }
        return numbering.contains(token)
    }

    /// The marker of an item: the format with its token replaced. A format without a known token is its own marker.
    /// QUIRK: letters count a to z and then start again at a (27 is a); observed on Mac Catalyst 27.0 through NSTextList.marker(forItemNumber:), pinned by TextKitTests.
    public static func marker(format: String, number: Int) -> String {
        guard let (token, range) = token(in: format) else { return format }
        let text: String
        if let bullet = bullets[token] {
            text = bullet
        } else {
            switch token {
            case "decimal": text = String(number)
            case "octal": text = String(number, radix: 8)
            case "lower-hexadecimal": text = String(number, radix: 16)
            case "upper-hexadecimal": text = String(number, radix: 16).uppercased()
            case "lower-alpha", "lower-latin": text = letter(number)
            case "upper-alpha", "upper-latin": text = letter(number).uppercased()
            case "lower-roman": text = roman(number)
            case "upper-roman": text = roman(number).uppercased()
            default: return format
            }
        }
        var marker = format
        marker.replaceSubrange(range, with: text)
        return marker
    }

    private static func letter(_ number: Int) -> String {
        guard number > 0 else { return String(number) }
        let scalar = Unicode.Scalar(UInt8(97 + (number - 1) % 26))
        return String(Character(scalar))
    }

    private static func roman(_ number: Int) -> String {
        guard number > 0 else { return String(number) }
        let values: [(Int, String)] = [(1000, "m"), (900, "cm"), (500, "d"), (400, "cd"), (100, "c"), (90, "xc"),
                                       (50, "l"), (40, "xl"), (10, "x"), (9, "ix"), (5, "v"), (4, "iv"), (1, "i")]
        var rest = number
        var text = ""
        for (value, digits) in values {
            while rest >= value {
                text += digits
                rest -= value
            }
        }
        return text
    }
}
