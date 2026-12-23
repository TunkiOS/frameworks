#if os(macOS)
import Foundation
import AppKitPrivate

/// What the view's display, keyboard, tooltip, tracking, drag, full screen and gesture categories keep.
final class ViewExtras {
    var postsFrameChanges = true
    var postsBoundsChanges = true
    var acceptsTouches = false
    var wantsRestingTouches = false
    var redrawPolicy = NSView.LayerContentsRedrawPolicy.onSetNeedsDisplay
    var contentsPlacement = NSView.LayerContentsPlacement.scaleAxesIndependently
    var drawsSubviewsIntoLayer = false
    var usesCoreImageFilters = false
    var compositingFilter: CIFilter?
    var contentFilters: [CIFilter] = []
    var shadow: NSShadow?
    var clips = false
    var layoutDirection: NSUserInterfaceLayoutDirection?
    var bestResolutionSurface = true
    var extendedRangeSurface = false
    var focusRingType = NSFocusRingType.default
    var toolTip: String?
    var trackingRects: [(tag: Int, area: NSTrackingArea)] = []
    var gestureRecognizers: [NSGestureRecognizer] = []
    var fullScreen: (window: NSWindow, frame: NSRect, superview: NSView?, windowFrame: NSRect)?
    var canDrawConcurrently = false
    var inLiveResize = false
    var backgroundFilters: [CIFilter] = []
    var preparedContentRect = NSRect.zero
    var exclusiveGestureBehavior = NSView.ExclusiveGestureBehavior.inherit
    var prefersCompactControlSizeMetrics = false
    var writingToolsCoordinator: NSWritingToolsCoordinator?
    var textSelectionManager: NSTextSelectionManager?
    var identifier: NSUserInterfaceItemIdentifier?
    var pressureConfiguration: NSPressureConfiguration?
    /// The resolved corner radii, and the frame they were worked out for.
    var cornerRadii: (radii: AnyObject, frame: NSRect)?
    /// The guides made for layout regions, by the region's key.
    var layoutRegionGuides: [Int: NSLayoutGuide] = [:]
    /// The rectangle getRectsBeingDrawn:count: hands out, which stays valid while the view lives.
    let drawnRect = UnsafeMutablePointer<NSRect>.allocate(capacity: 1)

    deinit { drawnRect.deallocate() }

    nonisolated(unsafe) static var nextTrackingTag = 1
}

extension NSView {
    /// Posts that the frame changed, if the view does so.
    @nonobjc final func postFrameChange() {
        guard extras.postsFrameChanges else { return }
        NotificationCenter.default.post(name: Notification.Name("NSViewFrameDidChangeNotification"), object: self)
    }

    /// Posts that the bounds changed, if the view does so.
    @nonobjc final func postBoundsChange() {
        guard extras.postsBoundsChanges else { return }
        NotificationCenter.default.post(name: Notification.Name("NSViewBoundsDidChangeNotification"), object: self)
    }

    /// The scale from the view's points to backing pixels.
    @nonobjc final var backingScale: CGFloat { window?.backingScaleFactor ?? NSScreen.main?.backingScaleFactor ?? 1 }

    /// The scale from the bounds to the frame, which the layer's coordinates follow.
    @nonobjc final var contentScale: NSSize {
        let box = bounds
        guard box.width > 0, box.height > 0 else { return NSSize(width: 1, height: 1) }
        return NSSize(width: frame.width / box.width, height: frame.height / box.height)
    }
}

@objc(NSViewDisplay) @implementation
extension NSView {
    /// While the view draws, the one rectangle it was asked to draw; otherwise none.
    @objc(getRectsBeingDrawn:count:) func getRectsBeingDrawn(_ rects: UnsafeMutablePointer<UnsafePointer<NSRect>?>?, count: UnsafeMutablePointer<Int>?) {
        guard let drawing = ViewRenderer.drawing, drawing.view === self else {
            rects?.pointee = nil
            count?.pointee = 0
            return
        }
        extras.drawnRect.pointee = drawing.dirty
        rects?.pointee = UnsafePointer(extras.drawnRect)
        count?.pointee = 1
    }

