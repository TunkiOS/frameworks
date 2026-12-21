#if os(macOS)
import Foundation
import ObjectiveC
import AppKitPrivate

/// What the window's further category keeps.
final class WindowExtras {
    var miniwindowTitle: String?
    var preventsTermination = true
    var depthLimit = NSWindow.Depth(rawValue: 0)
    var borderThickness: [UInt: CGFloat] = [:]
    var manualBorderEdges: Set<UInt> = []
    var zoomedFrom: NSRect?
    var fullScreenFrom: NSRect?
    var colorSpace: NSColorSpace?
    var separatorStyle = NSTitlebarSeparatorStyle.automatic
    weak var defaultButtonCell: NSButtonCell?
    var autorecalculatesKeyViewLoop = false
    var showsToolbarButton = true
    var tabbingMode = NSWindow.TabbingMode.automatic
    var tabbingIdentifier: String?
    var tab: NSWindowTab?
    var tabGroup: NSWindowTabGroup?
    var cursorRectsDisabled = 0
    var flushDisabled = 0
    var autodisplay = true
    var graphicsContext: NSGraphicsContext?
    var restorable = false
    var restorationClass: AnyClass?
    weak var gestureView: NSView?
    var heldEvents: [NSEvent] = []
    var replaying = false
    var contentLayoutGuide: NSLayoutGuide?
    var miniwindowImage: NSImage?
    var dynamicDepthLimit = true
    var minFullScreenContentSize = NSSize(width: 87, height: 33)
    var maxFullScreenContentSize = NSSize(width: 100_000, height: 100_000)
    var defaultButtonKeyDisabled = 0
    var disablesDirectTouchSystemGestures = false
    var cachedImage: (rect: NSRect, bitmap: NSBitmapImageRep)?
    var oneShot = false
    var preferredBackingLocation = NSWindow.BackingLocation.default
    var horizontalAnchor = NSLayoutConstraint.Attribute.left
    var verticalAnchor = NSLayoutConstraint.Attribute.top
    var visualizedConstraints: [NSLayoutConstraint] = []
    var snapshotRestorationDisabled = 0
    var sharingRequestPending = false
}

private let windowExtrasKey = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)

