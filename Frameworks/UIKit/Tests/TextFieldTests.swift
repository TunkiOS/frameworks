import Foundation
import UIKit

// Text fields and text views. Expected values were recorded by running the
// same calls against the system's UIKit on Mac Catalyst (Darwin 27.0);
// values marked QUIRK are ones the documentation does not give. The editing
// flow follows the order the documentation gives for the delegates; it runs
// only where a view can become first responder outside a window, which the
// system's views cannot without a running application.

func runTextFieldTests() {
    runTextFieldDefaultTests()
    runTextFieldRectTests()
    runTextFieldEditingTests()
    runTextViewTests()
}

private final class SubclassedField: UITextField {
    var madeWithFrame = false
    override init(frame: CGRect) {
        super.init(frame: frame)
        madeWithFrame = true
    }
    required init?(coder: NSCoder) { nil }
}

private func offset(_ input: UITextInput, _ position: UITextPosition?) -> Int {
    position.map { input.offset(from: input.beginningOfDocument, to: $0) } ?? -1
}

private func runTextFieldDefaultTests() {
    let field = UITextField()
    check(field.frame == .zero, "a field made with init has an empty frame")
    check(((SubclassedField.self as NSObject.Type).init() as? SubclassedField)?.madeWithFrame == true, "init goes through initWithFrame:")
    check(field.text == "" && field.attributedText?.string == "", "QUIRK: the text of a new field is empty, not nil")
    check(field.font?.pointSize == 17 && field.textAlignment == .natural && field.borderStyle == .none, "QUIRK: the system font at 17 points, natural alignment, no border")
    check(field.textColor != nil && field.placeholder == nil && field.attributedPlaceholder == nil && !field.isEditing, "a color, no placeholder, not editing")
    check(!field.clearsOnBeginEditing && !field.adjustsFontSizeToFitWidth && field.minimumFontSize == 14, "QUIRK: the minimum font size is 14")
    check(field.clearButtonMode == .never && field.leftViewMode == .never && field.rightViewMode == .never, "views never show")
    check(field.canBecomeFirstResponder && !field.hasText && field.isUserInteractionEnabled && field.backgroundColor == nil, "a field takes first responder and has no background")
    let defaults = field.defaultTextAttributes
    check(Set(defaults.keys.map(\.rawValue)) == ["NSFont", "NSColor", "NSParagraphStyle"], "QUIRK: the default attributes are the font, color and paragraph style")
    let style = defaults[.paragraphStyle] as? NSParagraphStyle
    check(style?.lineBreakMode == .byTruncatingTail && style?.allowsDefaultTighteningForTruncation == true, "QUIRK: the paragraph style truncates the tail and tightens")
    check(offset(field, field.selectedTextRange?.start) == 0 && offset(field, field.endOfDocument) == 0, "the selection starts at 0: \(offset(field, field.selectedTextRange?.start)) \(offset(field, field.endOfDocument)) \(String(describing: field.selectedTextRange))")

    field.text = "Hello"
    check(offset(field, field.selectedTextRange?.start) == 0, "QUIRK: setting text keeps the selection where it was")
    check(Set(field.attributedText!.attributes(at: 0, effectiveRange: nil).keys.map(\.rawValue)) == ["NSFont", "NSColor"], "QUIRK: set text takes the font and color")
    field.text = nil
    check(field.text == "", "QUIRK: setting nil empties the text")
    field.placeholder = "Name"
    let placeholderKeys = Set(field.attributedPlaceholder!.attributes(at: 0, effectiveRange: nil).keys.map(\.rawValue))
    check(placeholderKeys.isSuperset(of: ["NSColor", "NSParagraphStyle", "NSFont"]), "QUIRK: the placeholder takes a color, the paragraph style and the font")
    field.text = "abc"
    field.insertText("d")
    check(field.text == "dabc" && offset(field, field.selectedTextRange?.start) == 1, "text goes in at the selection")
    field.deleteBackward()
    check(field.text == "abc", "deleting backward removes the character before the insertion point")
    field.setMarkedText("ka", selectedRange: NSRange(location: 2, length: 0))
    check(field.text == "kaabc" && field.markedTextRange != nil, "marked text goes in")
    field.unmarkText()
    check(field.text == "kaabc" && field.markedTextRange == nil, "unmarking keeps the text")
    field.insertText("\n")
    check(field.text == "kaabc", "QUIRK: a line break does not enter the text")

    field.font = UIFont(name: "Helvetica", size: 12)
    check((field.defaultTextAttributes[.font] as? UIFont)?.pointSize == 12, "the font is in the default attributes")
    field.attributedText = NSAttributedString(string: "Hi", attributes: [.kern: 2])
    check(Set(field.attributedText!.attributes(at: 0, effectiveRange: nil).keys.map(\.rawValue)) == ["NSColor", "NSFont", "NSKern", "NSParagraphStyle"] && field.text == "Hi",
          "QUIRK: attributed text gets the default attributes it lacks")

    let sized = UITextField(frame: CGRect(x: 0, y: 0, width: 100, height: 30))
    func half(_ value: CGFloat) -> CGFloat { (value * 2).rounded(.up) / 2 }
    let height = half(sized.font!.lineHeight + 1.5)
    check(sized.intrinsicContentSize == CGSize(width: 5, height: 21.5), "QUIRK: an empty field is as wide as a space, taken up to a whole point, and 21.5 high: \(sized.intrinsicContentSize)")
    for text in ["Hello", "W", "Hello world"] {
        sized.text = text
        let width = (text as NSString).size(withAttributes: [.font: sized.font!]).width.rounded(.up)
        sized.borderStyle = .none
        check(sized.intrinsicContentSize == CGSize(width: width, height: height) && sized.sizeThatFits(.zero) == sized.intrinsicContentSize,
              "QUIRK: the text's width, taken up to a whole point: \(sized.intrinsicContentSize)")
        sized.borderStyle = .line
        check(sized.intrinsicContentSize == CGSize(width: width + 8, height: height + 8), "QUIRK: a line border adds 8 points each way")
        sized.borderStyle = .bezel
        check(sized.intrinsicContentSize == CGSize(width: width + 28, height: height + 10), "QUIRK: a bezel adds 28 across and 10 down")
        sized.borderStyle = .roundedRect
        check(sized.intrinsicContentSize == CGSize(width: width + 28, height: max(height + 8, 34)), "QUIRK: a rounded rectangle adds 28 across and is at least 34 high")
    }
    sized.borderStyle = .none
    sized.text = ""
    sized.placeholder = "Placeholder"
    let placeholderWidth = half(("Placeholder" as NSString).size(withAttributes: [.font: sized.font!]).width)
    check(sized.intrinsicContentSize.width == placeholderWidth, "QUIRK: an empty field is as wide as its placeholder")
}

