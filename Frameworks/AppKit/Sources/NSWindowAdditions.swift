#if os(macOS)
import Foundation
import QuartzCore

/// The Cocoa error codes sharing fails with.
private let sharingInProgressCode = 67456
private let noSessionToTransferCode = 67457

/// A failure of window sharing, with the explanation for a debugger.
private func sharingError(_ code: Int, _ explanation: String) -> NSError {
    NSError(domain: NSCocoaErrorDomain, code: code, userInfo: [NSDebugDescriptionErrorKey: explanation])
}

@objc(NSWindowAdditions) @implementation
extension NSWindow {
    /// QUIRK: 520, the depth of 8-bit-per-sample RGB (observed on macOS 27.0.1); pinned by WindowPlaceholderTests.
    @objc class var defaultDepthLimit: NSWindow.Depth { NSWindow.Depth(rawValue: 520)! }

    /// A guide over the content view's bounds, made when first asked for.
    @objc var contentLayoutGuide: Any? {
        let extras = windowExtras
        if let guide = extras.contentLayoutGuide { return guide }
        let guide = NSLayoutGuide()
        extras.contentLayoutGuide = guide
        if let content = contentView {
            content.addLayoutGuide(guide)
            NSLayoutConstraint.activate([
                guide.leadingAnchor.constraint(equalTo: content.leadingAnchor),
                guide.trailingAnchor.constraint(equalTo: content.trailingAnchor),
                guide.topAnchor.constraint(equalTo: content.topAnchor),
                guide.bottomAnchor.constraint(equalTo: content.bottomAnchor),
            ])
        }
        return guide
    }

    @objc var cascadingReferenceFrame: NSRect { frame }

    /// Grows with the log of the farthest any edge moves, up to 0.35 seconds.
    /// QUIRK: the time is 0.2413 × ln(1 + d / 100) seconds for a largest edge move of d points,
    /// capped at 0.35, whichever edges move (observed on macOS 27.0.1 for moves of 1 to 1000
    /// points); pinned by WindowPlaceholderTests.
    @objc(animationResizeTime:) func animationResizeTime(_ newFrame: NSRect) -> TimeInterval {
        let old = frame
        let moves = [newFrame.minX - old.minX, newFrame.maxX - old.maxX, newFrame.minY - old.minY, newFrame.maxY - old.maxY]
        let distance = Double(moves.map { abs($0) }.max() ?? 0)
        return min(0.35, 0.241_333_333_333 * log(1 + distance / 100))
    }

    /// There is no live resize here to hold keys during.
    @objc var resizeFlags: NSEvent.ModifierFlags { [] }

    @objc(tryToPerform:with:) public override func tryToPerform(_ action: Selector, with object: Any?) -> Bool {
        if responds(to: action) {
            _ = perform(action, with: object)
            return true
        }
        if let delegate = delegate as? NSObject, delegate.responds(to: action) {
            _ = delegate.perform(action, with: object)
            return true
        }
        return false
    }

    @objc var miniwindowImage: NSImage? {
        get { windowExtras.miniwindowImage }
        set { windowExtras.miniwindowImage = newValue }
    }

    @objc var worksWhenModal: Bool { false }

    @objc(performMiniaturize:) func performMiniaturize(_ sender: Any?) {
        guard styleMask.contains(.miniaturizable) else { return NSBeep() }
        miniaturize(sender)
    }

    @objc(performZoom:) func performZoom(_ sender: Any?) {
        guard isZoomable else { return NSBeep() }
        zoom(sender)
    }

    /// The content view's drawing of the rectangle, given in the window's coordinates.
    @objc(dataWithEPSInsideRect:) func dataWithEPS(inside rect: NSRect) -> Data {
        guard let content = contentView else { return Data() }
        return content.dataWithEPS(inside: content.convert(rect, from: nil))
    }

