/// Text whose parts can be put together again when changes are taken back: attributed text for a view, a string in a test.
public protocol TextUndoContent {
    /// How many UTF-16 units it has.
    var undoLength: Int { get }
    /// This text followed by another.
    func undoAppending(_ other: Self) -> Self
}

/// A change to a text that can be taken back: `removed` stood at `location`, where `insertedLength` units stand now.
///
/// What was put in is not kept. What stands there when the change is taken back may be something else, as when a
/// program sets the text again while it is typed.
public struct TextUndoStep<Content: TextUndoContent> {
    public enum Kind: Sendable {
        /// Typing, deleting, attributed or marked text.
        case typing
        /// A range that a program or an input method replaced.
        case replacing
    }

    public var location: Int
    public var removed: Content
    public var insertedLength: Int
    public var kind: Kind

    public init(location: Int, removed: Content, insertedLength: Int, kind: Kind) {
        self.location = location
        self.removed = removed
        self.insertedLength = insertedLength
        self.kind = kind
    }

    /// What the step put in.
    public var span: TextSpan { TextSpan(location: location, length: insertedLength) }

    /// Takes in a change typed right after this one, so that both are taken back as one, or returns false.
    ///
    /// QUIRK: what is typed, deleted or composed at the end of what was typed before is one change with it, and so are
    /// letters deleted one after the other; a selection that is typed over or deleted, and typing anywhere else, is a
    /// change of its own. Observed on Mac Catalyst 27.0 in what the delegate is asked when changes are taken back,
    /// pinned by runTextUndoTests.
    /// - Parameter continues: whether the change was made at the insertion point or to marked text, not to a selection.
    public mutating func absorb(_ next: TextUndoStep, continues: Bool) -> Bool {
        guard continues, kind == .typing, next.kind == .typing else { return false }
        let length = next.removed.undoLength, end = next.location + length
        if next.location >= location, end == span.end {
            insertedLength += next.insertedLength - length
            return true
        }
        if insertedLength == 0, next.insertedLength == 0, end == location {
            location = next.location
            removed = next.removed.undoAppending(removed)
            return true
        }
        return false
    }
}

extension TextUndoStep: Sendable where Content: Sendable {}

/// What is selected while the changes of one undo are made one after the other.
public struct TextUndoSelection: Sendable {
    private var span: TextSpan?
    private var replaces = false

    public init() {}

    /// The selection after a change.
    ///
    /// QUIRK: it is what the last change put back. But from the first replaced range on it covers the replaced ranges
    /// alone, all of them, and keeps its place in the text while others are made. Observed on Mac Catalyst 27.0, pinned by
    /// runTextUndoTests.
    public mutating func made(at location: Int, removing removed: Int, inserting inserted: Int, replacing: Bool) -> TextSpan {
        let new = TextSpan(location: location, length: inserted)
        guard replaces, let old = span else {
            span = new
            replaces = replacing
            return new
        }
        let delta = inserted - removed
        var start = old.location, end = old.end
        if start >= location + removed {
            start += delta
            end += delta
        } else if end > location {
            start = min(start, location)
            end = max(end + delta, location)
        }
        if replacing {
            start = min(start, new.location)
            end = max(end, new.end)
        }
        let result = TextSpan(from: start, to: end)
        span = result
        return result
    }
}
