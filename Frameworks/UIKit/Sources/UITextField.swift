import Foundation
import CoreGraphics
import UIKitPrivate

// A text field keeps its text as attributed text, edited through the
// editing model of TextInputSupport.swift, and draws it on one line in its
// text rectangle. Editing begins when it becomes first responder and ends
// when it resigns; while editing, typed changes go through the delegate and
// send the editing control events and notifications. The defaults and the
// rectangles were read from the system's text field on Mac Catalyst 27.0
// and are pinned by TextFieldTests.

/// A text field's values, in an object of their own.
final class TextFieldValues {
    var content = NSMutableAttributedString()
    /// Whether the text was last given with attributes, not as a plain string; an archive then keeps them.
    var givenAttributed = false
    var font: UIFont = .systemFont(ofSize: 17)
    var textColor: UIColor? = LabelValues.defaultColor
    /// Whether the program gave the text a color; a field read from an archive takes the archive's flag.
    var keepsTextColor = false
    var alignment = NSTextAlignment.natural
    var borderStyle = UITextField.BorderStyle.none
    var placeholder: NSAttributedString?
    var clearsOnBeginEditing = false
    var adjustsFontSize = false
    var minimumFontSize: CGFloat = 14
    weak var delegate: (any UITextFieldDelegate)?
    var background: UIImage?
    var disabledBackground: UIImage?
    var editing = false
    var allowsEditingTextAttributes = false
    var typingAttributes: [NSAttributedString.Key: Any]?
    var clearButtonMode = UITextField.ViewMode.never
    var leftView: UIView?
    var leftViewMode = UITextField.ViewMode.never
    var rightView: UIView?
    var rightViewMode = UITextField.ViewMode.never
    var inputView: UIView?
    var inputAccessoryView: UIView?
    var clearsOnInsertion = false

    /// The space a border style leaves inside the bounds around the text.
    static func insets(_ style: UITextField.BorderStyle) -> UIEdgeInsets {
        switch style {
        case .line: return UIEdgeInsets(top: 2, left: 2, bottom: 2, right: 2)
        case .bezel: return UIEdgeInsets(top: 4, left: 7, bottom: 1, right: 7)
        case .roundedRect: return UIEdgeInsets(top: 2, left: 7, bottom: 2, right: 7)
        default: return .zero
        }
    }

    /// Whether a view with a mode shows, given whether the field is editing.
    static func shows(_ mode: UITextField.ViewMode, editing: Bool) -> Bool {
        switch mode {
        case .always: return true
        case .whileEditing: return editing
        case .unlessEditing: return !editing
        default: return false
        }
    }
}

@objc @implementation
extension UITextField {
    @nonobjc final let field = TextFieldValues()
    @nonobjc final let input = TextInputValues()
    @nonobjc final let extras = TextEditingExtras()

