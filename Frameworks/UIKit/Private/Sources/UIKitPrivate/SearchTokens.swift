// The place of tokens in a search field's text: each token stands for one
// character, and every token comes before the typed text.

/// The sizes of the rounded box a token is shown in: its icon, then its name, with room around them.
/// QUIRK: these are the frames of the views a search field shows a token with, for eight icons and three fonts on Mac
/// Catalyst 27.0, pinned by runSearchTokenChipTests of the framework's tests.
public struct SearchTokenChip: Equatable, Sendable {
    /// How far the corners are rounded, the room before, between and after the parts, and over and under the name.
    public static let cornerRadius = 4.0, space = 4.0, rise = 2.0
    /// The room on each side of the box that is the token's too.
    public static let side = 1.5

    /// The width of the box.
    public var width: Double
    /// Where the icon and the name start in it.
    public var iconX, textX: Double

    /// The box for an icon, or none, and a name, whose width is taken to half a point.
    public init(iconWidth: Double?, textWidth: Double) {
        iconX = SearchTokenChip.space
        textX = SearchTokenChip.space + (iconWidth.map { $0 + SearchTokenChip.space } ?? 0)
        width = textX + (textWidth * 2).rounded(.up) / 2 + SearchTokenChip.space
    }

    /// The room the token takes on the line, with as much again after it where text follows and not another token.
    public func advance(beforeText: Bool) -> Double { width + (beforeText ? 3 : 2) * SearchTokenChip.side }
}

/// Where tokens and text sit in a search field's text.
public struct SearchTokenText: Equatable, Sendable {
    /// How many tokens lead the text.
    public var tokenCount: Int
    /// The length of the whole text, tokens included.
    public var length: Int

    /// The layout of a text that starts with some tokens.
    public init(tokenCount: Int, length: Int) {
        self.tokenCount = tokenCount
        self.length = max(length, tokenCount)
    }

    /// The span of the typed text after the tokens.
    public var textualSpan: TextSpan { TextSpan(location: tokenCount, length: length - tokenCount) }

    /// Where the token at an index stands, kept inside the tokens and one past them.
    public func offset(ofToken index: Int) -> Int { min(max(index, 0), tokenCount) }

    /// The indexes of the tokens a span takes in, wholly or in part.
    public func tokens(in span: TextSpan) -> Range<Int> {
        let start = min(max(span.location, 0), tokenCount)
        let end = min(max(span.end, start), tokenCount)
        return start..<end
    }

    /// The part of a span that covers typed text, empty at the start of the text when it covers none.
    public func textualPart(of span: TextSpan) -> TextSpan {
        let start = min(max(span.location, tokenCount), length)
        let end = min(max(span.end, start), length)
        return TextSpan(location: start, length: end - start)
    }
}
