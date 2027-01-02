import Foundation
import UIKit

// Presses, press recognizers, key commands and what keys do by default. The expected values were recorded by
// sending key events to a program on Mac Catalyst 27.0, except where a check says otherwise.

/// Sends the presses of a key to the application, as whatever has a keyboard does.
@MainActor
final class Key {
    let press: UIPress
    init(_ usage: UIKeyboardHIDUsage, _ characters: String, plain: String? = nil, _ modifiers: UIKeyModifierFlags = [], at time: TimeInterval) {
        let key = UIKey(compatKeyCode: usage, characters: characters, charactersIgnoringModifiers: plain ?? characters, modifierFlags: modifiers)
        press = UIPress._compatPress(with: key, timestamp: time)
        UIApplication.shared.sendEvent(UIPressesEvent._compatEvent(withPresses: [press], timestamp: time))
    }
    func send(_ phase: UIPressPhase, at time: TimeInterval) {
        press._compatSetPhase(phase, timestamp: time)
        UIApplication.shared.sendEvent(UIPressesEvent._compatEvent(withPresses: [press], timestamp: time))
    }
    func up(at time: TimeInterval) { send(.ended, at: time) }

    static func tap(_ usage: UIKeyboardHIDUsage, _ characters: String, plain: String? = nil, _ modifiers: UIKeyModifierFlags = [], at time: TimeInterval) {
        Key(usage, characters, plain: plain, modifiers, at: time).up(at: time + 0.05)
    }
    static func arrow(_ usage: UIKeyboardHIDUsage, _ modifiers: UIKeyModifierFlags = [], at time: TimeInterval) {
        let names: [UIKeyboardHIDUsage: String] = [.keyboardUpArrow: UIKeyCommand.inputUpArrow, .keyboardDownArrow: UIKeyCommand.inputDownArrow,
                                                   .keyboardLeftArrow: UIKeyCommand.inputLeftArrow, .keyboardRightArrow: UIKeyCommand.inputRightArrow]
        tap(usage, "", plain: names[usage], modifiers.union(.numericPad), at: time)
    }
}

/// Types characters on the keyboard into what has it, `<` being the key that deletes.
func typeKeys(_ text: String) {
    MainActor.assumeIsolated {
        for character in text {
            typingTime += 0.1
            switch character {
            case "\n": Key.tap(.keyboardReturnOrEnter, "\r", at: typingTime)
            case "<": Key.tap(.keyboardDeleteOrBackspace, "\u{7F}", plain: "\u{8}", at: typingTime)
            default: Key.tap(.keyboardA, String(character), at: typingTime)
            }
        }
    }
}

private nonisolated(unsafe) var typingTime: TimeInterval = 9000

/// A view that takes the keyboard, logs its presses and commands, and can keep presses to itself.
class KeyView: UIView {
    var log: [String] = []
    var commands: [UIKeyCommand] = []
    var keepsPresses = false
    var performs = true
    var disables = false
    var lastSender: Any?
    override init(frame: CGRect) { super.init(frame: frame) }
    required init?(coder: NSCoder) { fatalError("archives are not read") }
    override var canBecomeFirstResponder: Bool { true }
    override var keyCommands: [UIKeyCommand]? { commands }
    override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        log.append("began")
        if !keepsPresses { super.pressesBegan(presses, with: event) }
    }
    override func pressesEnded(_ presses: Set<UIPress>, with event: UIPressesEvent?) { log.append("ended") }
    override func pressesCancelled(_ presses: Set<UIPress>, with event: UIPressesEvent?) { log.append("cancelled") }
    override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        action == #selector(first(_:)) || action == #selector(second(_:)) ? performs : super.canPerformAction(action, withSender: sender)
    }
    override func validate(_ command: UICommand) {
        if disables { command.attributes = .disabled }
    }
    @objc func first(_ sender: Any?) { log.append("first"); lastSender = sender }
    @objc func second(_ sender: Any?) { log.append("second") }
}

/// A view that takes characters and nothing else.
final class CharacterView: KeyView, UIKeyInput {
    var typed = ""
    var hasText: Bool { !typed.isEmpty }
    func insertText(_ text: String) { typed += text }
    func deleteBackward() { typed += "<" }
}

