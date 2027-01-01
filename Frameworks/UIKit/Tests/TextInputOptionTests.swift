import Foundation
import UIKit

// The optional members of UITextInput and UITextInputTraits a text field, a search field and a text view have. The
// values were recorded on Mac Catalyst 27.0, in an application with a window, by asking the same of the system's.

/// Reads a value by name, as an Objective-C program without the header's availability marks does.
private func value(_ object: NSObject, _ name: String) -> Any? { object.value(forKey: name) }

private func number(_ object: NSObject, _ name: String) -> Int? { (value(object, name) as? NSNumber)?.intValue }

/// Whether the object's archive has a key.
private func archives(_ object: NSObject & NSCoding, _ key: String) -> Bool {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    object.encode(with: archiver)
    archiver.finishEncoding()
    guard let reader = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else { return false }
    reader.requiresSecureCoding = false
    return reader.containsValue(forKey: key)
}

@MainActor
func runTextInputOptionTests() {
    for view in [UITextField(), UISearchTextField(), UITextView()] as [UIView & UITextInput] { testOptions(of: view) }
    testOptionArchives()
    for view in [UITextField(), UITextView()] as [UIView & UITextInput] { testAttributedInput(of: view) }
    testAttributesTaken()
    testTextPlaceholders()
}

@MainActor
private func testOptions(of view: UIView & UITextInput) {
    let name = "\(type(of: view))"
    for zero in ["inlinePredictionType", "mathExpressionCompletionType", "grammarCheckingType", "writingToolsBehavior", "allowedWritingToolsResultOptions",
                 "supportsAdaptiveImageGlyph", "selectionAffinity"] {
        check(number(view, zero) == 0, "\(name) starts with \(zero) 0")
    }
    check(number(view, "allowsNumberPadPopover") == 1 && number(view, "isEditable") == 1, "\(name) lets a number pad pop over, and can be edited")
    check(value(view, "conversationContext") == nil && value(view, "passwordRules") == nil && value(view, "insertDictationResultPlaceholder") == nil,
          "\(name) has no conversation, rules or placeholder")
    check((value(view, "unobscuredContentRect") as? NSValue)?.cgRectValue.isNull == true, "\(name) knows nothing that covers it")
    check((value(view, "textInputView") as? UIView)?.isDescendant(of: view) == true, "\(name)'s text is in it")

    for (key, given) in ["inlinePredictionType": 2, "mathExpressionCompletionType": 2, "grammarCheckingType": 2, "writingToolsBehavior": -1,
                         "allowedWritingToolsResultOptions": 3, "supportsAdaptiveImageGlyph": 1, "allowsNumberPadPopover": 0] {
        view.setValue(given, forKey: key)
        check(number(view, key) == given, "\(name) keeps \(key) \(given)")
    }
    let rules = UITextInputPasswordRules(descriptor: "minlength: 8;")
    view.setValue(rules, forKey: "passwordRules")
    let kept = value(view, "passwordRules") as? UITextInputPasswordRules
    check(kept !== rules && kept?.value(forKey: "passwordRulesDescriptor") as? String == "minlength: 8;", "\(name) keeps a copy of password rules")

    view.setValue(1, forKey: "allowsNumberPadPopover")
    view.setValue(true, forKey: "secureTextEntry")
    check(["inlinePredictionType", "mathExpressionCompletionType", "grammarCheckingType"].allSatisfy { number(view, $0) == 1 }
          && number(view, "allowsNumberPadPopover") == 0, "\(name) turning secure predicts, completes and checks nothing")
    check(number(view, "writingToolsBehavior") == -1 && number(view, "supportsAdaptiveImageGlyph") == 1, "\(name) turning secure leaves the rest")
    view.setValue(false, forKey: "secureTextEntry")
    check(number(view, "inlinePredictionType") == 1 && number(view, "allowsNumberPadPopover") == 0, "\(name) shown again keeps what turning secure set")
    if let field = view as? UITextField {
        field.isEnabled = false
        check(number(field, "isEditable") == 1, "a disabled field says it can be edited")
    } else if let text = view as? UITextView {
        text.isEditable = false
        check(number(text, "isEditable") == 0, "a text view that cannot be edited says so")
    }
}

