import Foundation

/// The selected rows of a table and the rules that change them.
public struct TableSelection: Equatable {
    /// The selected rows in the order they were added.
    public private(set) var rows: [Int] = []
    /// Whether more than one row may be clicked into the selection.
    public var allowsMultiple = false
    /// Whether the selection may be cleared by a click or by deselecting all.
    public var allowsEmpty = true

    /// Makes an empty selection.
    public init() {}

    /// The row the table reports as selected: the last one added, or -1.
    public var last: Int { rows.last ?? -1 }

    /// Whether a row is selected.
    public func contains(_ row: Int) -> Bool { rows.contains(row) }

    /// Selects rows; rows outside the table are left out. Without extending, the old selection goes.
    ///
    /// QUIRK: a table that allows one selected row still takes a set of several given to `selectRowIndexes:byExtendingSelection:` whole, and reports the last as the selected row; only clicks are held to one; observed on macOS 27.0.1 through NSTableView.selectedRowIndexes, pinned by TableTests.
    public mutating func select(_ newRows: [Int], extending: Bool, rowCount: Int) {
        var result = extending ? rows : []
        for row in newRows where row >= 0 && row < rowCount && !result.contains(row) { result.append(row) }
        rows = result
    }

    /// Takes a row out of the selection.
    public mutating func deselect(_ row: Int) { rows.removeAll { $0 == row } }

    /// Clears the selection unless the table needs one; whether it did.
    @discardableResult
    public mutating func deselectAll() -> Bool {
        guard allowsEmpty else { return false }
        rows = []
        return true
    }

    /// Selects every row if several may be selected.
    public mutating func selectAll(rowCount: Int) {
        if allowsMultiple { rows = Array(0..<rowCount) }
    }

    /// Drops the rows that no longer exist.
    public mutating func clip(to rowCount: Int) { rows.removeAll { $0 >= rowCount } }

    /// What a click on a row does. A plain click selects only that row; with the command key the row is toggled, with shift the rows from the anchor to it are selected. Several selected rows need `allowsMultiple`.
    public mutating func click(row: Int, command: Bool, shift: Bool, anchor: Int) {
        if command && allowsMultiple {
            if contains(row) { deselect(row) } else { rows.append(row) }
        } else if shift && allowsMultiple && anchor >= 0 {
            rows = Array(min(anchor, row)...max(anchor, row))
        } else {
            rows = [row]
        }
    }
}

/// Where the rows and columns of a table lie, from its row height, its spacing and the columns' widths.
public struct TableGeometry: Equatable {
    /// The height of a row, without the spacing.
    public var rowHeight: Double = 24
    /// The space between columns and between rows.
    public var spacing: (width: Double, height: Double) = (17, 0)
    /// The number of rows.
    public var rowCount = 0
    /// The widths of the visible columns.
    public var columnWidths: [Double] = []
    /// Each row's top, when the rows have heights of their own; empty when every row has the standard height.
    public private(set) var rowTops: [Double] = []
    /// The height of all the rows when they have heights of their own.
    private var measuredHeight = 0.0

    /// Makes the geometry of a new table.
    public init() {}

    public static func == (a: TableGeometry, b: TableGeometry) -> Bool {
        a.rowHeight == b.rowHeight && a.spacing == b.spacing && a.rowCount == b.rowCount && a.columnWidths == b.columnWidths
            && a.rowTops == b.rowTops
    }

    /// How far apart row tops are when rows have the standard height: the row height and the spacing, at least 1.
    public var pitch: Double { max(rowHeight + spacing.height, 1) }

    /// Gives each row the height `height` returns for it (with the spacing added), or the standard height where it returns nil or a value that is not a finite, non-negative number; with no function every row has the standard height.
    public mutating func measure(rowCount: Int, height: ((Int) -> Double?)?) {
        self.rowCount = rowCount
        guard let height else {
            rowTops = []
            measuredHeight = 0
            return
        }
        var tops: [Double] = []
        tops.reserveCapacity(rowCount)
        var y = 0.0
        for row in 0..<rowCount {
            tops.append(y)
            if let value = height(row), value.isFinite, value >= 0 {
                y += max(1, value + spacing.height)
            } else {
                y += pitch
            }
        }
        rowTops = tops
        measuredHeight = y
    }

    /// The height of all the rows.
    public var rowsHeight: Double { rowTops.isEmpty ? Double(rowCount) * pitch : measuredHeight }