@MainActor
private func keyWindow() -> UIWindow {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    window.makeKeyAndVisible()
    return window
}

@MainActor
func runKeyDeliveryTests() {
    runPressDeliveryTests()
    runPressRecognizerTests()
    runKeyCommandTests()
    runKeyInputTests()
    runDateFieldArrowTests()
}

@MainActor
private func runPressDeliveryTests() {
    let window = keyWindow()
    let parent = KeyView(frame: window.bounds), child = KeyView(frame: window.bounds)
    window.addSubview(parent)
    parent.addSubview(child)
    check(child.becomeFirstResponder(), "the view takes the keyboard")
    let key = Key(.keyboardA, "a", [.shift], at: 1)
    check(child.log == ["began"] && parent.log == ["began"], "a press goes to the first responder and up the chain: \(child.log) \(parent.log)")
    check(key.press.type.rawValue == 2004 && key.press.responder === child && key.press.window === window, "a key's press has a type of its own")
    check(key.press.force == 1 && key.press.gestureRecognizers == nil, "a key down has force 1 and no recognizers")
    let event = UIPressesEvent._compatEvent(withPresses: [key.press], timestamp: 1)
    check(event.modifierFlags == .shift && event.allTouches == nil, "the event has the key's modifiers and no touches")
    _ = child.resignFirstResponder()
    key.up(at: 1.1)
    check(child.log == ["began", "ended"] && key.press.force == 0, "a press ends where it began, whoever has the keyboard: \(child.log)")

    _ = child.becomeFirstResponder()
    let cut = Key(.keyboardA, "a", at: 2)
    cut.send(.stationary, at: 2.1)
    cut.send(.cancelled, at: 2.2)
    check(child.log.suffix(2) == ["began", "cancelled"] && cut.press.force == 1, "a press can be cut short: \(child.log)")

    // With no first responder the press goes to the view of the controller shown on top.
    let controller = UIViewController(), root = KeyView(frame: window.bounds)
    controller.view = root
    let navigation = UINavigationController(rootViewController: controller)
    window.rootViewController = navigation
    navigation.view.layoutIfNeeded()
    _ = child.resignFirstResponder()
    Key.tap(.keyboardA, "a", at: 3)
    check(root.log == ["began", "ended"], "with no first responder the top controller's view gets the press: \(root.log)")
    window.isHidden = true
}

private final class PressVeto: NSObject, UIGestureRecognizerDelegate {
    var asked = 0
    var accepts = true
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive press: UIPress) -> Bool { asked += 1; return accepts }
}

