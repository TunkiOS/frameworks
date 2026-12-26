// What fingers and pointers do to a text's selection: how many taps in a row
// a tap is, what a drag selects from where it began, which end of the
// selection a click with the Shift key moves, and which end a finger takes
// hold of. The rules for a pointer were read from the system's text fields
// and text views on Mac Catalyst 27.0, by sending mouse events to them inside
// a program; TextPointingTests pins them.

/// The size of text a drag selects by: characters after one press, words after two, paragraphs after three.
public enum TextSelectionStep: Equatable, Sendable {
    case character, word, paragraph

    /// The step of the press that is the `count`th in a row; a series starts over after the third.
    public init(pressCount count: Int) {
        switch (max(count, 1) - 1) % 3 {
        case 0: self = .character
        case 1: self = .word
        default: self = .paragraph
        }
    }
}

extension TextBoundaries {
    /// What a press selects at a position by a step: an insertion point, a word or a paragraph.
    /// QUIRK: a second press before the first word takes that word in too, where select stops at its start; observed with
    /// a mouse in a text field on Mac Catalyst 27.0, pinned by TextPointingTests.
    public func span(at position: Int, by step: TextSelectionStep) -> TextSpan {
        switch step {
        case .character: return TextSpan(location: position, length: 0)
        case .word:
            if let first = words().first, position < first.start { return TextSpan(from: position, to: first.end) }
            return selectionSpan(at: position) ?? TextSpan(location: position, length: 0)
        case .paragraph: return paragraphSpan(at: position)
        }
    }

    /// What a drag that began with `anchor` selected covers once it reaches a position: everything from the anchor to
    /// what the step picks there.
    /// QUIRK: a drag back into the anchor selects the anchor alone again, so the selection never gets smaller than the
    /// word a second press selected. Observed by dragging a mouse over a text field on Mac Catalyst 27.0, pinned by
    /// TextPointingTests.
    public func dragSpan(from anchor: TextSpan, to position: Int, by step: TextSelectionStep) -> TextSpan {
        let reached = span(at: position, by: step)
        return TextSpan(from: min(anchor.location, reached.location), to: max(anchor.end, reached.end))
    }
}

extension TextSpan {
    /// The selection a press with the Shift key leaves: a position before the selection becomes its start, and any
    /// other its end, whichever end is nearer.
    /// QUIRK: with units 5 to 15 selected, a press at 7 selects 5 to 7 and one at 2 selects 2 to 15; observed with a
    /// mouse in a text field on Mac Catalyst 27.0, pinned by TextPointingTests.
    public func extended(to position: Int) -> TextSpan {
        position < location ? TextSpan(from: position, to: end) : TextSpan(from: location, to: position)
    }

    /// The span after one of its ends was dragged to a position. The other end stays, and at least `least` units,
    /// one character, stay between them, so a selection does not turn into an insertion point under the finger.
    public func moving(end movesEnd: Bool, to position: Int, least: Int, length: Int) -> TextSpan {
        let least = min(max(least, 1), length)
        if movesEnd { return TextSpan(from: location, to: min(max(position, location + least), length)) }
        return TextSpan(from: max(min(position, end - least), 0), to: end)
    }
}

/// Counts taps that follow each other closely in time and place.
public struct TapSeries: Equatable, Sendable {
    /// How long, in seconds, the next tap may take to come.
    public var interval: Double
    /// How far, in points, it may land from the one before.
    public var distance: Double
    /// The tap being counted, 1 for the first; 0 before any.
    public private(set) var count = 0
    private var last: (time: Double, x: Double, y: Double)?

    /// A series with no taps yet.
    public init(interval: Double = 0.35, distance: Double = 45) {
        self.interval = interval
        self.distance = distance
    }

    /// Notes a touch that lands, and gives its number in the series.
    @discardableResult
    public mutating func land(time: Double, x: Double, y: Double) -> Int {
        if let last, time - last.time <= interval, ((x - last.x) * (x - last.x) + (y - last.y) * (y - last.y)).squareRoot() <= distance {
            count += 1
        } else {
            count = 1
        }
        last = (time, x, y)
        return count
    }

    /// Notes when the touch lifted, from which the wait for the next is counted.
    public mutating func lift(time: Double) { last?.time = time }

    /// Forgets the series: the touch turned out to be no tap.
    public mutating func end() { count = 0; last = nil }

    public static func == (a: TapSeries, b: TapSeries) -> Bool {
        a.interval == b.interval && a.distance == b.distance && a.count == b.count
            && a.last?.time == b.last?.time && a.last?.x == b.last?.x && a.last?.y == b.last?.y
    }
}
