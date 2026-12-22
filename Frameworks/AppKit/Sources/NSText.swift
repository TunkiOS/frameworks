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
/// The key of the superscript level in attributed text.
private let superscriptKey = NSAttributedString.Key("NSSuperScript")

@objc @implementation
extension NSText {
    private var plainString = ""
    private var plainSelection = NSRange(location: 0, length: 0)
    /// The delegate as it was given; read and set through `delegate` (UnretainedReferences.m).
    @objc(_compatTextDelegate) private weak var delegateObject: AnyObject?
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

    /// Sets the delegate to any object, as a cell does for the control it edits.
    @nonobjc final func setDelegateObject(_ object: AnyObject?) { delegateObject = object }
    /// The delegate as it was given.
    @nonobjc final var delegateTarget: AnyObject? { delegateObject }

    @objc(editable) var isEditable: Bool { @objc(isEditable) get { editableFlag } set { editableFlag = newValue } }
    @objc(selectable) var isSelectable: Bool { @objc(isSelectable) get { selectableFlag } set { selectableFlag = newValue; if !newValue { editableFlag = false } } }
    @objc(richText) var isRichText: Bool {
        @objc(isRichText) get { richFlag }
        set {
            richFlag = newValue
            if !newValue { importsFlag = false }
        }
    }
    @objc var importsGraphics: Bool {
        get { importsFlag }
        set {
            importsFlag = newValue
            if newValue { richFlag = true }
        }
    }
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

    /// Aligns the text to the left.
    @objc(alignLeft:) func alignLeft(_ sender: Any?) { alignment = .left }
    @objc(alignRight:) func alignRight(_ sender: Any?) { alignment = .right }
    @objc(alignCenter:) func alignCenter(_ sender: Any?) { alignment = .center }

    // MARK: Documents

    /// The text with its attributes: a text view's storage, or the plain string in the view's font and color.
    @nonobjc final var attributedContents: NSAttributedString {
        if let storage = (self as? NSTextView)?.textStorage { return storage }
        var attributes: [NSAttributedString.Key: Any] = [:]
        if let fontValue { attributes[.font] = fontValue }
        if let colorValue { attributes[.foregroundColor] = colorValue }
        return NSAttributedString(string: plainString, attributes: attributes)
    }

    /// Puts attributed text in place of the range, keeping its attributes where the view holds them, and selects the end of it.
    @nonobjc private final func replace(_ range: NSRange, withText text: NSAttributedString) {
        if let storage = (self as? NSTextView)?.textStorage {
            storage.replaceCharacters(in: range, with: text)
        } else {
            replaceCharacters(in: range, with: text.string)
        }
        selectedRange = NSRange(location: range.location + text.length, length: 0)
    }

    @objc(replaceCharactersInRange:withRTF:) func replaceCharacters(in range: NSRange, withRTF rtfData: Data) {
        guard let text = try? TextDocuments.read(rtfData, options: [:]).0 else { return }
        replace(range, withText: text)
    }

    @objc(replaceCharactersInRange:withRTFD:) func replaceCharacters(in range: NSRange, withRTFD rtfdData: Data) {
        guard let text = try? TextDocuments.read(rtfdData, options: [:]).0 else { return }
        replace(range, withText: text)
    }

    @objc(RTFFromRange:) func rtf(from range: NSRange) -> Data? {
        let text = attributedContents
        guard NSMaxRange(range) <= text.length else { return nil }
        return text.rtf(from: range, documentAttributes: [:])
    }

    @objc(RTFDFromRange:) func rtfd(from range: NSRange) -> Data? {
        let text = attributedContents
        guard NSMaxRange(range) <= text.length else { return nil }
        return text.rtfd(from: range, documentAttributes: [:])
    }

    @objc(writeRTFDToFile:atomically:) func writeRTFD(toFile path: String, atomically flag: Bool) -> Bool {
        let text = attributedContents
        guard let wrapper = text.rtfdFileWrapper(from: NSRange(location: 0, length: text.length), documentAttributes: [:]) else { return false }
        do {
            try wrapper.write(to: URL(fileURLWithPath: path), options: flag ? .atomic : [], originalContentsURL: nil)
            return true
        } catch {
            return false
        }
    }

    @objc(readRTFDFromFile:) func readRTFD(fromFile path: String) -> Bool {
        guard let wrapper = try? FileWrapper(url: URL(fileURLWithPath: path), options: .immediate),
              let text = try? (wrapper.isDirectory ? TextDocuments.read(wrapper) : TextDocuments.read(wrapper.regularFileContents ?? Data(), options: [:])).0
        else { return false }
        replace(NSRange(location: 0, length: attributedContents.length), withText: text)
        return true
    }

    // MARK: Character formatting

