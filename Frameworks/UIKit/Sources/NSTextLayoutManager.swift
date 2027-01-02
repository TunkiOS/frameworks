import Foundation

// TextKit 2 over the layout manager. A location is an offset in the text
// storage's string. A TextKit 2 layout manager keeps a layout manager of
// its own: giving it a container adds the container to that layout
// manager, and giving it to a content storage adds that layout manager to
// the text storage, so the text is laid out as any other.
// The elements of a content storage are its paragraphs, and a layout
// fragment is the layout of one paragraph, read from the lines of that
// layout manager. Black-box facts below were checked on Mac Catalyst 27.0
// and are pinned by TextKitTests.

/// A location in a document: a character offset. It takes on NSTextLocation
/// at run time, as the protocol's hash requirement cannot be met in Swift
/// beside NSObject's own.
final class TextOffsetLocation: NSObject {
    let offset: Int

    private init(_ offset: Int) {
        self.offset = offset
        super.init()
    }

    private static let adopted: Void = { class_addProtocol(TextOffsetLocation.self, NSTextLocation.self) }()

    /// The location at the offset.
    static func at(_ offset: Int) -> any NSTextLocation {
        _ = adopted
        return TextOffsetLocation(offset) as AnyObject as! any NSTextLocation
    }

    /// Orders by offset; a location of another kind is taken as equal.
    @objc(compare:) func compare(_ location: AnyObject) -> ComparisonResult {
        guard let other = location as? TextOffsetLocation else { return .orderedSame }
        return offset == other.offset ? .orderedSame : (offset < other.offset ? .orderedAscending : .orderedDescending)
    }

    override func isEqual(_ object: Any?) -> Bool { (object as? TextOffsetLocation)?.offset == offset }
    override var hash: Int { offset }
    override var description: String { "\(offset)" }
}

/// The offset of a location: zero for a location of another kind.
func textOffset(of location: any NSTextLocation) -> Int { (location as AnyObject as? TextOffsetLocation)?.offset ?? 0 }

/// The range of offsets a text range covers.
func characterRange(of range: NSTextRange) -> NSRange {
    let start = textOffset(of: range.location)
    return NSRange(location: start, length: max(textOffset(of: range.endLocation) - start, 0))
}

/// A text range over the offsets.
func textRange(_ range: NSRange) -> NSTextRange {
    NSTextRange(location: TextOffsetLocation.at(range.location), end: TextOffsetLocation.at(NSMaxRange(range)))!
}

/// An empty range at the start.
private func emptyRange() -> NSTextRange { NSTextRange(location: TextOffsetLocation.at(0), end: nil)! }

@objc @implementation
extension NSTextRange {
    private var start: any NSTextLocation = TextOffsetLocation.at(0)
    private var end: any NSTextLocation = TextOffsetLocation.at(0)
    /// Whether the range was made with `init`, and so is nowhere.
    @nonobjc final var isNowhere = false

    /// A range that is nowhere.
    ///
    /// QUIRK: it is not empty, equals only itself, and holds and meets nothing. The system's answers nil for its
    /// locations, though they are declared as never nil; here they are the start of the text. Observed on Mac Catalyst 27.0, pinned by runObjectDefaultTests.
    @objc override init() {
        super.init()
        isNowhere = true
    }

    /// A range between the locations; nil if the end comes first.
    @objc(initWithLocation:endLocation:) init?(location: any NSTextLocation, end endLocation: (any NSTextLocation)?) {
        let last = endLocation ?? location
        start = location
        end = last
        super.init()
        if last.compare(location) == .orderedAscending { return nil }
    }

    /// An empty range at the location.
    @objc(initWithLocation:) convenience init(location: any NSTextLocation) {
        self.init(location: location, end: nil)!
    }

    /// Whether the start and end compare equal.
    @objc(empty) var isEmpty: Bool { @objc(isEmpty) get { !isNowhere && start.compare(end) == .orderedSame } }
    /// The start.
    @objc var location: any NSTextLocation { start }
    /// The end.
    @objc var endLocation: any NSTextLocation { end }

    /// Equal starts and equal ends.
    @objc(isEqualToTextRange:) func isEqual(to textRange: NSTextRange) -> Bool {
        if isNowhere || textRange.isNowhere { return self === textRange }
        return start.compare(textRange.location) == .orderedSame && end.compare(textRange.endLocation) == .orderedSame
    }

