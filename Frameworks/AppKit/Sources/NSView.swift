#if os(macOS)
import Foundation

// A view's geometry is a chain of transforms from its own coordinates to
// its superview's:
//
//   frame-space  u = rotate(boundsRotation, scale * p) - scale * boundsOrigin
//   flipped      u.y = frame.height - u.y     (when it and its superview disagree)
//   superview    q = frame.origin + rotate(frameRotation, u)
//
// where scale is the frame's size over the bounds' size. The window's base
// coordinates are those of the root of the tree, so converting between two
// views goes through the root.

private func sineCosine(degrees: CGFloat) -> (CGFloat, CGFloat) {
    // Right angles are exact, so that quarter turns lose nothing.
    var turn = degrees.truncatingRemainder(dividingBy: 360)
    if turn < 0 { turn += 360 }
    switch turn {
    case 0: return (0, 1)
    case 90: return (1, 0)
    case 180: return (0, -1)
    case 270: return (-1, 0)
    default:
        let radians = turn * .pi / 180
        return (sin(radians), cos(radians))
    }
}

private func rotated(_ point: NSPoint, degrees: CGFloat) -> NSPoint {
    guard degrees != 0 else { return point }
    let (s, c) = sineCosine(degrees: degrees)
    return NSPoint(x: point.x * c - point.y * s, y: point.x * s + point.y * c)
}

private func boundingBox(_ points: [NSPoint]) -> NSRect {
    let xs = points.map(\.x), ys = points.map(\.y)
    let minX = xs.min() ?? 0, minY = ys.min() ?? 0
    return NSRect(x: minX, y: minY, width: (xs.max() ?? 0) - minX, height: (ys.max() ?? 0) - minY)
}

private func corners(of rect: NSRect) -> [NSPoint] {
    [NSPoint(x: rect.minX, y: rect.minY), NSPoint(x: rect.maxX, y: rect.minY),
     NSPoint(x: rect.maxX, y: rect.maxY), NSPoint(x: rect.minX, y: rect.maxY)]
}

/// One axis of the autoresizing arithmetic: the change in the superview's
/// length is shared among the flexible parts (the two margins and the length)
/// in proportion to their current lengths, or equally if they are all zero.
private func autoresize(origin: CGFloat, length: CGFloat, superOrigin: CGFloat, oldSuper: CGFloat, newSuper: CGFloat,
                        lowMargin: Bool, sizable: Bool, highMargin: Bool) -> (CGFloat, CGFloat) {
    let low = origin - superOrigin
    let high = oldSuper - low - length
    var total: CGFloat = 0
    var count: CGFloat = 0
    if lowMargin { total += max(low, 0); count += 1 }
    if sizable { total += max(length, 0); count += 1 }
    if highMargin { total += max(high, 0); count += 1 }
    guard count > 0 else { return (origin, length) }
    let change = newSuper - oldSuper
    func share(_ part: CGFloat) -> CGFloat { total > 0 ? change * max(part, 0) / total : change / count }
    var newOrigin = origin, newLength = length
    if lowMargin { newOrigin += share(low) }
    if sizable { newLength = max(0, length + share(length)) }
    return (newOrigin, newLength)
}

@objc @implementation
extension NSView {
    private var viewAppearance: NSAppearance?

    @objc var appearance: NSAppearance? {
        get { viewAppearance }
        set {
            let oldName = effectiveAppearance.name
            viewAppearance = newValue
            if oldName != effectiveAppearance.name {
                viewDidChangeEffectiveAppearance()
                for child in subviews { child.notifyInheritedAppearanceChange() }
            }
        }
    }

    @objc var effectiveAppearance: NSAppearance {
        viewAppearance ?? superview?.effectiveAppearance ?? window?.effectiveAppearance ?? NSApplication.shared.effectiveAppearance
    }

    @objc func viewDidChangeEffectiveAppearance() {}

