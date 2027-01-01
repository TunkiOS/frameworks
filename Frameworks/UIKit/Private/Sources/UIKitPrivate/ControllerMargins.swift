import Foundation

/// The least margins of a view controller's view.
public enum ControllerMargins {
    /// The margin at the sides of what fills a screen, a window or a column of some width; a split view's side column has the
    /// narrow one at any width.
    public static func side(width: CGFloat, narrow: Bool = false) -> CGFloat { narrow || width <= 402 ? 16 : 20 }

    /// How much of a margin at an edge reaches into a view that is some distance in from that edge.
    public static func reach(_ margin: CGFloat, gap: CGFloat) -> CGFloat { min(margin, max(0, margin - gap)) }
}
