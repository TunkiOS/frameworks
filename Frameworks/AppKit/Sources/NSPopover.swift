#if os(macOS)
import Foundation
import AppKitPrivate

/// The content size used when neither the popover nor its content view gives one.
private let fallbackContentSize = NSSize(width: 320, height: 320)

private func popoverNotification(_ name: String) -> Notification.Name { Notification.Name("NSPopover" + name + "Notification") }

@objc @implementation
extension NSPopover {
    private var popoverContent: NSViewController?
    private var popoverContentSize = NSSize.zero
    private var popoverBehavior: NSPopover.Behavior = .applicationDefined
    private var popoverAnimates = true
    private var popoverAppearance: NSAppearance?
    private var popoverPositioningRect = NSRect.zero
    private weak var positioningView: NSView?
    private var preferredEdge: NSRectEdge = .minY
    /// The window the content shows in while the popover is shown.
    private var popoverWindow: NSWindow?
    private var fullSizeContent = false
    /// The side of the window the arrow is on, and its tip's place along that side.
    private final var arrow: (edge: Int, tip: Double) = (3, 0)

    /// The delegate; not retained.
    @objc weak var delegate: (any NSPopoverDelegate)?

    /// Makes a closed popover with no content.
    @objc override init() { super.init() }

    /// Makes a popover from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        popoverBehavior = coder.archivedInteger("NSBehavior").flatMap(NSPopover.Behavior.init(rawValue:)) ?? .applicationDefined
        popoverAnimates = coder.decodeBool(forKey: "NSAnimates")
        popoverContentSize = NSSize(width: coder.decodeDouble(forKey: "NSContentWidth"), height: coder.decodeDouble(forKey: "NSContentHeight"))
        fullSizeContent = coder.decodeBool(forKey: "NSHasFullSizeContent")
    }

    /// Writes when it closes, whether it animates, and the content's size.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(popoverBehavior.rawValue, forKey: "NSBehavior")
        coder.encode(popoverAnimates, forKey: "NSAnimates")
        coder.encode(Double(popoverContentSize.width), forKey: "NSContentWidth")
        coder.encode(Double(popoverContentSize.height), forKey: "NSContentHeight")
        coder.encode(fullSizeContent, forKey: "NSHasFullSizeContent")
    }

    // MARK: Values

    /// The appearance of the content.
    @objc var appearance: NSAppearance? {
        get { popoverAppearance }
        set { popoverAppearance = newValue }
    }
    /// The popover's appearance, or that of the window it points into.
    @objc var effectiveAppearance: NSAppearance {
        popoverAppearance ?? positioningView?.window?.effectiveAppearance ?? NSApplication.shared.effectiveAppearance
    }
    /// When it closes by itself.
    @objc var behavior: NSPopover.Behavior {
        get { popoverBehavior }
        set { popoverBehavior = newValue }
    }
    /// Whether showing and closing are animated.
    @objc var animates: Bool {
        get { popoverAnimates }
        set { popoverAnimates = newValue }
    }
    /// The controller whose view is shown.
    @objc var contentViewController: NSViewController? {
        get { popoverContent }
        set { popoverContent = newValue }
    }
    /// The size of the content; the window follows it while shown.
    @objc var contentSize: NSSize {
        get { popoverContentSize }
        set {
            popoverContentSize = newValue
            placeWindow()
        }
    }
    /// Whether it is showing.
    @objc(shown) var isShown: Bool { @objc(isShown) get { popoverWindow != nil } }
    /// Whether it was pulled off into a window; it never is.
    @objc(detached) var isDetached: Bool { @objc(isDetached) get { false } }
    /// The rectangle of the view it points at; the window follows it while shown.
    @objc var positioningRect: NSRect {
        get { popoverPositioningRect }
        set {
            popoverPositioningRect = newValue
            placeWindow()
        }
    }

    // MARK: Showing and closing

    /// Shows the content against the rectangle of the view, on the preferred edge or where there is room.
    @objc(showRelativeToRect:ofView:preferredEdge:)
    func show(relativeTo positioningRect: NSRect, of positioningView: NSView, preferredEdge: NSRectEdge) {
        guard let controller = popoverContent else { return }
        if popoverWindow != nil { close() }
        popoverPositioningRect = positioningRect.isEmpty ? positioningView.bounds : positioningRect
        self.positioningView = positioningView
        self.preferredEdge = preferredEdge
        notify("WillShow") { $0.popoverWillShow?($1) }
        let view = controller.view
        // A size with nothing in one direction is none.
        if popoverContentSize.width <= 0 || popoverContentSize.height <= 0 {
            popoverContentSize = view.frame.size
            if popoverContentSize.width <= 0 || popoverContentSize.height <= 0 { popoverContentSize = fallbackContentSize }
        }
        let window = PopoverSupport.makeWindow(for: self)
        window.isReleasedWhenClosed = false
        window.isOpaque = false
        window.appearance = popoverAppearance
        let root = PopoverSupport.makeFrame()
        window.contentView = root
        root.addSubview(view)
        view.nextResponder = controller
        controller.nextResponder = root
        popoverWindow = window
        placeWindow()
        window.orderFront(nil)
        notify("DidShow") { $0.popoverDidShow?($1) }
    }

    /// Puts the window against what the popover points at, and the content inside the margin left for the arrow.
    private func placeWindow() {
        guard let window = popoverWindow, let view = positioningView, let parentWindow = view.window else { return }
        let anchor = parentWindow.convertToScreen(view.convert(popoverPositioningRect, to: nil))
        let screen = parentWindow.screen?.visibleFrame ?? NSScreen.main?.visibleFrame ?? parentWindow.frame
        let edge = Int(preferredEdge.rawValue)
        let placement = PopoverPlacement.place(content: (Double(popoverContentSize.width), Double(popoverContentSize.height)),
                                               anchor: PlacementRect(anchor), preferredEdge: edge, flipped: view.isFlipped,
                                               screen: PlacementRect(screen))
        arrow = (placement.arrowEdge, placement.tip)
        PopoverSupport.point(window.contentView, edge: placement.arrowEdge, tip: CGFloat(placement.tip))
        let frame = NSRect(placement.frame)
        window.setFrame(frame, display: false)
        let margin = CGFloat(PopoverPlacement.margin)
        popoverContent?.viewIfLoaded?.frame = NSRect(x: margin, y: margin, width: popoverContentSize.width, height: popoverContentSize.height)
    }

    @objc var hasFullSizeContent: Bool {
        get { fullSizeContent }
        set { fullSizeContent = newValue }
    }

    /// Shows the content below the item's view, or below the top edge of the window whose toolbar holds the item.
    @objc(showRelativeToToolbarItem:) func show(relativeTo toolbarItem: NSToolbarItem) {
        guard let window = NSApplication.shared.windows.first(where: { $0.toolbar?.items.contains { $0 === toolbarItem } ?? false }) else {
            NSException(name: .invalidArgumentException, reason: "\(toolbarItem) is not in the toolbar of a window").raise()
            return
        }
        if let view = toolbarItem.view, view.window === window {
            show(relativeTo: view.bounds, of: view, preferredEdge: view.isFlipped ? .maxY : .minY)
        } else if let content = window.contentView {
            let top = NSRect(x: content.bounds.midX, y: content.isFlipped ? content.bounds.minY : content.bounds.maxY - 1, width: 1, height: 1)
            show(relativeTo: top, of: content, preferredEdge: content.isFlipped ? .minY : .maxY)
        }
    }

    /// Closes the popover if the delegate agrees.
    @objc(performClose:) func performClose(_ sender: Any?) {
        if let delegate, let answer = delegate.popoverShouldClose?(self), !answer { return }
        close()
    }

    /// Closes the popover.
    @objc func close() {
        guard let window = popoverWindow else { return }
        notify("WillClose") { $0.popoverWillClose?($1) }
        popoverWindow = nil
        popoverContent?.viewIfLoaded?.removeFromSuperview()
        window.close()
        notify("DidClose") { $0.popoverDidClose?($1) }
    }

    /// Tells the delegate, then everyone listening; closing carries the standard close reason.
    private func notify(_ name: String, _ call: (any NSPopoverDelegate, Notification) -> Void) {
        let closing = name.hasSuffix("Close")
        let userInfo: [AnyHashable: Any]? = closing ? ["NSPopoverCloseReasonKey": "NSPopoverCloseReasonStandard"] : nil
        let notification = Notification(name: popoverNotification(name), object: self, userInfo: userInfo)
        if let delegate { call(delegate, notification) }
        NotificationCenter.default.post(notification)
    }
}

extension PlacementRect {
    /// The rectangle in placement terms.
    init(_ rect: NSRect) {
        self.init(x: Double(rect.minX), y: Double(rect.minY), width: Double(rect.width), height: Double(rect.height))
    }
}

extension NSRect {
    /// The placement rectangle as a rectangle.
    init(_ rect: PlacementRect) {
        self.init(x: CGFloat(rect.x), y: CGFloat(rect.y), width: CGFloat(rect.width), height: CGFloat(rect.height))
    }
}
#endif
