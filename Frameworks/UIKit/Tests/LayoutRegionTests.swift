import Foundation
import UIKit

// A view's layout regions: their insets, their guides and how regions
// compare. Expected values were recorded from the system's UIKit on Mac
// Catalyst 27.0, where no window has corner insets, so corner adaptation
// leaves every region as the area it names.

func runLayoutRegionTests() {
    guard #available(iOS 26.0, *) else { return }
    check(UIView.LayoutRegion.safeArea() == .safeArea() && UIView.LayoutRegion.margins(cornerAdaptation: .vertical) == .margins(cornerAdaptation: .vertical),
          "regions that ask for the same thing are equal")
    check(UIView.LayoutRegion.safeArea() != .safeArea(cornerAdaptation: .horizontal) && UIView.LayoutRegion.safeArea() != .margins(),
          "regions differ by area and by adaptation")

    let parent = UIView(frame: CGRect(x: 0, y: 0, width: 400, height: 300))
    let view = UIView(frame: CGRect(x: 10, y: 10, width: 300, height: 200))
    parent.addSubview(view)
    view.layoutMargins = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    let margins = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    for axis in [nil, UIView.LayoutRegion.AdaptivityAxis.horizontal, .vertical] {
        check(view.edgeInsets(for: .safeArea(cornerAdaptation: axis)) == .zero, "the safe area region has the safe area's insets")
        check(view.edgeInsets(for: .margins(cornerAdaptation: axis)) == margins, "the margins region has the margins")
    }
    check(view.directionalEdgeInsets(for: .margins()) == NSDirectionalEdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4),
          "directional insets run left to right")
    view.semanticContentAttribute = .forceRightToLeft
    check(view.directionalEdgeInsets(for: .margins()) == NSDirectionalEdgeInsets(top: 1, leading: 4, bottom: 3, trailing: 2),
          "directional insets follow a right-to-left layout")
    view.semanticContentAttribute = .unspecified

    // Guides.
    let before = view.layoutGuides.count
    let safe = view.layoutGuide(for: .safeArea())
    check(safe === view.layoutGuide(for: .safeArea()) && safe !== view.safeAreaLayoutGuide, "a region has one guide, apart from the standard one")
    check(safe.identifier == "UIViewSafeAreaLayoutGuide" && safe.owningView === view, "the guide takes the standard guide's name")
    let vertical = view.layoutGuide(for: .margins(cornerAdaptation: .vertical))
    check(vertical.identifier == "UIViewLayoutMarginsGuide.verticalCornerAdaptation", "an adapted region's guide names its axis")
    check(view.layoutGuide(for: .readableContent(cornerAdaptation: .horizontal)).identifier == "UIViewReadableContentGuide.horizontalCornerAdaptation",
          "the readable region's guide")
    check(view.layoutGuides.contains { $0 === vertical } && view.layoutGuides.count > before, "region guides join the view's guides")
    parent.layoutIfNeeded()
    check(vertical.layoutFrame == CGRect(x: 2, y: 1, width: 294, height: 196), "a margins region's guide is the bounds inside the margins")

}
