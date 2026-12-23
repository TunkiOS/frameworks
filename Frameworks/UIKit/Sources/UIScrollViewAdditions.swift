import Foundation
import CoreGraphics

@objc(UIScrollViewLayoutAdditions) @implementation
extension UIScrollView {
    /// The content guide, made on first use and kept among the view's guides.
    @objc var contentLayoutGuide: UILayoutGuide {
        let record = scroll.additions
        if let guide = record.contentGuide { return guide }
        let guide = ownGuide(.content, "UIScrollView-contentLayoutGuide")
        record.contentGuide = guide
        return guide
    }

    /// The frame guide, made on first use; it is the scroll view's bounds.
    @objc var frameLayoutGuide: UILayoutGuide {
        let record = scroll.additions
        if let guide = record.frameGuide { return guide }
        let guide = ownGuide(.bounds, "UIScrollView-frameLayoutGuide")
        guide._compatSetLayoutFrame(bounds)
        record.frameGuide = guide
        return guide
    }

    /// The bounds' size; insets do not shrink it.
    @objc var visibleSize: CGSize { bounds.size }

    /// Kept for the content's placement; it moves nothing here.
    @objc var contentAlignmentPoint: CGPoint {
        get { scroll.additions.alignment }
        set { scroll.additions.alignment = newValue }
    }

    /// Kept; nested scroll views do not hand scrolling on here.
    @objc var transfersHorizontalScrollingToParent: Bool {
        get { scroll.additions.transfersHorizontally }
        set { scroll.additions.transfersHorizontally = newValue }
    }

    /// Kept; nested scroll views do not hand scrolling on here.
    @objc var transfersVerticalScrollingToParent: Bool {
        get { scroll.additions.transfersVertically }
        set { scroll.additions.transfersVertically = newValue }
    }

    /// The top edge's effect, one object for the life of the view.
    @available(iOS 26.0, *)
    @objc var topEdgeEffect: UIScrollEdgeEffect { scroll.additions.edges.top }
    /// The left edge's effect.
    @available(iOS 26.0, *)
    @objc var leftEdgeEffect: UIScrollEdgeEffect { scroll.additions.edges.left }
    /// The bottom edge's effect.
    @available(iOS 26.0, *)
    @objc var bottomEdgeEffect: UIScrollEdgeEffect { scroll.additions.edges.bottom }
    /// The right edge's effect.
    @available(iOS 26.0, *)
    @objc var rightEdgeEffect: UIScrollEdgeEffect { scroll.additions.edges.right }

    /// A disabled recognizer that no press reaches, made on first use: the property promises an object.
    @objc var directionalPressGestureRecognizer: UIGestureRecognizer {
        let record = scroll.additions
        if let recognizer = record.pressRecognizer { return recognizer }
        let recognizer = UIGestureRecognizer()
        recognizer.isEnabled = false
        record.pressRecognizer = recognizer
        return recognizer
    }
}

extension UIScrollView {
    /// Adds a guide the scroll view places by its role.
    @nonobjc private func ownGuide(_ role: LayoutGuideRole, _ identifier: String) -> UILayoutGuide {
        let guide = UILayoutGuide()
        guide.identifier = identifier
        guide.role = role
        addLayoutGuide(guide)
        return guide
    }
}

/// What the scroll view additions keep.
final class ScrollAdditionsRecord {
    var contentGuide: UILayoutGuide?
    var frameGuide: UILayoutGuide?
    var alignment = CGPoint.zero
    var transfersHorizontally = true
    var transfersVertically = true
    var pressRecognizer: UIGestureRecognizer?
    private var edgeStorage: AnyObject?

    @available(iOS 26.0, *)
    var edges: ScrollEdges {
        if let made = edgeStorage as? ScrollEdges { return made }
        let made = ScrollEdges()
        edgeStorage = made
        return made
    }
}

/// The four edge effects of a scroll view.
@available(iOS 26.0, *)
final class ScrollEdges {
    let top = UIScrollEdgeEffect._compatMake()
    let left = UIScrollEdgeEffect._compatMake()
    let bottom = UIScrollEdgeEffect._compatMake()
    let right = UIScrollEdgeEffect._compatMake()
}