    /// Ranges are equal when their locations are.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSTextRange else { return false }
        return isEqual(to: other)
    }

    /// The hash of the start and end.
    @objc public override var hash: Int { (start.hash &* 31) &+ end.hash }

    /// The offsets, "start...end".
    @objc public override var description: String { isNowhere ? "(null)...(null)" : "\(start)...\(end)" }

    /// At or after the start and before the end.
    @objc(containsLocation:) func contains(_ location: any NSTextLocation) -> Bool {
        !isNowhere && location.compare(start) != .orderedAscending && location.compare(end) == .orderedAscending
    }

    /// QUIRK: an empty range at this range's end is not contained, one at its start is; observed on Mac Catalyst 27.0, pinned by TextKitTests.
    @objc(containsRange:) func contains(_ textRange: NSTextRange) -> Bool {
        if isNowhere || textRange.isNowhere { return false }
        if textRange.isEmpty { return contains(textRange.location) }
        return textRange.location.compare(start) != .orderedAscending && textRange.endLocation.compare(end) != .orderedDescending
    }

    /// QUIRK: ranges that only touch, and empty ranges, do not intersect; observed on Mac Catalyst 27.0, pinned by TextKitTests.
    @objc(intersectsWithTextRange:) func intersects(_ textRange: NSTextRange) -> Bool {
        if isNowhere || textRange.isNowhere { return false }
        return textRange.location.compare(end) == .orderedAscending && start.compare(textRange.endLocation) == .orderedAscending
    }

    /// The shared stretch.
    @objc(textRangeByIntersectingWithTextRange:) func intersection(_ textRange: NSTextRange) -> Self? {
        guard intersects(textRange) else { return nil }
        let from = start.compare(textRange.location) == .orderedDescending ? start : textRange.location
        let to = end.compare(textRange.endLocation) == .orderedAscending ? end : textRange.endLocation
        return Self(location: from, end: to)
    }

    /// From the earlier start to the later end.
    ///
    /// QUIRK: with a range that is nowhere the union is nowhere too. The system answers nil for it unless the other range
    /// is empty, though the union is declared as never nil; observed on Mac Catalyst 27.0, pinned by runObjectDefaultTests.
    @objc(textRangeByFormingUnionWithTextRange:) func union(_ textRange: NSTextRange) -> Self {
        if isNowhere || textRange.isNowhere {
            let nowhere = Self(location: TextOffsetLocation.at(0), end: nil)!
            nowhere.isNowhere = true
            return nowhere
        }
        let from = start.compare(textRange.location) == .orderedAscending ? start : textRange.location
        let to = end.compare(textRange.endLocation) == .orderedDescending ? end : textRange.endLocation
        return Self(location: from, end: to)!
    }
}

@objc @implementation
extension NSTextContentManager {
    private var managers: [NSTextLayoutManager] = []
    private var primary: NSTextLayoutManager?
    private var transactionDepth = 0
    private var syncsManagers = true
    private var syncsStore = false

    /// The delegate.
    @objc weak var delegate: (any NSTextContentManagerDelegate)?

    /// A content manager with no layout managers.
    @objc override init() { super.init() }

    /// Reads nothing: a content manager is set up by its owner.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }

    /// Writes nothing.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}

    /// Content managers archive securely.
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }

    /// The layout managers.
    @objc var textLayoutManagers: [NSTextLayoutManager] { managers }

    /// Takes the layout manager from the content manager it had.
    /// QUIRK: adding a layout manager does not make it the primary one; observed on Mac Catalyst 27.0, pinned by TextKitTests.
    @objc(addTextLayoutManager:) func addTextLayoutManager(_ textLayoutManager: NSTextLayoutManager) {
        guard textLayoutManager.textContentManager !== self else { return }
        textLayoutManager.textContentManager?.removeTextLayoutManager(textLayoutManager)
        managers.append(textLayoutManager)
        textLayoutManager.setContent(self)
    }

    /// Lets the layout manager go.
    @objc(removeTextLayoutManager:) func removeTextLayoutManager(_ textLayoutManager: NSTextLayoutManager) {
        guard textLayoutManager.textContentManager === self else { return }
        managers.removeAll { $0 === textLayoutManager }
        if primary === textLayoutManager { primary = nil }
        textLayoutManager.setContent(nil)
    }

    /// The primary layout manager.
    @objc var primaryTextLayoutManager: NSTextLayoutManager? {
        get { primary }
        set { primary = newValue }
    }

    /// Runs the block, with hasEditingTransaction set.
    @objc(performEditingTransactionUsingBlock:) func performEditingTransaction(_ transaction: () -> Void) {
        transactionDepth += 1
        transaction()
        transactionDepth -= 1
    }

    /// Whether a transaction runs.
    @objc var hasEditingTransaction: Bool { transactionDepth > 0 }

    /// The layout is drawn from the content when asked for, so the handler is called at once.
    @objc(synchronizeTextLayoutManagers:) func synchronizeTextLayoutManagers(_ completionHandler: (@Sendable ((any Error)?) -> Void)?) {
        for manager in managers { manager.contentChanged() }
        completionHandler?(nil)
    }

    /// The elements over the range, from the content's own list.
    /// QUIRK: an empty range has no elements, even inside one; observed on Mac Catalyst 27.0, pinned by TextKitTests.
    @objc(textElementsForRange:) func textElements(for range: NSTextRange) -> [NSTextElement] {
        guard !range.isEmpty else { return [] }
        return contentElements().filter { element in element.elementRange.map { $0.intersects(range) } ?? false }
    }

    /// Lays out again where the content changed.
    @objc(recordEditActionInRange:newTextRange:) func recordEditAction(in originalTextRange: NSTextRange, newTextRange: NSTextRange) {
        for manager in managers { manager.invalidateLayout(for: newTextRange) }
    }

    @objc var automaticallySynchronizesTextLayoutManagers: Bool {
        get { syncsManagers }
        set { syncsManagers = newValue }
    }

    @objc var automaticallySynchronizesToBackingStore: Bool {
        get { syncsStore }
        set { syncsStore = newValue }
    }

    /// The elements of the content: a content storage's paragraphs, and none for a plain content manager.
    @nonobjc final func contentElements() -> [NSTextElement] {
        (self as? NSTextContentStorage)?.paragraphElements() ?? []
    }

    /// Calls the block with each element from the location's on, backwards with the reverse option, until it returns false; returns where it stopped.
    @objc(enumerateTextElementsFromLocation:options:usingBlock:)
    func enumerateTextElements(from textLocation: (any NSTextLocation)?, options: NSTextContentManager.EnumerationOptions,
                                       using block: (NSTextElement) -> Bool) -> (any NSTextLocation)? {
        let reverse = options.contains(.reverse)
        var elements = contentElements()
        if let textLocation {
            let offset = textOffset(of: textLocation)
            elements = elements.filter { element in
                guard let range = element.elementRange.map({ characterRange(of: $0) }) else { return false }
                return reverse ? range.location < offset : NSMaxRange(range) > offset
            }
        }
        if reverse { elements.reverse() }
        for element in elements where !block(element) {
            return reverse ? element.elementRange?.location : element.elementRange?.endLocation
        }
        return reverse ? elements.last?.elementRange?.location : elements.last?.elementRange?.endLocation
    }

    /// Replaces the range of a content storage's text with the paragraphs' text.
    @objc(replaceContentsInRange:withTextElements:) func replaceContents(in range: NSTextRange, with textElements: [NSTextElement]?) {
        guard let storage = (self as? NSTextContentStorage)?.textStorage else { return }
        let joined = NSMutableAttributedString()
        for element in textElements ?? [] { if let paragraph = element as? NSTextParagraph { joined.append(paragraph.attributedString) } }
        storage.replaceCharacters(in: NSIntersectionRange(characterRange(of: range), NSRange(location: 0, length: storage.length)), with: joined)
    }

    /// The content is its own backing store, so the handler is called at once.
    @objc(synchronizeToBackingStore:) func synchronizeToBackingStore(_ completionHandler: (@Sendable ((any Error)?) -> Void)?) {
        completionHandler?(nil)
    }

    /// Empty: a plain content manager holds no text.
    @objc var documentRange: NSTextRange { emptyRange() }
}