    final func notifyInheritedAppearanceChange() {
        guard viewAppearance == nil else { return }
        needsDisplay = true
        viewDidChangeEffectiveAppearance()
        for child in subviews { child.notifyInheritedAppearanceChange() }
    }

    private var viewFrame = NSRect.zero
    private var viewScale = NSSize(width: 1, height: 1)
    private var viewBoundsOrigin = NSPoint.zero
    private var viewFrameRotation: CGFloat = 0
    private var viewBoundsRotation: CGFloat = 0
    private var viewSubviews: [NSView] = []
    private var viewHidden = false
    private var viewAlpha: CGFloat = 1
    private var viewWantsLayer = false
    private var viewLayer: CALayer?
    private var viewMask: NSView.AutoresizingMask = []
    private var viewAutoresizesSubviews = true
    private var viewTranslatesMask = true
    private var viewNeedsLayout = true
    private var viewNeedsDisplay = false
    /// The part that needs to be drawn again, in the view's coordinates; null when there is none.
    @nonobjc var drawingDirtyRect = NSRect.null
    private var viewTrackingAreas: [NSTrackingArea] = []
    /// What Auto Layout keeps for the view.
    @nonobjc private final var layoutState: ViewLayoutInfo?
    /// What Auto Layout keeps for the view, which starts with its class's priorities.
    @nonobjc final var layoutInfo: ViewLayoutInfo {
        if let layoutState { return layoutState }
        let (hugging, compression) = defaultPriorities
        let made = ViewLayoutInfo(hugging: hugging, compression: compression)
        layoutState = made
        return made
    }
    /// What the view's other categories keep.
    @nonobjc final let extras = ViewExtras()

    /// Makes a view with the frame; its bounds start at the origin.
    @objc(initWithFrame:) init(frame frameRect: NSRect) {
        super.init()
        viewFrame = frameRect
    }

    /// Makes a view with an empty frame, through `init(frame:)`, so that a subclass's own runs.
    // QUIRK: init on a view, and on a subclass that overrides init(frame:), runs init(frame:)
    // with an empty frame. Observed on macOS 27.0.1 with subclasses that record the frames they
    // are made with; ViewTests pins it.
    @objc override convenience init() { self.init(frame: .zero) }

    // MARK: Hierarchy

    /// The window the view is in; read through `window` (UnretainedReferences.m).
    @objc(_compatViewWindow) private weak var viewWindowRef: NSWindow?
    /// The view this one is in; read through `superview` (UnretainedReferences.m).
    @objc(_compatViewSuperview) private weak var viewSuperviewRef: NSView?
    /// The subviews, back to front. Setting it keeps the ones that stay, in the new order, and moves the others in or out.
    @objc var subviews: [NSView] {
        get { viewSubviews }
        set {
            for view in viewSubviews where !newValue.contains(where: { $0 === view }) { view.removeFromSuperview() }
            for view in newValue where view.superview !== self { addSubview(view) }
            viewSubviews = newValue.filter { $0.superview === self }
            syncSublayers()
        }
    }

    /// Whether this is the view or is inside it.
    @objc(isDescendantOf:) func isDescendant(of view: NSView) -> Bool {
        var current: NSView? = self
        while let candidate = current {
            if candidate === view { return true }
            current = candidate.superview
        }
        return false
    }

    /// The closest view that holds both.
    @objc(ancestorSharedWithView:) func ancestorShared(with view: NSView) -> NSView? {
        var current: NSView? = self
        while let candidate = current {
            if view.isDescendant(of: candidate) { return candidate }
            current = candidate.superview
        }
        return nil
    }

    /// Adds a view at the front.
    @objc(addSubview:) func addSubview(_ view: NSView) { addSubview(view, positioned: .above, relativeTo: nil) }