    @objc var wantsDefaultClipping: Bool { true }
    @objc func viewDidHide() {}
    @objc func viewDidUnhide() {}

    @objc(sortSubviewsUsingFunction:context:)
    func sortSubviews(_ compare: @convention(c) (NSView, NSView, UnsafeMutableRawPointer?) -> ComparisonResult, context: UnsafeMutableRawPointer?) {
        let sorted = subviews.enumerated().sorted { a, b in
            switch compare(a.element, b.element, context) {
            case .orderedAscending: return true
            case .orderedDescending: return false
            default: return a.offset < b.offset
            }
        }.map(\.element)
        subviews = sorted
    }

    @objc func removeFromSuperviewWithoutNeedingDisplay() { removeFromSuperview() }
    @objc func viewDidChangeBackingProperties() {}

    @objc var postsFrameChangedNotifications: Bool {
        get { extras.postsFrameChanges }
        set { extras.postsFrameChanges = newValue }
    }

    @objc var postsBoundsChangedNotifications: Bool {
        get { extras.postsBoundsChanges }
        set { extras.postsBoundsChanges = newValue }
    }

    /// Works in backing pixels, then back in the view's coordinates.
    @objc(backingAlignedRect:options:) func backingAlignedRect(_ rect: NSRect, options: AlignmentOptions) -> NSRect {
        let pixels = convertToBacking(rect)
        let aligned = BackingAlignment.align(PlainRect(x: Double(pixels.minX), y: Double(pixels.minY), width: Double(pixels.width), height: Double(pixels.height)),
                                             options: options.rawValue, scale: 1)
        return convertFromBacking(NSRect(x: aligned.x, y: aligned.y, width: aligned.width, height: aligned.height))
    }

    @objc(centerScanRect:) func centerScanRect(_ rect: NSRect) -> NSRect {
        let scale = backingScale
        let minX = (rect.minX * scale).rounded() / scale, minY = (rect.minY * scale).rounded() / scale
        let maxX = (rect.maxX * scale).rounded() / scale, maxY = (rect.maxY * scale).rounded() / scale
        return NSRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }

    @objc(convertPointToBacking:) func convertToBacking(_ point: NSPoint) -> NSPoint { NSPoint(x: point.x * backingScale, y: point.y * backingScale) }
    @objc(convertPointFromBacking:) func convertFromBacking(_ point: NSPoint) -> NSPoint { NSPoint(x: point.x / backingScale, y: point.y / backingScale) }
    @objc(convertSizeToBacking:) func convertToBacking(_ size: NSSize) -> NSSize { NSSize(width: size.width * backingScale, height: size.height * backingScale) }
    @objc(convertSizeFromBacking:) func convertFromBacking(_ size: NSSize) -> NSSize { NSSize(width: size.width / backingScale, height: size.height / backingScale) }
    @objc(convertRectToBacking:) func convertToBacking(_ rect: NSRect) -> NSRect {
        NSRect(origin: convertToBacking(rect.origin), size: convertToBacking(rect.size))
    }
    @objc(convertRectFromBacking:) func convertFromBacking(_ rect: NSRect) -> NSRect {
        NSRect(origin: convertFromBacking(rect.origin), size: convertFromBacking(rect.size))
    }

    /// The layer's coordinates are the bounds scaled to the frame, from the bounds origin; they run upward unless the view is flipped.
    @objc(convertPointToLayer:) func convertToLayer(_ point: NSPoint) -> NSPoint {
        let scale = contentScale, box = bounds
        let y = (point.y - box.minY) * scale.height
        return NSPoint(x: (point.x - box.minX) * scale.width, y: y)
    }

