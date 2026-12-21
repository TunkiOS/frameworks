#if os(macOS)
import AppKitPrivate
import Foundation

/// The selection and layout numbers of a table, kept as one object.
final class TableState: NSObject {
    var selection = TableSelection()
    var geometry = TableGeometry()
    var anchor = -1
}

// A table: columns, a data source that gives the number of rows, a
// selection, and the geometry of rows and columns. Clicks select rows.

@objc @implementation
extension NSTableView {
    private var tableState = TableState()
    private var tableColumnList: [NSTableColumn] = []
    private var tableHeader: NSTableHeaderView?
    private var tableCorner: NSView?
    @objc weak var dataSource: NSTableViewDataSource?
    @objc weak var delegate: NSTableViewDelegate?
    private var tableAlternating = false
    private var tableGrid = NSTableView.GridLineStyle([])
    private var tableLook = NSTableView.Style.automatic
    private var tableRowSizeStyle = NSTableView.RowSizeStyle.custom
    private var tableAutoresizing = NSTableView.ColumnAutoresizingStyle.lastColumnOnlyAutoresizingStyle
    private var tableHighlight = NSTableView.SelectionHighlightStyle.regular
    private var tableReordering = true
    private var tableResizing = true
    private var tableColumnSelection = false
    private var tableTypeSelect = true
    private var tableDouble: Selector?
    private var tableClickedRow = -1
    private var tableClickedColumn = -1