    /// A field read from an archive: its text, look, border, side views and input traits, on top of a
    /// control's own values (see TextArchiving.swift).
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        decodeTextField(from: coder)
    }

    /// Writes the text, look, border, side views and input traits after a control's own values.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeTextField(to: coder)
    }

    /// Makes a field with an empty frame, through `initWithFrame:` so subclasses that override it are set up.
    @objc override convenience init() {
        self.init(frame: .zero)
    }

    /// Makes an empty field at a frame.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
    }

    // MARK: Text

    /// The text; setting nil empties it.
    /// QUIRK: the text is never nil, and setting text keeps the selection's place, cut to the new text; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests.
    @objc var text: String? {
        get { field.content.string }
        set {
            replaceContent(NSAttributedString(string: newValue ?? "", attributes: plainAttributes()))
            field.givenAttributed = false
        }
    }

    /// The text with its attributes; the field's font, color and alignment fill in what the attributes leave out.
    @objc var attributedText: NSAttributedString? {
        get { NSAttributedString(attributedString: field.content) }
        set {
            let filled = NSMutableAttributedString(attributedString: newValue ?? NSAttributedString())
            let defaults = defaultTextAttributes
            filled.enumerateAttributes(in: NSRange(location: 0, length: filled.length)) { attributes, range, _ in
                for (key, value) in defaults where attributes[key] == nil { filled.addAttribute(key, value: value, range: range) }
            }
            replaceContent(filled)
            field.givenAttributed = true
        }
    }

    /// The text's color.
    @objc var textColor: UIColor? {
        get { field.textColor }
        set {
            field.textColor = newValue
            field.keepsTextColor = newValue != nil
            applyToAll(.foregroundColor, newValue)
        }
    }

    /// The text's font; setting nil goes back to the system font at 17 points.
    @objc var font: UIFont? {
        get { field.font }
        set {
            field.font = newValue ?? .systemFont(ofSize: 17)
            applyToAll(.font, field.font)
            invalidateIntrinsicContentSize()
        }
    }

    /// How the text lines up across the field.
    @objc var textAlignment: NSTextAlignment {
        get { field.alignment }
        set {
            field.alignment = newValue
            if field.content.length > 0, field.content.attribute(.paragraphStyle, at: 0, effectiveRange: nil) != nil {
                applyToAll(.paragraphStyle, paragraphStyle())
            }
            setNeedsDisplay()
        }
    }

    /// The frame drawn around the field.
    @objc var borderStyle: UITextField.BorderStyle {
        get { field.borderStyle }
        set {
            field.borderStyle = newValue
            invalidateIntrinsicContentSize()
            setNeedsDisplay()
        }
    }

    /// The font, color and paragraph style the whole text takes.
    /// QUIRK: the paragraph style breaks lines by truncating the tail, and tightens before truncating; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests.
    @objc var defaultTextAttributes: [NSAttributedString.Key: Any] {
        get {
            var attributes: [NSAttributedString.Key: Any] = [.font: field.font, .paragraphStyle: paragraphStyle()]
            if let color = field.textColor { attributes[.foregroundColor] = color }
            return attributes
        }
        set {
            if let font = newValue[.font] as? UIFont { self.font = font }
            if let color = newValue[.foregroundColor] as? UIColor {
                // A color given this way does not count as one the program set (see keepsTextColor).
                let kept = field.keepsTextColor
                textColor = color
                field.keepsTextColor = kept
            }
            if let style = newValue[.paragraphStyle] as? NSParagraphStyle { textAlignment = style.alignment }
        }
    }

    /// The text shown while the field is empty.
    @objc var placeholder: String? {
        get { field.placeholder?.string }
        set {
            field.placeholder = newValue.map { NSAttributedString(string: $0, attributes: placeholderAttributes()) }
            invalidateIntrinsicContentSize()
            setNeedsDisplay()
        }
    }

    /// The placeholder with its attributes; the field's font and the placeholder's color and paragraph style fill in what they leave out.
    /// QUIRK: the attributes include a color, the paragraph style and the font; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests.
    @objc var attributedPlaceholder: NSAttributedString? {
        get { field.placeholder }
        set {
            guard let newValue else { field.placeholder = nil; invalidateIntrinsicContentSize(); setNeedsDisplay(); return }
            let filled = NSMutableAttributedString(attributedString: newValue)
            let defaults = placeholderAttributes()
            filled.enumerateAttributes(in: NSRange(location: 0, length: filled.length)) { attributes, range, _ in
                for (key, value) in defaults where attributes[key] == nil { filled.addAttribute(key, value: value, range: range) }
            }
            field.placeholder = filled
            invalidateIntrinsicContentSize()
            setNeedsDisplay()
        }
    }

    /// Whether the text is emptied when editing begins.
    @objc var clearsOnBeginEditing: Bool {
        get { field.clearsOnBeginEditing }
        set { field.clearsOnBeginEditing = newValue }
    }

    /// Whether the font shrinks so the text fits the width.
    @objc var adjustsFontSizeToFitWidth: Bool {
        get { field.adjustsFontSize }
        set { field.adjustsFontSize = newValue; setNeedsDisplay() }
    }

    /// The smallest font size the text shrinks to.
    @objc var minimumFontSize: CGFloat {
        get { field.minimumFontSize }
        set { field.minimumFontSize = newValue }
    }

    /// The delegate, which is not retained.
    @objc weak var delegate: (any UITextFieldDelegate)? {
        get { field.delegate }
        set { field.delegate = newValue }
    }

    /// An image drawn over the bounds in place of the border.
    @objc var background: UIImage? {
        get { field.background }
        set { field.background = newValue; setNeedsDisplay() }
    }

    /// The image drawn in place of the background while the field is disabled.
    @objc var disabledBackground: UIImage? {
        get { field.disabledBackground }
        set { field.disabledBackground = newValue; setNeedsDisplay() }
    }

    /// Whether the field is being edited: from becoming first responder until it resigns.
    @objc(isEditing) final func editingGetter() -> Bool { field.editing }
    @objc(editing) var isEditing: Bool { field.editing }

    /// Whether styling the text while editing is allowed.
    @objc var allowsEditingTextAttributes: Bool {
        get { field.allowsEditingTextAttributes }
        set { field.allowsEditingTextAttributes = newValue }
    }

    /// The attributes typed text takes, the default ones unless set.
    @objc var typingAttributes: [NSAttributedString.Key: Any]? {
        get { field.typingAttributes ?? defaultTextAttributes }
        set { field.typingAttributes = newValue }
    }

    /// When the clear button shows.
    @objc var clearButtonMode: UITextField.ViewMode {
        get { field.clearButtonMode }
        set { field.clearButtonMode = newValue; setNeedsLayout() }
    }

    /// A view at the leading end.
    @objc var leftView: UIView? {
        get { field.leftView }
        set {
            if field.leftView !== newValue { field.leftView?.removeFromSuperview() }
            field.leftView = newValue
            setNeedsLayout()
        }
    }

    /// When the leading view shows.
    @objc var leftViewMode: UITextField.ViewMode {
        get { field.leftViewMode }
        set { field.leftViewMode = newValue; setNeedsLayout() }
    }

    /// A view at the trailing end.
    @objc var rightView: UIView? {
        get { field.rightView }
        set {
            if field.rightView !== newValue { field.rightView?.removeFromSuperview() }
            field.rightView = newValue
            setNeedsLayout()
        }
    }

    /// When the trailing view shows.
    @objc var rightViewMode: UITextField.ViewMode {
        get { field.rightViewMode }
        set { field.rightViewMode = newValue; setNeedsLayout() }
    }

    // MARK: Rectangles

    /// The bounds.
    @objc(borderRectForBounds:) func borderRect(forBounds bounds: CGRect) -> CGRect { bounds }

    /// The bounds less the border's insets and the views and clear button that show.
    /// QUIRK: a view that shows takes its own width, with the border's inset added after a leading one and none before a trailing one; a clear button that shows ends the text three points before it; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests.
    @objc(textRectForBounds:) func textRect(forBounds bounds: CGRect) -> CGRect {
        let insets = TextFieldValues.insets(field.borderStyle)
        var minX = bounds.minX + insets.left
        var maxX = bounds.maxX - insets.right
        if showsLeftView, let left = field.leftView { minX = left.bounds.width + insets.left }
        if showsRightView, field.rightView != nil {
            maxX = rightViewRect(forBounds: bounds).minX
        } else if showsClearButton {
            maxX = clearButtonRect(forBounds: bounds).minX - 3
        }
        return CGRect(x: minX, y: bounds.minY + insets.top, width: max(maxX - minX, 0), height: max(bounds.height - insets.top - insets.bottom, 0))
    }

    /// The text rectangle, flattened to its middle line.
    /// QUIRK: the placeholder rectangle has no height and sits at the text rectangle's middle; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests.
    @objc(placeholderRectForBounds:) func placeholderRect(forBounds bounds: CGRect) -> CGRect {
        let text = textRect(forBounds: bounds)
        return CGRect(x: text.minX, y: text.midY, width: text.width, height: 0)
    }

    /// The text rectangle.
    @objc(editingRectForBounds:) func editingRect(forBounds bounds: CGRect) -> CGRect { textRect(forBounds: bounds) }

    /// A 19-point square 24 points in from the trailing edge, centered from top to bottom.
    /// QUIRK: the square's size and place do not depend on the border style; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests.
    @objc(clearButtonRectForBounds:) func clearButtonRect(forBounds bounds: CGRect) -> CGRect {
        CGRect(x: bounds.maxX - 24, y: bounds.minY + ((bounds.height - 19) / 2).rounded(.toNearestOrAwayFromZero), width: 19, height: 19)
    }

    /// The leading view's size, centered from top to bottom.
    /// QUIRK: the rectangle starts at 0, whatever the bounds' origin, and without a view it has no size and sits at the middle; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests.
    @objc(leftViewRectForBounds:) func leftViewRect(forBounds bounds: CGRect) -> CGRect {
        guard let view = field.leftView else { return CGRect(x: 0, y: bounds.midY, width: 0, height: 0) }
        let size = view.bounds.size
        return CGRect(x: 0, y: bounds.minY + (bounds.height - size.height) / 2, width: size.width, height: size.height)
    }

    /// The trailing view's size against the trailing edge, centered from top to bottom.
    @objc(rightViewRectForBounds:) func rightViewRect(forBounds bounds: CGRect) -> CGRect {
        guard let view = field.rightView else { return CGRect(x: bounds.maxX, y: bounds.midY, width: 0, height: 0) }
        let size = view.bounds.size
        return CGRect(x: bounds.maxX - size.width, y: bounds.minY + (bounds.height - size.height) / 2, width: size.width, height: size.height)
    }

    /// Draws the text on one line, truncated at its tail and centered from top to bottom in the rectangle.
    @objc(drawTextInRect:) func drawText(in rect: CGRect) {
        drawLine(field.content, in: rect)
    }

    /// Draws the placeholder on one line, centered from top to bottom on the rectangle's middle.
    @objc(drawPlaceholderInRect:) func drawPlaceholder(in rect: CGRect) {
        guard let placeholder = field.placeholder else { return }
        drawLine(placeholder, in: rect)
    }

    /// Draws the background or border, then the text, or the placeholder while the field is empty.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        let bounds = self.bounds
        if let image = (isEnabled ? nil : field.disabledBackground) ?? field.background {
            image.draw(in: borderRect(forBounds: bounds))
        } else {
            drawBorder(in: borderRect(forBounds: bounds))
        }
        if field.content.length > 0 {
            drawLine(field.content, in: field.editing ? editingRect(forBounds: bounds) : textRect(forBounds: bounds))
        } else if field.placeholder != nil {
            drawPlaceholder(in: textRect(forBounds: bounds))
        }
    }

    /// Places the views that show and takes away those that do not.
    @objc public override func layoutSubviews() {
        super.layoutSubviews()
        for (view, shows, rect) in [(field.leftView, showsLeftView, leftViewRect(forBounds: bounds)),
                                    (field.rightView, showsRightView, rightViewRect(forBounds: bounds))] {
            guard let view else { continue }
            if shows {
                if view.superview !== self { addSubview(view) }
                view.frame = rect
            } else if view.superview === self {
                view.removeFromSuperview()
            }
        }
    }

    /// The text's width and the line's height, with the border's room.
    /// QUIRK: half a point is added to the text's width, and a point and a half to the font's line height, each rounded up to a half point; a field with neither text nor placeholder is 5 points wide; a line border adds 8 points each way, a bezel 28 across and 10 down, a rounded rectangle 28 across and 8 down, to at least 34 points; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests.
    @objc public override var intrinsicContentSize: CGSize {
        func half(_ value: CGFloat) -> CGFloat { (value * 2).rounded(.up) / 2 }
        let width: CGFloat
        if field.content.length > 0 {
            width = half(SingleLineText(field.content).width + 0.5)
        } else if let placeholder = field.placeholder, placeholder.length > 0 {
            width = half(SingleLineText(placeholder).width)
        } else {
            width = 5
        }
        let height = half(field.font.lineHeight + 1.5)
        switch field.borderStyle {
        case .roundedRect: return CGSize(width: width + 28, height: max(height + 8, 34))
        case .line: return CGSize(width: width + 8, height: height + 8)
        case .bezel: return CGSize(width: width + 28, height: height + 10)
        default: return CGSize(width: width, height: height)
        }
    }

    /// The intrinsic size, whatever size is offered.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize { intrinsicContentSize }

    // MARK: Editing

    /// A view shown in place of the keyboard while the field is edited.
    @objc public override var inputView: UIView? {
        get { field.inputView }
        set { field.inputView = newValue }
    }

    /// A view shown above the keyboard while the field is edited.
    @objc public override var inputAccessoryView: UIView? {
        get { field.inputAccessoryView }
        set { field.inputAccessoryView = newValue }
    }

    /// Whether typing replaces the whole text.
    @objc var clearsOnInsertion: Bool {
        get { field.clearsOnInsertion }
        set { field.clearsOnInsertion = newValue }
    }

    /// An enabled field takes first responder, to be edited.
    @objc public override var canBecomeFirstResponder: Bool { isEnabled }

    /// Begins editing, if the delegate agrees: the field empties when it clears on beginning, and the delegate, the
    /// observers of the notification and the targets of the editing-did-begin event hear of it in that order.
    @objc public override func becomeFirstResponder() -> Bool {
        if isFirstResponder { return true }
        guard canBecomeFirstResponder, field.delegate?.textFieldShouldBeginEditing?(self) ?? true,
              super.becomeFirstResponder() else { return false }
        field.editing = true
        if field.clearsOnBeginEditing, field.content.length > 0 { text = "" }
        field.delegate?.textFieldDidBeginEditing?(self)
        NotificationCenter.default.post(name: UITextField.textDidBeginEditingNotification, object: self)
        sendActions(for: .editingDidBegin)
        setNeedsLayout()
        setNeedsDisplay()
        return true
    }

    /// Ends editing, if the delegate agrees; the delegate, the observers and the targets of the editing-did-end event hear of it.
    @objc public override func resignFirstResponder() -> Bool {
        guard field.editing else { return super.resignFirstResponder() }
        guard field.delegate?.textFieldShouldEndEditing?(self) ?? true, super.resignFirstResponder() else { return false }
        field.editing = false
        input.editing.unmarkText()
        if let delegate = field.delegate {
            if delegate.responds(to: #selector(UITextFieldDelegate.textFieldDidEndEditing(_:reason:))) {
                delegate.textFieldDidEndEditing?(self, reason: .committed)
            } else {
                delegate.textFieldDidEndEditing?(self)
            }
        }
        NotificationCenter.default.post(name: UITextField.textDidEndEditingNotification, object: self)
        sendActions(for: .editingDidEnd)
        setNeedsLayout()
        setNeedsDisplay()
        return true
    }

    // MARK: UIKeyInput

    /// Whether there is any text.
    @objc var hasText: Bool { field.content.length > 0 }

    /// Types text in place of the marked text or the selection. A line break is the Return key: while editing, the
    /// delegate is asked and the editing-did-end-on-exit event is sent.
    /// QUIRK: line breaks never enter the text, and a field that is not being edited takes text without asking its delegate; observed through the public API on Mac Catalyst 27.0, pinned by TextFieldTests.
    @objc(insertText:) func insertText(_ text: String) {
        if text.contains(where: \.isNewline) {
            if field.editing, field.delegate?.textFieldShouldReturn?(self) ?? true {
                sendActions(for: [.editingDidEndOnExit, .primaryActionTriggered])
            }
            return
        }
        let target = input.editing.marked ?? input.editing.selection
        guard mayChange(target, to: text) else { return }
        apply(input.editing.insert(text))
    }

    /// Deletes the selection, or the character before the insertion point.
    @objc func deleteBackward() {
        let target: TextSpan?
        if let mark = input.editing.marked {
            target = mark.isEmpty ? input.editing.characterSpan(extending: mark.location, forward: false) : mark
        } else {
            let selection = input.editing.selection
            target = selection.isEmpty ? input.editing.characterSpan(extending: selection.location, forward: false) : selection
        }
        guard let target, !target.isEmpty, mayChange(target, to: "") else { return }
        if let change = input.editing.deleteBackward() { apply(change) }
    }

    // MARK: Editing actions

    /// The state the standard editing actions are judged by.
    @nonobjc final var editState: TextEditState {
        TextEditState(selection: input.editing.selection, length: input.editing.length, editable: isEnabled, active: field.editing,
                      secure: input.traits.secure, pasteboardHasText: UIPasteboard.general.hasStrings)
    }

    /// QUIRK: a field that is not being edited offers only copy, and that only with a selection and when the text is
    /// not secure; observed on Mac Catalyst 27.0, pinned by TextInputTests. The standard actions follow the
    /// selection; anything else goes to UIResponder.
    @objc(canPerformAction:withSender:) public override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        if let edit = TextEditAction(selectorName: NSStringFromSelector(action)) { return editState.allows(edit) }
        return super.canPerformAction(action, withSender: sender)
    }

    /// Puts the selected text on the general pasteboard.
    @objc(copy:) public override func copy(_ sender: Any?) {
        guard editState.allows(.copy) else { return }
        UIPasteboard.general.string = input.editing.text(in: input.editing.selection)
    }

    /// Copies the selection, then deletes it.
    @objc(cut:) public override func cut(_ sender: Any?) {
        guard editState.allows(.cut) else { return }
        UIPasteboard.general.string = input.editing.text(in: input.editing.selection)
        replaceSelection(with: "")
    }

    /// Puts the pasteboard's text, on one line, in place of the selection.
    @objc(paste:) public override func paste(_ sender: Any?) {
        guard editState.allows(.paste), let text = UIPasteboard.general.string else { return }
        replaceSelection(with: singleLinePaste(text))
    }

    /// Deletes the selection.
    @objc(delete:) public override func delete(_ sender: Any?) {
        guard editState.allows(.delete) else { return }
        replaceSelection(with: "")
    }

    /// Selects the word at the insertion point, while the field is edited.
    @objc(select:) public override func select(_ sender: Any?) {
        guard field.editing, let span = TextBoundaries(units: input.editing.units).selectionSpan(at: input.editing.selection.location) else { return }
        selectSpan(span)
    }

    /// Selects the whole text, while the field is edited.
    /// QUIRK: a field that is not being edited keeps its selection; observed on Mac Catalyst 27.0, pinned by
    /// TextInputTests.
    @objc(selectAll:) public override func selectAll(_ sender: Any?) {
        guard field.editing else { return }
        selectSpan(TextSpan(location: 0, length: input.editing.length))
    }

    /// Replaces the selection, asking the delegate first.
    @nonobjc final func replaceSelection(with text: String) {
        let target = input.editing.selection
        guard mayChange(target, to: text) else { return }
        apply(input.editing.replace(target, with: text))
    }

    /// Selects a span and tells the delegate.
    @nonobjc final func selectSpan(_ span: TextSpan) {
        input.editing.select(span)
        field.delegate?.textFieldDidChangeSelection?(self)
        setNeedsDisplay()
    }

    // MARK: UITextInput

    /// The text of a range.
    @objc(textInRange:) func text(in range: UITextRange) -> String? {
        input.span(range).map { input.editing.text(in: $0) }
    }

    /// Replaces the text of a range.
    @objc(replaceRange:withText:) func replace(_ range: UITextRange, withText text: String) {
        guard let span = input.span(range) else { return }
        apply(input.editing.replace(span, with: text))
    }

    /// The selection; setting it tells the delegate.
    @objc var selectedTextRange: UITextRange? {
        get { TextSpanRange(input.editing.selection) }
        set {
            guard let newValue, let span = input.span(newValue) else { return }
            input.editing.select(span)
            field.delegate?.textFieldDidChangeSelection?(self)
            setNeedsDisplay()
        }
    }

    /// The marked text's range, or nil when nothing is marked.
    @objc var markedTextRange: UITextRange? { input.editing.marked.map(TextSpanRange.init) }

    /// The attributes marked text is drawn with.
    @objc var markedTextStyle: [NSAttributedString.Key: Any]? {
        get { input.markedTextStyle }
        set { input.markedTextStyle = newValue }
    }

    /// Puts marked text in place of the marked text or the selection.
    @objc(setMarkedText:selectedRange:) func setMarkedText(_ markedText: String?, selectedRange: NSRange) {
        let span = TextSpan(location: selectedRange.location, length: selectedRange.length)
        apply(input.editing.setMarkedText(markedText ?? "", selectedRange: span))
    }

    /// Keeps the marked text as ordinary text.
    @objc func unmarkText() {
        input.editing.unmarkText()
        setNeedsDisplay()
    }

    /// The start of the text.
    @objc var beginningOfDocument: UITextPosition { TextOffsetPosition(0) }

    /// The end of the text.
    @objc var endOfDocument: UITextPosition { TextOffsetPosition(input.editing.length) }

    /// The range between two positions.
    @objc(textRangeFromPosition:toPosition:) func textRange(from fromPosition: UITextPosition, to toPosition: UITextPosition) -> UITextRange? {
        input.range(from: fromPosition, to: toPosition)
    }

    /// The position a number of UTF-16 units away.
    @objc(positionFromPosition:offset:) func position(from position: UITextPosition, offset: Int) -> UITextPosition? {
        input.position(position, offsetBy: offset)
    }

    /// The position a number of units away in a direction.
    @objc(positionFromPosition:inDirection:offset:) func position(from position: UITextPosition, in direction: UITextLayoutDirection, offset: Int) -> UITextPosition? {
        input.position(position, in: direction, offset: offset)
    }

    /// The order of two positions.
    @objc(comparePosition:toPosition:) func compare(_ position: UITextPosition, to other: UITextPosition) -> ComparisonResult {
        input.compare(position, other)
    }

    /// The number of UTF-16 units between two positions.
    @objc(offsetFromPosition:toPosition:) func offset(from: UITextPosition, to toPosition: UITextPosition) -> Int {
        (input.offset(toPosition) ?? 0) - (input.offset(from) ?? 0)
    }

    /// The object told before and after the text or selection changes, not retained.
    @objc weak var inputDelegate: (any UITextInputDelegate)? {
        get { input.inputDelegate }
        set { input.inputDelegate = newValue }
    }

    /// A string tokenizer over the field's text.
    @objc var tokenizer: any UITextInputTokenizer { input.tokenizer(for: self) }

    /// The end of a range in a direction.
    @objc(positionWithinRange:farthestInDirection:) func position(within range: UITextRange, farthestIn direction: UITextLayoutDirection) -> UITextPosition? {
        input.farthest(in: range, direction: direction)
    }

    /// The character next to a position in a direction.
    @objc(characterRangeByExtendingPosition:inDirection:) func characterRange(byExtending position: UITextPosition, in direction: UITextLayoutDirection) -> UITextRange? {
        input.characterRange(extending: position, direction: direction)
    }

    /// Text runs left to right.
    @objc(baseWritingDirectionForPosition:inDirection:) func baseWritingDirection(for position: UITextPosition, in direction: UITextStorageDirection) -> NSWritingDirection {
        .leftToRight
    }

    /// The writing direction is not kept; text runs left to right.
    @objc(setBaseWritingDirection:forRange:) func setBaseWritingDirection(_ writingDirection: NSWritingDirection, for range: UITextRange) {}

    /// The rectangle of a range on the field's line.
    @objc(firstRectForRange:) func firstRect(for range: UITextRange) -> CGRect {
        guard let span = input.span(range) else { return .null }
        let (line, origin, height) = lineGeometry()
        let start = origin.x + line.x(at: span.location), end = origin.x + line.x(at: span.end)
        return CGRect(x: start, y: origin.y, width: end - start, height: height)
    }

    /// A two-point bar the line's height at a position.
    @objc(caretRectForPosition:) func caretRect(for position: UITextPosition) -> CGRect {
        let (line, origin, height) = lineGeometry()
        return CGRect(x: origin.x + line.x(at: input.offset(position) ?? 0), y: origin.y, width: 2, height: height)
    }

    /// The rectangle of a range, as one selection rectangle.
    @objc(selectionRectsForRange:) func selectionRects(for range: UITextRange) -> [UITextSelectionRect] {
        let rect = firstRect(for: range)
        return rect.isNull ? [] : [TextSelectionBox(rect, holdsStart: true, holdsEnd: true)]
    }

    /// The edge between characters nearest a point.
    @objc(closestPositionToPoint:) func closestPosition(to point: CGPoint) -> UITextPosition? {
        let (line, origin, _) = lineGeometry()
        return TextOffsetPosition(min(line.offset(at: point.x - origin.x), input.editing.length))
    }

    /// The edge nearest a point, kept within a range.
    @objc(closestPositionToPoint:withinRange:) func closestPosition(to point: CGPoint, within range: UITextRange) -> UITextPosition? {
        guard let span = input.span(range), let at = (closestPosition(to: point) as? TextOffsetPosition)?.offset else { return nil }
        return TextOffsetPosition(min(max(at, span.location), span.end))
    }

    /// The character at a point.
    @objc(characterRangeAtPoint:) func characterRange(at point: CGPoint) -> UITextRange? {
        guard let position = closestPosition(to: point) else { return nil }
        return input.characterRange(extending: position, direction: .right)
    }

    // MARK: UITextInputTraits

    /// How typed words are capitalized.
    @objc private var autocapitalizationType: UITextAutocapitalizationType {
        get { input.traits.autocapitalization }
        set { input.traits.autocapitalization = newValue }
    }

    /// Whether typed words are corrected.
    @objc private var autocorrectionType: UITextAutocorrectionType {
        get { input.traits.autocorrection }
        set { input.traits.autocorrection = newValue }
    }

    /// Whether spelling is checked.
    @objc private var spellCheckingType: UITextSpellCheckingType {
        get { input.traits.spellChecking }
        set { input.traits.spellChecking = newValue }
    }

    /// Whether quotes are turned into typographic ones.
    @objc private var smartQuotesType: UITextSmartQuotesType {
        get { input.traits.smartQuotes }
        set { input.traits.smartQuotes = newValue }
    }

    /// Whether double hyphens are turned into dashes.
    @objc private var smartDashesType: UITextSmartDashesType {
        get { input.traits.smartDashes }
        set { input.traits.smartDashes = newValue }
    }

    /// Whether spaces are added and removed around pasted words.
    @objc private var smartInsertDeleteType: UITextSmartInsertDeleteType {
        get { input.traits.smartInsertDelete }
        set { input.traits.smartInsertDelete = newValue }
    }

    /// The keyboard offered.
    @objc private var keyboardType: UIKeyboardType {
        get { input.traits.keyboard }
        set { input.traits.keyboard = newValue }
    }

    /// The keyboard's look.
    @objc private var keyboardAppearance: UIKeyboardAppearance {
        get { input.traits.appearance }
        set { input.traits.appearance = newValue }
    }

    /// The Return key's title.
    @objc private var returnKeyType: UIReturnKeyType {
        get { input.traits.returnKey }
        set { input.traits.returnKey = newValue }
    }

    /// Whether the Return key is off while there is no text.
    @objc private var enablesReturnKeyAutomatically: Bool {
        get { input.traits.enablesReturnKeyAutomatically }
        set { input.traits.enablesReturnKeyAutomatically = newValue }
    }

    /// Whether the text is hidden as it is typed.
    @objc(isSecureTextEntry) private func secureTextEntryGetter() -> Bool { input.traits.secure }
    @objc(setSecureTextEntry:) private func setSecureTextEntry(_ secure: Bool) {
        input.traits.secure = secure
        setNeedsDisplay()
    }

    /// The kind of content expected.
    @objc private var textContentType: UITextContentType? {
        get { input.traits.contentType }
        set { input.traits.contentType = newValue }
    }
}