private func runTextFieldRectTests() {
    let field = UITextField()
    let bounds = CGRect(x: 0, y: 0, width: 200, height: 40)
    let expected: [(UITextField.BorderStyle, CGRect, CGRect)] = [
        (.none, CGRect(x: 0, y: 0, width: 200, height: 40), CGRect(x: 0, y: 20, width: 200, height: 0)),
        (.line, CGRect(x: 2, y: 2, width: 196, height: 36), CGRect(x: 2, y: 20, width: 196, height: 0)),
        (.bezel, CGRect(x: 7, y: 4, width: 186, height: 35), CGRect(x: 7, y: 21.5, width: 186, height: 0)),
        (.roundedRect, CGRect(x: 7, y: 2, width: 186, height: 36), CGRect(x: 7, y: 20, width: 186, height: 0)),
    ]
    for (style, text, placeholder) in expected {
        field.borderStyle = style
        check(field.borderRect(forBounds: bounds) == bounds && field.textRect(forBounds: bounds) == text && field.editingRect(forBounds: bounds) == text,
              "QUIRK: the text rectangle of border style \(style.rawValue): \(field.textRect(forBounds: bounds))")
        check(field.placeholderRect(forBounds: bounds) == placeholder, "QUIRK: the placeholder rectangle of border style \(style.rawValue)")
        check(field.clearButtonRect(forBounds: bounds) == CGRect(x: 176, y: 11, width: 19, height: 19), "QUIRK: the clear button of border style \(style.rawValue)")
        check(field.leftViewRect(forBounds: bounds) == CGRect(x: 0, y: 20, width: 0, height: 0) && field.rightViewRect(forBounds: bounds) == CGRect(x: 200, y: 20, width: 0, height: 0),
              "QUIRK: without views their rectangles are empty, at the middle of the edges")
    }
    field.borderStyle = .none
    field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 10))
    field.rightView = UIView(frame: CGRect(x: 0, y: 0, width: 30, height: 12))
    check(field.textRect(forBounds: bounds) == bounds, "views that never show leave the text alone")
    check(field.leftViewRect(forBounds: bounds) == CGRect(x: 0, y: 15, width: 20, height: 10) && field.rightViewRect(forBounds: bounds) == CGRect(x: 170, y: 14, width: 30, height: 12),
          "views are centered against their edges")
    field.leftViewMode = .always
    field.rightViewMode = .always
    check(field.textRect(forBounds: bounds) == CGRect(x: 20, y: 0, width: 150, height: 40), "views that show narrow the text")
    field.borderStyle = .roundedRect
    check(field.textRect(forBounds: bounds) == CGRect(x: 27, y: 2, width: 143, height: 36), "QUIRK: the border's inset goes after the leading view only")
    field.borderStyle = .line
    check(field.textRect(forBounds: bounds) == CGRect(x: 22, y: 2, width: 148, height: 36), "QUIRK: the same for a line border")
    field.borderStyle = .none
    field.leftViewMode = .whileEditing
    field.rightViewMode = .unlessEditing
    check(field.textRect(forBounds: bounds) == CGRect(x: 0, y: 0, width: 170, height: 40), "views show by their modes")
    field.leftView = nil
    field.rightView = nil
    field.clearButtonMode = .always
    field.text = "x"
    check(field.textRect(forBounds: bounds) == CGRect(x: 0, y: 0, width: 173, height: 40), "QUIRK: a clear button that shows ends the text three points before it")
    field.text = ""
    check(field.textRect(forBounds: bounds) == bounds, "QUIRK: the clear button does not show without text")
    let moved = CGRect(x: 10, y: 5, width: 100, height: 21)
    field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 10))
    check(field.clearButtonRect(forBounds: moved) == CGRect(x: 86, y: 6, width: 19, height: 19), "the clear button follows the bounds")
    check(field.leftViewRect(forBounds: moved) == CGRect(x: 0, y: 10.5, width: 20, height: 10), "QUIRK: the leading view starts at 0 whatever the bounds' origin")
}

