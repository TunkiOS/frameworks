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

@Test func aMiddleCutOfTwoSizesKeepsTheNarrowerSideFull() {
    // Letters of Menlo at one size followed by letters at another, each an ellipsis of its own size wide, with a
    // paragraph style that truncates the middle: the letters the system's field draws before and after the ellipsis.
    let recorded: [(first: (size: Double, count: Int), second: (size: Double, count: Int), width: Double, head: Int, tail: Int)] = [
        ((14, 10), (28, 8), 20, 1, 0), ((14, 10), (28, 8), 52, 3, 1), ((14, 10), (28, 8), 90, 5, 2),
        ((14, 14), (28, 4), 24, 1, 0), ((14, 14), (28, 4), 56, 3, 1),
        ((14, 6), (28, 12), 54, 3, 1),
        ((14, 1), (28, 12), 26, 0, 0), ((14, 1), (28, 12), 60, 1, 2), ((14, 1), (28, 12), 94, 2, 3),
        ((10, 12), (30, 6), 50, 4, 1), ((10, 12), (30, 6), 86, 7, 2),
        ((28, 2), (14, 20), 76, 2, 4), ((28, 2), (14, 20), 94, 3, 5),
        ((28, 4), (14, 14), 144, 4, 8),
        ((28, 8), (14, 10), 100, 2, 5), ((28, 8), (14, 10), 110, 2, 7),
    ]
    for (first, second, width, head, tail) in recorded {
        let widths = [Double](repeating: first.size * 0.60205078125, count: first.count) + [Double](repeating: second.size * 0.60205078125, count: second.count)
        var line: [Double] = [], sum = 0.0
        for width in widths { sum += width; line.append(sum) }
        let cut = LineTruncation.middleCut(ends: line, ellipsis: { widths[min($0, widths.count - 1)] }, available: width)
        #expect(cut?.head == head && cut?.tail == tail, "\(first) then \(second) in \(width) points: \(String(describing: cut))")
    }
}

@Test func theWayAnEllipsisRunsIsTheDeeperOfItsEnds() {
    // A paragraph that runs right to left: digits run left to right in it, and so does an ellipsis that stands for
    // digits at either end of what is left out.
    #expect(LineTruncation.ellipsisRunsRightToLeft(paragraph: true, first: false, last: true) == false)
    #expect(LineTruncation.ellipsisRunsRightToLeft(paragraph: true, first: true, last: false) == false)
    #expect(LineTruncation.ellipsisRunsRightToLeft(paragraph: true, first: true, last: true))
    #expect(LineTruncation.ellipsisRunsRightToLeft(paragraph: true, first: false, last: false) == false)
    // A paragraph that runs left to right: Hebrew at either end of what is left out turns the ellipsis.
    #expect(LineTruncation.ellipsisRunsRightToLeft(paragraph: false, first: false, last: true))
    #expect(LineTruncation.ellipsisRunsRightToLeft(paragraph: false, first: true, last: false))
    #expect(LineTruncation.ellipsisRunsRightToLeft(paragraph: false, first: true, last: true))
    #expect(LineTruncation.ellipsisRunsRightToLeft(paragraph: false, first: false, last: false) == false)
}

@Test func aShrunkFontLeavesThirteenPointsFree() {
    // Fields whose font shrinks to fit, with letters 0.60205078125 of the font size wide: the size the system's field
    // reports after it is laid out.
    func size(_ letters: Int, at size: Double, minimum: Double, in room: Double, plain: Bool = true) -> Double {
        LineTruncation.shrunkFontSize(size: size, minimum: minimum, room: room, wholePoints: plain) { Double(letters) * $0 * 0.60205078125 }
    }
    // Eighteen letters at 14 points are 151.72 points wide.
    #expect(size(18, at: 14, minimum: 0, in: 165) == 14)
    #expect(size(18, at: 14, minimum: 0, in: 164.5) == 13)
    #expect(size(18, at: 14, minimum: 0, in: 160) == 13)
    // Twenty-five letters at 17 points with a minimum of 6: text without attributes needs its width taken up to a
    // whole point, text with attributes does not.
    #expect(size(25, at: 17, minimum: 6, in: 119) == 7)
    #expect(size(25, at: 17, minimum: 6, in: 118.5) == 6)
    #expect(size(25, at: 17, minimum: 6, in: 118.5, plain: false) == 7)
    #expect(size(25, at: 17, minimum: 6, in: 118, plain: false) == 6)
    #expect(size(25, at: 17, minimum: 6, in: 134) == 8)
    #expect(size(25, at: 17, minimum: 6, in: 133.5, plain: false) == 8)
    #expect(size(25, at: 17, minimum: 6, in: 133, plain: false) == 7)
}

