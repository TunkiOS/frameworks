import UIKitPrivate
import Foundation
import CoreGraphics
import QuartzCore

@objc @implementation
extension UIView {
    @nonobjc final let record = ViewRecord()

    /// Makes a view with an empty frame, through `initWithFrame:`, so that a subclass which sets itself up there is
    /// set up however it is made.
    @objc override convenience init() {
        self.init(frame: .zero)
    }

    /// Makes a view at a frame, with a layer of the class's `layerClass`.
    @objc(initWithFrame:) init(frame: CGRect) {
        super.init()
        setUp(frame: frame)
    }

    /// Makes a view from an archive, as `UIView+Archiving.swift` reads it.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        setUp(frame: .zero)
        decodeView(from: coder)
    }

    /// The view's class, place and whatever differs from a new view's, as `ViewDescriptions.swift` writes them.
    @objc(_compatDescription) private func compatDescription() -> String { describedInFull }

    /// The layer class; a plain layer unless a subclass says otherwise.
    @objc class var layerClass: AnyClass { CALayer.self }
    /// The view's layer.
    @objc var layer: CALayer { record.layer }

    /// Inside an animation block, a change to an animatable property animates; outside one, the layer's changes
    /// are immediate.
    @objc(actionForLayer:forKey:) func action(for layer: CALayer, forKey event: String) -> CAAction? {
        ViewAnimation.action(for: self, layer: layer, key: event)
    }

    // MARK: Interaction and tag

    /// Whether hit testing can find the view; true by default.
    @objc(userInteractionEnabled) var isUserInteractionEnabled: Bool {
        @objc(isUserInteractionEnabled) get { record.interactive }
        set {
            guard record.interactive != newValue else { return }
            record.interactive = newValue
            if !newValue { FocusMovement.becameUnavailable(self) }
        }
    }

    /// The tag; zero by default.
    @objc var tag: Int {
        get { record.tag }
        set { record.tag = newValue }
    }

    // MARK: Gesture recognizers

    /// The recognizers attached to the view, in the order they were added. Setting the list attaches
    /// each one and detaches those left out. The one that lifts text out of a field or text view is not listed.
    @objc var gestureRecognizers: [UIGestureRecognizer]? {
        get {
            let listed = record.gestures.filter(\.isListed)
            return listed.isEmpty ? nil : listed
        }
        set {
            for old in record.gestures where old.isListed && !(newValue ?? []).contains(where: { $0 === old }) { removeGestureRecognizer(old) }
            for added in newValue ?? [] { addGestureRecognizer(added) }
        }
    }

    /// Attaches a recognizer; one attached to another view is taken from it first.
    @objc(addGestureRecognizer:) func addGestureRecognizer(_ gestureRecognizer: UIGestureRecognizer) {
        if gestureRecognizer.record.view === self { return }
        gestureRecognizer.record.view?.removeGestureRecognizer(gestureRecognizer)
        gestureRecognizer.record.view = self
        record.gestures.append(gestureRecognizer)
    }

    /// Detaches a recognizer; one that has begun is cancelled.
    @objc(removeGestureRecognizer:) func removeGestureRecognizer(_ gestureRecognizer: UIGestureRecognizer) {
        guard record.gestures.contains(where: { $0 === gestureRecognizer }) else { return }
        gestureRecognizer.interrupt()
        record.gestures.removeAll { $0 === gestureRecognizer }
        gestureRecognizer.record.view = nil
    }

    // MARK: Display

    /// Whether the view awaits layout.
    @objc var _compatNeedsLayout: Bool { record.needsLayout }
    /// Whether the view awaits drawing.
    @objc var _compatNeedsDisplay: Bool { record.needsDisplay }
    /// The marked part, null when none.
    @objc var _compatDirtyRect: CGRect { record.dirty }

    /// Displays the layer if the view is marked: `drawRect:` is called with the marked part, and the mark is cleared.
    @objc func _compatDisplayIfNeeded() {
        guard record.needsDisplay else { return }
        layer.display()
    }

    /// Draws the layer's contents when it is displayed: the view's `drawRect:`, when a subclass has one, into a new bitmap
    /// of the layer's size that becomes the contents. Only the marked part is drawn again over the old contents.
    @objc(displayLayer:) func display(_ layer: CALayer) {
        let dirty = record.needsDisplay ? record.dirty : CGRect.null
        record.needsDisplay = false
        record.dirty = .null
        // Without drawRect: there is something to draw only where the layer's class or drawLayer:inContext: does.
        guard drawsItself || layerDraws(layer) else { return }
        let bounds = layer.bounds
        // A text field's line stands at half points, where the system has a view for it, on any screen; its discs are on whole pixels.
        let scale = max(record.scaleWhileDrawn ?? layer.contentsScale, (self as? UITextField).map { $0.isSecureTextEntry ? 1 : 2 } ?? 1)
        record.drawnScale = scale
        // This framework's own views draw what the system has in views of their own, which let what is behind them through.
        let opaque = layer.isOpaque && !drawsForItsSize
        guard let space = CGColorSpace(name: CGColorSpace.sRGB) else { return }
        let width = Int((bounds.width * scale).rounded(.up)), height = Int((bounds.height * scale).rounded(.up))
        guard width > 0, height > 0, let context = CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: space,
            bitmapInfo: (opaque ? CGImageAlphaInfo.noneSkipFirst : CGImageAlphaInfo.premultipliedFirst).rawValue) else {
            layer.contents = nil
            return
        }
        context.scaleBy(x: scale, y: scale)
        // From here on y grows downward, as drawLayer:inContext: and drawRect: have it.
        context.translateBy(x: -bounds.minX, y: bounds.maxY)
        context.scaleBy(x: 1, y: -1)
        ContextBase.settle(context)
        var region = dirty.isNull ? bounds : dirty.intersection(bounds)
        // A part is drawn over what was there: the old contents come first, the part is cleared, and drawing is limited to it.
        if region != bounds, !region.isNull, let previous = layer.contents, CFGetTypeID(previous as CFTypeRef) == CGImage.typeID {
            let old = previous as! CGImage
            if old.width == width, old.height == height {
                context.saveGState()
                context.concatenate(context.ctm.inverted())
                context.draw(old, in: CGRect(x: 0, y: 0, width: width, height: height))
                context.restoreGState()
                context.clear(region)
                if opaque {
                    context.setFillColor(record.shownBackground ?? CGColor(gray: 0, alpha: 1))
                    context.fill(region)
                }
            } else {
                region = bounds
            }
        } else if region != bounds {
            region = bounds
        }
        if opaque, region == bounds {
            context.setFillColor(record.shownBackground ?? CGColor(gray: 0, alpha: 1))
            context.fill(bounds)
        }
        layer.delegate?.layerWillDraw?(layer)
        context.saveGState()
        if region != bounds { context.clip(to: region) }
        layer.draw(in: context)
        context.restoreGState()
        let image = context.makeImage()
        layer.contents = image
        record.drawnImage = image
    }

    /// Nothing to do before the view draws.
    @objc(layerWillDraw:) func layerWillDraw(_ layer: CALayer) {}

    /// Draws the layer's contents into a context in the view's coordinates, y downward: makes it current and calls
    /// `drawRect:` with the part to draw.
    @objc(drawLayer:inContext:) func draw(_ layer: CALayer, in ctx: CGContext) {
        guard drawsItself else { return }
        let bounds = layer.bounds
        let clip = ctx.boundingBoxOfClipPath
        let rect = clip.isNull || clip.isInfinite ? bounds : clip.intersection(bounds)
        ctx.saveGState()
        GraphicsContexts.drawing(in: ctx) { TraitReads.run(.drawing, for: self) { draw(rect) } }
        ctx.restoreGState()
    }

    // MARK: Drawing the hierarchy

    /// Draws the view, scaled to fit the rectangle, into the current context.
    @objc(drawViewHierarchyInRect:afterScreenUpdates:) func drawHierarchy(in rect: CGRect, afterScreenUpdates afterUpdates: Bool) -> Bool {
        guard let ctx = GraphicsContexts.current, bounds.width > 0, bounds.height > 0 else { return false }
        if afterUpdates { layoutIfNeeded() }
        ctx.saveGState()
        ctx.translateBy(x: rect.minX, y: rect.minY)
        ctx.scaleBy(x: rect.width / bounds.width, y: rect.height / bounds.height)
        ctx.translateBy(x: -bounds.minX, y: -bounds.minY)
        renderTree(into: ctx, placed: false)
        ctx.restoreGState()
        return true
    }

    /// A view of the same size and place showing an image of this one as it is now.
    @objc(snapshotViewAfterScreenUpdates:) func snapshotView(afterScreenUpdates afterUpdates: Bool) -> UIView? {
        let size = bounds.size
        guard size.width > 0, size.height > 0 else { return nil }
        let format = UIGraphicsImageRendererFormat()
        format.scale = UIScreen.main.scale
        let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            _ = self.drawHierarchy(in: CGRect(origin: .zero, size: size), afterScreenUpdates: afterUpdates)
        }
        let snapshot = UIView(frame: CGRect(origin: .zero, size: size))
        snapshot.layer.isOpaque = false
        snapshot.layer.contentsScale = format.scale
        snapshot.layer.contents = image.cgImage
        return snapshot
    }

    // MARK: Responders

    /// What comes before the superview in the responder chain, once a controller can be one.
    @objc func _compatOwningResponder() -> UIResponder? { record.owner }
    /// Sets the owning responder, which is not retained.
    @objc(_compatSetOwningResponder:) func _compatSetOwning(_ responder: UIResponder?) { record.owner = responder }

    /// The owning responder if there is one, else the superview.
    @objc(nextResponder) public override var next: UIResponder? { record.owner ?? record.superview }

    /// A view that is in no window cannot become first responder.
    @objc public override func becomeFirstResponder() -> Bool {
        guard window != nil else { return false }
        return super.becomeFirstResponder()
    }
}