    /// Adds a view, or moves a subview, above or below another one.
    @objc(addSubview:positioned:relativeTo:)
    func addSubview(_ view: NSView, positioned place: NSWindow.OrderingMode, relativeTo other: NSView?) {
        // A view cannot be its own ancestor.
        guard view !== self, !isDescendant(of: view) else { return }
        let alreadyHere = view.superview === self
        let previousAppearance = view.effectiveAppearance.name
        if alreadyHere {
            viewSubviews.removeAll { $0 === view }
        } else {
            view.removeFromSuperview()
            view.viewWillMove(toSuperview: self)
        }
        var index = place == .below ? 0 : viewSubviews.count
        if let other, let position = viewSubviews.firstIndex(where: { $0 === other }) {
            index = place == .below ? position : position + 1
        }
        viewSubviews.insert(view, at: index)
        if !alreadyHere {
            view.viewSuperviewRef = self
            view.nextResponder = self
            view.viewDidMoveToSuperview()
            view.moveToWindow(window)
            didAddSubview(view)
            if previousAppearance != view.effectiveAppearance.name { view.notifyInheritedAppearanceChange() }
        }
        view.attachLayerToSuperview()
        syncSublayers()
    }

    /// Takes the view out of its superview.
    @objc func removeFromSuperview() {
        guard let parent = superview else { return }
        // The superview may be the only thing holding the view.
        let keepAlive = self
        parent.willRemoveSubview(keepAlive)
        viewWillMove(toSuperview: nil)
        parent.viewSubviews.removeAll { $0 === keepAlive }
        viewSuperviewRef = nil
        nextResponder = nil
        viewLayer?.removeFromSuperlayer()
        viewDidMoveToSuperview()
        moveToWindow(nil)
    }

    /// Puts a view where another subview is.
    @objc(replaceSubview:with:) func replaceSubview(_ oldView: NSView, with newView: NSView) {
        guard oldView.superview === self, oldView !== newView else { return }
        let index = viewSubviews.firstIndex { $0 === oldView } ?? viewSubviews.count
        oldView.removeFromSuperview()
        addSubview(newView)
        viewSubviews.removeAll { $0 === newView }
        viewSubviews.insert(newView, at: min(index, viewSubviews.count))
        syncSublayers()
    }

    /// Called before the superview changes; nothing here.
    @objc(viewWillMoveToSuperview:) func viewWillMove(toSuperview newSuperview: NSView?) {}
    /// Called after the superview changed; nothing here.
    @objc func viewDidMoveToSuperview() {}
    /// Called before the window changes; nothing here.
    @objc(viewWillMoveToWindow:) func viewWillMove(toWindow newWindow: NSWindow?) {}
    /// Called after the window changed; nothing here.
    @objc func viewDidMoveToWindow() {}
    /// Called after a subview was added; nothing here.
    @objc(didAddSubview:) func didAddSubview(_ subview: NSView) {}
    /// Called before a subview goes; nothing here.
    @objc(willRemoveSubview:) func willRemoveSubview(_ subview: NSView) {}

    /// Moves the view and the ones below it to the window, or out of any.
    final func moveToWindow(_ newWindow: NSWindow?) {
        guard newWindow !== window else { return }
        if let old = window { old.viewWillLeave(self) }
        viewWillMove(toWindow: newWindow)
        viewWindowRef = newWindow
        if newWindow != nil {
            // A view that joins a window has to lay out and to draw.
            viewNeedsLayout = true
            viewNeedsDisplay = true
            drawingDirtyRect = .infinite
        } else {
            clearDisplayMark()
        }
        for subview in viewSubviews { subview.moveToWindow(newWindow) }
        viewDidMoveToWindow()
        if newWindow != nil { noteCornersJoinedWindow() }
    }

    /// The view's number for viewWithTag:; none (-1) unless a subclass has one.
    @objc var tag: Int { -1 }
    /// The first view, depth first and this one first, with the tag.
    @objc(viewWithTag:) func viewWithTag(_ tag: Int) -> NSView? {
        if self.tag == tag { return self }
        for subview in viewSubviews {
            if let found = subview.viewWithTag(tag) { return found }
        }
        return nil
    }

