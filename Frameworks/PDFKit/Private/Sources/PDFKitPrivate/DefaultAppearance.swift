/// The font and the color of a text, as an annotation names them: operators of a content stream, such as
/// "/Helvetica 12 Tf 0 g".
public struct DefaultAppearance: Equatable, Sendable {
    public var fontName: String
    public var fontSize: Double
    /// One component for gray, three for red, green and blue, or four for cyan, magenta, yellow and black.
    public var color: [Double]

    public init(fontName: String, fontSize: Double, color: [Double] = [0]) {
        (self.fontName, self.fontSize, self.color) = (fontName, fontSize, color)
    }

    /// Reads the operators, and takes a font of 12 points and black for what is missing.
    public init(_ text: String) {
        self.init(fontName: "Helvetica", fontSize: 12)
        var operands: [Substring] = []
        for word in text.split(whereSeparator: \.isWhitespace) {
            let numbers = operands.compactMap { Double($0) }
            switch word {
            case "Tf":
                if operands.count >= 2, let size = Double(operands[operands.count - 1]), let name = operands.dropLast().last, name.hasPrefix("/") {
                    (fontName, fontSize) = (String(name.dropFirst()), size)
                }
            case "g" where numbers.count == 1, "rg" where numbers.count == 3, "k" where numbers.count == 4: color = numbers
            default:
                operands.append(word)
                continue
            }
            operands = []
        }
    }

    public var text: String {
        let colorOperator = [1: "g", 3: "rg", 4: "k"][color.count] ?? "g"
        return (["/" + fontName, Self.format(fontSize), "Tf"] + color.map { color.count == 1 ? Self.format($0) : Self.format($0, isPadded: true) } + [colorOperator]).joined(separator: " ")
    }

    // QUIRK: the parts of a color have three decimals, while other numbers have as many as they need. Observed on macOS 27.0, and
    // pinned by "appearances".
    /// A number without an exponent, which content streams don't have.
    private static func format(_ value: Double, isPadded: Bool = false) -> String {
        guard value.isFinite else { return "0" }
        let scale = 1000
        let thousandths = Int((min(abs(value), 1e9) * Double(scale)).rounded())
        var result = String(thousandths / scale)
        if thousandths % scale != 0 || isPadded {
            var fraction = String(String(thousandths % scale + scale).dropFirst())
            while !isPadded && fraction.last == "0" { fraction.removeLast() }
            result += "." + fraction
        }
        return value < 0 && thousandths > 0 ? "-" + result : result
    }
}
