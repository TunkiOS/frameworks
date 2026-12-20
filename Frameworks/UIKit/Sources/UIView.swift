import UIKitPrivate
import Foundation
import CoreGraphics
import QuartzCore

@objc @implementation
extension UIView {
    @nonobjc final let record = ViewRecord()

    /// Makes a view with an empty frame.
    @objc override init() {
        super.init()
        setUp(frame: .zero)
    }

    /// Makes a view at a frame, with a layer of the class's `layerClass`.
    @objc(initWithFrame:) init(frame: CGRect) {
        super.init()
        setUp(frame: frame)
    }

    /// The layer class; a plain layer unless a subclass says otherwise.
    @objc class var layerClass: AnyClass { CALayer.self }
    /// The view's layer.
    @objc var layer: CALayer { record.layer }

    /// A view's layer answers to no implicit animation: changes are immediate until animation blocks exist.
    @objc(actionForLayer:forKey:) func action(for layer: CALayer, forKey event: String) -> CAAction? { NSNull() }

    // MARK: Geometry

    /// The view's rectangle in its superview's coordinates, as the layer holds it.
    @objc var frame: CGRect {
        get { layer.frame }
        set {
            let old = layer.bounds.size
            layer.frame = newValue
            sizeChanged(from: old)
        }
    }

    /// The view's own rectangle; a new size lays the view out again and resizes subviews.
    @objc var bounds: CGRect {
        get { layer.bounds }
        set {
            let old = layer.bounds.size
            layer.bounds = newValue
            sizeChanged(from: old)
        }
    }

    /// The layer's position.
    @objc var center: CGPoint {
        get { layer.position }
        set { layer.position = newValue }
    }

    /// The layer's affine transform.
    @objc var transform: CGAffineTransform {
        get { layer.affineTransform() }
        set { layer.setAffineTransform(newValue) }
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

    // MARK: Appearance

    /// The getter of `hidden`, under the name the header gives it.
    @objc(isHidden) final func hiddenGetter() -> Bool { layer.isHidden }
    /// Whether the view and its subviews are left out.
    @objc(hidden) var isHidden: Bool {
        get { layer.isHidden }
        set { layer.isHidden = newValue }
    }

    /// The view's opacity, held as the layer's.
    @objc var alpha: CGFloat {
        get { CGFloat(layer.opacity) }
        set { layer.opacity = Float(newValue) }
    }

    /// The getter of `opaque`, under the name the header gives it.
    @objc(isOpaque) final func opaqueGetter() -> Bool { layer.isOpaque }
    /// Whether the view covers its whole rectangle.
    @objc(opaque) var isOpaque: Bool {
        get { layer.isOpaque }
        set { layer.isOpaque = newValue }
    }

    /// The color behind the content; the layer gets its CGColor.
    @objc var backgroundColor: UIColor? {
        get { record.background }
        set {
            record.background = newValue
            layer.backgroundColor = newValue?.cgColor
        }
    }

    /// Whether the layer cuts its sublayers off at its bounds.
    @objc var clipsToBounds: Bool {
        get { layer.masksToBounds }
        set { layer.masksToBounds = newValue }
    }

    /// The getter of `userInteractionEnabled`, under the name the header gives it.
    @objc(isUserInteractionEnabled) final func interactionGetter() -> Bool { record.interactive }
    /// Whether hit testing can find the view; true by default.
    @objc(userInteractionEnabled) var isUserInteractionEnabled: Bool {
        get { record.interactive }
        set { record.interactive = newValue }
    }

    /// The tag; zero by default.
    @objc var tag: Int {
        get { record.tag }
        set { record.tag = newValue }
    }

    /// The first view with the tag, searching the view itself and then each subview in turn, with its own subviews.
    @objc(viewWithTag:) func viewWithTag(_ tag: Int) -> UIView? {
        if record.tag == tag { return self }
        for subview in record.subviews {
            if let found = subview.viewWithTag(tag) { return found }
        }
        return nil
    }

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
            resignFirstResponderWithin(self, in: window)
            moveSubtree(self, willMoveTo: nil)
        }
        superview.record.subviews.removeAll { $0 === self }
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