    /// Makes a table with no columns.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
    }

    /// Makes a table with an empty frame.
    @objc override init() { super.init() }

    /// A table is laid out from the top.
    @objc(flipped) public override var isFlipped: Bool { @objc(isFlipped) get { true } }

    @objc var headerView: NSTableHeaderView? {
        get { tableHeader }
        set { tableHeader = newValue }
    }
    @objc var cornerView: NSView? {
        get { tableCorner }
        set { tableCorner = newValue }
    }

    // MARK: Settings

    /// The row height.
    /// QUIRK: a new table has rows 24 high and an intercell spacing of 17 across and 0 down, allows one empty selection, reordering, resizing and type selection, and grows only its last column; observed on macOS 27.0.1 through NSTableView, pinned by TableTests.
    @objc var rowHeight: CGFloat {
        get { tableState.geometry.rowHeight }
        set { tableState.geometry.rowHeight = newValue; needsDisplay = true }
    }
    /// The spacing between cells.
    @objc var intercellSpacing: NSSize {
        get { NSSize(width: tableState.geometry.spacing.width, height: tableState.geometry.spacing.height) }
        set { tableState.geometry.spacing = (newValue.width, newValue.height); needsDisplay = true }
    }
    /// Whether alternate rows have another background.
    @objc var usesAlternatingRowBackgroundColors: Bool {
        get { tableAlternating }
        set { tableAlternating = newValue; needsDisplay = true }
    }
    /// The grid lines.
    @objc var gridStyleMask: NSTableView.GridLineStyle {
        get { tableGrid }
        set { tableGrid = newValue; needsDisplay = true }
    }
    /// The look.
    @objc var style: NSTableView.Style {
        get { tableLook }
        set { tableLook = newValue; needsDisplay = true }
    }
    /// The row size style.
    @objc var rowSizeStyle: NSTableView.RowSizeStyle {
        get { tableRowSizeStyle }
        set { tableRowSizeStyle = newValue }
    }
    /// How columns share a width change.
    @objc var columnAutoresizingStyle: NSTableView.ColumnAutoresizingStyle {
        get { tableAutoresizing }
        set { tableAutoresizing = newValue }
    }
    /// How selected rows are marked.
    @objc var selectionHighlightStyle: NSTableView.SelectionHighlightStyle {
        get { tableHighlight }
        set { tableHighlight = newValue; needsDisplay = true }
    }
    /// Whether columns may be reordered.
    @objc var allowsColumnReordering: Bool {
        get { tableReordering }
        set { tableReordering = newValue }
    }
    /// Whether columns may be resized.
    @objc var allowsColumnResizing: Bool {
        get { tableResizing }
        set { tableResizing = newValue }
    }
    /// Whether columns may be selected.
    @objc var allowsColumnSelection: Bool {
        get { tableColumnSelection }
        set { tableColumnSelection = newValue }
    }
    /// Whether several rows may be selected by clicking.
    @objc var allowsMultipleSelection: Bool {
        get { tableState.selection.allowsMultiple }
        set { tableState.selection.allowsMultiple = newValue }
    }
    /// Whether the selection may be empty.
    @objc var allowsEmptySelection: Bool {
        get { tableState.selection.allowsEmpty }
        set { tableState.selection.allowsEmpty = newValue }
    }
    /// Whether typing selects a row.
    @objc var allowsTypeSelect: Bool {
        get { tableTypeSelect }
        set { tableTypeSelect = newValue }
    }
    /// The double click action.
    @objc var doubleAction: Selector? {
        get { tableDouble }
        set { tableDouble = newValue }
    }

    // MARK: Columns

    /// The columns.
    @objc var tableColumns: [NSTableColumn] { tableColumnList }
    /// The number of columns.
    @objc var numberOfColumns: Int { tableColumnList.count }

    /// Adds a column at the end.
    @objc(addTableColumn:) func addTableColumn(_ column: NSTableColumn) {
        tableColumnList.append(column)
        column.tableView = self
        needsDisplay = true
    }

    /// Takes a column out.
    @objc(removeTableColumn:) func removeTableColumn(_ column: NSTableColumn) {
        guard let index = tableColumnList.firstIndex(where: { $0 === column }) else { return }
        tableColumnList.remove(at: index)
        column.tableView = nil
        needsDisplay = true
    }

    /// Moves a column.
    @objc(moveColumn:toColumn:) func moveColumn(_ oldIndex: Int, toColumn newIndex: Int) {
        guard tableColumnList.indices.contains(oldIndex), tableColumnList.indices.contains(newIndex) else { return }
        tableColumnList.insert(tableColumnList.remove(at: oldIndex), at: newIndex)
        needsDisplay = true
    }

    /// The index of the column with the identifier.
    @objc(columnWithIdentifier:) func column(withIdentifier identifier: NSUserInterfaceItemIdentifier) -> Int {
        tableColumnList.firstIndex { $0.identifier == identifier } ?? -1
    }

    /// The column with the identifier.
    @objc(tableColumnWithIdentifier:) func tableColumn(withIdentifier identifier: NSUserInterfaceItemIdentifier) -> NSTableColumn? {
        tableColumnList.first { $0.identifier == identifier }
    }

    // MARK: Rows

    /// The data source's row count, asked each time.
    @objc var numberOfRows: Int {
        let count = dataSource?.numberOfRows?(in: self) ?? 0
        tableState.geometry.rowCount = max(count, 0)
        return tableState.geometry.rowCount
    }

    /// Reads the row count again and drops selected rows that went.
    @objc func reloadData() {
        let count = numberOfRows
        tableState.selection.clip(to: count)
        needsDisplay = true
    }

    /// The number of rows changed.
    @objc func noteNumberOfRowsChanged() { reloadData() }

    // MARK: Selection

    /// The selected rows.
    @objc var selectedRowIndexes: IndexSet { IndexSet(tableState.selection.rows) }
    /// The last selected row.
    @objc var selectedRow: Int { tableState.selection.last }
    /// The number of selected rows.
    @objc var numberOfSelectedRows: Int { tableState.selection.rows.count }
    /// Column selection is not kept.
    @objc var selectedColumn: Int { -1 }
    /// The last clicked row.
    @objc var clickedRow: Int { tableClickedRow }
    /// The last clicked column.
    @objc var clickedColumn: Int { tableClickedColumn }

    /// Whether a row is selected.
    @objc(isRowSelected:) func isRowSelected(_ row: Int) -> Bool { tableState.selection.contains(row) }

    private func selectionChanged(from before: [Int]) {
        guard before != tableState.selection.rows else { return }
        needsDisplay = true
        let notification = Notification(name: Notification.Name("NSTableViewSelectionDidChangeNotification"), object: self)
        delegate?.tableViewSelectionDidChange?(notification)
        NotificationCenter.default.post(notification)
    }

    /// Selects rows.
    @objc(selectRowIndexes:byExtendingSelection:) func selectRowIndexes(_ indexes: IndexSet, byExtendingSelection extend: Bool) {
        let before = tableState.selection.rows
        tableState.selection.select(Array(indexes), extending: extend, rowCount: numberOfRows)
        tableState.anchor = tableState.selection.last
        selectionChanged(from: before)
    }

    /// Takes a row out of the selection.
    @objc(deselectRow:) func deselectRow(_ row: Int) {
        let before = tableState.selection.rows
        tableState.selection.deselect(row)
        selectionChanged(from: before)
    }

    /// Clears the selection.
    @objc(deselectAll:) func deselectAll(_ sender: Any?) {
        let before = tableState.selection.rows
        tableState.selection.deselectAll()
        selectionChanged(from: before)
    }

    /// Selects all rows.
    @objc(selectAll:) public override func selectAll(_ sender: Any?) {
        let before = tableState.selection.rows
        tableState.selection.selectAll(rowCount: numberOfRows)
        selectionChanged(from: before)
    }

    // MARK: Geometry

    @nonobjc private final var geometry: TableGeometry {
        var value = tableState.geometry
        value.rowCount = numberOfRows
        value.columnWidths = tableColumnList.filter { !$0.isHidden }.map { Double($0.width) }
        return value
    }

    /// The rectangle of a row.
    @objc(rectOfRow:) func rect(ofRow row: Int) -> NSRect {
        let layout = geometry
        guard row >= 0, row < layout.rowCount else { return .zero }
        let across = layout.columnSpans.last.map { $0.x + $0.width } ?? 0
        return NSRect(x: 0, y: layout.top(ofRow: row), width: max(bounds.width, across), height: layout.pitch)
    }

    /// The rectangle of a column.
    @objc(rectOfColumn:) func rect(ofColumn column: Int) -> NSRect {
        let layout = geometry
        guard layout.columnSpans.indices.contains(column) else { return .zero }
        let span = layout.columnSpans[column]
        return NSRect(x: span.x, y: 0, width: span.width, height: max(bounds.height, layout.rowsHeight))
    }

    /// The row at a point.
    @objc(rowAtPoint:) func row(at point: NSPoint) -> Int { geometry.row(atY: point.y) }

    /// The column at a point.
    @objc(columnAtPoint:) func column(at point: NSPoint) -> Int { geometry.column(atX: point.x) }

    /// The rows overlapping a rectangle.
    @objc(rowsInRect:) func rows(in rect: NSRect) -> NSRange {
        let found = geometry.rows(fromY: rect.minY, toY: rect.maxY)
        return NSRange(location: found.first, length: found.count)
    }

    /// The rectangle of a cell.
    @objc(frameOfCellAtColumn:row:) func frameOfCell(atColumn column: Int, row: Int) -> NSRect {
        let rowRect = rect(ofRow: row)
        let layout = geometry
        guard !rowRect.isEmpty, layout.columnSpans.indices.contains(column) else { return .zero }
        let span = layout.columnSpans[column]
        return NSRect(x: span.x, y: rowRect.minY, width: span.width, height: rowHeight)
    }

    // MARK: Clicks

    /// A click selects the row under it, with the command key toggling and shift extending, and sends the action; a double click sends the double action.
    @objc(mouseDown:) public override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        let row = row(at: point)
        tableClickedRow = row
        tableClickedColumn = column(at: point)
        let before = tableState.selection.rows
        if row >= 0 {
            if delegate?.tableView?(self, shouldSelectRow: row) == false { return }
            tableState.selection.click(row: row, command: event.modifierFlags.contains(.command), shift: event.modifierFlags.contains(.shift), anchor: tableState.anchor)
            if !event.modifierFlags.contains(.shift) { tableState.anchor = row }
        } else {
            tableState.selection.deselectAll()
        }
        selectionChanged(from: before)
        if event.clickCount >= 2, let tableDouble {
            _ = sendAction(tableDouble, to: target)
        } else if let action {
            _ = sendAction(action, to: target)
        }
    }
}
#endif
