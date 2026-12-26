import Testing
@testable import UIKitPrivate

// What the system's text fields and views answer to canPerformAction:withSender:
// while they are not the first responder was recorded on Mac Catalyst 27.0;
// the rules for an active text follow the documentation of the standard edit
// actions.

@Test func inactiveTextOnlyCopies() {
    let none = TextEditState(selection: TextSpan(location: 0, length: 0), length: 11, editable: true, active: false)
    #expect(none.allowedActions.isEmpty)
    let some = TextEditState(selection: TextSpan(location: 0, length: 5), length: 11, editable: true, active: false)
    #expect(some.allowedActions == [.copy])
    var secure = some
    secure.secure = true
    #expect(secure.allowedActions.isEmpty)
}

@Test func activeTextActions() {
    let caret = TextEditState(selection: TextSpan(location: 2, length: 0), length: 11, editable: true, active: true, pasteboardHasText: true)
    #expect(caret.allowedActions == [.paste, .select, .selectAll])
    let part = TextEditState(selection: TextSpan(location: 0, length: 5), length: 11, editable: true, active: true)
    #expect(part.allowedActions == [.cut, .copy, .delete, .selectAll])
    let all = TextEditState(selection: TextSpan(location: 0, length: 11), length: 11, editable: true, active: true)
    #expect(all.allowedActions == [.cut, .copy, .delete])
    let readOnly = TextEditState(selection: TextSpan(location: 0, length: 5), length: 11, editable: false, active: true, pasteboardHasText: true)
    #expect(readOnly.allowedActions == [.copy, .selectAll])
    let empty = TextEditState(selection: TextSpan(location: 0, length: 0), length: 0, editable: true, active: true)
    #expect(empty.allowedActions.isEmpty)
}

@Test func editActionNames() {
    #expect(TextEditAction(selectorName: "selectAll:") == .selectAll)
    #expect(TextEditAction(selectorName: "copy") == nil)
    #expect(TextEditAction.selectAll.title == "Select All")
    #expect(TextEditAction.cut.selectorName == "cut:")
}

@Test func selectPicksTheWord() {
    // Observed: select at offset 2 of "hello world" in a text view selects {0, 5}.
    let text = TextBoundaries("hello world")
    #expect(text.selectionSpan(at: 2) == TextSpan(location: 0, length: 5))
    #expect(text.selectionSpan(at: 5) == TextSpan(location: 0, length: 5))
    #expect(text.selectionSpan(at: 6) == TextSpan(location: 6, length: 5))
    #expect(TextBoundaries("  ").selectionSpan(at: 1) == nil)
    #expect(singleLinePaste("a\nb\r\nc") == "a b c")
}

@Test func selectBetweenWords() {
    // Each expectation was what select: picks at that position of a text view on Mac Catalyst 27.0.
    func picks(_ text: String, _ expected: [Int: (Int, Int)]) {
        let boundaries = TextBoundaries(text)
        for (position, span) in expected { #expect(boundaries.selectionSpan(at: position) == TextSpan(from: span.0, to: span.1), "\(text) at \(position)") }
    }
    picks("Hello brave. (new) world's 3.14 a-b",
          [5: (0, 5), 6: (6, 11), 11: (6, 11), 12: (6, 12), 13: (6, 13), 14: (14, 17), 18: (14, 18), 24: (19, 26), 28: (27, 31), 32: (32, 33)])
    picks("  ab, cd", [0: (0, 2), 1: (1, 2), 4: (2, 4), 5: (2, 5), 6: (6, 8)])
    picks("...", [0: (0, 3), 2: (0, 3), 3: (0, 3)])
    #expect(TextBoundaries("  ").selectionSpan(at: 2) == TextSpan(location: 0, length: 2))
    picks("a  b", [1: (0, 1), 2: (0, 2), 3: (3, 4)])
    picks("x_y z", [1: (0, 1), 2: (2, 3)])
}

@Test func paragraphsAreWholeWithTheirBreak() {
    let text = TextBoundaries("one two\nthree\n\nlast")
    #expect(text.paragraphSpan(at: 3) == TextSpan(location: 0, length: 8))
    #expect(text.paragraphSpan(at: 8) == TextSpan(location: 8, length: 6))
    #expect(text.paragraphSpan(at: 14) == TextSpan(location: 14, length: 1))
    #expect(text.paragraphSpan(at: 19) == TextSpan(location: 15, length: 4))
    #expect(TextBoundaries("a\n").paragraphSpan(at: 2) == TextSpan(location: 2, length: 0))
    #expect(TextBoundaries("").paragraphSpan(at: 0) == TextSpan(location: 0, length: 0))
}