    @objc(convertPointFromLayer:) func convertFromLayer(_ point: NSPoint) -> NSPoint {
        let scale = contentScale, box = bounds
        return NSPoint(x: point.x / scale.width + box.minX, y: point.y / scale.height + box.minY)
    }

    @objc(convertSizeToLayer:) func convertToLayer(_ size: NSSize) -> NSSize {
        NSSize(width: size.width * contentScale.width, height: size.height * contentScale.height)
    }

    @objc(convertSizeFromLayer:) func convertFromLayer(_ size: NSSize) -> NSSize {
        NSSize(width: size.width / contentScale.width, height: size.height / contentScale.height)
    }

    @objc(convertRectToLayer:) func convertToLayer(_ rect: NSRect) -> NSRect {
        NSRect(origin: convertToLayer(rect.origin), size: convertToLayer(rect.size))
    }

    @objc(convertRectFromLayer:) func convertFromLayer(_ rect: NSRect) -> NSRect {
        NSRect(origin: convertFromLayer(rect.origin), size: convertFromLayer(rect.size))
    }

    @objc func lockFocusIfCanDraw() -> Bool { false }

    @objc class var focusView: NSView? { ViewRenderer.drawing?.view }

    @objc func displayIfNeededIgnoringOpacity() { displayIfNeeded() }
    @objc(displayRectIgnoringOpacity:) func displayIgnoringOpacity(_ rect: NSRect) { display(rect) }
    @objc(displayIfNeededInRectIgnoringOpacity:) func displayIfNeededIgnoringOpacity(_ rect: NSRect) { displayIfNeeded(rect) }

    /// Marks the moved rectangle, where it was and where it went, to draw again.
    @objc(translateRectsNeedingDisplayInRect:by:) func translateRectsNeedingDisplay(in clipRect: NSRect, by delta: NSSize) {
        setNeedsDisplay(clipRect)
        setNeedsDisplay(clipRect.offsetBy(dx: delta.width, dy: delta.height))
    }

    @objc var needsPanelToBecomeKey: Bool { false }
    @objc var mouseDownCanMoveWindow: Bool { false }

    @objc var acceptsTouchEvents: Bool {
        get { extras.acceptsTouches }
        set { extras.acceptsTouches = newValue }
    }

    @objc var wantsRestingTouches: Bool {
        get { extras.wantsRestingTouches }
        set { extras.wantsRestingTouches = newValue }
    }

    @objc var layerContentsRedrawPolicy: NSView.LayerContentsRedrawPolicy {
        get { extras.redrawPolicy }
        set { extras.redrawPolicy = newValue }
    }

    @objc var layerContentsPlacement: NSView.LayerContentsPlacement {
        get { extras.contentsPlacement }
        set { extras.contentsPlacement = newValue }
    }

    @objc var wantsUpdateLayer: Bool { false }
    @objc func updateLayer() {}

    @objc var canDrawSubviewsIntoLayer: Bool {
        get { extras.drawsSubviewsIntoLayer }
        set { extras.drawsSubviewsIntoLayer = newValue }
    }

    @objc var layerUsesCoreImageFilters: Bool {
        get { extras.usesCoreImageFilters }
        set { extras.usesCoreImageFilters = newValue }
    }

    @objc var compositingFilter: CIFilter? {
        get { extras.compositingFilter }
        set {
            extras.compositingFilter = newValue
            layer?.compositingFilter = newValue
        }
    }

    @objc var contentFilters: [CIFilter] {
        get { extras.contentFilters }
        set {
            extras.contentFilters = newValue
            layer?.filters = newValue.isEmpty ? nil : newValue
        }
    }

    @objc var shadow: NSShadow? {
        get { extras.shadow }
        set { extras.shadow = newValue?.copy() as? NSShadow; needsDisplay = true }
    }

    /// The layer's masking when there is a layer, else what was set.
    @objc var clipsToBounds: Bool {
        get { layer?.masksToBounds ?? extras.clips }
        set {
            extras.clips = newValue
            layer?.masksToBounds = newValue
        }
    }

