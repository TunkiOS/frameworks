#if os(macOS)
import Foundation
import AppKitPrivate

// NSText keeps the settings of a text view and a plain string; NSTextView
// overrides the string and the selection with its text storage's. The
// defaults were read from the system's NSText (macOS 27.0.1), pinned by
// TextViewTests: editable, selectable and rich; Helvetica 12 in the text
// color; the maximum size as wide as the frame and ten million high, the
// minimum size the frame's; vertically resizable.

let textDidChange = Notification.Name("NSTextDidChangeNotification")
let textDidBeginEditing = Notification.Name("NSTextDidBeginEditingNotification")
let textDidEndEditing = Notification.Name("NSTextDidEndEditingNotification")

@objc @implementation
extension NSText {
    private var plainString = ""
    private var plainSelection = NSRange(location: 0, length: 0)
    private weak var delegateObject: AnyObject?
    private var editableFlag = true
    private var selectableFlag = true
    private var richFlag = true
    private var importsFlag = false
    private var fieldFlag = false
    private var fontPanelFlag = true
    private var drawsFlag = true
    private var backgroundValue: NSColor? = NSColor.textBackgroundColor
    private var fontValue: NSFont? = NSFont.userFont(ofSize: 12)
    private var colorValue: NSColor? = NSColor.textColor
    private var alignmentValue = NSTextAlignment.natural
    private var directionValue = NSWritingDirection.natural
    private var maximum = NSSize(width: 0, height: 10_000_000)
    private var minimum = NSSize.zero
    private var horizontal = false
    private var vertical = true