extension UITextField {
    /// The font and color a plain text takes.
    @nonobjc final func plainAttributes() -> [NSAttributedString.Key: Any] {
        var attributes: [NSAttributedString.Key: Any] = [.font: field.font]
        if let color = field.textColor { attributes[.foregroundColor] = color }
        return attributes
    }

    /// The paragraph style of the default attributes.
    @nonobjc final func paragraphStyle() -> NSParagraphStyle {
        let style = NSMutableParagraphStyle()
        style.alignment = field.alignment
        style.lineBreakMode = .byTruncatingTail
        style.allowsDefaultTighteningForTruncation = true
        return style
    }

    /// The attributes the placeholder takes where it has none.
    @nonobjc final func placeholderAttributes() -> [NSAttributedString.Key: Any] {
        [.foregroundColor: UIColor(white: 0, alpha: 0.3), .paragraphStyle: paragraphStyle(), .font: field.font]
    }

    /// Sets an attribute over the whole text.
    @nonobjc final func applyToAll(_ key: NSAttributedString.Key, _ value: Any?) {
        let all = NSRange(location: 0, length: field.content.length)
        if let value { field.content.addAttribute(key, value: value, range: all) } else { field.content.removeAttribute(key, range: all) }
        setNeedsDisplay()
    }

    /// Puts in new content; the editing model keeps its selection's place, cut to the new text.
    @nonobjc final func replaceContent(_ content: NSAttributedString) {
        let selection = input.editing.selection
        field.content = NSMutableAttributedString(attributedString: content)
        input.editing.setText(content.string)
        input.editing.select(selection)
        invalidateIntrinsicContentSize()
        setNeedsDisplay()
    }

