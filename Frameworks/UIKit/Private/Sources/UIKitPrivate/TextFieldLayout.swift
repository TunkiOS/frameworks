import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// Where a text field puts its text, its clear button and the views at its sides, and how large it asks to be.
public enum TextFieldLayout {
    /// The room a border leaves around the text.
    public struct Insets: Equatable, Sendable {
        public var top: Double, left: Double, bottom: Double, right: Double

        public init(top: Double, left: Double, bottom: Double, right: Double) {
            (self.top, self.left, self.bottom, self.right) = (top, left, bottom, right)
        }
    }

    /// What stands between the text and the trailing edge.
    public enum Trailing: Equatable, Sendable {
        case nothing
        /// A view that starts at a place across.
        case view(minX: Double)
        case clearButton
        /// A view of a width, and the room of a clear button after the text.
        case viewAndRoom(width: Double)
    }

    /// The width a clear button that shows takes from the text: the button's 19 points, the 5 after it and 3 before.
    public static let clearButtonRoom = 27.0

    /// The height a field without text asks for at least.
    public static let emptyHeight = 21.5

    /// The height a search field asks constraints for, by the height of a line of its font and of the usual size of that
    /// font: 12 points for the system font, a text style's own size for its font. A font with a name has no usual size.
    /// QUIRK: it is 28 points in the usual size and grows and shrinks with the line, to the nearest half point, and always
    /// 28 in a font with a name, as high as its line is; the field's text, border and views do not count, and
    /// `sizeThatFits` answers what a text field does. Observed in 18 sizes of the system font and of Helvetica, Didot and
    /// Menlo, and in every text style, also made larger and smaller, on Mac Catalyst 27.0, pinned by
    /// TextFieldLayoutTests and runSearchFieldHeightTests.
    public static func searchHeight(lineHeight: Double, usualLineHeight: Double?) -> Double {
        guard let usualLineHeight, usualLineHeight > 0 else { return 28 }
        return (28 * lineHeight / usualLineHeight * 2).rounded() / 2
    }

    // MARK: Rectangles

    /// The text's rectangle: the bounds less the border's insets and what shows at the sides, its edges moved out to
    /// whole pixels (`LineTruncation.textRoom`).
    /// QUIRK: insets that do not fit meet in the middle of the room they were to leave: a bezel (4 above, 1 below, 7 at
    /// each side) leaves a field 9 points wide and 6 high the line from 4 to 5 at 4.5 across, and one 2 points high
    /// nothing at 2.5 down. Bounds without a width or without a height keep no insets at all. A leading view pushes the
    /// text no further than the trailing inset, and what trails leaves it no less than nothing. The border's inset is
    /// also kept before a clear button, not before a trailing view. Observed with `textRect(forBounds:)` for every
    /// border style in 600 narrow bounds, with and without views, on Mac Catalyst 27.0 (two pixels to a point), pinned
    /// by TextFieldLayoutTests and TextLayoutMetricsTests.
    public static func textRect(bounds: CGRect, insets: Insets, leadingWidth: Double? = nil, trailing: Trailing = .nothing, scale: Double) -> CGRect {
        var (minX, maxX) = (Double(bounds.minX), Double(bounds.maxX))
        var (minY, maxY) = (Double(bounds.minY), Double(bounds.maxY))
        if bounds.width > 0, bounds.height > 0 {
            let start = minX
            (minX, maxX) = inset(minX, maxX, by: insets.left, insets.right)
            (minY, maxY) = inset(minY, maxY, by: insets.top, insets.bottom)
            if let leadingWidth { minX = min(start + leadingWidth + insets.left, maxX) }
            switch trailing {
            case .nothing: break
            case .view(let edge): maxX = max(edge, minX)
            case .clearButton: maxX = max(maxX - clearButtonRoom, minX)
            case .viewAndRoom(let width): maxX = max(maxX - clearButtonRoom - width, minX)
            }
        }
        let room = LineTruncation.textRoom(minX: minX, minY: minY, maxX: maxX, maxY: maxY, scale: scale)
        return CGRect(x: room.minX, y: room.minY, width: room.maxX - room.minX, height: room.maxY - room.minY)
    }