    @objc(dataWithPDFInsideRect:) func dataWithPDF(inside rect: NSRect) -> Data {
        guard let content = contentView else { return Data() }
        return content.dataWithPDF(inside: content.convert(rect, from: nil))
    }

    @objc(print:) func printWindow(_ sender: Any?) {
        contentView?.printView(sender)
    }

    @objc(setDynamicDepthLimit:) func setDynamicDepthLimit(_ flag: Bool) {
        windowExtras.dynamicDepthLimit = flag
    }

    @objc var hasDynamicDepthLimit: Bool { windowExtras.dynamicDepthLimit }

    /// QUIRK: 87 by 33 until set (observed on macOS 27.0.1 for a titled window); pinned by WindowPlaceholderTests.
    @objc var minFullScreenContentSize: NSSize {
        get { windowExtras.minFullScreenContentSize }
        set { windowExtras.minFullScreenContentSize = newValue }
    }

    /// QUIRK: 100000 by 100000 until set (observed on macOS 27.0.1); pinned by WindowPlaceholderTests.
    @objc var maxFullScreenContentSize: NSSize {
        get { windowExtras.maxFullScreenContentSize }
        set { windowExtras.maxFullScreenContentSize = newValue }
    }

    /// Every gamut, as the screens here draw in extended colour.
    @objc(canRepresentDisplayGamut:) func canRepresent(_ displayGamut: NSDisplayGamut) -> Bool { true }

    /// Looks through the application's visible windows from the front; 0 below the number means from the top.
    @objc(windowNumberAtPoint:belowWindowWithWindowNumber:) class func windowNumber(at point: NSPoint, belowWindowWithWindowNumber windowNumber: Int) -> Int {
        var candidates = NSApplication.shared.orderedWindows.filter(\.isVisible)
        if windowNumber > 0, let index = candidates.firstIndex(where: { $0.windowNumber == windowNumber }) {
            candidates = Array(candidates[(index + 1)...])
        }
        return candidates.first { $0.frame.contains(point) }?.windowNumber ?? 0
    }

    /// Follows the drags of the mouse button that went down, moving the frame by each, until it comes up.
    @objc(performWindowDragWithEvent:) func performDrag(with event: NSEvent) {
        while let next = nextEvent(matching: [.leftMouseDragged, .leftMouseUp]) {
            if next.type == .leftMouseUp { break }
            setFrameOrigin(NSPoint(x: frame.origin.x + next.deltaX, y: frame.origin.y - next.deltaY))
        }
    }

    /// Counted, for the windows that let Return press their default button.
    @objc func disableKeyEquivalentForDefaultButtonCell() {
        windowExtras.defaultButtonKeyDisabled += 1
    }

    @objc func enableKeyEquivalentForDefaultButtonCell() {
        windowExtras.defaultButtonKeyDisabled = max(0, windowExtras.defaultButtonKeyDisabled - 1)
    }

    @objc(selectNextTab:) func selectNextTab(_ sender: Any?) { selectTab(step: 1) }

    @objc(selectPreviousTab:) func selectPreviousTab(_ sender: Any?) { selectTab(step: -1) }

    @objc(moveTabToNewWindow:) func moveTabToNewWindow(_ sender: Any?) {
        guard let group = windowExtras.tabGroup, group.windows.count > 1 else { return }
        group.removeWindow(self)
        _ = tabGroup
    }

    @objc(mergeAllWindows:) func mergeAllWindows(_ sender: Any?) {
        guard let group = tabGroup else { return }
        let identifier = tabbingIdentifier
        for window in NSApplication.shared.windows where window !== self && window.tabbingMode != .disallowed && window.tabbingIdentifier == identifier {
            guard !group.windows.contains(where: { $0 === window }) else { continue }
            group.addWindow(window)
        }
    }

    @objc(toggleTabBar:) func toggleTabBar(_ sender: Any?) { tabGroup?.toggleTabBar() }

    @objc(toggleTabOverview:) func toggleTabOverview(_ sender: Any?) {
        guard let group = tabGroup else { return }
        group.isOverviewVisible.toggle()
    }

