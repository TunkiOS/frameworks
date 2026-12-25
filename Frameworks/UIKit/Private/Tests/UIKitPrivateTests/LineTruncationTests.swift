import Testing
@testable import UIKitPrivate

// Where the system's UITextField cuts a line that is too wide, recorded on Mac Catalyst 27.0 by
// drawing a field into a bitmap. The font is Menlo at 14 points, whose every character, the
// ellipsis included, is 8.4287109375 points wide; the paragraph style truncates the tail and does
// not tighten.

private let advance = 8.4287109375

/// The ends of a line of so many characters of the fixed-pitch font.
private func ends(_ count: Int) -> [Double] { (1...count).map { Double($0) * advance } }

private func kept(_ count: Int, in width: Double) -> Int? {
    LineTruncation.tailCut(ends: ends(count), ellipsis: advance, available: LineTruncation.available(width: width, scale: 2))
}

@Test func aLineThatFitsIsNotCut() {
    #expect(kept(26, in: 220) == nil)
    #expect(kept(8, in: 68) == nil)
    #expect(LineTruncation.tailCut(ends: [], ellipsis: advance, available: 0) == nil)
}

@Test func theCharactersKeptLeaveRoomForTheEllipsis() {
    // The 26 letters of the alphabet in fields of these widths: the letters drawn before the ellipsis.
    let recorded: [(width: Double, kept: Int)] = [(17, 1), (25, 1), (26, 2), (50, 4), (60, 6), (68, 7), (76, 8), (100, 10)]
    for (width, count) in recorded {
        #expect(kept(26, in: width) == count, "in \(width) points")
    }
}

@Test func theEllipsisIsDrawnAloneWhereNoCharacterFitsBesideIt() {
    #expect(kept(26, in: 10) == 0)
    #expect(kept(26, in: 8) == 0)
    #expect(kept(26, in: 0) == 0)
}

@Test func theWidthIsTakenUpToAWholePixel() {
    // Two characters and the ellipsis are 25.286 points: drawn in 25.05 points, not in 25.
    #expect(kept(26, in: 25.05) == 2)
    #expect(kept(26, in: 25) == 1)
    // Eight characters are 67.43 points and are whole in a field of 67.42.
    #expect(kept(8, in: 67.42) == nil)
    #expect(kept(8, in: 60) == 6)
    #expect(LineTruncation.available(width: 16.55, scale: 2) == 17)
    #expect(LineTruncation.available(width: 16.5, scale: 2) == 16.5)
    #expect(LineTruncation.available(width: 16.2, scale: 1) == 17)
    #expect(LineTruncation.available(width: 16.2, scale: 0) == 16.2)
}

@Test func aThousandthOfAPointIsForgiven() {
    // Six characters and the ellipsis are 59.0009765625 points and are drawn in 59 points; thirteen
    // and the ellipsis are 118.001953125 and are not drawn in 118.
    #expect(kept(26, in: 59) == 6)
    #expect(kept(26, in: 118) == 12)
    #expect(kept(26, in: 118.05) == 13)
}

@Test func whiteSpaceBeforeTheEllipsisIsLeftOut() {
    // "abcd  efghijkl" in 60 points: six characters fit beside the ellipsis, and "abcd…" is drawn.
    let spaces = [false, false, false, false, true, true] + [Bool](repeating: false, count: 8)
    #expect(LineTruncation.tailCut(ends: ends(14), isSpace: spaces, ellipsis: advance, available: 60) == 4)
    // In 68 points the seventh character is a letter and stays, with the spaces before it.
    #expect(LineTruncation.tailCut(ends: ends(14), isSpace: spaces, ellipsis: advance, available: 68) == 7)
    // A line of spaces only keeps none of them.
    #expect(LineTruncation.tailCut(ends: ends(5), isSpace: [true, true, true, true, true], ellipsis: advance, available: 30) == 0)
}

@Test func charactersOfDifferentWidths() {
    // An emoji sequence 20 points wide between letters: "ab", the sequence and "c" fit in 60 points with the ellipsis.
    let line = [advance, 2 * advance, 2 * advance + 20, 3 * advance + 20, 4 * advance + 20, 5 * advance + 20]
    #expect(LineTruncation.tailCut(ends: line, ellipsis: advance, available: 60) == 4)
    #expect(LineTruncation.tailCut(ends: line, ellipsis: advance, available: 40) == 2)
}

@Test func theFirstCharacterOutsideTheWidth() {
    #expect(LineTruncation.firstOutside(ends: ends(26), available: 100) == 11)
    #expect(LineTruncation.firstOutside(ends: ends(8), available: 68) == nil)
    #expect(LineTruncation.firstOutside(ends: [], available: 10) == nil)
    // Seven characters are a thousandth wider than 59 points and count as inside.
    #expect(LineTruncation.firstOutside(ends: ends(26), available: 59) == 7)
}