    /// The text's rectangle in a field that runs from right to left: what leads is at the right and what trails at the left.
    /// QUIRK: a trailing view that shows also takes the room of a clear button, whether one may show or not: in a field 200
    /// points wide one of 30 leaves the text 143 points from 57, where it has 170 from left to right. Observed with
    /// `textRect(forBounds:)` for every border style, with and without each view, on Mac Catalyst 27.0, pinned by
    /// TextFieldLayoutTests and runMirroredControlTests.
    public static func mirroredTextRect(bounds: CGRect, insets: Insets, leadingWidth: Double? = nil, trailingWidth: Double? = nil,
                                        showsClearButton: Bool = false, scale: Double) -> CGRect {
        let turned = Insets(top: insets.top, left: insets.right, bottom: insets.bottom, right: insets.left)
        let rect = textRect(bounds: bounds, insets: turned, leadingWidth: leadingWidth,
                            trailing: trailingWidth.map { .viewAndRoom(width: $0) } ?? (showsClearButton ? .clearButton : .nothing), scale: scale)
        return CGRect(x: bounds.minX + bounds.maxX - rect.maxX, y: rect.minY, width: rect.width, height: rect.height)
    }

    /// A span with room taken from both ends; where the ends would cross, the middle between them.
    private static func inset(_ low: Double, _ high: Double, by first: Double, _ second: Double) -> (Double, Double) {
        let (a, b) = (low + first, high - second)
        return a <= b ? (a, b) : ((a + b) / 2, (a + b) / 2)
    }

    /// The clear button's square of 19 points, 24 points before the trailing edge and centered from top to bottom.
    /// QUIRK: its corner is moved to the nearest whole point, not to a pixel: at 76 and 6 in bounds 100.25 points wide
    /// and 30 high, at 77 in bounds 100.5 wide; observed with `clearButtonRect(forBounds:)` for 1350 bounds on Mac
    /// Catalyst 27.0, pinned by TextFieldLayoutTests and TextLayoutMetricsTests. (There a corner that comes out at
    /// exactly half a point goes to 0 and not to 1, which is not done here.)
    /// From right to left it is 5 points after the left edge.
    public static func clearButtonRect(bounds: CGRect, rightToLeft: Bool = false) -> CGRect {
        CGRect(x: rightToLeft ? (bounds.minX + 5).rounded() : (bounds.maxX - 24).rounded(), y: (bounds.midY - 9.5).rounded(), width: 19, height: 19)
    }

    /// The rectangle of a view at one side, centered from top to bottom; without a view it has no size.
    /// QUIRK: the corner is moved to the nearest pixel and the view keeps its size: a view 17.2 by 12.7 points trailing
    /// in bounds 100 by 30 lies at 83 and 8.5; observed with `leftViewRect(forBounds:)` and
    /// `rightViewRect(forBounds:)` for 1350 bounds on Mac Catalyst 27.0 (two pixels to a point), pinned by
    /// TextFieldLayoutTests and TextLayoutMetricsTests.
    public static func sideRect(size: CGSize, minX: Double, bounds: CGRect, scale: Double) -> CGRect {
        CGRect(x: nearest(minX, scale), y: nearest(Double(bounds.midY - size.height / 2), scale), width: Double(size.width), height: Double(size.height))
    }

    // MARK: Size

    /// The size at which text of several fonts is measured in its first one: the field's own, or, while the field has
    /// the default font, the mean of the characters' sizes.
    /// QUIRK: one letter at 10 points and three at 30 are measured at 25, three at 10 and one at 30 at 15, and either at
    /// 12 in a field whose font was set to 12 points before; the 17-point system font counts as not set. Observed with
    /// the `intrinsicContentSize` of ten texts in fields of seven fonts on Mac Catalyst 27.0, pinned by
    /// TextFieldLayoutTests and TextLayoutMetricsTests.
    public static func uniformSize(runs: [(length: Int, size: Double)], fieldSize: Double, isDefaultFont: Bool) -> Double {
        let length = runs.reduce(0) { $0 + $1.length }
        guard isDefaultFont, length > 0 else { return fieldSize }
        return runs.reduce(0) { $0 + Double($1.length) * $1.size } / Double(length)
    }

    /// The border drawn around a field, by what it adds to the size the field asks for.
    public enum Border: Sendable {
        case none, line, bezel, rounded
    }

    /// What a field holds, measured: widths unrounded, lines as high as they are in drawn text.
    public struct Content: Equatable, Sendable {
        /// The text's width, nil without text.
        public var textWidth: Double?
        /// Whether the text was given without attributes.
        public var isPlain = true
        /// The height of the text's line, or the field's font's without text.
        public var line: Double
        /// The text measured in one font, where its attributes name several (`uniformSize`); nil where they do not.
        public var uniform: (width: Double, line: Double)?
        /// The placeholder's width and the height of its line, nil without one.
        public var placeholder: (width: Double, line: Double)?
        /// The width of a space in the field's font.
        public var space: Double
        /// Whether the text is hidden behind discs.
        public var isSecure = false
        /// Whether plain text is drawn in a font shrunk to fit; `textWidth` and `line` are those of the given font.
        public var isShrunk = false
        /// The number of lines the text stands on (`lines(of:)`); `textWidth` is that of the widest.
        public var lines = 1

