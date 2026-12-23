/// A value in an image's properties, apart from any framework's classes.
public enum PropertyValue: Equatable, Sendable {
    /// A whole number.
    case integer(Int)
    /// A number with a fraction.
    case real(Double)
    /// Text.
    case text(String)
    /// Yes or no.
    case flag(Bool)
    /// Bytes that have no meaning here.
    case bytes([UInt8])
    /// Values in order.
    case list([PropertyValue])
    /// Values by name.
    case table([String: PropertyValue])

    /// The value as a number, when it is one or is text of one, "3/2" included.
    public var number: Double? {
        switch self {
        case .integer(let value): return Double(value)
        case .real(let value): return value
        case .flag(let value): return value ? 1 : 0
        case .text(let text):
            let parts = text.split(separator: "/", omittingEmptySubsequences: false)
            if parts.count == 2, let top = Double(parts[0]), let bottom = Double(parts[1]) { return bottom == 0 ? nil : top / bottom }
            return Double(text)
        default: return nil
        }
    }

    /// The value as a whole number, when it is within reach of one.
    public var whole: Int? { number.flatMap { $0.isFinite && abs($0) < 9e15 ? Int($0) : nil } }

    /// The values of a list, or the value itself as the only one.
    public var elements: [PropertyValue] { if case .list(let values) = self { values } else { [self] } }

    /// The value as the text that metadata holds; nil for bytes, lists and tables.
    public var plainText: String? {
        switch self {
        case .integer(let value): return String(value)
        // QUIRK: a number with a fraction is written with six decimals. Observed on macOS 27.0; the public test pins it.
        case .real(let value): return value.fixed(6)
        case .text(let text): return text
        case .flag(let value): return value ? "True" : "False"
        default: return nil
        }
    }
}

/// An image's properties: dictionaries by their names, and what belongs to the image itself under "".
public typealias PropertyGroups = [String: [String: PropertyValue]]

extension Double {
    /// The number with a set count of decimals.
    func fixed(_ decimals: Int) -> String {
        guard isFinite, abs(self) < 1e12 else { return String(self) }
        var scale = 1
        for _ in 0..<decimals { scale *= 10 }
        let units = Int((abs(self) * Double(scale)).rounded())
        let fraction = String(units % scale)
        let sign = self < 0 && units != 0 ? "-" : ""
        return sign + String(units / scale) + "." + String(repeating: "0", count: decimals - fraction.count) + fraction
    }
}