private final class FieldDelegate: NSObject, UITextFieldDelegate {
    var log: [String] = []
    var allowEnd = true
    func textFieldShouldBeginEditing(_ t: UITextField) -> Bool { log.append("shouldBegin"); return true }
    func textFieldDidBeginEditing(_ t: UITextField) { log.append("didBegin \(t.isEditing)") }
    func textFieldShouldEndEditing(_ t: UITextField) -> Bool { log.append("shouldEnd"); return allowEnd }
    func textFieldDidEndEditing(_ t: UITextField, reason: UITextField.DidEndEditingReason) { log.append("didEnd \(reason.rawValue) \(t.isEditing)") }
    func textField(_ t: UITextField, shouldChangeCharactersIn r: NSRange, replacementString s: String) -> Bool { log.append("change \(r.location),\(r.length) '\(s)'"); return s != "!" }
    func textFieldDidChangeSelection(_ t: UITextField) { log.append("selection") }
    func textFieldShouldReturn(_ t: UITextField) -> Bool { log.append("return"); return true }
}

private final class EventTarget: NSObject {
    let delegate: FieldDelegate
    init(_ delegate: FieldDelegate) { self.delegate = delegate }
    @objc func begin() { delegate.log.append("event begin") }
    @objc func changed() { delegate.log.append("event changed") }
    @objc func end() { delegate.log.append("event end") }
    @objc func exit() { delegate.log.append("event exit") }
}