    // MARK: Geometry

    /// The frame, in the superview's coordinates.
    @objc var frame: NSRect {
        get { viewFrame }
        set {
            setFrameOrigin(newValue.origin)
            setFrameSize(newValue.size)
        }
    }

    /// Moves the frame.
    @objc(setFrameOrigin:) func setFrameOrigin(_ newOrigin: NSPoint) {
        guard newOrigin != viewFrame.origin else { return }
        viewFrame.origin = newOrigin
        syncLayerGeometry()
        postFrameChange()
    }

    /// Resizes the frame; the bounds follow at the same scale, and the subviews autoresize.
    @objc(setFrameSize:) func setFrameSize(_ newSize: NSSize) {
        let oldBoundsSize = unrotatedBoundsSize
        guard newSize != viewFrame.size else { return }
        viewFrame.size = newSize
        syncLayerGeometry()
        postFrameChange()
        if !layoutInfo.constraints.isEmpty { markLayoutNeeded() }
        markNeedsDisplay()
        if viewAutoresizesSubviews, !viewSubviews.isEmpty { resizeSubviews(withOldSize: oldBoundsSize) }
    }

    /// The frame's turn about its origin, in degrees counterclockwise.
    @objc var frameRotation: CGFloat {
        get { viewFrameRotation }
        set { viewFrameRotation = newValue; markNeedsDisplay() }
    }

    /// The bounds: with no rotation, the origin and size of the coordinate system the frame shows; with one, the box around what the frame shows.
    @objc var bounds: NSRect {
        get {
            let size = viewFrame.size
            if viewBoundsRotation == 0 {
                return NSRect(origin: viewBoundsOrigin, size: unrotatedBoundsSize)
            }
            let shift = NSPoint(x: viewBoundsOrigin.x * viewScale.width, y: viewBoundsOrigin.y * viewScale.height)
            let inside = corners(of: NSRect(origin: .zero, size: size)).map { corner -> NSPoint in
                let back = rotated(NSPoint(x: corner.x + shift.x, y: corner.y + shift.y), degrees: -viewBoundsRotation)
                return NSPoint(x: back.x / viewScale.width, y: back.y / viewScale.height)
            }
            return boundingBox(inside)
        }
        set {
            guard newValue.width > 0, newValue.height > 0, newValue.width.isFinite, newValue.height.isFinite else { return }
            viewBoundsOrigin = newValue.origin
            if viewFrame.width > 0, viewFrame.height > 0 {
                viewScale = NSSize(width: viewFrame.width / newValue.width, height: viewFrame.height / newValue.height)
            }
            markNeedsDisplay()
            postBoundsChange()
        }
    }

    /// Moves the bounds origin.
    @objc(setBoundsOrigin:) func setBoundsOrigin(_ newOrigin: NSPoint) {
        viewBoundsOrigin = newOrigin
        markNeedsDisplay()
        postBoundsChange()
    }

    /// Resizes the bounds, which scales the contents. A size that is not positive, or a frame with no area, changes nothing.
    @objc(setBoundsSize:) func setBoundsSize(_ newSize: NSSize) {
        guard newSize.width > 0, newSize.height > 0, newSize.width.isFinite, newSize.height.isFinite,
              viewFrame.width > 0, viewFrame.height > 0 else { return }
        setScale(NSSize(width: viewFrame.width / newSize.width, height: viewFrame.height / newSize.height))
    }

    /// The bounds' turn in degrees.
    @objc var boundsRotation: CGFloat {
        get { viewBoundsRotation }
        set { viewBoundsRotation = newValue; markNeedsDisplay() }
    }

    /// Moves the bounds origin by the translation, in bounds units, backwards.
    @objc(translateOriginToPoint:) func translateOrigin(to translation: NSPoint) {
        viewBoundsOrigin = NSPoint(x: viewBoundsOrigin.x - translation.x, y: viewBoundsOrigin.y - translation.y)
        markNeedsDisplay()
    }

