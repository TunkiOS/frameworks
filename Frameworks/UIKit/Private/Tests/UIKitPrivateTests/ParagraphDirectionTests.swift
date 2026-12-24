import Testing
@testable import UIKitPrivate

// The first-strong rule of the Unicode Bidirectional Algorithm (UAX #9, P2 and P3) over the table of
// strong characters made from the Unicode Character Database's Bidi_Class (17.0.0). The same texts are drawn
// against the system's UIKit in Tests/NaturalAlignmentDrawingTests.swift.

private func runsRightToLeft(_ text: String) -> Bool { ParagraphDirection.isRightToLeft(text.unicodeScalars) }

@Test func strongCharactersHaveADirection() {
    #expect(ParagraphDirection.strength(of: "a") == .leftToRight)
    #expect(ParagraphDirection.strength(of: "\u{5D0}") == .rightToLeft)
    #expect(ParagraphDirection.strength(of: "\u{645}") == .rightToLeft)
    #expect(ParagraphDirection.strength(of: "\u{200E}") == .leftToRight)
    #expect(ParagraphDirection.strength(of: "\u{200F}") == .rightToLeft)
    #expect(ParagraphDirection.strength(of: "\u{61C}") == .rightToLeft)
    // N'Ko digits are right-to-left characters; Arabic-Indic digits are numbers.
    #expect(ParagraphDirection.strength(of: "\u{7C1}") == .rightToLeft)
    #expect(ParagraphDirection.strength(of: "\u{661}") == .none)
    #expect(ParagraphDirection.strength(of: "\u{6F1}") == .none)
}

@Test func weakAndNeutralCharactersHaveNone() {
    for scalar in ["1", " ", "!", "(", "\u{5B0}", "\u{64B}", "\u{202B}", "\u{202E}", "\u{FEFF}", "\u{60C}", "\u{FD3E}", "\n"] as [Unicode.Scalar] {
        #expect(ParagraphDirection.strength(of: scalar) == .none, "U+\(String(scalar.value, radix: 16))")
    }
}

@Test func theTableIsInCodePointOrder() {
    let changes = StrongDirectionTable.changes
    #expect(!changes.isEmpty && StrongDirectionTable.unicodeVersion.split(separator: ".").count == 3)
    for (before, after) in zip(changes, changes.dropFirst()) {
        // Each entry starts a run later than the one before, of another class.
        #expect(before >> 2 < after >> 2 && before & 3 != after & 3 && after & 3 < 3)
    }
    #expect(changes.first.map { $0 >> 2 } == 0x41 && changes.first.map { $0 & 3 } == 1)
    // Both ends of a run, and the code points on either side of it.
    #expect(ParagraphDirection.strength(of: "@") == .none && ParagraphDirection.strength(of: "A") == .leftToRight)
    #expect(ParagraphDirection.strength(of: "Z") == .leftToRight && ParagraphDirection.strength(of: "[") == .none)
    #expect(ParagraphDirection.strength(of: "\u{0}") == .none && ParagraphDirection.strength(of: "\u{10FFFF}") == .none)
    #expect(ParagraphDirection.strength(of: "\u{10FFFD}") == .leftToRight)
}

// The classes follow the database and not the kind of character: digits, punctuation and symbols of
// left-to-right scripts are strong, and so are the digits of a right-to-left script.
@Test func strengthIsTheBidiClassNotTheGeneralCategory() {
    // Devanagari, Bengali and Thai digits, the danda, a parenthesized Hangul symbol, an Ethiopic digit, an Armenian apostrophe.
    for scalar in ["\u{966}", "\u{9E6}", "\u{E51}", "\u{964}", "\u{3200}", "\u{1369}", "\u{55A}", "\u{E000}"] as [Unicode.Scalar] {
        #expect(ParagraphDirection.strength(of: scalar) == .leftToRight, "U+\(String(scalar.value, radix: 16))")
    }
    // A Kharoshthi digit (R) and the Arabic ray sign (AL).
    for scalar in ["\u{10A40}", "\u{608}", "\u{10A48}"] as [Unicode.Scalar] {
        #expect(ParagraphDirection.strength(of: scalar) == .rightToLeft, "U+\(String(scalar.value, radix: 16))")
    }
    // Modifier letters and a Greek acrophonic number are neutral, and so are the Arabic number signs.
    for scalar in ["\u{2B9}", "\u{2C6}", "\u{10140}", "\u{600}", "\u{606}", "\u{60A}", "\u{20C5}"] as [Unicode.Scalar] {
        #expect(ParagraphDirection.strength(of: scalar) == .none, "U+\(String(scalar.value, radix: 16))")
    }
    #expect(!runsRightToLeft("\u{966}\u{967} \u{5D0}"))
    #expect(!runsRightToLeft("\u{964} \u{5D0}"))
    #expect(runsRightToLeft("\u{2B9}\u{2B9} \u{5D0}"))
    #expect(runsRightToLeft("\u{10140} \u{5D0}"))
    #expect(runsRightToLeft("\u{10A40} abc"))
    #expect(runsRightToLeft("\u{608} abc"))
}

