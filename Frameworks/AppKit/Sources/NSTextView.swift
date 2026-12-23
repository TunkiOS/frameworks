#if os(macOS)
import Foundation
import AppKitPrivate

// A text view over a text storage, a layout manager and a container. The
// editing commands, the selection and the movement follow the logic of
// TextSelection and TextNavigation; positions of lines come from the layout
// manager. Keys reach the view through its input context, which turns them
// into text or commands by the standard key bindings. The defaults and the
// notifications were read from the system's text view (macOS 27.0.1) and are
// pinned by TextViewTests and TextFieldTests.

private final class SelectionBox: NSObject { var value = TextSelection() }

private let selectionChanged = Notification.Name("NSTextViewDidChangeSelectionNotification")

/// The movements a field editor reports when editing ends (NSTextMovement).
enum TextMovement {
    static let other = 0
    static let `return` = 0x10
    static let tab = 0x11
    static let backtab = 0x12
}

/// The attribute names the view accepts in marked text.
/// QUIRK: these twelve names; observed on macOS 27.0.1 through validAttributesForMarkedText, pinned by TextViewTests.
private let markedTextAttributeNames = ["NSAttachment", "NSBackgroundColor", "NSColor", "NSFont", "NSGlyphInfo", "NSLanguage", "NSMarkedClauseSegment",
                                        "NSTextAlternatives", "NSTextInputReplacementRangeAttributeName", "NSTextInsertionUndoable", "NSUnderline", "NSUnderlineColor"]

@objc @implementation
extension NSTextView {
    private var selectionBox = SelectionBox()
    @nonobjc private final var selection: TextSelection { get { selectionBox.value } set { selectionBox.value = newValue } }
    private var heldContainer: NSTextContainer?
    /// The layout manager; read through `layoutManager` (UnretainedReferences.m).
    @objc(_compatViewLayoutManager) private var heldManager: NSLayoutManager?
    /// The text storage; read through `textStorage` (UnretainedReferences.m).
    @objc(_compatViewTextStorage) private var heldStorage: NSTextStorage?
    private var insets = NSSize.zero
    private var orientation = NSLayoutManager.TextLayoutOrientation.horizontal
    private var adaptiveColors = false
    private var typingStore: [NSAttributedString.Key: Any]?
    private var insertionColor: NSColor? = NSColor.textInsertionPointColor
    private var selectedAttributes: [NSAttributedString.Key: Any] = [.foregroundColor: NSColor.selectedTextColor, .backgroundColor: NSColor.selectedTextBackgroundColor]
    private var linkAttributes: [NSAttributedString.Key: Any]? = [.foregroundColor: NSColor.linkColor, .underlineStyle: 1]
    private var markedAttributes: [NSAttributedString.Key: Any]? = [.backgroundColor: NSColor.systemYellow, .foregroundColor: NSColor.textColor]
    private var paragraphDefault: NSParagraphStyle?
    private var undoFlag = false
    private var rulerFlag = true
    private var rulerShown = false
    private var inspectorBarFlag = false
    private var spellFlag = false
    private var grammarFlag = false
    private var backgroundChangeFlag = false
    private var quoteFlag = true
    private var dashFlag = true
    private var replacementFlag = true
    private var correctionFlag = true
    private var linkDetectionFlag = false
    private var dataDetectionFlag = false
    private var smartInsertFlag = true
    private var linkToolTipsFlag = true
    private var glyphInfoFlag = false
    private var imageEditingFlag = false
    private var findBarFlag = false
    private var findPanelFlag = true
    private var incrementalSearchFlag = false
    private var checkingTypes: UInt64 = 0
    private var spellTag = 0
    private var granularity = NSSelectionGranularity.selectByCharacter
    private var editingBegan = false
    private var tiling = false
    /// The other ranges of a selection of more than one; the first is the selection itself.
    @nonobjc private var moreRanges: [NSRange] = []
    /// The range of the marked (still composed) text, if there is any.
    @nonobjc private var markedChars: NSRange?
    private var coalescing = false
    @nonobjc private var pendingActionName: String?
    /// Set while a field editor tells its delegate that editing ended, when a second ending must not start.
    private var fieldEnding = false
    /// Set by the window to end a field editor's editing without asking its delegate.
    private var fieldForcesEnd = false
    /// A field editor of a secure text field: it shows bullets and gives nothing to the pasteboard.
    private var secureEntry = false
    /// The settings and state of the commands and services in NSTextViewCommands.swift.
    @nonobjc final let commandState = TextViewCommandState()

