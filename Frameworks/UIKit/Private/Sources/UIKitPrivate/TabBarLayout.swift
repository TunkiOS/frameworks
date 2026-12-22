import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// How a tab bar places its items. The raw values are those of
/// `UITabBarItemPositioning`.
public enum TabItemPositioning: Int, Sendable {
    /// Fill on a compact width, centered on a regular one.
    case automatic = 0
    /// The bar's width shared equally.
    case fill = 1
    /// Items of one width, side by side in the middle of the bar.
    case centered = 2
}

/// Where a tab bar's items go, and which of a tab bar controller's tabs it
/// shows.
public enum TabBarLayout {
    /// A centered item's width when none is set.
    public static let defaultCenteredWidth: CGFloat = 110
    /// The gap between centered items when none is set.
    public static let defaultCenteredSpacing: CGFloat = 8
    /// How many items a compact tab bar shows before it needs a More tab.
    public static let compactLimit = 5

    /// The items' frames, in order, each the height of the row.
    ///
    /// Fill shares the width equally. Centered gives each item `itemWidth`
    /// (or the default width when that is not positive) and puts `itemSpacing`
    /// (or the default spacing) between them, the whole group centered and
    /// never wider than the bar. Automatic fills a compact bar and centers
    /// the items of a regular one.
    public static func frames(count: Int, width: CGFloat, height: CGFloat, positioning: TabItemPositioning,
                              itemWidth: CGFloat, itemSpacing: CGFloat, compact: Bool) -> [CGRect] {
        guard count > 0 else { return [] }
        let resolved: TabItemPositioning = positioning == .automatic ? (compact ? .fill : .centered) : positioning
        if resolved == .fill {
            let share = width / CGFloat(count)
            return (0..<count).map { CGRect(x: CGFloat($0) * share, y: 0, width: share, height: height) }
        }
        var each = itemWidth > 0 ? itemWidth : defaultCenteredWidth
        var spacing = itemSpacing > 0 ? itemSpacing : defaultCenteredSpacing
        let n = CGFloat(count)
        if n * each + (n - 1) * spacing > width {
            // Too wide: the spacing goes first, then the items narrow.
            spacing = 0
            each = min(each, width / n)
        }
        let total = n * each + (n - 1) * spacing
        let start = (width - total) / 2
        return (0..<count).map { CGRect(x: start + CGFloat($0) * (each + spacing), y: 0, width: each, height: height) }
    }

    /// Which tabs a bar shows directly: all of them while they fit within
    /// `limit`, else the first `limit - 1` and a More tab for the rest.
    public static func overflow(count: Int, limit: Int?) -> (shown: Int, needsMore: Bool) {
        guard let limit, limit > 1, count > limit else { return (count, false) }
        return (limit - 1, true)
    }

    /// The index of the item under a point along the bar, if any.
    public static func index(at x: CGFloat, in frames: [CGRect]) -> Int? {
        frames.firstIndex { x >= $0.minX && x < $0.maxX }
    }
}
