import Testing
@testable import UIKitPrivate

/// Which word loses what was known of it, as Mac Catalyst 27.0 takes the other readings from a typed word.
@Suite struct TypedWordTests {
    private func word(_ text: String, _ offset: Int? = nil) -> String? {
        TypedWord.span(before: offset ?? text.utf16.count, in: text).map { span in
            String(decoding: Array(text.utf16)[span.location..<span.end], as: UTF16.self)
        }
    }

    @Test func theWordBeforeTheInsertionPoint() {
        #expect(word("one twoX") == "twoX" && word("one tXwo", 6) == "tXwo" && word("one Xtwo", 5) == "Xtwo")
        #expect(word("onetwo", 3) == "onetwo" && word("one tw") == "tw")
        #expect(word("one wo", 4) == nil && word("one", 0) == nil && word("") == nil && word("one", 9) == nil)
    }

    @Test func whatEndsAWord() {
        for mark in ["-", "'", ".", ",", "_", "\t", "\n", " ", "/", "@", "(", "\u{2019}", "\"", ":", "&", "+", "\u{1F600}"] { #expect(word("one two" + mark) == nil, "\(mark)") }
        for mark in ["-", ".", ",", "_", "\t", "/", "@", "(", "\"", ":", "&", "+", "\u{1F600}", "\u{4E2D}"] { #expect(word("one two" + mark + "a") == "a", "\(mark)a") }
        for mark in ["1", "\u{E9}", "'", "\u{2019}"] { #expect(word("one two" + mark + "a") == "two" + mark + "a", "\(mark)a") }
        #expect(word("one two\u{4E2D}") == nil && word("one two1") == "two1")
    }

    @Test func aCharacterOfSeveralUnitsIsOne() {
        #expect(TypedWord.span(before: 5, in: "\u{1F600} ab") == TextSpan(from: 3, to: 5))
        #expect(word("e\u{301}a") == "e\u{301}a")
    }
}
