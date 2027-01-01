// Where a label's text goes and how large it is: the width it is wrapped
// at, sizes rounded up to whole pixels, the text block centered in the
// label, and the scale its font is shrunk to when it must fit. Text is
// measured by a function the caller gives, so this works with any text
// engine. The rules were read from the system's labels on Mac Catalyst
// 27.0 and are pinned by LabelLayoutTests.

/// A width and a height.
public struct TextSize: Equatable, Sendable {
    public var width: Double
    public var height: Double

    public init(width: Double, height: Double) {
        self.width = width
        self.height = height
    }

    public static let zero = TextSize(width: 0, height: 0)
}

/// Measures text: in a width (nil for a single unbroken run of lines) and with at most a number of lines (0 for any),
/// at a share of the font's size.
public typealias TextMeasure = (_ width: Double?, _ lines: Int, _ scale: Double) -> TextSize

/// The layout of a label's text.
public enum LabelLayout {
    /// A length rounded up to the next whole pixel at a scale.
    /// QUIRK: a label's size is its text's, rounded up to the pixel (57.5 points for 57.1 at scale 2). Observed with
    /// `sizeThatFits:` on Mac Catalyst 27.0, pinned by LabelLayoutTests.
    public static func roundedUp(_ length: Double, scale: Double) -> Double {
        guard scale > 0, length > 0 else { return max(length, 0) }
        return (length * scale - 0.0001).rounded(.up) / scale
    }

    /// The width text is wrapped at when a label is fitted into a size: none for a one-line label, else the size's width,
    /// or the preferred maximum width when the size has none, or none at all.
    /// QUIRK: a one-line label keeps its whole width whatever width it is offered, and a label of several lines with no
    /// preferred width is one line wide when offered no width. Observed with `sizeThatFits:` and `intrinsicContentSize`
    /// on Mac Catalyst 27.0, pinned by LabelLayoutTests.
    public static func wrappingWidth(lines: Int, offered: Double, preferred: Double) -> Double? {
        if lines == 1 { return nil }
        if offered > 0 && offered < 1e15 { return offered }
        if preferred > 0 { return preferred }
        return nil
    }

    /// The size a label takes for an offered size, with its text measured by `measure` and rounded up to pixels.
    public static func fittingSize(lines: Int, offered: TextSize, preferredWidth: Double, scale: Double, measure: TextMeasure) -> TextSize {
        let width = wrappingWidth(lines: lines, offered: offered.width, preferred: preferredWidth)
        let size = measure(width, lines, 1)
        return TextSize(width: roundedUp(size.width, scale: scale), height: roundedUp(size.height, scale: scale))
    }

    /// The text's rectangle for bounds: at the bounds' origin, as wide and tall as the text laid out in the bounds' width
    /// with at most the lines given (0 for any), and no taller than the bounds unless they have no height.
    public static func textRect(bounds: (x: Double, y: Double, width: Double, height: Double), lines: Int, scale: Double,
                                measure: TextMeasure) -> (x: Double, y: Double, width: Double, height: Double) {
        let width: Double? = lines == 1 ? nil : bounds.width
        let size = measure(width, lines, 1)
        let w = roundedUp(lines == 1 ? size.width : min(size.width, bounds.width), scale: scale)
        let h = roundedUp(size.height, scale: scale)
        return (bounds.x, bounds.y, w, h)
    }

    /// How far down the text block starts so that it is centered in a height, on a whole pixel; a block taller than the
    /// height starts above it.
    /// QUIRK: the nearest pixel, and from halfway the one farther from the top edge: a line of the body style's font, 20.02
    /// high, starts at 85 in a label of 190, one of 20 at 85.5 in a label of 190.5, at -5 in one of 10 and at -8.5 in one
    /// of 3.5; observed by drawing labels 3 to 200 high of one and two lines in eight fonts and the text styles on Mac
    /// Catalyst 27.0 (two pixels to a point), pinned by TypographyTests and TextLayoutMetricsTests.
    public static func verticalOffset(text height: Double, in available: Double, scale: Double) -> Double {
        let offset = (available - height) / 2
        return scale > 0 ? (offset * scale).rounded(.toNearestOrAwayFromZero) / scale : offset
    }

    /// Where the text block starts so that it is centered in a height that begins at a place.
    /// QUIRK: the block starts on a whole pixel, as `verticalOffset` has it, and is then moved so that the baseline of its last
    /// line is on the nearest one, with the lines over it as far from that as they are: lines of 17.6 points, whose baselines
    /// are 14.6 and 32.2 under the top, have them at 14.4 and 32 in a label as high as they are. Observed by drawing labels of
    /// one to three lines in four fonts with five multiples of the line's height, and at five places, on Mac Catalyst 27.0 (two
    /// pixels to a point), pinned by LabelLayoutTests and runStyledLabelTests.
    public static func top(of height: Double, lastBaseline: Double?, from origin: Double, in available: Double, scale: Double) -> Double {
        guard scale > 0 else { return origin + (available - height) / 2 }
        func onPixel(_ place: Double) -> Double { (place * scale).rounded(.toNearestOrAwayFromZero) / scale }
        let top = onPixel(origin + (available - height) / 2)
        guard let lastBaseline else { return top }
        return onPixel(top + lastBaseline) - lastBaseline
    }

    /// The share of the font's size a label must draw at for its text to fit a size, no smaller than the minimum
    /// (zero allows any). One line must fit the width; several lines must fit the width and the height. A text that fits
    /// already has a scale of 1. The scale is found to within a hundredth of a point of font size.
    public static func shrinkScale(fitting size: TextSize, lines: Int, minimumScale: Double, pointSize: Double, measure: TextMeasure) -> Double {
        func fits(_ scale: Double) -> Bool {
            if lines == 1 {
                return measure(nil, 1, scale).width <= size.width + 0.0001
            }
            let measured = measure(size.width, 0, scale)
            let limited = lines > 0 ? measure(size.width, lines, scale) : measured
            return measured.height <= size.height + 0.0001 && limited.height >= measured.height - 0.0001
        }
        if fits(1) { return 1 }
        let floor = min(max(minimumScale, 0), 1)
        let lowest = floor > 0 ? floor : (pointSize > 0 ? min(1, 1 / pointSize) : 0.01)
        if !fits(lowest) { return lowest }
        var low = lowest, high = 1.0
        let step = pointSize > 0 ? 0.01 / pointSize : 0.0001
        while high - low > step {
            let middle = (low + high) / 2
            if fits(middle) { low = middle } else { high = middle }
        }
        return low
    }
}
