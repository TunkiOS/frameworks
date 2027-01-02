import Foundation
import CoreGraphics
import QuartzCore
import UIKitPrivate

// The members of `UIViewAdditions.h`: layout direction, the geometry kept in
// the layer, the coordinate space a view is, ending editing, partial
// snapshots, property updates and the restoration identifier.

/// The values of a view that its layer does not hold.
final class ViewAdditionsRecord {
    var semantic = UISemanticContentAttribute.unspecified
    var clearsContext = true
    var restorationIdentifier: String?
    /// Whether `updateProperties` is due; a new view's is.
    var needsPropertyUpdate = true
    var updatingProperties = false
    /// The guides made for layout regions, by region.
    var regionGuides: [NSObject: UILayoutGuide] = [:]
}

@objc(UIViewLayoutDirection) @implementation
extension UIView {
    /// What the content means for its direction.
    @objc var semanticContentAttribute: UISemanticContentAttribute {
        get { record.additions.semantic }
        set {
            guard record.additions.semantic != newValue else {
                if let content = contentOfElement { takeDirection(content) }
                return
            }
            let before = effectiveUserInterfaceLayoutDirection
            record.additions.semantic = newValue
            passDirectionOn()
            if effectiveUserInterfaceLayoutDirection != before { layoutDirectionChanged() }
        }
    }

    /// The direction an attribute gives in a left-to-right interface.
    @objc(userInterfaceLayoutDirectionForSemanticContentAttribute:)
    class func userInterfaceLayoutDirection(for attribute: UISemanticContentAttribute) -> UIUserInterfaceLayoutDirection {
        userInterfaceLayoutDirection(for: attribute, relativeTo: .leftToRight)
    }

    /// QUIRK: any direction other than left to right counts as right to left
    /// for unspecified content, and an attribute out of range runs left to
    /// right; observed by calling the method with raw values on Mac Catalyst
    /// 27.0, pinned by runViewAdditionsTests in Tests/ViewAdditionsTests.swift.
    @objc(userInterfaceLayoutDirectionForSemanticContentAttribute:relativeToLayoutDirection:)
    class func userInterfaceLayoutDirection(for semanticContentAttribute: UISemanticContentAttribute,
                                            relativeTo layoutDirection: UIUserInterfaceLayoutDirection) -> UIUserInterfaceLayoutDirection {
        switch semanticContentAttribute {
        case .unspecified: return layoutDirection == .leftToRight ? .leftToRight : .rightToLeft
        case .forceRightToLeft: return .rightToLeft
        default: return .leftToRight
        }
    }

    /// The attribute relative to the traits' layout direction; an unset trait counts as left to right.
    @objc var effectiveUserInterfaceLayoutDirection: UIUserInterfaceLayoutDirection {
        let traits = responds(to: NSSelectorFromString("traitCollection")) ? value(forKey: "traitCollection") as? UITraitCollection : nil
        let direction: UIUserInterfaceLayoutDirection = traits?.layoutDirection == .rightToLeft ? .rightToLeft : .leftToRight
        return UIView.userInterfaceLayoutDirection(for: semanticContentAttribute, relativeTo: direction)
    }
}

@objc(UIViewGeometryAdditions) @implementation
extension UIView {
    /// The layer's anchor point; changing it keeps the center and moves the frame.
    @objc var anchorPoint: CGPoint {
        get { layer.anchorPoint }
        set { layer.anchorPoint = newValue }
    }

    /// The layer's contents scale: 1 at first, and the screen's for a view that draws itself once it is in a window.
    ///
    /// QUIRK: 0 asks for the scale the view would have of itself, the screen's in a window for a view that draws itself
    /// and 1 for any other; observed on Mac Catalyst 27.0, pinned by runContentScaleTests.
    /// A view that draws itself is drawn again at a new scale.
    @objc var contentScaleFactor: CGFloat {
        get { layer.contentsScale }
        set {
            let before = layer.contentsScale
            layer.contentsScale = newValue != 0 ? newValue : window != nil && drawsItself ? UIScreen.main.scale : 1
            if layer.contentsScale != before, drawsItself { setNeedsDisplay() }
        }
    }

    /// Whether drawing starts from a cleared context.
    @objc var clearsContextBeforeDrawing: Bool {
        get { record.additions.clearsContext }
        set { record.additions.clearsContext = newValue }
    }

    /// The bounds, converted to the other view.
    @objc(frameInView:) func frame(in referenceView: UIView) -> CGRect {
        convert(bounds, to: referenceView)
    }

    /// A recognizer may begin.
    @objc(gestureRecognizerShouldBegin:) func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool { true }

    /// Resigns the first responder at or below the view; true when none is left there.
    @objc(endEditing:) func endEditing(_ force: Bool) -> Bool {
        guard let responder = firstResponderInTree() else { return true }
        if force || responder.canResignFirstResponder { _ = responder.resignFirstResponder() }
        return !responder.isFirstResponder
    }
}

extension UIView {
    /// The view, or the first view below it, that is the first responder.
    @nonobjc func firstResponderInTree() -> UIView? {
        if isFirstResponder { return self }
        for subview in subviews {
            if let found = subview.firstResponderInTree() { return found }
        }
        return nil
    }

    /// Runs `updateProperties` on this view alone, if it is due; the layout pass calls it on each view it visits.
    @nonobjc func updateOwnPropertiesIfNeeded() {
        let additions = record.additions
        guard additions.needsPropertyUpdate, !additions.updatingProperties else { return }
        additions.needsPropertyUpdate = false
        additions.updatingProperties = true
        if #available(iOS 26.0, *) { TraitReads.run(.properties, for: self) { updateProperties() } }
        additions.updatingProperties = false
    }
}

@objc(UIViewPropertyUpdates) @implementation
extension UIView {
    /// Marks the view's properties as due.
    @available(iOS 26.0, *)
    @objc func setNeedsUpdateProperties() { record.additions.needsPropertyUpdate = true }

    /// Nothing to update in a plain view.
    @available(iOS 26.0, *)
    @objc func updateProperties() {}

    /// Updates the view, then the views below it, where due.
    @available(iOS 26.0, *)
    @objc func updatePropertiesIfNeeded() {
        updateOwnPropertiesIfNeeded()
        for subview in subviews { subview.updatePropertiesIfNeeded() }
    }
}

@objc(UIStateRestoration) @implementation
extension UIView {
    /// The restoration name.
    @objc var restorationIdentifier: String? {
        get { record.additions.restorationIdentifier }
        set { record.additions.restorationIdentifier = newValue }
    }

    /// A plain view has no state of its own to restore.
    @objc(encodeRestorableStateWithCoder:) func encodeRestorableState(with coder: NSCoder) {}
    /// A plain view has no state of its own to restore.
    @objc(decodeRestorableStateWithCoder:) func decodeRestorableState(with coder: NSCoder) {}
}
