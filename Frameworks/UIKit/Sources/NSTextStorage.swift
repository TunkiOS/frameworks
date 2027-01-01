import Foundation
import UIKitPrivate

// The text storage keeps its characters and attributes in an attributed
// string of Foundation's and answers the four primitives of a mutable
// attributed string from it, so the others of that class (appending,
// inserting, `mutableString`, the attribute helpers) work through them.
// Every primitive records the change with `edited(_:range:changeInLength:)`.
// Black-box facts below were checked on Mac Catalyst 27.0 through its
// public API and are pinned by TextKitTests.

private let willProcess = Notification.Name("NSTextStorageWillProcessEditingNotification")
private let didProcess = Notification.Name("NSTextStorageDidProcessEditingNotification")

@objc @implementation
extension NSTextStorage {
    private var contents = NSMutableAttributedString()
    private weak var delegateObject: (any NSTextStorageDelegate)?
    @nonobjc fileprivate final var managers: [NSLayoutManager] = []
    private var editDepth = 0
    private var pendingMask = NSTextStorage.EditActions(rawValue: 0)
    private var pendingRange = NSRange(location: NSNotFound, length: 0)
    private var pendingDelta = 0
    private weak var observerObject: (any NSTextStorageObserving)?
    /// Counts the processed editings, so caches built from the text know when they are stale.
    @nonobjc final var revision = 0
    /// Whether the fonts are left as they are, as in the storage a text view makes, until its TextKit 1 layout manager is asked for.
    @nonobjc final var leavesFonts = false

    /// An empty text.
    @objc public override init() { super.init() }

    /// A text with the string and attributes; characters without a font get the default one.
    @objc(initWithString:attributes:) public override init(string str: String, attributes attrs: [NSAttributedString.Key: Any]?) {
        super.init()
        contents = NSMutableAttributedString(string: str, attributes: attrs)
        _ = fixContents(in: NSRange(location: 0, length: contents.length))
    }

    /// A text with the string and no attributes.
    @objc(initWithString:) public override convenience init(string str: String) { self.init(string: str, attributes: nil) }

    /// A text with the contents of the attributed string.
    @objc(initWithAttributedString:) public override init(attributedString attrStr: NSAttributedString) {
        super.init()
        contents = NSMutableAttributedString(attributedString: attrStr)
        _ = fixContents(in: NSRange(location: 0, length: contents.length))
    }

