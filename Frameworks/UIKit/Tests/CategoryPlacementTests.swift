import Foundation
import UIKit

// The members the SDK declares in categories of UIView, UIGestureRecognizer,
// UICollectionViewLayout and UIColor are declared and implemented in those
// categories here too. Where a member is declared changes nothing a program
// can see while it runs, and these tests hold that still: every selector is
// answered by the class, with the result it had, and a subclass's overrides
// are the ones the framework and Objective-C callers reach. The same program
// passes against the system's UIKit on Mac Catalyst 27.0.

private func send(_ object: NSObject, _ name: String) {
    _ = object.perform(NSSelectorFromString(name))
}

// MARK: UIView

private final class PlacedView: UIView {
    var calls: [String] = []
    override func sizeThatFits(_ size: CGSize) -> CGSize { calls.append("sizeThatFits"); return CGSize(width: 30, height: 40) }
    override func layoutSubviews() { calls.append("layoutSubviews"); super.layoutSubviews() }
    override func draw(_ rect: CGRect) { calls.append("draw") }
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool { calls.append("pointInside"); return super.point(inside: point, with: event) }
    override func didAddSubview(_ subview: UIView) { calls.append("didAddSubview") }
    override func willRemoveSubview(_ subview: UIView) { calls.append("willRemoveSubview") }
    override func willMove(toSuperview newSuperview: UIView?) { calls.append("willMoveToSuperview") }
    override func didMoveToSuperview() { calls.append("didMoveToSuperview") }
    override var frame: CGRect { didSet { calls.append("frame") } }
    override var isHidden: Bool { didSet { calls.append("hidden") } }
    override var backgroundColor: UIColor? { didSet { calls.append("backgroundColor") } }
}

@MainActor private func testViewSelectors() {
    let geometry = ["frame", "setFrame:", "bounds", "setBounds:", "center", "setCenter:", "transform", "setTransform:",
                    "autoresizingMask", "setAutoresizingMask:", "autoresizesSubviews", "setAutoresizesSubviews:",
                    "sizeThatFits:", "sizeToFit", "hitTest:withEvent:", "pointInside:withEvent:",
                    "convertPoint:toView:", "convertPoint:fromView:", "convertRect:toView:", "convertRect:fromView:"]
    let hierarchy = ["superview", "subviews", "window", "removeFromSuperview", "insertSubview:atIndex:",
                     "exchangeSubviewAtIndex:withSubviewAtIndex:", "addSubview:", "insertSubview:belowSubview:",
                     "insertSubview:aboveSubview:", "bringSubviewToFront:", "sendSubviewToBack:", "didAddSubview:",
                     "willRemoveSubview:", "willMoveToSuperview:", "didMoveToSuperview", "willMoveToWindow:", "didMoveToWindow",
                     "isDescendantOfView:", "viewWithTag:", "setNeedsLayout", "layoutIfNeeded", "layoutSubviews"]
    let rendering = ["drawRect:", "setNeedsDisplay", "setNeedsDisplayInRect:", "clipsToBounds", "setClipsToBounds:",
                     "backgroundColor", "setBackgroundColor:", "alpha", "setAlpha:", "isOpaque", "setOpaque:", "isHidden", "setHidden:"]
    for name in geometry + hierarchy + rendering {
        check(UIView.instancesRespond(to: NSSelectorFromString(name)), "a view answers \(name)")
    }
}

