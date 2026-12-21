#if os(macOS)
import Foundation
import AppKitPrivate

// A text view over a text storage, a layout manager and a container. The
// editing commands, the selection and the movement follow the logic of
// TextSelection and TextNavigation; positions of lines come from the layout
// manager. The defaults and the notifications were read from the system's
// text view (macOS 27.0.1) and are pinned by TextViewTests.

private final class SelectionBox: NSObject { var value = TextSelection() }

private let selectionChanged = Notification.Name("NSTextViewDidChangeSelectionNotification")

@objc @implementation
extension NSTextView {
    private var selectionBox = SelectionBox()
    @nonobjc private final var selection: TextSelection { get { selectionBox.value } set { selectionBox.value = newValue } }
    private var heldContainer: NSTextContainer?
    private var heldManager: NSLayoutManager?
    private var heldStorage: NSTextStorage?
    private var insets = NSSize.zero
    private var typingStore: [NSAttributedString.Key: Any]?
    private var insertionColor: NSColor? = NSColor.textInsertionPointColor
    private var selectedAttributes: [NSAttributedString.Key: Any] = [.foregroundColor: NSColor.selectedTextColor, .backgroundColor: NSColor.selectedTextBackgroundColor]
    private var linkAttributes: [NSAttributedString.Key: Any]? = [.foregroundColor: NSColor.linkColor, .underlineStyle: 1]
    private var paragraphDefault: NSParagraphStyle?
    private var undoFlag = false
    private var rulerFlag = true
    private var spellFlag = false
    private var backgroundChangeFlag = false
    private var quoteFlag = true
    private var editingBegan = false
    private var tiling = false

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

    /// Reads a text view: the view's own settings, with a text system of its own.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUpTextSystem()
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

    @nonobjc private final func attach(_ container: NSTextContainer) {
        heldContainer = container
        heldManager = container.layoutManager
        container.textView = self
    }

    // MARK: The text system