    /// Above puts the other window just after this one in the group, below just before.
    @objc(addTabbedWindow:ordered:) func addTabbedWindow(_ window: NSWindow, ordered: NSWindow.OrderingMode) {
        guard ordered != .out, window !== self, let group = tabGroup else { return }
        group.forget(window)
        guard let index = group.windows.firstIndex(where: { $0 === self }) else { return }
        group.insertWindow(window, at: ordered == .above ? index + 1 : index)
    }

    @objc var tab: NSWindowTab {
        let extras = windowExtras
        if let tab = extras.tab { return tab }
        let tab = NSWindowTab()
        tab.owningWindow = self
        extras.tab = tab
        return tab
    }

    /// QUIRK: fails at once with Cocoa error 67457 (observed on macOS 27.0.1 with no session);
    /// pinned by WindowPlaceholderTests.
    @objc(transferWindowSharingToWindow:completionHandler:)
    func transferWindowSharing(to window: NSWindow, completionHandler: @escaping (Error?) -> Void) {
        completionHandler(sharingError(noSessionToTransferCode, "The window has no sharing session to hand over."))
    }

    @objc var hasActiveWindowSharingSession: Bool { false }

    @objc(requestSharingOfWindow:completionHandler:)
    func requestSharingOfWindow(_ window: NSWindow, completionHandler: @escaping (Error?) -> Void) {
        requestSharing(completionHandler)
    }

    @objc(requestSharingOfWindowUsingPreview:title:completionHandler:)
    func requestSharingOfWindow(usingPreview image: NSImage, title: String, completionHandler: @escaping (Error?) -> Void) {
        requestSharing(completionHandler)
    }

    @objc var windowTitlebarLayoutDirection: NSUserInterfaceLayoutDirection { NSApplication.shared.userInterfaceLayoutDirection }

    /// When the timeout passes with no event, the handler is given nil once and tracking ends.
    @objc(trackEventsMatchingMask:timeout:mode:handler:)
    func trackEvents(matching mask: NSEvent.EventTypeMask, timeout: TimeInterval, mode: RunLoop.Mode,
                     handler trackingHandler: (NSEvent?, UnsafeMutablePointer<ObjCBool>) -> Void) {
        let deadline = Date(timeIntervalSinceNow: timeout)
        var stop: ObjCBool = false
        while !stop.boolValue {
            let event = NSApplication.shared.nextEvent(matching: mask, until: deadline, inMode: mode, dequeue: true)
            trackingHandler(event, &stop)
            if event == nil { break }
        }
    }

    @objc(discardEventsMatchingMask:beforeEvent:) func discardEvents(matching mask: NSEvent.EventTypeMask, before lastEvent: NSEvent?) {
        NSApplication.shared.discardEvents(matching: mask, before: lastEvent)
    }

    /// The views' cursor rectangles are kept by the views, so the window has none of its own to forget.
    @objc func discardCursorRects() {}

    @objc var areCursorRectsEnabled: Bool { windowExtras.cursorRectsDisabled == 0 }

    /// A drag from the content view.
    @objc(beginDraggingSessionWithItems:event:source:)
    func beginDraggingSession(items: [NSDraggingItem], event: NSEvent, source: any NSDraggingSource) -> NSDraggingSession {
        beginSessionDrag(from: contentView ?? NSView(), items: items, event: event, source: source)
    }

    /// The point is in the window's coordinates; the content view runs the drag.
    @objc(dragImage:at:offset:event:pasteboard:source:slideBack:)
    func drag(_ image: NSImage, at baseLocation: NSPoint, offset initialOffset: NSSize, event: NSEvent, pasteboard pboard: NSPasteboard,
                   source sourceObj: Any, slideBack slideFlag: Bool) {
        guard let content = contentView else { return }
        _AppKitViewDragImage(content, image, content.convert(baseLocation, from: nil), initialOffset, event, pboard, sourceObj as AnyObject)
    }