extension NSWindow {
    /// The side object of the window, made the first time it is needed.
    @nonobjc final var windowExtras: WindowExtras {
        if let found = objc_getAssociatedObject(self, windowExtrasKey) as? WindowExtras { return found }
        let made = WindowExtras()
        objc_setAssociatedObject(self, windowExtrasKey, made, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return made
    }

    /// Tells the delegate, if it answers the selector, and then the observers.
    @nonobjc final func announce(_ name: String, delegateSelector: String) {
        let notification = Notification(name: Notification.Name("NSWindow" + name + "Notification"), object: self)
        let selector = NSSelectorFromString(delegateSelector)
        if let delegate = delegate as? NSObject, delegate.responds(to: selector) { _ = delegate.perform(selector, with: notification) }
        NotificationCenter.default.post(notification)
    }

    /// The views that can take the keyboard, in reading order from the top left.
    @nonobjc final func keyViewsInReadingOrder() -> [NSView] {
        guard let root = contentView else { return [] }
        var found: [(view: NSView, frame: NSRect)] = []
        func visit(_ view: NSView) {
            guard !view.isHidden else { return }
            if view.canBecomeKeyView {
                let frame = view.convert(view.bounds, to: nil)
                if frame.width > 0, frame.height > 0 { found.append((view, frame)) }
            }
            for subview in view.subviews { visit(subview) }
        }
        visit(root)
        let order = KeyViewOrder.readingOrder(found.map {
            PlainRect(x: Double($0.frame.minX), y: Double($0.frame.minY), width: Double($0.frame.width), height: Double($0.frame.height))
        })
        return order.map { found[$0].view }
    }

    /// Gives the keyboard to the key view after (or before) the start, the first responder's view by default, round the loop.
    @nonobjc final func moveKeyboard(forward: Bool, from start: NSView?) {
        if forward, let start, !windowExtras.autorecalculatesKeyViewLoop, let next = start.nextValidKeyView {
            _ = makeFirstResponder(next)
            return
        }
        let views = keyViewsInReadingOrder()
        guard !views.isEmpty else { return }
        var current = start ?? (firstResponder as? NSView)
        var index: Int?
        while let view = current, index == nil {
            index = views.firstIndex { $0 === view }
            current = view.superview
        }
        let next: NSView
        if let index {
            next = views[(index + (forward ? 1 : views.count - 1)) % views.count]
        } else {
            next = forward ? views[0] : views[views.count - 1]
        }
        _ = makeFirstResponder(next)
    }
}

extension NSWindow {
    /// Offers a mouse, magnify or rotate event to the enabled recognizers of the view under the press and its superviews.
    /// Returns true when the window should not route it: a gesture is under way, or one that delays such events
    /// may still begin, in which case the event is held and sent later if none does.
    @nonobjc final func offerToGestureRecognizers(_ event: NSEvent) -> Bool {
        let extras = windowExtras
        guard !extras.replaying else { return false }
        switch event.type {
        case .leftMouseDown, .rightMouseDown, .otherMouseDown:
            extras.gestureView = contentView?.hitTest(event.locationInWindow)
        case .leftMouseUp, .rightMouseUp, .otherMouseUp, .leftMouseDragged, .rightMouseDragged, .otherMouseDragged:
            break
        case .magnify, .rotate:
            extras.gestureView = contentView?.hitTest(event.locationInWindow)
        default:
            return false
        }
        var recognizers: [NSGestureRecognizer] = []
        var view = extras.gestureView
        while let current = view {
            recognizers.append(contentsOf: current.gestureRecognizers.filter(\.isEnabled))
            view = current.superview
        }
        guard !recognizers.isEmpty else { return false }
        for recognizer in recognizers { recognizer.offer(event) }
        // A gesture under way takes the event; one that has just ended takes it only if it delays such events.
        let recognized = recognizers.contains { [.began, .changed].contains($0.state) || ($0.state == .ended && $0.delays(event)) }
        let isUp = [.leftMouseUp, .rightMouseUp, .otherMouseUp].contains(event.type)
        let holding = !recognized && !isUp && recognizers.contains { $0.state == .possible && $0.delays(event) }
        for recognizer in recognizers { recognizer.settle() }
        if recognized {
            extras.heldEvents.removeAll()
            return true
        }
        if holding {
            extras.heldEvents.append(event)
            return true
        }
        let held = extras.heldEvents
        extras.heldEvents.removeAll()
        extras.replaying = true
        for earlier in held { sendEvent(earlier) }
        extras.replaying = false
        return false
    }
}

/// Answers the class property for automatic tabbing.
private enum TabbingState {
    nonisolated(unsafe) static var allowsAutomatic = false
}

@objc(NSWindowMore) @implementation
extension NSWindow {
    @objc(setTitleWithRepresentedFilename:) func setTitleWithRepresentedFilename(_ filename: String) {
        representedFilename = filename
        title = filename
    }

    @objc(setFrame:display:animate:) func setFrame(_ frameRect: NSRect, display displayFlag: Bool, animate animateFlag: Bool) {
        setFrame(frameRect, display: displayFlag)
    }

    @objc func update() { announce("DidUpdate", delegateSelector: "windowDidUpdate:") }

    @objc(zoomed) var isZoomed: Bool {
        @objc(isZoomed) get { windowExtras.zoomedFrom != nil }
    }

    @objc(zoom:) func zoom(_ sender: Any?) {
        let extras = windowExtras
        if let old = extras.zoomedFrom {
            extras.zoomedFrom = nil
            setFrame(old, display: true)
        } else if let target = (screen ?? NSScreen.main)?.visibleFrame {
            extras.zoomedFrom = frame
            setFrame(target, display: true)
        }
    }

