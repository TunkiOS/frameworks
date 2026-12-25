import SwiftText

/// The glyphs of a line that are beside one another, by the name the framework has for them.
public typealias TextRun = SwiftText.TextRun

extension TextRun {
    /// The font it is drawn in where that isn't its text's.
    public var fallbackFont: SizedFont? {
        isFallback ? Typeface.of(font.face).map { SizedFont($0, size: font.size, matrix: font.matrix).standIn($0) } : nil
    }

    /// Core Text's flags: right to left 1, its glyphs not in their characters' order 2, and drawn with a matrix 4.
    public var status: UInt32 {
        let isInOrder = zip(glyphs, glyphs.dropFirst()).allSatisfy { isRightToLeft ? $0.stringIndex >= $1.stringIndex : $0.stringIndex <= $1.stringIndex }
        return (isRightToLeft ? 1 : 0) | (isInOrder ? 0 : 2) | (font.matrix == .identity && !isVertical ? 0 : 4)
    }

    /// The glyphs from one on: as many as `length` says, or to the end for 0.
    public func part(_ location: Int, _ length: Int) -> Range<Int> {
        let first = min(max(location, 0), glyphs.count)
        return first ..< (length > 0 ? first + min(length, glyphs.count - first) : glyphs.count)
    }
}
