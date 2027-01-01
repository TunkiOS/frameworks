import SwiftText

/// What a paragraph style says, with alignments and ways to break lines numbered as Core Text does.
public struct Paragraph: Hashable, Sendable {
    /// A place in a line that a tab goes to.
    public struct Tab: Hashable, Sendable {
        /// Where it is, from the line's start.
        public var location: Double
        /// Which part of the text after it is there: numbered as alignments are.
        public var alignment: Int
        /// Characters of which the first goes there, if the text has one.
        public var terminators: Set<Unicode.Scalar>

        /// A tab stop.
        public init(location: Double, alignment: Int, terminators: Set<Unicode.Scalar> = []) {
            (self.location, self.alignment, self.terminators) = (location, alignment, terminators)
        }
    }

    /// Left 0, right 1, center 2, justified 3 and natural 4.
    public var alignment = 4
    /// Between words 0, between characters 1, not at all 2, and cut at the start 3, at the end 4 or in the middle 5.
    public var lineBreakMode = 0
    /// The way text runs: by its letters -1, left to right 0, right to left 1.
    public var direction = -1

    /// How far lines start and end from their column's sides. A tail that isn't positive is from the far side.
    public var firstLineHeadIndent = 0.0, headIndent = 0.0, tailIndent = 0.0

    /// The tab stops; nil for Core Text's own.
    public var tabs: [Tab]?
    /// How far apart stops after the last of those are; 0 for none.
    public var tabInterval = 0.0

    /// How tall lines are, by their fonts' height, and at least and at most in points; 0 for no such limit.
    public var lineHeightMultiple = 0.0, minimumLineHeight = 0.0, maximumLineHeight = 0.0

    /// The room added between lines, and the least and most that may be there.
    public var lineSpacing = 0.0, minimumLineSpacing = 0.0, maximumLineSpacing = Paragraph.noMaximum
    /// The room after a paragraph and before it.
    public var spacing = 0.0, spacingBefore = 0.0

    /// Which edges lines are placed by; kept for who asks.
    public var lineBounds: UInt = 0

    /// The most room between lines where no limit was set.
    public static let noMaximum = 10_000_000.0

    /// A style that changes nothing.
    public init() {}

    var writingDirection: WritingDirection { direction == 0 ? .leftToRight : direction == 1 ? .rightToLeft : .natural }

    var style: ParagraphStyle {
        var style = ParagraphStyle()
        style.alignment = switch alignment {
        case 0: .left
        case 1: .right
        case 2: .center
        case 3: .justified
        default: .natural
        }
        style.breaking = switch lineBreakMode {
        case 1: .characters
        case 2: .clipped
        case 3: .truncated(.start)
        case 4: .truncated(.end)
        case 5: .truncated(.middle)
        default: .words
        }
        (style.firstLineIndent, style.indent, style.tailIndent) = (firstLineHeadIndent, headIndent, tailIndent)
        (style.lineHeightMultiple, style.minimumLineHeight, style.maximumLineHeight) = (lineHeightMultiple, minimumLineHeight, maximumLineHeight)
        style.lineSpacing = lineSpacing
        // Without a least, spacing below nothing brings lines closer.
        if minimumLineSpacing != 0 { style.minimumLineSpacing = minimumLineSpacing }
        if maximumLineSpacing < Paragraph.noMaximum { style.maximumLineSpacing = maximumLineSpacing }
        (style.spacing, style.spacingBefore) = (spacing, spacingBefore)
        return style
    }

    var tabStops: TabStops {
        TabStops(tabs.map { tabs in
            tabs.map { TabStop(at: $0.location, alignment: Self.tabAlignment($0.alignment), terminators: $0.terminators) }
        } ?? Self.standardStops, interval: tabInterval)
    }

    /// QUIRK: The twelve stops of a paragraph that is given none are at the left, so in one that runs right to left the text after a tab ends
    /// at them. They are those of text without a paragraph style, too. Observed on macOS 27.0.1 in lines of six texts with no style, an
    /// empty one, and ones with a direction or an interval only; `checkStandardTabs` in the CoreText tests pins it.
    static let standardStops = (1 ... 12).map { TabStop(at: 28 * Double($0), alignment: .left) }

    /// The stops of text whose paragraph has no style.
    static let standardTabs = TabStops(standardStops)

    /// QUIRK: A stop's left and right are sides of the line, so in a paragraph that runs right to left the text after a tab ends at a left stop
    /// and starts at a right one. Natural and justified stops are where the text starts in both. Observed on macOS 27.0.1 with each alignment
    /// in both directions; `checkTabSides` in the CoreText tests pins it.
    private static func tabAlignment(_ number: Int) -> TabStop.Alignment {
        switch number {
        case 0: .left
        case 1: .right
        case 2: .center
        default: .start
        }
    }
}