    @objc(displayLinkWithTarget:selector:) func displayLink(target: Any, selector: Selector) -> CADisplayLink {
        CADisplayLink.displayLink(target: target, selector: selector)
    }

    @objc var disablesDirectTouchSystemGestures: Bool {
        get { windowExtras.disablesDirectTouchSystemGestures }
        set { windowExtras.disablesDirectTouchSystemGestures = newValue }
    }

    /// Keeps the content view's drawing of the rectangle, in the window's coordinates.
    @objc(cacheImageInRect:) func cacheImage(in rect: NSRect) {
        guard let content = contentView else { return }
        let local = content.convert(rect, from: nil)
        guard let bitmap = content.bitmapImageRepForCachingDisplay(in: local) else { return }
        content.cacheDisplay(in: local, to: bitmap)
        windowExtras.cachedImage = (rect, bitmap)
    }

    /// The views are the source of what is drawn, so the kept rectangle is drawn again from them.
    @objc func restoreCachedImage() {
        guard let cached = windowExtras.cachedImage, let content = contentView else { return }
        content.setNeedsDisplay(content.convert(cached.rect, from: nil))
        displayIfNeeded()
    }

    @objc func discardCachedImage() { windowExtras.cachedImage = nil }

    @objc(oneShot) var isOneShot: Bool {
        @objc(isOneShot) get { windowExtras.oneShot }
        set { windowExtras.oneShot = newValue }
    }

    @objc var preferredBackingLocation: NSWindow.BackingLocation {
        get { windowExtras.preferredBackingLocation }
        set { windowExtras.preferredBackingLocation = newValue }
    }

    /// QUIRK: main memory, whatever was preferred (observed on macOS 27.0.1); pinned by WindowPlaceholderTests.
    @objc var backingLocation: NSWindow.BackingLocation { .mainMemory }

    @objc func updateConstraintsIfNeeded() { contentView?.updateConstraintsForSubtreeIfNeeded() }

    /// QUIRK: the left edge and the top until set (observed on macOS 27.0.1); pinned by WindowPlaceholderTests.
    @objc(anchorAttributeForOrientation:) func anchorAttribute(for orientation: NSLayoutConstraint.Orientation) -> NSLayoutConstraint.Attribute {
        orientation == .horizontal ? windowExtras.horizontalAnchor : windowExtras.verticalAnchor
    }

    @objc(setAnchorAttribute:forOrientation:) func setAnchorAttribute(_ attr: NSLayoutConstraint.Attribute, for orientation: NSLayoutConstraint.Orientation) {
        let positional: Set<NSLayoutConstraint.Attribute> = orientation == .horizontal
            ? [.left, .right, .leading, .trailing, .centerX]
            : [.top, .bottom, .centerY, .lastBaseline, .firstBaseline]
        guard positional.contains(attr) else {
            NSException(name: .internalInconsistencyException, reason: "A window can only be anchored by an edge or centre along the orientation.", userInfo: nil).raise()
            return
        }
        if orientation == .horizontal { windowExtras.horizontalAnchor = attr } else { windowExtras.verticalAnchor = attr }
    }

    @objc(visualizeConstraints:) func visualizeConstraints(_ constraints: [NSLayoutConstraint]?) {
        windowExtras.visualizedConstraints = constraints ?? []
    }

    /// Answers a sharing request: as no one can be asked, it is declined, later, on the main queue.
    /// QUIRK: the answer is the user cancelling (Cocoa error 3072), and a request made while
    /// another from the window waits fails at once with Cocoa error 67456 (observed on macOS
    /// 27.0.1); pinned by WindowPlaceholderTests.
    @nonobjc private final func requestSharing(_ completionHandler: @escaping (Error?) -> Void) {
        let extras = windowExtras
        guard !extras.sharingRequestPending else {
            return completionHandler(sharingError(sharingInProgressCode, "The window is already waiting for a sharing request to be answered."))
        }
        extras.sharingRequestPending = true
        DispatchQueue.main.async {
            extras.sharingRequestPending = false
            completionHandler(sharingError(NSUserCancelledError, "No one was asked to share a window, so the request was declined."))
        }
    }

