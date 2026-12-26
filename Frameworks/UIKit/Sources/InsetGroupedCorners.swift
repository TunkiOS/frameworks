import Foundation
import CoreGraphics
import QuartzCore
import ObjectiveC
import UIKitPrivate

// The rounded corners of the rows of inset grouped tables and lists.

private nonisolated(unsafe) var sectionCornersKey: UInt8 = 0

extension UIView {
    /// Rounds a cell as its place in its section asks, clipping what is in it; a cell that no longer has such a place
    /// goes back to square corners, and one that never had is left as the program made it.
    ///
    /// QUIRK: the arcs are a circle's although the layer's corner curve says continuous, the layer's masked corners
    /// are those of the section's ends, and a row between two others does not clip. The system keeps the layer's
    /// corner radius at 0 and draws from the view's corner configuration, a fixed 26 points; here the radius that is
    /// drawn is the layer's own. Observed on Mac Catalyst 27.0, pinned by runInsetGroupedCornerTests.
    @nonobjc func layOutSectionCorners(_ corners: SectionCorners?) {
        let rounded = objc_getAssociatedObject(self, &sectionCornersKey) != nil
        guard corners != nil || rounded else { return }
        objc_setAssociatedObject(self, &sectionCornersKey, corners == nil ? nil : NSNull(), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        var masked: CACornerMask = []
        if corners?.top ?? true { masked.formUnion([.layerMinXMinYCorner, .layerMaxXMinYCorner]) }
        if corners?.bottom ?? true { masked.formUnion([.layerMinXMaxYCorner, .layerMaxXMaxYCorner]) }
        layer.maskedCorners = masked
        layer.masksToBounds = corners.map { $0.top || $0.bottom } ?? false
        layer.cornerRadius = corners == nil || masked.isEmpty ? 0 : SectionCorners.radius(width: bounds.width, height: bounds.height)
    }
}