/// The members the SDK declares in its `UIViewGeometry` category.
@objc(UIViewGeometry) @implementation
extension UIView {
    // MARK: Geometry

    /// The view's rectangle in its superview's coordinates, as the layer holds it.
    @objc var frame: CGRect {
        get { layer.frame }
        set {
            let old = layer.bounds.size
            layer.frame = newValue
            sizeChanged(from: old)
            safeAreaMayHaveMoved(whole: old != layer.bounds.size)
            if old != layer.bounds.size { (self as? UIScrollView)?.keepOffsetInRange() }
        }
    }

    /// The view's own rectangle; a new size lays the view out again and resizes subviews.
    @objc var bounds: CGRect {
        get { layer.bounds }
        set {
            let old = layer.bounds.size
            layer.bounds = newValue
            sizeChanged(from: old)
            guard old != newValue.size else { return }
            safeAreaMayHaveMoved(whole: true)
            (self as? UIScrollView)?.keepOffsetInRange()
        }
    }

    /// The layer's position.
    @objc var center: CGPoint {
        get { layer.position }
        set {
            layer.position = newValue
            safeAreaMayHaveMoved(whole: false)
        }
    }

    /// The layer's affine transform.
    @objc var transform: CGAffineTransform {
        get { layer.affineTransform() }
        set { layer.setAffineTransform(newValue) }
    }

