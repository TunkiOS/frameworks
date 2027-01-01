import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// A split view controller's columns. The raw values are those of
/// `UISplitViewControllerColumn`.
public enum SplitColumn: Int, Sendable, CaseIterable {
    case primary = 0
    case supplementary = 1
    case secondary = 2
    case compact = 3
    case inspector = 4
}

/// How a split view's columns are laid out, side by side when it is wide
/// enough and stacked on one navigation stack when it is not.
public enum SplitViewColumns {
    /// The value a width property holds when the split view is to choose.
    public static let automaticDimension = -CGFloat(Float.greatestFiniteMagnitude)

    /// The widths of the side columns with nothing set, as the system's on Mac Catalyst 27.0 in the pad idiom: the
    /// primary beside the secondary alone, the primary of three columns, and the supplementary.
    public static let primaryWidth: CGFloat = 416
    public static let narrowPrimaryWidth: CGFloat = 286
    public static let supplementaryWidth: CGFloat = 340
    /// The narrowest a side column gets to make room for an inspector with no minimum set.
    public static let defaultMinimum: CGFloat = 180

    /// The columns a style has, in order from the leading edge: two
    /// (primary, secondary) or three (with the supplementary between).
    public static func order(tripleColumn: Bool) -> [SplitColumn] {
        tripleColumn ? [.primary, .supplementary, .secondary] : [.primary, .secondary]
    }

    /// The width of a side column: the preferred width if set, else the preferred fraction of the whole width, else the
    /// default one, within the minimum and maximum that are set.
    ///
    /// It leaves the secondary column its least width as far as the whole width has room for both; no width set counts
    /// over that.
    public static func width(_ column: SplitColumn, tripleColumn: Bool, available: CGFloat, preferred: CGFloat, fraction: CGFloat,
                             minimum: CGFloat, maximum: CGFloat) -> CGFloat {
        let width = wantedWidth(column, tripleColumn: tripleColumn, available: available, preferred: preferred, fraction: fraction,
                                minimum: minimum, maximum: maximum)
        let room = available - secondaryMinimum
        return room >= defaultMinimum ? min(width, room) : min(width, available)
    }

    /// The width a side column would have with no end of room for the others.
    public static func wantedWidth(_ column: SplitColumn, tripleColumn: Bool, available: CGFloat, preferred: CGFloat, fraction: CGFloat,
                                   minimum: CGFloat, maximum: CGFloat) -> CGFloat {
        let automatic = column == .supplementary ? supplementaryWidth : tripleColumn ? narrowPrimaryWidth : primaryWidth
        var width = preferred >= 0 ? preferred : fraction >= 0 ? available * fraction : automatic
        if maximum >= 0 { width = min(width, maximum) }
        if minimum >= 0 { width = max(width, minimum) }
        return width
    }

    /// The size a split view wants when the program gives none: 620 by 680 points for the secondary column, and beside
    /// it each other column that has a controller, whether it shows or not.
    ///
    /// The values are the system's on Mac Catalyst 27.0, where a supplementary column adds a point to its width.
    ///
    /// - Parameters:
    ///   - sides: the widths wanted for the columns other than the secondary one that have a controller.
    ///   - secondary: the secondary column's preferred width, negative when that is not set.
    ///   - secondaryMinimum: the narrowest the secondary column gets, negative when that is not set.
    public static func wantedSize(sides: [SplitColumn: CGFloat], secondary: CGFloat, secondaryMinimum: CGFloat) -> CGSize {
        let content = max(secondary >= 0 ? secondary : 620, secondaryMinimum)
        let beside = sides.reduce(0) { $0 + $1.value + ($1.key == .supplementary ? 1 : 0) }
        return CGSize(width: content + beside, height: 680)
    }

    /// The frames of the visible columns, side by side from `x`: each side
    /// column its width (no more than its share of what is left), the last
    /// one the rest.
    public static func frames(visible: [SplitColumn], widths: [SplitColumn: CGFloat], bounds: CGRect) -> [SplitColumn: CGRect] {
        var result: [SplitColumn: CGRect] = [:]
        var x = bounds.minX
        for (index, column) in visible.enumerated() {
            let remaining = max(bounds.maxX - x, 0)
            let w = index == visible.count - 1 ? remaining
                : min(widths[column] ?? 0, remaining / CGFloat(visible.count - index))
            result[column] = CGRect(x: x, y: bounds.minY, width: w, height: bounds.height)
            x += w
        }
        return result
    }

    /// The display mode (`UISplitViewControllerDisplayMode`) the side columns that show amount to: secondary only (1)
    /// with none, one beside the secondary (2) or two (4), or with any of them over it, one (3) or two (5).
    public static func displayMode(visibleSideColumns: Int, over: Bool = false) -> Int {
        switch visibleSideColumns {
        case 0: return 1
        case 1: return over ? 3 : 2
        default: return over ? 5 : 4
        }
    }

