// NSScanner's Swift API: the position as a string index, and scanning that
// answers in Swift types, as Apple's Foundation overlay has them.
//
// QUIRK: a hexadecimal number too large for a signed type is the type's
// largest, not its bits. Seen by calling it on macOS 27.0.1; pinned by
// Tests/Scanner.swift.

@available(macOS 10.15, iOS 13.0, tvOS 13.0, watchOS 6.0, *)
extension Scanner {
    /// How scanInt reads a number.
    public enum NumberRepresentation: Sendable {
        case decimal
        case hexadecimal
    }

    /// The position in the string.
    ///
    /// QUIRK: a scanLocation inside a character gives the index after that
    /// character. Seen by calling it on macOS 27.0.1; pinned by
    /// Tests/Scanner.swift.
    public var currentIndex: String.Index {
        get { index(in: string) }
        set { scanLocation = newValue.utf16Offset(in: string) }
    }

    /// An integer at the position; nil when there is none.
    public func scanInt(representation: NumberRepresentation = .decimal) -> Int? {
        switch representation {
        case .decimal:
            var value = 0
            return scanInt(&value) ? value : nil
        case .hexadecimal:
            var value: UInt64 = 0
            return scanHexInt64(&value) ? Int(clamping: value) : nil
        }
    }

    /// A 32-bit integer at the position; nil when there is none.
    public func scanInt32(representation: NumberRepresentation = .decimal) -> Int32? {
        switch representation {
        case .decimal:
            var value: Int32 = 0
            return scanInt32(&value) ? value : nil
        case .hexadecimal:
            var value: UInt32 = 0
            return scanHexInt32(&value) ? Int32(clamping: value) : nil
        }
    }

    /// A 64-bit integer at the position; nil when there is none.
    public func scanInt64(representation: NumberRepresentation = .decimal) -> Int64? {
        switch representation {
        case .decimal:
            var value: Int64 = 0
            return scanInt64(&value) ? value : nil
        case .hexadecimal:
            var value: UInt64 = 0
            return scanHexInt64(&value) ? Int64(clamping: value) : nil
        }
    }

    /// An unsigned 64-bit integer at the position; nil when there is none.
    public func scanUInt64(representation: NumberRepresentation = .decimal) -> UInt64? {
        var value: UInt64 = 0
        switch representation {
        case .decimal: return scanUnsignedLongLong(&value) ? value : nil
        case .hexadecimal: return scanHexInt64(&value) ? value : nil
        }
    }

    /// A float at the position; nil when there is none.
    public func scanFloat(representation: NumberRepresentation = .decimal) -> Float? {
        var value: Float = 0
        switch representation {
        case .decimal: return scanFloat(&value) ? value : nil
        case .hexadecimal: return scanHexFloat(&value) ? value : nil
        }
    }

    /// A double at the position; nil when there is none.
    public func scanDouble(representation: NumberRepresentation = .decimal) -> Double? {
        var value: Double = 0
        switch representation {
        case .decimal: return scanDouble(&value) ? value : nil
        case .hexadecimal: return scanHexDouble(&value) ? value : nil
        }
    }

    // QUIRK: the four methods below go by whole characters, where NSScanner's
    // go by UTF-16 units: an accent is part of its letter, and a letter
    // without it isn't found there. Each character has to be the same as the
    // one looked for, in one form of it or another, or in the other case unless
    // caseSensitive says it matters; "ß" isn't "ss", though scanning up to "ss"
    // stops there. Characters of a set are those with every scalar in it. Seen
    // by calling them on macOS 27.0.1; pinned by Tests/Scanner.swift.

    /// The string, if it comes next, as it is written there. An empty one
    /// always does, after the characters to be skipped, which are passed.
    public func scanString(_ searchString: String) -> String? {
        let string = string
        let start = indexAfterSkipping(in: string)
        return end(of: searchString, at: start, in: string).map { take(start ..< $0, of: string) }
    }

    /// The characters up to the string, or to the end if it isn't there; nil
    /// when there are none, as before an empty string.
    public func scanUpToString(_ substring: String) -> String? {
        let string = string
        let start = indexAfterSkipping(in: string)
        let end = index(of: substring, from: start, in: string) ?? string.endIndex
        return start < end ? take(start ..< end, of: string) : nil
    }