    /// Scales the unit square, which shrinks the bounds by the factors.
    @objc(scaleUnitSquareToSize:) func scaleUnitSquare(to newUnitSize: NSSize) {
        guard newUnitSize.width > 0, newUnitSize.height > 0, newUnitSize.width.isFinite, newUnitSize.height.isFinite else { return }
        setScale(NSSize(width: viewScale.width * newUnitSize.width, height: viewScale.height * newUnitSize.height))
    }

    /// Turns the bounds by more degrees.
    @objc(rotateByAngle:) func rotate(byDegrees angle: CGFloat) { boundsRotation += angle }

    /// Whether this view or an ancestor is rotated.
    @objc(rotatedFromBase) var isRotatedFromBase: Bool {
        @objc(isRotatedFromBase) get {
            var current: NSView? = self
            while let view = current {
                if view.viewFrameRotation != 0 || view.viewBoundsRotation != 0 { return true }
                current = view.superview
            }
            return false
        }
    }

    /// Whether this view or an ancestor is rotated or has its bounds scaled.
    @objc(rotatedOrScaledFromBase) var isRotatedOrScaledFromBase: Bool {
        @objc(isRotatedOrScaledFromBase) get {
            var current: NSView? = self
            while let view = current {
                if view.viewFrameRotation != 0 || view.viewBoundsRotation != 0 || view.viewScale != NSSize(width: 1, height: 1) { return true }
                current = view.superview
            }
            return false
        }
    }

    /// Whether y grows downward; no here.
    @objc(flipped) var isFlipped: Bool { @objc(isFlipped) get { false } }
    /// Whether every pixel of the frame is painted; no here.
    @objc(opaque) var isOpaque: Bool { @objc(isOpaque) get { false } }

    /// The bounds' size before rotation: the frame's over the scale.
    private var unrotatedBoundsSize: NSSize {
        NSSize(width: viewFrame.width / viewScale.width, height: viewFrame.height / viewScale.height)
    }

    /// Changes the scale, keeping the offset of the bounds origin in the frame.
    private func setScale(_ scale: NSSize) {
        guard scale != viewScale else { return }
        viewBoundsOrigin = NSPoint(x: viewBoundsOrigin.x * viewScale.width / scale.width,
                                   y: viewBoundsOrigin.y * viewScale.height / scale.height)
        viewScale = scale
        markNeedsDisplay()
    }

    /// A point in the view's coordinates, in its superview's, or in the window's if it has none.
    private func pointToSuperview(_ point: NSPoint) -> NSPoint {
        var u = rotated(NSPoint(x: point.x * viewScale.width, y: point.y * viewScale.height), degrees: viewBoundsRotation)
        u.x -= viewBoundsOrigin.x * viewScale.width
        u.y -= viewBoundsOrigin.y * viewScale.height
        if isFlipped != (superview?.isFlipped ?? false) { u.y = viewFrame.height - u.y }
        u = rotated(u, degrees: viewFrameRotation)
        return NSPoint(x: viewFrame.minX + u.x, y: viewFrame.minY + u.y)
    }

    /// The point in frame-space, before the bounds' own transform: the superview's point undone to there.
    private func frameSpace(fromSuperview point: NSPoint) -> NSPoint {
        var u = rotated(NSPoint(x: point.x - viewFrame.minX, y: point.y - viewFrame.minY), degrees: -viewFrameRotation)
        if isFlipped != (superview?.isFlipped ?? false) { u.y = viewFrame.height - u.y }
        return u
    }

    private func pointFromSuperview(_ point: NSPoint) -> NSPoint {
        var u = frameSpace(fromSuperview: point)
        u.x += viewBoundsOrigin.x * viewScale.width
        u.y += viewBoundsOrigin.y * viewScale.height
        u = rotated(u, degrees: -viewBoundsRotation)
        return NSPoint(x: u.x / viewScale.width, y: u.y / viewScale.height)
    }