@Test func aFontShrinksNoFurtherThanItsMinimum() {
    func size(at size: Double, minimum: Double, in room: Double) -> Double {
        LineTruncation.shrunkFontSize(size: size, minimum: minimum, room: room, wholePoints: true) { 18 * $0 * 0.60205078125 }
    }
    // Nothing fits: the minimum, or the size given where the minimum is zero.
    #expect(size(at: 14, minimum: 7, in: 30) == 7)
    #expect(size(at: 14, minimum: 0, in: 10) == 14)
    // A minimum that is no whole number of points below the size is tried after the whole steps.
    #expect(size(at: 14, minimum: 7.5, in: 30) == 7.5)
    #expect(size(at: 14.5, minimum: 0, in: 160) == 13.5)
    // A minimum above the size leaves the size alone.
    #expect(size(at: 14, minimum: 20, in: 30) == 14)
}

@Test func aFieldRefitsItsFontFromTheSizeItIsAt() {
    // Eighteen letters 0.60205078125 of the font size wide, given at 14 points: the sizes the system's field reports
    // on Mac Catalyst 27.0 after it is laid out again at a size an earlier layout left it at.
    func size(from current: Double, given: Double = 14, minimum: Double, in room: Double, letters: Int = 18, plain: Bool = true) -> Double {
        LineTruncation.refittedFontSize(current: current, given: given, minimum: minimum, room: room, wholePoints: plain) { Double(letters) * $0 * 0.60205078125 }
    }
    // Too wide: down from the current size, and not at all where the minimum is above it.
    #expect(size(from: 8, minimum: 7, in: 90) == 7)
    #expect(size(from: 8, minimum: 7.5, in: 90) == 7.5)
    #expect(size(from: 8, minimum: 8, in: 90) == 8)
    #expect(size(from: 8, minimum: 10, in: 90) == 8)
    #expect(size(from: 8, minimum: 10, in: 99) == 8)
    #expect(size(from: 8, minimum: 20, in: 90) == 8)
    #expect(size(from: 8, minimum: 10, in: 100, letters: 19) == 8)
    #expect(size(from: 10, minimum: 10, in: 90) == 10)
    #expect(size(from: 10, minimum: 7, in: 105) == 8)
    #expect(size(from: 20, minimum: 7, in: 100) == 8)
    // A minimum of zero goes down to the last size above zero that fits, and stays where none does.
    #expect(size(from: 8, minimum: 0, in: 90) == 7)
    #expect(size(from: 8, minimum: 0, in: 36) == 2)
    #expect(size(from: 8, minimum: 0, in: 24) == 1)
    #expect(size(from: 8, minimum: 0, in: 23) == 8)
    #expect(size(from: 14.5, given: 14.5, minimum: 0, in: 36) == 1.5)
    #expect(size(from: 14.5, given: 14.5, minimum: 0, in: 20) == 0.5)
    // Exactly as wide as the room: the size stays, whatever the minimum.
    #expect(size(from: 8, minimum: 10, in: 100) == 8)
    #expect(size(from: 8, minimum: 10, in: 95, letters: 17) == 8)
    // Narrower than the room: up by whole points while the line fits, to no more than the given size, and then no
    // smaller than the minimum.
    #expect(size(from: 8, minimum: 0, in: 110) == 8)
    #expect(size(from: 8, minimum: 8, in: 115) == 9)
    #expect(size(from: 7, minimum: 0, in: 100) == 8)
    #expect(size(from: 10, minimum: 10, in: 300) == 14)
    #expect(size(from: 8, minimum: 10, in: 100.5) == 10)
    #expect(size(from: 8, minimum: 10, in: 95.5, letters: 17) == 10)
    #expect(size(from: 8, minimum: 10, in: 100, plain: false) == 10)
    #expect(size(from: 8, minimum: 10, in: 99.5, plain: false) == 8)
    #expect(size(from: 8, minimum: 12, in: 105) == 12)
    #expect(size(from: 12, minimum: 12, in: 150) == 12)
    #expect(size(from: 12, minimum: 12, in: 160) == 13)
    #expect(size(from: 8, minimum: 20, in: 115) == 20)
    #expect(size(from: 8, minimum: 20, in: 300) == 20)
    // The steps up are whole points from the current size, the last one to the given size.
    #expect(size(from: 7, given: 14.5, minimum: 7, in: 112) == 9)
    #expect(size(from: 7, given: 14.5, minimum: 7, in: 168) == 14)
    #expect(size(from: 14, given: 14.5, minimum: 7, in: 172) == 14.5)
    #expect(size(from: 7.3, minimum: 7.3, in: 105) == 8.3)
    #expect(size(from: 8.3, minimum: 7.3, in: 300) == 14)
    // At or above the given size a line that fits stays as it is.
    #expect(size(from: 20, minimum: 20, in: 300) == 20)
    #expect(size(from: 20, minimum: 25, in: 300) == 20)
    #expect(size(from: 20, minimum: 7, in: 300) == 20)
    #expect(size(from: 14, minimum: 20, in: 300, letters: 3) == 14)
}

