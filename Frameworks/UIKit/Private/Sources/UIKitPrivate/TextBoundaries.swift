// The boundaries of the text units a string tokenizer knows: characters,
// words, sentences, paragraphs, lines and the whole document. Text is an
// array of UTF-16 code units and positions count those units, as text
// ranges do.
//
// A unit covers a range of the text. Going forward, a position is inside a
// unit when the unit starts at or before it and ends after it; going
// backward, when the unit starts before it and ends at or after it. Moving
// to a boundary goes to the end (forward) or start (backward) of the unit
// the position is inside, and from a position that is in no unit, to the
// start of the next unit or the end of the previous one. A position is at a
// boundary going forward where a unit ends, and going backward where a
// unit starts. Read from the system's string tokenizer on Mac Catalyst 27.0
// and pinned by TextBoundariesTests.

/// The sizes of text a tokenizer steps through, with the raw values of `UITextGranularity`.
public enum TextGranularity: Int, Sendable {
    case character = 0
    case word = 1
    case sentence = 2
    case paragraph = 3
    case line = 4
    case document = 5
}

/// A range of UTF-16 code units.
public struct TextUnitRange: Equatable, Sendable {
    /// Where the range starts.
    public var start: Int
    /// Where the range ends, after its last unit.
    public var end: Int

    /// A range from one position to another.
    public init(start: Int, end: Int) {
        self.start = start
        self.end = end
    }
}

/// Finds text units in a text.
public struct TextBoundaries: Sendable {
    /// The text.
    public let units: [UInt16]

    /// Boundaries in the text.
    public init(units: [UInt16]) { self.units = units }

    /// Boundaries in a string's UTF-16 units.
    public init(_ string: String) { self.units = Array(string.utf16) }

    /// The units of a granularity, in order. Characters and the document have none of their own: a tokenizer treats them
    /// apart. Lines are paragraphs here, as there is no layout to break them.
    public func ranges(of granularity: TextGranularity) -> [TextUnitRange] {
        switch granularity {
        case .word: return words()
        case .sentence: return sentences()
        case .paragraph, .line: return paragraphs()
        case .character, .document: return []
        }
    }

    // MARK: The questions a tokenizer answers

    /// Whether a position is at a boundary of a unit in a direction.
    /// QUIRK: no position is at a character boundary; only the two ends of the text are at a document boundary, the end
    /// going forward and the start going backward. Observed on Mac Catalyst 27.0 through UITextInputStringTokenizer, pinned
    /// by TextBoundariesTests.
    public func isPosition(_ position: Int, atBoundary granularity: TextGranularity, forward: Bool) -> Bool {
        switch granularity {
        case .character: return false
        case .document: return forward ? position == units.count : position == 0
        default:
            let ranges = ranges(of: granularity)
            return forward ? ranges.contains { $0.end == position } : ranges.contains { $0.start == position }
        }
    }

    /// Whether a position is inside a unit in a direction.
    /// QUIRK: no position is inside a character or the document; observed as for `isPosition(_:atBoundary:forward:)`.
    public func isPosition(_ position: Int, withinUnit granularity: TextGranularity, forward: Bool) -> Bool {
        enclosing(position, granularity, forward: forward) != nil
    }

    /// The position a step to the next boundary in a direction reaches, or nil where there is none.
    /// QUIRK: a document step never reaches a position. Observed as for `isPosition(_:atBoundary:forward:)`.
    public func position(from position: Int, toBoundary granularity: TextGranularity, forward: Bool) -> Int? {
        guard position >= 0, position <= units.count else { return nil }
        switch granularity {
        case .character:
            return forward ? nextCharacter(after: position) : previousCharacter(before: position)
        case .document:
            return nil
        default:
            if let unit = enclosing(position, granularity, forward: forward) { return forward ? unit.end : unit.start }
            let ranges = ranges(of: granularity)
            return forward ? ranges.first { $0.start > position }?.start : ranges.last { $0.end < position }?.end
        }
    }

