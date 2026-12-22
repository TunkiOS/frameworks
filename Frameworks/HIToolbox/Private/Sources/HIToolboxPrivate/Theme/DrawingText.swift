import GraphiteAppearance

/// Where HIThemeDrawTextBox puts text's lines in its box, from the fields of
/// HIThemeTextInfo, over whatever measures the text.
///
/// Lines break where the text does and, past the box's width, at spaces.
/// With a truncation position the text is cut with an ellipsis to fit
/// `truncationMaxLines` lines (0 counts as 1). The lines stack from the top,
/// the middle or the bottom of the box by the vertical flushness, and each
/// sits at the left, the middle or the right by the horizontal one.
public struct ThemeTextLayout: Hashable, Sendable {

    /// A line and its baseline's start, `y` counted down from the box's top
    /// edge in the box's units.
    public struct Line: Hashable, Sendable {
        public var text: String
        public var x: Double
        public var baseline: Double

        public init(text: String, x: Double, baseline: Double) {
            self.text = text
            self.x = x
            self.baseline = baseline
        }
    }

    public var lines: [Line]
    /// Whether the text was cut to fit.
    public var isTruncated: Bool

    /// kHIThemeTextBoxOptionDontClip.
    public static let dontClip: UInt32 = 1 << 18

    /// - Parameters:
    ///   - text: the characters.
    ///   - x, y, width, height: the box, `y` its top.
    ///   - horizontal: kHIThemeTextHorizontalFlushLeft (0), Center (1) or
    ///     Right (2).
    ///   - vertical: kHIThemeTextVerticalFlushTop (0), Center (1) or Bottom
    ///     (2).
    ///   - truncation: kHIThemeTextTruncationNone (0), Middle (1) or End (2).
    ///   - maximumLines: the most lines truncated text keeps.
    ///   - lineHeight, ascent: the font's.
    ///   - measure: a string's width.
    public init(_ text: String, x: Double, y: Double, width: Double, height: Double, horizontal: UInt32, vertical: UInt32,
                truncation: UInt32, maximumLines: UInt32, lineHeight: Double, ascent: Double, measure: (String) -> Double) {
        let position: GraphiteAppearance.ThemeText.TruncationPosition? = switch truncation { case 0: nil; case 1: .middle; default: .end }
        var set = GraphiteAppearance.ThemeText.lines(text, width: width, measure: measure)
        var isTruncated = false
        if let position, !text.isEmpty {
            let count = max(1, Int(maximumLines))
            if count == 1 {
                // One line pays no attention to the text's own breaks.
                set = [text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline).joined(separator: " ")]
            } else if set.count > count {
                set = Array(set[..<(count - 1)]) + [set[(count - 1)...].joined(separator: " ")]
            }
            if let last = set.last, let cut = GraphiteAppearance.ThemeText.truncate(last, width: width, at: position, measure: measure) {
                set[set.count - 1] = cut
                isTruncated = true
            }
        }
        let room = height - Double(set.count) * lineHeight
        let top = y + (vertical == 1 ? (room / 2).rounded(.down) : vertical == 2 ? room : 0)
        lines = set.enumerated().map { index, line in
            let space = width - measure(line)
            let inset = horizontal == 1 ? (space / 2).rounded(.down) : horizontal == 2 ? space : 0
            return Line(text: line, x: x + inset, baseline: top + ascent + Double(index) * lineHeight)
        }
        self.isTruncated = isTruncated
    }
}