    /// Changes the attributes of the selection, or of the typing attributes when nothing is selected, through the text view's change checks.
    @nonobjc private final func changeAttributes(_ change: (inout [NSAttributedString.Key: Any]) -> Void) {
        guard let view = self as? NSTextView, let storage = view.textStorage else {
            var attributes: [NSAttributedString.Key: Any] = [:]
            if let fontValue { attributes[.font] = fontValue }
            change(&attributes)
            if let font = attributes[.font] as? NSFont { fontValue = font }
            return
        }
        let range = view.rangeForUserCharacterAttributeChange
        guard range.location != NSNotFound else { return }
        if range.length == 0 {
            var typing = view.typingAttributes
            change(&typing)
            view.typingAttributes = typing
            return
        }
        guard view.shouldChangeText(in: range, replacementString: nil) else { return }
        storage.beginEditing()
        storage.enumerateAttributes(in: range, options: []) { attributes, run, _ in
            var changed = attributes
            change(&changed)
            storage.setAttributes(changed, range: run)
        }
        storage.endEditing()
        view.didChangeText()
    }

    /// The attributes at the start of the selection, or those new text gets.
    @nonobjc private final var selectionAttributes: [NSAttributedString.Key: Any] {
        guard let view = self as? NSTextView, let storage = view.textStorage else {
            return fontValue.map { [.font: $0] } ?? [:]
        }
        let range = view.selectedRange
        if range.length > 0, range.location < storage.length { return storage.attributes(at: range.location, effectiveRange: nil) }
        return view.typingAttributes
    }

    /// Moves the selection the given number of superscript levels.
    @nonobjc private final func shiftScript(by levels: Int) {
        changeAttributes { attributes in
            let level = ((attributes[superscriptKey] as? NSNumber)?.intValue ?? 0) + levels
            attributes[superscriptKey] = level == 0 ? nil : NSNumber(value: level)
        }
    }

    @objc(subscript:) func `subscript`(_ sender: Any?) { shiftScript(by: -1) }
    @objc(superscript:) func superscript(_ sender: Any?) { shiftScript(by: 1) }
    @objc(unscript:) func unscript(_ sender: Any?) { changeAttributes { $0[superscriptKey] = nil } }

    @objc(underline:) func underline(_ sender: Any?) {
        let underlined = ((selectionAttributes[.underlineStyle] as? NSNumber)?.intValue ?? 0) != 0
        changeAttributes { $0[.underlineStyle] = underlined ? nil : NSNumber(value: NSUnderlineStyle.single.rawValue) }
    }

    // MARK: Font and ruler pasteboards

    /// Writes one character with the attributes as RTF to the pasteboard under the type.
    @nonobjc private final func put(_ attributes: [NSAttributedString.Key: Any], on name: NSPasteboard.Name, as type: NSPasteboard.PasteboardType) {
        let sample = NSAttributedString(string: "a", attributes: attributes)
        guard let data = sample.rtf(from: NSRange(location: 0, length: 1), documentAttributes: [:]) else { return }
        let board = NSPasteboard.pasteboard(withName: name)
        board.clearContents()
        board.setData(data, forType: type)
    }

    /// The attributes of the character on the pasteboard under the type.
    @nonobjc private final func attributes(on name: NSPasteboard.Name, as type: NSPasteboard.PasteboardType) -> [NSAttributedString.Key: Any]? {
        guard let data = NSPasteboard.pasteboard(withName: name).data(forType: type),
              let sample = try? TextDocuments.read(data, options: [:]).0, sample.length > 0 else { return nil }
        return sample.attributes(at: 0, effectiveRange: nil)
    }

    @objc(copyFont:) func copyFont(_ sender: Any?) {
        put(selectionAttributes.filter { $0.key != .paragraphStyle }, on: .font, as: .font)
    }

    @objc(copyRuler:) func copyRuler(_ sender: Any?) {
        let style = selectionAttributes[.paragraphStyle] ?? NSParagraphStyle.default
        put([.paragraphStyle: style], on: .ruler, as: .ruler)
    }

    @objc(pasteFont:) func pasteFont(_ sender: Any?) {
        guard let pasted = attributes(on: .font, as: .font) else { return }
        changeAttributes { attributes in
            for (key, value) in pasted where key != .paragraphStyle { attributes[key] = value }
        }
    }

    @objc(pasteRuler:) func pasteRuler(_ sender: Any?) {
        guard let style = attributes(on: .ruler, as: .ruler)?[.paragraphStyle] as? NSParagraphStyle else { return }
        guard let view = self as? NSTextView, let storage = view.textStorage else { alignment = style.alignment; return }
        let range = view.rangeForUserParagraphAttributeChange
        guard range.location != NSNotFound else { return }
        if range.length == 0 {
            view.typingAttributes[.paragraphStyle] = style
            return
        }
        guard view.shouldChangeText(in: range, replacementString: nil) else { return }
        storage.addAttribute(.paragraphStyle, value: style, range: range)
        view.didChangeText()
    }

    // MARK: Panels

    @objc(showGuessPanel:) func showGuessPanel(_ sender: Any?) {
        NSSpellChecker.shared.spellingPanel.orderFront(sender)
    }

    /// Selects the next misspelled word after the selection, wrapping around.
    @objc(checkSpelling:) func checkSpelling(_ sender: Any?) {
        let found = NSSpellChecker.shared.checkSpelling(of: string, startingAt: NSMaxRange(selectedRange), language: nil, wrap: true, inSpellDocumentWithTag: 0, wordCount: nil)
        if found.location != NSNotFound { selectedRange = found }
    }

    /// A plain text view has no ruler to show.
    @objc(toggleRuler:) func toggleRuler(_ sender: Any?) {}
}
#endif