    /// Makes another window of the group the selected one, when the window is on screen.
    /// QUIRK: a window off screen leaves the selection as it is (observed on macOS 27.0.1);
    /// pinned by WindowPlaceholderTests.
    @nonobjc private final func selectTab(step: Int) {
        guard isVisible, let group = windowExtras.tabGroup else { return }
        let windows = group.windows
        guard windows.count > 1, let index = windows.firstIndex(where: { $0 === self }) else { return }
        let target = windows[(index + step + windows.count) % windows.count]
        group.selectedWindow = target
        target.makeKeyAndOrderFront(nil)
    }
}

@objc(NSScripting) @implementation
extension NSWindow {
    @objc var hasCloseBox: Bool { styleMask.contains(.closable) }

    @objc var hasTitleBar: Bool { styleMask.contains(.titled) }

    /// A window is not a panel; NSPanel answers for itself.
    @objc(floatingPanel) var isFloatingPanel: Bool { @objc(isFloatingPanel) get { false } }

    @objc(modalPanel) var isModalPanel: Bool { @objc(isModalPanel) get { self is NSPanel && NSApplication.shared.modalWindow === self } }

    /// A titled window that can be resized.
    @objc(zoomable) var isZoomable: Bool { @objc(isZoomable) get { styleMask.isSuperset(of: [.titled, .resizable]) } }

    /// QUIRK: counts from 1 among the application's ordered windows other than panels, and a
    /// panel answers NSNotFound (observed on macOS 27.0.1); pinned by WindowPlaceholderTests.
    @objc var orderedIndex: Int {
        get {
            guard !(self is NSPanel) else { return NSNotFound }
            return scriptableWindows().firstIndex(where: { $0 === self }).map { $0 + 1 } ?? NSNotFound
        }
        set {
            guard isVisible, !(self is NSPanel) else { return }
            let others = scriptableWindows().filter { $0 !== self && $0.isVisible }
            let place = newValue - 1
            if place <= 0 || others.isEmpty { orderFront(nil) }
            else { order(.below, relativeTo: others[min(place, others.count) - 1].windowNumber) }
        }
    }

    /// The application's windows front to back, without the panels.
    @nonobjc private final func scriptableWindows() -> [NSWindow] {
        NSApplication.shared.orderedWindows.filter { !($0 is NSPanel) }
    }

    @objc(setIsMiniaturized:) func setIsMiniaturized(_ flag: Bool) {
        if flag { miniaturize(nil) } else { deminiaturize(nil) }
    }

    @objc(setIsZoomed:) func setIsZoomed(_ flag: Bool) {
        if flag != isZoomed { zoom(nil) }
    }

    @objc(handleCloseScriptCommand:) func handleClose(_ command: NSCloseCommand) -> Any? {
        performClose(nil)
        return nil
    }

    @objc(handlePrintScriptCommand:) func handlePrint(_ command: NSScriptCommand) -> Any? {
        printWindow(nil)
        return nil
    }

    @objc(handleSaveScriptCommand:) func handleSave(_ command: NSScriptCommand) -> Any? {
        let save = NSSelectorFromString("saveDocument:")
        if let document = windowController?.document as? NSObject, document.responds(to: save) { _ = document.perform(save, with: nil) }
        return nil
    }
}

@objc(NSUserInterfaceRestoration) @implementation
extension NSWindow {
    @objc func disableSnapshotRestoration() { windowExtras.snapshotRestorationDisabled += 1 }

    @objc func enableSnapshotRestoration() {
        windowExtras.snapshotRestorationDisabled = max(0, windowExtras.snapshotRestorationDisabled - 1)
    }
}
#endif