@MainActor
private func runPressRecognizerTests() {
    let window = keyWindow()
    let view = KeyView(frame: window.bounds)
    window.addSubview(view)
    _ = view.becomeFirstResponder()
    let sink = StateLog(), veto = PressVeto()
    let tap = UITapGestureRecognizer(target: sink, action: #selector(StateLog.fire(_:)))
    tap.allowedPressTypes = [2004]
    tap.delegate = veto
    view.addGestureRecognizer(tap)
    let key = Key(.keyboardA, "a", at: 10)
    check(key.press.gestureRecognizers?.first === tap && veto.asked == 1, "a press goes to the recognizers that take its type, once their delegate agrees")
    check(UIPressesEvent._compatEvent(withPresses: [key.press], timestamp: 10).presses(for: tap) == [key.press], "the event has the recognizer's presses")
    key.up(at: 10.1)
    check(sink.states == [.ended], "a press is a tap: \(sink.states.map(\.rawValue))")
    check(view.log == ["began", "ended"], "recognizing a press does not cancel it for the responder: \(view.log)")
    Key.tap(.keyboardB, "b", at: 11)
    check(sink.states.count == 1, "another key is another type")
    veto.accepts = false
    Key.tap(.keyboardA, "a", at: 12)
    check(sink.states.count == 1, "a delegate keeps a press from the recognizer")
    tap.isEnabled = false

    let holdSink = StateLog()
    let hold = UILongPressGestureRecognizer(target: holdSink, action: #selector(StateLog.fire(_:)))
    hold.allowedPressTypes = [2004]
    view.addGestureRecognizer(hold)
    let held = Key(.keyboardA, "a", at: 20)
    UIApplication.shared._compatAdvanceTime(to: 20.4)
    check(holdSink.states.isEmpty, "a short press is no long press")
    UIApplication.shared._compatAdvanceTime(to: 20.6)
    held.up(at: 21)
    check(holdSink.states == [.began, .ended], "a held key is a long press: \(holdSink.states.map(\.rawValue))")
    Key.tap(.keyboardA, "a", at: 22)
    check(holdSink.states.count == 2, "a tap of the key is not one")
    window.isHidden = true
}

@MainActor
private func command(_ input: String, _ modifiers: UIKeyModifierFlags, _ action: Selector = #selector(KeyView.first(_:))) -> UIKeyCommand {
    UIKeyCommand(input: input, modifierFlags: modifiers, action: action)
}

@MainActor
private func runKeyCommandTests() {
    let window = keyWindow()
    let parent = KeyView(frame: window.bounds), child = CharacterView(frame: window.bounds)
    window.addSubview(parent)
    parent.addSubview(child)
    _ = child.becomeFirstResponder()
    func ran(_ body: () -> Void) -> [String] {
        parent.log = []; child.log = []; child.typed = ""
        body()
        return (child.log + parent.log.map { "parent " + $0 }).filter { !$0.hasSuffix("began") && !$0.hasSuffix("ended") } + (child.typed.isEmpty ? [] : [child.typed])
    }
    var time = 100.0
    func tap(_ usage: UIKeyboardHIDUsage, _ characters: String, plain: String? = nil, _ modifiers: UIKeyModifierFlags = []) -> [String] {
        time += 10
        return ran { Key.tap(usage, characters, plain: plain, modifiers, at: time) }
    }

    parent.commands = [command("K", .command), command("k", .command, #selector(KeyView.second(_:)))]
    check(tap(.keyboardK, "k", .command) == ["first"], "the first matching command up the chain is sent to whoever performs it from the first responder: \(child.log)")
    check(child.lastSender as? UIKeyCommand === parent.commands[0], "the command is the action's sender")
    check(tap(.keyboardK, "K", plain: "k", [.command, .shift]).isEmpty, "other modifiers do not match")
    child.commands = [command("k", .command, #selector(KeyView.second(_:)))]
    check(tap(.keyboardK, "k", .command) == ["second"], "a nearer responder's command comes first")
    child.keepsPresses = true
    check(tap(.keyboardK, "k", .command).isEmpty, "a press that is not passed on does nothing else")
    child.keepsPresses = false

    child.commands = [command("a", [])]
    check(tap(.keyboardA, "a") == ["first"], "a command comes before typing in a view that only takes characters")
    child.disables = true
    check(tap(.keyboardA, "a") == ["a"], "a command its target disables is not sent, and the key types")
    child.disables = false
    child.commands = [command("a", [])]
    child.commands[0].attributes = .hidden
    check(tap(.keyboardA, "a") == ["first"], "a hidden command is sent")
    child.performs = false
    check(tap(.keyboardA, "a") == ["parent first"], "the action goes to the nearest responder that performs it")
    parent.performs = false
    child.commands = [command("a", []), UIKeyCommand(input: "a", modifierFlags: [], action: #selector(UIResponder.selectAll(_:)))]
    check(tap(.keyboardA, "a") == ["a"], "when nothing performs the first match no other is tried")
    parent.performs = true
    child.performs = true

    // Holding: once, then after half a second again and again.
    child.commands = [command("a", [])]
    let repeated = ran {
        let key = Key(.keyboardA, "a", at: 1000)
        for step in 1...70 { UIApplication.shared._compatAdvanceTime(to: 1000 + Double(step) / 100) }
        key.up(at: 1000.7)
        UIApplication.shared._compatAdvanceTime(to: 1001)
    }
    check(repeated == ["first", "first", "first", "first"] && parent.log.filter { $0 == "began" }.count == 1, "holding a command's keys sends it again, and no presses: \(repeated)")
    if #available(iOS 26.0, macCatalyst 26.0, *) {
        child.commands[0].repeatBehavior = .nonRepeatable
        let once = ran {
            let key = Key(.keyboardA, "a", at: 1100)
            UIApplication.shared._compatAdvanceTime(to: 1100.6)
            key.up(at: 1100.7)
        }
        check(once == ["first"], "a command that is not repeatable is sent once: \(once)")
    }

    // A controller's commands, and the main menu's after the chain's.
    let controller = UIViewController(), root = KeyView(frame: window.bounds)
    controller.view = root
    window.rootViewController = controller
    _ = child.resignFirstResponder()
    controller.addKeyCommand(command("j", .command))
    Key.tap(.keyboardJ, "j", .command, at: 1200)
    check(root.log.contains("first"), "a controller's added command is found: \(root.log)")
    if #available(iOS 26.0, macCatalyst 26.0, *) {
        root.log = []
        UIMainMenuSystem.shared.setBuildConfiguration(.init()) { builder in
            let find = UIKeyCommand(title: "Find", action: #selector(KeyView.second(_:)), input: "y", modifierFlags: .command, propertyList: "find",
                                    alternates: [UICommandAlternate(title: "Find All", action: #selector(KeyView.first(_:)), modifierFlags: .alternate)])
            builder.insertChild(UIMenu(title: "Test", identifier: UIMenu.Identifier("test"), children: [find]), atEndOfMenu: .root)
        }
        UIMainMenuSystem.shared.setNeedsRebuild()
        Key.tap(.keyboardY, "y", .command, at: 1300)
        Key.tap(.keyboardY, "\\", plain: "y", [.command, .alternate], at: 1301)
        check(root.log.filter { $0 == "first" || $0 == "second" } == ["second", "first"], "the main menu's commands and their alternates are found last: \(root.log)")
        UIMainMenuSystem.shared.setBuildConfiguration(.init(), buildHandler: nil)
        UIMainMenuSystem.shared.setNeedsRebuild()
    }
    window.isHidden = true
}

@MainActor
private func runKeyInputTests() {
    let window = keyWindow()
    let plain = CharacterView(frame: CGRect(x: 0, y: 0, width: 100, height: 20))
    window.addSubview(plain)
    _ = plain.becomeFirstResponder()
    Key.tap(.keyboardA, "A", plain: "a", .shift, at: 2000)
    Key.tap(.keyboardReturnOrEnter, "\r", at: 2001)
    Key.tap(.keyboardTab, "\t", at: 2002)
    Key.tap(.keyboardDeleteOrBackspace, "\u{7F}", plain: "\u{8}", at: 2003)
    Key.tap(.keyboardEscape, "\u{1B}", plain: UIKeyCommand.inputEscape, at: 2004)
    Key.tap(.keyboardZ, "z", .command, at: 2005)
    check(plain.typed == "A\n\t<", "keys without a command type into a view that takes characters: \(plain.typed.debugDescription)")

    let parent = KeyView(frame: window.bounds)
    window.addSubview(parent)
    let view = UITextView(frame: window.bounds)
    parent.addSubview(view)
    _ = view.becomeFirstResponder()
    parent.commands = [command("a", []), command(UIKeyCommand.inputLeftArrow, []), command("e", .control), command(UIKeyCommand.inputEscape, [])]
    Key.tap(.keyboardA, "a", at: 2100)
    check(view.text == "a" && !parent.log.contains("first"), "a text view's typing comes before a command: \(view.text ?? "")")
    Key.tap(.keyboardE, "\u{5}", plain: "e", .control, at: 2101)
    Key.tap(.keyboardEscape, "\u{1B}", plain: UIKeyCommand.inputEscape, at: 2102)
    check(parent.log.filter { $0 == "first" }.count == 2 && view.text == "a", "keys that are not for text go to commands: \(parent.log)")
    parent.commands[0].wantsPriorityOverSystemBehavior = true
    Key.tap(.keyboardA, "a", at: 2103)
    check(view.text == "a" && parent.log.filter { $0 == "first" }.count == 3, "a command that asks for priority comes before typing")
    parent.commands = []

    // The insertion point.
    view.text = "one two\nthree"
    func select(_ location: Int, _ length: Int = 0) { view.selectedRange = NSRange(location: location, length: length) }
    func after(_ usage: UIKeyboardHIDUsage, _ modifiers: UIKeyModifierFlags = []) -> NSRange { Key.arrow(usage, modifiers, at: 2200); return view.selectedRange }
    func at(_ location: Int, _ length: Int = 0) -> NSRange { NSRange(location: location, length: length) }
    select(3)
    check(after(.keyboardLeftArrow) == at(2) && after(.keyboardRightArrow) == at(3), "the arrows move the insertion point")
    check(after(.keyboardRightArrow, .shift) == at(3, 1) && after(.keyboardRightArrow, .shift) == at(3, 2), "Shift extends the selection")
    check(after(.keyboardLeftArrow, .shift) == at(3, 1) && after(.keyboardLeftArrow) == at(3), "and shrinks it, and an arrow alone ends it at that side")
    check(after(.keyboardRightArrow, .alternate) == at(7), "Option moves by words: \(view.selectedRange)")
    check(after(.keyboardLeftArrow, .alternate) == at(4) && after(.keyboardLeftArrow, .alternate) == at(0), "and back: \(view.selectedRange)")
    check(after(.keyboardRightArrow, .command) == at(7) && after(.keyboardLeftArrow, .command) == at(0), "Command goes to the ends of the line: \(view.selectedRange)")
    select(10)
    check(after(.keyboardLeftArrow, .command) == at(8) && after(.keyboardLeftArrow, .command) == at(8), "a line starts after the break: \(view.selectedRange)")
    check(after(.keyboardRightArrow, .command) == at(13) && after(.keyboardRightArrow, .command) == at(13), "the last ends with the text: \(view.selectedRange)")
    check(after(.keyboardDownArrow, .command) == at(13) && after(.keyboardUpArrow, .command) == at(0), "and of the text: \(view.selectedRange)")
    check(after(.keyboardUpArrow) == at(0) && after(.keyboardDownArrow).location >= 8, "up and down go between lines: \(view.selectedRange)")

    // Holding: a letter types once, a space goes on.
    view.text = ""
    let letter = Key(.keyboardB, "b", at: 2300)
    UIApplication.shared._compatAdvanceTime(to: 2300.6)
    letter.up(at: 2300.7)
    let space = Key(.keyboardSpacebar, " ", at: 2301)
    UIApplication.shared._compatAdvanceTime(to: 2301.51)
    space.up(at: 2301.52)
    check(view.text == "b  ", "a held letter does not repeat, a space does: \(view.text.debugDescription)")
    view.isEditable = false
    if view.isFirstResponder {
        Key.tap(.keyboardB, "b", at: 2400)
        check(view.text == "b  ", "a text view that cannot be edited takes no typing")
    }
    window.isHidden = true
}

/// From the documentation of the compact style, whose fields the arrow keys step through; how the ends go round was
/// chosen as the wheels do it.
@MainActor
private func runDateFieldArrowTests() {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC")!
    let picker = UIDatePicker()
    picker.locale = Locale(identifier: "en_US")
    picker.timeZone = calendar.timeZone
    picker.calendar = calendar
    picker.date = calendar.date(from: DateComponents(year: 2026, month: 12, day: 9, hour: 14, minute: 7))!
    let target = DateFieldTarget()
    picker.addTarget(target, action: #selector(DateFieldTarget.changed), for: .valueChanged)
    let window = keyWindow()
    window.addSubview(picker)
    picker.layoutIfNeeded()
    let fields = picker.subviews.compactMap { $0 as? UITextField }.sorted { $0.frame.minX < $1.frame.minX }
    guard fields.count == 11 else { return check(false, "a date and time picker has eleven fields: \(fields.count)") }
    _ = fields[0].becomeFirstResponder()
    Key.arrow(.keyboardUpArrow, at: 3000)
    check(calendar.component(.month, from: picker.date) == 1 && target.changes == 1, "the up arrow steps the month, December to January: \(picker.date)")
    Key.arrow(.keyboardRightArrow, at: 3001)
    check(fields[2].isFirstResponder, "the right arrow goes to the day")
    Key.arrow(.keyboardDownArrow, at: 3002)
    check(calendar.component(.day, from: picker.date) == 8 && fields[2].text == "8", "the down arrow steps the day back: \(picker.date)")
    Key.arrow(.keyboardLeftArrow, at: 3003)
    Key.arrow(.keyboardLeftArrow, at: 3004)
    check(fields[0].isFirstResponder, "the left arrow goes back, and stays at the first field")
    window.isHidden = true
}
