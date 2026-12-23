import Foundation
import UIKit

// A scroll view's layout guides, visible size, scrolling hand-off and edge
// effects. Expected values were recorded from the system's UIKit on Mac
// Catalyst 27.0.

func runScrollViewAdditionsTests() {
    let scroll = UIScrollView(frame: CGRect(x: 10, y: 10, width: 100, height: 200))
    let content = scroll.contentLayoutGuide
    check(content === scroll.contentLayoutGuide && content.owningView === scroll, "the content guide is one guide of the scroll view")
    check(content.identifier == "UIScrollView-contentLayoutGuide" && scroll.frameLayoutGuide.identifier == "UIScrollView-frameLayoutGuide",
          "the guides' identifiers")
    check(scroll.layoutGuides.count == 2, "both guides are among the scroll view's guides")
    scroll.contentSize = CGSize(width: 300, height: 400)
    scroll.contentOffset = CGPoint(x: 5, y: 7)
    scroll.layoutIfNeeded()
    check(scroll.contentSize == CGSize(width: 300, height: 400), "an unconstrained content guide leaves the content size alone")
    check(content.layoutFrame == .zero, "an unconstrained content guide is empty")
    check(scroll.frameLayoutGuide.layoutFrame == CGRect(x: 5, y: 7, width: 100, height: 200), "the frame guide is the bounds")
    check(scroll.visibleSize == CGSize(width: 100, height: 200), "the visible size is the bounds' size")

    // Constraints to the guides.
    let edges = UIView()
    edges.translatesAutoresizingMaskIntoConstraints = false
    scroll.addSubview(edges)
    NSLayoutConstraint.activate([
        edges.topAnchor.constraint(equalTo: content.topAnchor, constant: 5),
        edges.leadingAnchor.constraint(equalTo: content.leadingAnchor),
        edges.widthAnchor.constraint(equalToConstant: 10),
        edges.heightAnchor.constraint(equalToConstant: 10),
    ])
    scroll.layoutIfNeeded()
    check(edges.frame == CGRect(x: 0, y: 5, width: 10, height: 10), "the content guide starts at the content's origin")
    check(scroll.contentSize == CGSize(width: 300, height: 400), "constraining the content guide's edges leaves the content size alone")
    let filling = UIView()
    filling.translatesAutoresizingMaskIntoConstraints = false
    scroll.addSubview(filling)
    NSLayoutConstraint.activate([
        filling.leadingAnchor.constraint(equalTo: content.leadingAnchor),
        filling.topAnchor.constraint(equalTo: content.topAnchor),
        filling.trailingAnchor.constraint(equalTo: content.trailingAnchor),
        filling.bottomAnchor.constraint(equalTo: content.bottomAnchor),
        filling.widthAnchor.constraint(equalToConstant: 500),
        filling.heightAnchor.constraint(equalToConstant: 600),
    ])
    scroll.layoutIfNeeded()
    check(scroll.contentSize == CGSize(width: 500, height: 600), "a sized content guide sets the content size")
    check(content.layoutFrame == CGRect(x: 0, y: 0, width: 500, height: 600), "the content guide is the content")
    let pinned = UIView()
    pinned.translatesAutoresizingMaskIntoConstraints = false
    scroll.addSubview(pinned)
    NSLayoutConstraint.activate([
        pinned.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: 3),
        pinned.topAnchor.constraint(equalTo: scroll.frameLayoutGuide.topAnchor),
        pinned.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),
        pinned.heightAnchor.constraint(equalToConstant: 10),
    ])
    scroll.layoutIfNeeded()
    check(pinned.frame == CGRect(x: 8, y: 7, width: 100, height: 10), "a view on the frame guide stays where the bounds are")

    let widthOnly = UIScrollView(frame: CGRect(x: 0, y: 0, width: 100, height: 200))
    widthOnly.contentSize = CGSize(width: 300, height: 400)
    widthOnly.contentLayoutGuide.widthAnchor.constraint(equalToConstant: 50).isActive = true
    widthOnly.layoutIfNeeded()
    check(widthOnly.contentSize == CGSize(width: 50, height: 0), "a content guide sized on one axis is empty on the other")

    // Hand-off, alignment and edge effects.
    check(scroll.transfersHorizontalScrollingToParent && scroll.transfersVerticalScrollingToParent, "scrolling passes to a parent by default")
    scroll.transfersVerticalScrollingToParent = false
    check(!scroll.transfersVerticalScrollingToParent, "the hand-off is kept")
    check(scroll.contentAlignmentPoint == .zero, "the alignment point starts at zero")
    scroll.contentAlignmentPoint = CGPoint(x: 0.5, y: 1)
    check(scroll.contentAlignmentPoint == CGPoint(x: 0.5, y: 1), "the alignment point is kept")
    if #available(iOS 26.0, *) {
        let top = scroll.topEdgeEffect
        check(top === scroll.topEdgeEffect && top !== scroll.leftEdgeEffect && scroll.bottomEdgeEffect !== scroll.rightEdgeEffect,
              "each edge has its own effect")
        check(!top.isHidden && top.style === UIScrollEdgeEffect.Style.automatic, "an edge effect starts shown, in the automatic style")
        check(UIScrollEdgeEffect.Style.soft === UIScrollEdgeEffect.Style.soft && UIScrollEdgeEffect.Style.soft !== UIScrollEdgeEffect.Style.hard,
              "the styles are fixed objects")
        top.style = .hard
        top.isHidden = true
        check(scroll.topEdgeEffect.style === UIScrollEdgeEffect.Style.hard && scroll.topEdgeEffect.isHidden, "an edge effect keeps its style and hiding")
    }
}
