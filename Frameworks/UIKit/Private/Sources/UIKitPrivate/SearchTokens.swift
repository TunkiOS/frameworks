// The place of tokens in a search field's text: each token stands for one
// character, and every token comes before the typed text.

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
