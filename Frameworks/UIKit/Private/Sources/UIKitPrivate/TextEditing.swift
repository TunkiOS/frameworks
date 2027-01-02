// The state behind an editable text: its characters, the selection, and
// the marked text an input method is composing. Positions count UTF-16
// code units. Every edit keeps the selection and the marked range inside
// the text. Text fields and text views keep one of these and report its
// changes to their delegates.

/// A selected or marked part of a text: a location and a length in UTF-16 code units.
public struct TextSpan: Equatable, Sendable {
    /// Where the span starts.
    public var location: Int
    /// How many units it covers.
    public var length: Int
    /// Where it ends.
    public var end: Int { location + length }

    /// A span from a location, of a length.
    public init(location: Int, length: Int) {
        self.location = location
        self.length = length
    }

    /// The span between two positions, in either order.
    public init(from a: Int, to b: Int) {
        location = min(a, b)
        length = abs(b - a)
    }

    /// Whether the span covers nothing.
    public var isEmpty: Bool { length == 0 }
}

/// What an edit changed: the range of the old text replaced and the text put there.
public struct TextChange: Equatable, Sendable {
    /// The part of the text before the change that was replaced.
    public var replaced: TextSpan
    /// The text put in its place.
    public var inserted: String
    /// Whether it was made at the insertion point or to marked text, and not to a selection or a range.
    public var atInsertionPoint = false
    /// Whether the selection is another than before.
    public var movesSelection = true
}

/// The text, selection and marked text of an editable text.
public struct TextEditingState: Equatable, Sendable {
    /// The text as UTF-16 units.
    public private(set) var units: [UInt16]
    /// The selected part; an empty selection is the insertion point.
    public private(set) var selection: TextSpan
    /// The text being composed by an input method, if any.
    public private(set) var marked: TextSpan?
    /// Which part of the marked text the input method has selected, relative to the marked text.
    public private(set) var markedSelection: TextSpan?

    /// A text with the insertion point at its end.
    public init(_ text: String = "") {
        units = Array(text.utf16)
        selection = TextSpan(location: units.count, length: 0)
    }

    /// The text.
    public var text: String { String(decoding: units, as: UTF16.self) }
    /// Its length in UTF-16 units.
    public var length: Int { units.count }
    /// Whether there is any text.
    public var hasText: Bool { !units.isEmpty }

    /// The text of a span, clamped to the text.
    public func text(in span: TextSpan) -> String {
        let clamped = clamp(span)
        return String(decoding: units[clamped.location..<clamped.end], as: UTF16.self)
    }

    /// A span cut to fit the text.
    public func clamp(_ span: TextSpan) -> TextSpan {
        let start = min(max(span.location, 0), units.count)
        let end = min(max(span.end, start), units.count)
        return TextSpan(location: start, length: end - start)
    }

    // MARK: Positions

    /// A position moved by an offset, or nil if it would leave the text.
    public func position(_ position: Int, offsetBy offset: Int) -> Int? {
        let moved = position + offset
        return moved >= 0 && moved <= units.count ? moved : nil
    }

    /// The span one composed character long next to a position, before it or after it, or nil at that end of the text.
    public func characterSpan(extending position: Int, forward: Bool) -> TextSpan? {
        let boundaries = TextBoundaries(units: units)
        if forward {
            guard let next = boundaries.nextCharacter(after: position) else { return nil }
            return TextSpan(from: position, to: next)
        }
        guard let previous = boundaries.previousCharacter(before: position) else { return nil }
        return TextSpan(from: previous, to: position)
    }

    // MARK: Changing the text

    /// Replaces the whole text; the insertion point goes to the end and marked text is dropped.
    public mutating func setText(_ text: String) {
        units = Array(text.utf16)
        selection = TextSpan(location: units.count, length: 0)
        marked = nil
        markedSelection = nil
    }

    /// Selects a span, cut to fit the text.
    public mutating func select(_ span: TextSpan) {
        selection = clamp(span)
    }