    /// The unit a position is inside in a direction, or nil.
    public func rangeEnclosing(_ position: Int, granularity: TextGranularity, forward: Bool) -> TextUnitRange? {
        enclosing(position, granularity, forward: forward)
    }

    private func enclosing(_ position: Int, _ granularity: TextGranularity, forward: Bool) -> TextUnitRange? {
        switch granularity {
        case .character, .document: return nil
        default:
            return ranges(of: granularity).first { forward ? ($0.start <= position && position < $0.end) : ($0.start < position && position <= $0.end) }
        }
    }

    // MARK: Characters

    /// The position after the character that starts at a position: a surrogate pair and the marks after it count as one.
    public func nextCharacter(after position: Int) -> Int? {
        guard position < units.count, position >= 0 else { return nil }
        var i = position + 1
        if isLead(units[position]), i < units.count, isTrail(units[i]) { i += 1 }
        while i < units.count, isMark(at: i) { i += isLead(units[i]) && i + 1 < units.count ? 2 : 1 }
        return i
    }

    /// The position where the character before a position starts.
    public func previousCharacter(before position: Int) -> Int? {
        guard position > 0, position <= units.count else { return nil }
        var i = position - 1
        while true {
            if isTrail(units[i]), i > 0, isLead(units[i - 1]) { i -= 1 }
            guard i > 0, isMark(at: i) else { break }
            i -= 1
        }
        return i
    }

    /// The range of the composed character a position is in or starts.
    public func characterRange(at position: Int) -> TextUnitRange? {
        guard position >= 0, position < units.count else { return nil }
        var start = position
        while start > 0, isTrail(units[start]) || isMark(at: start) { start = previousCharacter(before: start) ?? 0 }
        guard let end = nextCharacter(after: start) else { return nil }
        return TextUnitRange(start: start, end: end)
    }

    private func isLead(_ unit: UInt16) -> Bool { (0xD800...0xDBFF).contains(unit) }
    private func isTrail(_ unit: UInt16) -> Bool { (0xDC00...0xDFFF).contains(unit) }

    private func scalar(at index: Int) -> Unicode.Scalar? {
        let unit = units[index]
        if isLead(unit), index + 1 < units.count, isTrail(units[index + 1]) {
            let value = 0x10000 + ((UInt32(unit) - 0xD800) << 10) + (UInt32(units[index + 1]) - 0xDC00)
            return Unicode.Scalar(value)
        }
        return Unicode.Scalar(unit)
    }

    private func isRegional(at index: Int) -> Bool { scalar(at: index).map { (0x1F1E6...0x1F1FF).contains($0.value) } ?? false }

    private func isMark(at index: Int) -> Bool {
        guard let scalar = scalar(at: index) else { return false }
        if scalar.value == 0x200D || (0xFE00...0xFE0F).contains(scalar.value) || (0x1F3FB...0x1F3FF).contains(scalar.value) { return true }
        if index > 0, units[index - 1] == 0x200D { return true }
        if isRegional(at: index) {
            // The second letter of a flag.
            var before = 0
            while index - 2 * (before + 1) >= 0, isRegional(at: index - 2 * (before + 1)) { before += 1 }
            return before % 2 == 1
        }
        switch scalar.properties.generalCategory {
        case .nonspacingMark, .spacingMark, .enclosingMark: return true
        default: return false
        }
    }

    // MARK: Words

