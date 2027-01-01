import Foundation
import UIKit

// What a text view and an edited text field tell their undo manager. The texts, selections and names were recorded on
// Mac Catalyst 27.0 in an application with a window, by typing with insertText and turning the run loop between.

@MainActor
private func state(_ view: UITextInput, _ manager: UndoManager) -> String {
    let text = view.text(in: view.textRange(from: view.beginningOfDocument, to: view.endOfDocument)!) ?? ""
    let selection = view.selectedTextRange!
    return "\(text) \(view.offset(from: view.beginningOfDocument, to: selection.start))+\(view.offset(from: selection.start, to: selection.end))"
        + " \(manager.canUndo ? "undo" : "-") \(manager.canRedo ? "redo" : "-") \(manager.undoActionName)"
}

/// Ends the undo manager's group of this turn of the run loop.
private func turn() { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01)) }

private final class UndoListener: NSObject, UITextViewDelegate {
    var changes = 0
    func textViewDidChange(_ textView: UITextView) { changes += 1 }
}

@MainActor
func runTextUndoTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    window.makeKeyAndVisible()
    defer { window.isHidden = true }
    let alone = UITextView()
    check(alone.undoManager != nil && alone.undoManager === alone.undoManager && alone.undoManager?.canUndo == false, "a text view has an undo manager of its own")
    check(UITextField().undoManager == nil, "a text field alone has none")
    for view in [UITextField(), UITextView()] as [UIView & UITextInput] { testTyping(in: view, window) }
    for run in undoRuns { for field in [true, false] { UndoRun(run.name, field: field, run.handler).check(run.script, run.expected, in: window) } }
    testUndoAfterText(window)
    testUndoWithoutEditing(window)
    testSelectionAfterReplacing(window)
    testShortenedText(window)

    let counted = UITextView(), counter = UndoListener()
    counted.delegate = counter
    window.addSubview(counted)
    counted.becomeFirstResponder()
    counted.insertText("a")
    counted.insertText("b")
    turn()
    counted.undoManager?.undo()
    check(counted.text == "" && counter.changes == 3, "the delegate hears of an undo once: \(counter.changes)")

    counted.attributedText = NSAttributedString(string: "red", attributes: [.foregroundColor: UIColor.red])
    counted.selectAll(nil)
    counted.deleteBackward()
    turn()
    counted.undoManager?.undo()
    check(counted.text == "red" && counted.attributedText.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? UIColor == .red, "what is put back looks as it did")
    counted.undoManager?.disableUndoRegistration()
    counted.insertText("x")
    turn()
    check(counted.undoManager?.canUndo == false, "nothing is told while the manager takes nothing")
    counted.undoManager?.enableUndoRegistration()
}

@MainActor
private func testTyping(in view: UIView & UITextInput, _ window: UIWindow) {
    let name = "\(type(of: view))"
    view.frame = CGRect(x: 0, y: 0, width: 200, height: 50)
    window.addSubview(view)
    view.becomeFirstResponder()
    guard let manager = view.undoManager else { return check(false, "\(name) has an undo manager while it is edited") }
    func expect(_ expected: String, _ what: String) {
        let found = state(view, manager)
        check(found == expected, "\(name) \(what): \(found), not \(expected)")
    }
    func set(_ text: String) { if let field = view as? UITextField { field.text = text } else { (view as! UITextView).text = text } }
    for text in ["a", "b", " ", "c"] { view.insertText(text); turn() }
    expect("ab c 4+0 undo - Typing", "types")
    manager.undo()
    expect(" 0+0 - redo ", "takes all of it back at once")
    manager.redo()
    expect("ab c 4+0 undo - Typing", "puts it back")
    for _ in 0..<2 { view.deleteBackward(); turn() }
    view.insertText("z")
    turn()
    expect("abz 3+0 undo - Typing", "deletes and types")
    manager.undo()
    expect("ab c 2+2 undo redo Typing", "selects what comes back")
    manager.undo()
    expect(" 0+0 - redo ", "takes the first row back after")
    set("hello world")
    turn()
    expect("hello world 11+0 - - ", "forgets when its text is set")
    view.insertText("!")
    turn()
    view.selectedTextRange = view.textRange(from: view.beginningOfDocument, to: view.position(from: view.beginningOfDocument, offset: 5)!)
    view.insertText("J")
    turn()
    expect("J world! 1+0 undo - Typing", "types over a selection")
    manager.undo()
    expect("hello world 11+0 - redo ", "takes both places back")
    set("new")
    turn()
    view.replace(view.textRange(from: view.beginningOfDocument, to: view.position(from: view.beginningOfDocument, offset: 1)!)!, withText: "RR")
    turn()
    check(state(view, manager).hasPrefix("RRew") && manager.undoActionName == "Replace", "\(name) names a replaced range: \(state(view, manager))")
    manager.undo()
    expect("new 0+1 - redo ", "selects what a replacement took")
    set("")
    view.setMarkedText("m", selectedRange: NSRange(location: 1, length: 0))
    turn()
    view.setMarkedText("mn", selectedRange: NSRange(location: 2, length: 0))
    view.unmarkText()
    turn()
    manager.undo()
    expect(" 0+0 - redo ", "takes marked text back whole")
    view.resignFirstResponder()
}

