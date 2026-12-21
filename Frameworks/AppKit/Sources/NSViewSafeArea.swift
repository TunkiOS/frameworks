#if os(macOS)
import AppKitPrivate
import Foundation

@objc(NSSafeAreas) @implementation
extension NSView {
    /// QUIRK: a view's safe area insets are its additional insets plus the
    /// part of its superview's safe area edges it overlaps; a window's
    /// content view has none of its own. Observed with
    /// -additionalSafeAreaInsets on a view and a subview inside its safe
    /// area, and the content view of a titled window, on macOS 27.0.1;
    /// pinned by LayoutGapTests.
    @objc var safeAreaInsets: NSEdgeInsets {
        var insets = layoutInfo.additionalSafeAreaInsets
        guard let superview else { return insets }
        let safe = convert(superview.safeAreaRect, from: superview)
        let bounds = self.bounds
        let left = max(0, safe.minX - bounds.minX), right = max(0, bounds.maxX - safe.maxX)
        let low = max(0, safe.minY - bounds.minY), high = max(0, bounds.maxY - safe.maxY)
        insets.left += left
        insets.right += right
        insets.top += isFlipped ? low : high
        insets.bottom += isFlipped ? high : low
        return insets
    }

    @objc var additionalSafeAreaInsets: NSEdgeInsets {
        get { layoutInfo.additionalSafeAreaInsets }
        set {
            layoutInfo.additionalSafeAreaInsets = newValue
            markLayoutNeeded()
            for subview in subviews { subview.markLayoutNeeded() }
        }
    }

    @objc var safeAreaRect: NSRect {
        let insets = safeAreaInsets, bounds = self.bounds
        return NSRect(x: bounds.minX + insets.left, y: bounds.minY + (isFlipped ? insets.top : insets.bottom),
                      width: max(0, bounds.width - insets.left - insets.right), height: max(0, bounds.height - insets.top - insets.bottom))
    }

    /// QUIRK: the guide's frame is empty until the view is laid out, and the
    /// guide is one of the view's layout guides. Observed on macOS 27.0.1;
    /// pinned by LayoutGapTests.
    @objc var safeAreaLayoutGuide: NSLayoutGuide {
        if let guide = layoutInfo.safeAreaGuide { return guide }
        let guide = NSLayoutGuide()
        guide.identifier = NSUserInterfaceItemIdentifier("NSViewSafeAreaLayoutGuide")
        layoutInfo.safeAreaGuide = guide
        addLayoutGuide(guide)
        return guide
    }

    /// QUIRK: the margins are 20 points inside the safe area on every side.
    /// Observed from the guide's frame after layout, with and without
    /// additional safe area insets, on macOS 27.0.1; pinned by
    /// LayoutGapTests.
    @objc var layoutMarginsGuide: NSLayoutGuide {
        if let guide = layoutInfo.marginsGuide { return guide }
        let guide = NSLayoutGuide()
        guide.identifier = NSUserInterfaceItemIdentifier("NSViewLayoutMarginsGuide")
        layoutInfo.marginsGuide = guide
        addLayoutGuide(guide)
        return guide
    }

    /// The insets from the view's edges of its safe area or margins guide;
    /// nil for any other guide.
    @nonobjc final func specialGuideInsets(_ guide: NSLayoutGuide) -> NSEdgeInsets? {
        if guide === layoutInfo.safeAreaGuide { return safeAreaInsets }
        guard guide === layoutInfo.marginsGuide else { return nil }
        let safe = safeAreaInsets, margin: CGFloat = 20
        return NSEdgeInsets(top: safe.top + margin, left: safe.left + margin, bottom: safe.bottom + margin, right: safe.right + margin)
    }
}
#endif
