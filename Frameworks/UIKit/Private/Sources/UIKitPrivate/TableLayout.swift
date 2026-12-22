import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// A table's place for a row: its section, and its row in the section.
public struct RowPath: Hashable, Comparable, Sendable {
    public var section: Int
    public var row: Int

    public init(section: Int, row: Int) {
        self.section = section
        self.row = row
    }

    public static func < (lhs: RowPath, rhs: RowPath) -> Bool {
        (lhs.section, lhs.row) < (rhs.section, rhs.row)
    }
}

/// The three looks of a table, which differ in their standard heights and spacing.
public enum TableStyle: Int, Sendable {
    case plain
    case grouped
    case insetGrouped
}

/// The standard measurements of a table, in points, as the system's UIKit lays one out on Mac Catalyst.
///
/// QUIRK: the values were observed on Mac Catalyst 27.0 by laying out tables of each style with and
/// without header titles and reading the rectangles of their rows, sections, headers and footers;
/// pinned by `TableLayoutTests`.
public enum TableMetrics {
    /// A row whose height is left automatic.
    public static let rowHeight: CGFloat = 44
    /// A header or footer that shows a title.
    public static let titleHeight: CGFloat = 40.5
    /// The space a plain table leaves above each section header.
    public static let plainHeaderTopPadding: CGFloat = 22
    /// A grouped table's header or footer with no title, between sections.
    public static let groupedSpacer: CGFloat = 17.5
    /// The space above a grouped table's first section when it has no header.
    public static let groupedTopPadding: CGFloat = 35
    /// The space below a grouped table's last section.
    public static let groupedBottomPadding: CGFloat = 20
    /// The margin either side of an inset grouped table's rows.
    public static let insetGroupedMargin: CGFloat = 8
    /// The value that leaves a height to the table, `UITableViewAutomaticDimension`.
    public static let automatic: CGFloat = -1

    /// The height of a section's header: the delegate's or the table's when not automatic, else the
    /// style's standard, which depends on whether there is a title (or a view) to show.
    public static func headerHeight(style: TableStyle, section: Int, given: CGFloat?, hasContent: Bool) -> CGFloat {
        if let given, given >= 0 { return given }
        if hasContent { return titleHeight }
        switch style {
        case .plain: return 0
        case .grouped, .insetGrouped: return section == 0 ? 0 : groupedSpacer
        }
    }

    /// The height of a section's footer, in the same way.
    public static func footerHeight(style: TableStyle, given: CGFloat?, hasContent: Bool) -> CGFloat {
        if let given, given >= 0 { return given }
        if hasContent { return titleHeight }
        switch style {
        case .plain: return 0
        case .grouped, .insetGrouped: return groupedSpacer
        }
    }

    /// The height of a row: the given one, else the estimate, else the standard one.
    public static func rowHeight(given: CGFloat?, estimate: CGFloat?) -> CGFloat {
        if let given, given >= 0 { return given }
        if let estimate, estimate > 0 { return estimate }
        return rowHeight
    }
}

/// The vertical arrangement of a table: a header view, the sections with their header, rows and
/// footer, and a footer view, stacked from the top.
public struct TableLayout: Equatable, Sendable {
    /// One section's heights.
    public struct Section: Equatable, Sendable {
        /// Space above the header that belongs to the section.
        public var topPadding: CGFloat
        public var headerHeight: CGFloat
        public var rowHeights: [CGFloat]
        public var footerHeight: CGFloat

        public init(topPadding: CGFloat = 0, headerHeight: CGFloat = 0, rowHeights: [CGFloat], footerHeight: CGFloat = 0) {
            self.topPadding = topPadding
            self.headerHeight = headerHeight
            self.rowHeights = rowHeights
            self.footerHeight = footerHeight
        }

        public var height: CGFloat { topPadding + headerHeight + rowHeights.reduce(0, +) + footerHeight }
    }

    public var width: CGFloat
    public var sections: [Section]
    /// The height of the table's header view, above the sections.
    public var tableHeaderHeight: CGFloat
    /// The height of the table's footer view, below the sections.
    public var tableFooterHeight: CGFloat
    /// Space between the header view and the first section, and after the last section.
    public var topPadding: CGFloat
    public var bottomPadding: CGFloat
    /// The margin either side of the rows.
    public var rowInset: CGFloat

    private var sectionTops: [CGFloat]

