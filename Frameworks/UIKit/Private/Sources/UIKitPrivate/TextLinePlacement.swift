// Where a laid out line stands in its fragment, for text that runs either
// way: the indents, the alignment and the white space at the line's end.

/// The place of a line of text across the fragment it is in.
public struct TextLinePlacement: Equatable, Sendable {
    /// Where the left end of the line's text goes, the white space at its end left out.
    public var origin: Double
    /// The left edge and the width of the room the line uses, the padding at both ends included.
    public var usedStart, usedWidth: Double

    /// The room a paragraph's line has between its indents, in a fragment.
    /// - Parameters:
    ///   - fragment: the fragment's width.
    ///   - padding: the padding at each end of it.
    ///   - indent: the indent of the side the paragraph starts from.
    ///   - tailIndent: where the line ends: from the start when positive, and before the far end when not.
    public static func room(fragment: Double, padding: Double, indent: Double, tailIndent: Double) -> Double {
        let width = fragment - 2 * padding
        return max((tailIndent > 0 ? min(tailIndent, width) : width + tailIndent) - indent, 0)
    }

    /// Places a line.
    ///
    /// The white space at the line's end takes no part in the alignment and hangs past the text, on the left of a line
    /// whose paragraph runs right to left; what of it is outside the room is not counted as used.
    /// - Parameters:
    ///   - width: the width of the whole line, and `ink` the width without the white space at its end.
    ///   - flush: 0 for a line at the left of its room, 1 at the right, 0.5 between.
    ///   - rightToLeft: whether the paragraph runs right to left, so that it is indented from the right.
    public init(width: Double, ink: Double, fragment: Double, padding: Double, indent: Double, tailIndent: Double, flush: Double, rightToLeft: Bool) {
        let room = TextLinePlacement.room(fragment: fragment, padding: padding, indent: indent, tailIndent: tailIndent)
        let shift = max(room - ink, 0) * flush
        if rightToLeft {
            let text = fragment - 2 * padding - indent - room + shift
            let counted = min(width, max(ink, 0) + shift)
            origin = padding + text
            usedStart = text - max(counted - ink, 0)
            usedWidth = min(counted, room) + 2 * padding
        } else {
            origin = padding + indent + shift
            usedStart = indent + shift
            usedWidth = min(width, room - shift) + 2 * padding
        }
    }
}