@MainActor
private func testOptionArchives() {
    func set(_ view: NSObject) {
        for key in ["inlinePredictionType", "mathExpressionCompletionType", "grammarCheckingType", "writingToolsBehavior", "allowedWritingToolsResultOptions",
                    "supportsAdaptiveImageGlyph"] { view.setValue(1, forKey: key) }
        view.setValue(UITextInputPasswordRules(descriptor: "minlength: 8;"), forKey: "passwordRules")
    }
    let field = UITextField(), view = UITextView()
    let keys = ["UITextInlinePredictionType", "UITextGrammarCheckingType", "UITextMathExpressionCompletionType", "UIWritingToolsBehavior",
                "UIAllowedWritingToolsResultOptions", "UITextInputPasswordRules"]
    check(keys.allSatisfy { !archives(field, $0) && !archives(view, $0) }, "none of the newer traits is archived until it is set")
    set(field)
    set(view)
    check(keys.map { archives(field, $0) } == [true, true, false, false, false, true], "a field archives prediction, grammar and password rules")
    check(keys.map { archives(view, $0) } == [true, true, true, true, true, false], "a text view all but the password rules")
    if let back = readBack(field) {
        check(number(back, "inlinePredictionType") == 1 && number(back, "grammarCheckingType") == 1 && value(back, "passwordRules") != nil
              && number(back, "mathExpressionCompletionType") == 0 && number(back, "writingToolsBehavior") == 0 && number(back, "supportsAdaptiveImageGlyph") == 0,
              "a field reads back what it archives")
    } else { check(false, "a field is read back") }
    if let back = readBack(view) {
        check(number(back, "inlinePredictionType") == 1 && number(back, "grammarCheckingType") == 1 && number(back, "mathExpressionCompletionType") == 1
              && number(back, "writingToolsBehavior") == 1 && number(back, "allowedWritingToolsResultOptions") == 1 && value(back, "passwordRules") == nil
              && number(back, "supportsAdaptiveImageGlyph") == 0, "a text view reads back what it archives")
    } else { check(false, "a text view is read back") }
}

@MainActor
private func select(_ view: UITextInput, _ location: Int, _ length: Int) { view.selectedTextRange = range(view, location, length) }

@MainActor
private func range(_ view: UITextInput, _ location: Int, _ length: Int) -> UITextRange {
    let start = view.position(from: view.beginningOfDocument, offset: location)!
    return view.textRange(from: start, to: view.position(from: start, offset: length)!)!
}

/// The text with its selection, as "text 2+0".
@MainActor
private func state(_ view: UITextInput) -> String {
    let text = view.text(in: view.textRange(from: view.beginningOfDocument, to: view.endOfDocument)!) ?? ""
    let selection = view.selectedTextRange!
    return "\(text) \(view.offset(from: view.beginningOfDocument, to: selection.start))+\(view.offset(from: selection.start, to: selection.end))"
}

@MainActor
private func testAttributedInput(of view: UIView & UITextInput) {
    let name = "\(type(of: view))"
    view.frame = CGRect(x: 0, y: 0, width: 200, height: 50)
    func reset() {
        if let field = view as? UITextField { field.text = "hello world" } else { (view as! UITextView).text = "hello world" }
        select(view, 2, 2)
    }
    reset()
    check(view.attributedText?(in: range(view, 1, 3)).string == "ell", "\(name) gives the attributed text of a range")
    view.insertAttributedText?(NSAttributedString(string: "XY"))
    check(state(view) == "heXYo world 4+0", "\(name) puts attributed text in place of the selection: \(state(view))")
    reset()
    view.replace?(range(view, 0, 1), withAttributedText: NSAttributedString(string: "XY"))
    check(state(view).hasPrefix("XYello world"), "\(name) replaces a range with attributed text: \(state(view))")
    reset()
    view.setAttributedMarkedText?(NSAttributedString(string: "XY"), selectedRange: NSRange(location: 1, length: 1))
    let marked = view.markedTextRange.map { view.offset(from: view.beginningOfDocument, to: $0.start) }
    check(state(view) == "heXYo world 3+1" && marked == 2, "\(name) marks attributed text: \(state(view))")
    view.unmarkText()
    let setMarked = NSSelectorFromString("setAttributedMarkedText:selectedRange:")
    typealias Mark = @convention(c) (NSObject, Selector, NSAttributedString?, NSRange) -> Void
    let mark = unsafeBitCast(view.method(for: setMarked), to: Mark.self)
    check(exceptionNameInChild { mark(view, setMarked, nil, NSRange(location: 0, length: 0)) } == "NSInvalidArgumentException", "\(name) refuses to mark no text")
    reset()
    view.insertText?("cat", alternatives: ["cap"], style: .none)
    check(state(view) == "hecato world 5+0", "\(name) types text that has other readings: \(state(view))")
    reset()
    check(view.frame?(forDictationResultPlaceholder: "p").width == 0, "\(name) would put dictated text at the insertion point")
    view.beginFloatingCursor?(at: .zero)
    view.updateFloatingCursor?(at: CGPoint(x: 5, y: 5))
    view.endFloatingCursor?()
    view.removeDictationResultPlaceholder?("p", willInsertResult: true)
    check(state(view) == "hello world 2+2" && view.editMenu?(for: view.selectedTextRange!, suggestedActions: []) == nil, "\(name) leaves the text to the keyboard")
}

