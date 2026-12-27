import Testing
@testable import CarbonCorePrivate
#if canImport(Darwin)
import CoreFoundation
#endif

/// Where words and lines end, by the rules of Unicode's annexes and as macOS finds them.
@Suite struct TextBoundariesTests {

    /// A text with a bar at every place inside it.
    private func marked(_ text: String, _ places: ([UInt16]) -> [Int]) -> String {
        let units = Array(text.utf16), places = places(units)
        #expect(places.first == 0 && places.last == units.count)
        return zip(places, places.dropFirst()).map { String(decoding: units[$0..<$1], as: UTF16.self) }.joined(separator: "|")
    }

    @Test(arguments: [
        ("One two.\nThree", "One| |two|.|\n|Three"),
        ("can't stop", "can't| |stop"),
        ("3,456.78 or v2.0", "3,456.78| |or| |v2.0"),
        ("the_name = 'x'", "the_name| |=| |'|x|'"),
        ("a\r\nb", "a|\r\n|b"),
        ("caf\u{65}\u{301}s end", "cafe\u{301}s| |end"),
        ("\u{1F1EB}\u{1F1F7}\u{1F1E9}\u{1F1EA}", "\u{1F1EB}\u{1F1F7}|\u{1F1E9}\u{1F1EA}"),
        ("two  spaces", "two|  |spaces"),
    ])
    func words(text: String, expected: String) { #expect(marked(text, TextBoundaries.words) == expected) }

    @Test(arguments: [
        ("One two.\nThree", "One |two.\n|Three"),
        ("a well-known (old) fact", "a |well-|known |(old) |fact"),
        ("$3,456.78 or 50% off!", "$3,456.78 |or |50% |off!"),
        ("no\u{A0}break here", "no\u{A0}break |here"),
        ("\u{6F22}\u{5B57}\u{3002}\u{304B}", "\u{6F22}|\u{5B57}\u{3002}|\u{304B}"),
        ("a\r\nb", "a\r\n|b"),
        ("say \u{201C}hi there\u{201D} now", "say |\u{201C}hi |there\u{201D} |now"),
    ])
    func lines(text: String, expected: String) { #expect(marked(text, TextBoundaries.lines) == expected) }

    @Test func nothingAndHalfAPair() {
        #expect(TextBoundaries.words([]) == [0] && TextBoundaries.lines([]) == [0])
        #expect(TextBoundaries.words([0x61, 0xD83D]).last == 2)
    }

    #if canImport(Darwin)
    /// The places that Core Foundation's tokenizer finds.
    private func system(_ text: String, _ unit: CFOptionFlags) -> [Int] {
        let count = text.utf16.count
        var places = [0]
        let tokenizer = CFStringTokenizerCreate(nil, text as CFString, CFRange(location: 0, length: count), unit, CFLocaleCreate(nil, CFLocaleIdentifier("en_US" as CFString)))
        while CFStringTokenizerAdvanceToNextToken(tokenizer) != [] {
            let range = CFStringTokenizerGetCurrentTokenRange(tokenizer)
            for place in [range.location, range.location + range.length] where place > places[places.count - 1] { places.append(place) }
        }
        return places.last == count ? places : places + [count]
    }

    // Observed on macOS 27.0: the same places for texts in languages with spaces.
    @Test(arguments: [
        "The quick (\u{201C}brown\u{201D}) fox can't jump 32.3 feet, right?", "Prix : 1 234,50 \u{20AC} \u{2014} c'est l'\u{E9}t\u{E9} !", "http://example.com/a/path?x=1&y=2",
        "Stra\u{DF}e 12a, 10115 Berlin; Tel. +49-30-1234", "\u{41F}\u{440}\u{438}\u{432}\u{435}\u{442}, \u{43C}\u{438}\u{440}! \u{39A}\u{3B1}\u{3BB}\u{3B7}\u{3BC}\u{3AD}\u{3C1}\u{3B1}.",
        "Tabs\tand\nlines\r\nand\u{2028}more...", "x = a[1] + (b - c) / 2.5e3 #tag @name", "\u{5E9}\u{5DC}\u{5D5}\u{5DD} \u{5E2}\u{5D5}\u{5DC}\u{5DD}", "50%-60% of $100 (US$1,000)",
    ])
    func likeTheSystem(text: String) {
        let units = Array(text.utf16)
        #expect(TextBoundaries.words(units) == system(text, kCFStringTokenizerUnitWordBoundary))
        #expect(TextBoundaries.lines(units) == system(text, kCFStringTokenizerUnitLineBreak))
    }
    #endif
}