    private func pointToBase(_ point: NSPoint) -> NSPoint {
        var result = point
        var current: NSView? = self
        while let view = current {
            result = view.pointToSuperview(result)
            current = view.superview
        }
        return result
    }

    private func pointFromBase(_ point: NSPoint) -> NSPoint {
        var chain: [NSView] = []
        var current: NSView? = self
        while let view = current {
            chain.append(view)
            current = view.superview
        }
        return chain.reversed().reduce(point) { $1.pointFromSuperview($0) }
    }

    // MARK: Hit testing and conversion

    /// The deepest visible view at the point, given in the superview's coordinates; the front-most wins among overlapping siblings.
    @objc(hitTest:) func hitTest(_ point: NSPoint) -> NSView? {
        guard !viewHidden else { return nil }
        let inFrame = frameSpace(fromSuperview: point)
        guard inFrame.x >= 0, inFrame.x < viewFrame.width, inFrame.y >= 0, inFrame.y < viewFrame.height else { return nil }
        let local = pointFromSuperview(point)
        for subview in viewSubviews.reversed() {
            if let hit = subview.hitTest(local) { return hit }
        }
        return self
    }

    /// Whether the point is inside the rectangle.
    @objc(mouse:inRect:) func isMousePoint(_ point: NSPoint, in rect: NSRect) -> Bool {
        point.x >= rect.minX && point.x < rect.maxX && point.y >= rect.minY && point.y < rect.maxY
    }

    /// Converts a point from the view's coordinates, or the window's.
    @objc(convertPoint:fromView:) func convert(_ point: NSPoint, from view: NSView?) -> NSPoint {
        pointFromBase(view?.pointToBase(point) ?? point)
    }
    /// Converts a point to the view's coordinates, or the window's.
    @objc(convertPoint:toView:) func convert(_ point: NSPoint, to view: NSView?) -> NSPoint {
        let base = pointToBase(point)
        return view?.pointFromBase(base) ?? base
    }
    /// Converts a size from the view's coordinates.
    @objc(convertSize:fromView:) func convert(_ size: NSSize, from view: NSView?) -> NSSize {
        convert(NSRect(origin: .zero, size: size), from: view).size
    }
    /// Converts a size to the view's coordinates.
    @objc(convertSize:toView:) func convert(_ size: NSSize, to view: NSView?) -> NSSize {
        convert(NSRect(origin: .zero, size: size), to: view).size
    }
    /// Converts a rectangle from the view's coordinates: the box around its converted corners.
    @objc(convertRect:fromView:) func convert(_ rect: NSRect, from view: NSView?) -> NSRect {
        boundingBox(corners(of: rect).map { convert($0, from: view) })
    }
    /// Converts a rectangle to the view's coordinates: the box around its converted corners.
    @objc(convertRect:toView:) func convert(_ rect: NSRect, to view: NSView?) -> NSRect {
        boundingBox(corners(of: rect).map { convert($0, to: view) })
    }

    // MARK: Appearance and layer

    /// Whether the view is left out.
    @objc(hidden) var isHidden: Bool {
        @objc(isHidden) get { viewHidden }
        set {
            guard newValue != viewHidden else { return }
            viewHidden = newValue
            if let stack = superview as? NSStackView { stack.needsLayout = true }
            syncLayerGeometry()
            if !newValue { markNeedsDisplay() }
            if newValue { viewDidHide() } else { viewDidUnhide() }
        }
    }

    /// Whether this view or an ancestor is hidden.
    @objc(hiddenOrHasHiddenAncestor) var isHiddenOrHasHiddenAncestor: Bool {
        @objc(isHiddenOrHasHiddenAncestor) get { viewHidden || (superview?.isHiddenOrHasHiddenAncestor ?? false) }
    }

