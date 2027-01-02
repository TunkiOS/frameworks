import Foundation
import UIKit

// What fingers and a pointer do to text fields, text views and the custom text of a text interaction. The expectations
// for a pointer were recorded from the system's UIKit on Mac Catalyst 27.0, by sending mouse events to a field and a
// text view inside a program; those for fingers follow Apple's description of text gestures.

/// A touch of a pointer.
final class PointerTouch: UITouch {
    override var type: UITouch.TouchType { .indirectPointer }
}

/// An event with modifier keys and a button.
final class PointerEvent: UIEvent {
    var given: Set<UITouch> = []
    var when: TimeInterval = 0
    var keys: UIKeyModifierFlags = []
    var button: UIEvent.ButtonMask = .primary
    override var type: UIEvent.EventType { .touches }
    override var allTouches: Set<UITouch>? { given }
    override var timestamp: TimeInterval { when }
    override var modifierFlags: UIKeyModifierFlags { keys }
    override var buttonMask: UIEvent.ButtonMask { button }
}

/// A mouse on a window. Each press is well after the last unless it goes on with its series.
final class Mouse {
    let window: UIWindow
    var time: TimeInterval = 100
    var touch = PointerTouch()
    init(_ window: UIWindow) { self.window = window }

    private func send(_ phase: UITouch.Phase, _ point: CGPoint, _ keys: UIKeyModifierFlags, _ button: UIEvent.ButtonMask) {
        time += 0.02
        touch._compatUpdate(with: phase, windowLocation: point, timestamp: time)
        let event = PointerEvent()
        event.given = [touch]
        event.when = time
        event.keys = keys
        event.button = button
        window.sendEvent(event)
    }

    func down(_ point: CGPoint, again: Bool = false, keys: UIKeyModifierFlags = [], button: UIEvent.ButtonMask = .primary) {
        if !again { time += 2 }
        touch = PointerTouch()
        send(.began, point, keys, button)
    }
    func drag(_ point: CGPoint) { send(.moved, point, [], .primary) }
    func up(_ point: CGPoint) { send(.ended, point, [], []) }
    func click(_ point: CGPoint, count: Int = 1, keys: UIKeyModifierFlags = []) {
        for index in 0..<count {
            down(point, again: index > 0, keys: keys)
            up(point)
        }
    }
}

/// A finger's tap, a number of times in a row.
func fingerTap(_ window: UIWindow, _ point: CGPoint, at time: TimeInterval, count: Int = 1) {
    for index in 0..<count {
        let start = time + Double(index) * 0.15
        Finger(window, point.x, point.y, at: start).up(at: start + 0.05)
    }
}

/// The place in the window of an edge between characters.
func edge(_ input: UIView & UITextInput, _ offset: Int, dx: CGFloat = 0.2) -> CGPoint {
    let caret = input.caretRect(for: input.position(from: input.beginningOfDocument, offset: offset)!)
    return input.convert(CGPoint(x: caret.minX + dx, y: caret.midY), to: nil)
}

func picked(_ input: UITextInput) -> String {
    guard let range = input.selectedTextRange else { return "nil" }
    return "\(input.offset(from: input.beginningOfDocument, to: range.start))-\(input.offset(from: input.beginningOfDocument, to: range.end))"
}

private final class PointedDelegate: NSObject, UITextFieldDelegate, UITextViewDelegate {
    var log: [String] = []
    var begins = true
    var clears = true
    var menu: UIMenu?
    func take() -> [String] { defer { log = [] }; return log }
    func textFieldShouldBeginEditing(_ field: UITextField) -> Bool { log.append("shouldBegin"); return begins }
    func textFieldDidBeginEditing(_ field: UITextField) { log.append("didBegin") }
    func textFieldDidChangeSelection(_ field: UITextField) { log.append("selection \(picked(field))") }
    func textFieldShouldClear(_ field: UITextField) -> Bool { log.append("shouldClear"); return clears }
    func textField(_ field: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        log.append("change \(range.location),\(range.length) '\(string)'")
        return true
    }
    func textField(_ field: UITextField, editMenuForCharactersIn range: NSRange, suggestedActions: [UIMenuElement]) -> UIMenu? {
        log.append("menu \(range.location),\(range.length) \(suggestedActions.map(\.title))")
        return menu
    }
    func textField(_ field: UITextField, willPresentEditMenuWith animator: any UIEditMenuInteractionAnimating) { log.append("show") }
    func textField(_ field: UITextField, willDismissEditMenuWith animator: any UIEditMenuInteractionAnimating) { log.append("hide") }
    func textView(_ view: UITextView, editMenuForTextIn range: NSRange, suggestedActions: [UIMenuElement]) -> UIMenu? {
        log.append("menu \(range.location),\(range.length)")
        return menu
    }
}