@Test func theDiscsOfASecureFieldAreCenteredByTheFontTheyHide() {
    // The height: a font's ascent and descent, each to the nearest whole point.
    #expect(LineTruncation.secureLineHeight(ascender: 12.9951171875, descender: -3.3017578125) == 16)   // Menlo 14
    #expect(LineTruncation.secureLineHeight(ascender: 10.7802734375, descender: -3.2197265625) == 14)   // Helvetica 14
    #expect(LineTruncation.secureLineHeight(ascender: 12.4755859375, descender: -3.0283203125) == 15)   // Times New Roman 14
    #expect(LineTruncation.secureLineHeight(ascender: 26.25, descender: -21.035034179687504) == 47)     // Zapfino 14
    #expect(LineTruncation.secureLineHeight(ascender: 22.5, descender: -18.030029296875) == 41)         // Zapfino 12
    #expect(LineTruncation.secureLineHeight(ascender: 25.990234375, descender: -6.603515625) == 33)     // Menlo 28
    // The top: centered, then down to a whole pixel.
    #expect(LineTruncation.secureLineTop(middle: 30, height: 16, scale: 1) == 22)
    #expect(LineTruncation.secureLineTop(middle: 30, height: 15, scale: 1) == 23)
    #expect(LineTruncation.secureLineTop(middle: 30, height: 14, scale: 1) == 23)
    #expect(LineTruncation.secureLineTop(middle: 30, height: 47, scale: 1) == 7)
    #expect(LineTruncation.secureLineTop(middle: 30.5, height: 16, scale: 1) == 23)
    #expect(LineTruncation.secureLineTop(middle: 30, height: 15, scale: 2) == 22.5)
    #expect(LineTruncation.secureLineTop(middle: 30.25, height: 16, scale: 2) == 22.5)
    #expect(LineTruncation.secureLineTop(middle: 30.25, height: 15, scale: 2) == 23)
    #expect(LineTruncation.secureLineTop(middle: 30, height: 15, scale: 0) == 23)
}

@Test func theDiscsOfASecureFieldAreAsFarApartAsRecorded() {
    // The width of a line of one U+2981 in the system font at each size, which is how far apart a secure field
    // draws its discs for text of that size.
    let recorded: [(size: Double, pitch: Double)] = [(6, 4.08984), (10, 6.66016), (14, 8.94141), (14.5, 9.21826), (17, 10.58350), (17.5, 10.84196),
                                                    (20, 12.02843), (23, 13.99343), (28, 17.30859), (32, 19.75), (36, 22.131), (40, 24.55078), (128, 77.375)]
    for (size, pitch) in recorded {
        #expect(abs(LineTruncation.secureDiscPitch(fontSize: size) - pitch) < 0.02, "at \(size) points: \(LineTruncation.secureDiscPitch(fontSize: size))")
    }
    #expect(LineTruncation.secureDiscPitch(fontSize: 0) == 0)
}

