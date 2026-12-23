import Foundation
import UIKit

// The view's layout direction, geometry kept in the layer, coordinate space,
// ending editing, property updates and restoration identifier. Expected values
// were recorded from the system's UIKit on Mac Catalyst 27.0.

private nonisolated(unsafe) var updates: [Int] = []

private final class UpdatingView: UIView {
    @available(iOS 26.0, *)
    override func updateProperties() {
        super.updateProperties()
        updates.append(tag)
    }
}

func runViewAdditionsTests() {
    // A snapshot starts at the origin, wherever the view is.
    let placed = UIView(frame: CGRect(x: 30, y: 40, width: 20, height: 10))
    placed.backgroundColor = .red
    check(placed.snapshotView(afterScreenUpdates: true)?.frame == CGRect(x: 0, y: 0, width: 20, height: 10), "a snapshot's frame is at the origin")

    // Layout direction.
    let attributes: [UISemanticContentAttribute] = [.unspecified, .playback, .spatial, .forceLeftToRight, .forceRightToLeft]
    let alone = attributes.map { UIView.userInterfaceLayoutDirection(for: $0).rawValue }
    check(alone == [0, 0, 0, 0, 1], "each attribute's direction in a left-to-right interface")
    let inRTL = attributes.map { UIView.userInterfaceLayoutDirection(for: $0, relativeTo: .rightToLeft).rawValue }
    check(inRTL == [1, 0, 0, 0, 1], "only unspecified content follows a right-to-left interface")
    check(UIView.userInterfaceLayoutDirection(for: UISemanticContentAttribute(rawValue: 9)!).rawValue == 0, "an attribute out of range runs left to right")
    check(UIView.userInterfaceLayoutDirection(for: .unspecified, relativeTo: UIUserInterfaceLayoutDirection(rawValue: 7)!).rawValue == 1,
          "unspecified content counts any direction but left to right as right to left")
    let rtl = UIView()
    check(rtl.semanticContentAttribute == .unspecified && rtl.effectiveUserInterfaceLayoutDirection == .leftToRight, "a new view runs left to right")
    rtl.semanticContentAttribute = .forceRightToLeft
    let inside = UIView()
    rtl.addSubview(inside)
    check(rtl.effectiveUserInterfaceLayoutDirection == .rightToLeft, "a forced attribute sets the view's direction")
    check(inside.effectiveUserInterfaceLayoutDirection == .leftToRight, "a subview does not take its superview's attribute")

    // Geometry kept in the layer.
    let view = UIView(frame: CGRect(x: 10, y: 20, width: 100, height: 50))
    check(view.anchorPoint == CGPoint(x: 0.5, y: 0.5) && view.clearsContextBeforeDrawing, "a view's anchor point and clearing")
    check((view.value(forKey: "contentStretch") as? NSValue)?.cgRectValue == CGRect(x: 0, y: 0, width: 1, height: 1), "the content stretch is the unit rectangle")
    view.anchorPoint = .zero
    check(view.center == CGPoint(x: 60, y: 45) && view.frame == CGRect(x: 60, y: 45, width: 100, height: 50) && view.layer.anchorPoint == .zero,
          "a new anchor point keeps the center and moves the frame")
    view.layer.anchorPoint = CGPoint(x: 1, y: 1)
    check(view.anchorPoint == CGPoint(x: 1, y: 1), "the anchor point is the layer's")
    view.contentScaleFactor = 3
    check(view.layer.contentsScale == 3, "the content scale is the layer's contents scale")
    view.layer.contentsScale = 2
    check(view.contentScaleFactor == 2, "the layer's contents scale is the content scale")
    check(view.coordinateSpace === view, "a view is its own coordinate space")

    // Frames in other views.
    let parent = UIView(frame: CGRect(x: 5, y: 5, width: 200, height: 200))
    let child = UIView(frame: CGRect(x: 10, y: 20, width: 100, height: 50))
    parent.addSubview(child)
    check(child.frame(in: parent) == CGRect(x: 10, y: 20, width: 100, height: 50), "a view's frame in its superview")
    check(child.frame(in: child) == CGRect(x: 0, y: 0, width: 100, height: 50), "a view's frame in itself is its bounds")
    check(parent.frame(in: child) == CGRect(x: -10, y: -20, width: 200, height: 200), "a superview's frame in a subview")
    check(child.gestureRecognizerShouldBegin(UITapGestureRecognizer()), "a view lets recognizers begin")
    check(child.endEditing(false) && child.endEditing(true), "ending editing with no first responder succeeds")
    check(child.restorationIdentifier == nil, "no restoration identifier by default")
    child.restorationIdentifier = "child"
    check(child.restorationIdentifier == "child", "the restoration identifier is kept")

    // Property updates, which the SDK has from iOS 26.
    if #available(iOS 26.0, *) {
        let top = UpdatingView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
        top.tag = 1
        let below = UpdatingView()
        below.tag = 2
        top.addSubview(below)
        updates = []
        top.updatePropertiesIfNeeded()
        check(updates == [1, 2], "a new view and the views below it update their properties")
        updates = []
        top.updatePropertiesIfNeeded()
        check(updates.isEmpty, "properties update only when marked")
        top.setNeedsUpdateProperties()
        top.layoutIfNeeded()
        check(updates == [1], "layout updates marked properties first")
        updates = []
        below.setNeedsUpdateProperties()
        top.updatePropertiesIfNeeded()
        check(updates == [2], "updating a view updates marked views below it")
    }
}