@MainActor private func testViewOverrides() {
    let view = PlacedView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    view.calls = []
    view.sizeToFit()
    check(view.calls.contains("sizeThatFits"), "sizeToFit asks the subclass for its size: \(view.calls)")
    check(view.bounds.size == CGSize(width: 30, height: 40), "and takes it: \(view.bounds.size)")
    check(view.calls.contains("frame") || view.frame.size == CGSize(width: 30, height: 40), "the frame follows")

    view.calls = []
    let child = PlacedView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    child.calls = []
    view.addSubview(child)
    check(view.calls.contains("didAddSubview"), "the superview's subclass hears of the subview: \(view.calls)")
    check(child.calls.filter { $0 != "frame" } == ["willMoveToSuperview", "didMoveToSuperview"], "the subview's subclass hears of the move: \(child.calls)")
    check(view.hitTest(CGPoint(x: 5, y: 5), with: nil) === child, "hit testing finds the subview")
    check(child.calls.contains("pointInside"), "through the subclass's pointInside: \(child.calls)")
    child.calls = []
    view.calls = []
    child.removeFromSuperview()
    check(view.calls.contains("willRemoveSubview"), "the superview's subclass hears of the removal: \(view.calls)")
    check(child.calls == ["willMoveToSuperview", "didMoveToSuperview"], "and so does the subview's: \(child.calls)")

    view.calls = []
    view.setNeedsLayout()
    view.layoutIfNeeded()
    check(view.calls.contains("layoutSubviews"), "layout reaches the subclass: \(view.calls)")

    // Objective-C callers reach the overrides by selector.
    view.calls = []
    view.setValue(true, forKey: "hidden")
    view.setValue(UIColor.red, forKey: "backgroundColor")
    send(view, "layoutSubviews")
    check(view.calls == ["hidden", "backgroundColor", "layoutSubviews"], "messages by selector reach the overrides: \(view.calls)")
    check(view.isHidden && view.backgroundColor == UIColor.red, "and the values are kept")
    check((view.value(forKey: "isHidden") as? Bool) == true, "the getter named isHidden answers")
}

// MARK: UIGestureRecognizer

private final class PlacedRecognizer: UIGestureRecognizer {
    var calls: [String] = []
    override func reset() { calls.append("reset") }
    override func canPrevent(_ preventedGestureRecognizer: UIGestureRecognizer) -> Bool { calls.append("canPrevent"); return false }
    override func canBePrevented(by preventingGestureRecognizer: UIGestureRecognizer) -> Bool { calls.append("canBePrevented"); return false }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) { calls.append("touchesBegan") }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) { calls.append("touchesMoved") }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) { calls.append("touchesEnded") }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) { calls.append("touchesCancelled") }
    override func ignore(_ touch: UITouch, for event: UIEvent) { calls.append("ignore") }
}

@MainActor private func testRecognizer() {
    let names = ["reset", "canPreventGestureRecognizer:", "canBePreventedByGestureRecognizer:", "ignoreTouch:forEvent:",
                 "touchesBegan:withEvent:", "touchesMoved:withEvent:", "touchesEnded:withEvent:", "touchesCancelled:withEvent:",
                 "state", "setState:"]
    for name in names {
        check(UIGestureRecognizer.instancesRespond(to: NSSelectorFromString(name)), "a recognizer answers \(name)")
    }
    let plain = UIGestureRecognizer(target: nil, action: nil), other = UIGestureRecognizer(target: nil, action: nil)
    check(plain.canPrevent(other) && plain.canBePrevented(by: other), "a plain recognizer prevents and is prevented")
    check(plain.state == .possible, "and starts as possible")

    let placed = PlacedRecognizer(target: nil, action: nil)
    typealias Asks = @convention(c) (AnyObject, Selector, AnyObject) -> Bool
    for (name, label) in [("canPreventGestureRecognizer:", "canPrevent"), ("canBePreventedByGestureRecognizer:", "canBePrevented")] {
        let selector = NSSelectorFromString(name)
        let ask = unsafeBitCast(placed.method(for: selector), to: Asks.self)
        check(!ask(placed, selector, other), "\(name) reaches the subclass's answer")
        check(placed.calls.last == label, "which was called: \(placed.calls)")
    }
    typealias Touches = @convention(c) (AnyObject, Selector, NSSet, UIEvent) -> Void
    placed.calls = []
    let event = UIEvent()
    for name in ["touchesBegan:withEvent:", "touchesMoved:withEvent:", "touchesEnded:withEvent:", "touchesCancelled:withEvent:"] {
        let selector = NSSelectorFromString(name)
        unsafeBitCast(placed.method(for: selector), to: Touches.self)(placed, selector, NSSet(), event)
    }
    send(placed, "reset")
    check(placed.calls == ["touchesBegan", "touchesMoved", "touchesEnded", "touchesCancelled", "reset"],
          "the touch messages and reset reach the subclass: \(placed.calls)")
}

