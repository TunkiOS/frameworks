import Foundation
import UIKitPrivate

// A container is a size, paddings and exclusion paths. Its layout manager
// is not retained. Changing the size or the paths tells the
// layout manager, which drops the layout it made in the container. A path
// excludes its bounding rectangle.

private let unlimited: CGFloat = 10_000_000

@objc @implementation
extension NSTextContainer {
    private var storedSize = CGSize(width: unlimited, height: unlimited)
    private var breakMode = NSLineBreakMode.byWordWrapping
    private var paths: [UIBezierPath] = []
    private var padding: CGFloat = 5
    private var lineLimit: UInt = 0
    private var tracksWidth = false
    private var tracksHeight = false
    /// The text view that shows the container, set by it.
    @nonobjc final weak var showingView: UITextView?
    /// The TextKit 2 layout manager, set by it; behind textLayoutManager.
    @objc(_compatContainerTextLayoutManager) private weak var modernManagerRef: NSTextLayoutManager?

    /// Records the TextKit 2 layout manager.
    @nonobjc final func setModernManager(_ manager: NSTextLayoutManager?) {
        modernManagerRef = manager
    }

    /// Makes a container of the size.
    @objc(initWithSize:) init(size: CGSize) {
        super.init()
        storedSize = size
    }

    /// Makes an unlimited container.
    @objc override convenience init() { self.init(size: CGSize(width: unlimited, height: unlimited)) }

    /// Reads a container written by `encode(with:)`.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init()
        storedSize = CGSize(width: coder.decodeDouble(forKey: "NSContainerWidth"), height: coder.decodeDouble(forKey: "NSContainerHeight"))
        padding = CGFloat(coder.decodeDouble(forKey: "NSLineFragmentPadding"))
        tracksWidth = coder.decodeBool(forKey: "NSWidthTracksTextView")
        tracksHeight = coder.decodeBool(forKey: "NSHeightTracksTextView")
        breakMode = NSLineBreakMode(rawValue: max(coder.decodeInteger(forKey: "NSLineBreakMode"), 0)) ?? .byWordWrapping
    }

    /// Containers archive securely.
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }

    /// Writes the size, padding and the flags.
    /// QUIRK: the line limit is not kept, so a decoded container has none; observed on Mac Catalyst 27.0 with a round trip through a keyed archive, pinned by TextKitTests.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(Double(storedSize.width), forKey: "NSContainerWidth")
        coder.encode(Double(storedSize.height), forKey: "NSContainerHeight")
        coder.encode(Double(padding), forKey: "NSLineFragmentPadding")
        coder.encode(tracksWidth, forKey: "NSWidthTracksTextView")
        coder.encode(tracksHeight, forKey: "NSHeightTracksTextView")
        coder.encode(Int(breakMode.rawValue), forKey: "NSLineBreakMode")
    }

    /// The size, what follows the text view, the address of the exclusion paths, and the line break mode's number.
    @objc(_compatDescription) private func compatDescription() -> String {
        func says(_ flag: Bool) -> NSString { flag ? "YES" : "NO" }
        return String(format: "<%@: 0x%lx size = (%f,%f); widthTracksTextView = %@; heightTracksTextView = %@>; exclusionPaths = 0x%lx; lineBreakMode = %ld",
                      NSStringFromClass(type(of: self)) as NSString, unsafeBitCast(self, to: Int.self), Double(storedSize.width), Double(storedSize.height),
                      says(tracksWidth), says(tracksHeight), unsafeBitCast(paths as NSArray, to: Int.self), Int(breakMode.rawValue))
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

    /// What happens to a line that does not fit.
    @objc var lineBreakMode: NSLineBreakMode {
        get { breakMode }
        set { breakMode = newValue; layoutManager?.containerGeometryChanged(self, from: storedSize) }
    }

    /// The paths text keeps out of.
    @objc var exclusionPaths: [UIBezierPath] {
        get { paths }
        set { paths = newValue.map { $0.copy() as? UIBezierPath ?? $0 }; layoutManager?.containerGeometryChanged(self, from: storedSize) }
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

    /// Text in a container runs in horizontal lines.
    @objc var layoutOrientation: NSLayoutManager.TextLayoutOrientation { .horizontal }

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

    /// The layout manager that fills the container; read and set through `layoutManager` (UnretainedReferences.m).
    @objc(_compatContainerLayoutManager) private weak var managerRef: NSLayoutManager?

}

@objc(NSTextContainer_NSLayoutManagerInterface) @implementation
extension NSTextContainer {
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