    /// The layer's transform with its depth, which is drawn in perspective.
    @objc var transform3D: CATransform3D {
        get { layer.transform }
        set { layer.transform = newValue }
    }

    /// The autoresizing mask.
    @objc var autoresizingMask: UIView.AutoresizingMask {
        get { record.autoresizing }
        set { record.autoresizing = newValue }
    }

    /// Whether subviews follow this view's size.
    @objc var autoresizesSubviews: Bool {
        get { record.autoresizesSubviews }
        set { record.autoresizesSubviews = newValue }
    }

    /// The view's current size: it has no content to measure.
    @objc(sizeThatFits:) func sizeThatFits(_ size: CGSize) -> CGSize { bounds.size }

    /// Takes the size that fits, keeping the frame's origin.
    @objc func sizeToFit() {
        let fit = sizeThatFits(bounds.size)
        frame = CGRect(origin: frame.origin, size: fit)
    }

    // MARK: Hit testing and coordinates

    /// The deepest view at the point, front to back, among those that are visible, take touches and are
    /// not nearly transparent (up to 0.01; runAnchoredResizeTests). A point outside the view finds nothing, whatever lies outside
    /// its bounds.
    @objc(hitTest:withEvent:) func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard !isHidden, isUserInteractionEnabled, Double(layer.opacity) > 0.01, self.point(inside: point, with: event) else { return nil }
        for subview in record.subviews.reversed() {
            if let hit = subview.hitTest(convert(point, to: subview), with: event) { return hit }
        }
        return self
    }

    /// Whether the point is in the bounds.
    @objc(pointInside:withEvent:) func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        bounds.contains(point)
    }

    /// A point in another view's coordinates; nil is the window's, or the topmost view's.
    @objc(convertPoint:toView:) func convert(_ point: CGPoint, to view: UIView?) -> CGPoint {
        let root = topmost
        var converted = layer.convert(point, to: root.layer)
        guard let view else { return converted }
        let other = view.topmost
        if other !== root {
            if let from = root as? UIWindow, let to = other as? UIWindow {
                converted = from.convert(converted, to: to as UIWindow?)
            } else {
                converted = converted.applying(Self.rootPlacement(root.layer)).applying(Self.rootPlacement(other.layer).inverted())
            }
        }
        return view.layer.convert(converted, from: other.layer)
    }

    /// How a view with no superview sits in the space around it: its bounds
    /// mapped to its frame by its center, anchor and transform. Views of
    /// separate trees meet in that space.
    ///
    /// QUIRK: converting between views of separate trees goes through where
    /// each tree's top view sits, as if the two shared a superview; observed
    /// on Mac Catalyst 27.0, pinned by runViewTests.
    @nonobjc static func rootPlacement(_ layer: CALayer) -> CGAffineTransform {
        let bounds = layer.bounds, anchor = layer.anchorPoint
        return CGAffineTransform(translationX: -(bounds.minX + anchor.x * bounds.width), y: -(bounds.minY + anchor.y * bounds.height))
            .concatenating(layer.affineTransform())
            .concatenating(CGAffineTransform(translationX: layer.position.x, y: layer.position.y))
    }

    /// A point from another view's coordinates.
    @objc(convertPoint:fromView:) func convert(_ point: CGPoint, from view: UIView?) -> CGPoint {
        guard let view else { return layer.convert(point, from: topmost.layer) }
        return view.convert(point, to: self)
    }

    /// A rectangle in another view's coordinates: the box around it once converted.
    @objc(convertRect:toView:) func convert(_ rect: CGRect, to view: UIView?) -> CGRect {
        let root = topmost
        var converted = layer.convert(rect, to: root.layer)
        guard let view else { return converted }
        let other = view.topmost
        if other !== root {
            if let from = root as? UIWindow, let to = other as? UIWindow {
                converted = from.convert(converted, to: to as UIWindow?)
            } else {
                converted = converted.applying(Self.rootPlacement(root.layer)).applying(Self.rootPlacement(other.layer).inverted())
            }
        }
        return view.layer.convert(converted, from: other.layer)
    }

    /// A rectangle from another view's coordinates.
    @objc(convertRect:fromView:) func convert(_ rect: CGRect, from view: UIView?) -> CGRect {
        guard let view else { return layer.convert(rect, from: topmost.layer) }
        return view.convert(rect, to: self)
    }
}