    @objc func viewWillStartLiveResize() {}
    @objc func viewDidEndLiveResize() {}
    /// Whether a live resize was begun and not ended.
    @objc var inLiveResize: Bool { extras.inLiveResize }

    /// What was set, else the superview's, else the application's.
    @objc var userInterfaceLayoutDirection: NSUserInterfaceLayoutDirection {
        get { extras.layoutDirection ?? superview?.userInterfaceLayoutDirection ?? NSApplication.shared.userInterfaceLayoutDirection }
        set { extras.layoutDirection = newValue }
    }

    @objc func prepareForReuse() {
        isHidden = false
        alphaValue = 1
    }

    @objc var enclosingMenuItem: NSMenuItem? { nil }

    @objc var wantsBestResolutionOpenGLSurface: Bool {
        get { extras.bestResolutionSurface }
        set { extras.bestResolutionSurface = newValue }
    }

    @objc var wantsExtendedDynamicRangeOpenGLSurface: Bool {
        get { extras.extendedRangeSurface }
        set { extras.extendedRangeSurface = newValue }
    }

}

@objc(NSKeyboardUI) @implementation
extension NSView {
    /// A hidden view takes none; otherwise the first subview that takes it.
    @objc(performKeyEquivalent:) public override func performKeyEquivalent(with event: NSEvent) -> Bool {
        guard !isHidden else { return false }
        return subviews.contains { $0.performKeyEquivalent(with: event) }
    }

    @objc var canBecomeKeyView: Bool { acceptsFirstResponder && !isHiddenOrHasHiddenAncestor }

    @objc(setKeyboardFocusRingNeedsDisplayInRect:) func setKeyboardFocusRingNeedsDisplay(_ rect: NSRect) { setNeedsDisplay(rect) }

    @objc var focusRingType: NSFocusRingType {
        get { extras.focusRingType }
        set { extras.focusRingType = newValue }
    }

    @objc class var defaultFocusRingType: NSFocusRingType { .default }

    /// The view's menu.
    @objc(menuForEvent:) func menu(for event: NSEvent) -> NSMenu? { menu }
}

@objc(NSToolTipSupport) @implementation
extension NSView {
    @objc var toolTip: String? {
        get { extras.toolTip }
        set { extras.toolTip = newValue }
    }

    /// With no tooltip service there is no rectangle to keep; the tag is 0.
    @objc(addToolTipRect:owner:userData:) func addToolTip(_ rect: NSRect, owner: Any, userData data: UnsafeMutableRawPointer?) -> NSView.ToolTipTag { 0 }
    @objc(removeToolTip:) func removeToolTip(_ tag: NSView.ToolTipTag) {}
    @objc func removeAllToolTips() { extras.toolTip = nil }
}

@objc(NSTrackingRectSupport) @implementation
extension NSView {
    @objc(addCursorRect:cursor:) func addCursorRect(_ rect: NSRect, cursor object: NSCursor) {}
    @objc(removeCursorRect:cursor:) func removeCursorRect(_ rect: NSRect, cursor object: NSCursor) {}
    @objc func discardCursorRects() {}
    @objc func resetCursorRects() {}

    /// A tracking area for entering and leaving the rectangle, kept under a new tag.
    @objc(addTrackingRect:owner:userData:assumeInside:)
    func addTrackingRect(_ rect: NSRect, owner: Any, userData data: UnsafeMutableRawPointer?, assumeInside flag: Bool) -> NSView.TrackingRectTag {
        let tag = ViewExtras.nextTrackingTag
        ViewExtras.nextTrackingTag += 1
        var options: NSTrackingArea.Options = [.mouseEnteredAndExited, .activeAlways]
        if flag { options.insert(.assumeInside) }
        let area = NSTrackingArea(rect: rect, options: options, owner: owner as AnyObject, userInfo: nil)
        extras.trackingRects.append((tag, area))
        addTrackingArea(area)
        return tag
    }

