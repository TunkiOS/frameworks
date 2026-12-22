// A column browser's loaded columns and where they sit. Each loaded column
// lists the children of one parent: the first the root's, each next one the
// children of the single row selected in the column before. Selecting rows in
// a column drops every column to its right. The geometry places the columns
// side by side in equal slots, the title above each, rows from the top down.

/// One loaded column of a browser.
public struct BrowserColumn<Item> {
    /// The item whose children the column lists; nil for a browser that has no items.
    public var parent: Item?
    /// How many rows the column has.
    public var count: Int
    /// The selected rows, in increasing order.
    public var selection: [Int]

    /// Makes a column of rows with nothing selected.
    public init(parent: Item?, count: Int) {
        self.parent = parent
        self.count = count
        self.selection = []
    }
}

/// The loaded columns of a browser and their selections.
public struct BrowserColumns<Item> {
    /// The loaded columns, left to right.
    public var columns: [BrowserColumn<Item>] = []
    /// Whether the first column was ever loaded.
    public var isLoaded = false

    /// Makes a browser with nothing loaded.
    public init() {}

    /// The last loaded column, or -1 before the first is loaded.
    public var lastColumn: Int { columns.count - 1 }

    /// The rightmost column with a selected row, or -1.
    public var selectedColumn: Int { columns.lastIndex { !$0.selection.isEmpty } ?? -1 }

    /// Starts over with the first column alone, listing the root's children.
    public mutating func loadFirst(parent: Item?, count: Int) {
        columns = [BrowserColumn(parent: parent, count: count)]
        isLoaded = true
    }

    /// Whether a column is loaded.
    public func isLoaded(_ column: Int) -> Bool { columns.indices.contains(column) }

    /// Drops the columns to the right of one.
    public mutating func keep(through column: Int) {
        if columns.count > column + 1 { columns.removeSubrange((column + 1)...) }
    }

    /// Adds a column on the right listing a parent's children.
    public mutating func append(parent: Item?, count: Int) {
        columns.append(BrowserColumn(parent: parent, count: count))
    }

    /// Selects rows of a loaded column, those within its count, and drops the columns to its right; whether the column was loaded.
    @discardableResult
    public mutating func select(_ rows: [Int], inColumn column: Int) -> Bool {
        guard isLoaded(column) else { return false }
        keep(through: column)
        columns[column].selection = Array(Set(rows.filter { $0 >= 0 && $0 < columns[column].count })).sorted()
        return true
    }

    /// The row selected in a column: the first, or -1.
    public func selectedRow(inColumn column: Int) -> Int {
        isLoaded(column) ? (columns[column].selection.first ?? -1) : -1
    }

    /// The rows selected on the way to a column: the first selected row of each column before it, up to the first without one.
    public func path(toColumn column: Int) -> [Int] {
        var path: [Int] = []
        for index in 0..<min(column, columns.count) {
            guard let row = columns[index].selection.first else { break }
            path.append(row)
        }
        return path
    }

    /// The paths of the selected rows: the path to the rightmost column with a selection, then each row selected there.
    public var selectionPaths: [[Int]] {
        let column = selectedColumn
        guard column >= 0 else { return [] }
        let prefix = path(toColumn: column)
        return columns[column].selection.map { prefix + [$0] }
    }
}

/// Where a browser's columns, titles and rows sit, in a view that is not flipped.
public struct BrowserGeometry {
    /// The size of the browser.
    public var size: LayoutSize
    /// How many column slots share the width.
    public var visibleColumns: Int
    /// Whether the columns have titles above them.
    public var titled: Bool
    /// The first column that shows.
    public var firstVisibleColumn = 0
    /// The height of a title.
    public var titleHeight = 20.0
    /// The space between two columns, and between a column and its title.
    public var spacing = 2.0
    /// How far down from the top of a column of items its first row starts.
    public var itemRowInset = 5.0

    /// Makes the geometry of a browser.
    public init(size: LayoutSize, visibleColumns: Int, titled: Bool) {
        self.size = size
        self.visibleColumns = visibleColumns
        self.titled = titled
    }

    /// The width of a column's slot: the width shared among the slots, less the spaces between them.
    public var columnWidth: Double {
        let slots = Double(max(1, visibleColumns))
        return max(0, (size.width - spacing * (slots - 1)) / slots)
    }

    /// The height of a column: the browser's, less the title and its space when titled.
    public var columnHeight: Double { titled ? max(0, size.height - titleHeight - spacing) : size.height }

    /// A column's frame.
    public func frame(ofColumn column: Int) -> LayoutRect {
        LayoutRect(x: Double(column - firstVisibleColumn) * (columnWidth + spacing), y: 0, width: columnWidth, height: columnHeight)
    }

    /// The frame of a column's title, or an empty rectangle when untitled.
    public func titleFrame(ofColumn column: Int) -> LayoutRect {
        guard titled else { return LayoutRect(x: 0, y: 0, width: 0, height: 0) }
        let frame = self.frame(ofColumn: column)
        return LayoutRect(x: frame.minX, y: frame.maxY + spacing, width: frame.width, height: titleHeight)
    }

    /// A row's frame in a column of the count of rows: rows run down from the top, a column of items a little below it and one point narrower; a row past the end is empty at the top.
    public func frame(ofRow row: Int, inColumn column: Int, count: Int, rowHeight: Double, items: Bool) -> LayoutRect {
        let frame = self.frame(ofColumn: column)
        guard row >= 0, row < count else { return LayoutRect(x: frame.minX, y: frame.maxY, width: 0, height: 0) }
        let top = frame.maxY - (items ? itemRowInset : 0)
        return LayoutRect(x: frame.minX, y: top - rowHeight * Double(row + 1), width: frame.width - (items ? 1 : 0), height: rowHeight)
    }

    /// The column whose slot holds an x position, or -1.
    public func column(atX x: Double) -> Int {
        guard x >= 0 else { return -1 }
        let step = columnWidth + spacing
        let slot = Int((x / step).rounded(.down))
        guard x - Double(slot) * step < columnWidth else { return -1 }
        return slot + firstVisibleColumn
    }

    /// The width of a column holding content of a width: one point more, for its edge.
    public static func columnWidth(forContentWidth width: Double) -> Double { width + 1 }

    /// The width of the content of a column of a width.
    public static func contentWidth(forColumnWidth width: Double) -> Double { width - 1 }
}