/// The members the SDK declares in its `UIViewHierarchy` category.
@objc(UIViewHierarchy) @implementation
extension UIView {
    // MARK: Hierarchy

    /// The view this one is a subview of.
    @objc var superview: UIView? { record.superview }
    /// A copy of the subviews, back to front.
    @objc var subviews: [UIView] { record.subviews }

    /// The window at the top of the superview chain; a window is its own.
    @objc var window: UIWindow? {
        var current: UIView? = self
        while let view = current {
            if let window = view as? UIWindow { return window }
            current = view.record.superview
        }
        return nil
    }

    /// Takes the view out of its superview and window; the first responder inside it resigns.
    @objc func removeFromSuperview() {
        guard let superview = record.superview else { return }
        let window = self.window
        superview.willRemoveSubview(self)
        willMove(toSuperview: nil)
        if window != nil {
            FocusMovement.leaving(self)
            resignFirstResponderWithin(self, in: window)
            moveSubtree(self, willMoveTo: nil)
        }
        superview.letGo(of: self)
        record.superview = nil
        layer.removeFromSuperlayer()
        if window != nil { moveSubtreeDidMove(self) }
        didMoveToSuperview()
    }

    /// Puts a subview at an index, clamped to the subviews there are.
    @objc(insertSubview:atIndex:) func insertSubview(_ view: UIView, at index: Int) { insert(view, at: index) }

    /// Puts a subview in front of all others.
    @objc(addSubview:) func addSubview(_ view: UIView) { insert(view, at: record.subviews.count) }

    /// Puts a subview right behind a sibling; at the back if the sibling is not a subview.
    @objc(insertSubview:belowSubview:) func insertSubview(_ view: UIView, belowSubview sibling: UIView) {
        insert(view, at: indexOfSubview(sibling) ?? 0)
    }

    /// Puts a subview right in front of a sibling; in front of all if the sibling is not a subview.
    @objc(insertSubview:aboveSubview:) func insertSubview(_ view: UIView, aboveSubview sibling: UIView) {
        insert(view, at: indexOfSubview(sibling).map { $0 + 1 } ?? record.subviews.count)
    }

    /// Moves a subview in front of the others; a view that is not a subview is left alone.
    @objc(bringSubviewToFront:) func bringSubview(toFront view: UIView) {
        guard let index = indexOfSubview(view) else { return }
        record.subviews.append(record.subviews.remove(at: index))
        placeLayer(of: view)
    }

    /// Moves a subview behind the others; a view that is not a subview is left alone.
    @objc(sendSubviewToBack:) func sendSubview(toBack view: UIView) {
        guard let index = indexOfSubview(view) else { return }
        record.subviews.insert(record.subviews.remove(at: index), at: 0)
        placeLayer(of: view)
    }