    /// The container.
    @objc var textContainer: NSTextContainer? {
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

    /// The layout manager.
    @objc var layoutManager: NSLayoutManager? { heldManager }
    /// The text storage.
    @objc var textStorage: NSTextStorage? { heldStorage }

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

    // MARK: Typing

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
    @objc var insertionPointColor: NSColor { get { insertionColor ?? NSColor.textInsertionPointColor } set { insertionColor = newValue } }
    @objc var defaultParagraphStyle: NSParagraphStyle? { get { paragraphDefault } set { paragraphDefault = newValue } }
    @objc var allowsUndo: Bool { get { undoFlag } set { undoFlag = newValue } }
    @objc var usesRuler: Bool { get { rulerFlag } set { rulerFlag = newValue } }
    @objc(continuousSpellCheckingEnabled) var isContinuousSpellCheckingEnabled: Bool { @objc(isContinuousSpellCheckingEnabled) get { spellFlag } set { spellFlag = newValue } }
    @objc var allowsDocumentBackgroundColorChange: Bool { get { backgroundChangeFlag } set { backgroundChangeFlag = newValue } }
    @objc(automaticQuoteSubstitutionEnabled) var isAutomaticQuoteSubstitutionEnabled: Bool { @objc(isAutomaticQuoteSubstitutionEnabled) get { quoteFlag } set { quoteFlag = newValue } }

    @nonobjc private final var viewDelegate: (any NSTextViewDelegate)? { delegate as? any NSTextViewDelegate }

    /// Asks the delegate, and refuses when the view is not editable.
    @objc(shouldChangeTextInRange:replacementString:) func shouldChangeText(in affectedCharRange: NSRange, replacementString: String?) -> Bool {
        guard isEditable else { return false }
        return viewDelegate?.textView?(self, shouldChangeTextIn: affectedCharRange, replacementString: replacementString) ?? true
    }

    /// Tells the delegate and the notification center that the text changed.
    @objc func didChangeText() {
        let note = Notification(name: textDidChange, object: self)
        delegate?.textDidChange?(note)
        NotificationCenter.default.post(note)
    }

    /// Types at the selection.
    @objc(insertText:) public override func insertText(_ insertString: Any) { insertText(insertString, replacementRange: NSRange(location: NSNotFound, length: 0)) }

    /// Types over the range (the selection when its location is NSNotFound): the delegate is asked, the text is replaced with the typing attributes, the insertion point goes after it, and the delegate and observers hear of it.
    /// QUIRK: editing begins and ends around a typed change when the view is not the first responder, announced in the order begin, selection change, change, end; observed on macOS 27.0.1, pinned by TextViewTests.
    @objc(insertText:replacementRange:) func insertText(_ insertString: Any, replacementRange: NSRange) {
        guard let storage = heldStorage else { return }
        let range = replacementRange.location == NSNotFound ? selection.range : replacementRange
        let isAttributed = insertString is NSAttributedString
        let text = (insertString as? NSAttributedString)?.string ?? (insertString as? String) ?? ""
        guard NSMaxRange(range) <= storage.length, shouldChangeText(in: range, replacementString: text) else { return }
        let temporary = beginChange()
        storage.beginEditing()
        if let attributed = insertString as? NSAttributedString, isAttributed {
            storage.replaceCharacters(in: range, with: attributed)
        } else {
            storage.replaceCharacters(in: range, with: text)
            let inserted = NSRange(location: range.location, length: (text as NSString).length)
            if inserted.length > 0 { storage.setAttributes(typingAttributes, range: inserted) }
        }
        storage.endEditing()
        moveInsertionPoint(to: range.location + (text as NSString).length)
        didChangeText()
        if temporary { endChange() }
    }

    @nonobjc private final func beginChange() -> Bool {
        let temporary = window?.firstResponder !== self
        if !editingBegan {
            editingBegan = true
            let note = Notification(name: textDidBeginEditing, object: self)
            delegate?.textDidBeginEditing?(note)
            NotificationCenter.default.post(note)
        }
        return temporary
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

    @objc(delete:) public override func delete(_ sender: Any?) { if selection.length > 0 { typeText("") } }
    @objc(paste:) public override func paste(_ sender: Any?) {
        guard let text = NSPasteboard.general.string(forType: .string) else { return }
        typeText(text)
    }
    @objc(cut:) public override func cut(_ sender: Any?) { copy(sender); delete(sender) }

    // MARK: Selection

    /// The selected range.
    @objc public override var selectedRange: NSRange {
        get { selection.range }
        set { setSelectedRange(newValue, affinity: .downstream, stillSelecting: false) }
    }

    /// The selected ranges: one.
    @objc var selectedRanges: [NSValue] {
        get { [NSValue(range: selection.range)] }
        set { if let first = newValue.first { selectedRange = first.rangeValue } }
    }

    @objc(setSelectedRanges:affinity:stillSelecting:) func setSelectedRanges(_ ranges: [NSValue], affinity: NSSelectionAffinity, stillSelecting stillSelectingFlag: Bool) {
        if let first = ranges.first { setSelectedRange(first.rangeValue, affinity: affinity, stillSelecting: stillSelectingFlag) }
    }

    /// Selects the range, kept inside the text; the delegate and observers hear of it.
    @objc(setSelectedRange:affinity:stillSelecting:) func setSelectedRange(_ charRange: NSRange, affinity: NSSelectionAffinity, stillSelecting stillSelectingFlag: Bool) {
        selection.select(location: charRange.location, length: charRange.length, textLength: length)
        typingStore = nil
        selectionDidChange()
    }

    @objc var selectionAffinity: NSSelectionAffinity { .downstream }

    @nonobjc private final func selectionDidChange() {
        needsDisplay = true
        let note = Notification(name: selectionChanged, object: self)
        viewDelegate?.textViewDidChangeSelection?(note)
        NotificationCenter.default.post(note)
    }

    @nonobjc private final func move(to position: Int, extending: Bool = false) {
        selection.move(to: position, extending: extending, textLength: length)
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

    /// Draws the background, the selection, the text and the insertion point.
    @objc(drawRect:) public override func draw(_ dirtyRect: NSRect) {
        if drawsBackground, let color = Optional(backgroundColor) {
            color.setFill()
            NSBezierPath.fill(dirtyRect)
        }
        guard let manager = heldManager, let container = heldContainer, let context = NSGraphicsContext.current else { return }
        let origin = textContainerOrigin
        let glyphs = manager.glyphRange(for: container)
        if selection.length > 0 {
            let color = selectedAttributes[.backgroundColor] as? NSColor ?? NSColor.selectedTextBackgroundColor
            color.setFill()
            var index = selection.location
            while index < selection.location + selection.length {
                var line = NSRange()
                _ = manager.lineFragmentRect(forGlyphAt: UInt(index), effectiveRange: &line)
                if line.length == 0 { break }
                let part = NSIntersectionRange(line, selection.range)
                var box = manager.boundingRect(forGlyphRange: part, in: container)
                box = box.offsetBy(dx: origin.x, dy: origin.y)
                NSBezierPath.fill(box)
                index = NSMaxRange(line)
            }
        }
        manager.drawBackground(forGlyphRange: glyphs, at: origin)
        manager.drawGlyphs(forGlyphRange: glyphs, at: origin)
        if selection.length == 0, isEditable, window?.firstResponder === self {
            insertionPointColor.setFill()
            NSBezierPath.fill(caretRect(at: selection.location))
        }
        _ = context
    }

    // MARK: The mouse and keys

    @objc(mouseDown:) public override func mouseDown(with event: NSEvent) {
        guard isSelectable || isEditable else { return }
        _ = window?.makeFirstResponder(self)
        let index = Int(characterIndexForInsertion(at: convert(event.locationInWindow, from: nil)))
        switch event.clickCount {
        case 2:
            let word = TextNavigation.wordRange(in: units, at: min(index, max(length - 1, 0)))
            setSelectedRange(NSRange(location: word.location, length: word.length), affinity: .downstream, stillSelecting: false)
        case 3...:
            let paragraph = TextNavigation.paragraphRange(in: units, at: index).full
            setSelectedRange(NSRange(location: paragraph.location, length: paragraph.length), affinity: .downstream, stillSelecting: false)
        default:
            move(to: index)
        }
    }

    @objc(mouseDragged:) public override func mouseDragged(with event: NSEvent) {
        guard isSelectable || isEditable else { return }
        move(to: Int(characterIndexForInsertion(at: convert(event.locationInWindow, from: nil))), extending: true)
    }

    @objc public override func becomeFirstResponder() -> Bool { needsDisplay = true; return true }

    @objc public override func resignFirstResponder() -> Bool {
        endChange()
        needsDisplay = true
        return true
    }

    /// Typed characters go in; the arrow, delete, return and tab keys run the matching commands, with option for words, command for lines and documents, and shift to extend the selection.
    @objc(keyDown:) public override func keyDown(with event: NSEvent) {
        guard isEditable || isSelectable, let typed = event.characters, !typed.isEmpty else { return super.keyDown(with: event) }
        let flags = event.modifierFlags
        let shift = flags.contains(.shift), command = flags.contains(.command), option = flags.contains(.option)
        let suffix = shift ? "AndModifySelection:" : ":"
        var action: String?
        switch typed.unicodeScalars.first?.value {
        case 0xF702: action = (command ? "moveToLeftEndOfLine" : option ? "moveWordLeft" : "moveLeft") + suffix
        case 0xF703: action = (command ? "moveToRightEndOfLine" : option ? "moveWordRight" : "moveRight") + suffix
        case 0xF700: action = (command ? "moveToBeginningOfDocument" : "moveUp") + suffix
        case 0xF701: action = (command ? "moveToEndOfDocument" : "moveDown") + suffix
        case 0xF729: action = "moveToLeftEndOfLine" + suffix
        case 0xF72B: action = "moveToRightEndOfLine" + suffix
        case 0xF72C: action = "pageUp:"
        case 0xF72D: action = "pageDown:"
        case 0xF728: action = option ? "deleteWordForward:" : "deleteForward:"
        case 0x7f, 0x8: action = command ? "deleteToBeginningOfLine:" : option ? "deleteWordBackward:" : "deleteBackward:"
        case 0xD, 0x3: action = "insertNewline:"
        case 0x9: action = shift ? "insertBacktab:" : "insertTab:"
        default: break
        }
        if let action {
            _ = perform(NSSelectorFromString(action), with: self)
            return
        }
        guard isEditable, !command, !flags.contains(.control),
              typed.unicodeScalars.allSatisfy({ $0.value >= 0x20 && !(0xF700...0xF8FF).contains($0.value) }) else { return super.keyDown(with: event) }
        insertText(typed)
    }

    // MARK: Commands

    @objc(moveLeft:) public override func moveLeft(_ sender: Any?) { move(to: selection.collapsedMove(left: true, in: units)) }
    @objc(moveRight:) public override func moveRight(_ sender: Any?) { move(to: selection.collapsedMove(left: false, in: units)) }
    @objc(moveBackward:) public override func moveBackward(_ sender: Any?) { move(to: selection.collapsedMove(left: true, in: units)) }
    @objc(moveForward:) public override func moveForward(_ sender: Any?) { move(to: selection.collapsedMove(left: false, in: units)) }
    @objc(moveUp:) public override func moveUp(_ sender: Any?) { move(to: vertical(-1)) }
    @objc(moveDown:) public override func moveDown(_ sender: Any?) { move(to: vertical(1)) }
    @objc(pageUp:) public override func pageUp(_ sender: Any?) { move(to: vertical(-30)) }
    @objc(pageDown:) public override func pageDown(_ sender: Any?) { move(to: vertical(30)) }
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
    @objc(moveToBeginningOfDocumentAndModifySelection:) public override func moveToBeginningOfDocumentAndModifySelection(_ sender: Any?) { move(to: 0, extending: true) }
    @objc(moveToEndOfDocumentAndModifySelection:) public override func moveToEndOfDocumentAndModifySelection(_ sender: Any?) { move(to: units.count, extending: true) }
    @objc(deleteBackward:) public override func deleteBackward(_ sender: Any?) { deleteUp(to: selection.step(left: true, in: units)) }
    @objc(deleteForward:) public override func deleteForward(_ sender: Any?) { deleteUp(to: selection.step(left: false, in: units)) }
    @objc(deleteWordBackward:) public override func deleteWordBackward(_ sender: Any?) { deleteUp(to: selection.word(forward: false, in: units)) }
    @objc(deleteWordForward:) public override func deleteWordForward(_ sender: Any?) { deleteUp(to: selection.word(forward: true, in: units)) }
    @objc(deleteToBeginningOfLine:) public override func deleteToBeginningOfLine(_ sender: Any?) { deleteUp(to: lineStart) }
    @objc(deleteToEndOfLine:) public override func deleteToEndOfLine(_ sender: Any?) { deleteUp(to: lineEnd) }
    @objc(insertNewline:) public override func insertNewline(_ sender: Any?) { typeText("\n") }
    @objc(insertTab:) public override func insertTab(_ sender: Any?) { typeText("\t") }
    @objc(insertNewlineIgnoringFieldEditor:) public override func insertNewlineIgnoringFieldEditor(_ sender: Any?) { typeText("\n") }
    @objc(insertTabIgnoringFieldEditor:) public override func insertTabIgnoringFieldEditor(_ sender: Any?) { typeText("\t") }
    @objc(insertBacktab:) public override func insertBacktab(_ sender: Any?) {}
}

extension TextSelection {
    /// The selected range.
    var range: NSRange { NSRange(location: location, length: length) }
}
#endif
