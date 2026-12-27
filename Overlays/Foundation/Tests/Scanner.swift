// Scanner's Swift API: numbers too large for their type, the characters that
// are skipped, the position as an index, and texts by whole characters.
// Run by Scripts/test-foundation-additions.sh against this project's
// Foundation or, with no build directory, the system's; the expectations are
// what Apple's Foundation gave on macOS 27.0.1.
import Foundation

var failures = 0

func expect<T: Equatable>(_ actual: T, _ expected: T, _ label: String) {
    guard actual != expected else { return }
    print("FAIL \(label): \(actual), expected \(expected)")
    failures += 1
}

func scanner(_ string: String, skipping skipped: CharacterSet? = .whitespacesAndNewlines, at location: Int = 0) -> Scanner {
    let scanner = Scanner(string: string)
    scanner.charactersToBeSkipped = skipped
    scanner.scanLocation = location
    return scanner
}

// Hexadecimal: the text, each type's value and where the scanner is after it.
let numbers: [(String, Int32?, Int64?, UInt64?, Int)] = [
    ("0x7fffffff", .max, 2147483647, 2147483647, 10), ("0x80000000", .max, 2147483648, 2147483648, 10),
    ("0x100000000", .max, 4294967296, 4294967296, 11), ("0x7fffffffffffffff", .max, .max, 9223372036854775807, 18),
    ("0x8000000000000000", .max, .max, 9223372036854775808, 18), ("0xffffffffffffffff", .max, .max, .max, 18),
    ("0x1ffffffffffffffff", .max, .max, .max, 19), ("  ff", 255, 255, 255, 4), ("0X1f", 31, 31, 31, 4), ("-0x1", nil, nil, nil, 0), ("", nil, nil, nil, 0),
]
for (text, narrow, wide, unsigned, end) in numbers {
    var scan = scanner(text)
    expect(scan.scanInt32(representation: .hexadecimal), narrow, "hexadecimal Int32 of \(text)")
    expect(scan.scanLocation, end, "position after the Int32 of \(text)")
    scan = scanner(text)
    expect(scan.scanInt64(representation: .hexadecimal), wide, "hexadecimal Int64 of \(text)")
    scan = scanner(text)
    expect(scan.scanInt(representation: .hexadecimal), wide.map { Int($0) }, "hexadecimal Int of \(text)")
    scan = scanner(text)
    expect(scan.scanUInt64(representation: .hexadecimal), unsigned, "hexadecimal UInt64 of \(text)")
    expect(scan.scanLocation, end, "position after the UInt64 of \(text)")
}
expect(scanner("2147483648").scanInt32(), .max, "decimal Int32 too large")
expect(scanner("-9223372036854775809").scanInt(), .min, "decimal Int too small")

// Characters: what is scanned one after the other, and where the scanner is after each.
let characters: [(String, Scanner, [Character?], [Int])] = [
    ("spaces", scanner("  a b"), ["a", "b", nil], [3, 5, 5]), ("only spaces", scanner("   "), [nil], [0]), ("nothing", scanner(""), [nil], [0]),
    ("none skipped", scanner(" a", skipping: nil), [" ", "a", nil], [1, 2, 2]),
    ("another set", scanner("xxaxb", skipping: CharacterSet(charactersIn: "x")), ["a", "b", nil], [3, 5, 5]),
    ("a line's end", scanner("\r\nq", skipping: nil), ["\r\n", "q"], [2, 3]), ("a flag", scanner("\u{1F1FA}\u{1F1F8}!"), ["\u{1F1FA}\u{1F1F8}", "!"], [4, 5]),
    ("an accented space", scanner("  \u{301}b"), [" \u{301}", "b"], [3, 4]),
    ("a letter to skip, accented", scanner("e\u{301}b", skipping: CharacterSet(charactersIn: "e")), ["e\u{301}", "b"], [2, 3]),
    ("a letter and an accent to skip", scanner("e\u{301}b", skipping: CharacterSet(charactersIn: "e\u{301}")), ["b"], [3]),
    ("inside a character", scanner("e\u{301}b", at: 1), ["b"], [3]), ("inside the last character", scanner("a\u{1F600}", at: 2), [nil], [2]),
]
for (label, scan, expected, positions) in characters {
    for (character, position) in zip(expected, positions) {
        expect(scan.scanCharacter(), character, "character, \(label)")
        expect(scan.scanLocation, position, "position after \(character.debugDescription), \(label)")
    }
}
let inside = scanner("a\u{1F600}b", at: 2)
expect(inside.currentIndex.utf16Offset(in: inside.string), 3, "index inside a character")
inside.currentIndex = inside.string.startIndex
expect(inside.scanLocation, 0, "position from an index")