@objc @implementation
extension NSTextContentStorage {
    private var markers = false
    private var storage: NSTextStorage? = NSTextStorage()
    @nonobjc private var elementCache: (revision: Int, storage: ObjectIdentifier, elements: [NSTextElement])?

    /// Whether list markers are content.
    @objc var includesTextListMarkers: Bool {
        get { markers }
        set { markers = newValue }
    }

    /// The text storage; the layout managers move to a new one.
    @objc var textStorage: NSTextStorage? {
        get { storage }
        set {
            guard storage !== newValue else { return }
            for manager in textLayoutManagers {
                storage?.removeLayoutManager(manager.layout)
                newValue?.addLayoutManager(manager.layout)
            }
            storage = newValue
            elementCache = nil
            for manager in textLayoutManagers { manager.contentChanged() }
        }
    }

    /// The layout manager's own layout manager joins the text storage.
    @objc(addTextLayoutManager:) public override func addTextLayoutManager(_ textLayoutManager: NSTextLayoutManager) {
        guard textLayoutManager.textContentManager !== self else { return }
        super.addTextLayoutManager(textLayoutManager)
        storage?.addLayoutManager(textLayoutManager.layout)
    }

    /// The layout manager's own layout manager leaves the text storage.
    @objc(removeTextLayoutManager:) public override func removeTextLayoutManager(_ textLayoutManager: NSTextLayoutManager) {
        guard textLayoutManager.textContentManager === self else { return }
        super.removeTextLayoutManager(textLayoutManager)
        storage?.removeLayoutManager(textLayoutManager.layout)
    }

    /// Runs the block between the text storage's begin and end of editing.
    @objc(performEditingTransactionUsingBlock:) public override func performEditingTransaction(_ transaction: () -> Void) {
        let current = storage
        current?.beginEditing()
        super.performEditingTransaction(transaction)
        current?.endEditing()
    }

    /// From the start to the end of the text storage's string.
    @objc public override var documentRange: NSTextRange {
        NSTextRange(location: TextOffsetLocation.at(0), end: TextOffsetLocation.at(storage?.length ?? 0))!
    }

    /// The location the offset away, if it is in the document.
    @objc(locationFromLocation:withOffset:) public override func location(_ location: any NSTextLocation, offsetBy offset: Int) -> (any NSTextLocation)? {
        let (position, overflow) = textOffset(of: location).addingReportingOverflow(offset)
        guard !overflow, position >= 0, position <= storage?.length ?? 0 else { return nil }
        return TextOffsetLocation.at(position)
    }

    /// The characters between the locations.
    @objc(offsetFromLocation:toLocation:) public override func offset(from: any NSTextLocation, to: any NSTextLocation) -> Int {
        textOffset(of: to) - textOffset(of: from)
    }

    /// The paragraphs of the text storage, each placed in the document; the delegate may give its own.
    @nonobjc final func paragraphElements() -> [NSTextElement] {
        guard let storage else { return [] }
        if let cache = elementCache, cache.revision == storage.revision, cache.storage == ObjectIdentifier(storage) { return cache.elements }
        let text = storage.string as NSString
        var made: [NSTextElement] = []
        var at = 0
        while at < text.length {
            let range = text.paragraphRange(for: NSRange(location: at, length: 0))
            let paragraph = (delegate as? NSTextContentStorageDelegate)?.textContentStorage?(self, textParagraphWith: range)
                ?? NSTextParagraph(attributedString: storage.attributedSubstring(from: range))
            paragraph.textContentManager = self
            paragraph.elementRange = textRange(range)
            made.append(paragraph)
            at = NSMaxRange(range)
        }
        elementCache = (storage.revision, ObjectIdentifier(storage), made)
        return made
    }