// The text rectangles of fields with two pixels to a point, as `textRect(forBounds:)` gave them on Mac Catalyst 27.0.
@Test func aFieldsTextRectangleReachesOutToWholePixels() {
    func room(_ minX: Double, _ minY: Double, _ maxX: Double, _ maxY: Double, scale: Double = 2) -> [Double] {
        let made = LineTruncation.textRoom(minX: minX, minY: minY, maxX: maxX, maxY: maxY, scale: scale)
        return [made.minX, made.minY, made.maxX, made.maxY]
    }
    // Borderless fields 100.1, 100.25, 100.5 and 100.6 points wide.
    #expect(room(0, 0, 100.1, 30) == [0, 0, 100.5, 30])
    #expect(room(0, 0, 100.25, 30) == [0, 0, 100.5, 30])
    #expect(room(0, 0, 100.5, 30) == [0, 0, 100.5, 30])
    #expect(room(0, 0, 100.6, 30) == [0, 0, 101, 30])
    // And 30.2 and 30.6 high.
    #expect(room(0, 0, 100, 30.2) == [0, 0, 100, 30.5])
    #expect(room(0, 0, 100, 30.6) == [0, 0, 100, 31])
    // Bounds that start between pixels: the near edges go back, the far ones on.
    #expect(room(0.1, 0.6, 50.4, 20.7) == [0, 0.5, 50.5, 21])
    #expect(room(-3.3, 0, 6.9, 5) == [-3.5, 0, 7, 5])
    // A rounded border's insets of 7 and 2 in a field 33.3 by 21.7.
    #expect(room(7, 2, 26.3, 19.7) == [7, 2, 26.5, 20])
    // One pixel to a point, and no scale at all.
    #expect(room(0.1, 0.6, 50.4, 20.7, scale: 1) == [0, 0, 51, 21])
    #expect(room(0.1, 0.6, 50.4, 20.7, scale: 0) == [0.1, 0.6, 50.4, 20.7])
}

// Edges within a ten-thousandth of a pixel past a whole one stay on it, as `textRect(forBounds:)` gave them on Mac
// Catalyst 27.0 with two pixels to a point: the change lay at 0.00005 points for edges from 1 to 100000 points.
@Test func anEdgeBarelyPastAWholePixelStaysOnIt() {
    func room(_ minX: Double, _ minY: Double, _ maxX: Double, _ maxY: Double) -> [Double] {
        let made = LineTruncation.textRoom(minX: minX, minY: minY, maxX: maxX, maxY: maxY, scale: 2)
        return [made.minX, made.minY, made.maxX, made.maxY]
    }
    #expect(room(0, 0, 100.00001, 30.00001) == [0, 0, 100, 30])
    #expect(room(0, 0, 100.00004, 30.00004) == [0, 0, 100, 30])
    #expect(room(0, 0, 100.00006, 30.00006) == [0, 0, 100.5, 30.5])
    #expect(room(0, 0, 100.0000001, 30) == [0, 0, 100, 30])
    #expect(room(0, 0, 100.50004, 30) == [0, 0, 100.5, 30])
    #expect(room(0, 0, 100.50006, 30) == [0, 0, 101, 30])
    // Far edges that sums of tenths leave a hair past a pixel.
    #expect(room(0.1, 0, 0.1 + 1.4000000000000001, 10) == [0, 0, 1.5, 10])
    #expect((0.1 + 1.4000000000000001) * 2 > 3)
    #expect(room(0, 0, 2.5000000000000004, 3.0000000000000004) == [0, 0, 2.5, 3])
    #expect(room(0, 0, 4.500000000000001, 10) == [0, 0, 4.5, 10])
    // Near edges a little before a pixel.
    #expect(room(-0.00001, -0.00004, 100, 30) == [0, 0, 100, 30])
    #expect(room(-0.00006, 0.49996, 100, 30) == [-0.5, 0.5, 100, 30])
    #expect(room(0.49991, 999.99996, 100, 1030) == [0, 1000, 100, 1030])
    #expect(room(99999.99994, 0, 100050, 30) == [99999.5, 0, 100050, 30])
    #expect(room(0, 0, 100000.00004, 4096.00006) == [0, 0, 100000, 4096.5])
}

// Seventeen `h` of Helvetica are 9.45459 points apiece at a font size of 10 and 104.0005 points wide at 11: with the
// margin of 13 they want 117.0005. On Mac Catalyst 27.0 a field whose text rectangle is 117 points wide keeps them at
// 10 points and one of 117.5 sets them at 11; given without attributes, their width taken up to 105, they wait for 118.
@Test func aLineHalfAThousandthTooWideDoesNotFitAShrinkingFont() {
    func size(room: Double, plain: Bool) -> Double {
        LineTruncation.refittedFontSize(current: 14, given: 14, minimum: 4, room: room, wholePoints: plain) { 104.0005 * $0 / 11 }
    }
    #expect(size(room: 117, plain: false) == 10)
    #expect(size(room: 117.5, plain: false) == 11)
    #expect(size(room: 117.5, plain: true) == 10)
    #expect(size(room: 118, plain: true) == 11)
    // A line exactly as wide as the room still fits.
    #expect(LineTruncation.refittedFontSize(current: 14, given: 14, minimum: 4, room: 123, wholePoints: false) { 10 * $0 } == 11)
}