    /// The top of a row.
    public func top(ofRow row: Int) -> Double {
        rowTops.isEmpty ? Double(row) * pitch : rowTops.indices.contains(row) ? rowTops[row] : 0
    }

    /// The height of a row, its share of the spacing included.
    public func height(ofRow row: Int) -> Double {
        guard !rowTops.isEmpty else { return pitch }
        let next = row + 1 < rowTops.count ? rowTops[row + 1] : rowsHeight
        return next - top(ofRow: row)
    }

    /// The row at a vertical position, or -1.
    public func row(atY y: Double) -> Int {
        guard y >= 0, y < rowsHeight, rowCount > 0 else { return -1 }
        if rowTops.isEmpty { return min(rowCount - 1, Int(y / pitch)) }
        var low = 0, high = rowTops.count - 1
        while low < high {
            let middle = (low + high + 1) / 2
            if rowTops[middle] <= y { low = middle } else { high = middle - 1 }
        }
        return low
    }

    /// The rows that overlap a vertical span: first row and count.
    public func rows(fromY top: Double, toY bottom: Double) -> (first: Int, count: Int) {
        guard rowCount > 0 else { return (0, 0) }
        let first = max(0, row(atY: max(top, 0)))
        var last = row(atY: bottom - 0.5)
        if last < 0 { last = rowCount - 1 }
        return first <= last ? (first, last - first + 1) : (0, 0)
    }

    /// The left edges and widths of the columns; each column's width takes in the spacing after it.
    public var columnSpans: [(x: Double, width: Double)] {
        var x = 0.0
        return columnWidths.map { width in
            defer { x += width + spacing.width }
            return (x, width + spacing.width)
        }
    }

    /// The width of all the columns, spacing included.
    public var columnsWidth: Double { columnWidths.reduce(0) { $0 + $1 + spacing.width } }

    /// The column at a horizontal position, or -1.
    public func column(atX x: Double) -> Int {
        columnSpans.firstIndex { x >= $0.x && x < $0.x + $0.width } ?? -1
    }

    /// The columns that overlap a horizontal span: first column and count.
    public func columns(fromX left: Double, toX right: Double) -> (first: Int, count: Int) {
        guard right > left else { return (0, 0) }
        let spans = columnSpans
        let overlaps = { (span: (x: Double, width: Double)) in span.x + span.width > left && span.x < right }
        guard let first = spans.firstIndex(where: overlaps), let last = spans.lastIndex(where: overlaps) else { return (0, 0) }
        return (first, last - first + 1)
    }

    /// The rectangle of a row, as wide as the columns or `minimumWidth`, whichever is more.
    public func rect(ofRow row: Int, minimumWidth: Double) -> LayoutRect {
        guard row >= 0, row < rowCount else { return .zero }
        return LayoutRect(x: 0, y: top(ofRow: row), width: max(minimumWidth, columnsWidth), height: height(ofRow: row))
    }

    /// The frame of the cell at a visible column and a row: inside the column by half the spacing on the left and as wide as the column, and inside the row by half the spacing above and below. `indentation` moves an outline's cells right. Column -1 is a cell that spans the row.
    ///
    /// QUIRK: the half of the spacing that moves a cell right is rounded down, and a cell that spans the row is inset by it on both sides; observed on macOS 27.0.1 through NSTableView.frameOfCell(atColumn:row:) with 17 points across (x 8, not 8.5), pinned by TableTests.
    public func cellFrame(column: Int, row: Int, rowWidth: Double, indentation: Double = 0) -> LayoutRect {
        guard row >= 0, row < rowCount else { return .zero }
        let top = top(ofRow: row), height = height(ofRow: row)
        let inset = (spacing.width / 2).rounded(.down)
        if column == -1 {
            return LayoutRect(x: inset, y: top, width: max(0, rowWidth - spacing.width), height: height)
        }
        guard columnWidths.indices.contains(column) else { return .zero }
        let span = columnSpans[column]
        return LayoutRect(x: span.x + inset + indentation, y: top + spacing.height / 2,
                          width: max(0, columnWidths[column] - indentation), height: max(0, height - spacing.height))
    }
}

/// A column as the table's width is shared out: its width, limits and whether it follows the table's width.
public struct ColumnSizing: Equatable {
    /// The width.
    public var width: Double
    /// The least width.
    public var minWidth: Double
    /// The greatest width.
    public var maxWidth: Double
    /// Whether the column changes width with the table.
    public var autoresizes: Bool