    /// Swaps two subviews; indexes out of range change nothing.
    @objc(exchangeSubviewAtIndex:withSubviewAtIndex:) func exchangeSubview(at first: Int, withSubviewAt second: Int) {
        guard record.subviews.indices.contains(first), record.subviews.indices.contains(second), first != second else { return }
        let low = record.subviews[min(first, second)], high = record.subviews[max(first, second)]
        record.subviews.swapAt(first, second)
        placeLayer(of: low)
        placeLayer(of: high)
    }

    /// Whether this view is the other one or below it.
    @objc(isDescendantOfView:) func isDescendant(of view: UIView) -> Bool {
        var current: UIView? = self
        while let candidate = current {
            if candidate === view { return true }
            current = candidate.record.superview
        }
        return false
    }

    /// Hooks for subclasses: nothing to do here.
    @objc(didAddSubview:) func didAddSubview(_ subview: UIView) {}
    @objc(willRemoveSubview:) func willRemoveSubview(_ subview: UIView) {}
    @objc(willMoveToSuperview:) func willMove(toSuperview newSuperview: UIView?) {}
    @objc func didMoveToSuperview() {}
    @objc(willMoveToWindow:) func willMove(toWindow newWindow: UIWindow?) {}
    @objc func didMoveToWindow() {}

    /// The first view with the tag, searching the view itself and then each subview in turn, with its own subviews.
    @objc(viewWithTag:) func viewWithTag(_ tag: Int) -> UIView? {
        if record.tag == tag { return self }
        for subview in record.subviews {
            if let found = subview.viewWithTag(tag) { return found }
        }
        return nil
    }

    // MARK: Layout


    /// Marks the view for layout.
    @objc func setNeedsLayout() { record.needsLayout = true }

    /// Lays out the view, if marked, then each subview in turn. A view already laying itself out is not
    /// laid out again from inside.
    @objc func layoutIfNeeded() {
        guard !record.laying else { return }
        let outermost = window != nil && !TraitEnvironments.layingOut
        if outermost { TraitEnvironments.layingOut = true; updateTraitsIfNeeded() }
        defer { if outermost { TraitEnvironments.layingOut = false } }
        updateOwnPropertiesIfNeeded()
        (record.owner as? UIViewController)?.updateUnavailableContentIfNeeded()
        if record.needsLayout {
            record.needsLayout = false
            record.laying = true
            let controller = record.owner as? UIViewController
            // QUIRK: a controller whose view is put in a window hears that it is appearing just before the view's first layout
            // there, and a navigation controller shows what its stack has become in its own; observed on Mac Catalyst 27.0,
            // pinned by runDeferredChangeTests.
            if window != nil { controller?.announceAppearance(controller?.state.animatesChange ?? false) }
            controller?.state.awaitsLayout = false
            TraitReads.run(.layout, for: self) {
                controller?.viewWillLayoutSubviews()
                (controller as? UINavigationController)?.followStack()
                layoutSubviews()
                controller?.viewDidLayoutSubviews()
            }
            controller?.placeUnavailableContent()
            record.laying = false
        }
        if record.hasCornerConfiguration { applyCornerConfiguration() }
        for held in record.heldViews { held.layoutIfNeeded() }
    }

    /// Places the subviews and guides that constraints place; a view without constraints keeps its subviews where
    /// they are.
    @objc func layoutSubviews() { ConstraintEngine.layoutSubviews(of: self) }
}

/// The members the SDK declares in its `UIViewRendering` category.
@objc(UIViewRendering) @implementation
extension UIView {
    // MARK: Appearance

    /// Whether the view and its subviews are left out. A stack view arranging the view lays out again.
    @objc(hidden) var isHidden: Bool {
        @objc(isHidden) get { layer.isHidden }
        set {
            guard layer.isHidden != newValue else { return }
            layer.isHidden = newValue
            if newValue { FocusMovement.leaving(self) }
            if let stack = superview as? UIStackView, stack.arrangedSubviews.contains(where: { $0 === self }) {
                constraintsChanged(near: stack)
            }
        }
    }

    /// The view's opacity, held as the layer's.
    @objc var alpha: CGFloat {
        get { CGFloat(layer.opacity) }
        set {
            layer.opacity = Float(newValue)
            if newValue <= 0.01 { FocusMovement.becameUnavailable(self) }
        }
    }