        public init(textWidth: Double?, isPlain: Bool = true, line: Double, uniform: (width: Double, line: Double)? = nil, placeholder: (width: Double, line: Double)? = nil, space: Double,
                    isSecure: Bool = false, isShrunk: Bool = false, lines: Int = 1) {
            (self.textWidth, self.isPlain, self.line, self.placeholder, self.lines) = (textWidth, isPlain, line, placeholder, lines)
            (self.space, self.isSecure, self.isShrunk, self.uniform) = (space, isSecure, isShrunk, uniform)
        }

        public static func == (a: Content, b: Content) -> Bool {
            a.textWidth == b.textWidth && a.isPlain == b.isPlain && a.line == b.line && a.placeholder?.width == b.placeholder?.width
                && a.placeholder?.line == b.placeholder?.line && a.uniform?.width == b.uniform?.width && a.uniform?.line == b.uniform?.line && a.space == b.space && a.isSecure == b.isSecure && a.isShrunk == b.isShrunk && a.lines == b.lines
        }
    }

    /// The parts of a text a field sets on lines of their own, without what stands between them.
    /// QUIRK: a field keeps a line or paragraph separator, a next line character and a form feed in its text and starts
    /// a line after each, an empty one after the last too; a vertical tab breaks nothing. Observed by drawing fields into a
    /// bitmap and with `intrinsicContentSize` on Mac Catalyst 27.0, pinned by TextFieldLayoutTests and TextFieldLineTests.
    public static func lines<Units: RandomAccessCollection>(of units: Units) -> [Range<Int>] where Units.Element == UInt16 {
        var lines: [Range<Int>] = [], start = 0
        for (index, unit) in units.enumerated() where [0x2028, 0x2029, 0x85, 0x0C].contains(unit) {
            lines.append(start..<index)
            start = index + 1
        }
        return lines + [start..<units.count]
    }

    /// The size a field asks for.
    /// QUIRK: text given without attributes takes its width up to a whole point (69.98 is 70 and 14.65 is 15), text
    /// given with them and a placeholder up to a pixel (14.65 is 15 and 14.19 is 14.5), and without text the field is
    /// at least as wide as a space, up to a whole point. With text it is as high as the line, up to a pixel, and a
    /// point and a half more; without, as the higher of its font's line and its placeholder's, up to a whole point, and
    /// no lower than 21.5 points: 23 for the 19-point system font and 21.5 for the 9-point one, which with text has
    /// 12.5. A secure field is as high as its line, up to a whole point, with text and without, and so is one whose
    /// plain text is shrunk to fit: that one asks for the size of the font it was given. The large title's line of
    /// 40.04 gives 42 with text and 41 otherwise. Observed with `intrinsicContentSize` for
    /// 277 fonts and sizes, for eleven strings in 61 of them, and the four border styles on Mac Catalyst 27.0 (two pixels to a point),
    /// pinned by TextFieldLayoutTests and TextLayoutMetricsTests.
    /// QUIRK: text of several fonts asks for the width it would have in the first of them alone, up to a whole point,
    /// however wide it is: 13 where an `H` of 10 points and one of 30, 28.9 together, stand in a 9-point field. It is
    /// as high as its own tallest line or as that one font's, if that is higher; observed as `uniformSize`.
    /// QUIRK: text on several lines asks for their height and nothing more: 32 for two lines of Menlo at 14 points, where
    /// one asks for 17.5, and also where the text is secure and its discs stand on one line; observed with
    /// `intrinsicContentSize` in four fonts on Mac Catalyst 27.0, pinned by TextFieldLayoutTests and TextFieldLineTests.
    public static func size(of content: Content, border: Border, scale: Double) -> CGSize {
        var width: Double, height: Double
        if let text = content.textWidth {
            width = content.isPlain ? text.rounded(.up) : up(text, scale)
            height = content.isSecure || content.isShrunk ? content.line.rounded(.up) : up(content.line, scale) + 1.5
            if let uniform = content.uniform {
                width = uniform.width.rounded(.up)
                height = max(height, uniform.line.rounded(.up))
            }
            if content.lines > 1 { height = Double(content.lines) * up(content.uniform?.line ?? content.line, scale) }
        } else {
            width = content.space.rounded(.up)
            height = max(content.line.rounded(.up), content.isSecure ? 0 : emptyHeight)
        }
        if let placeholder = content.placeholder {
            width = max(width, up(placeholder.width, scale))
            height = max(height, placeholder.line.rounded(.up))
        }
        switch border {
        case .none: return CGSize(width: width, height: height)
        case .line: return CGSize(width: width + 8, height: height + 8)
        case .bezel: return CGSize(width: width + 28, height: height + 10)
        case .rounded: return CGSize(width: width + 28, height: max(height + 8, 34))
        }
    }