    /// Whether the unit at an index belongs to a word: letters, digits, marks, an apostrophe between two of them, and a
    /// full stop or a comma between two digits.
    /// QUIRK: `3.14`, `12,345` and `1.5e3` are one word each, while an underscore, a colon and a full stop between
    /// letters part two words (`x_y`, `1:30` and `a.b` are two). Observed with a text view's tokenizer on Mac Catalyst
    /// 27.0, pinned by TextBoundariesTests.
    public func isWordUnit(_ index: Int) -> Bool {
        guard index >= 0, index < units.count else { return false }
        let unit = units[index]
        if unit == 0x27 || unit == 0x2019 {
            return index > 0 && index + 1 < units.count && isLetterOrDigit(index - 1) && isLetterOrDigit(index + 1)
        }
        if unit == 0x2E || unit == 0x2C { return index > 0 && index + 1 < units.count && isDigit(index - 1) && isDigit(index + 1) }
        return isLetterOrDigit(index)
    }

    private func isDigit(_ index: Int) -> Bool { scalar(at: index)?.properties.generalCategory == .decimalNumber }

    private func isLetterOrDigit(_ index: Int) -> Bool {
        let unit = units[index]
        if isTrail(unit) { return index > 0 && isLetterOrDigit(index - 1) }
        guard let scalar = scalar(at: index) else { return false }
        let properties = scalar.properties
        if properties.isAlphabetic || properties.numericType != nil { return true }
        switch properties.generalCategory {
        case .nonspacingMark, .spacingMark, .enclosingMark: return true
        default: return false
        }
    }

    /// The words, as runs of word units.
    public func words() -> [TextUnitRange] {
        var found: [TextUnitRange] = []
        var i = 0
        while i < units.count {
            guard isWordUnit(i) else { i += 1; continue }
            let start = i
            while i < units.count, isWordUnit(i) { i += 1 }
            found.append(TextUnitRange(start: start, end: i))
        }
        return found
    }

    // MARK: Sentences and paragraphs

    func isBreak(_ unit: UInt16) -> Bool {
        unit == 0x0A || unit == 0x0D || unit == 0x2028 || unit == 0x2029 || unit == 0x85
    }

    func isSpace(_ unit: UInt16) -> Bool {
        unit == 0x20 || unit == 0x09 || unit == 0xA0 || (0x2000...0x200A).contains(unit) || unit == 0x3000
    }

    /// The paragraphs, each with the line break that ends it (a carriage return and line feed count as one).
    public func paragraphs() -> [TextUnitRange] {
        var found: [TextUnitRange] = []
        var start = 0
        var i = 0
        while i < units.count {
            if isBreak(units[i]) {
                var end = i + 1
                if units[i] == 0x0D, end < units.count, units[end] == 0x0A { end += 1 }
                found.append(TextUnitRange(start: start, end: end))
                start = end
                i = end
            } else {
                i += 1
            }
        }
        if start < units.count { found.append(TextUnitRange(start: start, end: units.count)) }
        return found
    }

    /// The sentences: each ends after a run of full stops, question or exclamation marks and the closing quotes and
    /// brackets after them, with the blanks that follow, or at the end of a paragraph.
    public func sentences() -> [TextUnitRange] {
        var found: [TextUnitRange] = []
        for paragraph in paragraphs() {
            var start = paragraph.start
            var i = paragraph.start
            while i < paragraph.end {
                let unit = units[i]
                guard unit == 0x2E || unit == 0x3F || unit == 0x21 || unit == 0x3002 || unit == 0xFF01 || unit == 0xFF1F else { i += 1; continue }
                var end = i + 1
                while end < paragraph.end, [0x2E, 0x3F, 0x21, 0x22, 0x27, 0x29, 0x5D, 0x2019, 0x201D].contains(units[end]) { end += 1 }
                let closesSentence = end == paragraph.end || isSpace(units[end]) || isBreak(units[end]) || unit >= 0x3000
                guard closesSentence else { i = end; continue }
                while end < paragraph.end, isSpace(units[end]) || isBreak(units[end]) { end += 1 }
                found.append(TextUnitRange(start: start, end: end))
                start = end
                i = end
            }
            if start < paragraph.end { found.append(TextUnitRange(start: start, end: paragraph.end)) }
        }
        return found
    }
}
