import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// The room one font asks for on a line of drawn text: whole points above the baseline and below it.
public struct FontLine: Equatable, Sendable {
    /// From the top of the line to the baseline.
    public var ascent: Double
    /// From the baseline to the bottom of the line.
    public var descent: Double
    /// The two together.
    public var height: Double { ascent + descent }

    public init(ascent: Double, descent: Double) {
        self.ascent = ascent
        self.descent = descent
    }

    /// The line that holds both: the taller rise and the deeper fall.
    public func joined(with other: FontLine) -> FontLine {
        FontLine(ascent: max(ascent, other.ascent), descent: max(descent, other.descent))
    }
}

/// How tall a line of text is, from the metrics of its font.
public enum LineMetrics {
    /// What a font reports as its line height: its ascent and its descent, each rounded to a whole point (halves upward).
    /// The font's leading takes no part. A font made for a text style reports the two as they are, unrounded.
    /// QUIRK: 15 for Times New Roman at 14 points (ascent 12.48, descent 3.03, leading 0.59) and 8 for Monaco at 6 points
    /// (6 and 1.5); observed with `UIFont.lineHeight` for 60 fonts at 116 sizes from 6 to 96 points on Mac Catalyst 27.0,
    /// pinned by LineMetricsTests and FontMetricsTests.
    /// QUIRK: the body text style's font, 17 points, reports 20.021484375 (16.435546875 and 3.5859375) where the system
    /// font of 17 points reports 20, and so does every font of a text style, also at another size or made from its
    /// descriptor; observed with `UIFont.lineHeight` for 13 text styles and for four of them at 77 sizes from 6 to 44
    /// points on Mac Catalyst 27.0, pinned by LineMetricsTests and FontMetricsTests.
    public static func fontLineHeight(ascent: Double, descent: Double, isTextStyle: Bool = false) -> Double {
        isTextStyle ? ascent + descent : ascent.rounded() + descent.rounded()
    }

    /// The size up to which a system font's descent is taken up to the next whole point.
    public static let systemFontCeilingSize = 21.0

    /// The line a font takes in drawn text. The ascent and the descent are rounded to whole points. A system font of
    /// 21 points or less has its descent taken up to the next whole point instead. A font with the older line spacing
    /// (`hasLegacyLeading`) whose leading rounds to nothing gets a fifth of the rounded height more, rounded, above.
    /// QUIRK: a line of the 12-point system font is 15 points tall with its baseline 12 down (ascent 11.6, descent 2.53),
    /// one of 12-point Helvetica 14 tall with its baseline 11 down (9.24 and 2.76), one of 12-point Times New Roman 14
    /// tall (10.69 and 2.6, its leading left out), and one of the 21.001-point system font 24 where the 21-point one is
    /// 25; observed with `size()`, `boundingRect(with:options:context:)` and the ink rows of `draw(at:)` for 71 fonts at
    /// 65 sizes on Mac Catalyst 27.0, pinned by LineMetricsTests and FontMetricsTests.
    public static func line(ascent: Double, descent: Double, leading: Double, size: Double, isSystemFont: Bool,
                            hasLegacyLeading: Bool) -> FontLine {
        var above = ascent.rounded()
        let below = isSystemFont && size <= systemFontCeilingSize ? descent.rounded(.up) : descent.rounded()
        if hasLegacyLeading && leading.rounded() <= 0 { above += ((above + below) * 0.2).rounded() }
        return FontLine(ascent: above, descent: below)
    }

    /// The line a font made for a text style takes in drawn text. Its ascent is rounded to a whole point, and the line
    /// is as tall as the font's ascent and descent together, unrounded, so the descent takes what the rounding left or
    /// took. One case is set as the plain system font is, with the descent taken up to the next whole point: a font of
    /// 21 points or less whose ascent rounds upward, unless `exact` asks for the unrounded height whatever the size.
    /// QUIRK: a line of the body style's font (17 points, ascent 16.44, descent 3.59) is 20.021484375 points tall with
    /// its baseline 16 down, and one of the first title's (28 points; 27.07 and 5.91) 32.9765625 with its baseline 27
    /// down, where the system font of those sizes has 20 and 33; a line of the footnote style's (13 points; 12.57 and
    /// 2.74) is 16 tall with its baseline 13 down, as the system font's is, and so is one of the body style's font at
    /// 15.5 points (19 tall), but not at 16 (18.84375) or at 21.5 (25.3212890625, where the ascent rounds upward too);
    /// observed with `size()` and `boundingRect(with:options:context:)` for 13 text styles and for four of them at 77
    /// sizes from 6 to 44 points on Mac Catalyst 27.0, pinned by LineMetricsTests and FontMetricsTests.
    public static func textStyleLine(ascent: Double, descent: Double, size: Double, exact: Bool = false) -> FontLine {
        let above = ascent.rounded()
        if !exact && size <= systemFontCeilingSize && above > ascent { return FontLine(ascent: above, descent: descent.rounded(.up)) }
        return FontLine(ascent: above, descent: ascent + descent - above)
    }

    /// Where a line of drawn text stands among the others.
    public enum LinePlace: Equatable, Sendable {
        /// The last line of the text, or the only one.
        case last
        /// The last line shown of a text that goes on.
        case cut
        /// A line with another below it, and the paragraph's spacing between the two.
        case followed(lineSpacing: Double)
    }