    public init(width: CGFloat, sections: [Section], tableHeaderHeight: CGFloat = 0, tableFooterHeight: CGFloat = 0,
                topPadding: CGFloat = 0, bottomPadding: CGFloat = 0, rowInset: CGFloat = 0) {
        self.width = width
        self.sections = sections
        self.tableHeaderHeight = tableHeaderHeight
        self.tableFooterHeight = tableFooterHeight
        self.topPadding = topPadding
        self.bottomPadding = bottomPadding
        self.rowInset = rowInset
        var tops: [CGFloat] = []
        var y = tableHeaderHeight + topPadding
        for section in sections {
            tops.append(y)
            y += section.height
        }
        sectionTops = tops
    }

    /// A table of a style laid out with its standard spacing; `headerTopPadding` replaces the space a
    /// plain table leaves above its headers.
    public static func styled(_ style: TableStyle, width: CGFloat, sections: [Section],
                              tableHeaderHeight: CGFloat = 0, tableFooterHeight: CGFloat = 0,
                              headerTopPadding: CGFloat = TableMetrics.plainHeaderTopPadding) -> TableLayout {
        var sections = sections
        var top: CGFloat = 0, bottom: CGFloat = 0, inset: CGFloat = 0
        switch style {
        case .plain:
            for index in sections.indices where sections[index].headerHeight > 0 {
                sections[index].topPadding = headerTopPadding
            }
        case .grouped, .insetGrouped:
            if let first = sections.first, first.headerHeight == 0 { top = TableMetrics.groupedTopPadding }
            if !sections.isEmpty { bottom = TableMetrics.groupedBottomPadding }
            if style == .insetGrouped { inset = TableMetrics.insetGroupedMargin }
        }
        return TableLayout(width: width, sections: sections, tableHeaderHeight: tableHeaderHeight,
                           tableFooterHeight: tableFooterHeight, topPadding: top, bottomPadding: bottom, rowInset: inset)
    }

    /// The height of everything.
    public var contentHeight: CGFloat {
        (sectionTops.last.map { $0 + sections[sections.count - 1].height } ?? tableHeaderHeight + topPadding)
            + bottomPadding + tableFooterHeight
    }

    public var numberOfSections: Int { sections.count }

    public func numberOfRows(in section: Int) -> Int {
        sections.indices.contains(section) ? sections[section].rowHeights.count : 0
    }

    /// The table's header view's rectangle.
    public var tableHeaderRect: CGRect { CGRect(x: 0, y: 0, width: width, height: tableHeaderHeight) }

    /// The table's footer view's rectangle.
    public var tableFooterRect: CGRect {
        CGRect(x: 0, y: contentHeight - tableFooterHeight, width: width, height: tableFooterHeight)
    }

    /// A section's rectangle, padding, header and footer included; empty for one that is not there.
    public func rect(forSection section: Int) -> CGRect {
        guard sections.indices.contains(section) else { return .zero }
        return CGRect(x: 0, y: sectionTops[section], width: width, height: sections[section].height)
    }

    /// A section header's rectangle.
    public func rect(forHeaderIn section: Int) -> CGRect {
        guard sections.indices.contains(section) else { return .zero }
        let item = sections[section]
        return CGRect(x: 0, y: sectionTops[section] + item.topPadding, width: width, height: item.headerHeight)
    }

    /// A section footer's rectangle.
    public func rect(forFooterIn section: Int) -> CGRect {
        guard sections.indices.contains(section) else { return .zero }
        let item = sections[section]
        return CGRect(x: 0, y: sectionTops[section] + item.height - item.footerHeight, width: width, height: item.footerHeight)
    }

    /// A row's rectangle; empty for one that is not there.
    public func rect(forRow path: RowPath) -> CGRect {
        guard sections.indices.contains(path.section) else { return .zero }
        let item = sections[path.section]
        guard item.rowHeights.indices.contains(path.row) else { return .zero }
        let y = sectionTops[path.section] + item.topPadding + item.headerHeight + item.rowHeights[..<path.row].reduce(0, +)
        return CGRect(x: rowInset, y: y, width: width - rowInset * 2, height: item.rowHeights[path.row])
    }

    /// The row under a point, if any.
    public func row(at point: CGPoint) -> RowPath? {
        guard point.x >= 0, point.x < width else { return nil }
        guard let section = sections.indices.last(where: { sectionTops[$0] <= point.y }) else { return nil }
        let item = sections[section]
        var y = sectionTops[section] + item.topPadding + item.headerHeight
        for (row, height) in item.rowHeights.enumerated() {
            if point.y >= y && point.y < y + height { return RowPath(section: section, row: row) }
            y += height
        }
        return nil
    }