    /// The view's opacity, from 0 to 1; a value outside is kept as given, and a layer gets it clamped.
    @objc var alphaValue: CGFloat {
        get { viewAlpha }
        set {
            viewAlpha = newValue
            syncLayerGeometry()
        }
    }

    /// Whether a layer backs the view; turning it on makes one if there is none, and turning it off drops it.
    @objc var wantsLayer: Bool {
        get { viewWantsLayer }
        set {
            viewWantsLayer = newValue
            if newValue {
                if viewLayer == nil { installLayer(makeBackingLayer()) }
            } else if let layer = viewLayer {
                layer.removeFromSuperlayer()
                viewLayer = nil
            }
        }
    }

    /// The layer. A layer set here replaces the backing one and takes the view's frame, visibility and opacity like it.
    @objc var layer: CALayer? {
        get { viewLayer }
        set {
            viewLayer?.removeFromSuperlayer()
            viewLayer = nil
            if let layer = newValue { installLayer(layer) }
        }
    }

    /// Makes a plain layer anchored at its corner, which the frame places.
    @objc func makeBackingLayer() -> CALayer {
        let layer = CALayer()
        layer.anchorPoint = .zero
        return layer
    }

    private func installLayer(_ layer: CALayer) {
        viewLayer = layer
        layer.anchorPoint = .zero
        syncLayerGeometry()
        attachLayerToSuperview()
        syncSublayers()
    }

    /// The layer takes the view's frame, visibility and opacity.
    private func syncLayerGeometry() {
        guard let layer = viewLayer else { return }
        layer.frame = viewFrame
        layer.isHidden = viewHidden
        layer.opacity = Float(min(max(viewAlpha, 0), 1))
    }

    private func attachLayerToSuperview() {
        guard let layer = viewLayer, let parent = superview?.viewLayer, layer.superlayer !== parent else { return }
        parent.addSublayer(layer)
    }

    /// Puts the sublayers of the views' layers in the order of the views.
    private func syncSublayers() {
        guard let parent = viewLayer else { return }
        for layer in viewSubviews.compactMap({ $0.viewLayer }) {
            layer.removeFromSuperlayer()
            parent.addSublayer(layer)
        }
    }

    // MARK: Autoresizing

    /// How the view resizes with its superview.
    @objc var autoresizingMask: NSView.AutoresizingMask {
        get { viewMask }
        set { viewMask = newValue }
    }
    /// Whether the subviews resize with this view.
    @objc var autoresizesSubviews: Bool {
        get { viewAutoresizesSubviews }
        set { viewAutoresizesSubviews = newValue }
    }
    /// Passes the change to each subview.
    @objc(resizeSubviewsWithOldSize:) func resizeSubviews(withOldSize oldSize: NSSize) {
        for subview in viewSubviews { subview.resize(withOldSuperviewSize: oldSize) }
    }
    /// Resizes this view's frame by its mask for the change of the superview's size from the old one.
    @objc(resizeWithOldSuperviewSize:) func resize(withOldSuperviewSize oldSize: NSSize) {
        guard let parent = superview, !viewMask.isEmpty else { return }
        let newSize = parent.unrotatedBoundsSize
        let origin = parent.viewBoundsOrigin
        let across = autoresize(origin: viewFrame.minX, length: viewFrame.width, superOrigin: origin.x,
                                oldSuper: oldSize.width, newSuper: newSize.width,
                                lowMargin: viewMask.contains(.minXMargin), sizable: viewMask.contains(.width),
                                highMargin: viewMask.contains(.maxXMargin))
        let up = autoresize(origin: viewFrame.minY, length: viewFrame.height, superOrigin: origin.y,
                            oldSuper: oldSize.height, newSuper: newSize.height,
                            lowMargin: viewMask.contains(.minYMargin), sizable: viewMask.contains(.height),
                            highMargin: viewMask.contains(.maxYMargin))
        let result = NSRect(x: across.0, y: up.0, width: across.1, height: up.1)
        if result != viewFrame { frame = result }
    }
    /// Whether the autoresizing mask places the view, as opposed to constraints.
    @objc var translatesAutoresizingMaskIntoConstraints: Bool {
        get { viewTranslatesMask }
        set {
            viewTranslatesMask = newValue
            markLayoutNeeded()
        }
    }

