#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

// Spell checking against a list of words. A word is a run of letters and
// digits, with apostrophes and hyphens allowed between them. Positions are
// counted in UTF-16 code units, as NSString counts them.

/// A word found in a text: where it starts and how long it is, in UTF-16 code units.
public struct SpellingWord: Equatable {
    /// The word.
    public var text: String
    /// Where it starts.
    public var location: Int
    /// Its length.
    public var length: Int
}

/// A list of known words, and the checks made with it.
public struct SpellingDictionary {
    /// The known words, in lowercase.
    public private(set) var words: Set<String>

    /// A dictionary of the words, compared without case.
    public init<S: Sequence>(words: S) where S.Element == String {
        self.words = Set(words.map { $0.lowercased() })
    }

    /// The system's word list, one word to a line, or no words if there is none.
    public static func system(path: String = "/usr/share/dict/words") -> SpellingDictionary {
        guard let file = fopen(path, "r") else { return SpellingDictionary(words: []) }
        defer { fclose(file) }
        var words: [String] = []
        var line: UnsafeMutablePointer<CChar>?
        var capacity = 0
        while getline(&line, &capacity, file) > 0, let line {
            let word = String(cString: line).trimmingSuffix { $0 == "\n" || $0 == "\r" }
            if !word.isEmpty { words.append(word) }
        }
        free(line)
        return SpellingDictionary(words: words)
    }

    /// Adds a word.
    public mutating func insert(_ word: String) { words.insert(word.lowercased()) }

    /// Removes a word.
    public mutating func remove(_ word: String) { words.remove(word.lowercased()) }

    /// The words of a text, in order.
    public static func words(in text: String) -> [SpellingWord] {
        var found: [SpellingWord] = []
        var current = ""
        var start = 0
        var offset = 0
        var pendingJoiner: Character?
        func finish() {
            if !current.isEmpty { found.append(SpellingWord(text: current, location: start, length: current.utf16.count)) }
            current = ""
        }
        for character in text {
            let width = character.utf16.count
            if character.isLetter || character.isNumber {
                if let joiner = pendingJoiner { current.append(joiner) }
                pendingJoiner = nil
                if current.isEmpty { start = offset }
                current.append(character)
            } else if !current.isEmpty && pendingJoiner == nil && (character == "'" || character == "\u{2019}" || character == "-") {
                pendingJoiner = character
            } else {
                pendingJoiner = nil
                finish()
            }
            offset += width
        }
        finish()
        return found
    }

    /// Whether a word is spelled right: it, or each part between hyphens, is known, ignoring case, or has a digit.
    /// A word with an apostrophe is right when the part before the apostrophe is known.
    public func isKnown(_ word: String) -> Bool {
        if word.contains(where: \.isNumber) { return true }
        let parts = word.split(separator: "-").map(String.init)
        if parts.count > 1 { return parts.allSatisfy(isKnown) }
        let lowered = word.lowercased().replacingApostrophes()
        if words.contains(lowered) || lowered.count == 1 { return true }
        if let apostrophe = lowered.firstIndex(of: "'") {
            return isKnown(String(lowered[..<apostrophe]))
        }
        for (suffix, stem) in [("ies", "y"), ("es", ""), ("s", ""), ("ed", ""), ("ed", "e"), ("ing", ""), ("ing", "e")] where lowered.hasSuffix(suffix) {
            let base = String(lowered.dropLast(suffix.count)) + stem
            if base.count > 1 && words.contains(base) { return true }
        }
        return false
    }

    /// The first word that is not known and not ignored, looking at the words after an offset, then from the start if wrapping;
    /// and how many words were looked at, counting the one found. From an offset past 0, a word starting at the offset is
    /// not after it: the offset may be in the middle of the word, so the word is looked at only when wrapping.
    public func firstMisspelled(in text: String, from start: Int, wrap: Bool, ignoring ignored: Set<String> = []) -> (word: SpellingWord?, count: Int) {
        let all = SpellingDictionary.words(in: text)
        let isAfter: (SpellingWord) -> Bool = { start <= 0 || $0.location > start }
        let after = all.filter(isAfter)
        let before = wrap ? all.filter { !isAfter($0) } : []
        var count = 0
        for word in after + before {
            count += 1
            if !ignored.contains(word.text.lowercased()) && !isKnown(word.text) { return (word, count) }
        }
        return (nil, count)
    }

    /// Known words one change away from a word: a swap of neighbours, a changed, missing or extra letter.
    /// They keep the word's capitalization, swaps first, then in alphabetical order within each change.
    public func guesses(for word: String) -> [String] {
        let lowered = Array(word.lowercased())
        guard !lowered.isEmpty else { return [] }
        let letters = Array("abcdefghijklmnopqrstuvwxyz")
        var swaps: [String] = [], changes: [String] = [], removals: [String] = [], additions: [String] = []
        for index in 0..<(lowered.count - 1) {
            var candidate = lowered
            candidate.swapAt(index, index + 1)
            swaps.append(String(candidate))
        }
        for index in lowered.indices {
            for letter in letters where letter != lowered[index] {
                var candidate = lowered
                candidate[index] = letter
                changes.append(String(candidate))
            }
            var shorter = lowered
            shorter.remove(at: index)
            removals.append(String(shorter))
        }
        for index in 0...lowered.count {
            for letter in letters {
                var candidate = lowered
                candidate.insert(letter, at: index)
                additions.append(String(candidate))
            }
        }
        var seen = Set<String>([String(lowered)])
        var result: [String] = []
        for group in [swaps, changes.sorted(), removals.sorted(), additions.sorted()] {
            for candidate in group where words.contains(candidate) && seen.insert(candidate).inserted {
                result.append(SpellingDictionary.matchingCase(candidate, of: word))
            }
        }
        return result
    }

    /// The known words that start with a prefix, shortest first, then in alphabetical order, in the prefix's capitalization.
    public func completions(for prefix: String, limit: Int = 20) -> [String] {
        let lowered = prefix.lowercased()
        guard !lowered.isEmpty else { return [] }
        let matches = words.filter { $0.hasPrefix(lowered) && $0 != lowered }
            .sorted { ($0.count, $0) < ($1.count, $1) }
        return matches.prefix(limit).map { SpellingDictionary.matchingCase($0, of: prefix) }
    }

    /// The word in the capitalization of another: all capitals, a capital first, or as it is.
    static func matchingCase(_ word: String, of model: String) -> String {
        if model.count > 1 && model == model.uppercased() && model != model.lowercased() { return word.uppercased() }
        if let first = model.first, first.isUppercase { return word.prefix(1).uppercased() + word.dropFirst() }
        return word
    }
}

extension String {
    fileprivate func trimmingSuffix(while drop: (Character) -> Bool) -> String {
        var text = self
        while let last = text.last, drop(last) { text.removeLast() }
        return text
    }

    fileprivate func replacingApostrophes() -> String {
        String(map { $0 == "\u{2019}" ? "'" : $0 })
    }
}
