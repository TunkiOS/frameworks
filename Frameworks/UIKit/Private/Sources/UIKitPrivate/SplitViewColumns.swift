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

    /// The share of the width a primary column takes with nothing set.
    public static let defaultFraction: CGFloat = 0.25
    /// The narrowest and widest a side column is with no bounds set.
    public static let defaultMinimum: CGFloat = 180
    public static let defaultMaximum: CGFloat = 360

    /// The columns a style has, in order from the leading edge: two
    /// (primary, secondary) or three (with the supplementary between).
    public static func order(tripleColumn: Bool) -> [SplitColumn] {
        tripleColumn ? [.primary, .supplementary, .secondary] : [.primary, .secondary]
    }

    /// The width of a side column: the preferred width if set, else the
    /// preferred fraction (or the default one) of the whole width, kept within
    /// the minimum and maximum (or the defaults).
    public static func width(available: CGFloat, preferred: CGFloat, fraction: CGFloat,
                             minimum: CGFloat, maximum: CGFloat) -> CGFloat {
        let wanted = preferred >= 0 ? preferred : available * (fraction >= 0 ? fraction : defaultFraction)
        let low = minimum >= 0 ? minimum : defaultMinimum
        let high = maximum >= 0 ? maximum : defaultMaximum
        return min(max(wanted, low), max(high, low))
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

    /// The display mode (`UISplitViewControllerDisplayMode`) side by side
    /// columns amount to: secondary only (1) with no side column showing,
    /// one beside the secondary (2), or two (4).
    public static func displayMode(visibleSideColumns: Int) -> Int {
        switch visibleSideColumns {
        case 0: return 1
        case 1: return 2
        default: return 4
        }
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
