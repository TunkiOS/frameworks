#if os(macOS)
import Foundation
import CoreGraphics

// Window state shared by every window: which one is key and which is main,
// the numbers events name windows by, and the order they were shown in.
private enum WindowRegistry {
    final class Slot { weak var window: NSWindow?; init(_ window: NSWindow) { self.window = window } }
    nonisolated(unsafe) static var slots: [Int: Slot] = [:]
    /// Every window made and not yet gone, oldest first, shown or not.
    nonisolated(unsafe) static var all: [Slot] = []
    nonisolated(unsafe) static var nextNumber = 1
    nonisolated(unsafe) static weak var key: NSWindow?
    nonisolated(unsafe) static weak var main: NSWindow?

    static func number(for window: NSWindow) -> Int {
        let number = nextNumber
        nextNumber += 1
        slots[number] = Slot(window)
        slots = slots.filter { $0.value.window != nil }
        return number
    }
}

private func notificationName(_ name: String) -> Notification.Name { Notification.Name("NSWindow" + name + "Notification") }

/// The height the title bar adds to the content area.
/// QUIRK: the heights are those a window reports through frameRectForContentRect:styleMask: for a titled style: 32 points by default, 24 for a utility window, 19 for a HUD window, and none when the content view extends under the title bar. Observed by asking for the frame of a 300 by 200 content rectangle with each style mask, on macOS 27.0.1; pinned by WindowTests.
private func titleBarHeight(_ style: NSWindow.StyleMask) -> CGFloat {
    guard style.contains(.titled), !style.contains(.fullSizeContentView) else { return 0 }
    if style.contains(.utilityWindow) { return 24 }
    if style.contains(.hudWindow) { return 19 }
    return 32
}

@objc @implementation
extension NSWindow {
    private var windowAppearance: NSAppearance?
    private weak var inheritedAppearanceSource: (any NSAppearanceCustomization)?

    @objc var appearance: NSAppearance? {
        get { windowAppearance }
        set {
            let previous = effectiveAppearance.name
            windowAppearance = newValue
            if previous != effectiveAppearance.name { contentView?.notifyInheritedAppearanceChange() }
        }
    }

    @objc(_appearanceSourceObject) private func appearanceSourceObject() -> AnyObject {
        inheritedAppearanceSource ?? NSApplication.shared
    }

    @objc(_setAppearanceSourceObject:) private func setAppearanceSourceObject(_ newValue: AnyObject?) {
        let previous = effectiveAppearance.name
        inheritedAppearanceSource = newValue === self ? nil : newValue as? NSAppearanceCustomization
        if previous != effectiveAppearance.name { contentView?.notifyInheritedAppearanceChange() }
    }

    @objc var effectiveAppearance: NSAppearance {
        windowAppearance ?? inheritedAppearanceSource?.effectiveAppearance ?? NSApplication.shared.effectiveAppearance
    }

    private var windowFrame = NSRect.zero
    /// What the settings category of the window keeps.
    @nonobjc final let settings = WindowSettings()
    private var windowStyle: NSWindow.StyleMask = []
    private var windowTitle = ""
    private var windowContentView: NSView?
    /// The bitmap the views are drawn into, made when first asked for.
    private var windowBacking: NSBitmapImageRep?
    /// Set while the backing bitmap holds nothing that was drawn, so the next drawing covers all of it.
    @nonobjc final var backingIsStale = true
    private var windowBackground: NSColor?
    private weak var windowFirstResponder: NSResponder?
    private var windowNumberValue = -1
    private var windowVisible = false
    private var windowMiniaturized = false
    private var windowMinSize = NSSize.zero
    private var windowMaxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
    private var windowAlpha: CGFloat = 1
    private var windowOpaque = true
    private var windowShadow = true
    private var windowIgnoresMouse = false
    private var windowAcceptsMouseMoved = false
    private var windowReleasedWhenClosed = true
    private weak var windowMouseDownView: NSView?
    private var windowScreen: NSScreen?
    private var windowIsKey = false
    private var windowIsMain = false