    @objc(removeTrackingRect:) func removeTrackingRect(_ tag: NSView.TrackingRectTag) {
        for entry in extras.trackingRects where entry.tag == tag { removeTrackingArea(entry.area) }
        extras.trackingRects.removeAll { $0.tag == tag }
    }
}

@objc(NSDrag) @implementation
extension NSView {
    @objc var registeredDraggedTypes: [NSPasteboard.PasteboardType] { DragRegistry.types(of: self) }
    @objc(registerForDraggedTypes:) func registerForDraggedTypes(_ newTypes: [NSPasteboard.PasteboardType]) { DragRegistry.register(newTypes, for: self) }
    @objc func unregisterDraggedTypes() { DragRegistry.unregister(self) }

}

@objc(NSFullScreenMode) @implementation
extension NSView {
    /// Makes the view its window's content view and the window as large as the screen; it goes back on exit.
    @objc(enterFullScreenMode:withOptions:) func enterFullScreenMode(_ screen: NSScreen, withOptions options: [NSView.FullScreenModeOptionKey: Any]?) -> Bool {
        guard extras.fullScreen == nil, let window else { return false }
        extras.fullScreen = (window, frame, superview, window.frame)
        if window.contentView !== self {
            removeFromSuperview()
            window.contentView = self
        }
        window.setFrame(screen.frame, display: true)
        return true
    }

    @objc(exitFullScreenModeWithOptions:) func exitFullScreenMode(options: [NSView.FullScreenModeOptionKey: Any]?) {
        guard let saved = extras.fullScreen else { return }
        extras.fullScreen = nil
        saved.window.setFrame(saved.windowFrame, display: true)
        if let parent = saved.superview, parent !== self {
            if saved.window.contentView === self { saved.window.contentView = parent }
            parent.addSubview(self)
        }
        frame = saved.frame
    }

    @objc(inFullScreenMode) var isInFullScreenMode: Bool { @objc(isInFullScreenMode) get { extras.fullScreen != nil } }
}

@objc(NSGestureRecognizer) @implementation
extension NSView {
    @objc var gestureRecognizers: [NSGestureRecognizer] {
        get { extras.gestureRecognizers }
        set {
            for recognizer in extras.gestureRecognizers { recognizer.attach(to: nil) }
            extras.gestureRecognizers = []
            for recognizer in newValue { addGestureRecognizer(recognizer) }
        }
    }

    /// A recognizer belongs to one view, so adding it here takes it from the one it was on.
    @objc(addGestureRecognizer:) func addGestureRecognizer(_ gestureRecognizer: NSGestureRecognizer) {
        if let old = gestureRecognizer.view, old !== self { old.removeGestureRecognizer(gestureRecognizer) }
        guard !extras.gestureRecognizers.contains(where: { $0 === gestureRecognizer }) else { return }
        extras.gestureRecognizers.append(gestureRecognizer)
        gestureRecognizer.attach(to: self)
    }

    @objc(removeGestureRecognizer:) func removeGestureRecognizer(_ gestureRecognizer: NSGestureRecognizer) {
        guard extras.gestureRecognizers.contains(where: { $0 === gestureRecognizer }) else { return }
        extras.gestureRecognizers.removeAll { $0 === gestureRecognizer }
        gestureRecognizer.attach(to: nil)
    }
}

/// Runs a drag for the Objective-C dragImage:at:offset:event:pasteboard:source:slideBack:, which Swift cannot implement.
@_cdecl("_AppKitViewDragImage")
func _AppKitViewDragImage(_ view: NSView, _ image: NSImage, _ location: NSPoint, _ offset: NSSize, _ event: NSEvent,
                          _ pasteboard: NSPasteboard, _ source: AnyObject?) {
    runViewDrag(from: view, image: image, at: location, offset: offset, event: event, pasteboard: pasteboard, source: source)
}
#endif