private final class FieldEvents: NSObject {
    var log: [String] = []
    @objc func down() { log.append("down") }
    @objc func up() { log.append("up") }
    @objc func cancel() { log.append("cancel") }
    @objc func changed() { log.append("changed") }
    func watch(_ field: UITextField) {
        field.addTarget(self, action: #selector(down), for: .touchDown)
        field.addTarget(self, action: #selector(up), for: .touchUpInside)
        field.addTarget(self, action: #selector(cancel), for: .touchCancel)
        field.addTarget(self, action: #selector(changed), for: .editingChanged)
    }
    func take() -> [String] { defer { log = [] }; return log }
}

private func fieldInWindow(_ text: String) -> (UIWindow, UITextField) {
    let (window, view) = makeWindow()
    let field = UITextField(frame: CGRect(x: 10, y: 20, width: 280, height: 40))
    field.font = UIFont(name: "Menlo", size: 12)
    field.text = text
    view.addSubview(field)
    window.layoutIfNeeded()
    return (window, field)
}

private func runPointerInFieldTests() {
    let (window, field) = fieldInWindow("Hello brave. (new) world's 3.14 a-b")
    let mouse = Mouse(window), delegate = PointedDelegate(), events = FieldEvents()
    field.delegate = delegate
    events.watch(field)
    check(field.gestureRecognizers?.isEmpty ?? true, "QUIRK: a field that is not being edited has no recognizers")
    mouse.down(edge(field, 8))
    check(!field.isEditing && delegate.take().isEmpty, "a click in a field begins nothing while the button is down")
    mouse.up(edge(field, 8))
    check(field.isEditing && picked(field) == "8-8", "and editing as it comes up, with the insertion point there: \(picked(field))")
    check(events.take() == ["down", "cancel"], "QUIRK: the field's targets hear of a cancelled touch")
    check(delegate.take() == ["shouldBegin", "didBegin", "selection 8-8"], "the delegate hears of editing, then of the selection")
    check(field.gestureRecognizers?.count == 1, "QUIRK: a field being edited has recognizers")

    mouse.down(edge(field, 3))
    check(picked(field) == "3-3", "QUIRK: in a field being edited the insertion point goes to the click as the button goes down")
    mouse.up(edge(field, 3))
    mouse.click(edge(field, 8), count: 2)
    check(picked(field) == "6-11", "a double click selects the word: \(picked(field))")
    mouse.click(edge(field, 12), count: 2)
    check(picked(field) == "6-12", "QUIRK: after punctuation it goes back to the start of the word before: \(picked(field))")
    mouse.click(edge(field, 8), count: 3)
    check(picked(field) == "0-35", "a triple click selects all of a field: \(picked(field))")

    mouse.down(edge(field, 8))
    var seen: [String] = []
    for offset in [6, 2, 12] { mouse.drag(edge(field, offset)); seen.append(picked(field)) }
    mouse.up(edge(field, 12))
    check(seen == ["6-8", "2-8", "8-12"], "a drag selects from where it began: \(seen)")
    check(events.take().last == "cancel", "and takes the touch from the control")
    mouse.click(edge(field, 8))
    mouse.down(edge(field, 8), again: true)
    seen = [picked(field)]
    for offset in [2, 8, 15, 20] { mouse.drag(edge(field, offset)); seen.append(picked(field)) }
    mouse.up(edge(field, 20))
    check(seen == ["6-11", "0-11", "6-11", "6-17", "6-26"], "QUIRK: after a double click it goes on by words: \(seen)")

    func select(_ from: Int, _ to: Int) {
        let start = field.beginningOfDocument
        field.selectedTextRange = field.textRange(from: field.position(from: start, offset: from)!, to: field.position(from: start, offset: to)!)
    }
    let shifted: [(Int, String)] = [(2, "2-15"), (5, "5-5"), (7, "5-7"), (13, "5-13"), (20, "5-20")]
    for (offset, expected) in shifted {
        select(5, 15)
        mouse.click(edge(field, offset), keys: .shift)
        check(picked(field) == expected, "QUIRK: Shift and a click at \(offset) make 5-15 \(expected): \(picked(field))")
    }
    select(3, 3)
    mouse.click(edge(field, 10), keys: .shift)
    check(picked(field) == "3-10", "Shift and a click select from the insertion point")

    let before = field.text
    select(1, 1)
    field.text = before
    check(picked(field) == "1-1", "setting the text it has moves nothing")
    field.text = "some other text"
    check(picked(field) == "15-15", "QUIRK: another text puts the insertion point at its end: \(picked(field))")
    field.text = before

    _ = field.resignFirstResponder()
    check(field.gestureRecognizers?.isEmpty ?? true, "the recognizers go when editing ends")
    _ = delegate.take()
    delegate.begins = false
    mouse.click(edge(field, 4))
    check(!field.isEditing && picked(field) == "4-4" && delegate.take() == ["shouldBegin", "selection 4-4"],
          "QUIRK: a refused field still moves its insertion point")
    field.isEnabled = false
    mouse.click(edge(field, 9))
    check(picked(field) == "4-4" && delegate.take().isEmpty, "a disabled field takes no clicks")

    let (other, secure) = fieldInWindow("abc def ghi")
    secure.isSecureTextEntry = true
    _ = secure.becomeFirstResponder()
    Mouse(other).click(edge(secure, 5), count: 2)
    check(picked(secure) == "0-11", "QUIRK: a double click in a secure field selects all of it: \(picked(secure))")
    let third = secure.caretRect(for: secure.position(from: secure.beginningOfDocument, offset: 3)!).minX
    secure.text = "WWW"
    check(secure.caretRect(for: secure.endOfDocument).minX == third,
          "QUIRK: a secure field's edges lie between its discs, whatever the letters: \(secure.caretRect(for: secure.endOfDocument).minX) and \(third)")
}

private func runClearButtonTests() {
    let (window, field) = fieldInWindow("abc")
    let mouse = Mouse(window), delegate = PointedDelegate(), events = FieldEvents()
    field.delegate = delegate
    events.watch(field)
    field.clearButtonMode = .always
    window.layoutIfNeeded()
    let rect = field.clearButtonRect(forBounds: field.bounds)
    let center = field.convert(CGPoint(x: rect.midX, y: rect.midY), to: nil)
    check(field.subviews.contains { $0.frame == rect }, "the clear button is in its place")
    var notes = 0
    let observer = NotificationCenter.default.addObserver(forName: UITextField.textDidChangeNotification, object: field, queue: nil) { _ in notes += 1 }
    defer { NotificationCenter.default.removeObserver(observer) }
    delegate.clears = false
    mouse.click(center)
    check(field.text == "abc" && delegate.take() == ["shouldClear"] && !field.isEditing, "the delegate can keep the text")
    delegate.clears = true
    mouse.click(center)
    check(field.text == "" && field.isEditing && events.take() == ["changed"] && notes == 1, "a press empties the field and begins editing")
    check(delegate.take() == ["shouldClear", "selection 0-0", "shouldBegin", "didBegin"], "QUIRK: the text goes before editing begins, and no change is asked for")
    window.layoutIfNeeded()
    check(!field.subviews.contains { $0.frame == rect }, "an empty field has no clear button")

    _ = field.resignFirstResponder()
    field.clearsOnBeginEditing = true
    field.text = "xyz"
    delegate.clears = false
    _ = delegate.take()
    _ = field.becomeFirstResponder()
    check(field.text == "xyz" && delegate.take() == ["shouldBegin", "shouldClear", "didBegin"], "QUIRK: a field that clears on beginning asks whether to clear")
}

private func runFingerInFieldTests() {
    let (window, field) = fieldInWindow("Hello brave world")
    let delegate = PointedDelegate()
    field.delegate = delegate
    var menu: UIMenu? { field.interactions.compactMap { $0 as? UIEditMenuInteraction }.first?._compatVisibleMenu }
    fingerTap(window, edge(field, 8), at: 10)
    check(field.isEditing && picked(field) == "8-8" && menu == nil, "a tap begins editing with the insertion point at the nearest edge")
    fingerTap(window, edge(field, 3), at: 20)
    check(picked(field) == "3-3" && menu == nil, "another tap moves it")
    _ = delegate.take()
    fingerTap(window, edge(field, 3), at: 30)
    check(menu != nil && delegate.take().contains { $0.hasPrefix("menu 3,0") && $0.contains("Select All") }, "a tap on the insertion point shows the edit menu")
    fingerTap(window, edge(field, 3), at: 40)
    check(menu == nil && delegate.take() == ["hide"], "and the next one hides it")
    fingerTap(window, edge(field, 8), at: 50, count: 2)
    check(picked(field) == "6-11" && menu != nil, "a double tap selects the word and shows the menu")
    check(delegate.take().contains { $0.hasPrefix("menu 6,5") && $0.contains("Copy") }, "with the actions for a selection")
    field.insertText("bold")
    check(menu == nil && field.text == "Hello bold world", "typing hides the menu")
    fingerTap(window, edge(field, 8), at: 60, count: 3)
    check(picked(field) == "0-16", "a triple tap selects the paragraph")
    delegate.menu = UIMenu(title: "Mine", children: [])
    fingerTap(window, edge(field, 8), at: 70)
    check(menu == nil && picked(field) == "0-16", "a tap inside the selection hides the menu")
    fingerTap(window, edge(field, 8), at: 80)
    check(menu?.title == "Mine" && picked(field) == "0-16", "and the next one shows it, the delegate's now")

    // A held finger carries the insertion point.
    let held = Finger(window, edge(field, 2).x, edge(field, 2).y, at: 90)
    UIApplication.shared._compatAdvanceTime(to: 90.6)
    check(picked(field) == "2-2", "a hold puts the insertion point under the finger")
    held.move(edge(field, 12).x, edge(field, 12).y, at: 90.8)
    check(picked(field) == "12-12" && menu == nil, "and takes it along")
    held.up(at: 91)
    check(menu?.title == "Mine", "the menu shows when the finger lifts")

    // An end of the selection is dragged.
    let start = field.beginningOfDocument
    field.selectedTextRange = field.textRange(from: field.position(from: start, offset: 5)!, to: field.position(from: start, offset: 10)!)
    let grab = Finger(window, edge(field, 10).x, edge(field, 10).y, at: 100)
    grab.move(edge(field, 14).x, edge(field, 14).y, at: 100.1)
    check(picked(field) == "5-14", "a finger drags the end of the selection: \(picked(field))")
    grab.move(edge(field, 1).x, edge(field, 1).y, at: 100.2)
    check(picked(field) == "5-6", "and leaves a character selected: \(picked(field))")
    grab.up(at: 100.3)
}

/// A secondary click asks for the menu, which follows Apple's description of context menus: the system's own menu keeps a
/// program from going on, so that it was not recorded.
private func runSecondaryClickTests() {
    let (window, field) = fieldInWindow("Hello brave world")
    let mouse = Mouse(window), delegate = PointedDelegate()
    field.delegate = delegate
    var interaction: UIEditMenuInteraction? { field.interactions.compactMap { $0 as? UIEditMenuInteraction }.first }
    func click(_ offset: Int) -> CGPoint {
        let point = edge(field, offset)
        mouse.down(point, button: .secondary)
        mouse.up(point)
        return field.convert(point, from: nil)
    }
    func isShown(at point: CGPoint) -> Bool {
        guard interaction?._compatVisibleMenu != nil, let place = interaction?.location(in: field) else { return false }
        return hypot(place.x - point.x, place.y - point.y) < 0.01
    }
    var point = click(8)
    check(field.isEditing && picked(field) == "6-11" && isShown(at: point), "a secondary click in a field that is not edited begins editing, selects the word and shows the menu there: \(picked(field))")
    check(delegate.take().contains { $0.hasPrefix("menu 6,5") && $0.contains("Copy") }, "with the actions for the word")
    point = click(9)
    check(picked(field) == "6-11" && isShown(at: point), "one inside the selection keeps it: \(picked(field))")
    point = click(2)
    check(picked(field) == "0-5" && isShown(at: point), "one outside of it selects the word there: \(picked(field))")
    let start = field.beginningOfDocument
    field.selectedTextRange = field.textRange(from: field.position(from: start, offset: 2)!, to: field.position(from: start, offset: 8)!)
    point = click(7)
    check(picked(field) == "2-8" && isShown(at: point), "whatever is selected: \(picked(field))")
    mouse.click(edge(field, 13))
    check(picked(field) == "13-13" && interaction?._compatVisibleMenu == nil, "a click ends the menu")
}

private func runPointingInTextViewTests() {
    let (window, host) = makeWindow()
    let view = UITextView(frame: CGRect(x: 0, y: 0, width: 280, height: 120))
    view.font = UIFont(name: "Menlo", size: 12)
    view.text = "one two\nthree four\n" + String(repeating: "line\n", count: 40)
    host.addSubview(view)
    window.layoutIfNeeded()
    let mouse = Mouse(window)
    mouse.click(edge(view, 5))
    check(view.isFirstResponder && picked(view) == "5-5", "a click begins editing a text view")
    mouse.click(edge(view, 10), count: 2)
    check(picked(view) == "8-13", "a double click selects the word")
    mouse.click(edge(view, 10), count: 3)
    check(picked(view) == "8-19", "a triple click selects the paragraph with its break")
    mouse.down(edge(view, 2))
    mouse.drag(edge(view, 12))
    mouse.drag(edge(view, 14))
    check(picked(view) == "2-14" && view.contentOffset == .zero, "a pointer's drag selects over lines and does not scroll: \(picked(view))")
    mouse.up(edge(view, 14))

    let finger = Finger(window, 100, 100, at: 500)
    finger.move(100, 85, at: 500.02)
    finger.move(100, 60, at: 500.04)
    check(view.contentOffset.y > 0 && picked(view) == "2-14", "a finger's drag scrolls and selects nothing")
    finger.up(at: 500.3)

    view.setContentOffset(.zero, animated: false)
    view.isEditable = false
    _ = view.resignFirstResponder()
    mouse.click(edge(view, 4))
    check(view.isFirstResponder && picked(view) == "4-4", "QUIRK: a click makes a read-only text view first responder")
    let held = Finger(window, edge(view, 10).x, edge(view, 10).y, at: 600)
    UIApplication.shared._compatAdvanceTime(to: 600.6)
    check(picked(view) == "8-13", "a hold in a read-only view selects the word")
    held.move(edge(view, 16).x, edge(view, 16).y, at: 600.8)
    check(picked(view) == "8-18", "and goes on by words: \(picked(view))")
    held.up(at: 601)
    _ = view.resignFirstResponder()
    view.isSelectable = false
    mouse.click(edge(view, 2))
    check(!view.isFirstResponder && picked(view) == "8-18", "a view that is neither edited nor selected takes no clicks")

    // Other recognizers still see a tap.
    let sink = Sink()
    view.isSelectable = true
    view.addGestureRecognizer(UITapGestureRecognizer(target: sink, action: #selector(Sink.fired(_:))))
    fingerTap(window, edge(view, 2), at: 700)
    check(sink.log == ["ended"] && picked(view) == "2-2", "a tap reaches a program's own recognizer as well")
}


private final class InteractionLog: NSObject, UITextInteractionDelegate {
    var log: [String] = []
    var allows = true
    func interactionShouldBegin(_ interaction: UITextInteraction, at point: CGPoint) -> Bool { log.append("should"); return allows }
    func interactionWillBegin(_ interaction: UITextInteraction) { log.append("will") }
    func interactionDidEnd(_ interaction: UITextInteraction) { log.append("did") }
}

private func runTextInteractionGestureTests() {
    let (window, host) = makeWindow()
    // The text is edited in a field behind; the interaction is on a view in front.
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: 280, height: 40))
    field.font = UIFont(name: "Menlo", size: 12)
    field.text = "Hello brave world"
    host.addSubview(field)
    let front = UIView(frame: field.frame)
    host.addSubview(front)
    let interaction = UITextInteraction(for: .editable), log = InteractionLog()
    interaction.delegate = log
    interaction.textInput = field
    front.addInteraction(interaction)
    let mouse = Mouse(window)
    mouse.click(edge(field, 8))
    check(field.isFirstResponder && picked(field) == "8-8" && log.log == ["should", "will", "did"], "an interaction selects in its text input: \(log.log)")
    mouse.click(edge(field, 8), count: 2)
    check(picked(field) == "6-11", "by words too")
    log.log = []
    log.allows = false
    mouse.click(edge(field, 3))
    check(picked(field) == "6-11" && log.log == ["should"], "its delegate can refuse")
    log.allows = true
    front.removeInteraction(interaction)
    mouse.click(edge(field, 3))
    check(picked(field) == "6-11" && front.gestureRecognizers?.isEmpty ?? true, "an interaction that is taken away takes its gestures along")
}

private func runSelectionViewTests() {
    let (window, field) = fieldInWindow("Hello brave world")
    check(field.subviews.isEmpty, "no selection views at first")
    _ = field.becomeFirstResponder()
    let display = field.interactions.compactMap { $0 as? UITextSelectionDisplayInteraction }.first
    check(display != nil && display?.cursorView.isHidden == false && display?.cursorView.frame == field.caretRect(for: field.selectedTextRange!.start),
          "a field being edited shows its insertion point")
    Mouse(window).click(edge(field, 8), count: 2)
    check(display?.cursorView.isHidden == true && display?.highlightView.selectionRects.count == 1 && display?.handleViews.isEmpty == true,
          "a pointer's selection is highlighted, without handles")
    fingerTap(window, edge(field, 13), at: 900, count: 2)
    check(display?.handleViews.count == 2 && display?.handleViews.first?.isHidden == false, "a finger's has two")
    _ = field.resignFirstResponder()
    check(field.interactions.contains { $0 is UITextSelectionDisplayInteraction } == false && field.subviews.isEmpty, "they go when editing ends")
}

/// What secure entry does to the other traits, and to the first thing typed; recorded by reading fields, text views and
/// search bars of the system's on Mac Catalyst 27.0.
func runSecureEntryTraitTests() {
    func traits(_ object: UITextInputTraits) -> [Int] {
        [object.autocapitalizationType!.rawValue, object.autocorrectionType!.rawValue, object.spellCheckingType!.rawValue,
         object.smartQuotesType!.rawValue, object.smartDashesType!.rawValue, object.smartInsertDeleteType!.rawValue]
    }
    let field = UITextField()
    field.autocapitalizationType = .words
    field.spellCheckingType = .yes
    field.smartQuotesType = .yes
    field.keyboardType = .emailAddress
    field.returnKeyType = .go
    field.textContentType = .username
    field.isSecureTextEntry = false
    check(traits(field) == [1, 0, 2, 2, 0, 0], "turning secure entry off where it is off changes nothing")
    field.isSecureTextEntry = true
    check(traits(field) == [0, 1, 1, 1, 1, 1], "QUIRK: secure text is not capitalized, corrected, checked or rewritten: \(traits(field))")
    check(field.keyboardType == .emailAddress && field.returnKeyType == .go && field.textContentType == .username, "its keyboard, Return key and content type stay")
    field.autocapitalizationType = .allCharacters
    field.isSecureTextEntry = true
    check(field.autocapitalizationType == .allCharacters, "QUIRK: a trait set afterwards stays")
    field.isSecureTextEntry = false
    check(traits(field) == [3, 1, 1, 1, 1, 1], "QUIRK: and turning secure entry off brings nothing back")
    let view = UITextView(), bar = UISearchBar()
    view.isSecureTextEntry = true
    bar.isSecureTextEntry = true
    check(traits(view) == [0, 1, 1, 1, 1, 1] && traits(bar) == [0, 1, 1, 1, 1, 1] && traits(bar.searchTextField) == [0, 1, 1, 1, 1, 1], "text views and search bars do the same")
    let archive: [String: Any] = ["UISecureTextEntry": true, "UIAutocapitalizationType": 1, "UIAutocorrectionType": 2, "UISpellCheckingType": 2, "UITextSmartQuotesType": 2]
    check(UITextField(coder: ArchiveTable(archive)).map(traits) == [0, 1, 1, 1, 1, 1] && UISearchBar(coder: ArchiveTable(archive)).map(traits) == [0, 1, 1, 1, 1, 1],
          "QUIRK: an archive of a secure text gives none of those traits, even if it has them")

    let (window, typed) = fieldInWindow("")
    typed.isSecureTextEntry = true
    func edit(_ change: () -> Void) -> String {
        _ = typed.resignFirstResponder()
        typed.text = "abc"
        _ = typed.becomeFirstResponder()
        change()
        return typed.text ?? ""
    }
    func caret(_ offset: Int) { let at = typed.position(from: typed.beginningOfDocument, offset: offset)!; typed.selectedTextRange = typed.textRange(from: at, to: at) }
    check(edit { typed.insertText("y") } == "y", "QUIRK: the first thing typed into a secure field replaces its text")
    check(edit { caret(0); typed.insertText("y") } == "y", "wherever the insertion point is")
    check(edit { typed.insertText("1"); typed.insertText("2") } == "12", "the next is added")
    check(edit { typed.deleteBackward() } == "", "deleting empties it")
    check(edit { typed.setMarkedText("m", selectedRange: NSRange(location: 1, length: 0)) } == "m", "marked text replaces it too")
    check(edit { typed.replace(typed.textRange(from: typed.endOfDocument, to: typed.endOfDocument)!, withText: "z") } == "abcz", "a replaced range does not")
    window.isHidden = true
}

/// Object replacement characters, which a field drops and a text view keeps; recorded on Mac Catalyst 27.0.
func runReplacementCharacterTests() {
    let field = UITextField()
    field.text = "a\u{FFFC}b"
    check(field.text == "ab", "QUIRK: a field drops object replacement characters from its text")
    let attributed = NSMutableAttributedString(string: "x")
    attributed.append(NSAttributedString(attachment: NSTextAttachment()))
    attributed.append(NSAttributedString(string: "y"))
    field.attributedText = attributed
    check(field.text == "xy" && field.attributedText?.length == 2, "and attachments from its attributed text")
    field.selectedTextRange = field.textRange(from: field.endOfDocument, to: field.endOfDocument)
    field.insertText("\u{FFFC}z\u{FFFC}")
    check(field.text == "xyz", "from typed text")
    field.replace(field.textRange(from: field.beginningOfDocument, to: field.position(from: field.beginningOfDocument, offset: 1)!)!, withText: "\u{FFFC}w")
    check(field.text == "wyz", "from a replaced range")
    field.setMarkedText("m\u{FFFC}", selectedRange: NSRange(location: 1, length: 0))
    check(field.text?.contains("\u{FFFC}") == false && field.text?.contains("m") == true, "and from marked text")
    field.placeholder = "p\u{FFFC}"
    check(field.placeholder == "p\u{FFFC}", "the placeholder keeps them")
    let view = UITextView()
    view.text = "a\u{FFFC}b"
    check(view.text == "a\u{FFFC}b", "and so does a text view")
}

func runTextPointingTests() {
    runPointerInFieldTests()
    runClearButtonTests()
    runFingerInFieldTests()
    runSecondaryClickTests()
    runPointingInTextViewTests()
    runTextInteractionGestureTests()
    runSelectionViewTests()
    runSecureEntryTraitTests()
    runReplacementCharacterTests()
}
