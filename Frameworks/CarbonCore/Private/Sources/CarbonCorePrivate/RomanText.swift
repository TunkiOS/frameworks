// The Text Utilities for the Roman script, on bytes of Mac OS Roman.

import Foundation
import GraphiteCore

public enum RomanText {

    // MARK: Case and accents

    private static func isLetter(_ scalar: Unicode.Scalar) -> Bool { scalar.properties.isAlphabetic }

    /// The byte of another form of each character, where Mac OS Roman has it and it leads back to the character.
    private static func table(_ change: (String) -> String, _ back: (String) -> String) -> [UInt8] {
        (0 ... 255).map { (byte: UInt8) in
            let text = MacRoman.decode([byte]), changed = change(text)
            guard isLetter(MacRoman.scalar(byte)), back(changed) == text, let bytes = MacRoman.encode(changed), bytes.count == 1 else { return byte }
            return bytes[0]
        }
    }

    private static let upper = table({ $0.uppercased() }, { $0.lowercased() })
    private static let lower = table({ $0.lowercased() }, { $0.uppercased() })

    /// The letter that each accented one is made with. The strokes of O count as accents.
    private static let plain: [UInt8] = (0 ... 255).map { (byte: UInt8) in
        if byte == 0xAF { return UInt8(ascii: "O") }
        if byte == 0xBF { return UInt8(ascii: "o") }
        let parts = Array(MacRoman.decode([byte]).decomposedStringWithCanonicalMapping.unicodeScalars)
        guard parts.count > 1, isLetter(parts[0]), parts[0].isASCII else { return byte }
        return UInt8(parts[0].value)
    }

    public static func uppercase(_ byte: UInt8) -> UInt8 { upper[Int(byte)] }
    public static func lowercase(_ byte: UInt8) -> UInt8 { lower[Int(byte)] }
    public static func withoutAccent(_ byte: UInt8) -> UInt8 { plain[Int(byte)] }

    /// A character in upper case as the file system has it, whose character set stops at 0xD8. An accented letter
    /// without a capital there stays as it is, or loses its accent where accents don't matter.
    public static func fileSystemUppercase(_ byte: UInt8, keepingAccents: Bool) -> UInt8 {
        guard byte <= 0xD8 else { return byte }
        let capital = uppercase(keepingAccents ? byte : withoutAccent(byte))
        return capital <= 0xD8 ? capital : byte
    }

    // MARK: Order

    private static func order(_ a: [UInt8], _ b: [UInt8], exactly: Bool) -> Int16 {
        var start = 0
        repeat {
            let x = PascalString(bytes: a.dropFirst(start).prefix(255)), y = PascalString(bytes: b.dropFirst(start).prefix(255))
            let result = TextUtilities.relString(x, y, caseSensitive: exactly, diacriticSensitive: exactly)
            if result != 0 { return result }
            start += 255
        } while start < max(a.count, b.count)
        return 0
    }

    /// How texts sort: -1, 0 or 1. Case and accents count only between texts that are otherwise the same.
    public static func compare(_ a: [UInt8], _ b: [UInt8]) -> Int16 {
        let result = order(a, b, exactly: false)
        return result != 0 ? result : order(a, b, exactly: true)
    }

    /// Whether texts are the same but for case and accents.
    public static func isSame(_ a: [UInt8], _ b: [UInt8]) -> Bool { order(a, b, exactly: false) == 0 }

    /// How the codes of two scripts or languages sort, of which the first is the system's and negative ones mean it.
    public static func compareCodes(_ a: Int16, _ b: Int16) -> Int16 { (max(a, 0) - max(b, 0)).signum() }

    // MARK: Kinds of characters

    /// The bits that CharacterType tells of a character.
    public static func type(of byte: UInt8) -> Int16 {
        let scalar = MacRoman.scalar(byte)
        if isLetter(scalar) {
            return (byte < 0x80 ? 1 : 7) | (scalar.properties.isUppercase ? 0x4000 : 0)
        }
        switch scalar.properties.generalCategory {
        case .decimalNumber: return 0x100
        case .mathSymbol, .currencySymbol, .modifierSymbol, .otherSymbol, .privateUse: return 0x200
        case .spaceSeparator, .control: return 0x300
        default: return 0
        }
    }

    private static func isInWord(_ text: [UInt8], _ index: Int) -> Bool {
        func isLetterOrDigit(_ index: Int) -> Bool {
            text.indices.contains(index) && (isLetter(MacRoman.scalar(text[index])) || type(of: text[index]) == 0x100)
        }
        // An apostrophe is part of the word that it is inside.
        let isApostrophe = text[index] == 0x27 || text[index] == 0xD5
        return isLetterOrDigit(index) || isApostrophe && isLetterOrDigit(index - 1) && isLetterOrDigit(index + 1)
    }

    /// The word that a character is in, or the spaces, or the character alone.
    public static func word(in text: [UInt8], at index: Int) -> Range<Int> {
        guard text.indices.contains(index) else { return min(max(index, 0), text.count) ..< min(max(index, 0), text.count) }
        let isWanted: (Int) -> Bool
        if isInWord(text, index) {
            isWanted = { isInWord(text, $0) }
        } else if type(of: text[index]) == 0x300 {
            isWanted = { type(of: text[$0]) == 0x300 }
        } else {
            return index ..< index + 1
        }
        var start = index, end = index + 1
        while start > 0, isWanted(start - 1) { start -= 1 }
        while end < text.count, isWanted(end) { end += 1 }
        return start ..< end
    }
}
