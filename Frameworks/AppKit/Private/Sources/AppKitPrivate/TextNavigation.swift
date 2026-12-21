/// Moving through text by characters, words, lines and paragraphs. Text is
/// an array of UTF-16 code units and positions count those units, as text
/// ranges do. Every function clamps its position into the text.
public enum TextNavigation {
    /// What a code unit counts as when words are told apart.
    public enum Kind: Equatable {
        /// A letter, digit, or part of a surrogate pair.
        case word
        /// A space, tab or other blank that does not end a line.
        case space
        /// A line or paragraph break.
        case newline
        /// Everything else: punctuation and symbols.
        case other
    }

    /// The kind of a code unit.
    public static func kind(of unit: UInt16) -> Kind {
        if unit == 0x0A || unit == 0x0D || unit == 0x2028 || unit == 0x2029 || unit == 0x85 { return .newline }
        if (0xD800...0xDFFF).contains(unit) { return .word }
        guard let scalar = Unicode.Scalar(unit) else { return .other }
        let properties = scalar.properties
        if properties.isWhitespace { return .space }
        if properties.isAlphabetic || properties.numericType != nil || scalar == "_" { return .word }
        switch properties.generalCategory {
        case .nonspacingMark, .spacingMark, .enclosingMark: return .word
        default: return .other
        }
    }

    private static func isTrailSurrogate(_ unit: UInt16) -> Bool { (0xDC00...0xDFFF).contains(unit) }
    private static func isMark(_ unit: UInt16) -> Bool {
        guard let scalar = Unicode.Scalar(unit) else { return false }
        switch scalar.properties.generalCategory {
        case .nonspacingMark, .spacingMark, .enclosingMark: return true
        default: return false
        }
    }

    /// The position of the next character boundary after `index`, which steps over a surrogate pair and the combining marks after a letter.
    public static func nextCharacter(in text: [UInt16], from index: Int) -> Int {
        var i = min(max(index, 0), text.count)
        guard i < text.count else { return text.count }
        if text[i] == 0x0D, i + 1 < text.count, text[i + 1] == 0x0A { return i + 2 }
        i += (0xD800...0xDBFF).contains(text[i]) && i + 1 < text.count && isTrailSurrogate(text[i + 1]) ? 2 : 1
        while i < text.count, isMark(text[i]) { i += 1 }
        return i
    }

    /// The position of the character boundary before `index`.
    public static func previousCharacter(in text: [UInt16], from index: Int) -> Int {
        var i = min(max(index, 0), text.count)
        guard i > 0 else { return 0 }
        while i > 1, isMark(text[i - 1]) { i -= 1 }
        i -= 1
        if text[i] == 0x0A, i > 0, text[i - 1] == 0x0D { return i - 1 }
        if isTrailSurrogate(text[i]), i > 0, (0xD800...0xDBFF).contains(text[i - 1]) { i -= 1 }
        return i
    }

    /// The start of the word at or before `index`, skipping blanks and punctuation first: where moving a word to the left stops.
    public static func previousWordStart(in text: [UInt16], from index: Int) -> Int {
        var i = min(max(index, 0), text.count)
        while i > 0, kind(of: text[i - 1]) != .word { i -= 1 }
        while i > 0, kind(of: text[i - 1]) == .word { i -= 1 }
        return i
    }

    /// The end of the word at or after `index`, skipping blanks and punctuation first: where moving a word to the right stops.
    public static func nextWordEnd(in text: [UInt16], from index: Int) -> Int {
        var i = min(max(index, 0), text.count)
        while i < text.count, kind(of: text[i]) != .word { i += 1 }
        while i < text.count, kind(of: text[i]) == .word { i += 1 }
        return i
    }

    /// The range of the run of like characters that holds `index`: a word, a run of blanks or a run of punctuation. At the end of the text it is the last run.
    public static func wordRange(in text: [UInt16], at index: Int) -> (location: Int, length: Int) {
        guard !text.isEmpty else { return (0, 0) }
        let at = min(max(index, 0), text.count - 1)
        let k = kind(of: text[at])
        if k == .newline { return (at, 1) }
        var start = at, end = at + 1
        while start > 0, kind(of: text[start - 1]) == k { start -= 1 }
        while end < text.count, kind(of: text[end]) == k { end += 1 }
        return (start, end - start)
    }

    /// The range of the paragraph that holds `index`, with its line break, and the range without the break.
    public static func paragraphRange(in text: [UInt16], at index: Int) -> (full: (location: Int, length: Int), content: (location: Int, length: Int)) {
        let at = min(max(index, 0), text.count)
        var start = at
        while start > 0, kind(of: text[start - 1]) != .newline { start -= 1 }
        var end = at
        while end < text.count, kind(of: text[end]) != .newline { end += 1 }
        var full = end
        if full < text.count { full += text[end] == 0x0D && full + 1 < text.count && text[full + 1] == 0x0A ? 2 : 1 }
        return ((start, full - start), (start, end - start))
    }

    /// Where the range of a selection ends up after `length` units replace `range`: a position inside the replaced text goes to its start, one after it moves by the difference.
    public static func position(_ position: Int, afterReplacing range: (location: Int, length: Int), withLength length: Int) -> Int {
        if position <= range.location { return position }
        if position >= range.location + range.length { return position - range.length + length }
        return range.location
    }
}