/// What the texts of `undoRuns` do as they hear of a change.
private enum UndoHandler {
    case none, upper, recolor, dashes, always
}

// Each script is a list of steps, a turn of the run loop after each but those with a plus: type (t, +), delete (D), set plain (=)
// or attributed text (A, V), select (s location,length), replace (r location,length,text), mark (M) and unmark (m), undo (U), redo (R),
// remove all actions (X), register one of the program's (F), put in and take out a placeholder (P, Q), and let the delegate refuse
// everything (n), everything but what begins at a location (p) or nothing (y). After each undo, redo, text set and placeholder
// taken out comes the text, its selection, whether it can undo and redo, the action's name, what the delegate was asked, and a
// star for each time it heard of a change. Recorded on Mac Catalyst 27.0, alike in a field and a text view.
private let undoRuns: [(name: String, script: String, expected: [String], handler: UndoHandler)] = [
    ("text set in capitals as it is typed", "ta;tb;U;R;U;R;tc;U;U", ["0+0 - redo  {0,2}''*", "AB 2+0 undo - Typing {0,0}'AB'*", "0+0 - redo  {0,2}''*", "AB 2+0 undo - Typing {0,0}'AB'*", "AB 2+0 undo redo Typing {2,1}''*", "0+0 - redo  {0,2}''*"], .upper),
    ("upper row, delete", "ta;tb;D;tc;U;U;R;R", ["0+0 - redo  {0,2}''*", "0+0 - redo", "AC 2+0 undo - Typing {0,0}'AC'*", "AC 2+0 undo - Typing"], .upper),
    ("recolor", "ta;tb;D;tc;U;U;R;R", ["0+0 - redo  {0,2}''*", "0+0 - redo", "ac 2+0 undo - Typing {0,0}'ac'*", "ac 2+0 undo - Typing"], .recolor),
    ("dashes", "t1;t2;t3;t4;U;U;R;R", ["3 0+0 - redo  {4,1}''* {0,3}''*", "3 0+0 - redo", "12-34 5+0 undo - Typing {0,0}'12-'* {4,0}'4'*", "12-34 5+0 undo - Typing"], .dashes),
    ("set alone", "ta;=Z;tb;U;U;R", ["Z 1+0 undo - Typing", "0+0 - redo  {0,2}''*", "0+0 - redo", "Zb 2+0 undo - Typing {0,0}'Zb'*"], .none),
    ("two sets", "ta;=Z;=Y;tb;U;U;R", ["Z 1+0 undo - Typing", "Y 1+0 undo - Typing", "0+0 - redo  {0,2}''*", "0+0 - redo", "Yb 2+0 undo - Typing {0,0}'Yb'*"], .none),
    ("set longer", "ta;=ZZZZ;U;R", ["ZZZZ 4+0 undo - Typing", "ZZZ 0+0 - redo  {0,1}''*", "ZZZZ 1+0 undo - Typing {0,0}'Z'*"], .none),
    ("type+set one turn", "+a;=A;tb;U;U;R", ["A 1+0 undo - Typing", "0+0 - redo  {0,2}''*", "0+0 - redo", "Ab 2+0 undo - Typing {0,0}'Ab'*"], .none),
    ("removeAll foreign", "ta;X;F;tb;U;U;R;R", ["a 1+0 - redo  {1,1}''*", "a 1+0 - redo", "ab 2+0 undo - Typing {1,0}'b'*", "ab 2+0 undo - Typing"], .none),
    ("foreign", "ta;F;tb;U;U;U;R;R;R", ["0+0 - redo  {1,1}''* {0,1}''*", "0+0 - redo", "0+0 - redo", "ab 2+0 undo - Typing {0,0}'a'* {1,0}'b'*", "ab 2+0 undo - Typing", "ab 2+0 undo - Typing"], .none),
    ("undo then set", "ta;tb;U;=q;R", ["0+0 - redo  {0,2}''*", "q 1+0 - -", "q 1+0 - -"], .none),
    ("undo one, set", "ta;r0,1,qq;U;=Z;tb;U;U;R", ["0+0 - redo  {0,2}'a'* {0,1}''*", "Z 1+0 - -", "Z 1+0 - redo  {1,1}''*", "Z 1+0 - redo", "Zb 2+0 undo - Typing {1,0}'b'*"], .none),
    ("undo and redo left, set", "ta;U;R;tb;U;=Z;U;R", ["0+0 - redo  {0,1}''*", "a 1+0 undo - Typing {0,0}'a'*", "a 1+0 undo redo Typing {1,1}''*", "Z 1+0 - -", "Z 1+0 - -", "Z 1+0 - -"], .none),
    ("undo and redo left, set same", "ta;U;R;tb;U;=a;R", ["0+0 - redo  {0,1}''*", "a 1+0 undo - Typing {0,0}'a'*", "a 1+0 undo redo Typing {1,1}''*", "a 1+0 undo redo Typing", "ab 2+0 undo - Typing {1,0}'b'*"], .none),
    ("delete one by one", "=abcdef;D;D;D;U;R;U", ["abcdef 3+3 - redo  {3,0}'def'*", "abc 3+0 undo - Typing {3,3}''*", "abcdef 3+3 - redo  {3,0}'def'*"], .none),
    ("type then delete past it", "=abc;tx;D;D;ty;U;R", ["abc 2+1 - redo  {2,1}'c'*", "aby 3+0 undo - Typing {2,1}'y'*"], .none),
    ("delete in the middle of typed", "=ab;tx;ty;tz;s3,1;D;U;R", ["ab 2+0 - redo  {3,0}'y'* {2,3}''*", "abxz 3+0 undo - Typing {2,0}'xyz'* {3,1}''*"], .none),
    ("delete selections apart", "=abcdef;s4,1;D;s1,1;D;U;R", ["abcdef 4+1 - redo  {1,0}'b'* {4,0}'e'*", "acdf 1+0 undo - Typing {4,1}''* {1,1}''*"], .none),
    ("type over", "=abcdef;s2,2;tX;tY;U;R", ["abcdef 2+2 - redo  {2,2}'cd'*", "abXYef 4+0 undo - Typing {2,2}'XY'*"], .none),
    ("type before typed", "tb;s0,0;ta;U;R", ["0+0 - redo  {0,1}''* {0,1}''*", "ab 1+0 undo - Typing {0,0}'b'* {0,0}'a'*"], .none),
    ("type inside typed", "ta;tb;s1,0;tc;U;R", ["0+0 - redo  {1,1}''* {0,2}''*", "acb 2+0 undo - Typing {0,0}'ab'* {1,0}'c'*"], .none),
    ("type two places", "=abc;tX;s0,0;tY;U;R", ["abc 3+0 - redo  {0,1}''* {3,1}''*", "YabcX 1+0 undo - Typing {3,0}'X'* {0,0}'Y'*"], .none),
    ("replace after typing", "ta;tb;r0,1,ZZ;tc;U;R", ["0+0 - redo  {2,1}''* {0,2}'a'* {0,2}''*", "ZZcb 2+0 undo - Typing {0,0}'ab'* {0,1}'ZZ'* {2,0}'c'*"], .none),
    ("refused undo", "ta;tb;n;U;y;U;R;n;U;U;y;R;U", ["ab 2+0 - -  {0,2}''", "ab 2+0 - -", "ab 2+0 - -", "ab 2+0 - -", "ab 2+0 - -", "ab 2+0 - -", "ab 2+0 - -"], .none),
    ("partly refused", "=abc;tX;s0,0;tY;p0;U;y;U;R;R", ["abcX 0+0 - redo  {0,1}''* {3,1}''", "abcX 0+0 - redo", "YabcX 1+0 undo - Typing {0,0}'Y'*", "YabcX 1+0 undo - Typing"], .none),
    ("marked", "Mm;Mmn;m;U;R", ["0+0 - redo  {0,2}''*", "mn 2+0 undo - Typing {0,0}'mn'*"], .none),
    ("type over typed tail", "ta;tb;s1,1;tX;U;R", ["0+0 - redo  {1,1}'b'* {0,2}''*", "aX 2+0 undo - Typing {0,0}'ab'* {1,1}'X'*"], .none),
    ("delete typed tail", "ta;tb;tc;s1,2;D;U;R", ["0+0 - redo  {1,0}'bc'* {0,3}''*", "a 1+0 undo - Typing {0,0}'abc'* {1,2}''*"], .none),
    ("marked over selection", "ta;tb;s0,1;Mm;Mmn;m;tc;U;R", ["0+0 - redo  {0,3}'a'* {0,2}''*", "mncb 3+0 undo - Typing {0,0}'ab'* {0,1}'mnc'*"], .none),
    ("set same string attributed, closed", "ta;U;R;Va;tb;U;U;R", ["0+0 - redo  {0,1}''*", "a 1+0 undo - Typing {0,0}'a'*", "a 1+0 - redo  {1,1}''*", "a 1+0 - redo", "ab 2+0 undo - Typing {1,0}'b'*"], .none),
    ("replace redo 2", "=abc;tq;r0,1,ZZ;U;R", ["abc 0+1 - redo  {0,2}'a'* {3,1}''*", "ZZbcq 2+0 undo - Replace {3,0}'q'* {0,1}'ZZ'*"], .none),
    ("replace redo 4", "=abcdef;r5,1,ZZ;r0,1,YYY;U;R", ["abcdef 0+6 - redo  {0,3}'a'* {5,2}'f'*", "YYYbcdeZZ 9+0 undo - Replace {5,1}'ZZ'* {0,1}'YYY'*"], .none),
    ("replace empty", "=abcdef;r5,1,;r0,1,;r2,0,Q;U;R", ["abcdef 0+6 - redo  {2,1}''* {0,0}'a'* {5,0}'f'*", "bcQde 5+0 undo - Replace {5,1}''* {0,1}''* {2,0}'Q'*"], .none),
    ("placeholder at it", "ta;tb;P;Q;tc;U;R", ["ab 2+0 undo - Typing*", "0+0 - redo  {0,3}''*", "abc 3+0 undo - Typing {0,0}'abc'*"], .none),
    ("placeholder gone", "ta;tb;P;D;Q;U;R;Q", ["ab 2+0 undo - Typing", "\u{FFFC} 0+0 - redo  {2,0}'\u{FFFC}'* {0,2}''*", "ab 2+0 undo - Typing {0,0}'ab'* {2,1}''*", "ab 2+0 undo - Typing"], .none),
    ("typed and deleted in a text", "=xyz;ta;D;U;R", ["xyz 3+0 - redo  {3,0}''*", "xyz 3+0 undo - Typing {3,0}''*"], .none),
    ("handler always k", "ta;U;R", ["k 1+0 - redo  {0,1}''*", "k 1+0 undo - Typing {0,0}'k'*"], .always),
]

