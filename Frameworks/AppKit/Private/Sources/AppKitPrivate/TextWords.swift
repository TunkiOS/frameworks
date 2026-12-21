/// Words and line breaks in text, as attributed strings find them for double
/// clicks, word steps and line breaking. A word is a run of letters, digits
/// and marks; an apostrophe between two of them belongs to the word. Text is
/// an array of UTF-16 code units.
public enum TextWords {
    /// Whether the unit at the index is part of a word.
    public static func isWordCharacter(_ units: [UInt16], _ index: Int) -> Bool {
        guard index >= 0, index < units.count else { return false }
        let unit = units[index]
        if unit == 0x27 || unit == 0x2019 {
            return index > 0 && index + 1 < units.count && isLetterOrDigit(units[index - 1]) && isLetterOrDigit(units[index + 1])
        }
        return isLetterOrDigit(unit)
    }

    static func isLetterOrDigit(_ unit: UInt16) -> Bool {
        if (0xD800...0xDFFF).contains(unit) { return true }
        guard let scalar = Unicode.Scalar(unit) else { return false }
        let properties = scalar.properties
        return properties.isAlphabetic || properties.numericType != nil || properties.generalCategory == .nonspacingMark
            || properties.generalCategory == .spacingMark
    }

    static func isBlank(_ unit: UInt16) -> Bool { unit == 0x20 || unit == 0x09 || unit == 0xA0 }

    /// Whether the unit is a blank or a line break: what separates the words of a line.
    public static func isBlankOrBreak(_ unit: UInt16) -> Bool { isBlank(unit) || TextNavigation.kind(of: unit) == .newline }

    /// The end of the word at or after the index: what is not a word is passed over, then the word.
    public static func nextWord(_ units: [UInt16], from index: Int) -> Int {
        var i = min(max(index, 0), units.count)
        while i < units.count, !isWordCharacter(units, i) { i += 1 }
        while i < units.count, isWordCharacter(units, i) { i += 1 }
        return i
    }

    /// The start of the word before the index: what is not a word is passed over backwards, then the word.
    public static func previousWord(_ units: [UInt16], from index: Int) -> Int {
        var i = min(max(index, 0), units.count)
        while i > 0, !isWordCharacter(units, i - 1) { i -= 1 }
        while i > 0, isWordCharacter(units, i - 1) { i -= 1 }
        return i
    }

    /// The word around the index; a run of the same blank, or one other character, where the index is not in a word.
    public static func wordRange(_ units: [UInt16], at index: Int) -> (location: Int, length: Int) {
        guard !units.isEmpty else { return (0, 0) }
        let at = min(max(index, 0), units.count - 1)
        var start = at, end = at + 1
        if isWordCharacter(units, at) {
            while start > 0, isWordCharacter(units, start - 1) { start -= 1 }
            while end < units.count, isWordCharacter(units, end) { end += 1 }
        } else if isBlank(units[at]) {
            while start > 0, units[start - 1] == units[at] { start -= 1 }
            while end < units.count, units[end] == units[at] { end += 1 }
        } else if (0xD800...0xDBFF).contains(units[at]), end < units.count {
            end += 1
        }
        return (start, end - start)
    }

    /// Whether a line may break before the unit at the index: after blanks, after a hyphen before a letter, and at the start.
    public static func isBreakOpportunity(_ units: [UInt16], _ index: Int, within start: Int) -> Bool {
        guard index > start, index < units.count else { return index == start }
        let before = units[index - 1], here = units[index]
        if isBlank(here) || TextNavigation.kind(of: here) == .newline { return false }
        if isBlank(before) || TextNavigation.kind(of: before) == .newline { return true }
        if (before == 0x2D || before == 0x2010 || before == 0x2013 || before == 0x2014) && isLetterOrDigit(here) { return index - 1 > start && isLetterOrDigit(units[index - 2]) }
        if here >= 0x3000 || before >= 0x3000 { return true }
        return false
    }

    /// The last place before the index where a line may break, within the range, or nil.
    public static func lineBreak(_ units: [UInt16], before index: Int, within range: (location: Int, length: Int)) -> Int? {
        let end = min(range.location + range.length, units.count)
        var i = min(index, end) - 1
        while i >= range.location {
            if isBreakOpportunity(units, i, within: range.location) { return i }
            i -= 1
        }
        return nil
    }

    /// Where a word may be split by a hyphen before the index: the boundary between syllables nearest it, judged by the
    /// vowels and consonants around it, or nil when no split leaves two letters on each side.
    public static func hyphenationPoint(_ units: [UInt16], before index: Int, within range: (location: Int, length: Int)) -> Int? {
        let word = wordRange(units, at: max(index - 1, range.location))
        guard isWordCharacter(units, max(index - 1, 0)) else { return nil }
        let first = max(word.location, range.location) + 2, last = min(word.location + word.length, range.location + range.length) - 2
        var i = min(index, last)
        func vowel(_ u: UInt16) -> Bool { "aeiouyAEIOUY".utf16.contains(u) }
        while i >= first {
            if !vowel(units[i]) && vowel(units[i + 1]) { return i }
            i -= 1
        }
        return nil
    }
}