    /// A copy of the text.
    /// QUIRK: an empty string, not nil, for an empty text storage; observed on Mac Catalyst 27.0, pinned by TextKitTests.
    @objc var attributedString: NSAttributedString? {
        get { storage.map { NSAttributedString(attributedString: $0) } }
        set { storage?.setAttributedString(newValue ?? NSAttributedString()) }
    }

    /// The paragraph's own text.
    @objc(attributedStringForTextElement:) func attributedString(for textElement: NSTextElement) -> NSAttributedString? {
        (textElement as? NSTextParagraph)?.attributedString
    }

    /// A paragraph of the text.
    @objc(textElementForAttributedString:) func textElement(for attributedString: NSAttributedString) -> NSTextElement? {
        NSTextParagraph(attributedString: attributedString)
    }

    /// The range grown to whole composed characters, or nil when it already is.
    @objc(adjustedRangeFromRange:forEditingTextSelection:) public override func adjustedRange(from textRange: NSTextRange, forEditingTextSelection: Bool) -> NSTextRange? {
        guard let storage else { return nil }
        let range = NSIntersectionRange(characterRange(of: textRange), NSRange(location: 0, length: storage.length))
        guard storage.length > 0 else { return nil }
        let grown = (storage.string as NSString).rangeOfComposedCharacterSequences(for: range)
        return grown == range ? nil : UIKit.textRange(grown)
    }

    /// The layout managers lay the edited text out again.
    @objc(processEditingForTextStorage:edited:range:changeInLength:invalidatedRange:)
    func processEditing(for textStorage: NSTextStorage, edited editMask: NSTextStorage.EditActions, range newCharRange: NSRange, changeInLength delta: Int,
                                invalidatedRange invalidatedCharRange: NSRange) {
        for manager in textLayoutManagers { manager.contentChanged() }
    }

    /// Runs the block as a transaction.
    @objc(performEditingTransactionForTextStorage:usingBlock:) func performEditingTransaction(for textStorage: NSTextStorage, using transaction: () -> Void) {
        performEditingTransaction(transaction)
    }
}

/// What a TextKit 2 layout manager keeps besides its layout manager.
final class TextLayoutState {
    var fragments: [NSTextLayoutFragment]?
    var laidOut = false
    var selections: [NSTextSelection] = []
    var navigation: NSTextSelectionNavigation?
    var fontLeading = true
    var limitsSuspicious = false
    var hyphenation = false
    var resolvesNatural = true
    var queue: OperationQueue?
    var validator: ((NSTextLayoutManager, NSTextLayoutFragment) -> Void)?
    weak var delegate: (any NSTextLayoutManagerDelegate)?

    /// The layout manager answers a selection navigation's questions, through the methods it has for them.
    static let adopted: Void = { class_addProtocol(NSTextLayoutManager.self, NSTextSelectionDataSource.self) }()
}

@objc @implementation
extension NSTextLayoutManager {
    /// The layout manager that lays the text out.
    @nonobjc final let layout = NSLayoutManager()
    /// The fragments, selections and settings.
    @nonobjc final let state = TextLayoutState()
    private var viewport: NSTextViewportLayoutController?

    /// A layout manager with no container and no content.
    @objc override init() {
        super.init()
        layout.placesAsTextKit2 = true
        hookLayout()
    }