    /// Whether the view covers its whole rectangle.
    /// QUIRK: the layer is told as long as the view has no background of its own, whose color decides then; observed on Mac
    /// Catalyst 27.0, pinned by runOpaqueDrawingTests.
    @objc(opaque) var isOpaque: Bool {
        @objc(isOpaque) get { record.opaque }
        set {
            record.opaque = newValue
            if record.background == nil { layer.isOpaque = newValue }
        }
    }

    /// The color behind the content; the layer gets its CGColor.
    @objc var backgroundColor: UIColor? {
        get { record.background }
        set {
            // The layer first: an animation asks for the old color as the layer changes.
            showBackgroundColor(newValue)
            record.background = newValue
            // QUIRK: a view that draws itself is drawn again for a new background; observed on Mac Catalyst 27.0, pinned by
            // runBlankContentsTests.
            if drawsItself { setNeedsDisplay() }
        }
    }

    /// Whether the layer cuts its sublayers off at its bounds.
    @objc var clipsToBounds: Bool {
        get { layer.masksToBounds }
        set { layer.masksToBounds = newValue }
    }

    /// The view whose layer masks this one's. It moves in as a subview does, with the same hooks, and takes traits and
    /// layout from here, but it is not listed in `subviews`.
    ///
    /// QUIRK: a mask that is added to another view, or taken out of this one, stops masking but is still the answer
    /// here, and setting it again changes nothing until another value was set; observed on Mac Catalyst 27.0, pinned by
    /// runViewMaskTests in Tests/ViewMaskTests.swift.
    @objc(maskView) var mask: UIView? {
        get { record.mask }
        set {
            guard record.mask !== newValue else { return }
            if let old = record.mask, record.maskIsHeld { old.removeFromSuperview() }
            record.mask = newValue
            guard let newValue, !isDescendant(of: newValue) else { return }
            takeIn(newValue) {
                record.maskIsHeld = true
                layer.mask = newValue.layer
            }
        }
    }

    // MARK: Drawing

    /// Marks the whole view as needing to be drawn.
    /// QUIRK: the layer of a view that draws nothing in `drawRect:` is not marked, though its class draws or the view has
    /// `displayLayer:`; observed on Mac Catalyst 27.0, pinned by runRenderedLayerTests.
    @objc func setNeedsDisplay() {
        record.needsDisplay = true
        record.dirty = bounds
        if drawsItself { layer.setNeedsDisplay() }
    }

    /// Marks a part of the view; marked parts are joined into one rectangle.
    @objc(setNeedsDisplayInRect:) func setNeedsDisplay(_ rect: CGRect) {
        record.needsDisplay = true
        record.dirty = record.dirty.isNull ? rect : record.dirty.union(rect)
        if drawsItself { layer.setNeedsDisplay(rect) }
    }

    /// Draws nothing: a subclass overrides it.
    @objc(drawRect:) func draw(_ rect: CGRect) {}
}

extension UIView {
    /// Makes the layer, which the view is the delegate of, and puts the view at its frame.
    @nonobjc func setUp(frame: CGRect) {
        let made = (type(of: self).layerClass as? CALayer.Type)?.init() ?? CALayer()
        made.delegate = self
        made.isOpaque = true
        record.layer = made
        made.frame = frame
        // A view that draws itself waits to be drawn from the start, and is drawn again only when it is marked.
        if drawsItself { made.setNeedsDisplay() }
    }

    /// A new size marks the view for layout and resizes the subviews by their masks.
    @nonobjc func sizeChanged(from old: CGSize) {
        let new = layer.bounds.size
        guard new != old else { return }
        record.needsLayout = true
        if drawsForItsSize { markForDrawing() }
        if let view = self as? UIImageView, view.imageRecord.shown?.isResizableImage == true { view.stretch(view.imageRecord.shown) }
        guard record.autoresizesSubviews else { return }
        ViewRecord.resizing += 1
        defer { ViewRecord.resizing -= 1 }
        let scale = pixelsOfPoint, origin = layer.bounds.origin
        for subview in record.subviews where !subview.record.autoresizing.isEmpty {
            subview.autoresize(from: old, to: new, origin: origin, scale: scale)
        }
    }

    /// The pixels of a point where the view is, or on the main screen.
    @nonobjc var pixelsOfPoint: CGFloat {
        let scale = traitCollection.displayScale
        return scale > 0 ? scale : UIScreen.main.scale
    }