    /// Whether the delegate lets a span be replaced; it is asked only while the field is edited.
    @nonobjc final func mayChange(_ span: TextSpan, to text: String) -> Bool {
        guard field.editing else { return true }
        return field.delegate?.textField?(self, shouldChangeCharactersIn: NSRange(location: span.location, length: span.length),
                                          replacementString: text) ?? true
    }

    /// Applies a change of the editing model to the attributed text, then tells whoever listens.
    @nonobjc final func apply(_ change: TextChange) {
        let range = NSRange(location: change.replaced.location, length: change.replaced.length)
        field.content.replaceCharacters(in: range, with: NSAttributedString(string: change.inserted, attributes: typingAttributes ?? plainAttributes()))
        invalidateIntrinsicContentSize()
        setNeedsDisplay()
        if field.editing {
            sendActions(for: .editingChanged)
            NotificationCenter.default.post(name: UITextField.textDidChangeNotification, object: self)
        }
        field.delegate?.textFieldDidChangeSelection?(self)
    }

    /// Whether the clear button shows: when its mode says so and there is text.
    @nonobjc final var showsClearButton: Bool {
        field.content.length > 0 && TextFieldValues.shows(field.clearButtonMode, editing: field.editing)
    }

    @nonobjc final var showsLeftView: Bool { field.leftView != nil && TextFieldValues.shows(field.leftViewMode, editing: field.editing) }
    @nonobjc final var showsRightView: Bool { field.rightView != nil && TextFieldValues.shows(field.rightViewMode, editing: field.editing) }