    @objc(setContentBorderThickness:forEdge:) func setContentBorderThickness(_ thickness: CGFloat, for edge: NSRectEdge) {
        windowExtras.borderThickness[edge.rawValue] = max(0, thickness)
    }

    @objc(contentBorderThicknessForEdge:) func contentBorderThickness(for edge: NSRectEdge) -> CGFloat {
        windowExtras.borderThickness[edge.rawValue] ?? 0
    }

    @objc(setAutorecalculatesContentBorderThickness:forEdge:) func setAutorecalculatesContentBorderThickness(_ flag: Bool, for edge: NSRectEdge) {
        if flag { windowExtras.manualBorderEdges.remove(edge.rawValue) } else { windowExtras.manualBorderEdges.insert(edge.rawValue) }
    }

    @objc(autorecalculatesContentBorderThicknessForEdge:) func autorecalculatesContentBorderThickness(for edge: NSRectEdge) -> Bool {
        !windowExtras.manualBorderEdges.contains(edge.rawValue)
    }

    @objc(orderWindow:relativeTo:) func order(_ place: NSWindow.OrderingMode, relativeTo otherWin: Int) {
        if place == .out { orderOut(nil) } else { orderFront(nil) }
    }

    @objc var miniwindowTitle: String! {
        get { windowExtras.miniwindowTitle ?? title }
        set { windowExtras.miniwindowTitle = newValue }
    }

    @objc var preventsApplicationTerminationWhenModal: Bool {
        get { windowExtras.preventsTermination }
        set { windowExtras.preventsTermination = newValue }
    }

    @objc(backingAlignedRect:options:) func backingAlignedRect(_ rect: NSRect, options: AlignmentOptions) -> NSRect {
        let aligned = BackingAlignment.align(PlainRect(x: Double(rect.minX), y: Double(rect.minY), width: Double(rect.width), height: Double(rect.height)),
                                             options: options.rawValue, scale: Double(backingScaleFactor))
        return NSRect(x: aligned.x, y: aligned.y, width: aligned.width, height: aligned.height)
    }

    @objc var depthLimit: NSWindow.Depth {
        get { windowExtras.depthLimit ?? NSWindow.Depth(rawValue: 0)! }
        set { windowExtras.depthLimit = newValue }
    }

    @objc var deepestScreen: NSScreen? { screen ?? NSScreen.main }
    @objc func invalidateShadow() {}

    @objc(toggleFullScreen:) func toggleFullScreen(_ sender: Any?) {
        let extras = windowExtras
        if let old = extras.fullScreenFrom {
            announce("WillExitFullScreen", delegateSelector: "windowWillExitFullScreen:")
            extras.fullScreenFrom = nil
            styleMask.remove(.fullScreen)
            setFrame(old, display: true)
            announce("DidExitFullScreen", delegateSelector: "windowDidExitFullScreen:")
        } else {
            announce("WillEnterFullScreen", delegateSelector: "windowWillEnterFullScreen:")
            extras.fullScreenFrom = frame
            styleMask.insert(.fullScreen)
            if let whole = (screen ?? NSScreen.main)?.frame { setFrame(whole, display: true) }
            announce("DidEnterFullScreen", delegateSelector: "windowDidEnterFullScreen:")
        }
    }

    @objc var deviceDescription: [NSDeviceDescriptionKey: Any] { deepestScreen?.deviceDescription ?? [:] }

    @objc(standardWindowButton:forStyleMask:) class func standardWindowButton(_ b: NSWindow.ButtonType, for styleMask: NSWindow.StyleMask) -> NSButton? { nil }
    @objc(standardWindowButton:) func standardWindowButton(_ b: NSWindow.ButtonType) -> NSButton? { nil }

    @objc var colorSpace: NSColorSpace? {
        get { windowExtras.colorSpace }
        set { windowExtras.colorSpace = newValue }
    }

