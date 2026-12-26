import Testing
@testable import UIKitPrivate

// What a mouse selects was recorded in a text field of the system's on Mac
// Catalyst 27.0; the rest follows Apple's description of text gestures.

private func span(_ from: Int, _ to: Int) -> TextSpan { TextSpan(from: from, to: to) }

@Test func pressesInARow() {
    #expect(TextSelectionStep(pressCount: 1) == .character)
    #expect(TextSelectionStep(pressCount: 2) == .word)
    #expect(TextSelectionStep(pressCount: 3) == .paragraph)
    #expect(TextSelectionStep(pressCount: 4) == .character)
    #expect(TextSelectionStep(pressCount: 0) == .character)
}

@Test func dragsSelectFromTheAnchor() {
    let text = TextBoundaries("Hello brave. (new) world's 3.14 a-b")
    // From a press at 8: to 2, and to 12.
    #expect(text.dragSpan(from: span(8, 8), to: 2, by: .character) == span(2, 8))
    #expect(text.dragSpan(from: span(8, 8), to: 12, by: .character) == span(8, 12))
    // From a second press on "brave".
    let brave = text.span(at: 8, by: .word)
    #expect(brave == span(6, 11))
    #expect(text.dragSpan(from: brave, to: 2, by: .word) == span(0, 11))
    #expect(text.dragSpan(from: brave, to: 8, by: .word) == span(6, 11))
    #expect(text.dragSpan(from: brave, to: 15, by: .word) == span(6, 17))
    #expect(text.dragSpan(from: brave, to: 20, by: .word) == span(6, 26))
    let lines = TextBoundaries("one\ntwo\nthree")
    #expect(lines.dragSpan(from: lines.span(at: 5, by: .paragraph), to: 9, by: .paragraph) == span(4, 13))
}

@Test func secondPressBeforeTheFirstWord() {
    let text = TextBoundaries("  ab")
    #expect(text.span(at: 0, by: .word) == span(0, 4))
    #expect(text.span(at: 1, by: .word) == span(1, 4))
    #expect(text.span(at: 1, by: .character) == span(1, 1))
}

@Test func shiftMovesAnEnd() {
    let selection = span(5, 15)
    #expect(selection.extended(to: 2) == span(2, 15))
    #expect(selection.extended(to: 5) == span(5, 5))
    #expect(selection.extended(to: 7) == span(5, 7))
    #expect(selection.extended(to: 13) == span(5, 13))
    #expect(selection.extended(to: 20) == span(5, 20))
    #expect(span(3, 3).extended(to: 10) == span(3, 10))
}

@Test func handlesKeepACharacterSelected() {
    let selection = span(5, 10)
    #expect(selection.moving(end: true, to: 14, least: 1, length: 20) == span(5, 14))
    #expect(selection.moving(end: true, to: 2, least: 1, length: 20) == span(5, 6))
    #expect(selection.moving(end: true, to: 2, least: 2, length: 20) == span(5, 7))
    #expect(selection.moving(end: false, to: 1, least: 1, length: 20) == span(1, 10))
    #expect(selection.moving(end: false, to: 18, least: 1, length: 20) == span(9, 10))
}

@Test func tapsCountInASeries() {
    var series = TapSeries()
    #expect(series.count == 0)
    #expect(series.land(time: 1, x: 10, y: 10) == 1)
    series.lift(time: 1.2)
    #expect(series.land(time: 1.5, x: 12, y: 10) == 2)
    series.lift(time: 1.55)
    #expect(series.land(time: 1.6, x: 12, y: 10) == 3)
    #expect(series.land(time: 2.5, x: 12, y: 10) == 1)
    #expect(series.land(time: 2.6, x: 100, y: 10) == 1)
    series.end()
    #expect(series.count == 0)
    #expect(series.land(time: 2.7, x: 100, y: 10) == 1)
}
