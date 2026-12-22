import Testing
@testable import UIKitPrivate

@Test func editingStartsAtTheEnd() {
    let state = TextEditingState("abc")
    #expect(state.selection == TextSpan(location: 3, length: 0))
    #expect(state.hasText)
    #expect(!TextEditingState().hasText)
}

@Test func insertReplacesTheSelection() {
    var state = TextEditingState("hello world")
    state.select(TextSpan(location: 6, length: 5))
    let change = state.insert("there")
    #expect(state.text == "hello there")
    #expect(change.replaced == TextSpan(location: 6, length: 5))
    #expect(state.selection == TextSpan(location: 11, length: 0))
}

@Test func deleteBackwardTakesAComposedCharacter() {
    var state = TextEditingState("a\u{1F600}")
    state.deleteBackward()
    #expect(state.text == "a")
    state.deleteBackward()
    #expect(state.text == "")
    #expect(state.deleteBackward() == nil)
}

@Test func deleteBackwardTakesTheSelection() {
    var state = TextEditingState("abcdef")
    state.select(TextSpan(location: 1, length: 3))
    state.deleteBackward()
    #expect(state.text == "aef")
    #expect(state.selection == TextSpan(location: 1, length: 0))
}

@Test func replaceKeepsTheSelectionInPlace() {
    var state = TextEditingState("abcdef")
    state.select(TextSpan(location: 4, length: 1))
    state.replace(TextSpan(location: 0, length: 2), with: "xyz")
    #expect(state.text == "xyzcdef")
    #expect(state.selection == TextSpan(location: 5, length: 1))
    state.replace(TextSpan(location: 4, length: 2), with: "")
    #expect(state.selection == TextSpan(location: 4, length: 0))
}

@Test func markedTextIsComposedThenKept() {
    var state = TextEditingState("ab")
    state.setMarkedText("k", selectedRange: TextSpan(location: 1, length: 0))
    #expect(state.text == "abk")
    #expect(state.marked == TextSpan(location: 2, length: 1))
    state.setMarkedText("ka", selectedRange: TextSpan(location: 2, length: 0))
    #expect(state.text == "abka")
    #expect(state.selection == TextSpan(location: 4, length: 0))
    state.insert("か")
    #expect(state.text == "abか")
    #expect(state.marked == nil)
    state.setMarkedText("x", selectedRange: TextSpan(location: 0, length: 1))
    #expect(state.selection == TextSpan(location: 3, length: 1))
    state.unmarkText()
    #expect(state.marked == nil)
    #expect(state.selection == TextSpan(location: 4, length: 0))
    state.setMarkedText("y", selectedRange: TextSpan(location: 1, length: 0))
    state.setMarkedText("", selectedRange: TextSpan(location: 0, length: 0))
    #expect(state.text == "abかx")
    #expect(state.marked == nil)
}

@Test func positionsStayInTheText() {
    let state = TextEditingState("abc")
    #expect(state.position(1, offsetBy: 2) == 3)
    #expect(state.position(1, offsetBy: 3) == nil)
    #expect(state.position(1, offsetBy: -2) == nil)
    #expect(state.characterSpan(extending: 3, forward: true) == nil)
    #expect(state.characterSpan(extending: 3, forward: false) == TextSpan(location: 2, length: 1))
    #expect(state.clamp(TextSpan(location: 2, length: 9)) == TextSpan(location: 2, length: 1))
    #expect(state.text(in: TextSpan(location: 1, length: 5)) == "bc")
    #expect(TextSpan(from: 5, to: 2) == TextSpan(location: 2, length: 3))
}
