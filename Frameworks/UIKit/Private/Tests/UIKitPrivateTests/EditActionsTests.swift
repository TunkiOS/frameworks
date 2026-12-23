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
