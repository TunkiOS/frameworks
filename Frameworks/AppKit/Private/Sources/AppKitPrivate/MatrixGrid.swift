import Foundation

/// The cells of a matrix, row by row, with the grid's size, the size of its
/// cells and the space between them, and the selected and key positions.
/// The cells themselves are the caller's objects; the grid only orders them
/// and does the arithmetic of positions and frames.
public struct MatrixGrid<Cell: AnyObject> {
    /// The cells, row by row.
    public private(set) var cells: [Cell] = []
    /// The number of rows.
    public private(set) var rows = 0
    /// The number of columns.
    public private(set) var columns = 0
    /// The size of every cell.
    /// QUIRK: a new matrix's cells are 100 by 15; observed on macOS 27.0.1 with NSMatrix(), pinned by MatrixTests.
    public var cellSize = LayoutSize(width: 100, height: 15)
    /// The space between columns (width) and rows (height).
    public var spacing = LayoutSize(width: 1, height: 1)
    /// The selected row, or -1.
    public var selectedRow = -1
    /// The selected column, or -1.
    public var selectedColumn = -1
    /// The row of the cell the keyboard acts on, or -1.
    public var keyRow = -1
    /// The column of the cell the keyboard acts on, or -1.
    public var keyColumn = -1

    /// An empty grid.
    public init() {}

    // MARK: Positions

    /// The index in `cells` of the position, or nil outside the grid.
    public func index(row: Int, column: Int) -> Int? {
        guard row >= 0, row < rows, column >= 0, column < columns else { return nil }
        let index = row * columns + column
        return cells.indices.contains(index) ? index : nil
    }

    /// The row and column of an index in `cells`.
    public func position(of index: Int) -> (row: Int, column: Int) {
        (index / max(columns, 1), index % max(columns, 1))
    }

    /// The cell at the position, or nil outside the grid.
    public func cell(row: Int, column: Int) -> Cell? { index(row: row, column: column).map { cells[$0] } }

    /// The index of this very cell, or nil if the grid does not hold it.
    public func index(of cell: Cell) -> Int? { cells.firstIndex { $0 === cell } }

    /// The index of the selected cell, or nil.
    public var selectedIndex: Int? { index(row: selectedRow, column: selectedColumn) }

    /// The index of the key cell, or nil.
    public var keyIndex: Int? { index(row: keyRow, column: keyColumn) }

    /// Selects the cell at the index, which becomes the key cell too, or
    /// selects nothing for nil.
    public mutating func select(_ index: Int?) {
        if let index {
            (selectedRow, selectedColumn) = position(of: index)
            (keyRow, keyColumn) = (selectedRow, selectedColumn)
        } else {
            (selectedRow, selectedColumn) = (-1, -1)
        }
    }

    /// Makes the cell at the index the key cell.
    public mutating func setKey(_ index: Int) { (keyRow, keyColumn) = position(of: index) }

    // MARK: Changing the grid

    /// Resizes the grid. The cells keep their row-by-row order: the first
    /// ones fill the new shape row by row, new ones fill what is left, and
    /// any beyond the new size are dropped. Nothing is selected afterwards;
    /// the key cell keeps its position while it is still in the grid.
    /// QUIRK: renewing a matrix's rows and columns leaves it with no selection, whatever was selected; observed on macOS 27.0.1 with renewRows:columns:, pinned by MatrixTests.
    /// QUIRK: renewing keeps the cells in order rather than in place (3 by 3 renewed to 4 by 4 puts the cell from row 1, column 0 at row 0, column 3), and keeps the key cell's row and column when they are still inside; observed on macOS 27.0.1 with renewRows:columns:, printing the matrix after each change, pinned by MatrixGridTests.
    public mutating func renew(rows newRows: Int, columns newColumns: Int, make: () -> Cell?) {
        let (newRows, newColumns) = (max(newRows, 0), max(newColumns, 0))
        let count = newRows * newColumns
        var renewed = Array(cells.prefix(count))
        while renewed.count < count, let made = make() { renewed.append(made) }
        (cells, rows, columns) = (renewed, newRows, newColumns)
        select(nil)
        if keyIndex == nil { (keyRow, keyColumn) = (-1, -1) }
    }

    /// Puts the cell at the position; false outside the grid.
    @discardableResult
    public mutating func put(_ cell: Cell, row: Int, column: Int) -> Bool {
        guard let index = index(row: row, column: column) else { return false }
        cells[index] = cell
        return true
    }

    /// Inserts a row at `row` (clamped to the grid) of the given cells,
    /// made ones filling the columns they leave. A grid with no columns
    /// takes as many as there are given cells, at least one.
    /// Returns the cells inserted.
    @discardableResult
    public mutating func insertRow(_ row: Int, cells given: [Cell], make: () -> Cell?) -> [Cell] {
        if columns == 0 { columns = max(given.count, 1) }
        let row = min(max(row, 0), rows)
        let inserted = (0..<columns).compactMap { column in column < given.count ? given[column] : make() }
        cells.insert(contentsOf: inserted, at: min(row * columns, cells.count))
        rows += 1
        if selectedRow >= row { selectedRow += 1 }
        if keyRow >= row { keyRow += 1 }
        return inserted
    }

