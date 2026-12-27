import Foundation

/// Where a background configuration is drawn in its view, recorded from the frames of a cell's background views on Mac
/// Catalyst 27.0.
public enum BackgroundPlacement {
    /// The background's rectangle: the bounds less the insets and, at the edges chosen, the layout margins.
    /// - Parameters:
    ///   - insets: from the top, the leading edge, the bottom and the trailing edge.
    ///   - margins: the view's layout margins, by side.
    ///   - edges: the edges that add their margin, as `NSDirectionalRectEdge` numbers them: top 1, leading 2, bottom 4
    ///     and trailing 8.
    public static func frame(in bounds: CGRect, insets: (top: CGFloat, leading: CGFloat, bottom: CGFloat, trailing: CGFloat),
                             margins: LayoutInsets, edges: UInt, rightToLeft: Bool) -> CGRect {
        let top = insets.top + (edges & 1 != 0 ? CGFloat(margins.top) : 0)
        let bottom = insets.bottom + (edges & 4 != 0 ? CGFloat(margins.bottom) : 0)
        let leading = insets.leading + (edges & 2 != 0 ? CGFloat(rightToLeft ? margins.right : margins.left) : 0)
        let trailing = insets.trailing + (edges & 8 != 0 ? CGFloat(rightToLeft ? margins.left : margins.right) : 0)
        return CGRect(x: bounds.minX + (rightToLeft ? trailing : leading), y: bounds.minY + top,
                      width: max(0, bounds.width - leading - trailing), height: max(0, bounds.height - top - bottom))
    }

    /// The outline's rectangle, that much outside the background's.
    public static func stroke(around frame: CGRect, outset: CGFloat) -> CGRect {
        let outlined = frame.insetBy(dx: -outset, dy: -outset)
        return outlined.isNull ? CGRect(x: frame.midX, y: frame.midY, width: 0, height: 0) : outlined
    }
}
