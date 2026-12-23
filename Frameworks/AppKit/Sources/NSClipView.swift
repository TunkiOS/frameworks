#if os(macOS)
import AppKitPrivate
import Foundation

/// What a clip view keeps.
final class ClipState {
    var documentView: NSView?
    var drawsBackground = true
    var backgroundColor = NSColor.controlBackgroundColor
    var copiesOnScroll = true
    var contentInsets = NSEdgeInsets()
    var automaticallyAdjustsContentInsets = true
    var documentCursor: NSCursor?
}

@objc @implementation
extension NSClipView {
    @nonobjc final let clipState = ClipState()

    @objc(initWithFrame:) override init(frame frameRect: NSRect) { super.init(frame: frameRect) }
    @objc override init() { super.init() }
    /// Makes a clip view from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        applyArchivedClipState(coder)
    }

    /// A clip view's coordinates are its document's.
    @objc(flipped) public override var isFlipped: Bool { @objc(isFlipped) get { clipState.documentView?.isFlipped ?? false } }

    @objc var documentView: NSView? {
        get { clipState.documentView }
        set {
            clipState.documentView?.removeFromSuperview()
            clipState.documentView = newValue
            if let newValue { addSubview(newValue) }
            setBoundsOrigin(newValue?.frame.origin ?? .zero)
            documentFrameChanged()
        }
    }

    @objc var drawsBackground: Bool {
        get { clipState.drawsBackground }
        set { clipState.drawsBackground = newValue; needsDisplay = true }
    }

    @objc var backgroundColor: NSColor {
        get { clipState.backgroundColor }
        set { clipState.backgroundColor = newValue; needsDisplay = true }
    }

    @objc var contentInsets: NSEdgeInsets {
        get { clipState.contentInsets }
        set { clipState.contentInsets = newValue; documentFrameChanged() }
    }

    @objc var automaticallyAdjustsContentInsets: Bool {
        get { clipState.automaticallyAdjustsContentInsets }
        set { clipState.automaticallyAdjustsContentInsets = newValue }
    }

    @objc var documentCursor: NSCursor? {
        get { clipState.documentCursor }
        set { clipState.documentCursor = newValue }
    }

    // QUIRK: with no document the document rectangle is empty, not the
    // clip view's bounds. Observed on a new clip view on macOS 27.0.1;
    // pinned by ScrollViewTests.
    @objc var documentRect: NSRect { clipState.documentView?.frame ?? .zero }

    @objc var documentVisibleRect: NSRect {
        guard let documentView = clipState.documentView else { return .zero }
        return documentView.convert(bounds, from: self)
    }

    @objc(constrainBoundsRect:) func constrainBoundsRect(_ proposedBounds: NSRect) -> NSRect {
        NSRect(ClipGeometry.constrainBoundsRect(proposedBounds.viewRect, document: clipState.documentView?.frame.viewRect, flipped: isFlipped,
                                                insets: clipState.contentInsets.edgeInsets))
    }

    @objc(scrollToPoint:) func scroll(to newOrigin: NSPoint) {
        setBoundsOrigin(newOrigin)
        superview?.reflectScrolledClipView(self)
    }

    @objc(autoscroll:) public override func autoscroll(with event: NSEvent) -> Bool { false }
    @objc(viewBoundsChanged:) func viewBoundsChanged(_ notification: Notification) {}
    @objc(viewFrameChanged:) func viewFrameChanged(_ notification: Notification) { documentFrameChanged() }

    /// The document grew or shrank, or the clip view did: the bounds stay
    /// within it, and the scrollers show its new size.
    @nonobjc final func documentFrameChanged() {
        let constrained = constrainBoundsRect(bounds)
        if constrained.origin != bounds.origin { setBoundsOrigin(constrained.origin) }
        superview?.reflectScrolledClipView(self)
    }

    @objc(setFrameSize:) public override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        documentFrameChanged()
    }

    /// The background fills the bounds wherever they are.
    @objc(drawRect:) public override func draw(_ dirtyRect: NSRect) {
        guard clipState.drawsBackground else { return }
        clipState.backgroundColor.setFill()
        dirtyRect.intersection(bounds).fill()
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeClipViewState(coder)
    }
}

@objc(NSDeprecated) @implementation
extension NSClipView {
    @objc(constrainScrollPoint:) func constrainScroll(_ newOrigin: NSPoint) -> NSPoint {
        constrainBoundsRect(NSRect(origin: newOrigin, size: bounds.size)).origin
    }

    @objc var copiesOnScroll: Bool {
        get { clipState.copiesOnScroll }
        set { clipState.copiesOnScroll = newValue }
    }
}

@objc(NSClipViewSuperview) @implementation
extension NSView {
    @objc(reflectScrolledClipView:) func reflectScrolledClipView(_ clipView: NSClipView) {}

    @objc(scrollClipView:toPoint:) func scroll(_ clipView: NSClipView, to point: NSPoint) { clipView.scroll(to: point) }
}
#endif