// Strings: what is looked for, found, and where the scanner is after it.
let strings: [(String, Int, String, String?, Int)] = [
    ("abc", 0, "", "", 0), ("  abc", 0, "", "", 2), ("", 0, "", "", 0), ("   ", 0, "", "", 3), ("a\u{1F600}b", 2, "", "", 3),
    ("  abc", 0, "ab", "ab", 4), ("ABC", 0, "ab", "AB", 2), ("  abc", 0, " ab", nil, 0), ("abc", 0, "b", nil, 0),
]
for (text, location, wanted, found, end) in strings {
    let scan = scanner(text, at: location)
    expect(scan.scanString(wanted), found, "\(wanted.debugDescription) in \(text.debugDescription)")
    expect(scan.scanLocation, end, "position after \(wanted.debugDescription) in \(text.debugDescription)")
}
expect(scanner("  abc").scanUpToString("c"), "ab", "up to a string")
expect(scanner("abc").scanUpToString("a"), nil, "up to a string that is next")
let whole = scanner("  abc")
expect(whole.scanUpToString(""), nil, "up to an empty string")
expect(whole.scanLocation, 0, "position after that")
expect(scanner("  abc").scanUpToCharacters(from: CharacterSet(charactersIn: "c")), "ab", "up to characters")
expect(scanner("aab").scanCharacters(from: CharacterSet(charactersIn: "a")), "aa", "characters of a set")