    /// The line a supplementary column has beside it.
    public static let separator: CGFloat = 1
    /// The narrowest a primary column gets beside the others, and the narrowest split view that has one of two columns
    /// beside the secondary.
    public static let tiledPrimaryMinimum: CGFloat = 188, tilingWidth: CGFloat = 760

    /// The side columns there is room for beside the secondary one; the supplementary goes before the primary.
    ///
    /// The widths are the system's on Mac Catalyst 27.0, where those a program asks for make no difference.
    ///
    /// - Parameter wanted: the side columns that are to show.
    public static func tiled(_ wanted: Set<SplitColumn>, available: CGFloat) -> Set<SplitColumn> {
        let supplementary = supplementaryWidth + separator + secondaryMinimum
        guard wanted.contains(.supplementary) else { return available >= tilingWidth ? wanted.intersection([.primary]) : [] }
        if available < supplementary { return [] }
        return available < supplementary + tiledPrimaryMinimum ? [.supplementary] : wanted
    }

    /// The width of a primary column beside a supplementary one: what those two leave of the whole.
    public static func primaryWidth(_ wanted: CGFloat, besideSupplementary supplementary: CGFloat, available: CGFloat) -> CGFloat {
        min(wanted, max(tiledPrimaryMinimum, available - secondaryMinimum - separator - supplementary))
    }

    /// The frames of side columns over the secondary one, from the leading edge, each beside the one before it. A primary
    /// column alone is over a supplementary one too.
    public static func overlaidFrames(_ over: [SplitColumn], widths: [SplitColumn: CGFloat], bounds: CGRect) -> [SplitColumn: CGRect] {
        var result: [SplitColumn: CGRect] = [:], x = bounds.minX
        for column in over {
            let width = min(widths[column] ?? 0, bounds.maxX - x)
            result[column] = CGRect(x: x, y: bounds.minY, width: width, height: bounds.height)
            x += width
        }
        return result
    }

    /// The side columns a preferred display mode hides: secondary only hides
    /// both; one beside or over the secondary hides the supplementary's
    /// partner (the primary, for a triple column style); the others none.
    public static func hiddenColumns(preferredDisplayMode: Int, tripleColumn: Bool) -> Set<SplitColumn> {
        switch preferredDisplayMode {
        case 1: return [.primary, .supplementary]
        case 2, 3: return tripleColumn ? [.primary] : []
        default: return []
        }
    }

    // MARK: The inspector

    /// The inspector's width with nothing set, and the narrowest it leaves the secondary column, as the system's on
    /// Mac Catalyst 27.0.
    public static let inspectorWidth: CGFloat = 364
    public static let secondaryMinimum: CGFloat = 448

    /// How an inspector column shares the width with the others.
    public struct InspectorPlacement: Equatable, Sendable {
        public var width: CGFloat
        /// Whether it covers the secondary column, which has no room to give.
        public var overlays: Bool
        /// The width left to the side columns together, nil when they have to be hidden.
        public var sides: CGFloat?
    }

    /// The width an inspector wants: the preferred one if set, else the preferred fraction of the whole width, else
    /// the default one, within the minimum and maximum that are set.
    public static func inspectorWidth(available: CGFloat, preferred: CGFloat, fraction: CGFloat, minimum: CGFloat, maximum: CGFloat) -> CGFloat {
        var width = preferred >= 0 ? preferred : fraction >= 0 ? available * fraction : inspectorWidth
        if maximum >= 0 { width = min(width, maximum) }
        if minimum >= 0 { width = max(width, minimum) }
        return min(width, available)
    }

    /// Makes room for an inspector: first by narrowing the side columns, then by hiding them, then by narrowing the
    /// inspector, and when its minimum still does not fit, by laying it over the secondary column.
    ///
    /// - Parameters:
    ///   - sides: the width of the visible side columns together, and the least they can have.
    ///   - minimum: the narrowest the inspector gets, negative when that is not set.
    ///   - secondaryMinimum: the narrowest the secondary column gets, negative when that is not set.
    public static func placeInspector(available: CGFloat, sides: CGFloat, minimumSides: CGFloat, wanted: CGFloat, minimum: CGFloat,
                                      secondaryMinimum: CGFloat) -> InspectorPlacement {
        let secondary = secondaryMinimum >= 0 ? secondaryMinimum : Self.secondaryMinimum
        let left = available - secondary - wanted
        if left >= minimumSides { return InspectorPlacement(width: wanted, overlays: false, sides: min(sides, left)) }
        let room = available - secondary
        guard room >= (minimum >= 0 ? minimum : min(wanted, defaultMinimum)) else { return InspectorPlacement(width: wanted, overlays: true, sides: nil) }
        return InspectorPlacement(width: min(wanted, room), overlays: false, sides: nil)
    }

    /// The columns stacked on the navigation stack of a collapsed split view
    /// to show a column: those before it in order, then it.
    public static func collapsedStack(toShow column: SplitColumn, tripleColumn: Bool) -> [SplitColumn] {
        let columns = order(tripleColumn: tripleColumn)
        guard let index = columns.firstIndex(of: column) else { return [] }
        return Array(columns[...index])
    }
}