    /// Inserts a column at `column` (clamped to the grid) of the given cells
    /// top to bottom, made ones filling the rows they leave. A grid with no
    /// rows takes as many as there are given cells, at least one.
    /// Returns the cells inserted.
    @discardableResult
    public mutating func insertColumn(_ column: Int, cells given: [Cell], make: () -> Cell?) -> [Cell] {
        if rows == 0 { rows = max(given.count, 1) }
        let column = min(max(column, 0), columns)
        var renewed: [Cell] = []
        var inserted: [Cell] = []
        for row in 0..<rows {
            for old in 0...columns {
                if old == column, let new = row < given.count ? given[row] : make() {
                    renewed.append(new)
                    inserted.append(new)
                }
                if old < columns, let kept = cell(row: row, column: old) { renewed.append(kept) }
            }
        }
        cells = renewed
        columns += 1
        if selectedColumn >= column { selectedColumn += 1 }
        if keyColumn >= column { keyColumn += 1 }
        return inserted
    }

    /// Removes a row. Returns whether the selected cell went with it, which
    /// leaves nothing selected. A key cell in or below the row moves up one
    /// row, staying in the first.
    /// QUIRK: removing the key cell's row makes the cell above it the key cell, or the one that moves into the first row; observed on macOS 27.0.1 with removeRow:, printing the matrix after each change, pinned by MatrixGridTests.
    @discardableResult
    public mutating func removeRow(_ row: Int) -> Bool {
        guard row >= 0, row < rows else { return false }
        cells.removeSubrange(min(row * columns, cells.count)..<min((row + 1) * columns, cells.count))
        rows -= 1
        if keyRow >= row { keyRow = max(keyRow - 1, 0) }
        if keyIndex == nil { (keyRow, keyColumn) = (-1, -1) }
        if selectedRow == row {
            select(nil)
            return true
        }
        if selectedRow > row { selectedRow -= 1 }
        return false
    }

    /// Removes a column; the rows stay even when no column is left.
    /// Returns whether the selected cell went with it, which leaves nothing
    /// selected. A key cell in or right of the column moves left one column,
    /// staying in the first.
    /// QUIRK: removing a matrix's last column leaves its number of rows as it was; observed on macOS 27.0.1 with removeColumn:, pinned by MatrixTests.
    @discardableResult
    public mutating func removeColumn(_ column: Int) -> Bool {
        guard column >= 0, column < columns else { return false }
        for row in (0..<rows).reversed() where row * columns + column < cells.count { cells.remove(at: row * columns + column) }
        columns -= 1
        if keyColumn >= column { keyColumn = max(keyColumn - 1, 0) }
        if keyIndex == nil { (keyRow, keyColumn) = (-1, -1) }
        if selectedColumn == column {
            select(nil)
            return true
        }
        if selectedColumn > column { selectedColumn -= 1 }
        return false
    }

    /// Puts the cells in a new order, keeping the grid's shape; the selection
    /// follows its cell.
    public mutating func reorder(by areInIncreasingOrder: (Cell, Cell) -> Bool) {
        let selected = selectedIndex.map { cells[$0] }
        cells.sort(by: areInIncreasingOrder)
        if let selected, let index = index(of: selected) { select(index) }
    }

    // MARK: Geometry

    /// The size of all the cells with the spaces between them.
    public var contentSize: LayoutSize {
        LayoutSize(width: Double(columns) * cellSize.width + Double(max(columns - 1, 0)) * spacing.width,
                   height: Double(rows) * cellSize.height + Double(max(rows - 1, 0)) * spacing.height)
    }

    /// The size a matrix takes to fit its cells: the content size rounded up
    /// to whole points.
    /// QUIRK: sizeToCells rounds a size of 93.5 by 67 up to 94 by 67; observed on macOS 27.0.1 with NSMatrix, pinned by MatrixTests.
    public var fittingSize: LayoutSize {
        let size = contentSize
        return LayoutSize(width: size.width.rounded(.up), height: size.height.rounded(.up))
    }

    /// Grows or shrinks the cells so that the grid fills the bounds.
    public mutating func fitCells(to bounds: LayoutSize) {
        guard rows > 0, columns > 0 else { return }
        let width = (bounds.width - Double(columns - 1) * spacing.width) / Double(columns)
        let height = (bounds.height - Double(rows - 1) * spacing.height) / Double(rows)
        cellSize = LayoutSize(width: max(width, 0), height: max(height, 0))
    }

    /// The frame of the cell at the position, in a grid whose first row is at
    /// the lowest y (a matrix is flipped).
    public func frame(row: Int, column: Int) -> LayoutRect {
        LayoutRect(x: Double(column) * (cellSize.width + spacing.width),
                   y: Double(row) * (cellSize.height + spacing.height),
                   width: cellSize.width, height: cellSize.height)
    }

    /// The position of the cell under the point, or nil for a point outside
    /// the grid or in a space between cells.
    public func location(x: Double, y: Double) -> (row: Int, column: Int)? {
        let strideX = cellSize.width + spacing.width
        let strideY = cellSize.height + spacing.height
        guard strideX > 0, strideY > 0, x >= 0, y >= 0 else { return nil }
        let column = Int(x / strideX), row = Int(y / strideY)
        guard index(row: row, column: column) != nil, frame(row: row, column: column).contains(x: x, y: y) else { return nil }
        return (row, column)
    }
}