    /// Gives the view its place in a superview of a new size, by its mask.
    ///
    /// QUIRK: an axis with nothing but its last margin flexible stays as it is, and the other is brought to whole pixels even
    /// where the superview has the length it had. What the pixels cut off is kept for the next time, as long as the view is
    /// where it was put, and the view is given its frame once, if that changed. A transformed view is resized by its frame as
    /// any other, so one that is turned changes its shape. Observed on Mac Catalyst 27.0, pinned by runAutoresizedPixelTests
    /// and runTurnedResizeTests.
    @nonobjc private func autoresize(from old: CGSize, to new: CGSize, origin: CGPoint, scale: CGFloat) {
        let mask = record.autoresizing, shown = frame
        let exact = record.autoresized.flatMap { $0.shown == shown ? $0.exact : nil } ?? shown
        var given = shown, kept = exact
        if mask.contains(.flexibleLeftMargin) || mask.contains(.flexibleWidth) {
            let span = Autoresizing.resize(.init(start: exact.minX - origin.x, length: exact.width), from: old.width, to: new.width,
                                           leadingFlexible: mask.contains(.flexibleLeftMargin), lengthFlexible: mask.contains(.flexibleWidth),
                                           trailingFlexible: mask.contains(.flexibleRightMargin))
            let whole = span.onPixels(scale: scale)
            (kept.origin.x, kept.size.width) = (span.start + origin.x, span.length)
            (given.origin.x, given.size.width) = (whole.start + origin.x, whole.length)
        }
        if mask.contains(.flexibleTopMargin) || mask.contains(.flexibleHeight) {
            let span = Autoresizing.resize(.init(start: exact.minY - origin.y, length: exact.height), from: old.height, to: new.height,
                                           leadingFlexible: mask.contains(.flexibleTopMargin), lengthFlexible: mask.contains(.flexibleHeight),
                                           trailingFlexible: mask.contains(.flexibleBottomMargin))
            let whole = span.onPixels(scale: scale)
            (kept.origin.y, kept.size.height) = (span.start + origin.y, span.length)
            (given.origin.y, given.size.height) = (whole.start + origin.y, whole.length)
        }
        if given != shown { frame = given }
        // A view that is turned or flipped may have another frame than it was given, and what was cut off is added to that one.
        let now = frame
        record.autoresized = (now, CGRect(x: now.minX + kept.minX - given.minX, y: now.minY + kept.minY - given.minY,
                                          width: now.width + kept.width - given.width, height: now.height + kept.height - given.height))
    }

    @nonobjc func indexOfSubview(_ view: UIView) -> Int? { record.subviews.firstIndex { $0 === view } }

    /// Adds or moves a view to a place among the subviews, with the hooks in UIKit's order: the old
    /// superview's removal, the view's move to its new superview and window, then the new superview's add.
    /// A view put inside itself or below itself is ignored.
    @nonobjc func insert(_ view: UIView, at index: Int) {
        guard view !== self, !isDescendant(of: view) else { return }
        // QUIRK: the view that `mask` answers can't be added, not even once it is somewhere else and masks nothing. Observed on Mac Catalyst 27.0,
        // where nothing has moved after the exception for a view that masks this one; pinned by runViewMaskTests in Tests/ViewMaskTests.swift.
        if view === record.mask {
            NSException(name: .internalInconsistencyException,
                        reason: "\(view) is the mask of \(self): set `maskView` to nil before adding it as a subview", userInfo: nil).raise()
        }
        if view.record.superview === self, let current = indexOfSubview(view) {
            var target = index
            if current < target { target -= 1 }
            record.subviews.remove(at: current)
            record.subviews.insert(view, at: min(max(target, 0), record.subviews.count))
            placeLayer(of: view)
            return
        }
        takeIn(view) {
            record.subviews.insert(view, at: min(max(index, 0), record.subviews.count))
            placeLayer(of: view)
        }
    }

    /// Moves a view here from wherever it was, sending the hooks; `place` puts it among what this view holds.
    @nonobjc func takeIn(_ view: UIView, place: () -> Void) {
        let oldSuperview = view.record.superview
        let oldWindow = view.window, newWindow = self.window
        let tintSources = view.tintSources
        oldSuperview?.willRemoveSubview(view)
        view.willMove(toSuperview: self)
        if oldWindow !== newWindow {
            FocusMovement.leaving(view)
            resignFirstResponderWithin(view, in: oldWindow)
            moveSubtree(view, willMoveTo: newWindow)
        }
        oldSuperview?.letGo(of: view)
        view.record.superview = self
        place()
        if oldWindow !== newWindow { moveSubtreeDidMove(view) } else { view.interactionsFollowMove(toWindow: false) }
        view.tintMoved(from: tintSources)
        view.traitsMovedToWindow()
        view.didMoveToSuperview()
        didAddSubview(view)
        view.safeAreaMayHaveMoved(whole: true)
        setNeedsLayout()
    }

