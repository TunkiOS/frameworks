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
    /// The least room beside the secondary column's least width that a side column is kept to.
    static let narrowestKept: CGFloat = 180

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
        return room >= narrowestKept ? min(width, room) : min(width, available)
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

    /// The line between two columns that are beside each other.
    public static let separator: CGFloat = 1

    /// A column's width when there is room, and the narrowest it gets before it is hidden.
    public struct Want: Equatable, Sendable {
        public var width: CGFloat
        public var least: CGFloat

        /// The least width is the minimum the program sets, or else the one the system's column has; a column that wants less
        /// has that.
        public init(width: CGFloat, minimum: CGFloat, automatic: CGFloat) {
            self.width = width
            least = min(width, minimum >= 0 ? minimum : automatic)
        }
    }

    /// The narrowest a column gets with no minimum set: the primary beside the secondary alone and the inspector, the
    /// primary of three columns, the supplementary and the secondary.
    public static let columnMinimum: CGFloat = 312, narrowPrimaryMinimum: CGFloat = 188, supplementaryMinimum: CGFloat = 340,
                      secondaryMinimum: CGFloat = 448

    /// The narrowest a column gets with no minimum set.
    public static func automaticMinimum(_ column: SplitColumn, tripleColumn: Bool) -> CGFloat {
        switch column {
        case .primary: return tripleColumn ? narrowPrimaryMinimum : columnMinimum
        case .supplementary: return supplementaryMinimum
        case .inspector: return columnMinimum
        case .secondary, .compact: return secondaryMinimum
        }
    }

    /// Which columns are beside the secondary one, and how wide each is.
    public struct Room: Equatable, Sendable {
        /// The side columns there is room for.
        public var beside: Set<SplitColumn> = []
        /// Whether the inspector has room too; one that has none covers the secondary column.
        public var inspectorFits = false
        /// The widths of the columns that have room.
        public var widths: [SplitColumn: CGFloat] = [:]

        public init() {}
    }

    /// Shares a width between the columns.
    ///
    /// Columns that do not all have their least width go one after the other: the primary, the supplementary and the
    /// inspector. What is left over the least widths goes to the primary first, then to the supplementary and then to the
    /// inspector, until each has the width it wants, and after that to the secondary. The values were found on Mac Catalyst
    /// 27.0 by laying split views out in every width around those where one of them changes.
    ///
    /// - Parameters:
    ///   - wanted: the columns that are to show other than the secondary one.
    ///   - secondaryLeast: the narrowest the secondary column gets.
    public static func room(for wanted: [SplitColumn: Want], secondaryLeast: CGFloat = secondaryMinimum, available: CGFloat) -> Room {
        var room = Room()
        let sides = [SplitColumn.primary, .supplementary].filter { wanted[$0] != nil }
        func needed(_ columns: [SplitColumn]) -> CGFloat {
            columns.reduce(secondaryLeast + (columns.contains(.supplementary) ? separator : 0)) { $0 + (wanted[$1]?.least ?? 0) }
        }
        let inspector: [SplitColumn] = wanted[.inspector] == nil ? [] : [.inspector]
        // No side column is beside a secondary one in less than this, however narrow it may get.
        let fitting = available < secondaryLeast + columnMinimum ? nil
            : sides.indices.first { available >= needed(Array(sides[$0...]) + inspector) }
        let beside = fitting.map { Array(sides[$0...]) } ?? []
        room.beside = Set(beside)
        room.inspectorFits = !inspector.isEmpty && available >= needed(beside + inspector)
        let columns = beside + (room.inspectorFits ? inspector : [])
        var left = available - needed(columns)
        for column in columns {
            guard let want = wanted[column] else { continue }
            let more = min(max(left, 0), want.width - want.least)
            room.widths[column] = want.least + more
            left -= more
        }
        return room
    }

    /// Where the columns beside each other go, and what of the secondary and the supplementary one another column covers.
    ///
    /// A primary column that looks like a sidebar floats over the one beside it, which goes on under it and has it out of its
    /// safe area; so does an inspector over the secondary one.
    ///
    /// - Parameters:
    ///   - beside: the side columns beside the secondary one.
    ///   - inspector: whether the inspector is beside it too.
    ///   - floats: whether the primary column looks like a sidebar.
    public static func frames(beside: Set<SplitColumn>, inspector: Bool, widths: [SplitColumn: CGFloat], floats: Bool,
                              bounds: CGRect) -> (frames: [SplitColumn: CGRect], covered: [SplitColumn: (leading: CGFloat, trailing: CGFloat)]) {
        var frames: [SplitColumn: CGRect] = [:], covered: [SplitColumn: (leading: CGFloat, trailing: CGFloat)] = [:]
        var x = bounds.minX, under: CGFloat = 0
        for column in [SplitColumn.primary, .supplementary] where beside.contains(column) {
            let width = min(widths[column] ?? 0, bounds.maxX - x - under)
            frames[column] = CGRect(x: x, y: bounds.minY, width: under + width, height: bounds.height)
            covered[column] = (under, 0)
            if column == .primary, floats {
                under = width
            } else {
                x = min(x + under + width + separator, bounds.maxX)
                under = 0
            }
        }
        frames[.secondary] = CGRect(x: x, y: bounds.minY, width: bounds.maxX - x, height: bounds.height)
        covered[.secondary] = (under, inspector ? widths[.inspector] ?? 0 : 0)
        return (frames, covered)
    }

    /// The frames of side columns over the secondary one, from the leading edge. A primary column is over the supplementary
    /// one too, which goes on under it when both are over the secondary.
    public static func overlaidFrames(_ over: [SplitColumn], widths: [SplitColumn: CGFloat], bounds: CGRect) -> [SplitColumn: CGRect] {
        var result: [SplitColumn: CGRect] = [:], width: CGFloat = 0
        for column in over {
            width = min(width + (widths[column] ?? 0), bounds.width)
            result[column] = CGRect(x: bounds.minX, y: bounds.minY, width: width, height: bounds.height)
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

    /// The inspector's width with nothing set, as the system's on Mac Catalyst 27.0.
    public static let inspectorWidth: CGFloat = 364

    /// The width an inspector wants: the preferred one if set, else the preferred fraction of the whole width, else
    /// the default one, within the minimum and maximum that are set.
    public static func inspectorWidth(available: CGFloat, preferred: CGFloat, fraction: CGFloat, minimum: CGFloat, maximum: CGFloat) -> CGFloat {
        var width = preferred >= 0 ? preferred : fraction >= 0 ? available * fraction : inspectorWidth
        if maximum >= 0 { width = min(width, maximum) }
        if minimum >= 0 { width = max(width, minimum) }
        return min(width, available)
    }

    /// The columns stacked on the navigation stack of a collapsed split view
    /// to show a column: those before it in order, then it.
    public static func collapsedStack(toShow column: SplitColumn, tripleColumn: Bool) -> [SplitColumn] {
        let columns = order(tripleColumn: tripleColumn)
        guard let index = columns.firstIndex(of: column) else { return [] }
        return Array(columns[...index])
    }
}
