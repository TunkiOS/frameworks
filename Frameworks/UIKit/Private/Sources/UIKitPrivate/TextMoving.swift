// Moving part of a text with a drag: what is taken away along with it, and where it ends up.

extension TextEditingState {
    /// The span to delete so that one word taken out leaves no double space behind: the span with the space before it,
    /// or at the start of the text the space after it. Anything that is not whole words is deleted as it is.
    ///
    /// Taking "wide" out of "hello wide world" leaves "hello world", taking "hello" out leaves "wide world", and taking
    /// "id" out leaves "hello we world"; observed on Mac Catalyst 27.0 by ending a drag of the selection of a text view
    /// with a move, pinned by TextMovingTests.
    public func smartDeletion(of span: TextSpan) -> TextSpan {
        guard !span.isEmpty, span.location >= 0, span.end <= units.count else { return span }
        func isSpace(_ index: Int) -> Bool { units[index] == 0x20 }
        func isWord(_ index: Int) -> Bool { Unicode.Scalar(units[index]).map { $0.properties.isAlphabetic || $0.properties.numericType != nil } ?? true }
        guard !isSpace(span.location), !isSpace(span.end - 1) else { return span }
        let atStart = span.location == 0, atEnd = span.end == units.count
        guard atStart || !isWord(span.location - 1), atEnd || !isWord(span.end) else { return span }
        if !atStart, isSpace(span.location - 1) { return TextSpan(from: span.location - 1, to: span.end) }
        if atStart, !atEnd, isSpace(span.end) { return TextSpan(from: span.location, to: span.end + 1) }
        return span
    }

    /// Moves a span to a position, selected in its new place. Returns whether it went anywhere: a position in the span
    /// or at its ends leaves the text as it is.
    @discardableResult
    public mutating func move(_ span: TextSpan, to position: Int) -> Bool {
        guard !span.isEmpty, position < span.location || position > span.end, span.location >= 0, span.end <= units.count, position >= 0, position <= units.count else { return false }
        let moved = text(in: span)
        replace(span, with: "")
        let place = position > span.end ? position - span.length : position
        replace(TextSpan(location: place, length: 0), with: moved)
        select(TextSpan(location: place, length: span.length))
        return true
    }
}