    // MARK: Layout and display

    /// Whether the subviews need to be laid out.
    @objc var needsLayout: Bool {
        get { viewNeedsLayout }
        set { viewNeedsLayout = newValue }
    }
    /// Lays out the subviews; this class has no rule of its own, so it only clears the mark.
    @objc func layout() { viewNeedsLayout = false }
    /// Lays out this view if it is marked, and then every view below it that is.
    @objc func layoutSubtreeIfNeeded() {
        let outermost = LayoutEngine.enterPass()
        defer { if outermost { LayoutEngine.leavePass() } }
        if viewNeedsLayout {
            if outermost {
                updateConstraintsForSubtreeIfNeeded()
                LayoutEngine.apply(self)
            }
            layout()
        }
        for subview in viewSubviews { subview.layoutSubtreeIfNeeded() }
    }

    /// Whether the view must draw again. QUIRK: a view that is in no window cannot be marked; the mark stays off. Observed by marking a view that was in no window and reading the flag back, on macOS 27.0.1; pinned by ViewTests.
    @objc var needsDisplay: Bool {
        get { viewNeedsDisplay }
        set { if newValue { markNeedsDisplay() } else { clearDisplayMark() } }
    }
    /// Marks the rectangle, in the view's coordinates, as needing to draw again.
    @objc(setNeedsDisplayInRect:) func setNeedsDisplay(_ invalidRect: NSRect) { markNeedsDisplay(invalidRect) }
    /// Draws nothing; for a subclass.
    @objc(drawRect:) func draw(_ dirtyRect: NSRect) {}
    /// Called before drawing; nothing here.
    @objc func viewWillDraw() {}

    private func markNeedsDisplay(_ rect: NSRect = .infinite) {
        guard window != nil, !rect.isEmpty else { return }
        viewNeedsDisplay = true
        drawingDirtyRect = drawingDirtyRect.union(rect)
    }

    /// Forgets that the view needs to draw.
    @nonobjc final func clearDisplayMark() {
        viewNeedsDisplay = false
        drawingDirtyRect = .null
    }

    /// Draws the view and its subviews, and what is behind them, if the window is visible.
    @objc func display() {
        guard window?.isVisible == true else { return }
        layoutSubtreeIfNeeded()
        ViewRenderer.display(self, rect: nil, onlyMarked: false)
    }
    /// Draws the marked parts if the window is visible.
    @objc func displayIfNeeded() {
        guard window?.isVisible == true else { return }
        layoutSubtreeIfNeeded()
        ViewRenderer.display(self, rect: nil, onlyMarked: true)
    }

    // MARK: Tracking

    /// The tracking areas.
    @objc var trackingAreas: [NSTrackingArea] { viewTrackingAreas }
    /// Adds an area once.
    @objc(addTrackingArea:) func addTrackingArea(_ trackingArea: NSTrackingArea) {
        if !viewTrackingAreas.contains(where: { $0 === trackingArea }) { viewTrackingAreas.append(trackingArea) }
    }
    /// Removes an area.
    @objc(removeTrackingArea:) func removeTrackingArea(_ trackingArea: NSTrackingArea) {
        viewTrackingAreas.removeAll { $0 === trackingArea }
    }
    /// Called to recompute areas; nothing here.
    @objc func updateTrackingAreas() {}

    // MARK: Events

    /// Whether the activating click is also delivered; no here.
    @objc(acceptsFirstMouse:) func acceptsFirstMouse(for event: NSEvent?) -> Bool { false }

    /// Makes a view from an archive: its frame, flags and subviews.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        viewFrame = NibViews.frame(coder)
        applyArchivedState(coder)
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) open override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeViewState(coder)
    }
}
#endif
