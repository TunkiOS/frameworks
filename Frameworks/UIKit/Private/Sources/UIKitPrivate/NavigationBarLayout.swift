import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// How a navigation bar shows the back button: the previous item's title,
/// a generic word, or the chevron alone. The raw values are those of
/// `UINavigationItemBackButtonDisplayMode`.
public enum BackButtonDisplayMode: Int, Sendable {
    case `default` = 0
    case generic = 1
    case minimal = 2
}

/// The titles a back button may show, longest first.
public enum BackButtonTitle {
    /// The generic title.
    public static let generic = "Back"

    /// The titles to try for the back button that returns to an item, in the
    /// order the bar tries them until one leaves the top item's title room
    /// enough; the empty string is the chevron alone.
    ///
    /// A title given to the item's own back bar button item always wins. Else
    /// the default mode offers the item's back button title, or its title,
    /// then the generic word, then the chevron; the generic mode starts at
    /// the generic word; the minimal mode has the chevron alone.
    public static func candidates(customItemTitle: String?, backButtonTitle: String?, title: String?,
                                  mode: BackButtonDisplayMode) -> [String] {
        if let customItemTitle { return [customItemTitle] }
        switch mode {
        case .minimal:
            return [""]
        case .generic:
            return [generic, ""]
        case .default:
            var list: [String] = []
            if let name = backButtonTitle ?? title, !name.isEmpty, name != generic { list.append(name) }
            list.append(generic)
            list.append("")
            return list
        }
    }
}

/// Where a navigation bar's contents go along its row.
public struct NavigationBarLayout: Equatable, Sendable {
    /// The back button's frame and the title it shows, if there is one.
    public var back: (title: String, frame: CGRect)?
    /// The leading items' frames, in order from the leading edge.
    public var leading: [CGRect] = []
    /// The trailing items' frames, in order from the trailing edge.
    public var trailing: [CGRect] = []
    /// Where the title or the title view goes; empty when there is none.
    public var title = CGRect(x: 0, y: 0, width: 0, height: 0)

    public init() {}

    public static func == (lhs: NavigationBarLayout, rhs: NavigationBarLayout) -> Bool {
        lhs.back?.title == rhs.back?.title && lhs.back?.frame == rhs.back?.frame
            && lhs.leading == rhs.leading && lhs.trailing == rhs.trailing && lhs.title == rhs.title
    }

    /// Whether the back button shows: there must be an item to go back to,
    /// the top item must not hide it, and leading items replace it unless
    /// they are said to supplement it.
    public static func showsBackButton(hasBackItem: Bool, hidesBackButton: Bool, hasLeadingItems: Bool,
                                       leadingItemsSupplementBackButton: Bool) -> Bool {
        hasBackItem && !hidesBackButton && (!hasLeadingItems || leadingItemsSupplementBackButton)
    }

    /// Lays a bar's row out.
    ///
    /// - Parameters:
    ///   - width: the bar's width.
    ///   - height: the row's height; every frame is centered in it.
    ///   - backTitles: the back button's candidate titles (see
    ///     `BackButtonTitle.candidates`), or nil for no back button.
    ///   - leadingWidths: the widths of the leading items.
    ///   - trailingWidths: the widths of the trailing items.
    ///   - titleSize: the title's or the title view's size, nil for none.
    ///   - measure: the width a back title takes, chevron excluded.
    ///
    /// The back button sits at the leading margin, the leading items after
    /// it, the trailing items from the trailing margin inwards. The title is
    /// centered on the bar, unless that runs into the items; then it is
    /// centered in the room between them, and narrowed to that room if it is
    /// still too wide. The back button takes the first candidate title that
    /// leaves the title its whole width, or failing that the last.
    public static func layout(width: CGFloat, height: CGFloat, backTitles: [String]?,
                              leadingWidths: [CGFloat], trailingWidths: [CGFloat], titleSize: CGSize?,
                              measure: (String) -> CGFloat) -> NavigationBarLayout {
        var result = NavigationBarLayout()
        let margin = BarSizes.edgeMargin, gap = BarSizes.itemSpacing
        func row(_ x: CGFloat, _ itemWidth: CGFloat, _ itemHeight: CGFloat = height) -> CGRect {
            let h = min(itemHeight, height)
            return CGRect(x: x, y: (height - h) / 2, width: max(itemWidth, 0), height: h)
        }

        var trailingEdge = width - margin
        for (index, itemWidth) in trailingWidths.enumerated() {
            if index > 0 { trailingEdge -= gap }
            trailingEdge -= itemWidth
            result.trailing.append(row(trailingEdge, itemWidth))
        }

        var leadingEdge = margin
        if let backTitles, !backTitles.isEmpty {
            // The room the title would have beside the back button and the
            // trailing items, before the leading items are counted.
            let leadingTotal = leadingWidths.reduce(0) { $0 + $1 + gap }
            let wanted = titleSize?.width ?? 0
            var chosen = backTitles[backTitles.count - 1]
            for candidate in backTitles {
                let backWidth = BarSizes.backIndicator + (candidate.isEmpty ? 0 : measure(candidate))
                let room = trailingEdge - (margin + backWidth + leadingTotal) - 2 * BarSizes.titleSpacing
                if wanted <= room || titleSize == nil {
                    chosen = candidate
                    break
                }
            }
            let backWidth = BarSizes.backIndicator + (chosen.isEmpty ? 0 : measure(chosen))
            result.back = (chosen, row(margin, backWidth))
            leadingEdge = margin + backWidth + gap
        }
        for itemWidth in leadingWidths {
            result.leading.append(row(leadingEdge, itemWidth))
            leadingEdge += itemWidth + gap
        }

        if let titleSize {
            let low = (result.leading.last?.maxX ?? result.back?.frame.maxX).map { $0 + BarSizes.titleSpacing } ?? margin
            let high = (result.trailing.last?.minX).map { $0 - BarSizes.titleSpacing } ?? width - margin
            let room = max(high - low, 0)
            let titleWidth = min(titleSize.width, room)
            var x = (width - titleWidth) / 2
            if x < low || x + titleWidth > high { x = low + (room - titleWidth) / 2 }
            result.title = row(x, titleWidth, titleSize.height)
        }
        return result
    }
}