    /// Makes a window around the content rectangle.
    @objc(initWithContentRect:styleMask:backing:defer:)
    init(contentRect: NSRect, styleMask style: NSWindow.StyleMask, backing backingStoreType: NSWindow.BackingStoreType, `defer` flag: Bool) {
        super.init()
        setUp(contentRect: contentRect, style: style, screen: nil)
    }

    /// Makes a window around the content rectangle, on the screen.
    @objc(initWithContentRect:styleMask:backing:defer:screen:)
    init(contentRect: NSRect, styleMask style: NSWindow.StyleMask, backing backingStoreType: NSWindow.BackingStoreType, `defer` flag: Bool, screen: NSScreen?) {
        super.init()
        setUp(contentRect: contentRect, style: style, screen: screen)
    }

    /// Makes a titled window with a 100 by 100 point content area at (100, 100).
    /// QUIRK: NSWindow() is a titled window whose content rectangle is (100, 100, 100, 100); observed on macOS 27.0.1,
    /// pinned by WindowTests.
    @objc public override convenience init() {
        self.init(contentRect: NSRect(x: 100, y: 100, width: 100, height: 100), styleMask: [.titled], backing: .buffered, defer: false)
    }

    private func setUp(contentRect: NSRect, style: NSWindow.StyleMask, screen: NSScreen?) {
        windowStyle = style
        windowScreen = screen
        windowFrame = NSWindow.frameRect(forContentRect: contentRect, styleMask: style)
        let content = NSView(frame: NSRect(origin: .zero, size: contentRect.size))
        content.nextResponder = self
        content.moveToWindow(self)
        windowContentView = content
        WindowRegistry.all = WindowRegistry.all.filter { $0.window != nil } + [WindowRegistry.Slot(self)]
    }

    /// The window with the number, if it is still around.
    @objc(_compatWindowWithNumber:) class func _compatWindow(withNumber windowNumber: Int) -> NSWindow? {
        WindowRegistry.slots[windowNumber]?.window
    }

    /// The windows that were made and still exist, oldest first.
    @objc(_compatWindows) class func _compatWindows() -> [NSWindow] { WindowRegistry.all.compactMap { $0.window } }
    /// The key window.
    @objc(_compatKeyWindow) class func _compatKeyWindow() -> NSWindow? { WindowRegistry.key }
    /// The main window.
    @objc(_compatMainWindow) class func _compatMainWindow() -> NSWindow? { WindowRegistry.main }

    // MARK: Frame and content

    /// The frame, in screen coordinates.
    @objc var frame: NSRect { windowFrame }

    /// Moves and resizes the window, and the content view with it.
    @objc(setFrame:display:) func setFrame(_ frameRect: NSRect, display flag: Bool) {
        let old = windowFrame
        guard frameRect != old else { return }
        windowFrame = frameRect
        AppKitPlatform.current?.windowFrameDidChange(self)
        if frameRect.size != old.size {
            windowContentView?.frame = NSRect(origin: .zero, size: NSWindow.contentRect(forFrameRect: frameRect, styleMask: windowStyle).size)
            post("DidResize") { $0.windowDidResize?($1) }
        }
        if frameRect.origin != old.origin { post("DidMove") { $0.windowDidMove?($1) } }
        if flag { display() }
    }

    /// Moves the window, keeping its size.
    @objc(setFrameOrigin:) func setFrameOrigin(_ point: NSPoint) {
        setFrame(NSRect(origin: point, size: windowFrame.size), display: false)
    }

    /// Moves the window so its top left corner is at the point.
    @objc(setFrameTopLeftPoint:) func setFrameTopLeftPoint(_ point: NSPoint) {
        setFrameOrigin(NSPoint(x: point.x, y: point.y - windowFrame.height))
    }