    /// Replaces a span with text. The selection keeps its place: one after the span moves with the change, one that
    /// overlaps the span ends after the new text. Marked text that the span touches is no longer marked.
    @discardableResult
    public mutating func replace(_ span: TextSpan, with text: String) -> TextChange {
        let range = clamp(span)
        let new = Array(text.utf16)
        units.replaceSubrange(range.location..<range.end, with: new)
        let delta = new.count - range.length
        if selection.location >= range.end {
            selection.location += delta
        } else if selection.end > range.location {
            selection = TextSpan(location: range.location + new.count, length: 0)
        }
        if let mark = marked {
            if mark.location >= range.end {
                marked = TextSpan(location: mark.location + delta, length: mark.length)
            } else if mark.end > range.location || (mark.isEmpty && mark.location == range.location) {
                marked = nil
                markedSelection = nil
            }
        }
        selection = clamp(selection)
        return TextChange(replaced: range, inserted: text)
    }

    /// Replaces a range as a program or an input method does: the insertion point goes after the new text.
    /// QUIRK: wherever it was; observed on Mac Catalyst 27.0, pinned by runTextUndoTests.
    @discardableResult
    public mutating func replaceRange(_ span: TextSpan, with text: String) -> TextChange {
        let before = selection
        var change = replace(span, with: text)
        selection = TextSpan(location: change.replaced.location + text.utf16.count, length: 0)
        change.movesSelection = selection != before
        return change
    }

    /// Types text: it replaces the marked text if there is some, else the selection, and the insertion point goes after it.
    @discardableResult
    public mutating func insert(_ text: String) -> TextChange {
        let before = selection, target = marked ?? selection, atInsertionPoint = marked != nil || selection.isEmpty
        marked = nil
        markedSelection = nil
        var change = replace(target, with: text)
        change.atInsertionPoint = atInsertionPoint
        selection = TextSpan(location: target.location + text.utf16.count, length: 0)
        change.movesSelection = selection != before
        return change
    }

    /// Deletes backward: the selection if there is one, else the composed character before the insertion point.
    /// Returns nil when there is nothing to delete.
    @discardableResult
    public mutating func deleteBackward() -> TextChange? {
        if let mark = marked {
            let target = mark.isEmpty ? (characterSpan(extending: mark.location, forward: false) ?? mark) : mark
            marked = nil
            markedSelection = nil
            guard !target.isEmpty else { return nil }
            var change = replace(target, with: "")
            change.atInsertionPoint = true
            selection = TextSpan(location: target.location, length: 0)
            return change
        }
        let atInsertionPoint = selection.isEmpty
        let target = atInsertionPoint ? characterSpan(extending: selection.location, forward: false) : selection
        guard let target, !target.isEmpty else { return nil }
        var change = replace(target, with: "")
        change.atInsertionPoint = atInsertionPoint
        selection = TextSpan(location: target.location, length: 0)
        return change
    }

    /// Puts marked text in place of the marked text, or of the selection when nothing is marked, and selects the part of
    /// it the input method asks for. Empty marked text removes the marking.
    @discardableResult
    public mutating func setMarkedText(_ text: String, selectedRange: TextSpan) -> TextChange {
        let before = selection, target = marked ?? selection, atInsertionPoint = marked != nil || selection.isEmpty
        marked = nil
        markedSelection = nil
        var change = replace(target, with: text)
        change.atInsertionPoint = atInsertionPoint
        let length = text.utf16.count
        let inner = TextSpan(location: min(max(selectedRange.location, 0), length),
                             length: min(max(selectedRange.length, 0), max(length - min(max(selectedRange.location, 0), length), 0)))
        if length > 0 {
            marked = TextSpan(location: target.location, length: length)
            markedSelection = inner
        }
        selection = TextSpan(location: target.location + inner.location, length: inner.length)
        change.movesSelection = selection != before
        return change
    }

    /// Keeps the marked text as ordinary text; the insertion point goes after it.
    public mutating func unmarkText() {
        guard let mark = marked else { return }
        marked = nil
        markedSelection = nil
        selection = TextSpan(location: mark.end, length: 0)
    }
}
