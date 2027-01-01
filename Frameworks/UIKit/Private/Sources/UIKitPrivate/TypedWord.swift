/// The word an insertion point stands in or after, which typing changes.
public enum TypedWord {
    /// The word of the character before an offset, or nil if that character is no part of one.
    ///
    /// A word is letters and digits, and an apostrophe between two of them. A line, a space, a mark or an ideograph ends it.
    /// - Parameters:
    ///   - offset: where the insertion point is, in UTF-16 units.
    ///   - text: the whole text.
    public static func span(before offset: Int, in text: String) -> TextSpan? {
        guard offset > 0, offset <= text.utf16.count else { return nil }
        // The characters with where they start; an offset within one counts as after it.
        var characters: [(character: Character, start: Int)] = []
        var start = 0, last = 0
        for character in text {
            if start < offset { last = characters.count }
            characters.append((character, start))
            start += character.utf16.count
        }
        func isPart(_ index: Int) -> Bool {
            guard characters.indices.contains(index) else { return false }
            let character = characters[index].character
            if isLetter(character) { return true }
            guard character == "'" || character == "\u{2019}" else { return false }
            return index > 0 && index + 1 < characters.count && isLetter(characters[index - 1].character) && isLetter(characters[index + 1].character)
        }
        guard isPart(last) else { return nil }
        var first = last, after = last + 1
        while isPart(first - 1) { first -= 1 }
        while isPart(after) { after += 1 }
        return TextSpan(from: characters[first].start, to: after < characters.count ? characters[after].start : start)
    }

    private static func isLetter(_ character: Character) -> Bool {
        (character.isLetter || character.isNumber) && !character.unicodeScalars.contains(where: \.properties.isIdeographic)
    }
}
