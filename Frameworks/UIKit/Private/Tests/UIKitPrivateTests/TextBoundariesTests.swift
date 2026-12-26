import Testing
@testable import UIKitPrivate

// The expectations were read from the system's UITextInputStringTokenizer over a
// text view holding this text, on Mac Catalyst 27.0.
private let sample = TextBoundaries("Hello, world. Second sentence here!\nNew para  two words.")

private func step(_ position: Int, _ granularity: TextGranularity, _ forward: Bool) -> Int? {
    sample.position(from: position, toBoundary: granularity, forward: forward)
}

@Test func wordStepsForward() {
    #expect(step(0, .word, true) == 5)
    #expect(step(3, .word, true) == 5)
    #expect(step(5, .word, true) == 7)
    #expect(step(6, .word, true) == 7)
    #expect(step(12, .word, true) == 14)
    #expect(step(35, .word, true) == 36)
    #expect(step(45, .word, true) == 46)
    #expect(step(56, .word, true) == nil)
}

@Test func wordStepsBackward() {
    #expect(step(0, .word, false) == nil)
    #expect(step(3, .word, false) == 0)
    #expect(step(5, .word, false) == 0)
    #expect(step(7, .word, false) == 5)
    #expect(step(35, .word, false) == 34)
    #expect(step(45, .word, false) == 44)
    #expect(step(56, .word, false) == 55)
}

@Test func wordBoundariesAndUnits() {
    #expect(!sample.isPosition(0, atBoundary: .word, forward: true))
    #expect(sample.isPosition(0, atBoundary: .word, forward: false))
    #expect(sample.isPosition(5, atBoundary: .word, forward: true))
    #expect(sample.isPosition(7, atBoundary: .word, forward: false))
    #expect(!sample.isPosition(6, atBoundary: .word, forward: true))
    #expect(sample.isPosition(0, withinUnit: .word, forward: true))
    #expect(!sample.isPosition(5, withinUnit: .word, forward: true))
    #expect(sample.isPosition(5, withinUnit: .word, forward: false))
    #expect(!sample.isPosition(6, withinUnit: .word, forward: false))
    #expect(sample.rangeEnclosing(3, granularity: .word, forward: true) == TextUnitRange(start: 0, end: 5))
    #expect(sample.rangeEnclosing(6, granularity: .word, forward: true) == nil)
    #expect(sample.rangeEnclosing(12, granularity: .word, forward: false) == TextUnitRange(start: 7, end: 12))
}

@Test func sentences() {
    #expect(sample.sentences() == [TextUnitRange(start: 0, end: 14), TextUnitRange(start: 14, end: 36), TextUnitRange(start: 36, end: 56)])
    #expect(step(14, .sentence, true) == 36)
    #expect(step(14, .sentence, false) == 0)
    #expect(sample.isPosition(14, atBoundary: .sentence, forward: true))
    #expect(sample.isPosition(14, withinUnit: .sentence, forward: true))
    #expect(sample.isPosition(56, atBoundary: .sentence, forward: true))
    #expect(!sample.isPosition(0, atBoundary: .sentence, forward: true))
    #expect(step(56, .sentence, true) == nil)
}

@Test func paragraphs() {
    #expect(sample.paragraphs() == [TextUnitRange(start: 0, end: 36), TextUnitRange(start: 36, end: 56)])
    #expect(step(20, .paragraph, true) == 36)
    #expect(step(36, .paragraph, true) == 56)
    #expect(step(36, .paragraph, false) == 0)
    #expect(TextBoundaries("a\r\nb").paragraphs() == [TextUnitRange(start: 0, end: 3), TextUnitRange(start: 3, end: 4)])
}

@Test func charactersAndDocument() {
    #expect(step(0, .character, true) == 1)
    #expect(step(0, .character, false) == nil)
    #expect(step(56, .character, true) == nil)
    #expect(step(56, .character, false) == 55)
    #expect(!sample.isPosition(3, atBoundary: .character, forward: true))
    #expect(!sample.isPosition(3, withinUnit: .character, forward: true))
    #expect(step(0, .document, true) == nil)
    #expect(sample.isPosition(56, atBoundary: .document, forward: true))
    #expect(sample.isPosition(0, atBoundary: .document, forward: false))
    #expect(!sample.isPosition(0, atBoundary: .document, forward: true))
    #expect(sample.rangeEnclosing(3, granularity: .document, forward: true) == nil)
}

@Test func composedCharacters() {
    let emoji = TextBoundaries("a\u{1F600}e\u{301}b")
    #expect(emoji.nextCharacter(after: 1) == 3)
    #expect(emoji.nextCharacter(after: 3) == 5)
    #expect(emoji.previousCharacter(before: 5) == 3)
    #expect(emoji.previousCharacter(before: 3) == 1)
    #expect(emoji.characterRange(at: 2) == TextUnitRange(start: 1, end: 3))
    #expect(TextBoundaries("don't stop").words() == [TextUnitRange(start: 0, end: 5), TextUnitRange(start: 6, end: 10)])
}

@Test func numbersAndJoinersInWords() {
    // The words a text view's tokenizer gives on Mac Catalyst 27.0.
    func words(_ text: String) -> [String] { TextBoundaries(text).words().map { "\($0.start)-\($0.end)" } }
    #expect(words("x_y z") == ["0-1", "2-3", "4-5"])
    #expect(words("12,345 1.5e3 a.b.c") == ["0-6", "7-12", "13-14", "15-16", "17-18"])
    #expect(words("me@ex.com") == ["0-2", "3-5", "6-9"])
    #expect(words("1:30") == ["0-1", "2-4"])
    #expect(words("1. v1.2 10%") == ["0-1", "3-7", "8-10"])
}
