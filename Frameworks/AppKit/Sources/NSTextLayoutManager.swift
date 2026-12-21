#if os(macOS)
import Foundation

// TextKit 2 over the layout manager. A location is an offset in the text
// storage's string. A TextKit 2 layout manager keeps a layout manager of
// its own: giving it a container adds the container to that layout
// manager, and giving it to a content storage adds that layout manager to
// the text storage, so text views lay the text out as they do any other.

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
}

/// The offset of a location: zero for a location of another kind.
private func offset(of location: any NSTextLocation) -> Int { (location as AnyObject as? TextOffsetLocation)?.offset ?? 0 }

/// An empty range at the start.
private func emptyRange() -> NSTextRange { NSTextRange(location: TextOffsetLocation.at(0), end: nil)! }

@objc @implementation
extension NSTextRange {
    private var start: any NSTextLocation = TextOffsetLocation.at(0)
    private var end: any NSTextLocation = TextOffsetLocation.at(0)

    /// A range between the locations; nil if the end comes first.
    @objc(initWithLocation:endLocation:) init?(location: any NSTextLocation, end endLocation: (any NSTextLocation)?) {
        let last = endLocation ?? location
        start = location
        end = last
        super.init()
        if last.compare(location) == .orderedAscending { return nil }
    }

    /// Whether the start and end compare equal.
    @objc(empty) var isEmpty: Bool { @objc(isEmpty) get { start.compare(end) == .orderedSame } }
    /// The start.
    @objc var location: any NSTextLocation { start }
    /// The end.
    @objc var endLocation: any NSTextLocation { end }
}

/// Sets a property the header declares read-only, through the setter of the
/// stored property that implements it.
func setStoredProperty(of object: NSObject, setter: String, to value: AnyObject?) {
    _ = object.perform(NSSelectorFromString(setter), with: value)
}

@objc @implementation
extension NSTextContentManager {
    private var managers: [NSTextLayoutManager] = []

    /// The delegate.
    @objc weak var delegate: (any NSTextContentManagerDelegate)?

    /// A content manager with no layout managers.
    @objc override init() { super.init() }

    /// The layout managers.
    @objc var textLayoutManagers: [NSTextLayoutManager] { managers }

    /// Takes the layout manager from the content manager it had.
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
        textLayoutManager.setContent(nil)
    }

    /// Runs the block.
    @objc(performEditingTransactionUsingBlock:) func performEditingTransaction(_ transaction: () -> Void) { transaction() }

    /// Empty: a plain content manager holds no text.
    @objc var documentRange: NSTextRange { emptyRange() }
}

@objc @implementation
extension NSTextContentStorage {
    private var markers = false
    private var storage: NSTextStorage? = NSTextStorage()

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
        transaction()
        current?.endEditing()
    }

    /// From the start to the end of the text storage's string.
    @objc public override var documentRange: NSTextRange {
        NSTextRange(location: TextOffsetLocation.at(0), end: TextOffsetLocation.at(storage?.length ?? 0))!
    }

    /// The location the offset away, if it is in the document.
    @objc(locationFromLocation:withOffset:) func location(_ location: any NSTextLocation, offsetBy offset: Int) -> (any NSTextLocation)? {
        let (position, overflow) = AppKit.offset(of: location).addingReportingOverflow(offset)
        guard !overflow, position >= 0, position <= storage?.length ?? 0 else { return nil }
        return TextOffsetLocation.at(position)
    }

    /// The characters between the locations.
    @objc(offsetFromLocation:toLocation:) public override func offset(from: any NSTextLocation, to: any NSTextLocation) -> Int {
        AppKit.offset(of: to) - AppKit.offset(of: from)
    }
}

@objc @implementation
extension NSTextLayoutManager {
    /// The layout manager that lays the text out.
    @nonobjc final let layout = NSLayoutManager()
    private var viewport: NSTextViewportLayoutController?

    /// A layout manager with no container and no content.
    @objc override init() { super.init() }

    /// The content manager, set by it.
    @objc weak var textContentManager: NSTextContentManager?

    /// Records the content manager and tells the container's text view.
    @nonobjc final func setContent(_ manager: NSTextContentManager?) {
        setStoredProperty(of: self, setter: "setTextContentManager:", to: manager)
        textContainer?.textView?.refreshModernText()
    }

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
        }
    }

    /// The viewport controller, made the first time it is asked for.
    @objc var textViewportLayoutController: NSTextViewportLayoutController {
        if let viewport { return viewport }
        let controller = NSTextViewportLayoutController(textLayoutManager: self)
        viewport = controller
        return controller
    }

    /// Marks the text view showing the container for drawing.
    @objc(ensureLayoutForRange:) func ensureLayout(for range: NSTextRange) {
        textContainer?.textView?.needsDisplay = true
    }

    /// The content manager's document.
    @objc var documentRange: NSTextRange { textContentManager?.documentRange ?? emptyRange() }
}

@objc @implementation
extension NSTextViewportLayoutController {
    /// A controller for the layout manager.
    @objc(initWithTextLayoutManager:) init(textLayoutManager: NSTextLayoutManager) {
        self.textLayoutManager = textLayoutManager
        super.init()
    }

    /// The delegate.
    @objc weak var delegate: (any NSTextViewportLayoutControllerDelegate)?

    /// The layout manager.
    @objc private(set) weak var textLayoutManager: NSTextLayoutManager?

    /// Tells the delegate, lays out the whole document, and tells the delegate again.
    @objc func layoutViewport() {
        delegate?.textViewportLayoutControllerWillLayout?(self)
        if let manager = textLayoutManager { manager.ensureLayout(for: manager.documentRange) }
        delegate?.textViewportLayoutControllerDidLayout?(self)
    }
}
#endif