    /// Reads nothing: the layout manager is set up by its owner.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        hookLayout()
    }

    /// Writes nothing.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}

    /// Layout managers archive securely.
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }

    /// Drops the fragments whenever the layout manager inside drops its layout.
    @nonobjc private final func hookLayout() {
        _ = TextLayoutState.adopted
        layout.extras.onDrop = { [weak self] in self?.state.fragments = nil }
    }

    /// The content manager, set by it; behind textContentManager.
    @objc(_compatLayoutContentManager) private weak var contentManagerRef: NSTextContentManager?

    /// Records the content manager.
    @nonobjc final func setContent(_ manager: NSTextContentManager?) {
        contentManagerRef = manager
        state.fragments = nil
    }

    /// The content changed: the fragments are made again.
    @nonobjc final func contentChanged() { state.fragments = nil }

    /// The container; it is added to the layout manager kept inside.
    @objc var textContainer: NSTextContainer? {
        get { layout.textContainers.first }
        set {
            guard textContainer !== newValue else { return }
            if let old = textContainer {
                old.setModernManager(nil)
                layout.removeTextContainer(at: 0)
            }
            if let newValue {
                newValue.textLayoutManager?.textContainer = nil
                newValue.setModernManager(self)
                layout.addTextContainer(newValue)
            }
            state.fragments = nil
        }
    }

    /// The viewport controller, made the first time it is asked for.
    @objc var textViewportLayoutController: NSTextViewportLayoutController {
        if let viewport { return viewport }
        let controller = NSTextViewportLayoutController(textLayoutManager: self)
        viewport = controller
        return controller
    }

    /// Lays the range out.
    @objc(ensureLayoutForRange:) func ensureLayout(for range: NSTextRange) {
        state.laidOut = true
        layout.ensureLayout(forCharacterRange: characterRange(of: range))
    }

    /// The content manager's document.
    @objc var documentRange: NSTextRange { textContentManager?.documentRange ?? emptyRange() }

    // MARK: Settings

    @objc weak var delegate: (any NSTextLayoutManagerDelegate)? {
        get { state.delegate }
        set { state.delegate = newValue }
    }

    @objc var usesFontLeading: Bool {
        get { state.fontLeading }
        set { state.fontLeading = newValue; layout.usesFontLeading = newValue }
    }

    @objc var limitsLayoutForSuspiciousContents: Bool {
        get { state.limitsSuspicious }
        set { state.limitsSuspicious = newValue }
    }

    @objc var usesHyphenation: Bool {
        get { state.hyphenation }
        set { state.hyphenation = newValue; layout.usesDefaultHyphenation = newValue }
    }

    @objc var resolvesNaturalAlignmentWithBaseWritingDirection: Bool {
        get { state.resolvesNatural }
        set { state.resolvesNatural = newValue }
    }

    @objc var layoutQueue: OperationQueue? {
        get { state.queue }
        set { state.queue = newValue }
    }

    /// Every layout manager of the old content manager moves to the new one.
    @objc(replaceTextContentManager:) func replace(_ textContentManager: NSTextContentManager) {
        let moving = self.textContentManager?.textLayoutManagers ?? [self]
        for manager in moving { textContentManager.addTextLayoutManager(manager) }
    }

    // MARK: Layout fragments

    /// The fragments, one for each element, made from the lines of the layout manager inside.
    @nonobjc final func layoutFragments() -> [NSTextLayoutFragment] {
        if let fragments = state.fragments { return fragments }
        guard let content = textContentManager else { return [] }
        let made = content.contentElements().map { element -> NSTextLayoutFragment in
            if let custom = delegate?.textLayoutManager?(self, textLayoutFragmentFor: element.elementRange?.location ?? TextOffsetLocation.at(0), in: element) {
                custom.attach(to: self)
                return custom
            }
            let fragment = NSTextLayoutFragment(textElement: element, range: element.elementRange)
            fragment.attach(to: self)
            return fragment
        }
        state.fragments = made
        return made
    }

    /// The fragments, laid out, that the container has room for.
    ///
    /// QUIRK: where the container's height or its number of lines ends the text, the last fragment's range ends with its last line, and
    /// the paragraphs after it have no fragment; asked for by a location in them, one without lines answers, at the end of the
    /// last for the next paragraph and at the top for the others. Observed on Mac Catalyst 27.0, pinned by runLimitedContainerTests.
    @nonobjc final func laidOutFragments() -> [NSTextLayoutFragment] {
        let fragments = layoutFragments()
        for fragment in fragments where fragment.state != .layoutAvailable { fragment.layOut() }
        guard textContainer != nil, !layout.layout().complete else { return fragments }
        let shown = fragments.filter { !$0.textLineFragments.isEmpty || characterRange(of: $0.rangeInElement).length == 0 }
        shown.last?.endWithLastLine()
        let end = shown.last?.layoutFragmentFrame.maxY ?? 0
        for (index, fragment) in fragments.dropFirst(shown.count).enumerated() { fragment.standEmpty(at: index == 0 ? end : 0) }
        return shown
    }

    /// QUIRK: zero until something lays the text out, though the layout is made when asked for; observed on Mac Catalyst 27.0, pinned by TextKitTests.
    @objc var usageBoundsForTextContainer: CGRect {
        guard state.laidOut else { return .zero }
        var box = CGRect.null
        for fragment in laidOutFragments() { box = box.union(fragment.layoutFragmentFrame) }
        return box.isNull ? .zero : box
    }

    @objc(ensureLayoutForBounds:) func ensureLayout(for bounds: CGRect) {
        state.laidOut = true
        _ = laidOutFragments()
    }

    @objc(invalidateLayoutForRange:) func invalidateLayout(for range: NSTextRange) {
        layout.invalidateLayout(forCharacterRange: characterRange(of: range), actualCharacterRange: nil)
        state.fragments = nil
    }

    /// QUIRK: only the height of the point counts, and a point below the last fragment finds none; observed on Mac Catalyst 27.0, pinned by TextKitTests.
    @objc(textLayoutFragmentForPosition:) func textLayoutFragment(for position: CGPoint) -> NSTextLayoutFragment? {
        laidOutFragments().first { position.y >= $0.layoutFragmentFrame.minY && position.y < $0.layoutFragmentFrame.maxY }
    }

    /// QUIRK: the end of the document is in none; observed on Mac Catalyst 27.0, pinned by runLimitedContainerTests.
    @objc(textLayoutFragmentForLocation:) func textLayoutFragment(for location: any NSTextLocation) -> NSTextLayoutFragment? {
        _ = laidOutFragments()
        let offset = textOffset(of: location)
        return layoutFragments().first { NSLocationInRange(offset, characterRange(of: $0.rangeInElement)) }
    }

    /// QUIRK: returns the end of the fragment the block stopped at (its start when in reverse), and the end of the last one when none stopped it; observed on Mac Catalyst 27.0, pinned by TextKitTests.
    @objc(enumerateTextLayoutFragmentsFromLocation:options:usingBlock:)
    func enumerateTextLayoutFragments(from location: (any NSTextLocation)?, options: NSTextLayoutFragment.EnumerationOptions,
                                      using block: (NSTextLayoutFragment) -> Bool) -> (any NSTextLocation)? {
        if options.contains(.ensuresLayout) { state.laidOut = true }
        let fragments = laidOutFragments()
        let reverse = options.contains(.reverse)
        var list = reverse ? fragments.reversed() : fragments
        if let location {
            let offset = textOffset(of: location)
            list = list.filter { fragment in
                let range = characterRange(of: fragment.rangeInElement)
                return reverse ? range.location <= offset : NSMaxRange(range) > offset || (offset == NSMaxRange(range) && fragment === fragments.last)
            }
        }
        var last: NSTextLayoutFragment?
        for fragment in list {
            last = fragment
            if !block(fragment) { return reverse ? fragment.rangeInElement.location : fragment.rangeInElement.endLocation }
        }
        guard let last else { return nil }
        return reverse ? last.rangeInElement.location : last.rangeInElement.endLocation
    }

    // MARK: Selections

    @objc var textSelections: [NSTextSelection] {
        get { state.selections }
        set { state.selections = newValue }
    }

    @objc var textSelectionNavigation: NSTextSelectionNavigation {
        get {
            if let navigation = state.navigation { return navigation }
            let made = NSTextSelectionNavigation(dataSource: self as AnyObject as! any NSTextSelectionDataSource)
            state.navigation = made
            return made
        }
        set { state.navigation = newValue }
    }

    // MARK: Rendering attributes

    @objc(enumerateRenderingAttributesFromLocation:reverse:usingBlock:)
    func enumerateRenderingAttributes(from location: any NSTextLocation, reverse: Bool, using block: (NSTextLayoutManager, [NSAttributedString.Key: Any], NSTextRange) -> Bool) {
        let length = layout.textStorage?.length ?? 0
        let offset = textOffset(of: location)
        var runs: [(NSRange, [NSAttributedString.Key: Any])] = []
        var at = 0
        while at < length {
            var run = NSRange()
            let attributes = layout.temporaryAttributes(atCharacterIndex: UInt(at), longestEffectiveRange: &run, in: NSRange(location: at, length: length - at))
            if !attributes.isEmpty { runs.append((run, attributes)) }
            at = max(NSMaxRange(run), at + 1)
        }
        let chosen = reverse ? runs.filter { NSMaxRange($0.0) <= offset || NSLocationInRange(offset - 1, $0.0) }.reversed() : runs.filter { NSMaxRange($0.0) > offset }
        for (range, attributes) in chosen {
            if !block(self, attributes, UIKit.textRange(range)) { return }
        }
    }

    @objc(setRenderingAttributes:forTextRange:) func setRenderingAttributes(_ renderingAttributes: [NSAttributedString.Key: Any], for textRange: NSTextRange) {
        layout.setTemporaryAttributes(renderingAttributes, forCharacterRange: characterRange(of: textRange))
    }

    @objc(addRenderingAttribute:value:forTextRange:) func addRenderingAttribute(_ renderingAttribute: NSAttributedString.Key, value: Any?, for textRange: NSTextRange) {
        if let value {
            layout.addTemporaryAttribute(renderingAttribute, value: value, forCharacterRange: characterRange(of: textRange))
        } else {
            layout.removeTemporaryAttribute(renderingAttribute, forCharacterRange: characterRange(of: textRange))
        }
    }

    @objc(removeRenderingAttribute:forTextRange:) func removeRenderingAttribute(_ renderingAttribute: NSAttributedString.Key, for textRange: NSTextRange) {
        layout.removeTemporaryAttribute(renderingAttribute, forCharacterRange: characterRange(of: textRange))
    }

    @objc(invalidateRenderingAttributesForTextRange:) func invalidateRenderingAttributes(for textRange: NSTextRange) {
        layout.setTemporaryAttributes([:], forCharacterRange: characterRange(of: textRange))
        guard let validator = state.validator else { return }
        for fragment in layoutFragments() where fragment.rangeInElement.intersects(textRange) || textRange.isEmpty && fragment.rangeInElement.contains(textRange.location) {
            validator(self, fragment)
        }
    }

    @objc var renderingAttributesValidator: ((NSTextLayoutManager, NSTextLayoutFragment) -> Void)? {
        get { state.validator }
        set { state.validator = newValue }
    }

    /// Links are drawn in the system's blue, underlined. `UIColor.link` is not written yet, so its color is named here.
    @objc class var linkRenderingAttributes: [NSAttributedString.Key: Any] {
        [.foregroundColor: UIColor.systemBlue, TextKeys.underlineStyle: NSUnderlineStyle.single.rawValue]
    }

    @objc(renderingAttributesForLink:atLocation:) func renderingAttributes(forLink link: Any, at location: any NSTextLocation) -> [NSAttributedString.Key: Any] {
        let standard = NSTextLayoutManager.linkRenderingAttributes
        return delegate?.textLayoutManager?(self, renderingAttributesForLink: link, at: location, defaultAttributes: standard) ?? standard
    }

    // MARK: Segments and editing

    /// QUIRK: for the selection and highlight types a segment that runs on past its line reaches the container's right edge less the padding, where the standard type stops at the text; observed on Mac Catalyst 27.0, pinned by TextKitTests.
    @objc(enumerateTextSegmentsInRange:type:options:usingBlock:)
    func enumerateTextSegments(in textRange: NSTextRange, type: NSTextLayoutManager.SegmentType, options: NSTextLayoutManager.SegmentOptions,
                               using block: (NSTextRange?, CGRect, CGFloat, NSTextContainer) -> Bool) {
        guard let container = textContainer else { return }
        let wanted = characterRange(of: textRange)
        let padding = container.lineFragmentPadding
        let rightEdge = container.size.width - padding
        var lines: [(NSRange, CGRect, CGFloat, NSTextLineFragment, NSTextLayoutFragment)] = []
        for fragment in laidOutFragments() {
            let base = characterRange(of: fragment.rangeInElement).location
            for line in fragment.textLineFragments {
                let range = NSRange(location: base + line.characterRange.location, length: line.characterRange.length)
                let box = line.typographicBounds.offsetBy(dx: fragment.layoutFragmentFrame.minX, dy: fragment.layoutFragmentFrame.minY)
                lines.append((range, box, line.glyphOrigin.y, line, fragment))
            }
        }
        if wanted.length == 0 {
            var index = lines.lastIndex { NSLocationInRange(wanted.location, $0.0) || ($0.0.length == 0 && $0.0.location == wanted.location) }
            if options.contains(.upstreamAffinity), let found = index, found > 0, lines[found].0.location == wanted.location { index = found - 1 }
            if index == nil, let last = lines.indices.last, wanted.location >= NSMaxRange(lines[last].0) { index = last }
            guard let index else { return }
            let (range, box, baseline, line, fragment) = lines[index]
            let base = characterRange(of: fragment.rangeInElement).location
            let x = fragment.layoutFragmentFrame.minX + line.locationForCharacter(at: min(wanted.location, NSMaxRange(range)) - base).x
            _ = block(options.contains(.rangeNotRequired) ? nil : textRange, CGRect(x: x, y: box.minY, width: 0, height: box.height), baseline, container)
            return
        }
        let touched = lines.enumerated().filter { NSIntersectionRange($0.element.0, wanted).length > 0 }
        for (n, item) in touched.enumerated() {
            if options.contains(.middleFragmentsExcluded) && n > 0 && n < touched.count - 1 { continue }
            let (range, box, baseline, line, fragment) = item.element
            let part = NSIntersectionRange(range, wanted)
            let base = characterRange(of: fragment.rangeInElement).location
            var left = fragment.layoutFragmentFrame.minX + line.locationForCharacter(at: part.location - base).x
            var right = fragment.layoutFragmentFrame.minX + line.locationForCharacter(at: NSMaxRange(part) - base).x
            if options.contains(.headSegmentExtended) && n == 0 { left = padding }
            let runsOn = NSMaxRange(wanted) > NSMaxRange(range) || (NSMaxRange(part) == NSMaxRange(range) && fragment.endsInBreak(line))
            if (type != .standard && runsOn) || (options.contains(.tailSegmentExtended) && n == touched.count - 1) { right = rightEdge }
            let segment = options.contains(.rangeNotRequired) ? nil : UIKit.textRange(part)
            if !block(segment, CGRect(x: left, y: box.minY, width: max(right - left, 0), height: box.height), baseline, container) { return }
            // QUIRK: of a range that goes up to the end of the document the standard type gives the end once more: the last segment again, or
            // the empty line after a break. Observed for ten texts on Mac Catalyst 27.0, pinned by runLastLineTests.
            guard type == .standard, n == touched.count - 1, let last = lines.last, NSMaxRange(wanted) >= NSMaxRange(last.0) else { continue }
            if last.0.length > 0 {
                _ = block(segment, CGRect(x: left, y: box.minY, width: max(right - left, 0), height: box.height), baseline, container)
            } else {
                _ = block(options.contains(.rangeNotRequired) ? nil : UIKit.textRange(last.0), CGRect(x: last.1.minX, y: last.1.minY, width: 0, height: last.1.height), last.2, container)
            }
        }
    }

    @objc(replaceContentsInRange:withTextElements:) func replaceContents(in range: NSTextRange, with textElements: [NSTextElement]) {
        let joined = NSMutableAttributedString()
        for element in textElements { if let paragraph = element as? NSTextParagraph { joined.append(paragraph.attributedString) } }
        replaceContents(in: range, with: joined)
    }

    @objc(replaceContentsInRange:withAttributedString:) func replaceContents(in range: NSTextRange, with attributedString: NSAttributedString) {
        guard let storage = layout.textStorage else { return }
        let chars = NSIntersectionRange(characterRange(of: range), NSRange(location: 0, length: storage.length))
        storage.replaceCharacters(in: chars, with: attributedString)
    }

    // MARK: The data source of selection navigation

    /// The whole text: the content storage's string.
    @nonobjc final var documentText: NSString { (layout.textStorage?.string ?? "") as NSString }

    @objc(enumerateSubstringsFromLocation:options:usingBlock:)
    func enumerateSubstrings(from location: any NSTextLocation, options: NSString.EnumerationOptions,
                                     using block: (String?, NSTextRange, NSTextRange?, UnsafeMutablePointer<ObjCBool>) -> Void) {
        let text = documentText
        let offset = textOffset(of: location)
        let reverse = options.contains(.reverse)
        let range = reverse ? NSRange(location: 0, length: min(offset, text.length)) : NSRange(location: min(offset, text.length), length: max(text.length - offset, 0))
        withoutActuallyEscaping(block) { block in
            text.enumerateSubstrings(in: range, options: options) { substring, substringRange, enclosingRange, stop in
                block(substring, UIKit.textRange(substringRange), UIKit.textRange(enclosingRange), stop)
            }
        }
    }

    @objc(textRangeForSelectionGranularity:enclosingLocation:)
    func textRange(for selectionGranularity: NSTextSelection.Granularity, enclosing location: any NSTextLocation) -> NSTextRange? {
        NavigationText(self).unit(selectionGranularity, at: textOffset(of: location)).map { UIKit.textRange($0) }
    }

    @objc(locationFromLocation:withOffset:) func location(_ location: any NSTextLocation, offsetBy offset: Int) -> (any NSTextLocation)? {
        let position = textOffset(of: location) + offset
        guard position >= 0, position <= documentText.length else { return nil }
        return TextOffsetLocation.at(position)
    }

    @objc(offsetFromLocation:toLocation:) func offset(from: any NSTextLocation, to: any NSTextLocation) -> Int { textOffset(of: to) - textOffset(of: from) }

    @objc(baseWritingDirectionAtLocation:) func baseWritingDirection(at location: any NSTextLocation) -> NSTextSelectionNavigation.WritingDirection { .leftToRight }

    @objc(enumerateCaretOffsetsInLineFragmentAtLocation:usingBlock:)
    func enumerateCaretOffsetsInLineFragment(at location: any NSTextLocation, using block: (CGFloat, any NSTextLocation, Bool, UnsafeMutablePointer<ObjCBool>) -> Void) {
        let text = NavigationText(self)
        guard let line = text.line(at: textOffset(of: location)) else { return }
        var stop: ObjCBool = false
        for offset in line.range.location...(NSMaxRange(line.range) - line.breakLength) {
            block(text.x(of: offset), TextOffsetLocation.at(offset), true, &stop)
            if stop.boolValue { return }
        }
    }

    @objc(lineFragmentRangeForPoint:inContainerAtLocation:)
    func lineFragmentRange(for point: CGPoint, inContainerAt location: any NSTextLocation) -> NSTextRange? {
        NavigationText(self).line(atY: point.y).map { UIKit.textRange($0.range) }
    }

    @objc(textLayoutOrientationAtLocation:) private func textLayoutOrientation(at location: any NSTextLocation) -> NSTextSelectionNavigation.LayoutOrientation { .horizontal }
}