    /// Resizes the content area, keeping the top left corner of the frame.
    @objc(setContentSize:) func setContentSize(_ size: NSSize) {
        var next = frameRect(forContentRect: NSRect(origin: contentRect(forFrameRect: windowFrame).origin, size: size))
        next.origin.y = windowFrame.maxY - next.height
        setFrame(next, display: false)
    }

    /// The frame needed around the content rectangle: the title bar goes on top.
    @objc(frameRectForContentRect:styleMask:) class func frameRect(forContentRect contentRect: NSRect, styleMask style: NSWindow.StyleMask) -> NSRect {
        NSRect(x: contentRect.minX, y: contentRect.minY, width: contentRect.width, height: contentRect.height + titleBarHeight(style))
    }
    /// The content rectangle in the frame: the title bar comes off the top.
    @objc(contentRectForFrameRect:styleMask:) class func contentRect(forFrameRect frameRect: NSRect, styleMask style: NSWindow.StyleMask) -> NSRect {
        NSRect(x: frameRect.minX, y: frameRect.minY, width: frameRect.width, height: max(0, frameRect.height - titleBarHeight(style)))
    }
    /// The frame needed around the content rectangle, for this window's style.
    @objc(frameRectForContentRect:) func frameRect(forContentRect contentRect: NSRect) -> NSRect {
        NSWindow.frameRect(forContentRect: contentRect, styleMask: windowStyle)
    }
    /// The content rectangle in the frame, for this window's style.
    @objc(contentRectForFrameRect:) func contentRect(forFrameRect frameRect: NSRect) -> NSRect {
        NSWindow.contentRect(forFrameRect: frameRect, styleMask: windowStyle)
    }

    /// The area views can lay out in.
    @objc var contentLayoutRect: NSRect { NSRect(origin: .zero, size: contentRect(forFrameRect: windowFrame).size) }

    /// The root of the view tree.
    @objc var contentView: NSView? {
        get { windowContentView }
        set {
            guard newValue !== windowContentView else { return }
            if let old = windowContentView {
                old.nextResponder = nil
                old.moveToWindow(nil)
            }
            windowContentView = newValue
            if let view = newValue {
                view.removeFromSuperview()
                view.nextResponder = self
                view.frame = NSRect(origin: .zero, size: contentRect(forFrameRect: windowFrame).size)
                view.moveToWindow(self)
            }
        }
    }

    /// The smallest size; kept, not enforced.
    @objc var minSize: NSSize {
        get { windowMinSize }
        set {
            windowMinSize = newValue
            AppKitPlatform.current?.windowSizeLimitsDidChange(self)
        }
    }
    /// The largest size; kept, not enforced.
    @objc var maxSize: NSSize {
        get { windowMaxSize }
        set {
            windowMaxSize = newValue
            AppKitPlatform.current?.windowSizeLimitsDidChange(self)
        }
    }

    /// The window's parts; changing them keeps the content rectangle.
    @objc var styleMask: NSWindow.StyleMask {
        get { windowStyle }
        set {
            let content = contentRect(forFrameRect: windowFrame)
            windowStyle = newValue
            setFrame(frameRect(forContentRect: content), display: false)
        }
    }

    /// The title.
    @objc var title: String {
        get { windowTitle }
        set {
            windowTitle = newValue
            AppKitPlatform.current?.windowTitleDidChange(self)
        }
    }

    /// The screen with most of the window on it, or the one it was made for; the main screen if it is off all of them.
    @objc var screen: NSScreen? {
        if let screen = windowScreen { return screen }
        var best: NSScreen?
        var area: CGFloat = 0
        for candidate in NSScreen.screens {
            let overlap = candidate.frame.intersection(windowFrame)
            let size = overlap.isNull ? 0 : overlap.width * overlap.height
            if size > area { area = size; best = candidate }
        }
        return best ?? NSScreen.main
    }

    /// Pixels per point on the window's screen.
    @objc var backingScaleFactor: CGFloat { screen?.backingScaleFactor ?? 1 }

