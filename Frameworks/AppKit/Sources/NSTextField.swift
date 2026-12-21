#if os(macOS)
import Foundation

// A text field: a control with a text cell. A field that is editable and the
// first responder is editing. There is no field editor here, so the field
// itself stays the window's first responder while it edits, and the keys it
// is given change its text directly: characters add to it (or replace all of
// it when everything is selected, as it is when editing begins), the delete
// key takes one off, return sends the action, and the delegate and observers
// hear of the first change, every change, and the end of editing.

private func post(_ name: String, from field: NSTextField, to call: (any NSTextFieldDelegate, Notification) -> Void) {
    let notification = Notification(name: Notification.Name(name), object: field, userInfo: ["NSTextMovement": NSNumber(value: 0)])
    if let delegate = field.delegate { call(delegate, notification) }
    NotificationCenter.default.post(notification)
}

@objc @implementation
extension NSTextField {
    private var fieldEditing = false
    private var fieldChanged = false
    private var fieldSelectsAll = false
    private var fieldTextBeforeEditing = ""
    private var fieldMaximumLines = 0
    private var fieldPreferredWidth: CGFloat = 0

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

    /// A field made in code is an editable, bezeled box that draws its background. Its cell is made editable, which makes it selectable.
    private func setUpField() {
        guard let cell = cell as? NSTextFieldCell else { return }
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
        set { fieldCell?.placeholderString = newValue }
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

    /// Whether the field is editing.
    @objc var _compatIsEditing: Bool { fieldEditing }

    /// The selection while editing: all of the text until the user types, then an empty range after it. Outside editing, an empty range at the start.
    @objc var _compatSelectedRange: NSRange {
        guard fieldEditing else { return NSRange(location: 0, length: 0) }
        let length = stringValue.utf16.count
        return fieldSelectsAll ? NSRange(location: 0, length: length) : NSRange(location: length, length: 0)
    }

    /// Takes the keyboard focus and selects everything.
    @objc(selectText:) func selectText(_ sender: Any?) {
        _ = window?.makeFirstResponder(self)
        if fieldEditing { fieldSelectsAll = true }
    }

    /// An editable, enabled field takes the focus.
    /// QUIRK: a field that is only selectable (a selectable label) does not accept first responder, nor does a disabled one; observed on macOS 27.0.1, pinned by TextFieldTests.
    @objc public override var acceptsFirstResponder: Bool { isEnabled && isEditable && !refusesFirstResponder }

    /// Begins editing, with everything selected, if the field is editable.
    @objc public override func becomeFirstResponder() -> Bool {
        if isEditable {
            fieldEditing = true
            fieldChanged = false
            fieldSelectsAll = true
            fieldTextBeforeEditing = stringValue
        }
        return true
    }

    /// Ends editing. If the text changed, the delegate is asked whether the value is valid, and a no keeps the focus on the field. Everyone hears that editing ended, with no text movement; and if the cell asks for it and the text changed, the action is sent.
    /// QUIRK: the end of editing is announced whether or not the text changed, and a validity question comes only after a change; observed on macOS 27.0.1 with a delegate on NSTextField, pinned by TextFieldTests.
    @objc public override func resignFirstResponder() -> Bool {
        guard fieldEditing else { return true }
        if fieldChanged, let delegate, delegate.control?(self, isValidObject: objectValue) == false { return false }
        fieldEditing = false
        fieldSelectsAll = false
        post("NSControlTextDidEndEditingNotification", from: self) { $0.controlTextDidEndEditing?($1) }
        if fieldChanged, fieldCell?.sendsActionOnEndEditing == true { _ = sendAction(action, to: target) }
        fieldChanged = false
        needsDisplay = true
        return true
    }

    /// Stops editing and puts the text back as it was when editing began; whether the field was editing.
    @objc public override func abortEditing() -> Bool {
        guard fieldEditing else { return false }
        fieldEditing = false
        fieldSelectsAll = false
        fieldChanged = false
        stringValue = fieldTextBeforeEditing
        return true
    }

    /// A change of the text by the user: the first one announces the beginning of editing, and each is announced.
    private func userChanged(to text: String) {
        if !fieldChanged {
            fieldChanged = true
            post("NSControlTextDidBeginEditingNotification", from: self) { $0.controlTextDidBeginEditing?($1) }
        }
        fieldSelectsAll = false
        stringValue = text
        post("NSControlTextDidChangeNotification", from: self) { $0.controlTextDidChange?($1) }
    }

    /// While editing: return sends the action and selects all again, delete takes the last character (or everything if all is selected), and ordinary characters are added (or replace all). Other keys go up the responder chain.
    @objc(keyDown:) public override func keyDown(with event: NSEvent) {
        guard fieldEditing, let typed = event.characters, !typed.isEmpty else {
            super.keyDown(with: event)
            return
        }
        switch typed {
        case "\r", "\u{3}":
            _ = sendAction(action, to: target)
            fieldSelectsAll = true
        case "\u{7f}", "\u{8}":
            var text = stringValue
            guard !text.isEmpty else { return }
            if fieldSelectsAll { text = "" } else { text.removeLast() }
            userChanged(to: text)
        default:
            let printable = typed.unicodeScalars.allSatisfy { $0.value >= 0x20 && !(0xF700...0xF8FF).contains($0.value) && $0.value != 0x7f }
            guard printable, !event.modifierFlags.contains(.command), !event.modifierFlags.contains(.control) else {
                super.keyDown(with: event)
                return
            }
            userChanged(to: fieldSelectsAll ? typed : stringValue + typed)
        }
    }

    /// Makes a field from an archive, with the text field cell it was archived with.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}
#endif
