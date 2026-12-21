#if os(macOS)
import Foundation

/// The standard margin inside the safe area, on each side.
private let standardMargin: CGFloat = 20

@available(macOS 26.0, *) @objc @implementation
extension __NSViewLayoutRegion {
    /// Whether the region is the safe area, or the margins inside it.
    @nonobjc final var isSafeArea = true
    /// The axis along which the region keeps clear of rounded corners.
    @nonobjc final var axis = NSViewLayoutRegionAdaptivityAxis.none

    /// A region with the area and axis given.
    @nonobjc static func make(safeArea: Bool, axis: NSViewLayoutRegionAdaptivityAxis) -> __NSViewLayoutRegion {
        let region = makeObject(__NSViewLayoutRegion.self)
        region.isSafeArea = safeArea
        region.axis = axis
        return region
    }

    @objc(safeAreaLayoutRegionWithCornerAdaptation:) class func safeAreaLayoutRegion(withCornerAdaptation adaptivityAxis: NSViewLayoutRegionAdaptivityAxis) -> __NSViewLayoutRegion {
        make(safeArea: true, axis: adaptivityAxis)
    }

    @objc(marginsLayoutRegionWithCornerAdaptation:) class func marginsLayoutRegion(withCornerAdaptation adaptivityAxis: NSViewLayoutRegionAdaptivityAxis) -> __NSViewLayoutRegion {
        make(safeArea: false, axis: adaptivityAxis)
    }

    /// A number that is the same for regions of the same area and axis.
    @nonobjc final var key: Int { (isSafeArea ? 0 : 8) + axis.rawValue }
}

@available(macOS 26.0, *) @objc(LayoutRegions) @implementation
extension NSView {
    /// One guide for each kind of region, made when first asked for and kept by the view.
    /// QUIRK: a region that does not keep clear of corners, the margins as well as the safe area,
    /// answers the view's safe area guide (observed on macOS 27.0.1); pinned by ViewAdditionTests.
    @objc(layoutGuideForLayoutRegion:) func __layoutGuide(for layoutRegion: __NSViewLayoutRegion) -> NSLayoutGuide {
        if layoutRegion.axis == .none { return safeAreaLayoutGuide }
        if let guide = extras.layoutRegionGuides[layoutRegion.key] { return guide }
        let guide = NSLayoutGuide()
        addLayoutGuide(guide)
        let insets = __edgeInsets(for: layoutRegion)
        NSLayoutConstraint.activate([
            guide.leadingAnchor.constraint(equalTo: leadingAnchor, constant: insets.left),
            guide.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -insets.right),
            guide.topAnchor.constraint(equalTo: topAnchor, constant: insets.top),
            guide.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -insets.bottom),
        ])
        extras.layoutRegionGuides[layoutRegion.key] = guide
        return guide
    }

    /// The safe area insets, plus the standard margins for a margins region, plus along the axis
    /// the radius of the corners at each edge.
    /// QUIRK: a margins region is 20 points inside the safe area on every side, whatever the view's
    /// size, and keeping clear of corners adds the larger corner radius at that edge to the inset
    /// (observed on macOS 27.0.1); pinned by ViewAdditionTests.
    @objc(edgeInsetsForLayoutRegion:) func __edgeInsets(for layoutRegion: __NSViewLayoutRegion) -> NSEdgeInsets {
        var insets = safeAreaInsets
        if !layoutRegion.isSafeArea {
            insets.top += standardMargin
            insets.left += standardMargin
            insets.bottom += standardMargin
            insets.right += standardMargin
        }
        guard layoutRegion.axis != .none, #available(macOS 27.0, *), let radii = effectiveCornerRadii else { return insets }
        let lower = (left: max(radii.bottomLeft, 0), right: max(radii.bottomRight, 0))
        let upper = (left: max(radii.topLeft, 0), right: max(radii.topRight, 0))
        if layoutRegion.axis == .horizontal {
            insets.left += max(upper.left, lower.left)
            insets.right += max(upper.right, lower.right)
        } else {
            insets.top += max(upper.left, upper.right)
            insets.bottom += max(lower.left, lower.right)
        }
        return insets
    }

    /// The bounds less the region's insets. Where the insets of an axis overlap, the region is
    /// empty along it, at the point that divides the bounds as the insets do.
    @objc(rectForLayoutRegion:) func __rect(for layoutRegion: __NSViewLayoutRegion) -> NSRect {
        let insets = __edgeInsets(for: layoutRegion)
        let area = bounds
        func span(_ start: CGFloat, _ length: CGFloat, _ low: CGFloat, _ high: CGFloat) -> (CGFloat, CGFloat) {
            if low + high <= length { return (start + low, length - low - high) }
            let total = low + high
            return (start + (total > 0 ? length * low / total : 0), 0)
        }
        let flippedTop = isFlipped
        let x = span(area.minX, area.width, insets.left, insets.right)
        let y = span(area.minY, area.height, flippedTop ? insets.top : insets.bottom, flippedTop ? insets.bottom : insets.top)
        return NSRect(x: x.0, y: y.0, width: x.1, height: y.1)
    }
}
#endif