    // MARK: Hit testing and coordinates

    /// The deepest view at the point, front to back, among those that are visible, take touches and are
    /// not nearly transparent (below 0.01). A point outside the view finds nothing, whatever lies outside
    /// its bounds.
    @objc(hitTest:withEvent:) func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard !isHidden, isUserInteractionEnabled, layer.opacity >= 0.01, self.point(inside: point, with: event) else { return nil }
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
        if other !== root, let from = root as? UIWindow, let to = other as? UIWindow {
            converted = from.convert(converted, to: to)
        }
        return view.layer.convert(converted, from: other.layer)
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
        if other !== root, let from = root as? UIWindow, let to = other as? UIWindow {
            converted = from.convert(converted, to: to)
        }
        return view.layer.convert(converted, from: other.layer)
    }

    /// A rectangle from another view's coordinates.
    @objc(convertRect:fromView:) func convert(_ rect: CGRect, from view: UIView?) -> CGRect {
        guard let view else { return layer.convert(rect, from: topmost.layer) }
        return view.convert(rect, to: self)
    }

    // MARK: Gesture recognizers

    /// The recognizers attached to the view, in the order they were added. Setting the list attaches
    /// each one and detaches those left out.
    @objc var gestureRecognizers: [UIGestureRecognizer]? {
        get { record.gestures.isEmpty ? nil : record.gestures }
        set {
            for old in record.gestures where !(newValue ?? []).contains(where: { $0 === old }) { removeGestureRecognizer(old) }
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

    // MARK: Layout and display

    /// Marks the view for layout.
    @objc func setNeedsLayout() { record.needsLayout = true }

    /// Lays out the view, if marked, then each subview in turn. A view already laying itself out is not
    /// laid out again from inside.
    @objc func layoutIfNeeded() {
        guard !record.laying else { return }
        if record.needsLayout {
            record.needsLayout = false
            record.laying = true
            let controller = record.owner as? UIViewController
            controller?.viewWillLayoutSubviews()
            layoutSubviews()
            controller?.viewDidLayoutSubviews()
            record.laying = false
        }
        for subview in record.subviews { subview.layoutIfNeeded() }
    }

    /// A plain view has no layout of its own.
    @objc func layoutSubviews() {}

    /// Marks the whole view as needing to be drawn.
    @objc func setNeedsDisplay() {
        record.needsDisplay = true
        record.dirty = bounds
        layer.setNeedsDisplay()
    }

    /// Marks a part of the view; marked parts are joined into one rectangle.
    @objc(setNeedsDisplayInRect:) func setNeedsDisplay(_ rect: CGRect) {
        record.needsDisplay = true
        record.dirty = record.dirty.isNull ? rect : record.dirty.union(rect)
        layer.setNeedsDisplay(rect)
    }

    /// Draws nothing: a subclass overrides it.
    @objc(drawRect:) func draw(_ rect: CGRect) {}

    /// Whether the view awaits layout.
    @objc var _compatNeedsLayout: Bool { record.needsLayout }
    /// Whether the view awaits drawing.
    @objc var _compatNeedsDisplay: Bool { record.needsDisplay }
    /// The marked part, null when none.
    @objc var _compatDirtyRect: CGRect { record.dirty }

    /// Calls `drawRect:` with the marked part, if there is one, and clears the mark.
    @objc func _compatDisplayIfNeeded() {
        guard record.needsDisplay else { return }
        let rect = record.dirty
        record.needsDisplay = false
        record.dirty = .null
        if !rect.isNull, !rect.isEmpty { draw(rect) }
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

extension UIView {
    /// Makes the layer, which the view is the delegate of, and puts the view at its frame.
    @nonobjc func setUp(frame: CGRect) {
        let made = (type(of: self).layerClass as? CALayer.Type)?.init() ?? CALayer()
        made.delegate = self
        made.isOpaque = true
        made.contentsScale = UIScreen.main.scale
        record.layer = made
        made.frame = frame
    }

    /// A new size marks the view for layout and resizes the subviews by their masks.
    @nonobjc func sizeChanged(from old: CGSize) {
        let new = layer.bounds.size
        guard new != old else { return }
        record.needsLayout = true
        guard record.autoresizesSubviews else { return }
        let delta = CGSize(width: new.width - old.width, height: new.height - old.height)
        for subview in record.subviews where !subview.record.autoresizing.isEmpty {
            let mask = subview.record.autoresizing
            // The view's own rectangle, before its transform: its center and its bounds' size.
            let size = subview.layer.bounds.size
            let center = subview.layer.position
            let x = center.x - size.width / 2 - layer.bounds.origin.x
            let y = center.y - size.height / 2 - layer.bounds.origin.y
            let horizontal = Autoresizing.resize(
                leading: x, length: size.width, trailing: old.width - (x + size.width), by: delta.width,
                leadingFlexible: mask.contains(.flexibleLeftMargin), lengthFlexible: mask.contains(.flexibleWidth),
                trailingFlexible: mask.contains(.flexibleRightMargin))
            let vertical = Autoresizing.resize(
                leading: y, length: size.height, trailing: old.height - (y + size.height), by: delta.height,
                leadingFlexible: mask.contains(.flexibleTopMargin), lengthFlexible: mask.contains(.flexibleHeight),
                trailingFlexible: mask.contains(.flexibleBottomMargin))
            var resized = subview.bounds
            resized.size = CGSize(width: horizontal.length, height: vertical.length)
            subview.bounds = resized
            subview.center = CGPoint(x: horizontal.start + layer.bounds.origin.x + horizontal.length / 2,
                                     y: vertical.start + layer.bounds.origin.y + vertical.length / 2)
        }
    }

    @nonobjc func indexOfSubview(_ view: UIView) -> Int? { record.subviews.firstIndex { $0 === view } }

    /// Adds or moves a view to a place among the subviews, with the hooks in UIKit's order: the old
    /// superview's removal, the view's move to its new superview and window, then the new superview's add.
    /// A view put inside itself or below itself is ignored.
    @nonobjc func insert(_ view: UIView, at index: Int) {
        guard view !== self, !isDescendant(of: view) else { return }
        if view.record.superview === self {
            guard let current = indexOfSubview(view) else { return }
            var target = index
            if current < target { target -= 1 }
            record.subviews.remove(at: current)
            record.subviews.insert(view, at: min(max(target, 0), record.subviews.count))
            placeLayer(of: view)
            return
        }
        let oldSuperview = view.record.superview
        let oldWindow = view.window, newWindow = self.window
        oldSuperview?.willRemoveSubview(view)
        view.willMove(toSuperview: self)
        if oldWindow !== newWindow {
            resignFirstResponderWithin(view, in: oldWindow)
            moveSubtree(view, willMoveTo: newWindow)
        }
        oldSuperview?.record.subviews.removeAll { $0 === view }
        view.record.superview = self
        record.subviews.insert(view, at: min(max(index, 0), record.subviews.count))
        placeLayer(of: view)
        if oldWindow !== newWindow { moveSubtreeDidMove(view) }
        view.didMoveToSuperview()
        didAddSubview(view)
        setNeedsLayout()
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
    for subview in view.subviews { moveSubtree(subview, willMoveTo: window) }
}

/// Sends `didMoveToWindow` up a subtree: each view after its subviews.
@MainActor
func moveSubtreeDidMove(_ view: UIView) {
    for subview in view.subviews { moveSubtreeDidMove(subview) }
    view.didMoveToWindow()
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
    var layer: CALayer!
    var tag = 0
    var interactive = true
    var background: UIColor?
    var autoresizing: UIView.AutoresizingMask = []
    var autoresizesSubviews = true
    var needsLayout = true
    var laying = false
    var needsDisplay = false
    var dirty = CGRect.null
    weak var owner: UIResponder?
    var gestures: [UIGestureRecognizer] = []
}