@Test func theEllipsisIsMeasuredAsTheFirstCharacterOutsideIsWritten() {
    // Ten letters of the font and six of it at twice the size, in 100 points: the eleventh character is the
    // first outside, an ellipsis of its size is 16.857 points wide, and nine letters are drawn before one.
    let line = ends(10) + (1...6).map { 10 * advance + Double($0) * 2 * advance }
    #expect(LineTruncation.firstOutside(ends: line, available: 100) == 10)
    #expect(LineTruncation.tailCut(ends: line, ellipsis: 2 * advance, available: 100) == 9)
    // In 90 points eight are drawn, and in 104 all ten.
    #expect(LineTruncation.firstOutside(ends: line, available: 90) == 10)
    #expect(LineTruncation.tailCut(ends: line, ellipsis: 2 * advance, available: 90) == 8)
    #expect(LineTruncation.firstOutside(ends: line, available: 104) == 11)
    #expect(LineTruncation.tailCut(ends: line, ellipsis: 2 * advance, available: 104) == 10)
}

@Test func theCharactersKeptAfterAnEllipsisAtTheHead() {
    // The 26 letters with a paragraph style that truncates the head: the letters drawn after the ellipsis.
    let recorded: [(width: Double, kept: Int)] = [(10, 0), (17, 1), (25, 1), (26, 2), (50, 4), (60, 6), (68, 7), (76, 8), (84, 8), (93, 10),
                                                 (100, 10), (110, 12)]
    for (width, count) in recorded {
        #expect(LineTruncation.headCut(ends: ends(26), ellipsis: advance, available: width) == count, "in \(width) points")
    }
    #expect(LineTruncation.headCut(ends: ends(8), ellipsis: advance, available: 68) == nil)
    #expect(LineTruncation.headCut(ends: [], ellipsis: advance, available: 0) == nil)
}

@Test func whiteSpaceAfterAnEllipsisAtTheHeadIsLeftOut() {
    // "abcdefgh  ijkl" in 60 points is drawn as "…ijkl", and in 68 as "…h  ijkl".
    let spaces = [Bool](repeating: false, count: 8) + [true, true] + [Bool](repeating: false, count: 4)
    #expect(LineTruncation.headCut(ends: ends(14), isSpace: spaces, ellipsis: advance, available: 60) == 4)
    #expect(LineTruncation.headCut(ends: ends(14), isSpace: spaces, ellipsis: advance, available: 68) == 7)
}

@Test func theCharactersKeptAroundAnEllipsisInTheMiddle() {
    // The 26 letters with a paragraph style that truncates the middle: the letters drawn before and after the ellipsis.
    let recorded: [(width: Double, head: Int, tail: Int)] = [(10, 0, 0), (17, 0, 0), (25, 0, 0), (26, 1, 1), (50, 2, 2), (60, 3, 3), (68, 3, 4),
                                                            (76, 4, 4), (84, 4, 4), (93, 5, 5), (100, 5, 5), (110, 6, 6)]
    for (width, head, tail) in recorded {
        let cut = LineTruncation.middleCut(ends: ends(26), ellipsis: { _ in advance }, available: width)
        #expect(cut?.head == head && cut?.tail == tail, "in \(width) points: \(String(describing: cut))")
    }
    #expect(LineTruncation.middleCut(ends: ends(8), ellipsis: { _ in advance }, available: 68) == nil)
    #expect(LineTruncation.middleCut(ends: [], ellipsis: { _ in advance }, available: 0) == nil)
}

@Test func whiteSpaceBesideAnEllipsisInTheMiddleIsLeftOut() {
    func cut(_ text: String, _ width: Double) -> [Int] {
        let cut = LineTruncation.middleCut(ends: ends(text.count), isSpace: text.map { $0 == " " }, ellipsis: { _ in advance }, available: width)
        return [cut?.head ?? -1, cut?.tail ?? -1]
    }
    // The room the space before the ellipsis leaves goes to the characters after it.
    #expect(cut("ab  cdefghij  kl", 60) == [2, 2])
    #expect(cut("ab  cdefghij  kl", 68) == [2, 5])
    #expect(cut("abcdefghijk  l", 60) == [3, 1])
    #expect(cut("abcdefghijk  l", 68) == [3, 4])
    #expect(cut("abcdefgh  ijkl", 60) == [3, 3])
    #expect(cut("abcd  efghijkl", 68) == [3, 4])
}

@Test func anEllipsisInTheMiddleAsWideAsTheCharacterItStandsFor() {
    // Two letters at twice the size, the ellipsis at that size and five letters, of eight large and ten small in 100 points.
    let large = (1...8).map { Double($0) * 2 * advance }
    let line = large + (1...10).map { 16 * advance + Double($0) * advance }
    let cut = LineTruncation.middleCut(ends: line, ellipsis: { $0 < 8 ? 2 * advance : advance }, available: 100)
    #expect(cut?.head == 2 && cut?.tail == 5)
    let wider = LineTruncation.middleCut(ends: line, ellipsis: { $0 < 8 ? 2 * advance : advance }, available: 110)
    #expect(wider?.head == 2 && wider?.tail == 7)
}