    /// The room a font takes on a line of drawn text by where the line stands, with the font's leading added where that
    /// is asked for. `line` is the font's line in drawn text, and `height` its ascent and descent unrounded.
    /// QUIRK: a text style's font goes from one line to the next by the style's own distance between baselines, 22 points
    /// for the body, so that two lines are 42.02 high: 22 and the 20.02 of the last, which is as tall as one alone. The
    /// distance takes in the paragraph's line spacing as far as it goes: 1 point changes nothing for the body and 7 make
    /// 27.02 from line to line. The last line shown of a text that goes on is as high as the font, 15.31 for the
    /// footnote, whose one line is 16. With the leading asked for, every line has the style's distance, the second
    /// caption's 13 too, whose one line is 14 without it. The extra large title, whose leading is below zero, goes by 42
    /// points and ends in 42.4. Any other font adds its leading to every line, the last too: 74.68 for two of 28-point
    /// Monaco, 70 without. Observed with `size()`, `boundingRect`, labels and the ink of drawn text for the thirteen
    /// styles and for six other fonts on Mac Catalyst 27.0, pinned by TypographyTests and TextLayoutMetricsTests.
    public static func placedLine(_ line: FontLine, height: Double, leading: Double, isTextStyle: Bool, place: LinePlace, usesLeading: Bool) -> FontLine {
        guard isTextStyle else { return usesLeading ? FontLine(ascent: line.ascent, descent: line.descent + max(leading, 0)) : line }
        let whole: Double
        switch place {
        case .last where !usesLeading: return line
        case .cut where !usesLeading: whole = height
        case .followed(let spacing) where !usesLeading: whole = height + (leading < 0 ? leading : max(leading - spacing, 0))
        case .followed: whole = height + leading
        case .last, .cut: whole = height + max(leading, 0)
        }
        return FontLine(ascent: line.ascent, descent: whole - line.ascent)
    }

    /// The fonts whose lines are a fifth taller, by PostScript name.
    /// QUIRK: no measure of a font was found to tell these from the others (Chalkboard-Bold is one and Chalkboard, with
    /// the same ascent, descent, leading and tables, is not), so they are listed as they were seen: every installed font
    /// was measured with `size()` at six sizes on Mac Catalyst 27.0; pinned by LineMetricsTests.
    static let legacyLeadingFonts: Set<String> = [
        "AcademyEngravedLetPlain", "Chalkboard-Bold", "Chalkduster", "Courier", "Courier-Bold", "Courier-BoldOblique",
        "Courier-Oblique", "Didot", "Didot-Bold", "Futura-Bold", "GranthaSangamMN-Bold", "GranthaSangamMN-Regular",
        "Helvetica", "Helvetica-Bold", "Helvetica-BoldOblique", "Helvetica-Light", "Helvetica-LightOblique",
        "Helvetica-Oblique", "HoeflerText-Black", "HoeflerText-BlackItalic", "HoeflerText-Italic", "HoeflerText-Regular",
        "Palatino-Bold", "Palatino-BoldItalic", "Palatino-Italic", "Palatino-Roman", "PartyLetPlain", "STSong", "Sathu",
        "Silom", "TamilSangamMN", "TamilSangamMN-Bold", "Times-Roman",
    ]

    /// Whether a font, by its PostScript name, has the older line spacing: one of the listed fonts, or a face of Skia.
    public static func hasLegacyLeading(fontName: String) -> Bool {
        legacyLeadingFonts.contains(fontName) || fontName.hasPrefix("Skia-")
    }

    /// Whether a PostScript name is a system font's: those names begin with a period.
    public static func isSystemFont(fontName: String) -> Bool { fontName.hasPrefix(".") }
}

/// Where text may go in a container that has rectangles it must stay out of.
public enum LineFragmentGeometry {
    /// The piece of a proposed line rectangle that is free, and what is left of it.
    ///
    /// The rectangle is first cut to the container (an empty rectangle if its end is past the container's; one that starts over the container is moved down to its top), then every excluded rectangle that overlaps it in height takes its span away. The free piece is the first one from the left, or from the right when the text runs right to left; the remainder spans the free pieces beyond it, and is empty if there are none.
    ///
    /// QUIRK: a container with no width, or a negative one, has no end on either side, and one with no height none over or under
    /// it: the rectangle keeps its place there. Observed with `lineFragmentRect(forProposedRect:at:writingDirection:remaining:)`
    /// on Mac Catalyst 27.0, pinned by runEndlessContainerTests.
    public static func fragment(proposed: CGRect, container: CGSize, exclusions: [CGRect], rightToLeft: Bool = false) -> (fragment: CGRect, remaining: CGRect) {
        let top = container.height > 0 ? max(proposed.minY, 0) : proposed.minY
        guard container.height <= 0 || top + proposed.height <= container.height, proposed.height >= 0 else { return (.zero, .zero) }
        let left = container.width > 0 ? max(proposed.minX, 0) : proposed.minX
        let right = container.width > 0 ? min(proposed.maxX, container.width) : proposed.maxX
        guard right > left else { return (.zero, .zero) }
        // The free spans of the rectangle's width, from the left.
        var spans: [(CGFloat, CGFloat)] = [(left, right)]
        for blocked in exclusions where blocked.maxY > top && blocked.minY < top + proposed.height {
            var next: [(CGFloat, CGFloat)] = []
            for (a, b) in spans {
                if blocked.maxX <= a || blocked.minX >= b { next.append((a, b)); continue }
                if blocked.minX > a { next.append((a, blocked.minX)) }
                if blocked.maxX < b { next.append((blocked.maxX, b)) }
            }
            spans = next
        }
        guard let first = rightToLeft ? spans.last : spans.first else { return (.zero, .zero) }
        let fragment = CGRect(x: first.0, y: top, width: first.1 - first.0, height: proposed.height)
        let rest = rightToLeft ? Array(spans.dropLast()) : Array(spans.dropFirst())
        guard let begin = rest.first, let end = rest.last else { return (fragment, .zero) }
        return (fragment, CGRect(x: begin.0, y: top, width: end.1 - begin.0, height: proposed.height))
    }
}
