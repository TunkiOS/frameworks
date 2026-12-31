/// Where words and lines can end in a text, by the default rules of Unicode Standard Annexes 29 and 14.
///
/// No dictionary is used: ideographs are words of one character, and a run of Thai, Lao, Khmer or Burmese is one word.
public enum TextBoundaries {

    /// The places between words, from 0 to the length of the text in UTF-16.
    public static func words(_ units: [UInt16]) -> [Int] { places(units) { WordRules(scalars: $0) } }

    /// The places where a line may end, from 0 to the length of the text in UTF-16.
    public static func lines(_ units: [UInt16]) -> [Int] { places(units) { LineRules(scalars: $0) } }

    private static func places<Rules: BoundaryRules>(_ units: [UInt16], _ rules: ([Unicode.Scalar]) -> Rules) -> [Int] {
        guard !units.isEmpty else { return [0] }
        // Half a surrogate pair is decoded as one character, so the places still add up.
        let scalars = Array(String(decoding: units, as: UTF16.self).unicodeScalars), rules = rules(scalars)
        var result = [0], offset = 0
        for index in scalars.indices.dropLast() {
            offset += UTF16.width(scalars[index])
            if rules.breaks(before: index + 1) { result.append(offset) }
        }
        return result + [units.count]
    }
}

private protocol BoundaryRules {
    /// Whether there is a boundary before a character that isn't the first.
    func breaks(before index: Int) -> Bool
}

/// Scripts written without spaces, whose words only a dictionary finds.
private func needsDictionary(_ scalar: Unicode.Scalar) -> Bool {
    switch scalar.value {
    case 0xE00...0xEFF, 0x1000...0x109F, 0x1780...0x17FF, 0x1950...0x19DF, 0x1A20...0x1AAF, 0xA9E0...0xA9FF, 0xAA60...0xAADF: return true
    default: return false
    }
}

private func isMark(_ scalar: Unicode.Scalar) -> Bool {
    scalar.properties.isGraphemeExtend || scalar.properties.generalCategory == .spacingMark
}

private func isRegional(_ scalar: Unicode.Scalar) -> Bool { (0x1F1E6...0x1F1FF).contains(scalar.value) }

private func isPictographic(_ scalar: Unicode.Scalar) -> Bool { scalar.properties.isEmoji && scalar.value > 0xFF }

// MARK: - Words

private struct WordRules: BoundaryRules {

    private enum Kind {
        case newline, mark, joiner, format, regional, katakana, hebrew, letter, dictionary, midLetter, midNumber, midBoth, singleQuote, doubleQuote, number, connector, space, other
    }

    private let scalars: [Unicode.Scalar]
    private let kinds: [Kind]

    init(scalars: [Unicode.Scalar]) {
        self.scalars = scalars
        kinds = scalars.map(Self.kind)
    }

    private static func kind(_ scalar: Unicode.Scalar) -> Kind {
        switch scalar.value {
        case 0x0A...0x0D, 0x85, 0x2028, 0x2029: return .newline
        case 0x200D: return .joiner
        case 0x200B: return .other
        case 0x27: return .singleQuote
        case 0x22: return .doubleQuote
        case 0x2E, 0x2018, 0x2019, 0x2024, 0xFE52, 0xFF07, 0xFF0E: return .midBoth
        case 0x3A, 0xB7, 0x387, 0x55F, 0x5F4, 0x2027, 0xFE13, 0xFE55, 0xFF1A: return .midLetter
        case 0x2C, 0x3B, 0x37E, 0x589, 0x60C, 0x60D, 0x66C, 0x7F8, 0x2044, 0xFE10, 0xFE14, 0xFE50, 0xFE54, 0xFF0C, 0xFF1B: return .midNumber
        case 0x202F: return .connector
        case 0xA0, 0x2007: return .other
        case 0x3031...0x3035, 0x309B, 0x309C, 0x30A0...0x30FA, 0x30FC...0x30FF, 0x31F0...0x31FF, 0x32D0...0x32FE, 0x3300...0x3357, 0xFF66...0xFF9D: return .katakana
        case 0x5D0...0x5EA, 0x5EF...0x5F2, 0xFB1D, 0xFB1F...0xFB28, 0xFB2A...0xFB4F: return .hebrew
        default: break
        }
        if isRegional(scalar) { return .regional }
        if isMark(scalar) { return .mark }
        switch scalar.properties.generalCategory {
        case .format: return .format
        case .decimalNumber: return .number
        case .connectorPunctuation: return .connector
        case .spaceSeparator: return .space
        default: break
        }
        guard scalar.properties.isAlphabetic, !scalar.properties.isIdeographic, !(0x3041...0x309F).contains(scalar.value) else { return .other }
        return needsDictionary(scalar) ? .dictionary : .letter
    }

    private static func isLetter(_ kind: Kind?) -> Bool { kind == .letter || kind == .hebrew }
    private static func isIgnored(_ kind: Kind) -> Bool { kind == .mark || kind == .joiner || kind == .format }

