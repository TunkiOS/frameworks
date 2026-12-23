#if os(macOS)
import Foundation
import AppKitPrivate

// The text storage keeps its characters and attributes in an attributed
// string of Foundation's and answers the four primitives of a mutable
// attributed string from it, so the others of that class (appending,
// inserting, `mutableString`, the attribute helpers) work through them.
// Every primitive records the change with `edited(_:range:changeInLength:)`.
// Black-box facts below were read from macOS 27.0.1's text storage through
// its public API and are pinned by TextStorageTests.

private let willProcess = Notification.Name("NSTextStorageWillProcessEditingNotification")
private let didProcess = Notification.Name("NSTextStorageDidProcessEditingNotification")

@objc @implementation
extension NSTextStorage {
    private var contents = NSMutableAttributedString()
    private weak var delegateObject: (any NSTextStorageDelegate)?
    private var managers: [NSLayoutManager] = []
    private var editDepth = 0
    private var pendingMask = NSTextStorageEditActions(rawValue: 0)
    private var pendingRange = NSRange(location: NSNotFound, length: 0)
    private var pendingDelta = 0
    private weak var observerObject: (any NSTextStorageObserving)?
    /// Counts the processed editings, so caches built from the text know when they are stale.
    @nonobjc final var revision = 0

    /// An empty text.
    @objc public override init() { super.init() }

    /// A text with the string and attributes; characters without a font get the default one.
    @objc(initWithString:attributes:) public override init(string str: String, attributes attrs: [NSAttributedString.Key: Any]?) {
        super.init()
        contents = NSMutableAttributedString(string: str, attributes: attrs)
        fixFonts(in: NSRange(location: 0, length: contents.length))
    }

    /// A text with the string and no attributes.
    @objc(initWithString:) public override convenience init(string str: String) { self.init(string: str, attributes: nil) }

    /// A text with the contents of the attributed string.
    @objc(initWithAttributedString:) public override init(attributedString attrStr: NSAttributedString) {
        super.init()
        contents = NSMutableAttributedString(attributedString: attrStr)
        fixFonts(in: NSRange(location: 0, length: contents.length))
    }

