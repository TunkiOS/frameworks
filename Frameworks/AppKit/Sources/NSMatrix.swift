#if os(macOS)
import AppKitPrivate
import Foundation

// A matrix is a grid of cells of one size, row by row, that a click selects
// in: in radio mode one cell is on at a time, in list mode cells highlight
// as they are chosen, in highlight and track mode the chosen cell is turned
// on. A matrix sends its action (or the selected cell's own) when the click
// ends, and its double action on a double click. The grid's arithmetic lives
// in AppKitPrivate's MatrixGrid.

/// A matrix's grid, kept in an object of its own.
final class MatrixStore {
    var grid = MatrixGrid<NSCell>()
}

@objc @implementation
extension NSMatrix {
    @nonobjc private let matrixStore = MatrixStore()
    private var matrixMode = NSMatrix.Mode.radioModeMatrix
    private var matrixPrototype: NSCell?
    private var matrixCellClass: AnyClass = NSActionCell.self
    private var matrixEmptySelection = false
    private var matrixSelectionByRect = true
    private var matrixAutosizes = false
    /// Whether tab moves between cells, or nil until it is set.
    @nonobjc private var matrixTabTraverses: Bool?
    private var matrixDrawsBackground = false
    private var matrixDrawsCellBackground = false
    private var matrixBackground = NSColor.controlColor
    private var matrixCellBackground: NSColor? = NSColor.controlColor
    private var matrixDoubleAction: Selector?
    private var matrixAutoscroll = false
    private var matrixRecalculates = false
    @nonobjc private var matrixToolTips: [ObjectIdentifier: String] = [:]
    /// The cell a click is following, by index.
    @nonobjc private var matrixPressed: Int?
    private var matrixMouseFlags = 0