// Whole characters: how it scans, the text, where from, what it gives and where the scanner is then.
let family = "\u{1F468}\u{200D}\u{1F469}\u{200D}\u{1F467}", flag = "\u{1F1FA}\u{1F1F8}"
let blank = CharacterSet.whitespacesAndNewlines
typealias Scan = (Scanner) -> String?
let wholes: [(String, Scan, String, CharacterSet?, Int, String?, Int)] = [
    ("letters after an accented space", { $0.scanCharacters(from: .letters) }, " \u{301}x", blank, 0, nil, 0),
    ("up to letters after one", { $0.scanUpToCharacters(from: .letters) }, " \u{301}x", blank, 0, " \u{301}", 2),
    ("letters and an accent", { $0.scanCharacters(from: CharacterSet(charactersIn: "e")) }, "ee\u{301}", nil, 0, "e", 1),
    ("letters and accents", { $0.scanCharacters(from: CharacterSet(charactersIn: "e\u{301}")) }, "ee\u{301}x", nil, 0, "ee\u{301}", 3),
    ("half of a line's end", { $0.scanCharacters(from: CharacterSet(charactersIn: "\r")) }, "\r\nx", nil, 0, nil, 0),
    ("up to half of a line's end", { $0.scanUpToCharacters(from: CharacterSet(charactersIn: "\n")) }, "a\r\nb", nil, 0, "a\r\nb", 4),
    ("a line's end", { $0.scanCharacters(from: .newlines) }, "\r\nx", nil, 0, "\r\n", 2),
    ("an emoji of several, by one", { $0.scanCharacters(from: CharacterSet(charactersIn: "\u{1F468}")) }, family, nil, 0, nil, 0),
    ("no character", { $0.scanCharacters(from: CharacterSet()) }, "a", nil, 0, nil, 0),
    ("up to no character", { $0.scanUpToCharacters(from: CharacterSet()) }, "a ", nil, 0, "a ", 2),
    ("up to a string, inside a character", { $0.scanUpToString("x") }, family + "x", nil, 1, nil, 1),
    ("a string, inside a character", { $0.scanString("x") }, family + "x", nil, 1, "x", 9),
    ("up to a string, after an emoji", { $0.scanUpToString("x") }, family + "x", nil, 0, family, 8),
    ("up to one that isn't there", { $0.scanUpToString("q") }, " a b ", blank, 0, "a b ", 5),
    ("up to one in a blank string", { $0.scanUpToString("q") }, "  ", blank, 0, nil, 0),
    ("up to an accent", { $0.scanUpToString("\u{301}") }, "xe\u{301}y", nil, 0, "xe\u{301}y", 4),
    ("up to a letter without its accent", { $0.scanUpToString("e") }, "xe\u{301}e", nil, 0, "xe\u{301}", 3),
    ("a letter without its accent", { $0.scanString("e") }, "e\u{301}", nil, 0, nil, 0),
    ("a letter whose accent is apart", { $0.scanString("\u{E9}") }, "e\u{301}", nil, 0, "e\u{301}", 2),
    ("two letters for one", { $0.scanString("ss") }, "\u{DF} SS", nil, 0, nil, 0),
    ("up to two letters for one", { $0.scanUpToString("ss") }, "a\u{DF} SS", nil, 0, "a", 1),
    ("up to a letter for two", { $0.scanUpToString("\u{DF}") }, "a SS", nil, 0, "a ", 2),
    ("the large sharp s", { $0.scanString("\u{1E9E}") }, "\u{DF}", nil, 0, "\u{DF}", 1),
    ("a ligature", { $0.scanString("fi") }, "\u{FB01}", nil, 0, nil, 0),
    ("a sigma at a word's end", { $0.scanString("\u{3C3}\u{3C3}\u{3C3}") }, "\u{3A3}\u{3C3}\u{3C2}", nil, 0, "\u{3A3}\u{3C3}\u{3C2}", 3),
    ("half of a flag", { $0.scanString("\u{1F1FA}") }, flag, nil, 0, nil, 0),
    ("half of a line's end, as a string", { $0.scanString("\r") }, "\r\n", nil, 0, nil, 0),
    ("a dotless i", { $0.scanString("i") }, "\u{131}", nil, 0, nil, 0),
]
for (label, scan, text, skipped, location, found, end) in wholes {
    let scanning = scanner(text, skipping: skipped, at: location)
    expect(scan(scanning), found, label)
    expect(scanning.scanLocation, end, "position after \(label)")
}
let exact = scanner("ABC abc")
exact.caseSensitive = true
expect(exact.scanString("abc"), nil, "another case, when it matters")
expect(exact.scanUpToString("abc"), "ABC ", "up to the same case")
let turkish = scanner("\u{130}I")
turkish.locale = Locale(identifier: "tr")
expect(turkish.scanString("i\u{131}"), "\u{130}I", "in Turkish")
expect(scanner("\u{10428}").scanString("\u{10400}"), "\u{10428}", "a letter past the first plane")
let german = scanner("x\u{DF} SS")
german.locale = Locale(identifier: "de")
expect(german.scanUpToString("ss"), "x", "up to two letters for one, in German")
expect(german.scanString("ss"), nil, "two letters for one, in German")
let english = scanner("e\u{301}e")
english.locale = Locale(identifier: "en_US")
expect(english.scanUpToString("\u{301}"), "e\u{301}e", "up to an accent, in English")
english.scanLocation = 0
expect(english.scanUpToString("e"), "e\u{301}", "up to a letter without its accent, in English")
let long: StaticString = "0xFFFFFFFFFFFFFFFFFF z"
expect(scanner("\(long)").scanCharacter(), "0", "a character of a long literal")
expect(Scanner(string: "0xFFFFFFFFFFFFFFFFFF z").scanCharacter(), "0", "the same, as a literal")

print(failures == 0 ? "PASS" : "\(failures) failures")
exit(failures == 0 ? 0 : 1)