    /// The nearest character before or after one that isn't a mark.
    private func previous(_ index: Int) -> Int? { kinds[..<index].lastIndex { !Self.isIgnored($0) } }
    private func next(_ index: Int) -> Kind? { kinds[(index + 1)...].first { !Self.isIgnored($0) } }

    func breaks(before index: Int) -> Bool {
        let right = kinds[index], before = kinds[index - 1]
        if scalars[index - 1].value == 0x0D, scalars[index].value == 0x0A { return false }
        if before == .newline || right == .newline { return true }
        if before == .joiner, isPictographic(scalars[index]) { return false }
        if before == .space, right == .space { return false }
        if Self.isIgnored(right) { return false }
        guard let place = previous(index) else { return true }
        let left = kinds[place], earlier = previous(place).map { kinds[$0] }
        // Letters, with a mark such as an apostrophe between two of them.
        if Self.isLetter(left), Self.isLetter(right) { return false }
        if Self.isLetter(left), [.midLetter, .midBoth, .singleQuote].contains(right), Self.isLetter(next(index)) { return false }
        if Self.isLetter(earlier), [.midLetter, .midBoth, .singleQuote].contains(left), Self.isLetter(right) { return false }
        if left == .hebrew, right == .singleQuote { return false }
        if left == .hebrew, right == .doubleQuote, next(index) == .hebrew { return false }
        if earlier == .hebrew, left == .doubleQuote, right == .hebrew { return false }
        // Numbers, with the marks between their digits.
        if left == .number || Self.isLetter(left), right == .number { return false }
        if left == .number, Self.isLetter(right) { return false }
        if earlier == .number, [.midNumber, .midBoth, .singleQuote].contains(left), right == .number { return false }
        if left == .number, [.midNumber, .midBoth, .singleQuote].contains(right), next(index) == .number { return false }
        if left == right, left == .katakana || left == .dictionary { return false }
        if right == .connector { return ![.letter, .hebrew, .number, .katakana, .connector].contains(left) }
        if left == .connector { return ![.letter, .hebrew, .number, .katakana].contains(right) }
        // Flags are pairs of regional indicators.
        if left == .regional, right == .regional {
            var count = 0, at: Int? = place
            while let found = at, kinds[found] == .regional { count += 1; at = previous(found) }
            return count % 2 == 0
        }
        return true
    }
}

// MARK: - Lines

private struct LineRules: BoundaryRules {

    private enum Kind {
        case mandatory, zeroSpace, joiner, wordJoiner, glue, space, mark, open, close, parenthesis, exclamation, infix, slash, quote, nonStarter, hyphen, after, before, dash
        case number, prefix, postfix, ideograph, hangul, inseparable, regional, dictionary, letter
    }

    private let scalars: [Unicode.Scalar]
    private let kinds: [Kind]

    init(scalars: [Unicode.Scalar]) {
        self.scalars = scalars
        var kinds = scalars.map(Self.kind)
        // A mark is one with its letter. Without a letter it stands for one.
        for index in kinds.indices where kinds[index] == .mark || kinds[index] == .joiner {
            let base = index > 0 ? kinds[index - 1] : .space
            if kinds[index] == .joiner, index + 1 < kinds.count, isPictographic(scalars[index + 1]) { continue }
            kinds[index] = [.mandatory, .zeroSpace, .space].contains(base) ? .letter : base
        }
        self.kinds = kinds
    }

