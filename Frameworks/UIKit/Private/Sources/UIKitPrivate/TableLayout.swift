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

    /// The path nearest to this one, which may be gone, among sections with the given numbers of rows: the same row,
    /// else the last of its section, else the last of the nearest section before that has rows, else the first of the
    /// next that has. Nil when there are no rows.
    public func nearest(in counts: [Int]) -> RowPath? {
        if counts.indices.contains(section), counts[section] > 0 { return RowPath(section: section, row: min(max(row, 0), counts[section] - 1)) }
        if let before = counts.indices.last(where: { $0 < section && counts[$0] > 0 }) { return RowPath(section: before, row: counts[before] - 1) }
        return counts.indices.first { $0 > section && counts[$0] > 0 }.map { RowPath(section: $0, row: 0) }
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
    /// The side margins of a table in a window that was given none, by its width as it came there, and of the cells of an
    /// inset grouped one.
    public static func sideMargin(width: CGFloat) -> CGFloat { width > 402 ? 20 : 16 }
    /// The side margins of the cells of an inset grouped table, and of its titles.
    ///
    /// QUIRK: 16 points however wide the table is where the safe area leaves out something at both of its sides; observed on
    /// Mac Catalyst 27.0 with a half to 300 points, pinned by `TableLayoutTests` and runTableSafeAreaTests.
    public static func rowSideMargin(tableWidth: CGFloat, betweenSafeAreas: Bool) -> CGFloat {
        betweenSafeAreas ? 16 : sideMargin(width: tableWidth)
    }
    /// What a row counts for until it is shown and measured: the least height of a list cell,
    /// `ListContentMinimumHeight`'s for a cell in the iPad idiom under Mac Catalyst.
    public static let unmeasuredRowHeight: CGFloat = 40.04
    /// The space a self-sized row keeps for its separator, below the cell's content.
    public static let separatorHeight: CGFloat = 1
    /// A header or footer view that has nothing to measure, in a plain table.
    public static let plainViewHeight: CGFloat = 28
    /// A plain table's header and footer where the delegate has no view to give.
    public static let emptyHeaderHeight: CGFloat = 20
    public static let emptyFooterHeight: CGFloat = 14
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

    /// What an unshown row counts for: its last measured height, else the estimate, else
    /// `unmeasuredRowHeight`.
    public static func placeholderHeight(measured: CGFloat?, estimate: CGFloat?) -> CGFloat {
        if let measured { return measured }
        if let estimate, estimate > 0 { return estimate }
        return unmeasuredRowHeight
    }

    /// The height of a header or footer view with labels of its own, or with nothing to measure.
    ///
    /// QUIRK: in a grouped table a header is 38 points for a text label and 14.5 more for a detail label, which only it shows,
    /// the first section's 17.5 more, and a footer 30; observed on Mac Catalyst 27.0 with views of the delegate's in two
    /// sections, pinned by `heightsBeforeMeasuring` and runHeaderLabelTests.
    public static func viewHeight(style: TableStyle, section: Int, header: Bool, hasLabels: Bool, hasDetail: Bool = false) -> CGFloat {
        guard style != .plain else { return plainViewHeight }
        guard hasLabels else { return groupedSpacer }
        guard header else { return 30 }
        return 38 + (section == 0 ? groupedSpacer : 0) + (hasDetail ? 14.5 : 0)
    }

    /// Where the labels of a header or footer view go down it, given their heights; the detail label is not shown without a
    /// place.
    ///
    /// QUIRK: observed on Mac Catalyst 27.0 with views of 28 to 90 points: the text is centred in a plain table and stands 5.5
    /// points over the bottom in a grouped one, 7 in a footer, and a detail label in a grouped header is 3.5 over the bottom,
    /// with the text where it is at the header's own height. Outside a table the text is 9.5 over the bottom; pinned by runHeaderLabelTests.
    public static func labelTops(style: TableStyle?, section: Int, header: Bool, height: CGFloat, text: CGFloat, detail: CGFloat?)
        -> (text: CGFloat, detail: CGFloat?) {
        guard let style else { return (height - 9.5 - text, nil) }
        guard style != .plain else { return (((height - text) / 2).rounded(.up), nil) }
        guard header else { return (height - 7 - text, nil) }
        guard let detail else { return (height - 5.5 - text, nil) }
        return (viewHeight(style: style, section: section, header: true, hasLabels: true) - 6 - text, height - 3.5 - detail)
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
        /// Whether the section has a header to show, whatever its height.
        public var hasHeader: Bool
        public var rowHeights: [CGFloat]
        public var footerHeight: CGFloat
        /// Space kept for something that is no row, by the row it is above; the row after the last for the end.
        public var gaps: [Int: CGFloat] = [:]

        public init(topPadding: CGFloat = 0, headerHeight: CGFloat = 0, hasHeader: Bool = false, rowHeights: [CGFloat], footerHeight: CGFloat = 0) {
            self.topPadding = topPadding
            self.headerHeight = headerHeight
            self.hasHeader = hasHeader
            self.rowHeights = rowHeights
            self.footerHeight = footerHeight
        }

        public var height: CGFloat { topPadding + headerHeight + rowHeights.reduce(0, +) + gapHeight(upTo: rowHeights.count) + footerHeight }

        /// The space kept above a row and all those before it.
        func gapHeight(upTo row: Int) -> CGFloat {
            gaps.isEmpty ? 0 : gaps.reduce(0) { $1.key <= row ? $0 + $1.value : $0 }
        }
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
    /// The space before and after the rows.
    public var rowMargins: RowMargins

    /// The space at the sides of an inset grouped table's rows.
    public struct RowMargins: Equatable, Sendable {
        public var left, right: CGFloat

        public init(left: CGFloat = 0, right: CGFloat = 0) { (self.left, self.right) = (left, right) }

        /// The side margins a table gives the cells in its rows, in a table of a width.
        ///
        /// QUIRK: 16 points, 20 in a table wider than 402, and 8 when the rows reach a side of the table; observed with
        /// margins of 0 to 100 points and widths of 300 to 460 on Mac Catalyst 27.0, pinned by `TableLayoutTests` and
        /// runInsetGroupedMarginTests.
        public func cellMargin(tableWidth: CGFloat, betweenSafeAreas: Bool = false) -> CGFloat {
            left == 0 || right == 0 ? 8 : TableMetrics.rowSideMargin(tableWidth: tableWidth, betweenSafeAreas: betweenSafeAreas)
        }
    }

    private var sectionTops: [CGFloat]

    public init(width: CGFloat, sections: [Section], tableHeaderHeight: CGFloat = 0, tableFooterHeight: CGFloat = 0,
                topPadding: CGFloat = 0, bottomPadding: CGFloat = 0, rowMargins: RowMargins = RowMargins()) {
        self.width = width
        self.sections = sections
        self.tableHeaderHeight = tableHeaderHeight
        self.tableFooterHeight = tableFooterHeight
        self.topPadding = topPadding
        self.bottomPadding = bottomPadding
        self.rowMargins = rowMargins
        var tops: [CGFloat] = []
        var y = tableHeaderHeight + topPadding
        for section in sections {
            tops.append(y)
            y += section.height
        }
        sectionTops = tops
    }

    /// A table of a style laid out with its standard spacing; `headerTopPadding` is the space
    /// above its headers, nil for that of a plain table and none in the others, and `rowMargins` are the sides of an inset grouped table's rows.
    public static func styled(_ style: TableStyle, width: CGFloat, sections: [Section],
                              tableHeaderHeight: CGFloat = 0, tableFooterHeight: CGFloat = 0,
                              headerTopPadding: CGFloat? = nil,
                              rowMargins: RowMargins = RowMargins()) -> TableLayout {
        var sections = sections
        var top: CGFloat = 0, bottom: CGFloat = 0
        switch style {
        case .plain:
            // QUIRK: a header that is given no height keeps the space above it; observed on Mac Catalyst 27.0, pinned by
            // groupedTableEnds.
            for index in sections.indices where sections[index].headerHeight > 0 || sections[index].hasHeader {
                sections[index].topPadding = headerTopPadding ?? TableMetrics.plainHeaderTopPadding
            }
        case .grouped, .insetGrouped:
            // QUIRK: a header or footer view of the table's, however low, takes the place of these, and so does a title or view
            // of the first section's that is given no height; observed with views of 0 to 50 points on Mac Catalyst 27.0,
            // pinned by groupedTableEnds.
            // QUIRK: the other styles have the space above a header that shows something too, where one is given; observed on
            // Mac Catalyst 27.0, pinned by groupedHeaderPadding and runHeaderPaddingTests.
            for index in sections.indices where sections[index].hasHeader { sections[index].topPadding = headerTopPadding ?? 0 }
            if let first = sections.first, first.headerHeight == 0, !first.hasHeader, tableHeaderHeight <= 0 { top = TableMetrics.groupedTopPadding }
            if !sections.isEmpty, tableFooterHeight <= 0 { bottom = TableMetrics.groupedBottomPadding }
        }
        return TableLayout(width: width, sections: sections, tableHeaderHeight: tableHeaderHeight,
                           tableFooterHeight: tableFooterHeight, topPadding: top, bottomPadding: bottom,
                           rowMargins: style == .insetGrouped ? rowMargins : RowMargins())
    }

    /// Keeps space above a row, or after the last one, for something that is no row, moving what is below it. Zero
    /// takes the space away.
    public mutating func setGap(_ height: CGFloat, above path: RowPath) {
        guard sections.indices.contains(path.section), path.row >= 0, path.row <= sections[path.section].rowHeights.count else { return }
        let change = height - (sections[path.section].gaps[path.row] ?? 0)
        sections[path.section].gaps[path.row] = height == 0 ? nil : height
        for section in sections.indices where section > path.section { sectionTops[section] += change }
    }

    /// The top of the space kept above a row, which is the row's own top when there is none.
    public func gapTop(above path: RowPath) -> CGFloat {
        guard sections.indices.contains(path.section) else { return 0 }
        let item = sections[path.section]
        return rowsTop(in: path.section) + item.rowHeights.prefix(path.row).reduce(0, +) + item.gapHeight(upTo: path.row - 1)
    }

    /// Where a section's rows start.
    func rowsTop(in section: Int) -> CGFloat { sectionTops[section] + sections[section].topPadding + sections[section].headerHeight }

    /// Gives a row its measured height, moving what is below it. Returns how much taller it became.
    @discardableResult
    public mutating func setRowHeight(_ height: CGFloat, at path: RowPath) -> CGFloat {
        guard sections.indices.contains(path.section), sections[path.section].rowHeights.indices.contains(path.row) else { return 0 }
        let change = height - sections[path.section].rowHeights[path.row]
        guard change != 0 else { return 0 }
        sections[path.section].rowHeights[path.row] = height
        // Rounded to a small binary fraction, so that estimates such as 40.04 leave no error behind once every row is measured.
        for section in sections.indices where section > path.section { sectionTops[section] = ((sectionTops[section] + change) * 4096).rounded() / 4096 }
        return change
    }

    /// The row after one, going on to the next section that has rows; the first row for nil.
    public func row(after path: RowPath?) -> RowPath? {
        if let path, path.row + 1 < numberOfRows(in: path.section) { return RowPath(section: path.section, row: path.row + 1) }
        return sections.indices.first { $0 > (path?.section ?? -1) && !sections[$0].rowHeights.isEmpty }.map { RowPath(section: $0, row: 0) }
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
        CGRect(x: 0, y: contentHeight - bottomPadding - tableFooterHeight, width: width, height: tableFooterHeight)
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
            + item.gapHeight(upTo: path.row)
        return CGRect(x: rowMargins.left, y: y, width: max(0, width - rowMargins.left - rowMargins.right), height: item.rowHeights[path.row])
    }

    /// The row under a point, if any.
    public func row(at point: CGPoint) -> RowPath? {
        guard point.x >= 0, point.x < width else { return nil }
        guard let section = sections.indices.last(where: { sectionTops[$0] <= point.y }) else { return nil }
        let item = sections[section]
        var y = sectionTops[section] + item.topPadding + item.headerHeight
        for (row, height) in item.rowHeights.enumerated() {
            y += item.gaps[row] ?? 0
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
                y += item.gaps[row] ?? 0
                if y < rect.maxY && y + height > rect.minY || (height == 0 && y >= rect.minY && y < rect.maxY) {
                    found.append(RowPath(section: section, row: row))
                }
                y += height
            }
        }
        return found
    }

    /// Where a row dragged so that its middle is at a height would go: the path it has once it is moved there.
    ///
    /// Within its section it takes the place of the row under it. In another section it goes before or after the row
    /// under it, by the half it is over, and over a header or footer at that end of the section's rows.
    public func moveTarget(of source: RowPath, toward y: CGFloat) -> RowPath {
        guard !sections.isEmpty else { return source }
        let section = sections.indices.last { sectionTops[$0] <= y } ?? 0
        let last = numberOfRows(in: section) - (section == source.section ? 1 : 0)
        if let under = row(at: CGPoint(x: width / 2, y: y)) {
            if section == source.section { return under }
            return RowPath(section: section, row: y < rect(forRow: under).midY ? under.row : under.row + 1)
        }
        let rowsTop = sectionTops[section] + sections[section].topPadding + sections[section].headerHeight
        return RowPath(section: section, row: y < rowsTop ? 0 : max(0, last))
    }

    /// How far something moves to make room for a row dragged from its place to another. A header counts as row -1
    /// of its section, a footer as the row after every other.
    public func moveOffset(of path: RowPath, moving source: RowPath, to target: RowPath) -> CGFloat {
        let height = rect(forRow: source).height
        // The row that would come after the dragged one, before anything moved.
        let next = target.section == source.section && target.row > source.row ? RowPath(section: target.section, row: target.row + 1) : target
        if path > source && path < next { return -height }
        if path < source && path >= next { return height }
        return 0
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
    ///
    /// QUIRK: a row at the top is below the header that floats there and one at the bottom above such a footer; in the other
    /// styles the first row of a section brings its header into view and the last one its footer. The middle counts neither.
    /// Observed with 120 scrolls in six tables on Mac Catalyst 27.0, pinned by scrollingLeavesRoomForHeaders.
    public func offset(toShow path: RowPath, position: TableScrollPosition, current: CGFloat, viewHeight: CGFloat,
                       insetTop: CGFloat, insetBottom: CGFloat, style: TableStyle = .plain) -> CGFloat {
        let row = rect(forRow: path), visible = viewHeight - insetTop - insetBottom
        var (above, below): (CGFloat, CGFloat) = (0, 0)
        if sections.indices.contains(path.section) {
            let section = sections[path.section]
            if style == .plain || path.row == 0 { above = section.headerHeight }
            if style == .plain || path.row == section.rowHeights.count - 1 { below = section.footerHeight }
        }
        let atTop = row.minY - above - insetTop, atBottom = row.maxY + below - viewHeight + insetBottom
        let target: CGFloat
        switch position {
        case .top: target = atTop
        case .middle: target = row.midY - insetTop - visible / 2
        case .bottom: target = atBottom
        case .none: target = atTop < current ? atTop : atBottom > current ? atBottom : current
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

    /// Where everything a cell draws at its sides goes.
    public struct Parts: Equatable, Sendable {
        public var content: CGRect
        /// The accessory view.
        public var accessoryView: CGRect?
        /// The disclosure indicator or checkmark.
        public var mark: CGRect?
        public var detailButton: CGRect?
        public var editControl: CGRect?
        public var reorderControl: CGRect?
        /// The line between an accessory and the reorder control.
        public var reorderLine: CGRect?

        /// The same parts of a cell that runs from right to left, in the whole of its bounds.
        public func mirrored(in whole: CGRect) -> Parts {
            func turned(_ rect: CGRect) -> CGRect {
                CGRect(x: whole.minX + whole.maxX - rect.maxX, y: rect.minY, width: rect.width, height: rect.height)
            }
            return Parts(content: turned(content), accessoryView: accessoryView.map(turned), mark: mark.map(turned),
                         detailButton: detailButton.map(turned), editControl: editControl.map(turned), reorderControl: reorderControl.map(turned),
                         reorderLine: reorderLine.map(turned))
        }
    }

    /// The width a checkmark or detail button is centred in.
    static let slotWidth: CGFloat = 24
    /// The space between a detail button's slot and a disclosure indicator.
    static let detailSpacing: CGFloat = 8
    /// How far past the cell's margin the content moves in while editing.
    public static let editingIndent: CGFloat = 24

    /// The parts of a cell.
    ///
    /// QUIRK: observed on Mac Catalyst 27.0 by giving cells alone and in tables each accessory type, an editing
    /// style and a reorder control, and reading the frames of what they add; pinned by `CellLayoutTests` and
    /// runTableAccessoryTests.
    /// - Parameters:
    ///   - accessoryType: the `UITableViewCellAccessoryType` value.
    ///   - accessoryViewSize: the size of the accessory view, which takes the standard accessory's place.
    ///   - margin: the space after the accessory: 8 points in a cell alone, 16 or the cell's own margin in a table.
    ///   - leadingMargin: the cell's margin where its content begins, 16 or more.
    ///   - reserved: the width at the trailing edge that the content leaves free.
    ///   - leadingReserved: the width at the leading edge that content which is not moved in leaves free.
    ///   - editControlSize: the size of the control at the leading edge, or nil for none.
    ///   - indents: whether the content moves in, with or without a control.
    ///   - reorderControlWidth: the width of the reorder control, or nil for none.
    public static func parts(in bounds: CGRect, accessoryType: Int, accessoryViewSize: CGSize?, margin: CGFloat,
                             leadingMargin: CGFloat = 16, reserved: CGFloat = 0, leadingReserved: CGFloat = 0, editControlSize: CGSize? = nil,
                             indents: Bool = false, reorderControlWidth: CGFloat? = nil) -> Parts {
        var parts = Parts(content: bounds)
        var trailing = bounds.maxX - margin
        var contentEnd = bounds.maxX - reserved
        func centred(_ size: CGSize, x: CGFloat) -> CGRect {
            CGRect(x: x, y: bounds.minY + (bounds.height - size.height) / 2, width: size.width, height: size.height)
        }
        if let width = reorderControlWidth {
            parts.reorderControl = CGRect(x: trailing - width, y: bounds.minY, width: width, height: bounds.height)
            trailing -= width
            contentEnd = trailing
            // QUIRK: a line stands between an accessory and the reorder control, 8 points from each; observed on Mac Catalyst
            // 27.0, pinned by `CellLayoutTests` and runEditedCellTests.
            if accessoryViewSize != nil || (1...4).contains(accessoryType) {
                parts.reorderLine = CGRect(x: trailing - 9, y: bounds.minY, width: 1, height: bounds.height)
                trailing -= 17
            }
        }
        let button = CGSize(width: 26, height: 26)
        if let size = accessoryViewSize {
            let frame = centred(size, x: trailing - size.width)
            parts.accessoryView = frame
            contentEnd = frame.minX
        } else {
            switch accessoryType {
            case 1, 2:
                let frame = centred(CGSize(width: 10.5, height: 14), x: trailing - 10.5)
                parts.mark = frame
                contentEnd = frame.minX
                if accessoryType == 2 {
                    contentEnd -= detailSpacing + slotWidth
                    parts.detailButton = centred(button, x: contentEnd + (slotWidth - button.width) / 2)
                }
            case 3:
                contentEnd = trailing - slotWidth
                parts.mark = centred(CGSize(width: 19, height: 18), x: contentEnd + (slotWidth - 19) / 2)
            case 4:
                contentEnd = trailing - slotWidth
                parts.detailButton = centred(button, x: contentEnd + (slotWidth - button.width) / 2)
            default: break
            }
        }
        var start = bounds.minX + leadingReserved
        if let size = editControlSize {
            parts.editControl = CGRect(x: bounds.minX + leadingMargin - 1, y: bounds.minY + ((bounds.height - 1 - size.height) / 2).rounded(.down),
                                       width: size.width, height: size.height)
        }
        if editControlSize != nil || indents { start = bounds.minX + leadingMargin + editingIndent }
        parts.content = CGRect(x: start, y: bounds.minY, width: max(0, contentEnd - start), height: bounds.height)
        return parts
    }
}
