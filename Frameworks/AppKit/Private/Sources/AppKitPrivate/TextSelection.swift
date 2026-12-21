/// A selection in text: a range of UTF-16 positions and the end of it that
/// stays put while the other is moved. The functions that move it take the
/// text and give a position; `move(to:extending:in:)` applies one.
public struct TextSelection: Equatable {
    /// Where the selected range starts.
    public var location = 0
    /// How many units are selected; zero for an insertion point.
    public var length = 0
    /// The end that does not move when the selection is extended.
    public var anchor = 0

    /// An insertion point at the start of the text.
    public init() {}

    /// The selection of the range, anchored at its start.
    public init(location: Int, length: Int) {
        self.location = location
        self.length = length
        anchor = location
    }

    /// The end of the range that moves.
    public var movingEnd: Int { anchor == location ? location + length : location }

    /// Keeps the range inside text of this length.
    public mutating func clamp(toLength total: Int) {
        location = min(max(location, 0), total)
        length = min(max(length, 0), total - location)
        anchor = min(max(anchor, location), location + length)
    }

    /// Selects a range inside the text and anchors it at its start.
    public mutating func select(location newLocation: Int, length newLength: Int, textLength total: Int) {
        let start = min(max(newLocation, 0), total)
        self = TextSelection(location: start, length: min(max(newLength, 0), total - start))
    }

    /// Moves the moving end to a position, or the whole selection to it as an insertion point; the position is kept inside the text.
    public mutating func move(to index: Int, extending: Bool, textLength total: Int) {
        let target = min(max(index, 0), total)
        if !extending { anchor = target }
        location = min(anchor, target)
        length = abs(anchor - target)
    }

    /// Where the selection goes when a character left or right is asked for: the edge of a selected range, or a step from an insertion point.
    public func collapsedMove(left: Bool, in text: [UInt16]) -> Int {
        guard length == 0 else { return left ? location : location + length }
        return step(left: left, in: text)
    }

    /// One character from the moving end, never inside a surrogate pair or a combining sequence.
    public func step(left: Bool, in text: [UInt16]) -> Int {
        left ? TextNavigation.previousCharacter(in: text, from: movingEnd) : TextNavigation.nextCharacter(in: text, from: movingEnd)
    }

    /// The start of the word before the moving end, or the end of the word after it.
    public func word(forward: Bool, in text: [UInt16]) -> Int {
        forward ? TextNavigation.nextWordEnd(in: text, from: movingEnd) : TextNavigation.previousWordStart(in: text, from: movingEnd)
    }

    /// The range that deleting up to a position takes out: the selection if there is one, else between the insertion point and the position.
    public func deletionRange(to other: Int) -> (location: Int, length: Int) {
        guard length == 0 else { return (location, length) }
        return (min(location, other), abs(other - location))
    }
}