    /// The rows whose rectangles meet a rectangle, in order.
    public func rows(in rect: CGRect) -> [RowPath] {
        var found: [RowPath] = []
        for (section, item) in sections.enumerated() {
            let top = sectionTops[section]
            guard top < rect.maxY, top + item.height > rect.minY else { continue }
            var y = top + item.topPadding + item.headerHeight
            for (row, height) in item.rowHeights.enumerated() {
                if y < rect.maxY && y + height > rect.minY || (height == 0 && y >= rect.minY && y < rect.maxY) {
                    found.append(RowPath(section: section, row: row))
                }
                y += height
            }
        }
        return found
    }

    /// The sections whose rectangles meet a rectangle.
    public func sections(in rect: CGRect) -> [Int] {
        sections.indices.filter { sectionTops[$0] < rect.maxY && sectionTops[$0] + sections[$0].height > rect.minY }
    }

    /// Where a plain table shows a section's header while the visible part starts at `top`: pinned to it
    /// while the section passes under it, pushed up by the section's end.
    public func floatingHeaderRect(in section: Int, visibleTop top: CGFloat) -> CGRect {
        var header = rect(forHeaderIn: section)
        let sectionRect = rect(forSection: section)
        let end = sectionRect.maxY - sections[section].footerHeight
        header.origin.y = min(max(header.minY, top), max(header.minY, end - header.height))
        return header
    }

    /// The offset of the content that puts a row at a position in a visible part of `viewHeight`
    /// points, with `insetTop` and `insetBottom` of it covered: its top at the top, its middle in the
    /// middle, its bottom at the bottom, or (for `none`) as little scrolling as shows it.
    public func offset(toShow path: RowPath, position: TableScrollPosition, current: CGFloat,
                       viewHeight: CGFloat, insetTop: CGFloat, insetBottom: CGFloat) -> CGFloat {
        let row = rect(forRow: path)
        let visible = viewHeight - insetTop - insetBottom
        var target: CGFloat
        switch position {
        case .top: target = row.minY - insetTop
        case .middle: target = row.midY - insetTop - visible / 2
        case .bottom: target = row.maxY - viewHeight + insetBottom
        case .none:
            if row.minY < current + insetTop {
                target = row.minY - insetTop
            } else if row.maxY > current + viewHeight - insetBottom {
                target = row.maxY - viewHeight + insetBottom
            } else {
                target = current
            }
        }
        let low = -insetTop, high = max(low, contentHeight + insetBottom - viewHeight)
        return min(max(target, low), high)
    }
}

/// Where scrolling to a row puts it.
public enum TableScrollPosition: Int, Sendable {
    case none, top, middle, bottom
}

/// Where a table cell puts its content view and accessory.
///
/// QUIRK: the widths were observed on Mac Catalyst 27.0 by giving a 320-point cell each accessory type,
/// and an accessory view, and reading its content view's frame; pinned by `CellLayoutTests`.
public enum CellLayout {
    /// The space between an accessory view and the cell's trailing edge.
    public static let accessoryMargin: CGFloat = 8

    /// How much of the cell a standard accessory takes, by its `UITableViewCellAccessoryType` value.
    public static func accessoryWidth(type: Int) -> CGFloat {
        switch type {
        case 1: return 18.5
        case 2: return 50.5
        case 3, 4: return 32
        default: return 0
        }
    }

    /// The content view's frame and the accessory view's, if there is one, in a cell's bounds.
    public static func frames(in bounds: CGRect, accessoryType: Int, accessoryViewSize: CGSize?) -> (content: CGRect, accessory: CGRect?) {
        if let size = accessoryViewSize {
            let x = bounds.maxX - accessoryMargin - size.width
            let accessory = CGRect(x: x, y: bounds.minY + (bounds.height - size.height) / 2, width: size.width, height: size.height)
            return (CGRect(x: bounds.minX, y: bounds.minY, width: max(0, x - bounds.minX), height: bounds.height), accessory)
        }
        let width = max(0, bounds.width - accessoryWidth(type: accessoryType))
        return (CGRect(x: bounds.minX, y: bounds.minY, width: width, height: bounds.height), nil)
    }
}