    /// The origin of the window's coordinates in the screen's: the corner of the content area.
    private var baseOrigin: NSPoint { contentRect(forFrameRect: windowFrame).origin }

    /// Window coordinates to screen coordinates.
    @objc(convertPointToScreen:) func convertPoint(toScreen point: NSPoint) -> NSPoint {
        NSPoint(x: point.x + baseOrigin.x, y: point.y + baseOrigin.y)
    }
    /// Screen coordinates to window coordinates.
    @objc(convertPointFromScreen:) func convertPoint(fromScreen point: NSPoint) -> NSPoint {
        NSPoint(x: point.x - baseOrigin.x, y: point.y - baseOrigin.y)
    }
    /// Window coordinates to screen coordinates.
    @objc(convertRectToScreen:) func convertToScreen(_ rect: NSRect) -> NSRect {
        NSRect(origin: convertPoint(toScreen: rect.origin), size: rect.size)
    }
    /// Screen coordinates to window coordinates.
    @objc(convertRectFromScreen:) func convertFromScreen(_ rect: NSRect) -> NSRect {
        NSRect(origin: convertPoint(fromScreen: rect.origin), size: rect.size)
    }

    // MARK: Appearance

    /// The window's opacity, between 0 and 1.
    @objc var alphaValue: CGFloat {
        get { windowAlpha }
        set { windowAlpha = min(max(newValue, 0), 1) }
    }
    /// Whether the window is opaque.
    @objc(opaque) var isOpaque: Bool {
        @objc(isOpaque) get { windowOpaque }
        set { windowOpaque = newValue }
    }
    /// Whether the window has a shadow.
    @objc var hasShadow: Bool {
        get { windowShadow }
        set { windowShadow = newValue }
    }
    /// Whether the window lets mouse events through.
    @objc var ignoresMouseEvents: Bool {
        get { windowIgnoresMouse }
        set { windowIgnoresMouse = newValue }
    }
    /// Whether the first responder hears the mouse move.
    @objc var acceptsMouseMovedEvents: Bool {
        get { windowAcceptsMouseMoved }
        set { windowAcceptsMouseMoved = newValue }
    }
    /// Whether closing releases the window; only the flag.
    @objc(releasedWhenClosed) var isReleasedWhenClosed: Bool {
        @objc(isReleasedWhenClosed) get { windowReleasedWhenClosed }
        set { windowReleasedWhenClosed = newValue }
    }

    // MARK: Ordering and status

    /// The number events name the window by; -1 before it is first shown.
    @objc var windowNumber: Int { windowNumberValue }
    /// Whether the window is on screen.
    @objc(visible) var isVisible: Bool { @objc(isVisible) get { windowVisible } }

    /// Shows the window; the first time, it gets a number, and the initial first responder takes focus.
    @objc(orderFront:) func orderFront(_ sender: Any?) {
        guard !windowVisible else { return }
        if windowNumberValue < 0 { windowNumberValue = WindowRegistry.number(for: self) }
        windowVisible = true
        AppKitPlatform.current?.windowDidShow(self)
        if windowFirstResponder == nil, let initial = initialFirstResponder { _ = makeFirstResponder(initial) }
    }
    /// Shows the window; there is no stacking order to put it at the back of.
    @objc(orderBack:) func orderBack(_ sender: Any?) { orderFront(sender) }
    /// Shows the window.
    @objc func orderFrontRegardless() { orderFront(nil) }
    /// Takes the window off the screen; it stops being key and main.
    @objc(orderOut:) func orderOut(_ sender: Any?) {
        guard windowVisible else { return }
        windowVisible = false
        AppKitPlatform.current?.windowDidHide(self)
        if windowIsKey { resignKeyWindow() }
        if windowIsMain { resignMainWindow() }
    }
    /// Shows the window and makes it key, and main if it can be.
    @objc(makeKeyAndOrderFront:) func makeKeyAndOrderFront(_ sender: Any?) {
        orderFront(sender)
        makeKeyWindow()
        makeMainWindow()
    }

