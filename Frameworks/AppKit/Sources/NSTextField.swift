#if os(macOS)
import Foundation

// A text field: a control with a text cell. A field that is editable edits
// through its window's field editor: becoming first responder puts the editor
// over the text and hands it the focus, the field is the editor's delegate,
// and the field's own delegate and observers hear of the first change, every
// change and the end of editing.

@objc @implementation
extension NSTextField {
    private var fieldChanged = false
    private var fieldTextBeforeEditing = ""
    private var fieldMaximumLines = 0
    private var fieldPreferredWidth: CGFloat = 0
    private var fieldTightening = false
    private var fieldLineBreakStrategy: NSParagraphStyle.LineBreakStrategy = []
    private var fieldCompletion = true
    private var fieldCharacterPicker = false
    private var fieldBorderShape = NSControl.BorderShape.automatic
    private var fieldWritingTools = true
    private var fieldWritingToolsAffordance = false
    private var fieldPlaceholderCycle: [String] = []
    private var fieldAttributedPlaceholderCycle: [NSAttributedString] = []
    private var fieldNaturalAlignmentByDirection = false

    /// Makes an editable field with the frame.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setUpField()
    }

    /// Makes an editable field.
    @objc override init() {
        super.init()
        setUpField()
    }

    /// A field made in code is an empty, editable, bezeled box that draws its background. Its cell is made editable, which makes it selectable.
    /// QUIRK: a field made in code holds the empty string, although its cell alone would hold "Field"; observed on macOS 27.0.1, pinned by TextFieldTests.
    private func setUpField() {
        guard let cell = cell as? NSTextFieldCell else { return }
        cell.stringValue = ""
        cell.isEditable = true
        cell.isBezeled = true
        cell.drawsBackground = true
    }

    private var fieldCell: NSTextFieldCell? { cell as? NSTextFieldCell }

    /// Fields are laid out from the top.
    @objc(flipped) public override var isFlipped: Bool { @objc(isFlipped) get { true } }

    // MARK: Factories
    // The system's Swift overlay shows these as initializers; here they are plain class methods (see NSButton).

    /// A label: it shows text and nothing else, aligned by the reading direction and clipped.
    /// QUIRK: a label's line break mode is clipping (2) and it does not wrap, a wrapping label's is word wrapping and its text can be selected, and a field made with a string aligns naturally, scrolls, and sends its action when editing ends; observed on macOS 27.0.1 through NSTextField's convenience constructors, pinned by TextFieldTests. Their frames are not sized to the text here, as there is no text measuring.
    @objc(labelWithString:) class func label(string stringValue: String) -> NSTextField {
        let field = NSTextField(frame: .zero)
        field.makeLabel(stringValue, wrapping: false)
        return field
    }

    /// A label showing the attributed string.
    @objc(labelWithAttributedString:) class func label(attributedString attributedStringValue: NSAttributedString) -> NSTextField {
        let field = NSTextField(frame: .zero)
        field.makeLabel(attributedStringValue.string, wrapping: false)
        field.attributedStringValue = attributedStringValue
        return field
    }

    /// A label that wraps; its text can be selected.
    @objc(wrappingLabelWithString:) class func wrappingLabel(string stringValue: String) -> NSTextField {
        let field = NSTextField(frame: .zero)
        field.makeLabel(stringValue, wrapping: true)
        field.fieldCell?.isSelectable = true
        return field
    }

    /// An editable field holding the string.
    @objc(textFieldWithString:) class func textField(string stringValue: String) -> NSTextField {
        let field = NSTextField(frame: .zero)
        field.stringValue = stringValue
        if let cell = field.fieldCell {
            cell.alignment = .natural
            cell.lineBreakMode = .byClipping
            cell.wraps = false
            cell.isScrollable = true
            cell.sendsActionOnEndEditing = true
        }
        return field
    }

    @nonobjc private final func makeLabel(_ text: String, wrapping: Bool) {
        stringValue = text
        guard let cell = fieldCell else { return }
        cell.isEditable = false
        cell.isBezeled = false
        cell.isBordered = false
        cell.drawsBackground = false
        cell.alignment = .natural
        cell.textColor = NSColor.labelColor
        cell.lineBreakMode = wrapping ? .byWordWrapping : .byClipping
        cell.wraps = wrapping
    }

    // MARK: Settings

    /// Whether the text can be edited.
    @objc(editable) var isEditable: Bool {
        @objc(isEditable) get { fieldCell?.isEditable ?? false }
        set { fieldCell?.isEditable = newValue }
    }
    /// Whether the text can be selected.
    @objc(selectable) var isSelectable: Bool {
        @objc(isSelectable) get { fieldCell?.isSelectable ?? false }
        set { fieldCell?.isSelectable = newValue }
    }
    /// The placeholder.
    @objc var placeholderString: String? {
        get { fieldCell?.placeholderString }
        set {
            // QUIRK: a field has one placeholder at a time: setting the plain one drops the attributed one, as on the system (macOS 27.0.1), pinned by TextKitMoreTests.
            fieldCell?.placeholderAttributedString = nil
            fieldCell?.placeholderString = newValue
        }
    }
    /// The text color.
    @objc var textColor: NSColor? {
        get { fieldCell?.textColor }
        set { fieldCell?.textColor = newValue }
    }
    /// The background color.
    @objc var backgroundColor: NSColor? {
        get { fieldCell?.backgroundColor }
        set { fieldCell?.backgroundColor = newValue }
    }
    /// Whether the background is drawn.
    @objc var drawsBackground: Bool {
        get { fieldCell?.drawsBackground ?? false }
        set { fieldCell?.drawsBackground = newValue }
    }
    /// Whether the field has a bezel. A bezel and a plain border are not both there: a bezel takes the border off.
    /// QUIRK: setting isBordered, either way, takes the bezel off, and setting a bezel on takes the border off; observed on macOS 27.0.1, pinned by TextFieldTests.
    @objc(bezeled) var isBezeled: Bool {
        @objc(isBezeled) get { fieldCell?.isBezeled ?? false }
        set {
            fieldCell?.isBezeled = newValue
            if newValue { fieldCell?.isBordered = false }
            needsDisplay = true
        }
    }
    /// Whether the field has a plain border.
    @objc(bordered) var isBordered: Bool {
        @objc(isBordered) get { fieldCell?.isBordered ?? false }
        set {
            fieldCell?.isBordered = newValue
            fieldCell?.isBezeled = false
            needsDisplay = true
        }
    }
    /// The bezel style.
    @objc var bezelStyle: NSTextField.BezelStyle {
        get { fieldCell?.bezelStyle ?? .squareBezel }
        set { fieldCell?.bezelStyle = newValue }
    }
    /// The delegate; not retained.
    @objc weak var delegate: (any NSTextFieldDelegate)?
    /// The most lines shown.
    @objc var maximumNumberOfLines: Int {
        get { fieldMaximumLines }
        set { fieldMaximumLines = newValue }
    }
    /// The width lines break at.
    @objc var preferredMaxLayoutWidth: CGFloat {
        get { fieldPreferredWidth }
        set { fieldPreferredWidth = newValue }
    }

    // MARK: Editing

    /// Whether the field is editing: its window's field editor edits for it.
    @objc var _compatIsEditing: Bool { currentEditor() != nil }

    /// The field editor's selection while editing; outside editing, an empty range at the start.
    @objc var _compatSelectedRange: NSRange { currentEditor()?.selectedRange ?? NSRange(location: 0, length: 0) }

    /// The rectangle the field editor covers: the text area inside the bezel or border.
    /// QUIRK: inside a bezel the editor is inset 4 points from the sides and centred on a 16 point line, at most 4 points from the top and bottom; inside a plain border 2 from the sides, 3 from the top and 2 from the bottom; without either it covers the bounds; observed on macOS 27.0.1, pinned by TextFieldTests.
    @nonobjc final var editingFrame: NSRect {
        let area = bounds
        if isBezeled {
            let inset = min(4, max(0, ((area.height - 16) / 2).rounded(.down)))
            return NSRect(x: area.minX + 4, y: area.minY + inset, width: max(0, area.width - 8), height: max(0, area.height - 2 * inset))
        }
        if isBordered { return NSRect(x: area.minX + 2, y: area.minY + 3, width: max(0, area.width - 4), height: max(0, area.height - 5)) }
        return area
    }

    /// Puts the window's field editor over the text with all of it selected.
    @nonobjc private final func beginFieldEditing() {
        guard let window, let cell, let editor = window.fieldEditor(true, for: self) else { return }
        fieldTextBeforeEditing = stringValue
        fieldChanged = false
        cell.select(withFrame: editingFrame, in: self, editor: editor, delegate: self, start: 0, length: (stringValue as NSString).length)
    }

    /// Selects all the text: an editing field's editor selects everything, another field takes the focus, which selects everything.
    @objc(selectText:) func selectText(_ sender: Any?) {
        if let editor = currentEditor() {
            editor.selectAll(sender)
        } else if window?.firstResponder !== self {
            _ = window?.makeFirstResponder(self)
        }
    }

    /// An editable, enabled field takes the focus.
    /// QUIRK: a field that is only selectable (a selectable label) does not accept first responder, nor does a disabled one; observed on macOS 27.0.1, pinned by TextFieldTests.
    @objc public override var acceptsFirstResponder: Bool { isEnabled && isEditable && !refusesFirstResponder }

    /// Begins editing: the window's field editor is put over the text with all of it selected and becomes first responder in the field's place.
    /// QUIRK: after makeFirstResponder: with a text field the window's first responder is the field editor, a text view whose delegate is the field; observed on macOS 27.0.1, pinned by TextFieldTests.
    @objc public override func becomeFirstResponder() -> Bool {
        if isSelectable { beginFieldEditing() }
        return true
    }

    /// Stops editing and puts the text back as it was when editing began, without telling the delegate; whether the field was editing. The window becomes first responder.
    /// QUIRK: aborting tells no one and leaves the window as its own first responder; observed on macOS 27.0.1, pinned by TextFieldTests.
    @objc public override func abortEditing() -> Bool {
        guard let editor = currentEditor() else { return false }
        stringValue = fieldTextBeforeEditing
        fieldChanged = false
        cell?.endEditing(editor)
        return true
    }

    /// Takes the field editor's text as the value.
    @objc public override func validateEditing() {
        guard let editor = currentEditor() else { return }
        if stringValue != editor.string { stringValue = editor.string }
    }

    /// Posts a control text notification with the field editor, to the delegate and the notification center.
    @nonobjc private final func post(_ name: String, editor: NSText?, movement: Int? = nil, to call: (any NSTextFieldDelegate, Notification) -> Void) {
        var info: [String: Any] = [:]
        if let editor { info["NSFieldEditor"] = editor }
        if let movement { info["NSTextMovement"] = NSNumber(value: movement) }
        let notification = Notification(name: Notification.Name(name), object: self, userInfo: info)
        if let delegate { call(delegate, notification) }
        NotificationCenter.default.post(notification)
    }

    /// Whether the field editor may begin a change: the delegate is asked.
    @objc(textShouldBeginEditing:) func textShouldBeginEditing(_ textObject: NSText) -> Bool {
        delegate?.control?(self, textShouldBeginEditing: textObject) ?? true
    }

    /// The first change: the delegate and observers hear that editing began.
    @objc(textDidBeginEditing:) func textDidBeginEditing(_ notification: Notification) {
        fieldChanged = true
        post("NSControlTextDidBeginEditingNotification", editor: notification.object as? NSText) { $0.controlTextDidBeginEditing?($1) }
    }

    /// A change: the value follows the editor's text, the delegate and observers hear of it, and a continuous field sends its action.
    @objc(textDidChange:) func textDidChange(_ notification: Notification) {
        let editor = notification.object as? NSText
        if let editor { stringValue = editor.string }
        BindingTable.pushValue(of: self, continuously: true)
        post("NSControlTextDidChangeNotification", editor: editor) { $0.controlTextDidChange?($1) }
        if isContinuous { _ = sendAction(action, to: target) }
    }

    /// Whether editing may end after a change: the delegate is asked whether the value is valid, then whether editing may end.
    /// QUIRK: control:isValidObject: comes before control:textShouldEndEditing:, with the edited string as the object; observed on macOS 27.0.1, pinned by TextFieldTests.
    @objc(textShouldEndEditing:) func textShouldEndEditing(_ textObject: NSText) -> Bool {
        if delegate?.control?(self, isValidObject: textObject.string) == false { return false }
        return delegate?.control?(self, textShouldEndEditing: textObject) ?? true
    }

    /// Editing ended: the value is taken, the editor leaves, the delegate and observers hear of it with the movement, and the action is sent after return, or after a change when the cell asks for that. Return, tab and backtab go on editing the field, as there is no key view loop to move along.
    /// QUIRK: return sends the action whether or not the text changed, and leaves the field editing with all its text selected; a tab with no next key view does the same without the action; observed on macOS 27.0.1, pinned by TextFieldTests.
    @objc(textDidEndEditing:) func textDidEndEditing(_ notification: Notification) {
        let editor = notification.object as? NSText
        let movement = (notification.userInfo?["NSTextMovement"] as? NSNumber)?.intValue ?? TextMovement.other
        if let editor {
            if stringValue != editor.string { stringValue = editor.string }
            cell?.endEditing(editor)
        }
        let changed = fieldChanged
        fieldChanged = false
        if changed { BindingTable.pushValue(of: self) }
        post("NSControlTextDidEndEditingNotification", editor: editor, movement: movement) { $0.controlTextDidEndEditing?($1) }
        if movement == TextMovement.return || (changed && cell?.sendsActionOnEndEditing == true) { _ = sendAction(action, to: target) }
        if [TextMovement.return, TextMovement.tab, TextMovement.backtab].contains(movement), window != nil { beginFieldEditing() }
    }

    /// Lets the delegate take a command of the field editor first.
    @objc(textView:doCommandBySelector:) func textView(_ textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
        delegate?.control?(self, textView: textView, doCommandBy: commandSelector) ?? false
    }

    // MARK: Text settings

    @objc var borderShape: NSControl.BorderShape { get { fieldBorderShape } set { fieldBorderShape = newValue } }
    @objc var allowsWritingTools: Bool { get { fieldWritingTools } set { fieldWritingTools = newValue } }
    @objc var allowsWritingToolsAffordance: Bool { get { fieldWritingToolsAffordance } set { fieldWritingToolsAffordance = newValue } }
    @objc var resolvesNaturalAlignmentWithBaseWritingDirection: Bool { get { fieldNaturalAlignmentByDirection } set { fieldNaturalAlignmentByDirection = newValue } }

    /// QUIRK: the list follows the placeholder string: the strings set while it is still their first, the placeholder alone once it is set
    /// apart, and none when it is nil, as on the system (macOS 27.0.1), pinned by TextKitMoreTests.
    @objc var placeholderStrings: [String] {
        get {
            guard let current = placeholderString else { return [] }
            return fieldPlaceholderCycle.first == current ? fieldPlaceholderCycle : [current]
        }
        set {
            fieldPlaceholderCycle = newValue
            placeholderString = newValue.first
        }
    }

    /// QUIRK: as with the strings, the list follows the attributed placeholder, as on the system (macOS 27.0.1), pinned by TextKitMoreTests.
    @objc var placeholderAttributedStrings: [NSAttributedString] {
        get {
            guard let current = placeholderAttributedString else { return [] }
            return fieldAttributedPlaceholderCycle.first.map { $0.isEqual(to: current) } == true ? fieldAttributedPlaceholderCycle : [current]
        }
        set {
            fieldAttributedPlaceholderCycle = newValue
            placeholderAttributedString = newValue.first
        }
    }

    /// The cell's attributed placeholder.
    @objc var placeholderAttributedString: NSAttributedString? {
        get { fieldCell?.placeholderAttributedString }
        set {
            // QUIRK: setting the attributed one drops the plain one, as on the system (macOS 27.0.1), pinned by TextKitMoreTests.
            fieldCell?.placeholderString = nil
            fieldCell?.placeholderAttributedString = newValue
        }
    }
    /// Whether the text may be tightened before truncating; kept for the program to read back.
    @objc var allowsDefaultTighteningForTruncation: Bool {
        get { fieldTightening }
        set { fieldTightening = newValue }
    }
    /// How lines break; kept for the program to read back.
    @objc var lineBreakStrategy: NSParagraphStyle.LineBreakStrategy {
        get { fieldLineBreakStrategy }
        set { fieldLineBreakStrategy = newValue }
    }
    /// Whether completions are offered; none are offered here, the setting is kept.
    /// QUIRK: yes by default; observed on macOS 27.0.1, pinned by TextKitTests.
    @objc(automaticTextCompletionEnabled) var isAutomaticTextCompletionEnabled: Bool {
        @objc(isAutomaticTextCompletionEnabled) get { fieldCompletion }
        set { fieldCompletion = newValue }
    }
    /// Whether a character picker is offered; there is no touch bar here, the setting is kept.
    @objc var allowsCharacterPickerTouchBarItem: Bool {
        get { fieldCharacterPicker }
        set { fieldCharacterPicker = newValue }
    }
    /// The cell's setting.
    @objc var allowsEditingTextAttributes: Bool {
        get { cell?.allowsEditingTextAttributes ?? false }
        set { cell?.allowsEditingTextAttributes = newValue }
    }
    /// The cell's setting.
    @objc var importsGraphics: Bool {
        get { cell?.importsGraphics ?? false }
        set { cell?.importsGraphics = newValue }
    }

    /// Makes a field from an archive, with the text field cell it was archived with.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        applyArchivedTextFieldLayout(coder)
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) open override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeTextFieldState(coder)
    }
}
#endif