    @objc var occlusionState: NSWindow.OcclusionState { isVisible && !isMiniaturized ? .visible : [] }

    @objc var titlebarSeparatorStyle: NSTitlebarSeparatorStyle {
        get { windowExtras.separatorStyle }
        set { windowExtras.separatorStyle = newValue }
    }

    @objc(selectNextKeyView:) func selectNextKeyView(_ sender: Any?) { moveKeyboard(forward: true, from: nil) }
    @objc(selectPreviousKeyView:) func selectPreviousKeyView(_ sender: Any?) { moveKeyboard(forward: false, from: nil) }
    @objc(selectKeyViewFollowingView:) func selectKeyView(following view: NSView) { moveKeyboard(forward: true, from: view) }
    @objc(selectKeyViewPrecedingView:) func selectKeyView(preceding view: NSView) { moveKeyboard(forward: false, from: view) }
    @objc var keyViewSelectionDirection: NSWindow.SelectionDirection { .directSelection }

    @objc var defaultButtonCell: NSButtonCell? {
        get { windowExtras.defaultButtonCell }
        set { windowExtras.defaultButtonCell = newValue }
    }

    @objc var autorecalculatesKeyViewLoop: Bool {
        get { windowExtras.autorecalculatesKeyViewLoop }
        set { windowExtras.autorecalculatesKeyViewLoop = newValue }
    }

    @objc func recalculateKeyViewLoop() {
        let views = keyViewsInReadingOrder()
        for (index, view) in views.enumerated() { view.nextKeyView = views[(index + 1) % views.count] }
    }

    @objc var showsToolbarButton: Bool {
        get { windowExtras.showsToolbarButton }
        set { windowExtras.showsToolbarButton = newValue }
    }

    @objc class var allowsAutomaticWindowTabbing: Bool {
        get { TabbingState.allowsAutomatic }
        set {}
    }

    @objc class var userTabbingPreference: NSWindow.UserTabbingPreference { .inFullScreen }

    @objc var tabbingMode: NSWindow.TabbingMode {
        get { windowExtras.tabbingMode }
        set { windowExtras.tabbingMode = newValue }
    }

    /// The identifier set, or one made from the class's name.
    /// QUIRK: a window whose identifier was never set answers its class's name followed by
    /// "-(null)-(null)-VT-", as the system does (observed on macOS 27.0.1, a Swift subclass giving
    /// its module-qualified name); pinned by ViewControllerAdditionTests.
    @objc var tabbingIdentifier: NSWindow.TabbingIdentifier {
        get { windowExtras.tabbingIdentifier ?? NSStringFromClass(type(of: self)) + "-(null)-(null)-VT-" }
        set {
            windowExtras.tabbingIdentifier = newValue
            _ = tabGroup
        }
    }

    /// The windows of the group, when there is more than one.
    @objc var tabbedWindows: [NSWindow]? {
        guard let windows = windowExtras.tabGroup?.windows, windows.count > 1 else { return nil }
        return windows
    }

    /// The window's group, made when first asked for.
    /// QUIRK: only a titled window that can be closed and resized, and is not a panel, has a group
    /// of its own from the start, and any window does once its tabbing identifier is set; a window
    /// whose tabbing is disallowed has none; the window stays the group's selected one as others
    /// join (observed on macOS 27.0.1); pinned by ViewControllerAdditionTests and WindowPlaceholderTests.
    @objc weak var tabGroup: NSWindowTabGroup? {
        if let group = windowExtras.tabGroup { return group }
        guard tabbingMode != .disallowed else { return nil }
        let eligible = styleMask.isSuperset(of: [.titled, .closable, .resizable]) && !(self is NSPanel)
        guard eligible || windowExtras.tabbingIdentifier != nil else { return nil }
        let group = NSWindowTabGroup()
        group.addWindow(self)
        group.selectedWindow = self
        return group
    }