    /// Where the line starts across for the alignment.
    @nonobjc final func alignedX(width: CGFloat, in rect: CGRect) -> CGFloat {
        switch field.alignment {
        case .center: return rect.minX + (rect.width - width) / 2
        case .right: return rect.maxX - width
        default: return rect.minX
        }
    }

    /// The field's line, where it starts and how tall it is.
    @nonobjc final func lineGeometry() -> (SingleLineText, CGPoint, CGFloat) {
        let rect = field.editing ? editingRect(forBounds: bounds) : textRect(forBounds: bounds)
        let line = SingleLineText(field.content)
        let height = field.font.lineHeight
        return (line, CGPoint(x: alignedX(width: line.width, in: rect), y: rect.midY - height / 2), height)
    }

    /// Draws attributed text on one line, truncated at its tail, centered from top to bottom on a rectangle.
    @nonobjc final func drawLine(_ text: NSAttributedString, in rect: CGRect) {
        let shown: NSAttributedString
        if input.traits.secure {
            shown = NSAttributedString(string: String(repeating: "\u{2022}", count: text.length), attributes: plainAttributes())
        } else {
            shown = text
        }
        let height = field.font.lineHeight
        let width = min(SingleLineText(shown).width, rect.width)
        // The field's alignment has placed the line already, so it is drawn from a point: drawing in a
        // rectangle would align it again by the paragraph style the text carries.
        shown.draw(at: CGPoint(x: alignedX(width: width, in: rect), y: rect.midY - height / 2))
    }

    /// Draws the frame of the border style.
    @nonobjc final func drawBorder(in rect: CGRect) {
        switch field.borderStyle {
        case .line:
            UIColor.black.setStroke()
            let path = UIBezierPath(rect: rect.insetBy(dx: 0.5, dy: 0.5))
            path.lineWidth = 1
            path.stroke()
        case .bezel:
            UIColor(white: 0.5, alpha: 1).setStroke()
            let path = UIBezierPath(rect: rect.insetBy(dx: 0.5, dy: 0.5))
            path.lineWidth = 1
            path.stroke()
        case .roundedRect:
            let path = UIBezierPath(roundedRect: rect.insetBy(dx: 0.5, dy: 0.5), cornerRadius: 5)
            UIColor.white.setFill()
            path.fill()
            UIColor(white: 0.8, alpha: 1).setStroke()
            path.lineWidth = 1
            path.stroke()
        default:
            break
        }
    }
}