@MainActor
private func testAttributesTaken() {
    let red = NSAttributedString(string: "XY", attributes: [.foregroundColor: UIColor.red, .font: UIFont.systemFont(ofSize: 30)])
    func color(_ text: NSAttributedString?, _ index: Int) -> Bool { text?.attribute(.foregroundColor, at: index, effectiveRange: nil) as? UIColor == .red }
    let field = UITextField()
    (field as UITextInput).insertAttributedText?(red)
    check(field.text == "XY" && !color(field.attributedText, 0), "a field's text looks like its own")
    let editing = UITextField()
    editing.allowsEditingTextAttributes = true
    (editing as UITextInput).insertAttributedText?(red)
    check(color(editing.attributedText, 0), "unless a person may change how it looks")
    let view = UITextView()
    (view as UITextInput).insertAttributedText?(red)
    check(color(view.attributedText, 0), "a text view keeps the look it is given")

    let mixed = NSMutableAttributedString(string: "abcd", attributes: [.font: UIFont.systemFont(ofSize: 20)])
    mixed.addAttribute(.foregroundColor, value: UIColor.red, range: NSRange(location: 2, length: 2))
    for input in [UITextField(), UITextView()] as [UIView & UITextInput] {
        let name = "\(type(of: input))"
        check(input.textStyling?(at: input.beginningOfDocument, in: .backward)?[.foregroundColor] != nil, "\(name) says how text typed in it would look")
        if let field = input as? UITextField { field.attributedText = mixed } else { (input as! UITextView).attributedText = mixed }
        func isRed(_ offset: Int, _ direction: UITextStorageDirection) -> Bool? {
            input.textStyling?(at: input.position(from: input.beginningOfDocument, offset: offset)!, in: direction).map { $0[.foregroundColor] as? UIColor == .red }
        }
        check(isRed(2, .forward) == true && isRed(2, .backward) == false && isRed(3, .backward) == true && isRed(0, .backward) == false, "\(name) says how the text on each side looks")
        check(isRed(4, .backward) == nil && isRed(4, .forward) != nil, "\(name) has nothing to say before the end")
    }
}

@MainActor
private func testTextPlaceholders() {
    for view in [UITextField(), UITextView()] as [UIView & UITextInput] {
        let name = "\(type(of: view))"
        view.frame = CGRect(x: 0, y: 0, width: 300, height: 100)
        if let field = view as? UITextField { field.text = "hello world" } else { (view as! UITextView).text = "hello world" }
        view.layoutIfNeeded()
        select(view, 2, 2)
        guard let placeholder = view.insertTextPlaceholder?(with: CGSize(width: 40, height: 20)) else { check(false, "\(name) makes placeholders"); continue }
        check(state(view) == "he\u{FFFC}o world 3+0", "\(name) puts a placeholder in place of the selection: \(state(view))")
        if view is UITextView { check(placeholder.rects.first?.rect.width == 40, "\(name) gives it the room asked for: \(placeholder.rects.map(\.rect))") }
        view.remove?(placeholder)
        check(state(view) == "heo world 2+0" && placeholder.rects.isEmpty, "\(name) takes it away: \(state(view))")
        view.remove?(placeholder)
        check(state(view) == "heo world 2+0", "\(name) takes it away once")
        testLeavingPlaceholder(in: view, name)
        testArchivingPlaceholder(in: view, name)
    }
}

/// Where the insertion point is once a placeholder is taken out, and the character stays found while the text changes.
@MainActor
private func testLeavingPlaceholder(in view: UIView & UITextInput, _ name: String) {
    func after(_ change: () -> Void) -> String {
        if let field = view as? UITextField { field.text = "" } else { (view as! UITextView).text = "" }
        view.insertText("ab")
        let placeholder = view.insertTextPlaceholder!(with: CGSize(width: 30, height: 10))
        change()
        view.remove?(placeholder)
        return state(view)
    }
    let found = [
        after { view.insertText("xyz") }, after { select(view, 1, 0); view.insertText("q") }, after { select(view, 1, 0) }, after { select(view, 2, 1) },
        after { view.insertText("xyz"); select(view, 1, 3) }, after { view.insertText("xyz"); select(view, 3, 2) },
        after { view.insertText("xyz"); select(view, 4, 0) }, after { view.deleteBackward() },
    ]
    check(found == ["abxyz 5+0", "aqb 3+0", "ab 2+0", "ab 2+0", "abxyz 2+0", "abxyz 2+0", "abxyz 3+0", "ab 2+0"], "\(name) leaves the insertion point: \(found)")
}

/// A text is archived and copied with a placeholder in it. A field read back has lost the character, as with any attachment's.
@MainActor
private func testArchivingPlaceholder(in view: UIView & UITextInput, _ name: String) {
    if let field = view as? UITextField { field.text = "" } else { (view as! UITextView).text = "" }
    view.insertText("ab")
    let placeholder = view.insertTextPlaceholder!(with: CGSize(width: 30, height: 10))
    let whole = view.attributedText!(in: range(view, 0, 3))
    check(whole.string == "ab\u{FFFC}" && readBack(whole)?.string == "ab\u{FFFC}", "\(name)'s text is archived with a placeholder in it")
    let keys = Set(whole.attributes(at: 2, effectiveRange: nil).keys.map(\.rawValue))
    check(keys.allSatisfy { $0.hasPrefix("NS") } && (view is UITextField || keys.contains("NSAttachment")), "\(name) marks it with nothing of its own: \(keys)")
    if let field = view as? UITextField {
        check(readBack(field)?.text == "ab", "a field is archived with one")
    } else if let view = view as? UITextView {
        check(readBack(view)?.text == "ab\u{FFFC}", "a text view is archived with one")
    }
    view.remove?(placeholder)
}