@objc @implementation
extension NSTextViewportLayoutController {
    private var bounds = CGRect.zero
    private var range: NSTextRange?

    /// A controller with no layout manager, which lays nothing out. The header rules this initializer out; a program that
    /// calls it through the runtime gets a controller, as observed on Mac Catalyst 27.0 (pinned by
    /// runControllerDefaultTests).
    @objc override init() { super.init() }

    /// A controller for the layout manager.
    @objc(initWithTextLayoutManager:) init(textLayoutManager: NSTextLayoutManager) {
        heldLayoutManager = textLayoutManager
        super.init()
    }

    /// The delegate.
    @objc weak var delegate: (any NSTextViewportLayoutControllerDelegate)?

    /// The layout manager.
    @objc weak var textLayoutManager: NSTextLayoutManager? { heldLayoutManager }
    @nonobjc private final weak var heldLayoutManager: NSTextLayoutManager?

    /// Asks the delegate for the visible bounds, lays out the fragments there, hands each to the delegate and tells it before and after.
    @objc func layoutViewport() {
        delegate?.textViewportLayoutControllerWillLayout?(self)
        if let delegate { bounds = delegate.viewportBounds(for: self) }
        if let manager = textLayoutManager {
            manager.ensureLayout(for: manager.documentRange)
            let fragments = manager.laidOutFragments().filter { bounds.isEmpty || $0.layoutFragmentFrame.intersects(bounds) || $0.layoutFragmentFrame.height == 0 }
            if let first = fragments.first, let last = fragments.last {
                range = NSTextRange(location: first.rangeInElement.location, end: last.rangeInElement.endLocation)
            } else {
                range = nil
            }
            for fragment in fragments { delegate?.textViewportLayoutController(self, configureRenderingSurfaceFor: fragment) }
        }
        delegate?.textViewportLayoutControllerDidLayout?(self)
    }

    /// QUIRK: zero until a delegate gives bounds at a layout; observed on Mac Catalyst 27.0, pinned by TextKitTests.
    @objc var viewportBounds: CGRect { bounds }

    /// QUIRK: nil until a delegate gives bounds at a layout; observed on Mac Catalyst 27.0, pinned by TextKitTests.
    @objc var viewportRange: NSTextRange? { delegate == nil ? nil : range }

    /// The top of the location's fragment, where the viewport now starts.
    @objc(relocateViewportToTextLocation:) func relocateViewport(to textLocation: any NSTextLocation) -> CGFloat {
        guard let manager = textLayoutManager else { return 0 }
        let isEnd = textOffset(of: textLocation) == textOffset(of: manager.documentRange.endLocation)
        guard let fragment = manager.textLayoutFragment(for: textLocation) ?? (isEnd ? manager.laidOutFragments().last : nil) else { return 0 }
        let top = fragment.layoutFragmentFrame.minY
        bounds.origin.y = top
        return top
    }

    @objc(adjustViewportByVerticalOffset:) func adjustViewport(byVerticalOffset verticalOffset: CGFloat) {
        bounds.origin.y += verticalOffset
        delegate?.textViewportLayoutControllerReceivedSetNeedsLayout?(self)
    }
}