// MARK: UICollectionViewLayout

private final class PlacedAttributes: UICollectionViewLayoutAttributes {}

private final class PlacedLayout: UICollectionViewLayout {
    var calls: [String] = []
    override class var layoutAttributesClass: AnyClass { PlacedAttributes.self }
    override func prepare() { calls.append("prepare") }
    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        calls.append("elements")
        return [layoutAttributesForItem(at: IndexPath(item: 0, section: 0))!]
    }
    override func layoutAttributesForItem(at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        calls.append("item")
        let made = PlacedAttributes(forCellWith: indexPath)
        made.frame = CGRect(x: 0, y: 0, width: 20, height: 20)
        return made
    }
    override func layoutAttributesForSupplementaryView(ofKind elementKind: String, at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        calls.append("supplementary"); return nil
    }
    override func layoutAttributesForDecorationView(ofKind elementKind: String, at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        calls.append("decoration"); return nil
    }
    override func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool { calls.append("boundsChange"); return true }
    override func targetContentOffset(forProposedContentOffset proposedContentOffset: CGPoint, withScrollingVelocity velocity: CGPoint) -> CGPoint {
        calls.append("targetWithVelocity"); return CGPoint(x: 1, y: 2)
    }
    override func targetContentOffset(forProposedContentOffset proposedContentOffset: CGPoint) -> CGPoint {
        calls.append("target"); return CGPoint(x: 3, y: 4)
    }
    override var collectionViewContentSize: CGSize { CGSize(width: 200, height: 300) }
}