    /// Takes a view off the subviews, or off the layer it masks; a layer the program made the mask since stays.
    @nonobjc func letGo(of view: UIView) {
        record.subviews.removeAll { $0 === view }
        if record.maskIsHeld, record.mask === view {
            record.maskIsHeld = false
            if layer.mask === view.layer { layer.mask = nil }
        }
    }

    /// Puts a subview's layer among the layer's sublayers where the view is among the subviews:
    /// below the next subview's layer, or on top if it is the last.
    @nonobjc func placeLayer(of view: UIView) {
        guard let index = indexOfSubview(view) else { return }
        if index + 1 < record.subviews.count {
            layer.insertSublayer(view.layer, below: record.subviews[index + 1].layer)
        } else {
            layer.addSublayer(view.layer)
        }
    }

    /// The topmost view above this one: the window if there is one.
    @nonobjc var topmost: UIView {
        var view = self
        while let up = view.record.superview { view = up }
        return view
    }
}

/// Sends `willMoveToWindow:` down a subtree: each view before its subviews.
@MainActor
func moveSubtree(_ view: UIView, willMoveTo window: UIWindow?) {
    view.willMove(toWindow: window)
    for held in view.record.heldViews { moveSubtree(held, willMoveTo: window) }
}

/// Sends `didMoveToWindow` up a subtree: each view after its subviews and before its mask.
@MainActor
func moveSubtreeDidMove(_ view: UIView) {
    // Recorded appearances reach a view each time it enters a window, before it hears that it moved.
    if view.window != nil { view._compatApplyAppearance() } else { ViewAnimation.dropAnimationsOutsideWindow(view) }
    view.takeScreenScale()
    (view as? UITableView)?.takeWindowMargins()
    for subview in view.subviews { moveSubtreeDidMove(subview) }
    view.didMoveToWindow()
    view.interactionsFollowMove(toWindow: true)
    childAppearanceFollowsWindow(view)
    if view.record.maskIsHeld, let mask = view.record.mask { moveSubtreeDidMove(mask) }
}

/// Makes the window's first responder resign if it is the view or below it; a responder that
/// refuses is cleared anyway, as it is about to leave the window.
@MainActor
func resignFirstResponderWithin(_ view: UIView, in window: UIWindow?) {
    guard let window, let responder = window.windowRecord.firstResponder as? UIView, responder.isDescendant(of: view) else { return }
    _ = responder.resignFirstResponder()
    if window.windowRecord.firstResponder === responder { window.windowRecord.firstResponder = nil }
}

/// A view's mutable values, in an object of their own.
final class ViewRecord {
    weak var superview: UIView?
    var subviews: [UIView] = []
    /// The mask as last set, and whether it is still here: another view may have taken it since.
    var mask: UIView?
    var maskIsHeld = false
    /// The subviews, then the mask while it is here: every view that takes its window, traits and layout from this one.
    var heldViews: [UIView] { maskIsHeld ? subviews + [mask].compactMap { $0 } : subviews }
    /// The content sizes the view lets through.
    var sizeLimits = ContentSizeLimits()
    var layer: CALayer!
    var tag = 0
    var interactive = true
    /// What the program says of the view's rectangle; the layer's may differ.
    var opaque = true
    var background: UIColor?
    /// The color last given to the layer for it.
    var shownBackground: CGColor?
    var autoresizing: UIView.AutoresizingMask = []
    /// The frame the view had once its superview resized it by its mask, and that with what was cut off for whole pixels.
    var autoresized: (shown: CGRect, exact: CGRect)?
    var autoresizesSubviews = true
    var needsLayout = true
    /// The traits that the view's own code read when it last ran.
    var traitsRead: [TraitReads.Purpose: Set<String>] = [:]
    var laying = false
    /// Whether the view has a corner configuration, which its layout resolves.
    var hasCornerConfiguration = false
    /// The plate that shows the view larger under the pointer; while it is up, the view itself is not drawn.
    weak var raisedCopy: PointerPlate?
    /// How many views are giving their subviews new sizes and places, one inside another.
    nonisolated(unsafe) static var resizing = 0
    var needsDisplay = false
    /// The image the view's own drawing last made, while the layer or another has it, and the scale it was made at.
    weak var drawnImage: CGImage?
    var drawnScale: CGFloat = 1
    /// The scale the drawing is being made at, when that is not the layer's.
    var scaleWhileDrawn: CGFloat?
    var dirty = CGRect.null
    weak var owner: UIResponder?
    var gestures: [UIGestureRecognizer] = []
    /// The values of `UIViewAdditions.h`.
    lazy var additions = ViewAdditionsRecord()
}