    /// Whether this is the key window.
    @objc(keyWindow) var isKeyWindow: Bool { @objc(isKeyWindow) get { windowIsKey } }
    /// Whether this is the main window.
    @objc(mainWindow) var isMainWindow: Bool { @objc(isMainWindow) get { windowIsMain } }
    /// Whether it can be key: a window with a title bar can.
    @objc var canBecomeKeyWindow: Bool { windowStyle.contains(.titled) }
    /// Whether it can be main: a window with a title bar or a resize control can.
    @objc var canBecomeMainWindow: Bool { windowStyle.contains(.titled) || windowStyle.contains(.resizable) }

    /// Takes the key position from the window that has it.
    @objc func makeKeyWindow() {
        guard canBecomeKeyWindow, !windowIsKey else { return }
        WindowRegistry.key?.resignKeyWindow()
        becomeKeyWindow()
    }
    /// Takes the main position from the window that has it.
    @objc func makeMainWindow() {
        guard canBecomeMainWindow, !windowIsMain else { return }
        WindowRegistry.main?.resignMainWindow()
        becomeMainWindow()
    }
    /// Records that the window is key and tells the delegate.
    @objc func becomeKeyWindow() {
        windowIsKey = true
        WindowRegistry.key = self
        AppKitPlatform.current?.windowDidBecomeKey(self)
        post("DidBecomeKey") { $0.windowDidBecomeKey?($1) }
    }
    /// Records that the window is no longer key and tells the delegate.
    @objc func resignKeyWindow() {
        windowIsKey = false
        if WindowRegistry.key === self { WindowRegistry.key = nil }
        post("DidResignKey") { $0.windowDidResignKey?($1) }
    }
    /// Records that the window is main and tells the delegate.
    @objc func becomeMainWindow() {
        windowIsMain = true
        WindowRegistry.main = self
        post("DidBecomeMain") { $0.windowDidBecomeMain?($1) }
    }
    /// Records that the window is no longer main and tells the delegate.
    @objc func resignMainWindow() {
        windowIsMain = false
        if WindowRegistry.main === self { WindowRegistry.main = nil }
        post("DidResignMain") { $0.windowDidResignMain?($1) }
    }

    /// Whether the window is minimized.
    @objc(miniaturized) var isMiniaturized: Bool { @objc(isMiniaturized) get { windowMiniaturized } }
    /// Minimizes a visible window.
    @objc(miniaturize:) func miniaturize(_ sender: Any?) {
        guard windowVisible, !windowMiniaturized else { return }
        post("WillMiniaturize") { $0.windowWillMiniaturize?($1) }
        windowMiniaturized = true
        AppKitPlatform.current?.windowMiniaturizedDidChange(self)
        post("DidMiniaturize") { $0.windowDidMiniaturize?($1) }
    }
    /// Brings a minimized window back.
    @objc(deminiaturize:) func deminiaturize(_ sender: Any?) {
        guard windowMiniaturized else { return }
        windowMiniaturized = false
        AppKitPlatform.current?.windowMiniaturizedDidChange(self)
        post("DidDeminiaturize") { $0.windowDidDeminiaturize?($1) }
    }
    /// Closes the window if it has a close button and the delegate does not object.
    @objc(performClose:) func performClose(_ sender: Any?) {
        guard windowStyle.contains(.closable) else { return }
        if let delegate = delegate, let answer = delegate.windowShouldClose?(self), !answer { return }
        close()
    }
    /// Tells the delegate and takes the window off the screen.
    @objc func close() {
        post("WillClose") { $0.windowWillClose?($1) }
        orderOut(nil)
        AppKitPlatform.current?.windowDidClose(self)
    }

    /// Tells the delegate with the notification, and everyone who listens for it.
    private func post(_ name: String, _ call: (any NSWindowDelegate, Notification) -> Void) {
        let notification = Notification(name: notificationName(name), object: self)
        if let delegate = delegate { call(delegate, notification) }
        NotificationCenter.default.post(notification)
    }