    /// What the views that show at the sides add to the width a field asks for.
    /// QUIRK: a leading view adds its width, down to a pixel; a trailing one its width, to the nearest pixel, less the
    /// border's trailing inset; a clear button that shows, 27 points, unless a trailing view takes its place. A view
    /// 10.3 points wide adds 10 before the text and 10.5 after it, and one of 50 adds 43 after the text of a bezeled
    /// field; the views' heights add nothing. From right to left the trailing view adds its width, down to a pixel, and the
    /// clear button's room, whatever the border: 57 for one of 30 and 37 for one of 10.3. Observed with `intrinsicContentSize` on Mac Catalyst 27.0 (two pixels to
    /// a point), pinned by TextFieldLayoutTests and TextLayoutMetricsTests.
    public static func sideWidth(leading: Double?, trailing: Double?, showsClearButton: Bool, trailingInset: Double, scale: Double,
                                 rightToLeft: Bool = false) -> Double {
        var width = leading.map { ($0 * scale).rounded(.down) / scale } ?? 0
        if let trailing {
            // From right to left the whole view and the room of a clear button, as `mirroredTextRect` takes them.
            width += rightToLeft ? down(trailing, scale) + clearButtonRoom : max(nearest(trailing, scale) - trailingInset, 0)
        } else if showsClearButton {
            width += clearButtonRoom
        }
        return width
    }

    // MARK: Pixels

    private static func up(_ value: Double, _ scale: Double) -> Double { scale > 0 ? (value * scale).rounded(.up) / scale : value }
    private static func down(_ value: Double, _ scale: Double) -> Double { scale > 0 ? (value * scale).rounded(.down) / scale : value }
    private static func nearest(_ value: Double, _ scale: Double) -> Double { scale > 0 ? (value * scale).rounded() / scale : value }
}

/// The bar that marks an insertion point.
public enum CaretGeometry {
    /// The caret beside a place on a line: a point wide, from a point above the line to half a point below it.
    /// QUIRK: the corner is moved to the nearest pixel, and the line's height is taken up to one before a point and a
    /// half is added: 21.5 high from 7 down for the 17-point system font in a text view with its insets of 8, 12 high
    /// for 9-point Times New Roman, whose line there is 10.38. Observed with `caretRect(for:)` of text views and text
    /// fields, with text and without, for 133 fonts and sizes on Mac Catalyst 27.0 (two pixels to a point), pinned by
    /// CaretGeometryTests and TextLayoutMetricsTests.
    public static func rect(x: Double, lineTop: Double, lineHeight: Double, scale: Double) -> CGRect {
        let scale = scale > 0 ? scale : 1
        return CGRect(x: (x * scale).rounded() / scale, y: ((lineTop - 1) * scale).rounded() / scale,
                      width: 1, height: (lineHeight * scale).rounded(.up) / scale + 1.5)
    }

    /// Which way a line without text is set.
    public enum Alignment: Sendable {
        case leading, center, trailing
    }

    /// Where the caret stands across a line without text, in the line's own coordinates.
    /// QUIRK: at the padding, at the middle of the line whatever the padding, or the padding before the end; where the
    /// line is too narrow, a leading caret stays the padding before the end and a trailing one the padding after the
    /// start. Observed with `caretRect(for:)` of text views 200, 20 and 0 points wide with three paddings and three
    /// insets on Mac Catalyst 27.0, pinned by CaretGeometryTests and TextLayoutMetricsTests.
    public static func emptyLineX(width: Double, padding: Double, indent: Double = 0, alignment: Alignment) -> Double {
        switch alignment {
        case .leading: return min(padding + indent, width - padding)
        case .center: return width / 2
        case .trailing: return max(padding, width - padding)
        }
    }
}