    /// Reads the contents an archive holds.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        if let text = ArchivedText.text(coder) { contents = NSMutableAttributedString(attributedString: text) }
        delegateObject = coder.requiresSecureCoding ? nil : coder.decodeObject(forKey: "NSDelegate") as? any NSTextStorageDelegate
    }

    /// Makes a text from a string put on a pasteboard.
    @objc(initWithPasteboardPropertyList:ofType:) public required init?(pasteboardPropertyList propertyList: Any, ofType type: NSPasteboard.PasteboardType) {
        guard let string = propertyList as? String else { return nil }
        super.init()
        contents = NSMutableAttributedString(string: string)
        fixFonts(in: NSRange(location: 0, length: contents.length))
    }

    /// A text storage archives securely.
    @objc(supportsSecureCoding) public override class var supportsSecureCoding: Bool { true }

    /// Writes the contents.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        ArchivedText.write(contents, coder)
        if let delegateObject { coder.encodeConditionalObject(delegateObject, forKey: "NSDelegate") }
    }

    /// The characters.
    @objc public override var string: String { contents.string }

    /// The attributes at a position and the range they hold over.
    @objc(attributesAtIndex:effectiveRange:) public override func attributes(at location: Int, effectiveRange range: NSRangePointer?) -> [NSAttributedString.Key: Any] {
        contents.attributes(at: location, effectiveRange: range)
    }

    /// Replaces characters; the new ones take the attributes of the ones replaced. Reported as an edit of the characters.
    @objc(replaceCharactersInRange:withString:) public override func replaceCharacters(in range: NSRange, with str: String) {
        contents.replaceCharacters(in: range, with: str)
        let added = str.utf16.count
        edited(.editedCharacters, range: NSRange(location: range.location, length: added), changeInLength: added - range.length)
    }

    /// Replaces the attributes of a range. Reported as an edit of the attributes.
    @objc(setAttributes:range:) public override func setAttributes(_ attrs: [NSAttributedString.Key: Any]?, range: NSRange) {
        contents.setAttributes(attrs, range: range)
        edited(.editedAttributes, range: range, changeInLength: 0)
    }

    /// Starts gathering changes: nested calls are counted.
    @objc public override func beginEditing() { editDepth += 1 }
    /// Whether an editing was begun and not ended.
    @nonobjc final var isInEditing: Bool { editDepth > 0 }

    /// Ends the innermost gathering; at the outermost, pending changes are processed.
    @objc public override func endEditing() {
        editDepth = max(editDepth - 1, 0)
        if editDepth == 0 && pendingMask.rawValue != 0 { processEditing() }
    }

    /// The pending kinds of change.
    @objc var editedMask: NSTextStorageEditActions { pendingMask }
    /// The pending range, its location NSNotFound when nothing is pending.
    @objc var editedRange: NSRange { pendingRange }
    /// The pending change in length.
    @objc var changeInLength: Int { pendingDelta }

    /// The delegate.
    @objc weak var delegate: (any NSTextStorageDelegate)? {
        get { delegateObject }
        set { delegateObject = newValue }
    }

    /// Adds a change to the pending ones; outside of `beginEditing` and `endEditing` it is processed at once.
    @objc(edited:range:changeInLength:) func edited(_ editedMask: NSTextStorageEditActions, range editedRange: NSRange, changeInLength delta: Int) {
        pendingMask.formUnion(editedMask)
        pendingRange = pendingRange.location == NSNotFound ? editedRange : NSUnionRange(pendingRange, editedRange)
        pendingDelta += delta
        if editDepth == 0 { processEditing() }
    }

    /// Gives the delegate and observers the chance to change attributes, fixes the attributes, tells the layout managers and then the delegate and observers again, and clears the pending changes.
    /// QUIRK: the notification comes before the delegate's call, both for will and for did; the pending range and mask a delegate reads during these are the final ones, and afterwards the mask and the delta are zero and the location is NSNotFound. Observed on macOS 27.0.1, pinned by TextStorageTests.
    @objc func processEditing() {
        editDepth += 1
        NotificationCenter.default.post(name: willProcess, object: self)
        delegate?.textStorage?(self, willProcessEditing: pendingMask, range: pendingRange, changeInLength: pendingDelta)
        if pendingRange.location != NSNotFound { fixFonts(in: NSIntersectionRange(pendingRange, NSRange(location: 0, length: contents.length))) }
        let (mask, range, delta) = (pendingMask, pendingRange, pendingDelta)
        revision += 1
        for manager in managers {
            manager.processEditing(for: self, edited: mask, range: range, changeInLength: delta, invalidatedRange: range)
        }
        textStorageObserver?.processEditing(for: self, edited: mask, range: range, changeInLength: delta, invalidatedRange: range)
        NotificationCenter.default.post(name: didProcess, object: self)
        delegate?.textStorage?(self, didProcessEditing: mask, range: range, changeInLength: delta)
        pendingMask = []
        pendingRange.location = NSNotFound
        pendingDelta = 0
        editDepth -= 1
    }

    /// Characters without a font get Helvetica 12 at the end of every editing; attributes are never fixed in advance.
    @nonobjc private final func fixFonts(in range: NSRange) {
        guard range.length > 0, let fallback = NSFont.userFont(ofSize: 12) else { return }
        contents.enumerateAttribute(.font, in: range, options: []) { value, run, _ in
            if value == nil { contents.addAttribute(.font, value: fallback, range: run) }
        }
    }

    /// Attributes are fixed lazily.
    @objc var fixesAttributesLazily: Bool { true }

    /// Fixes the range at the next processing: here, now, since fixing is only the default font.
    @objc(invalidateAttributesInRange:) func invalidateAttributes(in range: NSRange) { ensureAttributesAreFixed(in: range) }

    /// Fixes the range.
    @objc(ensureAttributesAreFixedInRange:) func ensureAttributesAreFixed(in range: NSRange) {
        fixFonts(in: NSIntersectionRange(range, NSRange(location: 0, length: contents.length)))
    }

    /// The layout managers, in the order added.
    @objc var layoutManagers: [NSLayoutManager] { managers }

    /// Adds a layout manager, which hears of changes and is told this is its text.
    @objc(addLayoutManager:) func addLayoutManager(_ aLayoutManager: NSLayoutManager) {
        guard !managers.contains(where: { $0 === aLayoutManager }) else { return }
        managers.append(aLayoutManager)
        aLayoutManager.textStorage = self
    }

    /// Removes a layout manager.
    @objc(removeLayoutManager:) func removeLayoutManager(_ aLayoutManager: NSLayoutManager) {
        managers.removeAll { $0 === aLayoutManager }
        if aLayoutManager.textStorage === self { aLayoutManager.textStorage = nil }
    }

    // MARK: Observer and scripting

    /// The observer.
    @objc weak var textStorageObserver: (any NSTextStorageObserving)? {
        get { observerObject }
        set { observerObject = newValue }
    }

    /// Copies of the pieces of the text in the ranges.
    @nonobjc private final func pieces(_ ranges: [NSRange]) -> [NSTextStorage] {
        ranges.map { NSTextStorage(attributedString: contents.attributedSubstring(from: $0)) }
    }

    /// The runs of equal attributes.
    /// QUIRK: setting this, `paragraphs`, `words` or `characters` leaves the text as it was; observed on macOS 27.0.1, pinned by TextKitMoreTests.
    @objc var attributeRuns: [NSTextStorage] {
        get {
            var ranges: [NSRange] = []
            var at = 0
            while at < contents.length {
                var run = NSRange()
                _ = contents.attributes(at: at, longestEffectiveRange: &run, in: NSRange(location: at, length: contents.length - at))
                ranges.append(run)
                at = NSMaxRange(run)
            }
            return pieces(ranges)
        }
        set {}
    }

    /// The paragraphs, each with its separator.
    @objc var paragraphs: [NSTextStorage] {
        get {
            let text = contents.string as NSString
            var ranges: [NSRange] = []
            var at = 0
            while at < text.length {
                let range = text.paragraphRange(for: NSRange(location: at, length: 0))
                ranges.append(range)
                at = NSMaxRange(range)
            }
            return pieces(ranges)
        }
        set {}
    }

    /// The words.
    @objc var words: [NSTextStorage] {
        get {
            var ranges: [NSRange] = []
            (contents.string as NSString).enumerateSubstrings(in: NSRange(location: 0, length: contents.length), options: [.byWords, .substringNotRequired]) { _, range, _, _ in
                ranges.append(range)
            }
            return pieces(ranges)
        }
        set {}
    }

    /// The characters, one composed character each.
    @objc var characters: [NSTextStorage] {
        get {
            var ranges: [NSRange] = []
            (contents.string as NSString).enumerateSubstrings(in: NSRange(location: 0, length: contents.length), options: [.byComposedCharacterSequences, .substringNotRequired]) { _, range, _, _ in
                ranges.append(range)
            }
            return pieces(ranges)
        }
        set {}
    }

    /// The first character's font.
    @objc var font: NSFont? {
        get { contents.length > 0 ? contents.attribute(.font, at: 0, effectiveRange: nil) as? NSFont : nil }
        set {
            guard contents.length > 0 else { return }
            let all = NSRange(location: 0, length: contents.length)
            if let newValue { addAttribute(.font, value: newValue, range: all) } else { removeAttribute(.font, range: all) }
        }
    }

    /// The first character's color.
    @objc var foregroundColor: NSColor? {
        get { contents.length > 0 ? contents.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? NSColor : nil }
        set {
            guard contents.length > 0 else { return }
            let all = NSRange(location: 0, length: contents.length)
            if let newValue { addAttribute(.foregroundColor, value: newValue, range: all) } else { removeAttribute(.foregroundColor, range: all) }
        }
    }
}
#endif
