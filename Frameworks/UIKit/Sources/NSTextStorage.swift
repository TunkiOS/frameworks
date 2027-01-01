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
    /// Whether characters without a font are left without one, as in the storage a text view makes.
    @nonobjc final var leavesFontsUnset = false

    /// The characters whose font was set while a layout manager had the text.
    @nonobjc private final let setWhileShown = NSMutableIndexSet()

    /// Whether all lines are as high as the fonts the characters name, as in a copy of a text view's text made to measure it.
    @nonobjc final var usesNamedFonts = false

    /// Whether a line is as high as the font a character names, and not as the one that stands in for it there.
    /// QUIRK: text that was in the storage before its layout manager came has the lines of the fonts it is drawn in, and text
    /// put in later, or given another font, those of the fonts it names, as all text of a text view has. Observed with
    /// `lineFragmentRect(forGlyphAt:effectiveRange:)` for ten edits on Mac Catalyst 27.0, pinned by runStandInLineTests.
    @nonobjc final func keepsNamedFont(at character: Int) -> Bool { leavesFontsUnset || usesNamedFonts || setWhileShown.contains(character) }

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
        if let stored = coder.decodeObject(of: NSAttributedString.self, forKey: "NSTextStorageContents") {
            contents = NSMutableAttributedString(attributedString: stored)
        }
    }

    /// A text storage archives securely.
    @objc(supportsSecureCoding) public override class var supportsSecureCoding: Bool { true }

    /// Writes the contents.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        coder.encode(NSAttributedString(attributedString: contents), forKey: "NSTextStorageContents")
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
        if range.length > 0 { setWhileShown.remove(in: range) }
        if added != range.length { setWhileShown.shiftIndexesStarting(at: NSMaxRange(range), by: added - range.length) }
        if added > 0, !managers.isEmpty { setWhileShown.add(in: NSRange(location: range.location, length: added)) }
        edited(.editedCharacters, range: NSRange(location: range.location, length: added), changeInLength: added - range.length)
    }

    /// Replaces the attributes of a range. Reported as an edit of the attributes.
    @objc(setAttributes:range:) public override func setAttributes(_ attrs: [NSAttributedString.Key: Any]?, range: NSRange) {
        if range.length > 0, !managers.isEmpty {
            let font = attrs?[.font] as? UIFont
            contents.enumerateAttribute(.font, in: range, options: []) { value, part, _ in
                if value as? UIFont != font { setWhileShown.add(in: part) }
            }
        }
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
        guard range.length > 0, !leavesFontsUnset, let fallback = UIFont(name: "Helvetica", size: 12) else { return }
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
        managers.append(aLayoutManager)
        aLayoutManager.textStorage = self
    }

    /// Removes a layout manager.
    /// QUIRK: one entry goes, and the manager loses its text even if it is still listed; observed on Mac Catalyst 27.0, pinned by TextKitTests.
    @objc(removeLayoutManager:) func removeLayoutManager(_ aLayoutManager: NSLayoutManager) {
        if let index = managers.firstIndex(where: { $0 === aLayoutManager }) { managers.remove(at: index) }
        if aLayoutManager.textStorage === self { aLayoutManager.textStorage = nil }
    }
}
