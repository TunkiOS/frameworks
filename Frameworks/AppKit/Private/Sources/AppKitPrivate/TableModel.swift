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

    /// Makes the geometry of a new table.
    public init() {}

    public static func == (a: TableGeometry, b: TableGeometry) -> Bool {
        a.rowHeight == b.rowHeight && a.spacing == b.spacing && a.rowCount == b.rowCount && a.columnWidths == b.columnWidths
    }

    /// How far apart row tops are.
    public var pitch: Double { max(rowHeight + spacing.height, 1) }

    /// The height of all the rows.
    public var rowsHeight: Double { Double(rowCount) * pitch }

    /// The top of a row; its height is the row height less the spacing's share, as rows are `pitch` apart.
    public func top(ofRow row: Int) -> Double { Double(row) * pitch }

    /// The row at a vertical position, or -1.
    public func row(atY y: Double) -> Int {
        guard y >= 0, y < rowsHeight else { return -1 }
        return min(rowCount - 1, Int(y / pitch))
    }

    /// The rows that overlap a vertical span: first row and count.
    public func rows(fromY top: Double, toY bottom: Double) -> (first: Int, count: Int) {
        guard rowCount > 0 else { return (0, 0) }
        let first = max(0, row(atY: max(top, 0)))
        var last = row(atY: bottom - 0.5)
        if last < 0 { last = rowCount - 1 }
        return first <= last ? (first, last - first + 1) : (0, 0)
    }

    /// The left edges and widths of the columns, laid out with the spacing between.
    public var columnSpans: [(x: Double, width: Double)] {
        var x = 0.0
        return columnWidths.map { width in
            defer { x += width + spacing.width }
            return (x, width)
        }
    }

    /// The column at a horizontal position, or -1.
    public func column(atX x: Double) -> Int {
        columnSpans.firstIndex { x >= $0.x && x < $0.x + $0.width + spacing.width } ?? -1
    }
}