    /// A text view of the frame; its size limits start from the frame.
    @objc(initWithFrame:) public override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        minimum = frameRect.size
        maximum = NSSize(width: frameRect.width, height: 10_000_000)
    }

    /// A text view with an empty frame.
    @objc public override convenience init() { self.init(frame: .zero) }

    /// Reads a text view from an archive: the frame and the defaults.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(frame: .zero)
        minimum = frame.size
        maximum = NSSize(width: frame.width, height: 10_000_000)
    }

    /// The text of a text view is flipped, its origin at the top left.
    @objc public override var isFlipped: Bool { true }
    /// A text view takes the keyboard focus.
    @objc public override var acceptsFirstResponder: Bool { true }

    /// The characters.
    @objc var string: String {
        get { plainString }
        set { plainString = newValue; plainSelection = NSRange(location: (newValue as NSString).length, length: 0) }
    }

    /// Replaces characters.
    @objc(replaceCharactersInRange:withString:) func replaceCharacters(in range: NSRange, with string: String) {
        let ns = plainString as NSString
        guard NSMaxRange(range) <= ns.length else { return }
        plainString = ns.replacingCharacters(in: range, with: string)
    }

    /// The delegate. A control that a field editor edits for is its delegate without adopting the protocol, as Objective-C allows, so the object is kept as it is given.
    @objc weak var delegate: (any NSTextDelegate)? {
        get { delegateObject.map { unsafeBitCast($0, to: (any NSTextDelegate).self) } }
        set { delegateObject = newValue }
    }

    /// Sets the delegate to any object, as a cell does for the control it edits.
    @nonobjc final func setDelegateObject(_ object: AnyObject?) { delegateObject = object }
    /// The delegate as it was given.
    @nonobjc final var delegateTarget: AnyObject? { delegateObject }

    @objc(editable) var isEditable: Bool { @objc(isEditable) get { editableFlag } set { editableFlag = newValue } }
    @objc(selectable) var isSelectable: Bool { @objc(isSelectable) get { selectableFlag } set { selectableFlag = newValue; if !newValue { editableFlag = false } } }
    @objc(richText) var isRichText: Bool { @objc(isRichText) get { richFlag } set { richFlag = newValue } }
    @objc var importsGraphics: Bool { get { importsFlag } set { importsFlag = newValue } }
    @objc(fieldEditor) var isFieldEditor: Bool { @objc(isFieldEditor) get { fieldFlag } set { fieldFlag = newValue } }
    @objc var usesFontPanel: Bool { get { fontPanelFlag } set { fontPanelFlag = newValue } }
    @objc var drawsBackground: Bool { get { drawsFlag } set { drawsFlag = newValue; needsDisplay = true } }
    @objc var backgroundColor: NSColor? { get { backgroundValue } set { backgroundValue = newValue; needsDisplay = true } }
    @objc(rulerVisible) var isRulerVisible: Bool { @objc(isRulerVisible) get { false } }

    /// The selected range, kept inside the text.
    @objc var selectedRange: NSRange {
        get { plainSelection }
        set {
            let total = (plainString as NSString).length
            let start = min(newValue.location, total)
            plainSelection = NSRange(location: start, length: min(newValue.length, total - start))
        }
    }

    @objc(scrollRangeToVisible:) func scrollRangeToVisible(_ range: NSRange) {}

    @objc var font: NSFont? { get { fontValue } set { fontValue = newValue; needsDisplay = true } }
    @objc var textColor: NSColor? { get { colorValue } set { colorValue = newValue; needsDisplay = true } }
    @objc var alignment: NSTextAlignment { get { alignmentValue } set { alignmentValue = newValue; needsDisplay = true } }
    @objc var baseWritingDirection: NSWritingDirection { get { directionValue } set { directionValue = newValue } }

    @objc(setTextColor:range:) func setTextColor(_ color: NSColor?, range: NSRange) { if range.length > 0 { colorValue = color } }
    @objc(setFont:range:) func setFont(_ font: NSFont, range: NSRange) { if range.length > 0 { fontValue = font } }

    @objc var maxSize: NSSize { get { maximum } set { maximum = newValue } }
    @objc var minSize: NSSize { get { minimum } set { minimum = newValue } }
    @objc(horizontallyResizable) var isHorizontallyResizable: Bool { @objc(isHorizontallyResizable) get { horizontal } set { horizontal = newValue } }
    @objc(verticallyResizable) var isVerticallyResizable: Bool { @objc(isVerticallyResizable) get { vertical } set { vertical = newValue } }
    @objc func sizeToFit() {}

    /// Puts the selected text on the general pasteboard as a string.
    @objc(copy:) func copy(_ sender: Any?) {
        let ns = string as NSString
        let range = selectedRange
        guard range.length > 0, NSMaxRange(range) <= ns.length else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(ns.substring(with: range), forType: .string)
    }

    /// Copies, then deletes.
    @objc(cut:) func cut(_ sender: Any?) { copy(sender); delete(sender) }

    /// Removes the selection.
    @objc(delete:) func delete(_ sender: Any?) {
        guard editableFlag, selectedRange.length > 0 else { return }
        let range = selectedRange
        replaceCharacters(in: range, with: "")
        selectedRange = NSRange(location: range.location, length: 0)
    }

    /// Replaces the selection with the pasteboard's string.
    @objc(paste:) func paste(_ sender: Any?) {
        guard editableFlag, let text = NSPasteboard.general.string(forType: .string) else { return }
        let range = selectedRange
        replaceCharacters(in: range, with: text)
        selectedRange = NSRange(location: range.location + (text as NSString).length, length: 0)
    }

    /// Selects everything.
    @objc(selectAll:) public override func selectAll(_ sender: Any?) { selectedRange = NSRange(location: 0, length: (string as NSString).length) }

    /// Converts the font of the text with the font manager that sent the message.
    @objc(changeFont:) func changeFont(_ sender: Any?) {
        guard let manager = sender as? NSFontManager, let current = font else { return }
        font = manager.convert(current)
    }

    @objc(alignLeft:) func alignLeft(_ sender: Any?) { alignment = .left }
    @objc(alignRight:) func alignRight(_ sender: Any?) { alignment = .right }
    @objc(alignCenter:) func alignCenter(_ sender: Any?) { alignment = .center }
}
#endif
