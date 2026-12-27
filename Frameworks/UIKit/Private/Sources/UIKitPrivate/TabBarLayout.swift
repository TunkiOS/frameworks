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

    /// The width and height of a prominent item, as on Mac Catalyst 27.0.
    public static let prominentItem: CGFloat = 44
    /// How far a prominent item is from the bar's trailing end, and the others from its leading end beside it.
    public static let prominentMargin: CGFloat = 38
    /// The size of the item left in a shrunken bar.
    public static let minimizedItem: CGFloat = 48
    /// How far that item is from the bar's leading end.
    public static let minimizedMargin: CGFloat = 10

    /// The items' frames in a compact bar with a prominent item, which is on its own at the trailing end; the others
    /// share the rest of the bar in their order.
    ///
    /// QUIRK: the prominent item leaves the others' row, whichever place it has among them; observed through the items'
    /// `frame(in:)` on Mac Catalyst 27.0, pinned by `prominentItemIsAtTheEnd`.
    public static func frames(count: Int, prominent: Int, width: CGFloat, height: CGFloat) -> [CGRect] {
        guard (0..<count).contains(prominent) else { return [] }
        let last = CGRect(x: width - prominentMargin - prominentItem, y: (height - prominentItem) / 2, width: prominentItem, height: prominentItem)
        let row = frames(count: count - 1, width: max(0, last.minX - prominentMargin), height: height, positioning: .fill,
                         itemWidth: 0, itemSpacing: 0, compact: true).map { $0.offsetBy(dx: prominentMargin, dy: 0) }
        return Array(row.prefix(prominent)) + [last] + Array(row.dropFirst(prominent))
    }

    /// The items' frames in a shrunken bar: the selected one at the leading end and the prominent one at the other;
    /// the others have none.
    public static func minimizedFrames(count: Int, selected: Int?, prominent: Int?, width: CGFloat, height: CGFloat) -> [CGRect] {
        let y = (height - minimizedItem) / 2
        return (0..<count).map { index in
            if index == prominent { return CGRect(x: width - minimizedMargin - minimizedItem, y: y, width: minimizedItem, height: minimizedItem) }
            // With the prominent tab selected, the first other one is left to go back by.
            let kept = selected == prominent ? (0..<count).first { $0 != prominent } : selected
            return index == kept ? CGRect(x: minimizedMargin, y: y, width: minimizedItem, height: minimizedItem) : .zero
        }
    }

    /// Which tabs a compact bar shows, by their positions: those a list of identifiers names, in its order, or all of
    /// them for no list.
    ///
    /// QUIRK: an empty list shows all of them too, and one that names no tab shows none; observed through the bar's
    /// items on Mac Catalyst 27.0, pinned by `compactIdentifiersChooseTheTabs`.
    public static func compactTabs(_ identifiers: [String], named names: [String]?) -> [Int] {
        guard let names, !names.isEmpty else { return Array(identifiers.indices) }
        return names.compactMap { identifiers.firstIndex(of: $0) }
    }

    /// Which tabs a bar shows directly: all of them while they fit within
    /// `limit`, else the first `limit - 1` and a More tab for the rest.
    public static func overflow(count: Int, limit: Int?) -> (shown: Int, needsMore: Bool) {
        guard let limit, limit > 1, count > limit else { return (count, false) }
        return (limit - 1, true)
    }

    /// The index of the item under a point along the bar, if any.
    public static func index(at x: CGFloat, in frames: [CGRect]) -> Int? {
        frames.firstIndex { $0.width > 0 && x >= $0.minX && x < $0.maxX }
    }
}