    /// Reads the contents an archive holds.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        if let stored = coder.decodeObject(of: NSAttributedString.self, forKey: "NSTextStorageContents") {
            contents = NSMutableAttributedString(attributedString: stored)
        } else if let stored = NSMutableAttributedString(coder: coder) {
            contents = stored
        }
    }

    /// A text storage archives securely.
    @objc(supportsSecureCoding) public override class var supportsSecureCoding: Bool { true }

    /// Writes the contents, as attributed text writes its own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        NSMutableAttributedString(attributedString: self).encode(with: coder)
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

    /// Ends the innermost gathering; at the outermost, pending changes are processed.
    @objc public override func endEditing() {
        editDepth = max(editDepth - 1, 0)
        if editDepth == 0 && pendingMask.rawValue != 0 { processEditing() }
    }

    /// The pending kinds of change.
    @objc var editedMask: NSTextStorage.EditActions { pendingMask }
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
    @objc(edited:range:changeInLength:) func edited(_ editedMask: NSTextStorage.EditActions, range editedRange: NSRange, changeInLength delta: Int) {
        pendingMask.formUnion(editedMask)
        pendingRange = pendingRange.location == NSNotFound ? editedRange : NSUnionRange(pendingRange, editedRange)
        pendingDelta += delta
        if editDepth == 0 { processEditing() }
    }

    /// Gives the delegate and observers the chance to change attributes, fixes the attributes, tells the layout managers and then the delegate and observers again, and clears the pending changes.
    /// QUIRK: the notification comes before the delegate's call, both for will and for did; the pending range and mask a delegate reads during these are the final ones, and afterwards the mask and the delta are zero and the location is NSNotFound. Observed on Mac Catalyst 27.0, pinned by TextKitTests.
    @objc func processEditing() {
        editDepth += 1
        NotificationCenter.default.post(name: willProcess, object: self)
        delegate?.textStorage?(self, willProcessEditing: pendingMask, range: pendingRange, changeInLength: pendingDelta)
        if pendingRange.location != NSNotFound {
            // A deletion leaves an empty range where it was, which can be between two paragraphs it joined.
            let start = min(pendingRange.location, length)
            fixAttributes(in: NSRange(location: start, length: min(NSMaxRange(pendingRange), length) - start))
        }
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

    /// Whether the characters are the ones kept here, and not those of a subclass that keeps its own.
    @nonobjc private final var keepsContents: Bool {
        let selector = NSSelectorFromString("attributesAtIndex:effectiveRange:")
        return class_getMethodImplementation(type(of: self), selector) == class_getMethodImplementation(NSTextStorage.self, selector)
    }

    /// Fixes the contents kept here, past the methods a program could override; gives back the characters changed.
    ///
    /// QUIRK: the font of a character it lacks is replaced, and kept under `NSOriginalFont` only while a TextKit 1 layout manager has the text:
    /// text that was there before has lines as high as the font that stands in, and text put in later, or given a font again, those of the font it was given.
    /// A storage that only TextKit 2 shows leaves its fonts alone. Observed by reading the attributes after a dozen edits on
    /// Mac Catalyst 27.0, pinned by runFixedStorageTests.
    @nonobjc private final func fixContents(in range: NSRange, always: Bool = false) -> NSRange? {
        let fixing = AttributeFixing(text: contents)
        let isShown = managers.contains { !$0.placesAsTextKit2 }, isModern = leavesFonts || !isShown && (!managers.isEmpty || observerObject != nil)
        let parts = [always || !isModern ? fixing.fixFonts(in: range, keepsFirst: isShown || isModern) : nil, fixing.fixParagraphStyles(in: range), fixing.fixAttachments(in: range)]
        return parts.compactMap { $0 }.reduce(nil) { joined, part in joined.map { NSUnionRange($0, part) } ?? part }
    }

    /// Fixes the attributes, for `fixAttributes(in:)`, at the end of an editing and when a program asks.
    /// QUIRK: a subclass that keeps its own characters has them fixed through its methods, and no font is kept; observed on Mac Catalyst 27.0,
    /// pinned by runFixedStorageTests.
    @nonobjc final func fixAll(in range: NSRange) {
        guard keepsContents else {
            let fixing = AttributeFixing(text: self)
            if !leavesFonts, managers.isEmpty || managers.contains(where: { !$0.placesAsTextKit2 }) { _ = fixing.fixFonts(in: range, keepsFirst: false) }
            _ = fixing.fixParagraphStyles(in: range)
            _ = fixing.fixAttachments(in: range)
            return
        }
        guard let changed = fixContents(in: range, always: editDepth == 0), editDepth > 0, pendingRange.location != NSNotFound else { return }
        pendingRange = NSUnionRange(pendingRange, changed)
        pendingMask.insert(.editedAttributes)
    }

    /// Fixes the fonts of a text view's text, whose TextKit 1 layout manager is asked for the first time.
    @nonobjc final func startFixingFonts() {
        guard leavesFonts else { return }
        leavesFonts = false
        fixFontsAtLast()
        for manager in managers { manager.dropLayout() }
    }

    /// Fixes the whole text, whose fonts were left as they were.
    @nonobjc fileprivate final func fixFontsAtLast() {
        guard !leavesFonts else { return }
        fixAll(in: NSRange(location: 0, length: length))
        revision += 1
    }

    /// Attributes are fixed lazily, but in a subclass that keeps its own characters.
    @objc var fixesAttributesLazily: Bool { keepsContents }

    /// Fixes the range at the next processing: here, now.
    @objc(invalidateAttributesInRange:) func invalidateAttributes(in range: NSRange) { ensureAttributesAreFixed(in: range) }

    /// Fixes the range.
    @objc(ensureAttributesAreFixedInRange:) func ensureAttributesAreFixed(in range: NSRange) {
        guard keepsContents else { return }
        _ = fixContents(in: NSIntersectionRange(range, NSRange(location: 0, length: contents.length)))
    }

    // MARK: Observer

    /// The observer.
    @objc weak var textStorageObserver: (any NSTextStorageObserving)? {
        get { observerObject }
        set { observerObject = newValue }
    }
}

@objc(NSTextStorage_NSLayoutManagerInterface) @implementation
extension NSTextStorage {
    /// The layout managers, in the order added.
    @objc var layoutManagers: [NSLayoutManager] { managers }

    /// Adds a layout manager, which hears of changes and is told this is its text.
    /// QUIRK: a manager added twice is listed twice; observed on Mac Catalyst 27.0, pinned by TextKitTests.
    @objc(addLayoutManager:) func addLayoutManager(_ aLayoutManager: NSLayoutManager) {
        // Until now, only TextKit 2 had the text, whose fonts are then as the program set them.
        let startsFixing = !aLayoutManager.placesAsTextKit2 && !managers.isEmpty && managers.allSatisfy(\.placesAsTextKit2)
        managers.append(aLayoutManager)
        if startsFixing { fixFontsAtLast() }
        aLayoutManager.textStorage = self
    }

    /// Removes a layout manager.
    /// QUIRK: one entry goes, and the manager loses its text even if it is still listed; observed on Mac Catalyst 27.0, pinned by TextKitTests.
    @objc(removeLayoutManager:) func removeLayoutManager(_ aLayoutManager: NSLayoutManager) {
        if let index = managers.firstIndex(where: { $0 === aLayoutManager }) { managers.remove(at: index) }
        if aLayoutManager.textStorage === self { aLayoutManager.textStorage = nil }
    }
}
