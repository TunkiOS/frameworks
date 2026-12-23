import Foundation

/// The text forms of vectors and colors: "[1 2 3]" and "1 0.5 0.25 1".
public enum TextValues {
    /// The numbers in "[1 2 3]" or "1 2 3", up to the first thing that is neither a number nor a space.
    public static func numbers(in text: String) -> [CGFloat] {
        var rest = text.trimmingCharacters(in: .whitespacesAndNewlines)[...]
        if rest.first == "[" { rest = rest.dropFirst() }
        var numbers: [CGFloat] = []
        while true {
            rest = rest.drop { $0 == " " || $0 == "\t" || $0 == "\n" }
            let word = rest.prefix { $0.isNumber || "+-.eE".contains($0) }
            guard !word.isEmpty, let value = Double(word.hasPrefix(".") ? "0" + word : String(word)) else { return numbers }
            numbers.append(CGFloat(value))
            rest = rest.dropFirst(word.count)
        }
    }

    /// A number as the text forms write it: six digits at most.
    public static func format(_ value: CGFloat) -> String { String(format: "%g", Double(value)) }

    /// Numbers with a space between.
    public static func join(_ values: [CGFloat]) -> String { values.map(format).joined(separator: " ") }

    /// The components of "r g b a" text: none is black, one or two are gray (and alpha), three or more are a color.
    public static func colorComponents(in text: String) -> [CGFloat] {
        let v = numbers(in: text)
        switch v.count {
        case 0: return [0, 0, 0, 1]
        case 1, 2: return [v[0], v[0], v[0], v.count == 2 ? v[1] : 1]
        case 3: return [v[0], v[1], v[2], 1]
        default: return Array(v[0..<4])
        }
    }
}