    /// A text view with a text system of its own: a storage, a layout manager and a container as wide as the view, whose width follows it.
    @objc(initWithFrame:) public override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setUpTextSystem()
    }

    /// A text view of a container; a container that has a layout manager brings it and its text, and a manager with no text gets some.
    @objc(initWithFrame:textContainer:) init(frame frameRect: NSRect, textContainer container: NSTextContainer?) {
        super.init(frame: frameRect)
        guard let container else { return }
        attach(container)
        if let manager = container.layoutManager, manager.textStorage == nil {
            let storage = NSTextStorage()
            storage.addLayoutManager(manager)
        }
        heldStorage = container.layoutManager?.textStorage
    }

    /// Reads a text view from an archive: its container, with the layout
    /// manager and text it leads to, or a text system of its own when the
    /// archive has none, then its settings.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        if let container = coder.decodeObject(forKey: "NSTextContainer") as? NSTextContainer {
            attach(container)
            heldStorage = container.layoutManager?.textStorage
        } else {
            setUpTextSystem()
        }
        applyArchivedTextState(coder)
    }

    @nonobjc private final func setUpTextSystem() {
        let storage = NSTextStorage()
        let manager = NSLayoutManager()
        let container = NSTextContainer(size: NSSize(width: frame.width, height: 10_000_000))
        container.widthTracksTextView = true
        manager.addTextContainer(container)
        storage.addLayoutManager(manager)
        heldStorage = storage
        attach(container)
    }

    /// Lets the layout manager forget this view, which it does not retain.
    deinit {
        if let container = heldContainer, container.textView == nil { container.textView = nil }
    }

    @nonobjc private final func attach(_ container: NSTextContainer) {
        heldContainer = container
        heldManager = container.layoutManager
        container.textView = self
    }

    // MARK: The text system

    /// The container; read and set through `textContainer` (UnretainedReferences.m).
    @objc(_compatViewTextContainer) private var textContainerAccess: NSTextContainer? {
        get { heldContainer }
        set { if let newValue { replaceTextContainer(newValue) } }
    }

    /// Takes another container, and its manager and text.
    @objc(replaceTextContainer:) func replaceTextContainer(_ newContainer: NSTextContainer) {
        heldContainer?.textView = nil
        attach(newContainer)
        heldStorage = newContainer.layoutManager?.textStorage
        selection.clamp(toLength: heldStorage?.length ?? 0)
        tile()
    }

    /// The space around the container.
    @objc var textContainerInset: NSSize {
        get { insets }
        set { insets = newValue; tile() }
    }

    /// The container's top left in the view.
    @objc var textContainerOrigin: NSPoint { NSPoint(x: insets.width, y: insets.height) }

    @nonobjc private final var units: [UInt16] { Array((heldStorage?.string ?? "").utf16) }
    @nonobjc private final var length: Int { heldStorage?.length ?? 0 }

    /// Makes the view follow its text: the container's width follows the view's, and the view's height the text's.
    /// Called when the text, the container or the view's size changes.
    @nonobjc final func tile() {
        guard !tiling, let container = heldContainer, let manager = heldManager else { return }
        tiling = true
        defer { tiling = false }
        if container.widthTracksTextView {
            let width = max(frame.width - 2 * insets.width, 0)
            if container.size.width != width { container.size = NSSize(width: width, height: container.size.height) }
        }
        if isVerticallyResizable {
            let height = min(max(manager.usedRect(for: container).height + 2 * insets.height, minSize.height), maxSize.height)
            if height != frame.height { setFrameSize(NSSize(width: frame.width, height: height)) }
        }
        needsDisplay = true
    }

    /// Follows the new size.
    @objc public override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        tile()
    }

    /// Fits the view to its text within the size limits.
    @objc public override func sizeToFit() { tile() }

    // MARK: Text

    /// The characters of the text storage.
    @objc public override var string: String {
        get { heldStorage?.string ?? "" }
        set {
            guard let storage = heldStorage else { return }
            storage.setAttributedString(NSAttributedString(string: newValue, attributes: baseAttributes))
            selection = TextSelection(location: storage.length, length: 0)
            moreRanges = []
            markedChars = nil
            typingStore = nil
            tile()
        }
    }

    @nonobjc private final var baseAttributes: [NSAttributedString.Key: Any] {
        var attributes: [NSAttributedString.Key: Any] = [:]
        attributes[.font] = super.font ?? NSFont.userFont(ofSize: 12)
        if let color = super.textColor { attributes[.foregroundColor] = color }
        return attributes
    }

    /// Replaces characters, the new ones in the typing attributes.
    @objc(replaceCharactersInRange:withString:) public override func replaceCharacters(in range: NSRange, with string: String) {
        guard let storage = heldStorage, NSMaxRange(range) <= storage.length else { return }
        storage.replaceCharacters(in: range, with: string)
    }

    /// The font of the first character, or the view's.
    @objc public override var font: NSFont? {
        get { (heldStorage?.length ?? 0) > 0 ? heldStorage?.attribute(.font, at: 0, effectiveRange: nil) as? NSFont : super.font }
        set {
            super.font = newValue
            if let newValue, let storage = heldStorage, storage.length > 0 { storage.addAttribute(.font, value: newValue, range: NSRange(location: 0, length: storage.length)) }
            typingStore = nil
        }
    }

    /// The color of the first character, or the view's.
    @objc public override var textColor: NSColor? {
        get { (heldStorage?.length ?? 0) > 0 ? heldStorage?.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? NSColor : super.textColor }
        set {
            super.textColor = newValue
            if let storage = heldStorage, storage.length > 0 {
                let all = NSRange(location: 0, length: storage.length)
                if let newValue { storage.addAttribute(.foregroundColor, value: newValue, range: all) } else { storage.removeAttribute(.foregroundColor, range: all) }
            }
            typingStore = nil
        }
    }

    /// Gives the range a font.
    @objc(setFont:range:) public override func setFont(_ font: NSFont, range: NSRange) {
        guard let storage = heldStorage, range.length > 0, NSMaxRange(range) <= storage.length else { return }
        storage.addAttribute(.font, value: font, range: range)
    }

    /// Gives the range a color.
    @objc(setTextColor:range:) public override func setTextColor(_ color: NSColor?, range: NSRange) {
        guard let storage = heldStorage, range.length > 0, NSMaxRange(range) <= storage.length else { return }
        if let color { storage.addAttribute(.foregroundColor, value: color, range: range) } else { storage.removeAttribute(.foregroundColor, range: range) }
    }

    /// Aligns the paragraphs of the whole text.
    @objc public override var alignment: NSTextAlignment {
        get { super.alignment }
        set { super.alignment = newValue; setAlignment(newValue, range: NSRange(location: 0, length: length)) }
    }

    /// Aligns the paragraphs that the range touches.
    @objc(setAlignment:range:) func setAlignment(_ alignment: NSTextAlignment, range: NSRange) {
        guard let storage = heldStorage, storage.length > 0 else { return }
        let text = storage.string as NSString
        let touched = text.paragraphRange(for: NSRange(location: min(range.location, storage.length - 1), length: range.length))
        storage.beginEditing()
        storage.enumerateAttribute(.paragraphStyle, in: touched, options: []) { value, run, _ in
            let style = (value as? NSParagraphStyle)?.mutableCopy() as? NSMutableParagraphStyle ?? NSMutableParagraphStyle()
            style.alignment = alignment
            storage.addAttribute(.paragraphStyle, value: style, range: run)
        }
        storage.endEditing()
    }

    // MARK: Settings

    /// The attributes of typed text: set ones, else those of the character before the insertion point, else the font and color.
    @objc var typingAttributes: [NSAttributedString.Key: Any] {
        get {
            if let typingStore { return typingStore }
            if let storage = heldStorage, storage.length > 0 {
                return storage.attributes(at: min(max(selection.location - 1, 0), storage.length - 1), effectiveRange: nil)
            }
            return baseAttributes
        }
        set { typingStore = newValue }
    }

    @objc var selectedTextAttributes: [NSAttributedString.Key: Any] { get { selectedAttributes } set { selectedAttributes = newValue } }
    @objc var linkTextAttributes: [NSAttributedString.Key: Any]? { get { linkAttributes } set { linkAttributes = newValue } }
    @objc var markedTextAttributes: [NSAttributedString.Key: Any]? { get { markedAttributes } set { markedAttributes = newValue } }
    @objc var insertionPointColor: NSColor { get { insertionColor ?? NSColor.textInsertionPointColor } set { insertionColor = newValue } }
    @objc var defaultParagraphStyle: NSParagraphStyle? { get { paragraphDefault } set { paragraphDefault = newValue } }
    @objc var allowsUndo: Bool { get { undoFlag } set { undoFlag = newValue } }
    @objc var usesRuler: Bool { get { rulerFlag } set { rulerFlag = newValue; if !newValue { rulerShown = false } } }
    @objc var usesInspectorBar: Bool { get { inspectorBarFlag } set { inspectorBarFlag = newValue } }
    @objc(continuousSpellCheckingEnabled) var isContinuousSpellCheckingEnabled: Bool { @objc(isContinuousSpellCheckingEnabled) get { spellFlag } set { spellFlag = newValue } }
    @objc(grammarCheckingEnabled) var isGrammarCheckingEnabled: Bool { @objc(isGrammarCheckingEnabled) get { grammarFlag } set { grammarFlag = newValue } }
    @objc var allowsDocumentBackgroundColorChange: Bool { get { backgroundChangeFlag } set { backgroundChangeFlag = newValue } }
    @objc(automaticQuoteSubstitutionEnabled) var isAutomaticQuoteSubstitutionEnabled: Bool { @objc(isAutomaticQuoteSubstitutionEnabled) get { quoteFlag } set { quoteFlag = newValue } }
    @objc(automaticDashSubstitutionEnabled) var isAutomaticDashSubstitutionEnabled: Bool { @objc(isAutomaticDashSubstitutionEnabled) get { dashFlag } set { dashFlag = newValue } }
    @objc(automaticTextReplacementEnabled) var isAutomaticTextReplacementEnabled: Bool { @objc(isAutomaticTextReplacementEnabled) get { replacementFlag } set { replacementFlag = newValue } }
    @objc(automaticSpellingCorrectionEnabled) var isAutomaticSpellingCorrectionEnabled: Bool { @objc(isAutomaticSpellingCorrectionEnabled) get { correctionFlag } set { correctionFlag = newValue } }
    @objc(automaticLinkDetectionEnabled) var isAutomaticLinkDetectionEnabled: Bool { @objc(isAutomaticLinkDetectionEnabled) get { linkDetectionFlag } set { linkDetectionFlag = newValue } }
    @objc(automaticDataDetectionEnabled) var isAutomaticDataDetectionEnabled: Bool { @objc(isAutomaticDataDetectionEnabled) get { dataDetectionFlag } set { dataDetectionFlag = newValue } }
    @objc var smartInsertDeleteEnabled: Bool { get { smartInsertFlag } set { smartInsertFlag = newValue } }
    @objc var displaysLinkToolTips: Bool { get { linkToolTipsFlag } set { linkToolTipsFlag = newValue } }
    @objc var acceptsGlyphInfo: Bool { get { glyphInfoFlag } set { glyphInfoFlag = newValue } }
    @objc var allowsImageEditing: Bool { get { imageEditingFlag } set { imageEditingFlag = newValue } }
    @objc var usesFindBar: Bool { get { findBarFlag } set { findBarFlag = newValue } }
    @objc var usesFindPanel: Bool { get { findPanelFlag } set { findPanelFlag = newValue } }
    @objc(incrementalSearchingEnabled) var isIncrementalSearchingEnabled: Bool { @objc(isIncrementalSearchingEnabled) get { incrementalSearchFlag } set { incrementalSearchFlag = newValue } }
    @objc var enabledTextCheckingTypes: UInt64 { get { checkingTypes } set { checkingTypes = newValue } }
    @objc var selectionGranularity: NSSelectionGranularity { get { granularity } set { granularity = newValue } }

    /// The tag that keeps this view's ignored words apart in the shared spell checker; made when first asked for.
    @objc var spellCheckerDocumentTag: Int {
        if spellTag == 0 { spellTag = NSSpellChecker.uniqueSpellDocumentTag() }
        return spellTag
    }

    /// Turns checking as the text is typed on or off.
    @objc(toggleContinuousSpellChecking:) func toggleContinuousSpellChecking(_ sender: Any?) { spellFlag.toggle() }
    /// Turns grammar checking on or off.
    @objc(toggleGrammarChecking:) func toggleGrammarChecking(_ sender: Any?) { grammarFlag.toggle() }
    /// Turns quote substitution on or off.
    @objc(toggleAutomaticQuoteSubstitution:) func toggleAutomaticQuoteSubstitution(_ sender: Any?) { quoteFlag.toggle() }
    /// Turns dash substitution on or off.
    @objc(toggleAutomaticDashSubstitution:) func toggleAutomaticDashSubstitution(_ sender: Any?) { dashFlag.toggle() }
    /// Turns text replacement on or off.
    @objc(toggleAutomaticTextReplacement:) func toggleAutomaticTextReplacement(_ sender: Any?) { replacementFlag.toggle() }
    /// Turns spelling correction on or off.
    @objc(toggleAutomaticSpellingCorrection:) func toggleAutomaticSpellingCorrection(_ sender: Any?) { correctionFlag.toggle() }
    /// Turns link detection on or off.
    @objc(toggleAutomaticLinkDetection:) func toggleAutomaticLinkDetection(_ sender: Any?) { linkDetectionFlag.toggle() }
    /// Turns data detection on or off.
    @objc(toggleAutomaticDataDetection:) func toggleAutomaticDataDetection(_ sender: Any?) { dataDetectionFlag.toggle() }
    /// Turns smart insertion and deletion on or off.
    @objc(toggleSmartInsertDelete:) func toggleSmartInsertDelete(_ sender: Any?) { smartInsertFlag.toggle() }

    /// Checks the spelling of the text from the end of the selection with the shared spell checker and selects the first misspelled word, wrapping around.
    @objc(checkSpelling:) public override func checkSpelling(_ sender: Any?) {
        let text = string
        let start = NSMaxRange(selection.range)
        let found = NSSpellChecker.shared.checkSpelling(of: text, startingAt: start, language: nil, wrap: true, inSpellDocumentWithTag: spellCheckerDocumentTag, wordCount: nil)
        if found.location != NSNotFound { selectedRange = found }
    }

    /// Ignores the selected word in this view from now on.
    @objc(ignoreSpelling:) public override func ignoreSpelling(_ sender: Any?) {
        let range = selection.range
        guard range.length > 0 else { return }
        NSSpellChecker.shared.ignoreWord((string as NSString).substring(with: range), inSpellDocumentWithTag: spellCheckerDocumentTag)
    }

    @nonobjc private final var viewDelegate: (any NSTextViewDelegate)? {
        delegateTarget.map { unsafeBitCast($0, to: (any NSTextViewDelegate).self) }
    }

    // MARK: Changes

    /// Asks the delegate, and refuses when the view is not editable. The first change of an editing session asks the delegate whether editing may begin and announces that it began.
    /// QUIRK: a field editor's delegate is asked textShouldBeginEditing, then hears textDidBeginEditing (with NSFieldEditor in the control's notification) before the first change; observed on macOS 27.0.1, pinned by TextFieldTests.
    @objc(shouldChangeTextInRange:replacementString:) func shouldChangeText(in affectedCharRange: NSRange, replacementString: String?) -> Bool {
        guard isEditable else { return false }
        if viewDelegate?.textView?(self, shouldChangeTextIn: affectedCharRange, replacementString: replacementString) == false { return false }
        if !editingBegan {
            if delegate?.textShouldBeginEditing?(self) == false { return false }
            editingBegan = true
            let note = Notification(name: textDidBeginEditing, object: self)
            delegate?.textDidBeginEditing?(note)
            NotificationCenter.default.post(note)
        }
        return true
    }

    /// Asks about each range, as for one.
    @objc(shouldChangeTextInRanges:replacementStrings:) func shouldChangeText(inRanges affectedRanges: [NSValue], replacementStrings: [String]?) -> Bool {
        for (index, value) in affectedRanges.enumerated() {
            let replacement = replacementStrings.flatMap { index < $0.count ? $0[index] : nil }
            if !shouldChangeText(in: value.rangeValue, replacementString: replacement) { return false }
        }
        return true
    }

    /// Tells the delegate and the notification center that the text changed.
    @objc func didChangeText() {
        let note = Notification(name: textDidChange, object: self)
        delegate?.textDidChange?(note)
        NotificationCenter.default.post(note)
    }

    /// The ranges a user's typing would change: the selection, or none when the view is not editable.
    @objc var rangesForUserTextChange: [NSValue]? { isEditable ? selectedRanges : nil }
    /// The ranges a font or color change applies to: the selection in rich text, the whole text in plain text.
    @objc var rangesForUserCharacterAttributeChange: [NSValue]? {
        guard isEditable else { return nil }
        return isRichText ? selectedRanges : [NSValue(range: NSRange(location: 0, length: length))]
    }
    /// The ranges a paragraph style change applies to: the paragraphs of the selection in rich text, the whole text in plain text.
    @objc var rangesForUserParagraphAttributeChange: [NSValue]? {
        guard isEditable else { return nil }
        guard isRichText else { return [NSValue(range: NSRange(location: 0, length: length))] }
        let text = string as NSString
        return selectedRanges.map { NSValue(range: text.paragraphRange(for: $0.rangeValue)) }
    }
    /// The first range a user's typing would change, or NSNotFound when it can't.
    @objc var rangeForUserTextChange: NSRange { rangesForUserTextChange?.first?.rangeValue ?? NSRange(location: NSNotFound, length: 0) }
    /// The first range a font or color change applies to, or NSNotFound.
    @objc var rangeForUserCharacterAttributeChange: NSRange { rangesForUserCharacterAttributeChange?.first?.rangeValue ?? NSRange(location: NSNotFound, length: 0) }
    /// The first range a paragraph change applies to, or NSNotFound.
    @objc var rangeForUserParagraphAttributeChange: NSRange { rangesForUserParagraphAttributeChange?.first?.rangeValue ?? NSRange(location: NSNotFound, length: 0) }

    /// Types at the selection.
    @objc(insertText:) public override func insertText(_ insertString: Any) { insertText(insertString, replacementRange: NSRange(location: NSNotFound, length: 0)) }

    /// Types over the range (the marked text, else the first selected range, when its location is NSNotFound): the delegate is asked, the text is replaced with the typing attributes, the insertion point goes after it, and the delegate and observers hear of it.
    /// QUIRK: editing begins and ends around a typed change when the view is not the first responder, announced in the order begin, selection change, change, end; observed on macOS 27.0.1, pinned by TextViewTests. With several ranges selected only the first is replaced; observed on macOS 27.0.1, pinned by TextViewTests.
    @objc(insertText:replacementRange:) func insertText(_ insertString: Any, replacementRange: NSRange) {
        guard let storage = heldStorage else { return }
        let range = replacementRange.location != NSNotFound ? replacementRange : (markedChars ?? selection.range)
        let text = (insertString as? NSAttributedString)?.string ?? (insertString as? String) ?? ""
        guard NSMaxRange(range) <= storage.length else { return }
        let temporary = window?.firstResponder !== self
        guard shouldChangeText(in: range, replacementString: text) else { return }
        let inserted = (text as NSString).length
        registerUndo(replacing: range, withLength: inserted)
        storage.beginEditing()
        if let attributed = insertString as? NSAttributedString {
            storage.replaceCharacters(in: range, with: attributed)
        } else {
            storage.replaceCharacters(in: range, with: text)
            if inserted > 0 { storage.setAttributes(typingAttributes, range: NSRange(location: range.location, length: inserted)) }
        }
        storage.endEditing()
        markedChars = nil
        moreRanges = []
        moveInsertionPoint(to: range.location + inserted)
        didChangeText()
        if temporary && !isFieldEditor { endChange() }
    }

    @nonobjc private final func endChange() {
        guard editingBegan else { return }
        editingBegan = false
        let note = Notification(name: textDidEndEditing, object: self)
        delegate?.textDidEndEditing?(note)
        NotificationCenter.default.post(note)
    }

    @nonobjc private final func typeText(_ text: String) { insertText(text) }

    /// Removes the text between the insertion point and a position, or the selection.
    @nonobjc private final func deleteUp(to position: Int) {
        guard isEditable else { return }
        let range = selection.deletionRange(to: position)
        guard range.length > 0 else { return }
        insertText("", replacementRange: NSRange(location: range.location, length: range.length))
    }

    /// Removes the selection, with no undo name.
    @objc(delete:) public override func delete(_ sender: Any?) {
        guard selection.length > 0 else { return }
        pendingActionName = ""
        typeText("")
        pendingActionName = nil
    }

    /// Replaces the selection with the pasteboard's string; undone as Paste.
    @objc(paste:) public override func paste(_ sender: Any?) {
        guard let text = NSPasteboard.general.string(forType: .string) else { return }
        pendingActionName = "Paste"
        typeText(text)
        pendingActionName = nil
        breakUndoCoalescing()
    }

    /// Copies the selection and removes it; undone as Cut. A secure field's editor removes it without copying.
    /// QUIRK: in a secure text field's editor cut removes the text and leaves the pasteboard alone; observed on macOS 27.0.1, pinned by TextFieldTests.
    @objc(cut:) public override func cut(_ sender: Any?) {
        copy(sender)
        guard selection.length > 0 else { return }
        pendingActionName = "Cut"
        typeText("")
        pendingActionName = nil
        breakUndoCoalescing()
    }

    /// Puts the selected text on the pasteboard, except in a secure field's editor.
    /// QUIRK: a secure text field's editor copies nothing; observed on macOS 27.0.1, pinned by TextFieldTests.
    @objc(copy:) public override func copy(_ sender: Any?) {
        guard !secureEntry else { return }
        super.copy(sender)
    }

    // MARK: Undo

    /// The undo manager: the delegate's for this view if it gives one, else the responder chain's.
    @objc public override var undoManager: UndoManager? {
        let selector = NSSelectorFromString("undoManagerForTextView:")
        if let target = delegateTarget as? NSObject, target.responds(to: selector),
           let manager = target.perform(selector, with: self)?.takeUnretainedValue() as? UndoManager {
            return manager
        }
        return super.undoManager
    }

    /// Whether typing is being gathered into the current undo action.
    @objc(coalescingUndo) var isCoalescingUndo: Bool { @objc(isCoalescingUndo) get { coalescing } }

    /// Ends the gathering of typing into one undo action.
    @objc func breakUndoCoalescing() { coalescing = false }

    /// Registers the undoing of a change of the range to text of the length, when the view allows undo.
    /// QUIRK: each change is undone on its own within its undo group, restoring the text and the selection from before it; typing and deletion are named "Typing", cut "Cut", paste "Paste" and delete: has no name; observed on macOS 27.0.1, pinned by TextViewTests.
    @nonobjc private final func registerUndo(replacing range: NSRange, withLength newLength: Int) {
        guard allowsUndo, let manager = undoManager, let storage = heldStorage else { return }
        let old = storage.attributedSubstring(from: range)
        let before = selection.range
        let changed = NSRange(location: range.location, length: newLength)
        manager.registerUndo(withTarget: self) { view in view.revert(changed, to: old, selecting: before) }
        let name = pendingActionName ?? "Typing"
        if !name.isEmpty { manager.setActionName(name) }
        if pendingActionName == nil { coalescing = true }
    }

    /// Puts text back for undo or redo, registering the opposite change.
    @nonobjc private final func revert(_ range: NSRange, to text: NSAttributedString, selecting chosen: NSRange) {
        guard let storage = heldStorage, NSMaxRange(range) <= storage.length else { return }
        if let manager = undoManager {
            let current = storage.attributedSubstring(from: range)
            let before = selection.range
            let changed = NSRange(location: range.location, length: text.length)
            manager.registerUndo(withTarget: self) { view in view.revert(changed, to: current, selecting: before) }
        }
        storage.replaceCharacters(in: range, with: text)
        coalescing = false
        markedChars = nil
        moreRanges = []
        selectedRange = chosen
        didChangeText()
        tile()
    }

    // MARK: Selection

    /// The selected range: the first of the selected ranges.
    @objc public override var selectedRange: NSRange {
        get { selection.range }
        set { setSelectedRange(newValue, affinity: .downstream, stillSelecting: false) }
    }

    /// The selected ranges, in order.
    @objc var selectedRanges: [NSValue] {
        get { ([selection.range] + moreRanges).map { NSValue(range: $0) } }
        set { setSelectedRanges(newValue, affinity: .downstream, stillSelecting: false) }
    }

    /// Selects the ranges: they are kept inside the text, sorted and joined where they touch.
    /// QUIRK: ranges that overlap or touch become one, and of several empty ranges only the first is kept; observed on macOS 27.0.1, pinned by TextViewTests.
    @objc(setSelectedRanges:affinity:stillSelecting:) func setSelectedRanges(_ ranges: [NSValue], affinity: NSSelectionAffinity, stillSelecting stillSelectingFlag: Bool) {
        let total = length
        let clamped = ranges.map { value -> NSRange in
            let range = value.rangeValue
            let start = min(range.location, total)
            return NSRange(location: start, length: min(range.length, total - start))
        }
        guard let first = clamped.first else { return }
        var merged: [NSRange] = []
        if clamped.allSatisfy({ $0.length == 0 }) {
            merged = [first]
        } else {
            for range in clamped.sorted(by: { $0.location < $1.location }) {
                if let last = merged.last, range.location <= NSMaxRange(last), range.length > 0 || range.location < NSMaxRange(last) {
                    merged[merged.count - 1] = NSUnionRange(last, range)
                } else {
                    merged.append(range)
                }
            }
        }
        selection.select(location: merged[0].location, length: merged[0].length, textLength: total)
        moreRanges = Array(merged.dropFirst())
        typingStore = nil
        selectionDidChange()
    }

    /// Selects the range, kept inside the text; the delegate and observers hear of it.
    @objc(setSelectedRange:affinity:stillSelecting:) func setSelectedRange(_ charRange: NSRange, affinity: NSSelectionAffinity, stillSelecting stillSelectingFlag: Bool) {
        selection.select(location: charRange.location, length: charRange.length, textLength: length)
        moreRanges = []
        typingStore = nil
        selectionDidChange()
    }

    @objc var selectionAffinity: NSSelectionAffinity { .downstream }

    /// The range a click selects at the granularity: the character range itself, the words it touches, or its paragraphs.
    @objc(selectionRangeForProposedRange:granularity:) func selectionRange(forProposedRange proposedCharRange: NSRange, granularity: NSSelectionGranularity) -> NSRange {
        let text = units
        switch granularity {
        case .selectByWord:
            guard !text.isEmpty else { return NSRange(location: 0, length: 0) }
            let start = TextNavigation.wordRange(in: text, at: min(proposedCharRange.location, text.count - 1))
            let end = TextNavigation.wordRange(in: text, at: min(max(NSMaxRange(proposedCharRange) - 1, 0), text.count - 1))
            return NSUnionRange(NSRange(location: start.location, length: start.length), NSRange(location: end.location, length: end.length))
        case .selectByParagraph:
            return (string as NSString).paragraphRange(for: NSRange(location: min(proposedCharRange.location, text.count), length: proposedCharRange.length))
        default:
            return proposedCharRange
        }
    }

    @nonobjc private final func selectionDidChange() {
        needsDisplay = true
        let note = Notification(name: selectionChanged, object: self)
        viewDelegate?.textViewDidChangeSelection?(note)
        NotificationCenter.default.post(note)
    }

    @nonobjc private final func move(to position: Int, extending: Bool = false) {
        selection.move(to: position, extending: extending, textLength: length)
        moreRanges = []
        typingStore = nil
        selectionDidChange()
        scrollRangeToVisible(NSRange(location: selection.movingEnd, length: 0))
    }

    @nonobjc private final func moveInsertionPoint(to position: Int) { move(to: position) }

    @objc(selectAll:) public override func selectAll(_ sender: Any?) { setSelectedRange(NSRange(location: 0, length: length), affinity: .downstream, stillSelecting: false) }

    /// Scrolls the range's rectangle into view.
    @objc(scrollRangeToVisible:) public override func scrollRangeToVisible(_ range: NSRange) {
        _ = caretRect(at: range.location)
    }

    // MARK: Marked text

    /// Whether some text is still being composed.
    @objc func hasMarkedText() -> Bool { markedChars != nil }

    /// The range of the composed text; with none, an empty range at the insertion point.
    /// QUIRK: with no marked text the range is the selection's location with length 0, not NSNotFound; observed on macOS 27.0.1, pinned by TextViewTests.
    @objc func markedRange() -> NSRange { markedChars ?? NSRange(location: selection.location, length: 0) }

    /// Puts composed text over the marked text (or the replacement range, else the selection) and selects within it as the input method asks.
    @objc(setMarkedText:selectedRange:replacementRange:) func setMarkedText(_ string: Any, selectedRange: NSRange, replacementRange: NSRange) {
        guard let storage = heldStorage else { return }
        let range = replacementRange.location != NSNotFound ? replacementRange : (markedChars ?? selection.range)
        let text = (string as? NSAttributedString)?.string ?? (string as? String) ?? ""
        guard NSMaxRange(range) <= storage.length, shouldChangeText(in: range, replacementString: text) else { return }
        let count = (text as NSString).length
        storage.beginEditing()
        storage.replaceCharacters(in: range, with: text)
        if count > 0 { storage.setAttributes(typingAttributes, range: NSRange(location: range.location, length: count)) }
        storage.endEditing()
        markedChars = count > 0 ? NSRange(location: range.location, length: count) : nil
        let start = range.location + min(selectedRange.location, count)
        selection.select(location: start, length: min(selectedRange.length, count - min(selectedRange.location, count)), textLength: storage.length)
        moreRanges = []
        selectionDidChange()
        didChangeText()
        tile()
    }

    /// Keeps the composed text as it is and ends the composing.
    @objc func unmarkText() { markedChars = nil; needsDisplay = true }

    /// The attribute names marked text may carry.
    @objc func validAttributesForMarkedText() -> [NSAttributedString.Key] { markedTextAttributeNames.map { NSAttributedString.Key($0) } }

    /// The text of the range, cut to the text; the part given back is in the actual range.
    @objc(attributedSubstringForProposedRange:actualRange:) func attributedSubstring(forProposedRange range: NSRange, actualRange: NSRangePointer?) -> NSAttributedString? {
        guard let storage = heldStorage, range.location <= storage.length else { return nil }
        let cut = NSRange(location: range.location, length: min(range.length, storage.length - range.location))
        actualRange?.pointee = cut
        return storage.attributedSubstring(from: cut)
    }

    /// The rectangle, on the screen, of the first line's part of the range; that part goes into the actual range.
    @objc(firstRectForCharacterRange:actualRange:) func firstRect(forCharacterRange range: NSRange, actualRange: NSRangePointer?) -> NSRect {
        guard let manager = heldManager, let container = heldContainer else { return .zero }
        let total = length
        let start = min(range.location, total)
        var rect: NSRect
        var part = NSRange(location: start, length: 0)
        if start < total {
            var line = NSRange()
            _ = manager.lineFragmentRect(forGlyphAt: UInt(start), effectiveRange: &line)
            part = NSIntersectionRange(line, NSRange(location: start, length: min(range.length, total - start)))
            part.location = start
            rect = part.length > 0 ? manager.boundingRect(forGlyphRange: part, in: container) : caretRect(at: start).offsetBy(dx: -textContainerOrigin.x, dy: -textContainerOrigin.y)
            rect = rect.offsetBy(dx: textContainerOrigin.x, dy: textContainerOrigin.y)
        } else {
            rect = caretRect(at: start)
        }
        actualRange?.pointee = part
        let inWindow = convert(rect, to: nil)
        return window?.convertToScreen(inWindow) ?? inWindow
    }

    /// The character at a point on the screen, or NSNotFound when the point is outside the text.
    @objc(characterIndexForPoint:) func characterIndex(for point: NSPoint) -> UInt {
        let inWindow = window.map { $0.convertPoint(fromScreen: point) } ?? point
        let local = convert(inWindow, from: nil)
        guard bounds.contains(local), length > 0 else { return UInt(NSNotFound) }
        return characterIndexForInsertion(at: local)
    }

    // MARK: Geometry

    /// The insertion point's rectangle at an index, in the view.
    @nonobjc private final func caretRect(at index: Int) -> NSRect {
        guard let manager = heldManager, let container = heldContainer else { return .zero }
        let origin = textContainerOrigin
        let total = length
        var rect: NSRect
        if index >= total {
            if total > 0 && manager.extraLineFragmentRect.width == 0 {
                let last = manager.boundingRect(forGlyphRange: NSRange(location: total - 1, length: 1), in: container)
                rect = NSRect(x: last.maxX, y: last.minY, width: 1, height: last.height)
            } else {
                let extra = manager.extraLineFragmentRect
                rect = NSRect(x: extra.minX + container.lineFragmentPadding, y: extra.minY, width: 1, height: extra.height)
            }
        } else {
            let fragment = manager.lineFragmentRect(forGlyphAt: UInt(index), effectiveRange: nil)
            let place = manager.location(forGlyphAt: UInt(index))
            rect = NSRect(x: fragment.minX + place.x, y: fragment.minY, width: 1, height: fragment.height)
        }
        return rect.offsetBy(dx: origin.x, dy: origin.y)
    }

    /// The insertion point nearest a point of the view.
    @objc(characterIndexForInsertionAtPoint:) func characterIndexForInsertion(at point: NSPoint) -> UInt {
        guard let manager = heldManager, let container = heldContainer, length > 0 else { return 0 }
        let origin = textContainerOrigin
        let local = NSPoint(x: point.x - origin.x, y: point.y - origin.y)
        return manager.characterIndex(for: local, in: container, fractionOfDistanceBetweenInsertionPoints: nil)
    }

    /// The index at a number of lines from the moving end, in the same column; the ends of the text beyond the first and last lines.
    @nonobjc private final func vertical(_ lines: Int) -> Int {
        guard let manager = heldManager, let container = heldContainer, length > 0 else { return 0 }
        let here = caretRect(at: selection.movingEnd)
        let rows = lineRanges(manager)
        guard let current = rows.firstIndex(where: { NSLocationInRange(selection.movingEnd, $0) }) ?? (selection.movingEnd >= length ? rows.count - 1 : nil) else { return selection.movingEnd }
        let target = current + lines
        if target < 0 { return 0 }
        if target >= rows.count { return length }
        let row = manager.lineFragmentRect(forGlyphAt: UInt(rows[target].location), effectiveRange: nil)
        let origin = textContainerOrigin
        return Int(manager.characterIndex(for: NSPoint(x: here.minX - origin.x, y: row.midY), in: container, fractionOfDistanceBetweenInsertionPoints: nil))
    }

    /// The index a page away from the moving end, in the same column: the visible height less one line, as a page scrolls.
    /// QUIRK: a page is the visible height less one line's height, so a 200 point view of 14 point lines moves 13 lines; observed on macOS 27.0.1 through pageDown: in a scroll view, pinned by TextViewTests.
    @nonobjc private final func paged(down: Bool) -> Int {
        guard let manager = heldManager, let container = heldContainer, length > 0 else { return 0 }
        let here = caretRect(at: selection.movingEnd)
        let lineHeight = here.height > 0 ? here.height : manager.defaultLineHeight(for: font ?? NSFont.userFont(ofSize: 12)!)
        let visible = visibleRect.height > 0 ? visibleRect.height : frame.height
        let distance = max(visible - lineHeight, lineHeight)
        let origin = textContainerOrigin
        let y = here.midY - origin.y + (down ? distance : -distance)
        if y < 0 { return 0 }
        if y > manager.usedRect(for: container).maxY { return length }
        return Int(manager.characterIndex(for: NSPoint(x: here.minX - origin.x, y: y), in: container, fractionOfDistanceBetweenInsertionPoints: nil))
    }

    @nonobjc private final func lineRanges(_ manager: NSLayoutManager) -> [NSRange] {
        var rows: [NSRange] = []
        var index = 0
        while index < length {
            var range = NSRange()
            _ = manager.lineFragmentRect(forGlyphAt: UInt(index), effectiveRange: &range)
            if range.length == 0 { break }
            rows.append(range)
            index = NSMaxRange(range)
        }
        return rows
    }

    @nonobjc private final var lineStart: Int {
        guard let manager = heldManager, length > 0 else { return 0 }
        var range = NSRange()
        _ = manager.lineFragmentRect(forGlyphAt: UInt(min(selection.movingEnd, length - 1)), effectiveRange: &range)
        return range.location
    }

    @nonobjc private final var lineEnd: Int {
        guard let manager = heldManager, length > 0 else { return 0 }
        var range = NSRange()
        let probe = min(selection.movingEnd, length - 1)
        _ = manager.lineFragmentRect(forGlyphAt: UInt(probe), effectiveRange: &range)
        var end = NSMaxRange(range)
        let all = units
        if end > range.location, TextNavigation.kind(of: all[end - 1]) == .newline { end -= 1 }
        return end
    }

    @nonobjc private final var paragraphStart: Int { TextNavigation.paragraphRange(in: units, at: selection.movingEnd).content.location }
    @nonobjc private final var paragraphEnd: Int {
        let content = TextNavigation.paragraphRange(in: units, at: selection.movingEnd).content
        return content.location + content.length
    }

    // MARK: Drawing

    /// Draws the background, the selection, the text (bullets in a secure field's editor) and the insertion point.
    @objc(drawRect:) public override func draw(_ dirtyRect: NSRect) {
        if drawsBackground, let color = Optional(backgroundColor) {
            color.setFill()
            NSBezierPath.fill(dirtyRect)
        }
        guard let manager = heldManager, let container = heldContainer else { return }
        let origin = textContainerOrigin
        if secureEntry {
            let bullets = String(repeating: "\u{2022}", count: length)
            (bullets as NSString).draw(at: NSPoint(x: origin.x + container.lineFragmentPadding, y: origin.y), withAttributes: typingAttributes)
        } else {
            let glyphs = manager.glyphRange(for: container)
            let color = selectedAttributes[.backgroundColor] as? NSColor ?? NSColor.selectedTextBackgroundColor
            color.setFill()
            for selected in [selection.range] + moreRanges where selected.length > 0 {
                var index = selected.location
                while index < NSMaxRange(selected) {
                    var line = NSRange()
                    _ = manager.lineFragmentRect(forGlyphAt: UInt(index), effectiveRange: &line)
                    if line.length == 0 { break }
                    let part = NSIntersectionRange(line, selected)
                    NSBezierPath.fill(manager.boundingRect(forGlyphRange: part, in: container).offsetBy(dx: origin.x, dy: origin.y))
                    index = NSMaxRange(line)
                }
            }
            manager.drawBackground(forGlyphRange: glyphs, at: origin)
            manager.drawGlyphs(forGlyphRange: glyphs, at: origin)
        }
        if shouldDrawInsertionPoint {
            drawInsertionPoint(in: caretRect(at: selection.location), color: insertionPointColor, turnedOn: true)
        }
    }

    /// Whether the insertion point shows: the view edits, has the focus and nothing is selected.
    @objc var shouldDrawInsertionPoint: Bool { selection.length == 0 && moreRanges.isEmpty && isEditable && window?.firstResponder === self }

    /// Fills the insertion point's rectangle with the color when it is on.
    @objc(drawInsertionPointInRect:color:turnedOn:) func drawInsertionPoint(in rect: NSRect, color: NSColor, turnedOn flag: Bool) {
        guard flag else { return }
        color.setFill()
        NSBezierPath.fill(rect)
    }

    /// Fills the rectangle with the background color, if the view draws it.
    @objc(drawViewBackgroundInRect:) func drawBackground(in rect: NSRect) {
        guard drawsBackground else { return }
        backgroundColor.setFill()
        NSBezierPath.fill(rect)
    }

    // MARK: Links and attachments

    /// Follows a link: the delegate is told and may handle it.
    @objc(clickedOnLink:atIndex:) func clicked(onLink link: Any, at charIndex: UInt) {
        _ = viewDelegate?.textView?(self, clickedOnLink: link, at: charIndex)
    }

    /// The link at an index, if the character there has one.
    @nonobjc private final func link(at index: Int) -> Any? {
        guard let storage = heldStorage, index < storage.length else { return nil }
        return storage.attribute(NSAttributedString.Key("NSLink"), at: index, effectiveRange: nil)
    }

    /// The attachment at an index, if the character there is one.
    @nonobjc private final func attachment(at index: Int) -> NSTextAttachment? {
        guard let storage = heldStorage, index < storage.length else { return nil }
        return storage.attribute(.attachment, at: index, effectiveRange: nil) as? NSTextAttachment
    }

    /// The rectangle a character's glyph takes in the view.
    @nonobjc private final func glyphRect(at index: Int) -> NSRect {
        guard let manager = heldManager, let container = heldContainer else { return .zero }
        return manager.boundingRect(forGlyphRange: NSRange(location: index, length: 1), in: container).offsetBy(dx: textContainerOrigin.x, dy: textContainerOrigin.y)
    }

    // MARK: The mouse and keys

    /// A click places the insertion point, a double click selects a word and a triple click a paragraph; a click on a link follows it and a click on an attachment tells the delegate.
    @objc(mouseDown:) public override func mouseDown(with event: NSEvent) {
        guard isSelectable || isEditable else { return }
        _ = window?.makeFirstResponder(self)
        let point = convert(event.locationInWindow, from: nil)
        let index = Int(characterIndexForInsertion(at: point))
        let hit = [index, index - 1].first { $0 >= 0 && glyphRect(at: $0).contains(point) }
        if let hit, let attached = attachment(at: hit), let cell = attached.attachmentCell {
            let rect = glyphRect(at: hit)
            if event.clickCount == 2 {
                viewDelegate?.textView?(self, doubleClickedOn: cell, in: rect, at: UInt(hit))
            } else {
                viewDelegate?.textView?(self, clickedOn: cell, in: rect, at: UInt(hit))
            }
            return
        }
        if event.clickCount == 1, let hit, let link = link(at: hit) {
            clicked(onLink: link, at: UInt(hit))
            return
        }
        switch event.clickCount {
        case 2:
            selectedRange = selectionRange(forProposedRange: NSRange(location: index, length: 0), granularity: .selectByWord)
        case 3...:
            selectedRange = selectionRange(forProposedRange: NSRange(location: index, length: 0), granularity: .selectByParagraph)
        default:
            breakUndoCoalescing()
            move(to: index, extending: event.modifierFlags.contains(.shift))
        }
        updateFontPanel()
    }

    @objc(mouseDragged:) public override func mouseDragged(with event: NSEvent) {
        guard isSelectable || isEditable else { return }
        move(to: Int(characterIndexForInsertion(at: convert(event.locationInWindow, from: nil))), extending: true)
    }

    @objc public override func becomeFirstResponder() -> Bool { needsDisplay = true; return true }

    /// Gives up the focus. A field editor asks its delegate (after a change) whether editing may end, and tells it that it ended; a plain view ends its editing session.
    @objc public override func resignFirstResponder() -> Bool {
        if fieldEnding { return true }
        needsDisplay = true
        if isFieldEditor, delegateTarget != nil { return endFieldEditing(movement: TextMovement.other) }
        endChange()
        return true
    }

    /// Ends a field editor's editing with the movement that ended it: after a change the delegate is asked first, unless the window forces the end; then the delegate and observers hear that editing ended.
    /// QUIRK: the end is announced even when nothing changed, while the question comes only after a change; observed on macOS 27.0.1 through NSTextField's delegate, pinned by TextFieldTests.
    @nonobjc final func endFieldEditing(movement: Int) -> Bool {
        if editingBegan, !fieldForcesEnd, delegate?.textShouldEndEditing?(self) == false { return false }
        editingBegan = false
        coalescing = false
        markedChars = nil
        fieldEnding = true
        defer { fieldEnding = false }
        let note = Notification(name: textDidEndEditing, object: self, userInfo: ["NSTextMovement": movement])
        delegate?.textDidEndEditing?(note)
        NotificationCenter.default.post(note)
        return true
    }

    /// Ends a field editor's editing without asking its delegate, as the window does for endEditingFor:.
    @nonobjc final func forceEndFieldEditing() -> Bool {
        fieldForcesEnd = true
        defer { fieldForcesEnd = false }
        return endFieldEditing(movement: TextMovement.other)
    }

    /// Marks the view as a secure field's editor, or not.
    @nonobjc final func setSecureEntry(_ secure: Bool) { secureEntry = secure }

    /// Gives the key to the input context, which makes text or a command of it by the standard key bindings; a key that is neither goes up the responder chain.
    @objc(keyDown:) public override func keyDown(with event: NSEvent) {
        guard isEditable || isSelectable, let context = inputContext, context.handle(event) else { return super.keyDown(with: event) }
    }

    /// Runs a command: the delegate may take it, else the view performs it if it can, else it goes up the responder chain.
    @objc(doCommandBySelector:) public override func doCommand(by selector: Selector) {
        if let target = delegateTarget, target.responds(to: #selector(NSTextViewDelegate.textView(_:doCommandBy:))),
           unsafeBitCast(target, to: (any NSTextViewDelegate).self).textView?(self, doCommandBy: selector) == true {
            return
        }
        if responds(to: selector) {
            _ = perform(selector, with: nil)
        } else {
            _ = nextResponder?.tryToPerform(selector, with: nil)
        }
    }

    // MARK: Commands

    @objc(moveLeft:) public override func moveLeft(_ sender: Any?) { move(to: selection.collapsedMove(left: true, in: units)) }
    @objc(moveRight:) public override func moveRight(_ sender: Any?) { move(to: selection.collapsedMove(left: false, in: units)) }
    @objc(moveBackward:) public override func moveBackward(_ sender: Any?) { move(to: selection.collapsedMove(left: true, in: units)) }
    @objc(moveForward:) public override func moveForward(_ sender: Any?) { move(to: selection.collapsedMove(left: false, in: units)) }
    @objc(moveUp:) public override func moveUp(_ sender: Any?) { move(to: vertical(-1)) }
    @objc(moveDown:) public override func moveDown(_ sender: Any?) { move(to: vertical(1)) }
    @objc(pageUp:) public override func pageUp(_ sender: Any?) { move(to: paged(down: false)) }
    @objc(pageDown:) public override func pageDown(_ sender: Any?) { move(to: paged(down: true)) }
    /// Moves a page up, extending the selection.
    @objc(pageUpAndModifySelection:) public override func pageUpAndModifySelection(_ sender: Any?) { move(to: paged(down: false), extending: true) }
    /// Moves a page down, extending the selection.
    @objc(pageDownAndModifySelection:) public override func pageDownAndModifySelection(_ sender: Any?) { move(to: paged(down: true), extending: true) }
    @objc(moveWordLeft:) public override func moveWordLeft(_ sender: Any?) { move(to: selection.word(forward: false, in: units)) }
    @objc(moveWordRight:) public override func moveWordRight(_ sender: Any?) { move(to: selection.word(forward: true, in: units)) }
    @objc(moveWordBackward:) public override func moveWordBackward(_ sender: Any?) { move(to: selection.word(forward: false, in: units)) }
    @objc(moveWordForward:) public override func moveWordForward(_ sender: Any?) { move(to: selection.word(forward: true, in: units)) }
    @objc(moveToLeftEndOfLine:) public override func moveToLeftEndOfLine(_ sender: Any?) { move(to: lineStart) }
    @objc(moveToRightEndOfLine:) public override func moveToRightEndOfLine(_ sender: Any?) { move(to: lineEnd) }
    @objc(moveToBeginningOfLine:) public override func moveToBeginningOfLine(_ sender: Any?) { move(to: lineStart) }
    @objc(moveToEndOfLine:) public override func moveToEndOfLine(_ sender: Any?) { move(to: lineEnd) }
    @objc(moveToBeginningOfParagraph:) public override func moveToBeginningOfParagraph(_ sender: Any?) { move(to: paragraphStart) }
    @objc(moveToEndOfParagraph:) public override func moveToEndOfParagraph(_ sender: Any?) { move(to: paragraphEnd) }
    @objc(moveToBeginningOfDocument:) public override func moveToBeginningOfDocument(_ sender: Any?) { move(to: 0) }
    @objc(moveToEndOfDocument:) public override func moveToEndOfDocument(_ sender: Any?) { move(to: units.count) }
    @objc(moveLeftAndModifySelection:) public override func moveLeftAndModifySelection(_ sender: Any?) { move(to: selection.step(left: true, in: units), extending: true) }
    @objc(moveRightAndModifySelection:) public override func moveRightAndModifySelection(_ sender: Any?) { move(to: selection.step(left: false, in: units), extending: true) }
    @objc(moveBackwardAndModifySelection:) public override func moveBackwardAndModifySelection(_ sender: Any?) { move(to: selection.step(left: true, in: units), extending: true) }
    @objc(moveForwardAndModifySelection:) public override func moveForwardAndModifySelection(_ sender: Any?) { move(to: selection.step(left: false, in: units), extending: true) }
    @objc(moveUpAndModifySelection:) public override func moveUpAndModifySelection(_ sender: Any?) { move(to: vertical(-1), extending: true) }
    @objc(moveDownAndModifySelection:) public override func moveDownAndModifySelection(_ sender: Any?) { move(to: vertical(1), extending: true) }
    @objc(moveWordLeftAndModifySelection:) public override func moveWordLeftAndModifySelection(_ sender: Any?) { move(to: selection.word(forward: false, in: units), extending: true) }
    @objc(moveWordRightAndModifySelection:) public override func moveWordRightAndModifySelection(_ sender: Any?) { move(to: selection.word(forward: true, in: units), extending: true) }
    @objc(moveWordBackwardAndModifySelection:) public override func moveWordBackwardAndModifySelection(_ sender: Any?) { move(to: selection.word(forward: false, in: units), extending: true) }
    @objc(moveWordForwardAndModifySelection:) public override func moveWordForwardAndModifySelection(_ sender: Any?) { move(to: selection.word(forward: true, in: units), extending: true) }
    @objc(moveToLeftEndOfLineAndModifySelection:) public override func moveToLeftEndOfLineAndModifySelection(_ sender: Any?) { move(to: lineStart, extending: true) }
    @objc(moveToRightEndOfLineAndModifySelection:) public override func moveToRightEndOfLineAndModifySelection(_ sender: Any?) { move(to: lineEnd, extending: true) }
    @objc(moveToBeginningOfLineAndModifySelection:) public override func moveToBeginningOfLineAndModifySelection(_ sender: Any?) { move(to: lineStart, extending: true) }
    @objc(moveToEndOfLineAndModifySelection:) public override func moveToEndOfLineAndModifySelection(_ sender: Any?) { move(to: lineEnd, extending: true) }
    @objc(moveToBeginningOfParagraphAndModifySelection:) public override func moveToBeginningOfParagraphAndModifySelection(_ sender: Any?) { move(to: paragraphStart, extending: true) }
    @objc(moveToEndOfParagraphAndModifySelection:) public override func moveToEndOfParagraphAndModifySelection(_ sender: Any?) { move(to: paragraphEnd, extending: true) }
    @objc(moveToBeginningOfDocumentAndModifySelection:) public override func moveToBeginningOfDocumentAndModifySelection(_ sender: Any?) { move(to: 0, extending: true) }
    @objc(moveToEndOfDocumentAndModifySelection:) public override func moveToEndOfDocumentAndModifySelection(_ sender: Any?) { move(to: units.count, extending: true) }
    @objc(deleteBackward:) public override func deleteBackward(_ sender: Any?) { deleteUp(to: selection.step(left: true, in: units)) }
    @objc(deleteForward:) public override func deleteForward(_ sender: Any?) { deleteUp(to: selection.step(left: false, in: units)) }
    @objc(deleteWordBackward:) public override func deleteWordBackward(_ sender: Any?) { deleteUp(to: selection.word(forward: false, in: units)) }
    @objc(deleteWordForward:) public override func deleteWordForward(_ sender: Any?) { deleteUp(to: selection.word(forward: true, in: units)) }
    @objc(deleteToBeginningOfLine:) public override func deleteToBeginningOfLine(_ sender: Any?) { deleteUp(to: lineStart) }
    @objc(deleteToEndOfLine:) public override func deleteToEndOfLine(_ sender: Any?) { deleteUp(to: lineEnd) }
    @objc(deleteToEndOfParagraph:) public override func deleteToEndOfParagraph(_ sender: Any?) { deleteUp(to: paragraphEnd) }

    /// A new line; a field editor ends editing with the return movement instead.
    /// QUIRK: in a field editor return ends editing with movement 16 and tab with 17, shift-tab with 18; observed on macOS 27.0.1 through NSTextField's delegate, pinned by TextFieldTests.
    @objc(insertNewline:) public override func insertNewline(_ sender: Any?) {
        if isFieldEditor { _ = endFieldEditing(movement: TextMovement.return) } else { typeText("\n") }
    }
    /// A tab; a field editor ends editing with the tab movement instead.
    @objc(insertTab:) public override func insertTab(_ sender: Any?) {
        if isFieldEditor { _ = endFieldEditing(movement: TextMovement.tab) } else { typeText("\t") }
    }
    /// A field editor ends editing with the backtab movement; a plain view does nothing.
    @objc(insertBacktab:) public override func insertBacktab(_ sender: Any?) {
        if isFieldEditor { _ = endFieldEditing(movement: TextMovement.backtab) }
    }
    @objc(insertNewlineIgnoringFieldEditor:) public override func insertNewlineIgnoringFieldEditor(_ sender: Any?) { typeText("\n") }
    @objc(insertTabIgnoringFieldEditor:) public override func insertTabIgnoringFieldEditor(_ sender: Any?) { typeText("\t") }

    // MARK: The ruler and the font panel

    /// Whether the ruler shows; only a view that uses the ruler shows it. There is no ruler view here, only the state.
    @objc(rulerVisible) public override var isRulerVisible: Bool {
        @objc(isRulerVisible) get { rulerShown }
        set { rulerShown = newValue && rulerFlag }
    }

    /// Shows or hides the ruler.
    @objc(toggleRuler:) public override func toggleRuler(_ sender: Any?) { isRulerVisible = !rulerShown }

    /// Brings the ruler up to date with the selection; there is no ruler view to update.
    @objc func updateRuler() {}

    /// Tells the shared font manager the font of the selection, and whether it holds more than one, when the view uses the font panel and has the focus.
    @objc func updateFontPanel() {
        guard usesFontPanel, window?.firstResponder === self, let storage = heldStorage else { return }
        let range = selection.range
        var fonts: [NSFont] = []
        if range.length > 0 {
            storage.enumerateAttribute(.font, in: range, options: []) { value, _, _ in if let font = value as? NSFont { fonts.append(font) } }
        }
        let font = fonts.first ?? typingAttributes[.font] as? NSFont ?? NSFont.userFont(ofSize: 12)!
        NSFontManager.shared.setSelectedFont(font, isMultiple: Set(fonts.map(\.fontName)).count > 1 || Set(fonts.map(\.pointSize)).count > 1)
    }

    /// Converts the fonts of the selection (all of plain text) by the font manager that sent it; with nothing selected, the typing font.
    @objc(changeFont:) public override func changeFont(_ sender: Any?) {
        guard let manager = sender as? NSFontManager, let storage = heldStorage else { return }
        let ranges = (rangesForUserCharacterAttributeChange ?? []).map(\.rangeValue).filter { $0.length > 0 }
        if ranges.isEmpty {
            var attributes = typingAttributes
            attributes[.font] = manager.convert(attributes[.font] as? NSFont ?? NSFont.userFont(ofSize: 12)!)
            typingAttributes = attributes
            return
        }
        guard shouldChangeText(inRanges: ranges.map { NSValue(range: $0) }, replacementStrings: nil) else { return }
        storage.beginEditing()
        for range in ranges {
            storage.enumerateAttribute(.font, in: range, options: []) { value, run, _ in
                let font = value as? NSFont ?? NSFont.userFont(ofSize: 12)!
                storage.addAttribute(.font, value: manager.convert(font), range: run)
            }
        }
        storage.endEditing()
        didChangeText()
        tile()
    }

    // MARK: TextKit 2 and other settings

    /// The container's TextKit 2 layout manager; behind textLayoutManager.
    @objc(_compatViewTextLayoutManager) private weak var modernManagerRef: NSTextLayoutManager?
    /// That layout manager's content storage; behind textContentStorage.
    @objc(_compatViewTextContentStorage) private weak var contentStorageRef: NSTextContentStorage?

    /// Follows the container's TextKit 2 layout manager and its content storage.
    @nonobjc final func refreshModernText() {
        let manager = heldContainer?.textLayoutManager
        modernManagerRef = manager
        contentStorageRef = manager?.textContentManager as? NSTextContentStorage
    }

    /// The orientation set.
    @objc var layoutOrientation: NSLayoutManager.TextLayoutOrientation { orientation }
    /// Keeps the orientation and redraws.
    @objc(setLayoutOrientation:) func setLayoutOrientation(_ orientation: NSLayoutManager.TextLayoutOrientation) {
        self.orientation = orientation
        needsDisplay = true
    }

    /// Whether colors adapt to a dark appearance; kept for the program to read back.
    @objc var usesAdaptiveColorMappingForDarkAppearance: Bool {
        get { adaptiveColors }
        set { adaptiveColors = newValue }
    }

    /// The types pasting and dropping can read: rich text, attachments, web text and links, plain text, files, colors, fonts and rulers.
    /// QUIRK: the types are listed under their older names (NSStringPboardType and the like), the same for rich and plain
    /// text; observed on macOS 27.0.1, pinned by TextViewCommandTests.
    @objc var readablePasteboardTypes: [NSPasteboard.PasteboardType] { TextViewPasteboardTypes.readable }

    /// An empty-framed scroll view with a vertical scroller, holding a text view that resizes with it.
    /// QUIRK: the scroll view's frame is zero and the text view's autoresizing mask is width and height; observed on
    /// macOS 27.0.1, pinned by TextKitTests.
    @objc class func scrollableTextView() -> NSScrollView {
        let scrollView = NSScrollView(frame: .zero)
        scrollView.hasVerticalScroller = true
        let textView = NSTextView(frame: .zero)
        textView.autoresizingMask = [.width, .height]
        scrollView.documentView = textView
        return scrollView
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeTextViewState(coder)
    }
}

extension TextSelection {
    /// The selected range.
    var range: NSRange { NSRange(location: location, length: length) }
}
#endif
