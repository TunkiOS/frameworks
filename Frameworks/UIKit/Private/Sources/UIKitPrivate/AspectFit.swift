import Foundation

/// The rectangle a window's aspect-fit guide covers, recorded from its layout frame for several ratios in a window with a
/// title bar on Mac Catalyst 27.0.
public enum AspectFit {
    /// The largest rectangle of a width to height ratio that has the same middle as the bounds and stays clear of the insets,
    /// its edges brought inward to whole pixels.
    public static func frame(in bounds: CGRect, insets: LayoutInsets, ratio: CGFloat, scale: CGFloat) -> CGRect {
        // Around the middle, the larger of two opposite insets counts on both sides.
        let width = max(0, bounds.width - 2 * CGFloat(max(insets.left, insets.right)))
        let height = max(0, bounds.height - 2 * CGFloat(max(insets.top, insets.bottom)))
        guard ratio > 0, width > 0, height > 0 else { return CGRect(x: bounds.midX, y: bounds.midY, width: 0, height: 0) }
        let fitted = CGSize(width: min(width, height * ratio), height: min(height, width / ratio))
        let scale = max(scale, 1)
        let left = ((bounds.midX - fitted.width / 2) * scale).rounded(.up) / scale
        let top = ((bounds.midY - fitted.height / 2) * scale).rounded(.up) / scale
        let right = ((bounds.midX + fitted.width / 2) * scale).rounded(.down) / scale
        let bottom = ((bounds.midY + fitted.height / 2) * scale).rounded(.down) / scale
        return CGRect(x: left, y: top, width: max(0, right - left), height: max(0, bottom - top))
    }
}