    /// The characters of the set that come next; nil when there are none.
    public func scanCharacters(from set: CharacterSet) -> String? {
        scanCharacters { !$0.unicodeScalars.allSatisfy(set.contains) }
    }

    /// The characters up to one of the set; nil when there are none.
    public func scanUpToCharacters(from set: CharacterSet) -> String? {
        scanCharacters { $0.unicodeScalars.allSatisfy(set.contains) }
    }

    /// The next character after those to be skipped; nil, without moving, when
    /// there is none.
    public func scanCharacter() -> Character? {
        let string = string
        let index = indexAfterSkipping(in: string)
        guard index < string.endIndex else { return nil }
        scanLocation = string.index(after: index).utf16Offset(in: string)
        return string[index]
    }

    /// The characters up to one that ends them; nil, without moving, when there
    /// are none.
    private func scanCharacters(endingAt isEnd: (Character) -> Bool) -> String? {
        let string = string
        let start = indexAfterSkipping(in: string)
        let end = string[start...].firstIndex(where: isEnd) ?? string.endIndex
        return start < end ? take(start ..< end, of: string) : nil
    }

    /// The text of a range, which the position moves to the end of.
    private func take(_ range: Range<String.Index>, of string: String) -> String {
        scanLocation = range.upperBound.utf16Offset(in: string)
        return String(string[range])
    }

    /// Where a text begins, from an index on; nil if it isn't there.
    private func index(of text: String, from start: String.Index, in string: String) -> String.Index? {
        if text.isEmpty { return start }
        // One character can match several here, as "ß" does "ss".
        let options: String.CompareOptions = caseSensitive ? [] : .caseInsensitive
        guard let locale = locale as? Locale else {
            return try? string[start...]._range(of: text[...], options: options)?.lowerBound
        }
        // That search goes by code units, and may find a part of a character.
        var start = start
        while let found = string.range(of: text, options: options, range: start ..< string.endIndex, locale: locale) {
            let next = string[start...].indices.first { $0 >= found.lowerBound } ?? string.endIndex
            if next == found.lowerBound, String.Index(found.upperBound, within: string) != nil { return next }
            guard next < string.endIndex else { return nil }
            start = next == found.lowerBound ? string.index(after: next) : next
        }
        return nil
    }

    /// Where a text that begins at an index ends; nil if it isn't there.
    private func end(of text: String, at start: String.Index, in string: String) -> String.Index? {
        let locale = locale as? Locale
        var index = start
        for character in text {
            guard index < string.endIndex, isSame(string[index], character, locale) else { return nil }
            string.formIndex(after: &index)
        }
        return index
    }

    private func isSame(_ character: Character, _ other: Character, _ locale: Locale?) -> Bool {
        if character == other { return true }
        if let locale {
            return String(character).compare(String(other), options: caseSensitive ? [] : .caseInsensitive, range: nil, locale: locale) == .orderedSame
        }
        func folded(_ character: Character) -> String {
            character._transform(toHalfWidth: false, stripDiacritics: false, caseFolding: true)
        }
        return !caseSensitive && folded(character) == folded(other)
    }

    /// The first index of a whole character at the position or after it.
    private func index(in string: String) -> String.Index {
        for offset in scanLocation ..< string.utf16.count {
            if let index = String.Index(String.Index(utf16Offset: offset, in: string), within: string) { return index }
        }
        return string.endIndex
    }

    /// The index of the next character that isn't to be skipped.
    ///
    /// QUIRK: whole characters are skipped, those of which every scalar is in
    /// charactersToBeSkipped: a space with an accent on it isn't. Seen by
    /// calling it on macOS 27.0.1; pinned by Tests/Scanner.swift.
    private func indexAfterSkipping(in string: String) -> String.Index {
        let start = index(in: string)
        guard let skipped = charactersToBeSkipped else { return start }
        return string[start...].firstIndex { !$0.unicodeScalars.allSatisfy(skipped.contains) } ?? string.endIndex
    }
}
