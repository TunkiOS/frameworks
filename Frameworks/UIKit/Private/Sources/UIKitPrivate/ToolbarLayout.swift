import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// How a toolbar spreads its items along its width.
public enum ToolbarLayout {
    /// One item of a toolbar, as far as its placement goes.
    public enum Item: Equatable, Sendable {
        /// An item that takes its own width: a title, an image or a view.
        case content(CGFloat)
        /// A fixed space of a width.
        case fixedSpace(CGFloat)
        /// A flexible space, which shares what is left with the others.
        case flexibleSpace

        var isSpace: Bool {
            if case .content = self { return false }
            return true
        }
    }

    /// The items' frames, in order.
    ///
    /// The items start at the leading margin. Two content items in a row
    /// are kept apart by the item spacing; a space between them replaces
    /// it. Flexible spaces share equally what the row has left once the
    /// margins, the content, the fixed spaces and the spacing are taken; with
    /// no room left they are empty. Frames take the bar's whole height.
    public static func frames(for items: [Item], width: CGFloat, height: CGFloat) -> [CGRect] {
        let margin = BarSizes.edgeMargin, gap = BarSizes.itemSpacing
        var used = 2 * margin
        var flexibleCount = 0
        for (index, item) in items.enumerated() {
            switch item {
            case .content(let w), .fixedSpace(let w): used += max(w, 0)
            case .flexibleSpace: flexibleCount += 1
            }
            if index > 0, !item.isSpace, !items[index - 1].isSpace { used += gap }
        }
        let share = flexibleCount > 0 ? max(width - used, 0) / CGFloat(flexibleCount) : 0
        var x = margin
        var frames: [CGRect] = []
        for (index, item) in items.enumerated() {
            if index > 0, !item.isSpace, !items[index - 1].isSpace { x += gap }
            let w: CGFloat
            switch item {
            case .content(let v), .fixedSpace(let v): w = max(v, 0)
            case .flexibleSpace: w = share
            }
            frames.append(CGRect(x: x, y: 0, width: w, height: height))
            x += w
        }
        return frames
    }
}
