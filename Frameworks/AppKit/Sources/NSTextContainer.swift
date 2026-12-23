#if os(macOS)
import Foundation
import AppKitPrivate

// A container is a size, paddings and exclusion paths. Its layout manager
// and text view are not retained. Changing the size or the paths tells the
// layout manager, which drops the layout it made in the container. A path
// excludes its bounding rectangle.

private let unlimited: CGFloat = 10_000_000

@objc @implementation
extension NSTextContainer {
    private var storedSize = CGSize(width: unlimited, height: unlimited)
    private var breakMode = NSLineBreakMode.byWordWrapping
    private var paths: [NSBezierPath] = []
    private var padding: CGFloat = 5
    private var lineLimit: UInt = 0
    private var tracksWidth = false
    private var tracksHeight = false
    /// The TextKit 2 layout manager, set by it; behind textLayoutManager.
    @objc(_compatContainerTextLayoutManager) private weak var modernManagerRef: NSTextLayoutManager?

    /// Records the TextKit 2 layout manager and tells the text view.
    @nonobjc final func setModernManager(_ manager: NSTextLayoutManager?) {
        modernManagerRef = manager
        textView?.refreshModernText()
    }

    /// Makes a container of the size.
    @objc(initWithSize:) init(size: CGSize) {
        super.init()
        storedSize = size
    }

    /// Makes an unlimited container.
    @objc override convenience init() { self.init(size: CGSize(width: unlimited, height: unlimited)) }

    /// Reads a container from an archive: its size, unlimited where the
    /// archive has none, padding and flags, then the layout manager it is in.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init()
        storedSize = CGSize(width: coder.archivedNumber("NSWidth").map { CGFloat($0) } ?? unlimited,
                            height: coder.archivedNumber("NSHeight").map { CGFloat($0) } ?? unlimited)
        if let value = coder.archivedNumber("NSPadding") { padding = CGFloat(value) }
        lineLimit = UInt(max(coder.decodeInteger(forKey: "NSMaximumNumberOfLines"), 0))
        let flags = coder.archivedFlags("NSTCFlags")
        tracksWidth = flags & 1 != 0
        tracksHeight = flags & 2 != 0
        breakMode = NSLineBreakMode(rawValue: UInt(max(coder.decodeInteger(forKey: "NSLineBreakMode"), 0))) ?? .byWordWrapping
        // The manager holds the container; it is given to it here in case the archive starts at the container.
        if let manager = coder.decodeObject(of: NSLayoutManager.self, forKey: "NSLayoutManager") { layoutManager = manager }
    }

    /// Containers archive securely.
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }

    /// Writes the size, padding and the flags.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(Double(storedSize.width), forKey: "NSWidth")
        if storedSize.height != unlimited { coder.encode(Double(storedSize.height), forKey: "NSHeight") }
        if padding != 5 { coder.encode(Double(padding), forKey: "NSPadding") }
        coder.encode(Int(lineLimit), forKey: "NSMaximumNumberOfLines")
        coder.encodeFlags((tracksWidth ? 1 : 0) | (tracksHeight ? 2 : 0), forKey: "NSTCFlags")
        coder.encodePresent(layoutManager, forKey: "NSLayoutManager")
        coder.encode(Int(breakMode.rawValue), forKey: "NSLineBreakMode")
    }

    /// The size. A change is reported to the layout manager.
    @objc var size: CGSize {
        get { storedSize }
        set {
            guard newValue != storedSize else { return }
            let old = storedSize
            storedSize = newValue
            layoutManager?.containerGeometryChanged(self, from: old)
        }
    }

    /// The older name of the size.
    @objc var containerSize: NSSize {
        get { size }
        set { size = newValue }
    }

    /// Makes a container of the size.
    @objc(initWithContainerSize:) convenience init(containerSize aContainerSize: NSSize) { self.init(size: aContainerSize) }

    /// What happens to a line that does not fit.
    @objc var lineBreakMode: NSLineBreakMode {
        get { breakMode }
        set { breakMode = newValue; layoutManager?.containerGeometryChanged(self, from: storedSize) }
    }

    /// The paths text keeps out of.
    @objc var exclusionPaths: [NSBezierPath] {
        get { paths }
        set { paths = newValue.map { $0.copy() as? NSBezierPath ?? $0 }; layoutManager?.containerGeometryChanged(self, from: storedSize) }
    }

    /// The padding at both ends of a line.
    @objc var lineFragmentPadding: CGFloat {
        get { padding }
        set { padding = newValue; layoutManager?.containerGeometryChanged(self, from: storedSize) }
    }

    /// The most lines, zero for no limit.
    @objc var maximumNumberOfLines: UInt {
        get { lineLimit }
        set { lineLimit = newValue; layoutManager?.containerGeometryChanged(self, from: storedSize) }
    }

    /// Cuts a line rectangle to the container and takes away the excluded paths.
    @objc(lineFragmentRectForProposedRect:atIndex:writingDirection:remainingRect:)
    func lineFragmentRect(forProposedRect proposedRect: CGRect, at characterIndex: UInt, writingDirection baseWritingDirection: NSWritingDirection,
                          remaining remainingRect: UnsafeMutablePointer<CGRect>?) -> CGRect {
        let result = LineFragmentGeometry.fragment(proposed: proposedRect, container: storedSize, exclusions: paths.map(\.bounds),
                                                   rightToLeft: baseWritingDirection == .rightToLeft)
        remainingRect?.pointee = result.remaining
        return result.fragment
    }

    /// A container with no exclusion paths is a plain rectangle.
    @objc(simpleRectangularTextContainer) var isSimpleRectangularTextContainer: Bool { @objc(isSimpleRectangularTextContainer) get { paths.isEmpty } }

    /// Whether the width follows the text view's.
    @objc var widthTracksTextView: Bool {
        get { tracksWidth }
        set { tracksWidth = newValue }
    }

    /// Whether the height follows the text view's.
    @objc var heightTracksTextView: Bool {
        get { tracksHeight }
        set { tracksHeight = newValue }
    }

    /// The text view that shows the container.
    @objc weak var textView: NSTextView? {
        didSet {
            layoutManager?.textContainerChangedTextView(self)
            textView?.refreshModernText()
        }
    }

    /// The layout manager that fills the container; read and set through `layoutManager` (UnretainedReferences.m).
    @objc(_compatContainerLayoutManager) private weak var managerRef: NSLayoutManager?

    /// Hands the container to another layout manager: the old one stops using it, the new one takes it in the same place.
    @objc(replaceLayoutManager:) func replaceLayoutManager(_ newLayoutManager: NSLayoutManager) {
        guard let old = layoutManager, old !== newLayoutManager else { return }
        let index = old.textContainers.firstIndex(of: self).map { UInt($0) }
        let storage = old.textStorage
        old.removeTextContainer(at: index ?? 0)
        if let storage { storage.removeLayoutManager(old); storage.addLayoutManager(newLayoutManager) }
        if let index { newLayoutManager.insertTextContainer(self, at: min(index, UInt(newLayoutManager.textContainers.count))) } else { newLayoutManager.addTextContainer(self) }
    }
}
#endif