    @objc(nextEventMatchingMask:) func nextEvent(matching mask: NSEvent.EventTypeMask) -> NSEvent? {
        nextEvent(matching: mask, until: .distantFuture, inMode: RunLoop.Mode("NSEventTrackingRunLoopMode"), dequeue: true)
    }

    @objc(nextEventMatchingMask:untilDate:inMode:dequeue:)
    func nextEvent(matching mask: NSEvent.EventTypeMask, until expiration: Date?, inMode mode: RunLoop.Mode, dequeue deqFlag: Bool) -> NSEvent? {
        NSApplication.shared.nextEvent(matching: mask, until: expiration, inMode: mode, dequeue: deqFlag)
    }

    @objc(postEvent:atStart:) func postEvent(_ event: NSEvent, atStart flag: Bool) { NSApplication.shared.postEvent(event, atStart: flag) }
    @objc var currentEvent: NSEvent? { NSApplication.shared.currentEvent }
    @objc var mouseLocationOutsideOfEventStream: NSPoint { convertPoint(fromScreen: NSEvent.mouseLocation) }

    @objc func disableCursorRects() { windowExtras.cursorRectsDisabled += 1 }
    @objc func enableCursorRects() { windowExtras.cursorRectsDisabled = max(0, windowExtras.cursorRectsDisabled - 1) }
    @objc(invalidateCursorRectsForView:) func invalidateCursorRects(for view: NSView) {}
    @objc func resetCursorRects() {}

    @objc(registerForDraggedTypes:) func registerForDraggedTypes(_ newTypes: [NSPasteboard.PasteboardType]) {
        DragRegistry.register(newTypes, for: self)
    }

    @objc func unregisterDraggedTypes() { DragRegistry.unregister(self) }

    @objc(useOptimizedDrawing:) func useOptimizedDrawing(_ flag: Bool) {}

    @objc(disableFlushWindow) func disableFlushing() { windowExtras.flushDisabled += 1 }
    @objc(enableFlushWindow) func enableFlushing() { windowExtras.flushDisabled = max(0, windowExtras.flushDisabled - 1) }
    @objc(flushWindowDisabled) var isFlushingDisabled: Bool { @objc(isFlushWindowDisabled) get { windowExtras.flushDisabled > 0 } }
    @objc(flushWindow) func flush() { if windowExtras.flushDisabled == 0 { displayIfNeeded() } }
    @objc(flushWindowIfNeeded) func flushIfNeeded() { flush() }

    @objc(autodisplay) var isAutodisplaying: Bool {
        @objc(isAutodisplay) get { windowExtras.autodisplay }
        set { windowExtras.autodisplay = newValue }
    }

    @objc var graphicsContext: NSGraphicsContext? {
        let extras = windowExtras
        if extras.graphicsContext == nil { extras.graphicsContext = NSGraphicsContext(bitmapImageRep: _compatBackingBitmap()) }
        return extras.graphicsContext
    }

    @objc var showsResizeIndicator: Bool {
        get { false }
        set {}
    }

    @objc var windowRef: UnsafeMutableRawPointer { Unmanaged.passUnretained(self).toOpaque() }
    @objc func disableScreenUpdatesUntilFlush() {}

    @objc(miniaturizable) var isMiniaturizable: Bool { @objc(isMiniaturizable) get { styleMask.contains(.miniaturizable) } }
    @objc(resizable) var isResizable: Bool { @objc(isResizable) get { styleMask.contains(.resizable) } }

    @objc(setIsVisible:) func setIsVisible(_ flag: Bool) { if flag { orderFront(nil) } else { orderOut(nil) } }

    @objc(restorable) var isRestorable: Bool {
        @objc(isRestorable) get { windowExtras.restorable }
        set { windowExtras.restorable = newValue }
    }

    @objc var restorationClass: (any NSWindowRestoration.Type)? {
        get { windowExtras.restorationClass as? any NSWindowRestoration.Type }
        set { windowExtras.restorationClass = newValue }
    }
}
#endif