    /// Makes an empty radio matrix.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setUp()
    }

    /// Makes an empty radio matrix with an empty frame.
    @objc override init() {
        super.init()
        setUp()
    }

    /// Makes a matrix from an archive: its mode and settings, its cells
    /// row by row, and, in radio mode, the selection its cells' states give.
    /// QUIRK: only a radio matrix comes back with a selection, the first cell that is on or else its first cell, whatever the archive names as selected; every mode keeps its cells' states. A missing NSMatrixFlags means a track matrix, and missing sizes are zero. Observed on macOS 27.0.1 by unarchiving matrices and hand-made archives, pinned by MatrixTests.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUp()
        let flags = MatrixFlags(rawValue: UInt32(truncatingIfNeeded: coder.decodeInt64(forKey: "NSMatrixFlags")))
        matrixMode = NSMatrix.Mode(rawValue: flags.mode.rawValue) ?? .trackModeMatrix
        matrixEmptySelection = flags.allowsEmptySelection
        matrixAutoscroll = flags.autoscroll
        matrixSelectionByRect = flags.selectionByRect
        matrixDrawsCellBackground = flags.drawsCellBackground
        matrixDrawsBackground = flags.drawsBackground
        matrixTabTraverses = flags.tabKeyTraversesCells
        let grid = matrixStore
        grid.grid.cellSize = LayoutSize(coder.decodeSize(forKey: "NSCellSize"))
        grid.grid.spacing = LayoutSize(coder.decodeSize(forKey: "NSIntercellSpacing"))
        matrixPrototype = coder.decodeObject(forKey: "NSProtoCell") as? NSCell
        if let name = coder.decodeObject(forKey: "NSCellClass") as? String, let kind = NSClassFromString(name) { matrixCellClass = kind }
        if let color = coder.decodeObject(forKey: "NSBackgroundColor") as? NSColor { matrixBackground = color }
        matrixCellBackground = coder.decodeObject(forKey: "NSCellBackgroundColor") as? NSColor
        matrixDoubleAction = (coder.decodeObject(forKey: "NSDoubleAction") as? String).map { NSSelectorFromString($0) }
        // The archived cells fill the grid row by row; new cells fill any
        // places they leave, and any beyond the grid are dropped.
        var archived = ((coder.decodeObject(forKey: "NSCells") as? [Any]) ?? []).compactMap { $0 as? NSCell }.makeIterator()
        grid.grid.renew(rows: coder.decodeInteger(forKey: "NSNumRows"), columns: coder.decodeInteger(forKey: "NSNumCols")) { archived.next() ?? newCell() }
        for cell in grid.grid.cells { cell.controlView = self }
        if matrixMode == .radioModeMatrix { selectInitially() }
        // Autosizing is turned on last, so the archived cell size stands.
        matrixAutosizes = flags.autosizesCells
    }

    /// Writes the cells, their sizes and colors, the packed settings and the selection.
    @objc(encodeWithCoder:) open override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        let flags = MatrixFlags(mode: MatrixSelectionMode(rawValue: matrixMode.rawValue) ?? .track, allowsEmptySelection: matrixEmptySelection,
                                autoscroll: matrixAutoscroll, selectionByRect: matrixSelectionByRect, drawsCellBackground: matrixDrawsCellBackground,
                                drawsBackground: matrixDrawsBackground, autosizesCells: matrixAutosizes, tabKeyTraversesCells: matrixTabTraverses)
        coder.encodeFlags(flags.rawValue, forKey: "NSMatrixFlags")
        coder.encode(numberOfRows, forKey: "NSNumRows")
        coder.encode(numberOfColumns, forKey: "NSNumCols")
        coder.encode(cells, forKey: "NSCells")
        coder.encode(cellSize, forKey: "NSCellSize")
        coder.encode(intercellSpacing, forKey: "NSIntercellSpacing")
        // QUIRK: a matrix, whose cell is nil, is archived with an NSActionCell marked as one to discard, and with both the prototype and the cell class, whichever it has not written as nothing; observed on macOS 27.0.1.
        if cell == nil { coder.encode(NSActionCell(), forKey: "NSCell") }
        coder.encode(true, forKey: "NSCellIsDiscardable")
        coder.encode(matrixPrototype, forKey: "NSProtoCell")
        coder.encode(matrixPrototype == nil ? NSStringFromClass(matrixCellClass) : nil, forKey: "NSCellClass")
        coder.encode(matrixBackground, forKey: "NSBackgroundColor")
        coder.encodePresent(matrixCellBackground, forKey: "NSCellBackgroundColor")
        coder.encodePresent(matrixDoubleAction.map(NSStringFromSelector), forKey: "NSDoubleAction")
        coder.encodePresent(selectedCell(), forKey: "NSSelectedCell")
        // QUIRK: in every mode the selected row and column are each written only when not 0, so -1 for no selection is; observed on macOS 27.0.1.
        if selectedRow != 0 { coder.encode(selectedRow, forKey: "NSSelectedRow") }
        if selectedColumn != 0 { coder.encode(selectedColumn, forKey: "NSSelectedCol") }
    }

    /// A matrix's cells are its grid's: it keeps no cell of its own, and new cells are of its class's cell class.
    /// QUIRK: NSMatrix's class cell class is NSActionCell but a matrix's cell is nil; observed on macOS 27.0.1, pinned by MatrixTests.
    @nonobjc private final func setUp() {
        cell = nil
        if let kind = Swift.type(of: self).cellClass { matrixCellClass = kind }
    }

    /// Makes a matrix of copies of the prototype, its cells at the prototype's size, and selects as the mode wants.
    /// QUIRK: the prototype is kept as a copy, and the cells take the prototype's cell size; observed on macOS 27.0.1, pinned by MatrixTests.
    @objc(initWithFrame:mode:prototype:numberOfRows:numberOfColumns:)
    init(frame frameRect: NSRect, mode aMode: NSMatrix.Mode, prototype cell: NSCell, numberOfRows rowsHigh: Int, numberOfColumns colsWide: Int) {
        super.init(frame: frameRect)
        setUp()
        matrixMode = aMode
        matrixPrototype = cell.copy() as? NSCell
        let size = cell.cellSize
        if size.width > 0, size.height > 0 { matrixStore.grid.cellSize = LayoutSize(size) }
        renewRows(rowsHigh, columns: colsWide)
    }

    /// Makes a matrix of new cells of the class, an action cell for nil, and selects as the mode wants.
    @objc(initWithFrame:mode:cellClass:numberOfRows:numberOfColumns:)
    init(frame frameRect: NSRect, mode aMode: NSMatrix.Mode, cellClass factoryId: AnyClass?, numberOfRows rowsHigh: Int, numberOfColumns colsWide: Int) {
        super.init(frame: frameRect)
        setUp()
        matrixMode = aMode
        if let factoryId { matrixCellClass = factoryId }
        renewRows(rowsHigh, columns: colsWide)
    }

    // MARK: Cells

    /// The class of new cells.
    @objc var cellClass: AnyClass {
        get { matrixCellClass }
        set { matrixCellClass = newValue }
    }
    /// The cell new cells copy, kept as a copy of its own.
    @objc var prototype: NSCell? {
        get { matrixPrototype }
        set { matrixPrototype = newValue?.copy() as? NSCell }
    }

    /// A new cell: a copy of the prototype, or one of the cell class.
    @objc(makeCellAtRow:column:) func makeCell(atRow row: Int, column col: Int) -> NSCell {
        let made: NSCell
        if let matrixPrototype, let copy = matrixPrototype.copy() as? NSCell {
            made = copy
        } else if let kind = matrixCellClass as? NSObject.Type, let fresh = kind.init() as? NSCell {
            made = fresh
        } else {
            made = NSActionCell()
        }
        made.controlView = self
        return made
    }

    /// A new cell for the grid.
    @nonobjc private final func newCell() -> NSCell? { makeCell(atRow: 0, column: 0) }

    /// The cells, row by row.
    @objc var cells: [NSCell] { matrixStore.grid.cells }
    /// The number of rows.
    @objc var numberOfRows: Int { matrixStore.grid.rows }
    /// The number of columns.
    @objc var numberOfColumns: Int { matrixStore.grid.columns }

    /// The number of rows and columns.
    @objc(getNumberOfRows:columns:) func getNumberOfRows(_ rowCount: UnsafeMutablePointer<Int>?, columns colCount: UnsafeMutablePointer<Int>?) {
        rowCount?.pointee = matrixStore.grid.rows
        colCount?.pointee = matrixStore.grid.columns
    }

    /// The cell at the position.
    @objc(cellAtRow:column:) func cell(atRow row: Int, column col: Int) -> NSCell? { matrixStore.grid.cell(row: row, column: col) }
    /// The first cell with the tag.
    @objc(cellWithTag:) func cell(withTag tag: Int) -> NSCell? { matrixStore.grid.cells.first { $0.tag == tag } }

    /// The frame of the cell at the position.
    @objc(cellFrameAtRow:column:) func cellFrame(atRow row: Int, column col: Int) -> NSRect { matrixStore.grid.frame(row: row, column: col).rect }

    /// The position of the cell.
    @objc(getRow:column:ofCell:) func getRow(_ row: UnsafeMutablePointer<Int>, column col: UnsafeMutablePointer<Int>, of cell: NSCell) -> Bool {
        guard let index = matrixStore.grid.index(of: cell) else { return false }
        (row.pointee, col.pointee) = matrixStore.grid.position(of: index)
        return true
    }

    /// The position under the point.
    /// QUIRK: a point between or outside cells answers no and sets both to -1; observed on macOS 27.0.1, pinned by MatrixTests.
    @objc(getRow:column:forPoint:) func getRow(_ row: UnsafeMutablePointer<Int>, column col: UnsafeMutablePointer<Int>, for point: NSPoint) -> Bool {
        guard let found = matrixStore.grid.location(x: Double(point.x), y: Double(point.y)) else {
            (row.pointee, col.pointee) = (-1, -1)
            return false
        }
        (row.pointee, col.pointee) = found
        return true
    }

    /// Replaces the cell at the position.
    @objc(putCell:atRow:column:) func putCell(_ newCell: NSCell, atRow row: Int, column col: Int) {
        guard matrixStore.grid.put(newCell, row: row, column: col) else { return }
        newCell.controlView = self
        needsDisplay = true
    }

    /// Resizes the grid, keeping the cells in row-by-row order; every cell is turned off and a radio matrix that must have a cell on turns its first on.
    /// QUIRK: after renewRows:columns: nothing is selected and no cell is on, except the first cell of a radio matrix without empty selection; observed on macOS 27.0.1, pinned by MatrixTests.
    @objc(renewRows:columns:) func renewRows(_ newRows: Int, columns newCols: Int) {
        matrixStore.grid.renew(rows: newRows, columns: newCols, make: newCell)
        for cell in matrixStore.grid.cells {
            cell.state = .off
            cell.isHighlighted = false
        }
        selectInitially()
        cellsChanged()
    }

    /// Adds a row of new cells.
    @objc func addRow() { insertRow(matrixStore.grid.rows, with: nil) }
    /// Adds a row of the cells.
    @objc(addRowWithCells:) func addRow(with newCells: [NSCell]) { insertRow(matrixStore.grid.rows, with: newCells) }
    /// Inserts a row of new cells.
    @objc(insertRow:) func insertRow(_ row: Int) { insertRow(row, with: nil) }

    /// Inserts a row of the cells, new ones filling the rest; the selection moves down with its cell.
    @objc(insertRow:withCells:) func insertRow(_ row: Int, with newCells: [NSCell]?) {
        for cell in matrixStore.grid.insertRow(row, cells: newCells ?? [], make: newCell) { cell.controlView = self }
        cellsChanged()
    }

    /// Adds a column of new cells.
    @objc func addColumn() { insertColumn(matrixStore.grid.columns, with: nil) }
    /// Adds a column of the cells.
    @objc(addColumnWithCells:) func addColumn(with newCells: [NSCell]) { insertColumn(matrixStore.grid.columns, with: newCells) }
    /// Inserts a column of new cells.
    @objc(insertColumn:) func insertColumn(_ column: Int) { insertColumn(column, with: nil) }

    /// Inserts a column of the cells, new ones filling the rest; the selection moves across with its cell.
    @objc(insertColumn:withCells:) func insertColumn(_ column: Int, with newCells: [NSCell]?) {
        for cell in matrixStore.grid.insertColumn(column, cells: newCells ?? [], make: newCell) { cell.controlView = self }
        cellsChanged()
    }

    /// Removes a row. Removing the selected cell selects anew.
    /// QUIRK: removing the row or column of a radio matrix's selected cell turns on its first cell; observed on macOS 27.0.1, pinned by MatrixTests.
    /// QUIRK: in the other modes it leaves nothing selected, though other cells are on; observed on macOS 27.0.1 with removeRow: and removeColumn: in each mode.
    @objc(removeRow:) func removeRow(_ row: Int) {
        if matrixStore.grid.removeRow(row), matrixMode == .radioModeMatrix { selectInitially() }
        cellsChanged()
    }

    /// Removes a column. Removing the selected cell selects anew.
    @objc(removeColumn:) func removeColumn(_ col: Int) {
        if matrixStore.grid.removeColumn(col), matrixMode == .radioModeMatrix { selectInitially() }
        cellsChanged()
    }

    /// Orders the cells by the comparison method the cells answer.
    @objc(sortUsingSelector:) func sort(using comparator: Selector) {
        typealias Compare = @convention(c) (AnyObject, Selector, AnyObject) -> Int
        matrixStore.grid.reorder { first, second in
            guard first.responds(to: comparator), let method = class_getMethodImplementation(Swift.type(of: first), comparator) else { return false }
            return unsafeBitCast(method, to: Compare.self)(first, comparator, second) == ComparisonResult.orderedAscending.rawValue
        }
        needsDisplay = true
    }

    /// Orders the cells by the function.
    @objc(sortUsingFunction:context:) func sort(using compare: @convention(c) (Any, Any, UnsafeMutableRawPointer?) -> Int, context: UnsafeMutableRawPointer?) {
        matrixStore.grid.reorder { compare($0, $1, context) == ComparisonResult.orderedAscending.rawValue }
        needsDisplay = true
    }

    /// Sends the selector to the object with each cell, or each selected one, until a call answers no.
    @objc(sendAction:to:forAllCells:) func sendAction(_ selector: Selector, to object: Any, forAllCells flag: Bool) {
        let chosen = flag ? matrixStore.grid.cells : selectedCells
        typealias Call = @convention(c) (AnyObject, Selector, AnyObject) -> Bool
        let target = object as AnyObject
        guard let method = class_getMethodImplementation(Swift.type(of: target), selector) else { return }
        let call = unsafeBitCast(method, to: Call.self)
        for cell in chosen where !call(target, selector, cell) { return }
    }

    // MARK: Settings

    /// The mode.
    @objc var mode: NSMatrix.Mode {
        get { matrixMode }
        set { matrixMode = newValue }
    }
    /// Whether a radio matrix may have no cell on; no by default.
    @objc var allowsEmptySelection: Bool {
        get { matrixEmptySelection }
        set { matrixEmptySelection = newValue }
    }
    /// Whether a drag chooses a rectangle of cells; yes by default.
    @objc(selectionByRect) var isSelectionByRect: Bool {
        @objc(isSelectionByRect) get { matrixSelectionByRect }
        set { matrixSelectionByRect = newValue }
    }
    /// The size of each cell.
    @objc var cellSize: NSSize {
        get { matrixStore.grid.cellSize.size }
        set {
            matrixStore.grid.cellSize = LayoutSize(newValue)
            needsDisplay = true
        }
    }
    /// The space between cells; 1 by 1 by default.
    @objc var intercellSpacing: NSSize {
        get { matrixStore.grid.spacing.size }
        set {
            matrixStore.grid.spacing = LayoutSize(newValue)
            needsDisplay = true
        }
    }
    /// Sets whether each cell's text scrolls.
    @objc(setScrollable:) func setScrollable(_ flag: Bool) { for cell in matrixStore.grid.cells { cell.isScrollable = flag } }
    /// The background color.
    /// QUIRK: a matrix's background and cell background colors are both the control color at first; observed on macOS 27.0.1, pinned by MatrixTests.
    @objc var backgroundColor: NSColor {
        get { matrixBackground }
        set {
            matrixBackground = newValue.copy() as? NSColor ?? newValue
            needsDisplay = true
        }
    }
    /// The color behind each cell.
    @objc var cellBackgroundColor: NSColor? {
        get { matrixCellBackground }
        set {
            matrixCellBackground = newValue?.copy() as? NSColor
            needsDisplay = true
        }
    }
    /// Whether each cell's background is drawn.
    @objc var drawsCellBackground: Bool {
        get { matrixDrawsCellBackground }
        set {
            matrixDrawsCellBackground = newValue
            needsDisplay = true
        }
    }
    /// Whether the background is drawn.
    @objc var drawsBackground: Bool {
        get { matrixDrawsBackground }
        set {
            matrixDrawsBackground = newValue
            needsDisplay = true
        }
    }
    /// The double click's message.
    @objc var doubleAction: Selector? {
        get { matrixDoubleAction }
        set { matrixDoubleAction = newValue }
    }
    /// Whether the cells follow the matrix's size.
    @objc var autosizesCells: Bool {
        get { matrixAutosizes }
        set {
            matrixAutosizes = newValue
            cellsChanged()
        }
    }
    /// Whether a drag outside scrolls.
    @objc(autoscroll) var isAutoscroll: Bool {
        @objc(isAutoscroll) get { matrixAutoscroll }
        set { matrixAutoscroll = newValue }
    }
    /// Whether the cell size follows the cells.
    @objc var autorecalculatesCellSize: Bool {
        get { matrixRecalculates }
        set { matrixRecalculates = newValue }
    }
    /// Whether tab moves between cells; until it is set, in every mode but radio.
    @objc var tabKeyTraversesCells: Bool {
        get { MatrixFlags.traversesCells(set: matrixTabTraverses, mode: MatrixSelectionMode(rawValue: matrixMode.rawValue) ?? .radio) }
        set { matrixTabTraverses = newValue }
    }
    /// The delegate; not retained.
    @objc weak var delegate: (any NSMatrixDelegate)?
    /// Sizes are not checked.
    @objc(setValidateSize:) func setValidateSize(_ flag: Bool) {}
    /// The modifier flags of the click being followed.
    @objc var mouseDownFlags: Int { matrixMouseFlags }

    // MARK: Size

    /// Takes the size of the cells and spaces, rounded up to whole points.
    @objc func sizeToCells() { setFrameSize(matrixStore.grid.fittingSize.size) }

    /// A matrix fits its cells.
    @objc public override func sizeToFit() { sizeToCells() }

    /// Resizes the cells too when they follow the matrix.
    @objc(setFrameSize:) public override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        if matrixAutosizes { matrixStore.grid.fitCells(to: LayoutSize(bounds.size)) }
    }

    /// The cells follow the bounds if they autosize, and are drawn again.
    @nonobjc private final func cellsChanged() {
        if matrixAutosizes { matrixStore.grid.fitCells(to: LayoutSize(bounds.size)) }
        needsDisplay = true
    }

    // MARK: Selection

    /// A radio matrix that must have a cell on selects the first one on, or else the first cell.
    @nonobjc private final func selectInitially() {
        if let index = matrixStore.grid.cells.firstIndex(where: { $0.state != .off }) {
            matrixStore.grid.select(index)
        } else if matrixMode == .radioModeMatrix, !matrixEmptySelection, !matrixStore.grid.cells.isEmpty {
            select(index: 0)
        }
    }

    /// Selects the cell at the index, or none for nil. A radio matrix turns the
    /// previously selected cell off; a list matrix unhighlights the others;
    /// the chosen cell is turned on in every mode, and highlighted in a list.
    /// QUIRK: selecting in highlight and track mode turns the cell on without highlighting it and leaves the others as they are, and a radio matrix turns off only the cell that was selected; observed on macOS 27.0.1 with selectCellAtRow:column:, pinned by MatrixTests.
    @nonobjc private final func select(index: Int?) {
        let cells = matrixStore.grid.cells
        switch matrixMode {
        case .radioModeMatrix:
            if let previous = matrixStore.grid.selectedIndex, previous != index { cells[previous].state = .off }
        case .listModeMatrix:
            for (other, cell) in cells.enumerated() where other != index {
                cell.isHighlighted = false
                cell.state = .off
            }
        default:
            break
        }
        if let index {
            cells[index].state = .on
            if matrixMode == .listModeMatrix { cells[index].isHighlighted = true }
        }
        matrixStore.grid.select(index)
        needsDisplay = true
    }

    /// Sets the state of the cell at the position; a radio matrix turns the others off, and keeps a cell on unless empty selection is allowed.
    @objc(setState:atRow:column:) func setState(_ value: Int, atRow row: Int, column col: Int) {
        guard let index = matrixStore.grid.index(row: row, column: col) else { return }
        if matrixMode == .radioModeMatrix {
            if value != 0 {
                select(index: index)
            } else if matrixStore.grid.selectedIndex == index {
                guard matrixEmptySelection else { return }
                matrixStore.grid.select(nil)
            }
        }
        matrixStore.grid.cells[index].state = NSControl.StateValue(rawValue: value) ?? .on
        needsDisplay = true
    }

    /// The selected cell.
    @objc public override func selectedCell() -> NSCell? { matrixStore.grid.selectedIndex.map { matrixStore.grid.cells[$0] } }
    /// The selected cell's tag, or -1.
    @objc public override func selectedTag() -> Int { selectedCell()?.tag ?? -1 }

    /// A list matrix's highlighted or on cells; otherwise the selected cell alone.
    /// QUIRK: in radio, highlight and track mode selectedCells holds the selected cell only, even with other cells on; observed on macOS 27.0.1, pinned by MatrixTests.
    @objc var selectedCells: [NSCell] {
        // QUIRK: a list matrix counts its selected cell even when that cell is off and not highlighted, as one put in the selected place is; observed on macOS 27.0.1 with putCell:atRow:column:.
        if matrixMode == .listModeMatrix {
            let selected = selectedCell()
            return matrixStore.grid.cells.filter { $0.isHighlighted || $0.state != .off || $0 === selected }
        }
        return selectedCell().map { [$0] } ?? []
    }
    /// The selected row.
    @objc var selectedRow: Int { matrixStore.grid.selectedRow }
    /// The selected column.
    @objc var selectedColumn: Int { matrixStore.grid.selectedColumn }

    /// Selects the cell at the position; a negative position selects none, which a radio matrix allows only with empty selection.
    @objc(selectCellAtRow:column:) func selectCell(atRow row: Int, column col: Int) {
        if row < 0 || col < 0 {
            if matrixEmptySelection || matrixMode != .radioModeMatrix {
                for cell in matrixStore.grid.cells where matrixMode == .radioModeMatrix || matrixMode == .listModeMatrix {
                    cell.state = .off
                    cell.isHighlighted = false
                }
                select(index: nil)
            }
            return
        }
        guard let index = matrixStore.grid.index(row: row, column: col) else { return }
        select(index: index)
    }

    /// Selects the first cell with the tag.
    /// QUIRK: with no such cell the selection stays; observed on macOS 27.0.1 with selectCellWithTag:, pinned by MatrixTests.
    @objc(selectCellWithTag:) func selectCell(withTag tag: Int) -> Bool {
        guard let index = matrixStore.grid.cells.firstIndex(where: { $0.tag == tag }) else { return false }
        select(index: index)
        return true
    }

    /// Selects the cell, when the matrix holds it.
    @objc(selectCell:) public override func selectCell(_ cell: NSCell) {
        guard let index = matrixStore.grid.index(of: cell) else { return }
        select(index: index)
    }

    /// Highlights every cell of a list matrix.
    @objc(selectAll:) public override func selectAll(_ sender: Any?) {
        guard matrixMode == .listModeMatrix else { return }
        for cell in matrixStore.grid.cells {
            cell.isHighlighted = true
            cell.state = .on
        }
        needsDisplay = true
    }

    /// Turns every cell off, unless a radio matrix must keep one on.
    @objc func deselectAllCells() {
        guard matrixEmptySelection || matrixMode != .radioModeMatrix else { return }
        for cell in matrixStore.grid.cells {
            cell.isHighlighted = false
            cell.state = .off
        }
        matrixStore.grid.select(nil)
        needsDisplay = true
    }

    /// Turns the selected cell off, unless a radio matrix must keep it on.
    @objc func deselectSelectedCell() {
        guard let index = matrixStore.grid.selectedIndex, matrixEmptySelection || matrixMode != .radioModeMatrix else { return }
        matrixStore.grid.cells[index].isHighlighted = false
        matrixStore.grid.cells[index].state = .off
        matrixStore.grid.select(nil)
        needsDisplay = true
    }

    /// Highlights or unhighlights the run of cells; when highlighting, the end becomes selected and key.
    @objc(setSelectionFrom:to:anchor:highlight:) func setSelectionFrom(_ startPos: Int, to endPos: Int, anchor anchorPos: Int, highlight lit: Bool) {
        let cells = matrixStore.grid.cells
        guard !cells.isEmpty else { return }
        let low = max(min(startPos, endPos), 0), high = min(max(startPos, endPos), cells.count - 1)
        if low <= high {
            for index in low...high {
                cells[index].isHighlighted = lit
                cells[index].state = lit ? .on : .off
            }
        }
        if lit, cells.indices.contains(endPos) { matrixStore.grid.select(endPos) }
        needsDisplay = true
    }

    /// Highlights the cell at the position.
    @objc(highlightCell:atRow:column:) func highlightCell(_ flag: Bool, atRow row: Int, column col: Int) {
        matrixStore.grid.cell(row: row, column: col)?.isHighlighted = flag
        needsDisplay = true
    }

    /// The key cell.
    @objc var keyCell: NSCell? {
        get { matrixStore.grid.keyIndex.map { matrixStore.grid.cells[$0] } }
        set {
            guard let newValue, let index = matrixStore.grid.index(of: newValue) else { return }
            matrixStore.grid.setKey(index)
        }
    }

    // MARK: Actions

    /// The selected cell's action to its target (or the matrix's), or else the matrix's action.
    /// QUIRK: a selected cell's action goes to the matrix's target when the cell has none, with the matrix as sender, and with no cell selected the matrix's own action is sent; observed on macOS 27.0.1, pinned by MatrixTests.
    @objc func sendAction() -> Bool {
        if let cell = selectedCell() as? NSActionCell, let cellAction = cell.action {
            return sendAction(cellAction, to: cell.target ?? target)
        }
        guard let action else { return false }
        return sendAction(action, to: target)
    }

    /// The double action, or without one the action.
    @objc func sendDoubleAction() {
        if let matrixDoubleAction {
            _ = sendAction(matrixDoubleAction, to: target)
        } else {
            _ = sendAction()
        }
    }

    /// Sends the action, as a click on the selected cell would.
    @objc(performClick:) public override func performClick(_ sender: Any?) { _ = sendAction() }

    /// A key equivalent clicks the first enabled cell that has it.
    @objc(performKeyEquivalent:) public override func performKeyEquivalent(with event: NSEvent) -> Bool {
        guard isEnabled, let keys = event.charactersIgnoringModifiers, !keys.isEmpty,
              let index = matrixStore.grid.cells.firstIndex(where: { $0.isEnabled && $0.keyEquivalent == keys }) else { return false }
        select(index: index)
        _ = sendAction()
        return true
    }

    /// A matrix takes the first click.
    @objc(acceptsFirstMouse:) public override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    /// Cells set no cursors here.
    @objc public override func resetCursorRects() {}
    /// A matrix takes the focus when enabled and not refusing it.
    @objc public override var acceptsFirstResponder: Bool { isEnabled && !refusesFirstResponder }
    /// A matrix's rows go down from the top.
    @objc(flipped) public override var isFlipped: Bool { @objc(isFlipped) get { true } }

    // MARK: Mouse and keys

    /// The position of an event's point, as an index.
    @nonobjc private final func cellIndex(at event: NSEvent) -> Int? {
        let point = convert(event.locationInWindow, from: nil)
        guard let (row, column) = matrixStore.grid.location(x: Double(point.x), y: Double(point.y)) else { return nil }
        return matrixStore.grid.index(row: row, column: column)
    }

    /// Chooses the cell under the click as the mode says; a double click sends the double action.
    @objc(mouseDown:) public override func mouseDown(with event: NSEvent) {
        guard isEnabled, let index = cellIndex(at: event), matrixStore.grid.cells[index].isEnabled else { return }
        _ = window?.makeFirstResponder(self)
        matrixPressed = index
        matrixMouseFlags = Int(event.modifierFlags.rawValue)
        let cell = matrixStore.grid.cells[index]
        if matrixMode == .trackModeMatrix {
            cell.isHighlighted = true
        } else {
            select(index: index)
        }
        if event.clickCount == 2, let matrixDoubleAction {
            matrixPressed = nil
            if matrixMode == .trackModeMatrix { cell.isHighlighted = false }
            _ = sendAction(matrixDoubleAction, to: target)
        } else if cell._compatActionMask & (1 << Int(NSEvent.EventType.leftMouseDown.rawValue)) != 0 {
            matrixStore.grid.select(index)
            _ = sendAction()
        }
    }

    /// Dragging in radio and list mode moves the choice to the cell under the pointer.
    @objc(mouseDragged:) public override func mouseDragged(with event: NSEvent) {
        guard matrixPressed != nil, matrixMode == .listModeMatrix || matrixMode == .radioModeMatrix,
              let index = cellIndex(at: event), index != matrixStore.grid.selectedIndex, matrixStore.grid.cells[index].isEnabled else { return }
        matrixPressed = index
        select(index: index)
    }

    /// Ends the click: a tracking cell released over itself changes state; the action goes out.
    @objc(mouseUp:) public override func mouseUp(with event: NSEvent) {
        guard let index = matrixPressed else { return }
        matrixPressed = nil
        matrixMouseFlags = 0
        let cell = matrixStore.grid.cells[index]
        if matrixMode == .trackModeMatrix {
            cell.isHighlighted = false
            guard cellIndex(at: event) == index else { return }
            cell.setNextState()
            matrixStore.grid.select(index)
        }
        // A cell's own value binding (a radio button bound to a property) takes the state the click gave it.
        BindingTable.pushValue(of: cell)
        if cell._compatActionMask & (1 << Int(NSEvent.EventType.leftMouseUp.rawValue)) != 0 { _ = sendAction() }
    }

    /// The arrows move the selection through the grid and send the action.
    @objc(keyDown:) public override func keyDown(with event: NSEvent) {
        let (row, column) = matrixStore.grid.selectedIndex == nil ? (0, 0) : (matrixStore.grid.selectedRow, matrixStore.grid.selectedColumn)
        let wanted: (Int, Int)
        switch event.keyCode {
        case 0x7B: wanted = (row, column - 1)
        case 0x7C: wanted = (row, column + 1)
        case 0x7E: wanted = (row - 1, column)
        case 0x7D: wanted = (row + 1, column)
        default: return super.keyDown(with: event)
        }
        guard let index = matrixStore.grid.index(row: wanted.0, column: wanted.1), matrixStore.grid.cells[index].isEnabled else { return }
        select(index: index)
        _ = sendAction()
    }

    /// Marks the cell's frame for drawing; there is no scrolling here.
    @objc(scrollCellToVisibleAtRow:column:) func scrollCellToVisible(atRow row: Int, column col: Int) {
        guard matrixStore.grid.index(row: row, column: col) != nil else { return }
        setNeedsDisplay(matrixStore.grid.frame(row: row, column: col).rect)
    }

    // MARK: Drawing

    /// The background, then each cell in its frame over its background.
    @objc(drawRect:) public override func draw(_ dirtyRect: NSRect) {
        if matrixDrawsBackground {
            matrixBackground.setFill()
            NSRectFill(bounds)
        }
        for row in 0..<matrixStore.grid.rows {
            for column in 0..<matrixStore.grid.columns {
                let frame = matrixStore.grid.frame(row: row, column: column).rect
                guard frame.intersects(dirtyRect), let cell = matrixStore.grid.cell(row: row, column: column) else { continue }
                if matrixDrawsCellBackground, let matrixCellBackground {
                    matrixCellBackground.setFill()
                    NSRectFill(frame)
                }
                cell.draw(withFrame: frame, in: self)
            }
        }
    }

    /// Marks the cell's frame for drawing.
    @objc(drawCellAtRow:column:) func drawCell(atRow row: Int, column col: Int) {
        guard matrixStore.grid.index(row: row, column: col) != nil else { return }
        setNeedsDisplay(matrixStore.grid.frame(row: row, column: col).rect)
    }

    // MARK: Text and tool tips

    /// The delegate decides; yes without one.
    @objc(textShouldBeginEditing:) func textShouldBeginEditing(_ textObject: NSText) -> Bool {
        delegate?.control?(self, textShouldBeginEditing: textObject) ?? true
    }
    /// The delegate decides; yes without one.
    @objc(textShouldEndEditing:) func textShouldEndEditing(_ textObject: NSText) -> Bool {
        delegate?.control?(self, textShouldEndEditing: textObject) ?? true
    }
    /// Passed on to the delegate.
    @objc(textDidBeginEditing:) func textDidBeginEditing(_ notification: Notification) {
        delegate?.controlTextDidBeginEditing?(Notification(name: notification.name, object: self, userInfo: notification.userInfo))
    }
    /// Passed on to the delegate.
    @objc(textDidEndEditing:) func textDidEndEditing(_ notification: Notification) {
        delegate?.controlTextDidEndEditing?(Notification(name: notification.name, object: self, userInfo: notification.userInfo))
    }
    /// Passed on to the delegate.
    @objc(textDidChange:) func textDidChange(_ notification: Notification) {
        delegate?.controlTextDidChange?(Notification(name: notification.name, object: self, userInfo: notification.userInfo))
    }

    /// Takes the focus for the key cell.
    @objc(selectText:) func selectText(_ sender: Any?) { _ = window?.makeFirstResponder(self) }

    /// Takes the focus for the cell at the position, which becomes the key cell.
    @objc(selectTextAtRow:column:) func selectText(atRow row: Int, column col: Int) -> NSCell? {
        guard let index = matrixStore.grid.index(row: row, column: col) else { return nil }
        matrixStore.grid.setKey(index)
        _ = window?.makeFirstResponder(self)
        return matrixStore.grid.cells[index]
    }

    /// Sets the cell's tool tip.
    @objc(setToolTip:forCell:) func setToolTip(_ toolTipString: String?, for cell: NSCell) {
        matrixToolTips[ObjectIdentifier(cell)] = toolTipString
    }
    /// The cell's tool tip.
    @objc(toolTipForCell:) func toolTip(for cell: NSCell) -> String? { matrixToolTips[ObjectIdentifier(cell)] }
}
#endif
