/// The system's space between two lines of text one above the other, or between a line and the edge of a view.
///
/// It is measured from baseline to baseline, so it grows with the fonts, where the space between two edges is 8 points.
///
/// QUIRK: observed through the constants of constraints made with a baseline anchor and the system's spacing, for nine
/// typefaces at 20 and 400 points, the system font, text styles and every pair of eight of those fonts, on Mac Catalyst
/// 27.0, pinned by BaselineSpacingTests and runBaselineSpacingTests.
public enum BaselineSpacing {
    /// The measures of a font, in points; the descent is positive.
    public struct Font: Equatable, Sendable {
        public var lineHeight, leading, descent, capHeight: Double

        public init(lineHeight: Double, leading: Double, descent: Double, capHeight: Double) {
            (self.lineHeight, self.leading, self.descent, self.capHeight) = (lineHeight, leading, descent, capHeight)
        }
    }

    /// The space between two edges.
    public static let edges = 8.0

    /// The space from the last baseline above to the first baseline below.
    ///
    /// In one font it is a line with its leading. In two it is a line of the lower one, more by what the upper one
    /// descends below its baseline and less by what the lower one does: the space between the descents and the next line
    /// is kept. Where only one side has text it is a line and a tenth, less the height of a capital when the text is above.
    public static func distance(above: Font?, below: Font?) -> Double {
        switch (above, below) {
        case let (above?, below?):
            return above.lineHeight == below.lineHeight ? below.lineHeight + below.leading : below.lineHeight + above.descent - below.descent
        case let (nil, below?): return 1.1 * below.lineHeight
        case let (above?, nil): return 1.1 * above.lineHeight - above.capHeight
        case (nil, nil): return edges
        }
    }

    /// A space a number of times over, taken up to a whole pixel; nothing for a negative number.
    public static func constant(_ distance: Double, multiplier: Double, scale: Double) -> Double {
        let scale = scale > 0 ? scale : 1
        // What floating point leaves over a pixel's edge is not another pixel.
        return max(0, ((distance * multiplier * scale * 1024).rounded() / 1024).rounded(.up) / scale)
    }
}