private func runTextFieldEditingTests() {
    let field = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 30))
    let delegate = FieldDelegate()
    field.delegate = delegate
    field.text = "ab"
    field.insertText("c")
    check(field.text == "cab" && delegate.log == ["selection"], "QUIRK: a field that is not edited takes text without asking its delegate")
    delegate.log = []
    let target = EventTarget(delegate)
    field.addTarget(target, action: #selector(EventTarget.begin), for: .editingDidBegin)
    field.addTarget(target, action: #selector(EventTarget.changed), for: .editingChanged)
    field.addTarget(target, action: #selector(EventTarget.end), for: .editingDidEnd)
    field.addTarget(target, action: #selector(EventTarget.exit), for: .editingDidEndOnExit)
    let observer = NotificationCenter.default.addObserver(forName: nil, object: field, queue: nil) { note in
        if note.name.rawValue.hasPrefix("UITextField") { delegate.log.append(note.name.rawValue) }
    }
    defer { NotificationCenter.default.removeObserver(observer) }
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    window.addSubview(field)
    window.makeKeyAndVisible()
    defer { window.isHidden = true }
    guard field.becomeFirstResponder() else { return }
    check(field.isEditing && delegate.log == ["shouldBegin", "didBegin true", "UITextFieldTextDidBeginEditingNotification", "event begin"],
          "editing begins after the delegate agrees: \(delegate.log)")
    delegate.log = []
    typeKeys("!")
    check(field.text == "cab" && delegate.log == ["change 1,0 '!'"], "the delegate can refuse a change")
    delegate.log = []
    typeKeys("d")
    check(field.text == "cdab" && delegate.log == ["change 1,0 'd'", "selection", "event changed", "UITextFieldTextDidChangeNotification"],
          "a change while editing is asked for, then sent: \(delegate.log)")
    delegate.log = []
    typeKeys("<")
    check(field.text == "cab" && delegate.log.first == "change 1,1 ''", "deleting asks for the character's range")
    delegate.log = []
    typeKeys("\n")
    check(field.text == "cab" && delegate.log == ["return", "event exit"], "Return asks the delegate and sends the exit event: \(delegate.log)")
    delegate.log = []
    delegate.allowEnd = false
    check(!field.resignFirstResponder() && field.isEditing, "the delegate can keep editing going")
    delegate.allowEnd = true
    delegate.log = []
    check(field.resignFirstResponder() && !field.isEditing, "editing ends")
    check(delegate.log == ["shouldEnd", "didEnd 0 false", "UITextFieldTextDidEndEditingNotification", "event end"], "the end is told in order: \(delegate.log)")
    field.clearsOnBeginEditing = true
    _ = field.becomeFirstResponder()
    check(field.text == "", "a field that clears on beginning empties")
    _ = field.resignFirstResponder()
}

private final class ViewDelegate: NSObject, UITextViewDelegate {
    var log: [String] = []
    func textViewShouldBeginEditing(_ t: UITextView) -> Bool { log.append("shouldBegin"); return true }
    func textViewDidBeginEditing(_ t: UITextView) { log.append("didBegin") }
    func textViewShouldEndEditing(_ t: UITextView) -> Bool { log.append("shouldEnd"); return true }
    func textViewDidEndEditing(_ t: UITextView) { log.append("didEnd") }
    func textView(_ t: UITextView, shouldChangeTextIn r: NSRange, replacementText s: String) -> Bool { log.append("change \(r.location),\(r.length) '\(s)'"); return s != "!" }
    func textViewDidChange(_ t: UITextView) { log.append("didChange") }
}

private func runTextViewTests() {
    let view = UITextView()
    check(view.frame == .zero && view.text == "" && view.font == nil && view.textColor != nil, "QUIRK: a new text view is empty, with no font and a color")
    check(view.isEditable && view.isSelectable && view.selectedRange == NSRange(location: 0, length: 0) && view.textAlignment == .natural, "editable, selectable, selection at 0")
    let inset = view.textContainerInset
    check(inset.top == 8 && inset.left == 0 && inset.bottom == 8 && inset.right == 0 && view.textContainer.lineFragmentPadding == 5, "QUIRK: eight points above and below, five of padding")
    check(view.textContainer.size.height == .greatestFiniteMagnitude && view.textLayoutManager != nil && view.backgroundColor != nil, "QUIRK: a tall container, TextKit 2, a background")
    check(Set(view.typingAttributes.keys.map(\.rawValue)) == ["NSColor"] && Set(view.linkTextAttributes.keys.map(\.rawValue)) == ["NSColor"], "QUIRK: typing and link attributes are a color")
    check(view.borderStyle == .none && !view.usesStandardTextScaling, "no border, no standard scaling")
    view.text = "Hello\nworld"
    check(view.selectedRange == NSRange(location: 11, length: 0) && view.textStorage.length == 11, "setting text puts the insertion point at its end")
    check(Set(view.attributedText.attributes(at: 0, effectiveRange: nil).keys.map(\.rawValue)) == ["NSColor"], "QUIRK: the text takes only the color while no font is set: \(view.attributedText.attributes(at: 0, effectiveRange: nil).keys.map(\.rawValue))")
    view.text = nil
    check(view.text == "", "setting nil empties the text")

    let framed = UITextView(frame: CGRect(x: 0, y: 0, width: 100, height: 50), textContainer: nil)
    check(framed.textContainer.size.width == 100 && framed.textContainer.widthTracksTextView && !framed.textContainer.heightTracksTextView, "QUIRK: the container is as wide as the frame and follows its width")
    _ = framed.layoutManager
    check(framed.textLayoutManager == nil && framed.textContainer.layoutManager != nil && framed.textStorage.layoutManagers.count == 1, "QUIRK: asking for TextKit 1 leaves TextKit 2")
    check(UITextView(usingTextLayoutManager: false).textLayoutManager == nil, "a view made for TextKit 1 has no TextKit 2 layout manager")
    framed.text = "abc"
    framed.selectedRange = NSRange(location: 1, length: 1)
    framed.insertText("X")
    check(framed.text == "aXc" && framed.selectedRange == NSRange(location: 2, length: 0), "typing replaces the selection")
    framed.font = UIFont.systemFont(ofSize: 20)
    check(Set(framed.textStorage.attributes(at: 0, effectiveRange: nil).keys.map(\.rawValue)) == ["NSColor", "NSFont"], "setting the font sets it over the text")
    framed.selectedRange = NSRange(location: 2, length: 3)
    check(framed.selectedRange == NSRange(location: 2, length: 1), "a selection is cut to the text")
    framed.attributedText = nil
    check(framed.text == "", "setting nil attributed text empties it")

    let sizing = UITextView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    check(sizing.sizeThatFits(CGSize(width: 100, height: 0)) == CGSize(width: 0, height: 30), "QUIRK: an empty view fits in no width and one line")
    sizing.text = "Hello world"
    let fits = sizing.sizeThatFits(CGSize(width: 100, height: 0))
    check(fits.height == 30 && fits.width > 10 && fits.width < 100, "one line of text fits on one line: \(fits)")

    let edited = UITextView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
    let delegate = ViewDelegate()
    edited.delegate = delegate
    edited.text = "ab"
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    window.addSubview(edited)
    window.makeKeyAndVisible()
    defer { window.isHidden = true }
    guard edited.becomeFirstResponder() else { return }
    check(delegate.log == ["shouldBegin", "didBegin"], "editing begins after the delegate agrees")
    delegate.log = []
    typeKeys("!")
    typeKeys("\n")
    check(edited.text == "ab\n" && delegate.log == ["change 2,0 '!'", "change 2,0 '\n'", "didChange"], "line breaks enter a text view: \(delegate.log)")
    check(edited.caretRect(for: edited.endOfDocument).minY > edited.caretRect(for: edited.beginningOfDocument).minY, "the caret after a line break is on the next line")
    delegate.log = []
    check(edited.resignFirstResponder() && delegate.log == ["shouldEnd", "didEnd"], "editing ends after the delegate agrees")
}