@MainActor
private func expectUndo(_ condition: Bool, _ message: String) { check(condition, message) }

/// A field or a text view that runs a script.
@MainActor
private final class UndoRun: NSObject, UITextViewDelegate, UITextFieldDelegate {
    let name: String, view: UIView & UITextInput, handler: UndoHandler
    private var log = "", busy = false, allowed: (Int) -> Bool = { _ in true }
    private var placeholder: UITextPlaceholder?

    init(_ name: String, field: Bool, _ handler: UndoHandler) {
        self.name = name
        self.handler = handler
        view = field ? UITextField() : UITextView()
        super.init()
        if let field = view as? UITextField {
            field.delegate = self
            field.addTarget(self, action: #selector(edited), for: .editingChanged)
        } else { (view as! UITextView).delegate = self }
    }

    var text: String {
        get { view.text(in: view.textRange(from: view.beginningOfDocument, to: view.endOfDocument)!) ?? "" }
        set { if let field = view as? UITextField { field.text = newValue } else { (view as! UITextView).text = newValue } }
    }

    func set(_ text: NSAttributedString) { if let field = view as? UITextField { field.attributedText = text } else { (view as! UITextView).attributedText = text } }

    func textViewDidChange(_ textView: UITextView) { edited() }
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool { asked(range, text) }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool { asked(range, string) }

    private func asked(_ range: NSRange, _ text: String) -> Bool {
        log += " {\(range.location),\(range.length)}'\(text)'"
        return allowed(range.location)
    }

    @objc private func edited() {
        log += "*"
        guard !busy else { return }
        busy = true
        defer { busy = false }
        switch handler {
        case .none: break
        case .upper: text = text.uppercased()
        case .recolor: set(NSAttributedString(string: text, attributes: [.foregroundColor: UIColor.red]))
        case .always: text = "k"
        case .dashes:
            let digits = text.replacingOccurrences(of: "-", with: "")
            text = digits.count > 2 ? "\(digits.prefix(2))-\(digits.dropFirst(2))" : digits
        }
    }

    private func range(_ list: String) -> UITextRange {
        let numbers = list.split(separator: ",").prefix(2).map { Int($0)! }
        let start = view.position(from: view.beginningOfDocument, offset: numbers[0])!
        return view.textRange(from: start, to: view.position(from: start, offset: numbers[1])!)!
    }

    func check(_ script: String, _ expected: [String], in window: UIWindow) {
        view.frame = CGRect(x: 0, y: 0, width: 200, height: 50)
        window.addSubview(view)
        view.becomeFirstResponder()
        defer {
            view.resignFirstResponder()
            view.removeFromSuperview()
        }
        turn()
        guard let manager = view.undoManager else { return expectUndo(false, "\(name) has an undo manager") }
        var found: [String] = []
        for (index, step) in script.components(separatedBy: ";").enumerated() {
            let value = String(step.dropFirst()), kind = step.first!
            log = ""
            switch kind {
            case "t", "+": view.insertText(value)
            case "=": text = value
            case "A", "V": set(NSAttributedString(string: value))
            case "D": view.deleteBackward()
            case "s": view.selectedTextRange = range(value)
            case "r": view.replace(range(value), withText: String(value.split(separator: ",", omittingEmptySubsequences: false)[2]))
            case "M": view.setMarkedText(value, selectedRange: NSRange(location: value.utf16.count, length: 0))
            case "m": view.unmarkText()
            case "U": manager.undo()
            case "R": manager.redo()
            case "X": manager.removeAllActions()
            case "F": manager.registerUndo(withTarget: window) { $0.accessibilityLabel = "undone" }
            case "P": placeholder = view.insertTextPlaceholder?(with: CGSize(width: 30, height: 10))
            case "Q": view.remove?(placeholder!)
            case "n": allowed = { _ in false }
            case "p": allowed = { $0 == Int(value) }
            default: allowed = { _ in true }
            }
            if kind != "+" { turn() }
            if "URQ".contains(kind) || kind == "=" && index > 0 { found.append((state(view, manager) + log).trimmingCharacters(in: .whitespaces)) }
        }
        expectUndo(found == expected, "\(type(of: view)) \(name): \(found), not \(expected)")
    }
}

/// A program may keep the undo manager of a text that is gone.
@MainActor
private func testUndoAfterText(_ window: UIWindow) {
    for isField in [true, false] {
        weak var gone: UIView?
        var manager: UndoManager?
        autoreleasepool {
            let view: UIView & UITextInput = isField ? UITextField() : UITextView()
            window.addSubview(view)
            view.becomeFirstResponder()
            view.insertText("hi")
            manager = view.undoManager
            gone = view
            view.resignFirstResponder()
            view.removeFromSuperview()
        }
        turn()
        check(gone == nil, "the undo manager does not keep the text")
        check(manager?.canUndo == false, "nothing is left to undo once the text is gone")
        manager?.undo()
        manager?.redo()
    }
}

/// Where the insertion point is after a range is replaced, and after the text is set to what it is.
@MainActor
private func testSelectionAfterReplacing(_ window: UIWindow) {
    for view in [UITextField(), UITextView()] as [UIView & UITextInput] {
        window.addSubview(view)
        view.becomeFirstResponder()
        func range(_ location: Int, _ length: Int) -> UITextRange {
            let start = view.position(from: view.beginningOfDocument, offset: location)!
            return view.textRange(from: start, to: view.position(from: start, offset: length)!)!
        }
        func set(_ text: String, attributed: Bool = false) {
            if let field = view as? UITextField {
                if attributed { field.attributedText = NSAttributedString(string: text) } else { field.text = text }
            } else if let view = view as? UITextView {
                if attributed { view.attributedText = NSAttributedString(string: text) } else { view.text = text }
            }
        }
        func caret() -> Int { view.offset(from: view.beginningOfDocument, to: view.selectedTextRange!.start) }
        var found: [Int] = []
        func step(from location: Int, _ change: () -> Void) {
            view.selectedTextRange = range(location, 0)
            change()
            found.append(caret())
        }
        set("abcd")
        step(from: 3) { view.replace(range(0, 1), withText: "ZZ") }
        step(from: 1) { view.replace(range(2, 1), withText: "YY") }
        step(from: 1) { view.replace(range(5, 1), withText: "") }
        step(from: 3) { view.replace?(range(0, 1), withAttributedText: NSAttributedString(string: "QQ")) }
        set("abc")
        step(from: 1) { set("abc") }
        step(from: 1) { set("abc", attributed: true) }
        step(from: 1) { set("abd") }
        check(found == [2, 4, 5, 2, 1, 3, 3], "\(type(of: view)) leaves the insertion point: \(found)")
        view.resignFirstResponder()
        view.removeFromSuperview()
    }
}

/// What is typed in a field that is not edited is undone once it is.
@MainActor
private func testUndoWithoutEditing(_ window: UIWindow) {
    let field = UITextField()
    window.addSubview(field)
    field.insertText("x")
    field.insertText("y")
    field.becomeFirstResponder()
    turn()
    field.undoManager?.undo()
    check(field.text == "" && field.undoManager?.canRedo == true, "typing before editing is taken back: \(field.text ?? "nil")")
    field.removeFromSuperview()
}

/// The system raises NSRangeException in these, where a text set since or a placeholder taken out leaves no room for what was typed.
/// Here what there is of it is taken back, which a program sees no harm in.
@MainActor
private func testShortenedText(_ window: UIWindow) {
    UndoRun("set shorter", field: true, .none).check("ta;tb;tc;=Z;U;R", ["Z 1+0 undo - Typing", "0+0 - redo  {0,1}''*", "Z 1+0 undo - Typing {0,0}'Z'*"], in: window)
    for field in [true, false] {
        UndoRun("placeholder before typing", field: field, .none).check(
            "ta;tb;P;txyz;Q;tc;U;R",
            ["abxyz 5+0 undo - Typing*", "0+0 - redo  {2,4}''* {0,2}''*", "abxyzc 6+0 undo - Typing {0,0}'ab'* {2,0}'xyzc'*"], in: window)
        UndoRun("placeholder over a selection", field: field, .none).check(
            "ta;tb;s0,1;P;Q;U", ["b 0+0 undo - Typing*", "0+0 - redo  {0,0}'a'* {0,2}''*"], in: window)
    }
}