// A code point with no character has the default class of where it is.
@Test func unassignedCodePointsHaveTheirDefaultClass() {
    #expect(ParagraphDirection.strength(of: "\u{378}") == .leftToRight)
    #expect(ParagraphDirection.strength(of: "\u{2FE0}") == .leftToRight)
    #expect(ParagraphDirection.strength(of: "\u{5FF}") == .rightToLeft)
    #expect(ParagraphDirection.strength(of: "\u{7BF}") == .rightToLeft)
    #expect(ParagraphDirection.strength(of: "\u{1EFFF}") == .rightToLeft)
    #expect(ParagraphDirection.strength(of: "\u{20C5}") == .none)
    #expect(!runsRightToLeft("\u{378} \u{5D0}") && runsRightToLeft("\u{5FF} abc"))
}

@Test func theFirstStrongCharacterDecides() {
    #expect(runsRightToLeft("\u{5D0}\u{5D1} abc"))
    #expect(!runsRightToLeft("abc \u{5D0}\u{5D1}"))
    #expect(runsRightToLeft("123 (\u{5D0})"))
    #expect(runsRightToLeft("\u{200F}abc"))
    #expect(!runsRightToLeft("\u{200E}\u{5D0}"))
    #expect(!runsRightToLeft("\u{5B0}abc"))
    #expect(runsRightToLeft("\u{1E900}"))
    #expect(runsRightToLeft("\u{FB2A}"))
    #expect(runsRightToLeft("\u{FE8D}"))
}

@Test func textWithoutAStrongCharacterRunsLeftToRight() {
    #expect(!runsRightToLeft(""))
    #expect(!runsRightToLeft("123 !?"))
    #expect(!runsRightToLeft("\u{661}\u{662}"))
}

@Test func isolatesAreSkipped() {
    #expect(!runsRightToLeft("\u{2067}\u{5D0}\u{2069} abc"))
    #expect(runsRightToLeft("\u{2066}abc\u{2069} \u{5D0}"))
    #expect(!runsRightToLeft("\u{2067}abc"))
    #expect(runsRightToLeft("\u{2068}a\u{2066}b\u{2069}c\u{2069}\u{5D0}"))
    // An embedding is not an isolate: what follows it still counts.
    #expect(!runsRightToLeft("\u{202B}abc"))
    // A pop with nothing to close is passed over.
    #expect(runsRightToLeft("\u{2069}\u{5D0}"))
}

@Test func flushFollowsTheAlignment() {
    #expect(ParagraphDirection.flush(alignment: .left, resolvesNatural: true, rightToLeft: true, width: 200) == 0)
    #expect(ParagraphDirection.flush(alignment: .center, resolvesNatural: true, rightToLeft: true, width: 200) == 0.5)
    #expect(ParagraphDirection.flush(alignment: .right, resolvesNatural: false, rightToLeft: false, width: 200) == 1)
    #expect(ParagraphDirection.flush(alignment: .right, resolvesNatural: false, rightToLeft: false, width: 20_000_000) == 1)
}

@Test func naturalAndJustifiedResolveOnlyWhenAsked() {
    for alignment in [TextAlignmentName.natural, .justified] {
        #expect(ParagraphDirection.flush(alignment: alignment, resolvesNatural: false, rightToLeft: true, width: 200) == 0)
        #expect(ParagraphDirection.flush(alignment: alignment, resolvesNatural: true, rightToLeft: true, width: 200) == 1)
        #expect(ParagraphDirection.flush(alignment: alignment, resolvesNatural: true, rightToLeft: false, width: 200) == 0)
        #expect(ParagraphDirection.flush(alignment: alignment, resolvesNatural: true, rightToLeft: true, width: 9_999_999) == 1)
        #expect(ParagraphDirection.flush(alignment: alignment, resolvesNatural: true, rightToLeft: true, width: 10_000_000) == 0)
    }
}
