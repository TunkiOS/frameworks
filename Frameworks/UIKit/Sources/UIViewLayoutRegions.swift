import Foundation
import CoreGraphics

@available(iOS 26.0, *)
@objc(LayoutRegions) @implementation
extension UIView {
    /// One guide for each distinct region, kept with the view's other guides. A region without corner adaptation
    /// gets its own guide, apart from the standard guide of the same name, as on the system.
    @objc(layoutGuideForLayoutRegion:) func __layoutGuide(for layoutRegion: __UIViewLayoutRegion) -> UILayoutGuide {
        let record = self.record.additions
        if let made = record.regionGuides[layoutRegion] { return made }
        let guide = UILayoutGuide()
        guide.identifier = regionGuideName(layoutRegion)
        guide.role = regionRole(layoutRegion)
        addLayoutGuide(guide)
        guide._compatSetLayoutFrame(guideRect(guide.role))
        record.regionGuides[layoutRegion] = guide
        return guide
    }

    @objc(edgeInsetsForLayoutRegion:) func __edgeInsets(for layoutRegion: __UIViewLayoutRegion) -> UIEdgeInsets {
        regionInsets(layoutRegion)
    }

    @objc(directionalEdgeInsetsForLayoutRegion:) func __directionalEdgeInsets(for layoutRegion: __UIViewLayoutRegion) -> NSDirectionalEdgeInsets {
        let insets = regionInsets(layoutRegion)
        let rightToLeft = effectiveUserInterfaceLayoutDirection == .rightToLeft
        return NSDirectionalEdgeInsets(top: insets.top, leading: rightToLeft ? insets.right : insets.left,
                                       bottom: insets.bottom, trailing: rightToLeft ? insets.left : insets.right)
    }
}

@available(iOS 26.0, *)
extension UIView {
    /// The role a region's guide follows. Corner adaptation changes nothing: a Mac Catalyst window reports no
    /// corner insets, so every region's insets are those of the area it names (observed for each area and axis on
    /// views at the corners and middle of a window on Mac Catalyst 27.0, pinned by Tests/LayoutRegionTests.swift).
    @nonobjc func regionRole(_ region: __UIViewLayoutRegion) -> LayoutGuideRole {
        switch region._compatArea {
        case 0: return .safeArea
        case 1: return .margins
        case 2: return .readable
        default: return .bar(edge: barEdge(region), extent: region._compatExtent)
        }
    }

    /// The physical edge of a bar region, with a directional one resolved by the layout direction.
    @nonobjc private func barEdge(_ region: __UIViewLayoutRegion) -> UIRectEdge {
        guard region._compatDirectional else { return UIRectEdge(rawValue: region._compatEdge) }
        let directional = NSDirectionalRectEdge(rawValue: region._compatEdge)
        let rightToLeft = effectiveUserInterfaceLayoutDirection == .rightToLeft
        var edge: UIRectEdge = []
        if directional.contains(.top) { edge.insert(.top) }
        if directional.contains(.bottom) { edge.insert(.bottom) }
        if directional.contains(.leading) { edge.insert(rightToLeft ? .right : .left) }
        if directional.contains(.trailing) { edge.insert(rightToLeft ? .left : .right) }
        return edge
    }

    /// The name of a region's guide: the standard guide's name, with the adaptation axis after it.
    @nonobjc private func regionGuideName(_ region: __UIViewLayoutRegion) -> String {
        let base: String
        switch region._compatArea {
        case 0: base = "UIViewSafeAreaLayoutGuide"
        case 1: base = "UIViewLayoutMarginsGuide"
        case 2: base = "UIViewReadableContentGuide"
        default: return "UIViewBarLayoutGuide"
        }
        switch region._compatAxis {
        case .horizontal: return base + ".horizontalCornerAdaptation"
        case .vertical: return base + ".verticalCornerAdaptation"
        default: return base
        }
    }

    /// The region's insets from the bounds.
    @nonobjc func regionInsets(_ region: __UIViewLayoutRegion) -> UIEdgeInsets {
        guideInsets(regionRole(region)) ?? .zero
    }
}

extension UIView {
    /// The insets of a strip `extent` deep inside the safe area along an edge; an edge set that names no single
    /// side gives the whole safe area.
    @nonobjc func barInsets(_ edge: UIRectEdge, _ extent: CGFloat) -> UIEdgeInsets {
        let safe = safeAreaInsets
        let width = max(0, bounds.width - safe.left - safe.right)
        let height = max(0, bounds.height - safe.top - safe.bottom)
        var insets = safe
        switch edge {
        case .top: insets.bottom = safe.bottom + max(0, height - extent)
        case .bottom: insets.top = safe.top + max(0, height - extent)
        case .left: insets.right = safe.right + max(0, width - extent)
        case .right: insets.left = safe.left + max(0, width - extent)
        default: break
        }
        return insets
    }
}