@MainActor private func testLayout() {
    let names = ["prepareLayout", "layoutAttributesForElementsInRect:", "layoutAttributesForItemAtIndexPath:",
                 "layoutAttributesForSupplementaryViewOfKind:atIndexPath:", "layoutAttributesForDecorationViewOfKind:atIndexPath:",
                 "shouldInvalidateLayoutForBoundsChange:", "targetContentOffsetForProposedContentOffset:withScrollingVelocity:",
                 "targetContentOffsetForProposedContentOffset:", "collectionViewContentSize",
                 "shouldInvalidateLayoutForPreferredLayoutAttributes:withOriginalAttributes:", "invalidationContextForBoundsChange:",
                 "invalidateLayoutWithContext:", "targetIndexPathForInteractivelyMovingItem:withPosition:",
                 "invalidationContextForPreferredLayoutAttributes:withOriginalAttributes:",
                 "layoutAttributesForInteractivelyMovingItemAtIndexPath:withTargetPosition:",
                 "invalidationContextForInteractivelyMovingItems:withTargetPosition:previousIndexPaths:previousPosition:",
                 "invalidationContextForEndingInteractiveMovementOfItemsToFinalIndexPaths:previousIndexPaths:movementCancelled:",
                 "registerNib:forDecorationViewOfKind:", "developmentLayoutDirection", "flipsHorizontallyInOppositeLayoutDirection"]
    for name in names {
        check(UICollectionViewLayout.instancesRespond(to: NSSelectorFromString(name)), "a layout answers \(name)")
    }
    for name in ["layoutAttributesClass", "invalidationContextClass"] {
        check(UICollectionViewLayout.responds(to: NSSelectorFromString(name)), "the layout class answers \(name)")
    }

    let plain = UICollectionViewLayout()
    let path = IndexPath(item: 0, section: 0)
    check(UICollectionViewLayout.layoutAttributesClass == UICollectionViewLayoutAttributes.self, "a plain layout makes plain attributes")
    check(plain.layoutAttributesForElements(in: .infinite) == nil && plain.layoutAttributesForItem(at: path) == nil, "and has none to give")
    check(plain.layoutAttributesForSupplementaryView(ofKind: "k", at: path) == nil && plain.layoutAttributesForDecorationView(ofKind: "k", at: path) == nil,
          "for other views either")
    check(!plain.shouldInvalidateLayout(forBoundsChange: CGRect(x: 0, y: 0, width: 5, height: 5)), "a new bounds keeps it")
    let proposed = CGPoint(x: 7, y: 9)
    check(plain.targetContentOffset(forProposedContentOffset: proposed) == proposed
          && plain.targetContentOffset(forProposedContentOffset: proposed, withScrollingVelocity: .zero) == proposed, "it keeps a proposed offset")
    check(plain.collectionViewContentSize == .zero, "and its content has no size")

    let layout = PlacedLayout()
    let asClass: AnyClass = PlacedLayout.self
    check((asClass as? UICollectionViewLayout.Type)?.layoutAttributesClass == PlacedAttributes.self, "a subclass names its attributes class")
    send(layout, "prepareLayout")
    check(layout.calls == ["prepare"], "prepareLayout reaches the subclass: \(layout.calls)")
    check((layout.value(forKey: "collectionViewContentSize") as? CGSize) == CGSize(width: 200, height: 300), "and so does the content size")
    let base: UICollectionViewLayout = layout
    layout.calls = []
    check(base.layoutAttributesForElements(in: .infinite)?.first is PlacedAttributes, "the subclass's attributes come back")
    _ = base.layoutAttributesForSupplementaryView(ofKind: "k", at: path)
    _ = base.layoutAttributesForDecorationView(ofKind: "k", at: path)
    check(base.shouldInvalidateLayout(forBoundsChange: .zero), "the subclass decides about a new bounds")
    check(base.targetContentOffset(forProposedContentOffset: proposed, withScrollingVelocity: .zero) == CGPoint(x: 1, y: 2), "and where scrolling stops")
    check(base.targetContentOffset(forProposedContentOffset: proposed) == CGPoint(x: 3, y: 4), "and the offset to keep")
    check(layout.calls == ["elements", "item", "supplementary", "decoration", "boundsChange", "targetWithVelocity", "target"],
          "each hook was the subclass's: \(layout.calls)")

}

// MARK: UIColor

private func testTextColors() {
    for name in ["lightTextColor", "darkTextColor"] {
        check(UIColor.responds(to: NSSelectorFromString(name)), "the color class answers \(name)")
        let found = UIColor.perform(NSSelectorFromString(name))?.takeUnretainedValue() as? UIColor
        check(found != nil, "\(name) is a color")
    }
    var red: CGFloat = -1, green: CGFloat = -1, blue: CGFloat = -1, alpha: CGFloat = -1
    check(UIColor.darkText.getRed(&red, green: &green, blue: &blue, alpha: &alpha) && red == 0 && green == 0 && blue == 0 && alpha == 1,
          "dark text is black: \(red) \(green) \(blue) \(alpha)")
    check(UIColor.lightText.getRed(&red, green: &green, blue: &blue, alpha: &alpha) && red == 1 && green == 1 && blue == 1 && abs(alpha - 0.6) < 0.001,
          "light text is white at 0.6: \(red) \(green) \(blue) \(alpha)")
    check(UIColor.lightText == (UIColor.perform(NSSelectorFromString("lightTextColor"))?.takeUnretainedValue() as? UIColor),
          "the selector and the Swift name give the same color")
}

@MainActor func runCategoryPlacementTests() {
    testViewSelectors()
    testViewOverrides()
    testRecognizer()
    testLayout()
    testTextColors()
}
