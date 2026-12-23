import Foundation
import CoreGraphics

// Snapshots of a part of a view, as images the snapshot view stretches
// between caps.

@objc(UISnapshotting) @implementation
extension UIView {
    @objc(resizableSnapshotViewFromRect:afterScreenUpdates:withCapInsets:)
    func resizableSnapshotView(from rect: CGRect, afterScreenUpdates afterUpdates: Bool, withCapInsets capInsets: UIEdgeInsets) -> UIView? {
        let part = rect.standardized
        guard part.width > 0, part.height > 0 else { return nil }
        if afterUpdates { layoutIfNeeded() }
        let format = UIGraphicsImageRendererFormat()
        format.scale = layer.contentsScale
        let image = UIGraphicsImageRenderer(size: part.size, format: format).image { context in
            // The view's bounds origin goes where the rectangle's would be.
            context.cgContext.translateBy(x: bounds.minX - part.minX, y: bounds.minY - part.minY)
            _ = self.drawHierarchy(in: self.bounds, afterScreenUpdates: false)
        }
        let snapshot = UIView(frame: CGRect(origin: .zero, size: part.size))
        snapshot.layer.isOpaque = false
        snapshot.layer.contentsScale = format.scale
        snapshot.layer.contents = image.cgImage
        let size = part.size
        let hasCaps = capInsets.top != 0 || capInsets.left != 0 || capInsets.bottom != 0 || capInsets.right != 0
        if hasCaps, size.width > 0, size.height > 0 {
            // The middle between the caps is what stretches, in unit coordinates.
            snapshot.layer.contentsCenter = CGRect(x: capInsets.left / size.width, y: capInsets.top / size.height,
                                                   width: max(0, size.width - capInsets.left - capInsets.right) / size.width,
                                                   height: max(0, size.height - capInsets.top - capInsets.bottom) / size.height)
        }
        return snapshot
    }
}

@objc(UICornerRadii) @implementation
extension UIView {
    /// QUIRK: a layer's own corner radius does not count, only a corner
    /// configuration, which views here do not have; observed on Mac Catalyst
    /// 27.0, pinned by runCompositingTests.
    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc(effectiveRadiusForCorner:) func effectiveRadius(corner: UIRectCorner) -> CGFloat { 0 }
}