    /// Makes a column's sizing.
    public init(width: Double, minWidth: Double, maxWidth: Double, autoresizes: Bool) {
        self.width = width
        self.minWidth = minWidth
        self.maxWidth = maxWidth
        self.autoresizes = autoresizes
    }

    /// The columns' widths once the difference between `available` and their width (spacing included) is shared out as the autoresizing style asks: uniform (1) shares it among the columns that autoresize; first column only (5) gives it to the first; the others give it to the last column that autoresizes, or the last. Style 0 changes nothing; each width stays inside its limits.
    public static func fit(_ columns: [ColumnSizing], spacing: Double, available: Double, style: Int) -> [Double] {
        var widths = columns.map(\.width)
        guard style != 0, !columns.isEmpty else { return widths }
        var extra = available - columns.reduce(0) { $0 + $1.width + spacing }
        guard abs(extra) > 0.5 else { return widths }
        let resizable = columns.indices.filter { columns[$0].autoresizes }
        let targets = style == 1 && !resizable.isEmpty ? resizable : style == 5 ? [0] : [resizable.last ?? columns.count - 1]
        for (step, index) in targets.enumerated() {
            let share = extra / Double(targets.count - step)
            let column = columns[index]
            let width = max(column.minWidth, min(column.maxWidth, column.width + share))
            extra -= width - column.width
            widths[index] = width
        }
        return widths
    }

    /// The width of the last column once it fills what the others leave of `available`, inside its limits.
    public static func lastColumnFilling(_ columns: [ColumnSizing], spacing: Double, available: Double) -> Double? {
        guard let last = columns.last else { return nil }
        let others = columns.dropLast().reduce(0) { $0 + $1.width + spacing }
        return max(last.minWidth, min(last.maxWidth, available - others - spacing))
    }
}

/// What a click on a column's header does to a table's sort.
public enum TableHeaderSort {
    /// Whether the click reverses the table's first sort, which already sorts by the key the column's prototype sorts by; otherwise the prototype becomes the sort.
    public static func reverses(currentKey: String?, prototypeKey: String?) -> Bool {
        currentKey != nil && currentKey == prototypeKey
    }
}

/// The parts of a table's header and its cells.
public enum TableHeaderLayout {
    /// The height of a table's header view, and of the corner view beside it.
    ///
    /// QUIRK: a new table's header view is 28 points high, and its corner view is an _NSCornerView 17 wide and 28 high; observed on macOS 27.0.1 through NSTableView.headerView and cornerView, pinned by TableTests.
    public static let height = 28.0
    /// The width of the corner view.
    public static let cornerWidth = 17.0
    /// The size of the sort indicator when no image is set.
    public static let indicatorSide = 9.0

    /// Where a header cell draws its sort indicator: at the right, its size the image's or 9 by 9, and nothing when the cell is too small to hold it.
    ///
    /// QUIRK: a header cell with no indicator image still reports a 9 by 9 rectangle 8 points in from the right and centered up and down (rounded); observed on macOS 27.0.1 through NSTableHeaderCell.sortIndicatorRect(forBounds:) giving (83, 6, 9, 9) for (0, 0, 100, 20), pinned by TableTests.
    public static func sortIndicatorRect(forBounds rect: LayoutRect, imageSize: LayoutSize?) -> LayoutRect {
        let size = imageSize ?? LayoutSize(width: indicatorSide, height: indicatorSide)
        guard size.width + 8 <= rect.width, size.height <= rect.height else { return .zero }
        return LayoutRect(x: rect.maxX - size.width - 8, y: (rect.midY - size.height / 2).rounded(), width: size.width, height: size.height)
    }

    /// Where a header cell draws its title: 4 points in from the left, up to the indicator (or the right edge) less 4.
    public static func titleRect(forBounds rect: LayoutRect, indicator: LayoutRect?) -> LayoutRect {
        let right = indicator.map { $0.width > 0 ? $0.minX : rect.maxX } ?? rect.maxX
        return LayoutRect(x: rect.minX + 4, y: rect.minY, width: max(0, right - rect.minX - 8), height: rect.height)
    }
}

/// How a table's row view shows its contents against the selection.
public enum TableRowStyle {
    /// Whether the contents of a row are drawn as on an emphasized selection: the row is selected, emphasized and its highlight style is not none (-1).
    public static func interiorIsEmphasized(selected: Bool, emphasized: Bool, highlightStyle: Int) -> Bool {
        selected && emphasized && highlightStyle != -1
    }
}
