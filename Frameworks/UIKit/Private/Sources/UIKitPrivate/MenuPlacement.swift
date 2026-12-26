#if canImport(CoreGraphics)
import CoreGraphics
#else
import Foundation
#endif

/// Where a menu goes on the screen.
public struct MenuPlacement: Equatable, Sendable {
    /// The menu's rectangle.
    public var frame: CGRect
    /// Whether the menu is above what it is for.
    public var isAbove: Bool

    /// The room left between a menu and what it is for.
    public static let gap: CGFloat = 8

    /// Places a menu under a rectangle, or over it when there is no room under it and more over it. A menu taller than
    /// its room is cut to it, to be scrolled, unless what is left is less than a third of the bounds: then the menu
    /// covers the rectangle, around its middle. Its side lines up with the side of the rectangle that is nearer to the
    /// edge of the bounds, as far as the bounds allow.
    public static func beside(_ source: CGRect, size: CGSize, in bounds: CGRect) -> MenuPlacement {
        let under = max(0, bounds.maxY - source.maxY - gap), over = max(0, source.minY - gap - bounds.minY)
        let isAbove = size.height > under && over > under
        if max(under, over) < min(size.height, bounds.height / 3) {
            let height = min(size.height, bounds.height)
            let y = max(min(source.midY - height / 2, bounds.maxY - height), bounds.minY)
            return MenuPlacement(frame: CGRect(x: left(of: size.width, along: source, in: bounds), y: y, width: size.width, height: height), isAbove: false)
        }
        let height = min(size.height, isAbove ? over : under)
        let y = isAbove ? source.minY - gap - height : min(source.maxY + gap, bounds.maxY - height)
        return MenuPlacement(frame: CGRect(x: left(of: size.width, along: source, in: bounds), y: max(y, bounds.minY), width: size.width, height: height),
                             isAbove: isAbove)
    }

    private static func left(of width: CGFloat, along source: CGRect, in bounds: CGRect) -> CGFloat {
        let x = source.midX <= bounds.midX ? source.minX : source.maxX - width
        return max(min(x, bounds.maxX - width), bounds.minX)
    }

    /// Places a preview and the menu under or over it. The preview stays where it is when the menu fits beside it there;
    /// else it moves as little as it must, and is made smaller, to `least` of its size, when the two are taller than the
    /// bounds. A preview that even then leaves no room for the menu, or for a third of the bounds of a taller one, is
    /// covered by it.
    public static func withPreview(_ preview: CGRect, menu size: CGSize, in bounds: CGRect, least: CGFloat = 0.4) -> (preview: CGRect, menu: MenuPlacement) {
        guard size.height > 0 else { return (inside(preview, bounds), MenuPlacement(frame: CGRect(x: preview.minX, y: preview.maxY, width: 0, height: 0), isAbove: false)) }
        let room = bounds.height - gap - size.height
        let scale = max(min(preview.height > 0 ? room / preview.height : 1, preview.width > 0 ? bounds.width / preview.width : 1, 1), least)
        var shown = CGRect(x: preview.midX - preview.width * scale / 2, y: preview.midY - preview.height * scale / 2,
                           width: preview.width * scale, height: preview.height * scale)
        shown = inside(shown, bounds)
        let isAbove = shown.maxY + gap + size.height > bounds.maxY && shown.minY - gap - size.height >= bounds.minY
        if !isAbove { shown.origin.y = max(min(shown.minY, bounds.maxY - size.height - gap - shown.height), bounds.minY) }
        // Half a point allows for rounding in a preview shrunk to leave just the menu's height.
        if !isAbove, bounds.maxY - shown.maxY - gap < min(size.height, bounds.height / 3) - 0.5 {
            return (shown, beside(shown.intersection(bounds), size: size, in: bounds))
        }
        return (shown, beside(shown, size: CGSize(width: size.width, height: isAbove ? size.height : min(size.height, max(0, bounds.maxY - shown.maxY - gap))),
                              in: bounds, above: isAbove))
    }

    private static func beside(_ source: CGRect, size: CGSize, in bounds: CGRect, above: Bool) -> MenuPlacement {
        MenuPlacement(frame: CGRect(x: left(of: size.width, along: source, in: bounds), y: above ? source.minY - gap - size.height : source.maxY + gap,
                                    width: size.width, height: size.height), isAbove: above)
    }

    /// A rectangle moved into the bounds; its start is kept in them when it is larger.
    private static func inside(_ rect: CGRect, _ bounds: CGRect) -> CGRect {
        CGRect(x: max(min(rect.minX, bounds.maxX - rect.width), bounds.minX), y: max(min(rect.minY, bounds.maxY - rect.height), bounds.minY),
               width: rect.width, height: rect.height)
    }
}