    private static func kind(_ scalar: Unicode.Scalar) -> Kind {
        switch scalar.value {
        case 0x0A...0x0D, 0x85, 0x2028, 0x2029: return .mandatory
        case 0x20: return .space
        case 0x200B: return .zeroSpace
        case 0x200D: return .joiner
        case 0x2060, 0xFEFF: return .wordJoiner
        case 0xA0, 0x202F, 0x2007, 0x2011, 0x34F: return .glue
        case 0x09, 0xAD, 0x2010, 0x2012, 0x2013, 0x7C: return .after
        case 0xB4, 0x2C8, 0x2CC: return .before
        case 0x2014: return .dash
        case 0x2D: return .hyphen
        case 0x29, 0x5D: return .parenthesis
        case 0x7D, 0x3001, 0x3002, 0xFE50, 0xFE52, 0xFF0C, 0xFF0E, 0xFF61, 0xFF64: return .close
        case 0x21, 0x3F, 0x5C6, 0x61B, 0x61F, 0xFF01, 0xFF1F: return .exclamation
        case 0x2C, 0x2E, 0x3A, 0x3B, 0x37E, 0x589, 0x60C, 0x60D, 0x2044: return .infix
        case 0x2F: return .slash
        case 0x22, 0x27, 0xAB, 0xBB, 0x2018, 0x2019, 0x201B...0x201D, 0x201F, 0x2039, 0x203A: return .quote
        case 0xA1, 0xBF: return .open
        case 0x25, 0xA2, 0xB0, 0x2030...0x2037, 0x2103, 0x2109, 0xFF05: return .postfix
        case 0x24, 0x2B, 0x5C, 0xA3...0xA5, 0xB1, 0x2116, 0x2212, 0x2213, 0xFF04, 0xFFE5: return .prefix
        case 0x203C, 0x203D, 0x2047...0x2049, 0x3005, 0x301C, 0x303C, 0x303B, 0x309B...0x309E, 0x30A0, 0x30FB, 0x30FD, 0x30FE, 0xFF1A, 0xFF1B, 0xFF65: return .nonStarter
        // Small kana and the mark for a long vowel don't start a line.
        case 0x3041, 0x3043, 0x3045, 0x3047, 0x3049, 0x3063, 0x3083, 0x3085, 0x3087, 0x308E, 0x3095, 0x3096, 0x30A1, 0x30A3, 0x30A5, 0x30A7, 0x30A9, 0x30C3, 0x30E3, 0x30E5,
             0x30E7, 0x30EE, 0x30F5, 0x30F6, 0x30FC, 0x31F0...0x31FF, 0xFF67...0xFF70: return .nonStarter
        case 0x2024...0x2026, 0x22EF, 0xFE19: return .inseparable
        case 0x1100...0x11FF, 0xA960...0xA97F, 0xD7B0...0xD7FF: return .hangul
        case 0xAC00...0xD7A3, 0x3041...0x30FF, 0x3400...0x4DBF, 0x4E00...0x9FFF, 0xF900...0xFAFF, 0xFF66...0xFF9D, 0xFF10...0xFF19, 0xFF21...0xFF3A, 0xFF41...0xFF5A,
             0x2E80...0x2FFF, 0x3012, 0x3130...0x33FF, 0x20000...0x3FFFD: return .ideograph
        default: break
        }
        if isRegional(scalar) { return .regional }
        if needsDictionary(scalar), scalar.properties.isAlphabetic || isMark(scalar) { return .dictionary }
        if isMark(scalar) { return .mark }
        switch scalar.properties.generalCategory {
        case .openPunctuation: return .open
        case .closePunctuation: return .close
        case .decimalNumber: return .number
        case .currencySymbol: return .prefix
        case .spaceSeparator: return .after
        default: return scalar.properties.isEmojiPresentation ? .ideograph : .letter
        }
    }

    func breaks(before index: Int) -> Bool {
        let right = kinds[index], left = kinds[index - 1]
        if left == .mandatory { return !(scalars[index - 1].value == 0x0D && scalars[index].value == 0x0A) }
        if right == .mandatory || right == .space || right == .zeroSpace { return false }
        // What counts is the last character that isn't a space.
        let place = kinds[..<index].lastIndex { $0 != .space }, base = place.map { kinds[$0] }
        if base == .zeroSpace { return true }
        if left == .joiner || isMark(scalars[index]) && left != .space || scalars[index].value == 0x200D && left != .space { return false }
        if left == .wordJoiner || right == .wordJoiner || left == .glue { return false }
        if right == .glue, ![.space, .after, .hyphen].contains(left) { return false }
        if [.close, .parenthesis, .exclamation, .slash].contains(right) { return false }
        if right == .infix { return left == .space && index + 1 < kinds.count && kinds[index + 1] == .number }
        if base == .open { return false }
        if base == .close || base == .parenthesis, right == .nonStarter { return false }
        if base == .dash, right == .dash { return false }
        if left == .space { return true }
        if left == .quote || right == .quote { return false }
        if [.after, .hyphen, .nonStarter].contains(right) || left == .before { return false }
        if right == .inseparable { return false }
        let letters: [Kind] = [.letter, .dictionary]
        if letters.contains(left), right == .number || left == .number && letters.contains(right) { return false }
        if left == .number, letters.contains(right) { return false }
        if left == .prefix, right == .ideograph || right == .hangul || letters.contains(right) { return false }
        if left == .ideograph || left == .hangul || letters.contains(left), right == .postfix { return false }
        if left == .postfix || letters.contains(left), right == .prefix || letters.contains(right), !(left == .postfix && right == .prefix) { return false }
        if letters.contains(left), right == .open { return false }
        if left == .parenthesis, letters.contains(right) || right == .number { return false }
        if letters.contains(left) || left == .number, right == .open { return false }
        // A number with its signs and separators.
        if right == .number, [.number, .prefix, .postfix, .hyphen, .infix, .slash].contains(left) { return false }
        if left == .number || left == .close || left == .parenthesis, right == .prefix || right == .postfix { return !(left == .number || isAfterNumber(index)) }
        if [.prefix, .postfix].contains(left), right == .open { return false }
        if left == .infix, letters.contains(right) { return false }
        if left == .hangul, right == .hangul { return false }
        if left == .regional, right == .regional {
            let count = kinds[..<index].reversed().prefix { $0 == .regional }.count
            return count % 2 == 0
        }
        return true
    }

    /// Whether the closing marks before a place come after a number.
    private func isAfterNumber(_ index: Int) -> Bool {
        kinds[..<index].reversed().first { $0 != .close && $0 != .parenthesis } == .number
    }
}
