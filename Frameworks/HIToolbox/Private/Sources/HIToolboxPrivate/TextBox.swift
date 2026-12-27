// Text drawn once in a rectangle, as MLTE's text box calls do, and text cut
// to what one single-byte encoding holds. Measuring is the caller's.

import GraphiteAppearance
import GraphiteCore

/// The lines of a text box, each with its place from the box's top left.
public struct TextBox: Sendable {
    public struct Line: Equatable, Sendable {
        public var text: String
        public var left: Int
        public var top: Int

        public init(text: String, left: Int, top: Int) {
            self.text = text
            self.left = left
            self.top = top
        }
    }

    public let lines: [Line]
    /// The smallest rectangle around the lines, from the box's top left.
    public let left: Int
    public let width: Int
    public let height: Int

    /// Lines broken to a width if they wrap, and set flush by a fraction: 0
    /// for the left, 1 for the right.
    public init(_ text: String, width room: Int, wraps: Bool, flushness: Double, lineHeight: Int, measure: (String) -> Double) {
        let broken = GraphiteAppearance.ThemeText.lines(text, width: wraps ? Double(room) : nil, measure: measure)
        let widths = broken.map { Int(measure($0).rounded(.up)) }
        let share = min(max(flushness, 0), 1)
        lines = broken.indices.map { index in
            Line(text: broken[index], left: Int((Double(room - widths[index]) * share).rounded()), top: index * lineHeight)
        }
        left = lines.map(\.left).min() ?? 0
        width = (zip(lines, widths).map { $0.left + $1 }.max() ?? 0) - left
        height = lines.count * lineHeight
    }
}

/// Mac OS Roman for text a caller wants in one encoding.
public enum SingleEncodingText {
    /// The text up to its first character Mac OS Roman lacks. Text that
    /// starts with such a character is all converted, a question mark for
    /// each: no other encoding is known here.
    public static func roman(_ text: String) -> [UInt8] {
        let characters = text.map { MacRoman.encode(String($0)) }
        let run = characters.prefix { $0 != nil }
        guard run.isEmpty else { return run.flatMap { $0 ?? [] } }
        return characters.flatMap { $0 ?? [UInt8(ascii: "?")] }
    }
}