    // MARK: Responders and events

    /// The first responder; the window if none was chosen. Read through `firstResponder` (UnretainedReferences.m).
    @objc(_compatWindowFirstResponder) private var firstResponderLookup: NSResponder { currentResponder }

    /// The first responder, or the window itself when none was chosen.
    @nonobjc private final var currentResponder: NSResponder { windowFirstResponder ?? self }

    /// Hands first responder to the responder if the current one resigns and the new one accepts. Nil or the window puts it on the window. A view of another window is refused.
    @objc(makeFirstResponder:) func makeFirstResponder(_ responder: NSResponder?) -> Bool {
        let target = responder ?? self
        let current = currentResponder
        if target === current { return true }
        if let view = target as? NSView, view.window !== self { return false }
        if current !== self, !current.resignFirstResponder() { return false }
        windowFirstResponder = nil
        if target === self { return true }
        if target.acceptsFirstResponder, target.becomeFirstResponder() {
            // A responder that handed the focus on while becoming first responder (a text field to its field editor) keeps that choice.
            if windowFirstResponder == nil { windowFirstResponder = target }
            return true
        }
        return false
    }

    /// The view that takes focus when the window is first shown.
    @objc weak var initialFirstResponder: NSView?

    /// A view is about to leave the window: if it holds first responder, the window takes it back.
    final func viewWillLeave(_ view: NSView) {
        if let responder = windowFirstResponder as? NSView, responder.isDescendant(of: view) {
            _ = responder.resignFirstResponder()
            windowFirstResponder = nil
        }
        if let pressed = windowMouseDownView, pressed.isDescendant(of: view) { windowMouseDownView = nil }
    }

    /// The deepest view at a point in the window's coordinates.
    private func view(at point: NSPoint) -> NSView? { windowContentView?.hitTest(point) }

    /// Routes an event, after the gesture recognizers have seen it. A button press goes to the view under the pointer, which becomes first responder if it accepts that; the drags and the release go to that view; scrolling goes to the view under the pointer; entering and leaving goes to the tracking area's owner; keys go to the first responder. Where there is no view the window itself is the target.
    @objc(sendEvent:) func sendEvent(_ event: NSEvent) {
        if offerToGestureRecognizers(event) { return }
        switch event.type {
        case .leftMouseDown, .rightMouseDown, .otherMouseDown:
            guard !windowIgnoresMouse else { return }
            let hit = view(at: event.locationInWindow)
            windowMouseDownView = hit
            if event.type == .leftMouseDown, let hit, hit !== windowFirstResponder, hit.acceptsFirstResponder { _ = makeFirstResponder(hit) }
            let target: NSResponder = hit ?? self
            switch event.type {
            case .leftMouseDown: target.mouseDown(with: event)
            case .rightMouseDown: target.rightMouseDown(with: event)
            default: target.otherMouseDown(with: event)
            }
        case .leftMouseUp, .rightMouseUp, .otherMouseUp:
            guard !windowIgnoresMouse else { return }
            let target: NSResponder = windowMouseDownView ?? view(at: event.locationInWindow) ?? self
            windowMouseDownView = nil
            switch event.type {
            case .leftMouseUp: target.mouseUp(with: event)
            case .rightMouseUp: target.rightMouseUp(with: event)
            default: target.otherMouseUp(with: event)
            }
        case .leftMouseDragged, .rightMouseDragged, .otherMouseDragged:
            guard !windowIgnoresMouse else { return }
            let target: NSResponder = windowMouseDownView ?? view(at: event.locationInWindow) ?? self
            switch event.type {
            case .leftMouseDragged: target.mouseDragged(with: event)
            case .rightMouseDragged: target.rightMouseDragged(with: event)
            default: target.otherMouseDragged(with: event)
            }
        case .mouseMoved:
            if windowAcceptsMouseMoved { currentResponder.mouseMoved(with: event) }
        case .mouseEntered, .mouseExited:
            let entered = event.type == .mouseEntered
            let selector = Selector(entered ? "mouseEntered:" : "mouseExited:")
            if let owner = event.trackingArea?.owner, owner.responds(to: selector) {
                _ = owner.perform(selector, with: event)
            } else {
                let target: NSResponder = view(at: event.locationInWindow) ?? self
                if entered { target.mouseEntered(with: event) } else { target.mouseExited(with: event) }
            }
        case .scrollWheel:
            guard !windowIgnoresMouse else { return }
            (view(at: event.locationInWindow) ?? self).scrollWheel(with: event)
        case .keyDown: currentResponder.keyDown(with: event)
        case .keyUp: currentResponder.keyUp(with: event)
        case .flagsChanged: currentResponder.flagsChanged(with: event)
        default: break
        }
    }

    /// The color painted behind the views.
    @objc var backgroundColor: NSColor {
        get { windowBackground ?? NSColor.windowBackgroundColor }
        set {
            windowBackground = newValue
            backingIsStale = true
        }
    }

    /// The bitmap the views are drawn into, at the content size times the backing scale.
    @objc func _compatBackingBitmap() -> NSBitmapImageRep {
        let size = NSWindow.contentRect(forFrameRect: windowFrame, styleMask: windowStyle).size
        let scale = backingScaleFactor
        let width = max(1, Int((size.width * scale).rounded(.up))), height = max(1, Int((size.height * scale).rounded(.up)))
        if let backing = windowBacking, backing.pixelsWide == width, backing.pixelsHigh == height, backing.size == size { return backing }
        let backing = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height, bitsPerSample: 8, samplesPerPixel: 4,
                                       hasAlpha: true, isPlanar: false, colorSpaceName: NSColorSpaceName(rawValue: "NSCalibratedRGBColorSpace"),
                                       bytesPerRow: 0, bitsPerPixel: 0)!
        backing.spaceOverride = CGColorSpace(name: CGColorSpace.sRGB)
        backing.isOpaque = false
        backing.size = size
        windowBacking = backing
        backingIsStale = true
        return backing
    }

    /// Brings the backing bitmap up to date, visible or not, and returns it.
    @objc func _compatRenderedBitmap() -> NSBitmapImageRep {
        let backing = _compatBackingBitmap()
        ViewRenderer.render(self)
        return backing
    }

    /// Displays the content view tree if the window is visible; the marks of the ones that need it are cleared.
    @objc func displayIfNeeded() { windowContentView?.displayIfNeeded() }
    /// Displays the whole content view tree if the window is visible.
    @objc func display() { windowContentView?.display() }
    /// Lays out the views that are marked.
    @objc func layoutIfNeeded() { windowContentView?.layoutSubtreeIfNeeded() }

    /// The delegate, not retained.
    @objc weak var delegate: (any NSWindowDelegate)?

    private var windowContentController: NSViewController?

    /// The controller whose view is the content view. Setting it loads the
    /// controller's view, sizes the window to that view, makes it the content
    /// view with the controller between the view and the window in the
    /// responder chain, and titles the window after the controller.
    @objc var contentViewController: NSViewController? {
        get { windowContentController }
        set {
            let old = windowContentController
            guard newValue !== old else { return }
            if let old, old.nextResponder === self { old.nextResponder = nil }
            windowContentController = newValue
            guard let controller = newValue else { return }
            let view = controller.view
            let size = view.frame.size
            if size.width > 0, size.height > 0 { setContentSize(size) }
            contentView = view
            view.nextResponder = controller
            controller.nextResponder = self
            if let title = controller.title { self.title = title }
        }
    }

    /// The window controller that manages the window, not retained.
    @objc weak var windowController: NSWindowController?

    /// Not available: a nib keeps a window as a template, and windows are
    /// made with -initWithContentRect:styleMask:backing:defer:.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        NSException(name: .invalidArgumentException, reason: "NSWindow does not support keyed coding; use a window template").raise()
        return nil
    }
}
#endif
