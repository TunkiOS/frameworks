#if os(macOS)
import AppKitPrivate
import Foundation

// A table: columns, a data source that gives the rows, a selection, and the
// geometry of rows and columns. A view-based table (its delegate makes
// views) shows each row it lays out as an NSTableRowView holding the
// delegate's cell views, which are kept for reuse when their rows go; a
// cell-based one draws each row's values with its columns' data cells.
// Clicks select rows (with ⌘ and ⇧ extending the selection), a double click
// sends the double action, the arrow keys move the selection; the delegate
// hears of each change.

@objc @implementation
extension NSTableView {
    private var tableState = TableState()
    private var tableColumnList: [NSTableColumn] = []
    private var tableHeader: NSTableHeaderView?
    private var tableCorner: NSView?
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
    private var tableVerticalDrag = true
    private var tableLocalDragMask = NSDragOperation.every
    private var tableExternalDragMask = NSDragOperation()
    private var tableDropFeedback = NSTableView.DraggingDestinationFeedbackStyle.regular
    private var tableDirection = NSUserInterfaceLayoutDirection.leftToRight
    private var tableRowActionsVisible = false
    private var tableStaticContents = false
    private var tableFocusedColumn = -1

    /// Makes a table with no columns, a header view and a corner view.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setUpTable()
    }

    /// Makes a table with an empty frame.
    @objc override init() {
        super.init()
        setUpTable()
    }

    /// Makes a table from an archive, with the header and corner views of a new one.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUpTable()
        applyArchivedTableState(coder)
    }

    /// The header and corner views of a new table.
    @nonobjc private final func setUpTable() {
        tableState.queries.table = self
        guard tableHeader == nil else { return }
        let header = NSTableHeaderView(frame: NSRect(x: 0, y: 0, width: 0, height: TableHeaderLayout.height))
        header.tableView = self
        tableHeader = header
        tableCorner = TableCornerView(frame: NSRect(x: 0, y: 0, width: TableHeaderLayout.cornerWidth, height: TableHeaderLayout.height))
    }

    /// A table is laid out from the top.
    @objc(flipped) public override var isFlipped: Bool { @objc(isFlipped) get { true } }

    /// A table takes the keyboard, for its arrow keys.
    @objc public override var acceptsFirstResponder: Bool { true }

    /// The source of the rows, or nil. Not retained.
    @objc weak var dataSource: NSTableViewDataSource? {
        // An outline's data source answers the outline's protocol, not this one: it is given back as it was set.
        get { tableState.dataSource.map { unsafeBitCast($0, to: NSTableViewDataSource.self) } }
        set { setDataSourceObject(newValue) }
    }

    /// The delegate, or nil. Not retained.
    @objc weak var delegate: NSTableViewDelegate? {
        get { tableState.delegate.map { unsafeBitCast($0, to: NSTableViewDelegate.self) } }
        set { setDelegateObject(newValue) }
    }

    /// The header view; it is told its table.
    @objc var headerView: NSTableHeaderView? {
        get { tableHeader }
        set {
            tableHeader = newValue
            newValue?.tableView = self
        }
    }
    /// The corner view.
    @objc var cornerView: NSView? {
        get { tableCorner }
        set { tableCorner = newValue }
    }

    // MARK: Settings

    /// The row height.
    /// QUIRK: a new table has rows 24 high and an intercell spacing of 17 across and 0 down, allows one empty selection, reordering, resizing and type selection, and grows only its last column; observed on macOS 27.0.1 through NSTableView, pinned by TableTests.
    @objc var rowHeight: CGFloat {
        get { tableState.geometry.rowHeight }
        set { tableState.geometry.rowHeight = newValue; measureRows(); tile() }
    }
    /// The spacing between cells.
    @objc var intercellSpacing: NSSize {
        get { NSSize(width: tableState.geometry.spacing.width, height: tableState.geometry.spacing.height) }
        set { tableState.geometry.spacing = (newValue.width, newValue.height); measureRows(); tile() }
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
    /// The look the table has: its own, or for automatic, full width.
    @objc var effectiveStyle: NSTableView.Style { tableLook == .automatic ? .fullWidth : tableLook }
    /// The row size style.
    @objc var rowSizeStyle: NSTableView.RowSizeStyle {
        get { tableRowSizeStyle }
        set { tableRowSizeStyle = newValue }
    }
    /// The row size style in effect: the table's, or for the default, medium.
    @objc var effectiveRowSizeStyle: NSTableView.RowSizeStyle { tableRowSizeStyle == .default ? .medium : tableRowSizeStyle }
    /// How columns share a width change.
    @objc var columnAutoresizingStyle: NSTableView.ColumnAutoresizingStyle {
        get { tableAutoresizing }
        set { tableAutoresizing = newValue; clipResized() }
    }
    /// How selected rows are marked.
    @objc var selectionHighlightStyle: NSTableView.SelectionHighlightStyle {
        get { tableHighlight }
        set { tableHighlight = newValue; refreshSelection() }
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
    /// The background behind the rows.
    @objc var backgroundColor: NSColor {
        get { tableState.backgroundColor }
        set { tableState.backgroundColor = newValue; needsDisplay = true }
    }
    /// The color of the grid lines.
    /// QUIRK: a new table's grid color is the separator color; observed on macOS 27.0.1 through NSTableView.gridColor, pinned by TableTests.
    @objc var gridColor: NSColor {
        get { tableState.gridColor }
        set { tableState.gridColor = newValue; needsDisplay = true }
    }
    /// Whether group rows stay at the top while their rows scroll.
    /// QUIRK: a new table floats its group rows; observed on macOS 27.0.1 through NSTableView.floatsGroupRows, pinned by TableTests.
    @objc var floatsGroupRows: Bool {
        get { tableState.floatsGroupRows }
        set { tableState.floatsGroupRows = newValue }
    }
    /// Whether rows are as tall as their views need; kept only.
    @objc var usesAutomaticRowHeights: Bool {
        get { tableState.usesAutomaticRowHeights }
        set { tableState.usesAutomaticRowHeights = newValue }
    }
    /// The name the columns' widths and order would be saved under; kept only.
    @objc var autosaveName: NSTableView.AutosaveName? {
        get { tableState.autosaveName.map { NSTableView.AutosaveName($0) } }
        set { tableState.autosaveName = newValue.map { String($0) } }
    }
    /// Whether the columns' widths and order are saved; kept only.
    @objc var autosaveTableColumns: Bool {
        get { tableState.autosaveColumns }
        set { tableState.autosaveColumns = newValue }
    }
    /// Whether both grid lines are drawn.
    @objc func drawsGrid() -> Bool { !tableGrid.isEmpty }
    /// Draws both grid lines, or none.
    @objc(setDrawsGrid:) func setDrawsGrid(_ flag: Bool) {
        gridStyleMask = flag ? [.solidVerticalGridLineMask, .solidHorizontalGridLineMask] : []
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
        tile()
    }

    /// Takes a column out.
    @objc(removeTableColumn:) func removeTableColumn(_ column: NSTableColumn) {
        guard let index = tableColumnList.firstIndex(where: { $0 === column }) else { return }
        tableColumnList.remove(at: index)
        column.tableView = nil
        tile()
    }

    /// Moves a column.
    @objc(moveColumn:toColumn:) func moveColumn(_ oldIndex: Int, toColumn newIndex: Int) {
        guard tableColumnList.indices.contains(oldIndex), tableColumnList.indices.contains(newIndex) else { return }
        tableColumnList.insert(tableColumnList.remove(at: oldIndex), at: newIndex)
        tile()
    }

    /// The index of the column with the identifier.
    @objc(columnWithIdentifier:) func column(withIdentifier identifier: NSUserInterfaceItemIdentifier) -> Int {
        tableColumnList.firstIndex { $0.identifier == identifier } ?? -1
    }

    /// The column with the identifier.
    @objc(tableColumnWithIdentifier:) func tableColumn(withIdentifier identifier: NSUserInterfaceItemIdentifier) -> NSTableColumn? {
        tableColumnList.first { $0.identifier == identifier }
    }

    /// The column whose header is highlighted, or nil.
    @objc weak var highlightedTableColumn: NSTableColumn? {
        get { tableState.highlightedColumn }
        set { tableState.highlightedColumn = newValue; tableHeader?.needsDisplay = true }
    }

    /// The sort indicator image of a column's header, or nil.
    @objc(indicatorImageInTableColumn:) func indicatorImage(in tableColumn: NSTableColumn) -> NSImage? {
        tableColumn.headerCell.indicatorImage
    }

    /// Sets the sort indicator image of a column's header.
    @objc(setIndicatorImage:inTableColumn:) func setIndicatorImage(_ image: NSImage?, in tableColumn: NSTableColumn) {
        tableColumn.headerCell.indicatorImage = image
        tableHeader?.needsDisplay = true
    }

    /// The sort; the data source hears of a change.
    /// QUIRK: setting the sort the table already has does not tell the data source; observed on macOS 27.0.1 through NSTableViewDataSource.tableView(_:sortDescriptorsDidChange:), pinned by TableTests.
    @objc var sortDescriptors: [NSSortDescriptor] {
        get { tableState.sortDescriptors }
        set {
            let old = tableState.sortDescriptors
            guard old != newValue else { return }
            tableState.sortDescriptors = newValue
            tableState.queries.sortDescriptorsDidChange(old)
            tableHeader?.needsDisplay = true
        }
    }

    /// Sets the last column's width to fill what the others leave of the table's (or its clip view's) width, inside its limits.
    @objc func sizeLastColumnToFit() {
        let visible = visibleColumns
        let available = (superview as? NSClipView)?.bounds.width ?? frame.width
        if let width = ColumnSizing.lastColumnFilling(visible.map(\.sizing), spacing: intercellSpacing.width, available: available),
           let last = visible.last, width != last.width {
            last.width = width
        }
        tile()
    }

    /// The last column fills the width.
    @objc public override func sizeToFit() { sizeLastColumnToFit() }

    // MARK: Rows

    /// The number of rows: the data source's count, asked each time.
    @objc var numberOfRows: Int {
        if !tableState.loaded, !tableState.reloading, tableState.queries is OutlineQueries { reloadData() }
        let count = tableState.queries.numberOfRowsFromSource()
        if count != tableState.geometry.rowCount { measureRows(count: count) }
        return count
    }

    /// Reads the rows again, drops selected rows that went, and makes the row views again.
    @objc func reloadData() {
        tableState.loaded = true
        tableState.reloading = true
        defer { tableState.reloading = false }
        tableState.queries.prepareRows()
        let count = tableState.queries.numberOfRowsFromSource()
        measureRows(count: count)
        for (_, rowView) in tableState.rowViews { recycle(rowView) }
        tableState.rowViews = [:]
        tableState.selection.clip(to: count)
        tile()
        needsDisplay = true
    }

    /// The number of rows changed.
    @objc func noteNumberOfRowsChanged() { reloadData() }

    /// Asks the delegate for the rows' heights again.
    @objc(noteHeightOfRowsWithIndexesChanged:) func noteHeightOfRows(withIndexesChanged indexSet: IndexSet) {
        measureRows()
        tile()
    }

    /// Makes the views of the rows again.
    @objc(reloadDataForRowIndexes:columnIndexes:) func reloadData(forRowIndexes rowIndexes: IndexSet, columnIndexes: IndexSet) {
        for row in rowIndexes {
            if let rowView = tableState.rowViews.removeValue(forKey: row) { recycle(rowView) }
        }
        tile()
        needsDisplay = true
    }

    /// Begins a group of row changes.
    @objc func beginUpdates() {}
    /// Ends a group of row changes: the rows are read again.
    @objc func endUpdates() { reloadData() }
    /// Rows were added: the rows are read again.
    @objc(insertRowsAtIndexes:withAnimation:) func insertRows(at indexes: IndexSet, withAnimation animationOptions: NSTableView.AnimationOptions) { reloadData() }
    /// Rows were removed: the rows are read again.
    @objc(removeRowsAtIndexes:withAnimation:) func removeRows(at indexes: IndexSet, withAnimation animationOptions: NSTableView.AnimationOptions) { reloadData() }
    /// A row moved: the rows are read again.
    @objc(moveRowAtIndex:toIndex:) func moveRow(at oldIndex: Int, to newIndex: Int) { reloadData() }
    /// Hiding rows is not kept.
    @objc(hideRowsAtIndexes:withAnimation:) func hideRows(at indexes: IndexSet, withAnimation rowAnimation: NSTableView.AnimationOptions) {}
    /// Showing hidden rows again does nothing, as none are hidden.
    @objc(unhideRowsAtIndexes:withAnimation:) func unhideRows(at indexes: IndexSet, withAnimation rowAnimation: NSTableView.AnimationOptions) {}
    /// No rows are hidden.
    @objc var hiddenRowIndexes: IndexSet { IndexSet() }

    // MARK: Selection

    /// The selected rows.
    @objc var selectedRowIndexes: IndexSet { IndexSet(tableState.selection.rows) }
    /// The last selected row.
    @objc var selectedRow: Int { tableState.selection.last }
    /// The number of selected rows.
    @objc var numberOfSelectedRows: Int { tableState.selection.rows.count }
    /// Column selection is not kept.
    @objc var selectedColumn: Int { -1 }
    /// No columns are selected.
    @objc var selectedColumnIndexes: IndexSet { IndexSet() }
    /// No columns are selected.
    @objc var numberOfSelectedColumns: Int { 0 }
    /// Columns are never selected.
    @objc(isColumnSelected:) func isColumnSelected(_ column: Int) -> Bool { false }
    /// Selecting columns is not kept.
    @objc(selectColumnIndexes:byExtendingSelection:) func selectColumnIndexes(_ indexes: IndexSet, byExtendingSelection extend: Bool) {}
    /// Deselecting a column does nothing, as none are selected.
    @objc(deselectColumn:) func deselectColumn(_ column: Int) {}
    /// The last clicked row.
    @objc var clickedRow: Int { tableClickedRow }
    /// The last clicked column.
    @objc var clickedColumn: Int { tableClickedColumn }

    /// Whether a row is selected.
    @objc(isRowSelected:) func isRowSelected(_ row: Int) -> Bool { tableState.selection.contains(row) }

    /// Selects rows.
    @objc(selectRowIndexes:byExtendingSelection:) func selectRowIndexes(_ indexes: IndexSet, byExtendingSelection extend: Bool) {
        let before = tableState.selection.rows
        tableState.selection.select(Array(indexes), extending: extend, rowCount: numberOfRows)
        tableState.anchor = tableState.selection.last
        selectionChanged(from: before)
    }

    /// Selects one row.
    @objc(selectRow:byExtendingSelection:) func selectRow(_ row: Int, byExtendingSelection extend: Bool) {
        selectRowIndexes(row >= 0 ? IndexSet(integer: row) : IndexSet(), byExtendingSelection: extend)
    }

    /// The selected rows' indexes as numbers, in order.
    @objc func selectedRowEnumerator() -> NSEnumerator {
        (tableState.selection.rows.sorted().map { NSNumber(value: $0) } as NSArray).objectEnumerator()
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

    /// The rectangle of a row.
    @objc(rectOfRow:) func rect(ofRow row: Int) -> NSRect {
        _ = numberOfRows
        return tableState.geometry.rect(ofRow: row, minimumWidth: bounds.width).rect
    }

    /// The rectangle of a column, its spacing included.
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

    /// The columns overlapping a rectangle.
    @objc(columnsInRect:) func columns(in rect: NSRect) -> NSRange {
        let found = geometry.columns(fromX: rect.minX, toX: rect.maxX)
        return NSRange(location: found.first, length: found.count)
    }

    /// The indexes of the columns overlapping a rectangle.
    @objc(columnIndexesInRect:) func columnIndexes(in rect: NSRect) -> IndexSet {
        let found = geometry.columns(fromX: rect.minX, toX: rect.maxX)
        return IndexSet(integersIn: found.first..<(found.first + found.count))
    }

    /// The rectangle of a cell, inside its column by half the spacing; an outline's cells move right by their level. Column -1 spans the row.
    @objc(frameOfCellAtColumn:row:) func frameOfCell(atColumn column: Int, row: Int) -> NSRect {
        let layout = geometry
        let visible = visibleColumns
        var indentation = 0.0
        if visible.indices.contains(column), let outline = tableState.queries.outlineColumn, visible[column] === outline {
            indentation = Double(tableState.queries.indentation(row: row))
        }
        let rowWidth = layout.rect(ofRow: row, minimumWidth: bounds.width).width
        return layout.cellFrame(column: column, row: row, rowWidth: rowWidth, indentation: indentation).rect
    }

    /// Lays the table out again: its size is its columns' width and its rows' height (at least its clip view's), the header follows its width, and the shown rows have views.
    @objc func tile() {
        let clip = superview as? NSClipView
        let layout = geometry
        let width = max(layout.columnsWidth, clip?.bounds.width ?? 0)
        let height = max(layout.rowsHeight, clip?.bounds.height ?? 0)
        if frame.size != NSSize(width: width, height: height) { setFrameSize(NSSize(width: width, height: height)) }
        if let tableHeader {
            tableHeader.setFrameSize(NSSize(width: width, height: tableHeader.frame.height > 0 ? tableHeader.frame.height : TableHeaderLayout.height))
            tableHeader.needsDisplay = true
        }
        updateRowViews()
        needsDisplay = true
    }

    /// A new size places the row views again.
    @objc(setFrameSize:) public override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        for (row, rowView) in tableState.rowViews { placeRowView(rowView, row: row) }
    }

    /// The shown rows get their views.
    @objc public override func layout() {
        super.layout()
        if tableState.loaded { updateRowViews() }
    }

    /// The first reload, once the table is in a window.
    @objc public override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window != nil, !tableState.loaded { scheduleReload() }
    }

    // MARK: Row and cell views

    /// The view of a row, made when `makeIfNecessary` is set and the table is view based; nil outside the table.
    @objc(rowViewAtRow:makeIfNecessary:) func rowView(atRow row: Int, makeIfNecessary: Bool) -> NSTableRowView? {
        if let rowView = tableState.rowViews[row] { return rowView }
        guard makeIfNecessary, row >= 0, row < numberOfRows, tableState.queries.isViewBased else { return nil }
        return makeRowView(row)
    }

    /// The cell view at a column and row.
    @objc(viewAtColumn:row:makeIfNecessary:) func view(atColumn column: Int, row: Int, makeIfNecessary: Bool) -> NSView? {
        rowView(atRow: row, makeIfNecessary: makeIfNecessary)?.view(atColumn: column) as? NSView
    }

    /// The row of the row view a view is in, or -1.
    @objc(rowForView:) func row(for view: NSView) -> Int {
        var current: NSView? = view
        while let candidate = current {
            if let rowView = candidate as? NSTableRowView, rowView.tableView === self { return rowView.row }
            current = candidate.superview
        }
        return -1
    }

    /// The column of the cell view a view is in, or -1.
    @objc(columnForView:) func column(for view: NSView) -> Int {
        var current: NSView? = view
        while let candidate = current, let parent = candidate.superview {
            if let rowView = parent as? NSTableRowView, rowView.tableView === self { return rowView.cellViews.firstIndex { $0 === candidate } ?? -1 }
            current = parent
        }
        return -1
    }

    /// Calls the block with each row view the table has, by row.
    @objc(enumerateAvailableRowViewsUsingBlock:) func enumerateAvailableRowViews(_ handler: (NSTableRowView, Int) -> Void) {
        for (row, rowView) in tableState.rowViews.sorted(by: { $0.key < $1.key }) { handler(rowView, row) }
    }

    /// A cell view for an identifier: one whose row went, or one made from the nib registered for it; nil for neither.
    @objc(makeViewWithIdentifier:owner:) func makeView(withIdentifier identifier: NSUserInterfaceItemIdentifier, owner: Any?) -> NSView? {
        let key = identifier.rawValue
        if var pool = tableState.reusable[key], let view = pool.popLast() {
            tableState.reusable[key] = pool
            TableMessage.send(view, NSSelectorFromString("prepareForReuse"), nil)
            return view
        }
        guard let nib = tableState.nibs[key] else { return nil }
        var objects: NSArray?
        guard nib.instantiate(withOwner: owner, topLevelObjects: &objects),
              let view = objects?.compactMap({ $0 as? NSView }).first else { return nil }
        TableReuse.setIdentifier(key, of: view)
        return view
    }

    /// Registers the nib cell views with the identifier are made from; nil takes it out.
    @objc(registerNib:forIdentifier:) func register(_ nib: NSNib?, forIdentifier identifier: NSUserInterfaceItemIdentifier) {
        tableState.nibs[identifier.rawValue] = nib
    }

    /// The registered nibs by identifier, or nil when there are none.
    /// QUIRK: a table with no nibs registered gives nil, not an empty dictionary; observed on macOS 27.0.1 through NSTableView.registeredNibsByIdentifier, pinned by TableTests.
    @objc var registeredNibsByIdentifier: [NSUserInterfaceItemIdentifier: NSNib]? {
        guard !tableState.nibs.isEmpty else { return nil }
        return Dictionary(uniqueKeysWithValues: tableState.nibs.map { (NSUserInterfaceItemIdentifier($0.key), $0.value) })
    }

    /// A row view was added: the delegate hears.
    @objc(didAddRowView:forRow:) func didAdd(_ rowView: NSTableRowView, forRow row: Int) {
        tableState.queries.didAdd(rowView: rowView, row: row)
    }

    /// A row view was taken away: the delegate hears.
    @objc(didRemoveRowView:forRow:) func didRemove(_ rowView: NSTableRowView, forRow row: Int) {
        tableState.queries.didRemove(rowView: rowView, row: row)
    }

    // MARK: Editing

    /// The row being edited: none, as cells are not edited in place.
    @objc var editedRow: Int { -1 }
    /// The column being edited: none.
    @objc var editedColumn: Int { -1 }
    /// Editing a cell in place is not done.
    @objc(editColumn:row:withEvent:select:) func editColumn(_ column: Int, row: Int, with event: NSEvent?, select: Bool) {}

    // MARK: Clicks and keys

    /// A click on an outline's triangle opens or closes its item; elsewhere it selects the row under it, with the command key toggling and shift extending, and sends the action; a double click sends the double action.
    @objc(mouseDown:) public override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        let row = row(at: point)
        tableClickedRow = row
        tableClickedColumn = column(at: point)
        if tableState.queries.handleDisclosureClick(at: point, row: row) { return }
        let before = tableState.selection.rows
        if row >= 0 {
            if !tableState.queries.shouldSelect(row: row) { return }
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

    /// The up and down arrows move the selection; return sends the double action; an outline's left and right arrows close and open items.
    @objc(keyDown:) public override func keyDown(with event: NSEvent) {
        let current = tableState.selection.last
        let count = numberOfRows
        switch event.keyCode {
        case 125:
            let next = min(count - 1, current + 1)
            if next >= 0, tableState.queries.shouldSelect(row: next) { selectOnly(next) }
        case 126:
            let next = max(0, current - 1)
            if count > 0, tableState.queries.shouldSelect(row: next) { selectOnly(next) }
        case 36, 76:
            if let tableDouble, current >= 0 {
                tableClickedRow = current
                _ = sendAction(tableDouble, to: target)
            }
        default:
            if !tableState.queries.handleKey(event) { super.keyDown(with: event) }
        }
    }

    // MARK: Drawing

    /// The background, a cell-based table's selection and cells, then the grid.
    @objc(drawRect:) public override func draw(_ dirtyRect: NSRect) {
        drawBackground(inClipRect: dirtyRect)
        let queries = tableState.queries
        let count = numberOfRows
        if !queries.isViewBased, count > 0 {
            highlightSelection(inClipRect: dirtyRect)
            let range = rows(in: dirtyRect)
            let visible = visibleColumns
            for row in range.location..<(range.location + range.length) {
                // A cell the delegate gives for no column spans the row.
                if let cell = queries.delegateDataCell(column: nil, row: row) {
                    cell.controlView = self
                    cell.backgroundStyle = isRowSelected(row) && drawsEmphasized ? .emphasized : .normal
                    queries.willDisplay(cell: cell, column: nil, row: row)
                    cell.draw(withFrame: frameOfCell(atColumn: -1, row: row), in: self)
                    continue
                }
                for (index, column) in visible.enumerated() {
                    guard let all = tableColumnList.firstIndex(where: { $0 === column }),
                          let cell = preparedCell(atColumn: all, row: row) else { continue }
                    queries.drawDisclosure(row: row, column: column)
                    cell.draw(withFrame: frameOfCell(atColumn: index, row: row), in: self)
                }
            }
        }
        drawGrid(inClipRect: dirtyRect)
    }

    /// The cell drawn at a column and row: the delegate's or the column's, with the row's value, then the delegate's changes.
    @objc(preparedCellAtColumn:row:) func preparedCell(atColumn column: Int, row: Int) -> NSCell? {
        guard tableColumnList.indices.contains(column) else { return nil }
        let tableColumn = tableColumnList[column]
        let queries = tableState.queries
        guard let cell = queries.delegateDataCell(column: tableColumn, row: row) ?? (tableColumn.dataCell(forRow: row) as? NSCell) else { return nil }
        cell.controlView = self
        cell.objectValue = queries.objectValue(column: tableColumn, row: row)
        cell.backgroundStyle = isRowSelected(row) && drawsEmphasized ? .emphasized : .normal
        queries.willDisplay(cell: cell, column: tableColumn, row: row)
        return cell
    }

    /// Draws a row's cells.
    @objc(drawRow:clipRect:) func drawRow(_ row: Int, clipRect: NSRect) {
        for (index, column) in visibleColumns.enumerated() {
            guard let all = tableColumnList.firstIndex(where: { $0 === column }), let cell = preparedCell(atColumn: all, row: row) else { continue }
            cell.draw(withFrame: frameOfCell(atColumn: index, row: row), in: self)
        }
    }

    /// The background color, or alternating row colors that go on past the last row.
    @objc(drawBackgroundInClipRect:) func drawBackground(inClipRect clipRect: NSRect) {
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        let colors = NSColor.alternatingContentBackgroundColors
        (tableAlternating ? colors.first ?? backgroundColor : backgroundColor).setFill()
        clipRect.fill()
        guard tableAlternating, colors.count > 1 else { return }
        colors[1].setFill()
        let layout = geometry
        var row = 0
        var y = 0.0
        while y < max(Double(frame.height), Double(clipRect.maxY)) {
            let height = row < layout.rowCount ? layout.height(ofRow: row) : layout.pitch
            if row % 2 == 1, y + height > Double(clipRect.minY) {
                NSRect(x: clipRect.minX, y: y, width: clipRect.width, height: height).fill()
            }
            y += height
            row += 1
            if row > 100_000 { break }
        }
    }

    /// The grid lines the mask asks for.
    @objc(drawGridInClipRect:) func drawGrid(inClipRect clipRect: NSRect) {
        guard !tableGrid.isEmpty else { return }
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        gridColor.setFill()
        let layout = geometry
        if tableGrid.contains(.solidVerticalGridLineMask) {
            for span in layout.columnSpans { NSRect(x: span.x + span.width - 1, y: clipRect.minY, width: 1, height: clipRect.height).fill() }
        }
        if tableGrid.contains(.solidHorizontalGridLineMask) || tableGrid.contains(.dashedHorizontalGridLineMask) {
            for row in 0..<layout.rowCount {
                NSRect(x: clipRect.minX, y: layout.top(ofRow: row) + layout.height(ofRow: row) - 1, width: clipRect.width, height: 1).fill()
            }
        }
    }

    /// A cell-based table's selected rows' fill; view-based rows draw their own.
    @objc(highlightSelectionInClipRect:) func highlightSelection(inClipRect clipRect: NSRect) {
        guard !tableState.queries.isViewBased, tableHighlight != .none, numberOfRows > 0 else { return }
        let range = rows(in: clipRect)
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        (drawsEmphasized ? NSColor.selectedContentBackgroundColor : NSColor.unemphasizedSelectedContentBackgroundColor).setFill()
        for row in range.location..<(range.location + range.length) where isRowSelected(row) { rect(ofRow: row).fill() }
    }

    // MARK: Scrolling, dragging and direction

    /// Scrolls the row's rectangle into view.
    @objc(scrollRowToVisible:) func scrollRowToVisible(_ row: Int) {
        guard row >= 0, row < numberOfRows else { return }
        _ = scrollToVisible(rect(ofRow: row))
    }
    /// Every column shows already.
    @objc(scrollColumnToVisible:) func scrollColumnToVisible(_ column: Int) {}
    /// Whether a vertical drag starts dragging rows; yes at first.
    @objc var verticalMotionCanBeginDrag: Bool {
        get { tableVerticalDrag }
        set { tableVerticalDrag = newValue }
    }
    /// Keeps the operations a row drag allows, within the application or outside it.
    @objc(setDraggingSourceOperationMask:forLocal:) func setDraggingSourceOperationMask(_ mask: NSDragOperation, forLocal isLocal: Bool) {
        if isLocal { tableLocalDragMask = mask } else { tableExternalDragMask = mask }
    }
    /// The operations a row drag allows where it goes.
    ///
    /// QUIRK: until set, every operation within the application and none outside it; observed on
    /// macOS 27.0.1 through NSDraggingSource, pinned by ListControlTests.
    @objc(draggingSession:sourceOperationMaskForDraggingContext:)
    func draggingSession(_ session: NSDraggingSession, sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
        context == .withinApplication ? tableLocalDragMask : tableExternalDragMask
    }
    /// Whether an action applies to the table.
    ///
    /// QUIRK: selectAll: needs multiple selection and at least one row, deselectAll: needs an empty
    /// selection allowed and a selected row, and any other action applies; observed on macOS 27.0.1
    /// through NSUserInterfaceValidations, pinned by ListControlTests.
    @objc(validateUserInterfaceItem:) func validateUserInterfaceItem(_ item: any NSValidatedUserInterfaceItem) -> Bool {
        switch item.action {
        case #selector(NSTableView.selectAll(_:)): return allowsMultipleSelection && numberOfRows > 0
        case #selector(NSTableView.deselectAll(_:)): return allowsEmptySelection && !selectedRowIndexes.isEmpty
        default: return true
        }
    }
    /// Drops are not taken here.
    @objc(setDropRow:dropOperation:) func setDropRow(_ row: Int, dropOperation: NSTableView.DropOperation) {}
    /// How a drop target is shown; regular at first.
    @objc var draggingDestinationFeedbackStyle: NSTableView.DraggingDestinationFeedbackStyle {
        get { tableDropFeedback }
        set { tableDropFeedback = newValue }
    }
    /// The direction the columns run in; left to right at first.
    @objc public override var userInterfaceLayoutDirection: NSUserInterfaceLayoutDirection {
        get { tableDirection }
        set { tableDirection = newValue; needsDisplay = true }
    }
    /// Nothing is being edited.
    @objc(textDidEndEditing:) func textDidEndEditing(_ notification: Notification) {}

    // MARK: Dragging images, focus and editing

    // The calls deprecated before 10.9 are written in NSTableViewLegacy.m, as Swift cannot see them.

    /// Whether a drag of the rows can start at the point.
    /// QUIRK: the answer depends only on the point: YES when it falls on a row, past the last column too, whatever the rows given and whether the table is enabled; observed on macOS 27.0.1 through NSTableView.canDragRows(with:at:), pinned by ListControlTests.
    @objc(canDragRowsWithIndexes:atPoint:) func canDragRows(with rowIndexes: IndexSet, at mouseDownPoint: NSPoint) -> Bool {
        row(at: mouseDownPoint) >= 0
    }

    /// The rows' cells in the columns, drawn into an image the size of the rectangle that holds them; the offset is left as it is.
    @objc(dragImageForRowsWithIndexes:tableColumns:event:offset:) func dragImageForRows(with dragRows: IndexSet, tableColumns: [NSTableColumn], event dragEvent: NSEvent, offset dragImageOffset: NSPointPointer) -> NSImage {
        let columns = tableColumns.compactMap { column in self.tableColumns.firstIndex { $0 === column } }
        var cells: [(rect: NSRect, column: Int, row: Int)] = []
        for row in dragRows where row < numberOfRows {
            for column in columns { cells.append((frameOfCell(atColumn: column, row: row), column, row)) }
        }
        guard let first = cells.first else { return NSImage(size: .zero) }
        let bounds = cells.dropFirst().reduce(first.rect) { $0.union($1.rect) }
        let image = NSImage(size: bounds.size)
        image.lockFocusFlipped(true)
        for cell in cells {
            preparedCell(atColumn: cell.column, row: cell.row)?.draw(withFrame: cell.rect.offsetBy(dx: -bounds.minX, dy: -bounds.minY), in: self)
        }
        image.unlockFocus()
        return image
    }
    /// Whether a row's swipe actions are shown; they can only be hidden, and only in a table of views.
    /// QUIRK: setting it raises NSInternalInconsistencyException in a table of cells, and setting YES in a table of views raises NSTableViewException, leaving it NO; observed on macOS 27.0.1 through NSTableView.rowActionsVisible, pinned by ListControlTests.
    @objc var rowActionsVisible: Bool {
        get { tableRowActionsVisible }
        set {
            guard tableState.queries.isViewBased else {
                NSException(name: .internalInconsistencyException, reason: "setRowActionsVisible: is only for view based NSTableView").raise()
                return
            }
            guard !newValue else {
                NSException(name: NSExceptionName("NSTableViewException"), reason: "setEditing:YES not supported").raise()
                return
            }
            tableRowActionsVisible = false
        }
    }
    /// Whether the table's contents are fixed in place.
    @objc var usesStaticContents: Bool {
        get { tableStaticContents }
        set { tableStaticContents = newValue }
    }

    /// Whether editing may begin: the delegate is asked, and answers YES when it does not say.
    @objc(textShouldBeginEditing:) func textShouldBeginEditing(_ textObject: NSText) -> Bool {
        TableMessage.bool(tableModel.delegate, #selector(NSControlTextEditingDelegate.control(_:textShouldBeginEditing:)), self, textObject) ?? true
    }
    /// Nothing is being edited, so editing may end.
    /// QUIRK: the delegate is not asked; observed on macOS 27.0.1 through NSTableView.textShouldEndEditing(_:), pinned by ListControlTests.
    @objc(textShouldEndEditing:) func textShouldEndEditing(_ textObject: NSText) -> Bool { true }
    /// Editing began: the delegate and observers hear of it, with the field editor.
    @objc(textDidBeginEditing:) func textDidBeginEditing(_ notification: Notification) {
        postTextNotification(Notification.Name("NSControlTextDidBeginEditingNotification"), editor: notification.object, #selector(NSControlTextEditingDelegate.controlTextDidBeginEditing(_:)))
    }
    /// The text changed: the delegate and observers hear of it, with the field editor.
    @objc(textDidChange:) func textDidChange(_ notification: Notification) {
        postTextNotification(Notification.Name("NSControlTextDidChangeNotification"), editor: notification.object, #selector(NSControlTextEditingDelegate.controlTextDidChange(_:)))
    }

    /// Whether the cell may take the keyboard focus: an enabled cell other than a button, in an editable column.
    /// QUIRK: a button cell never takes the focus, and neither does a cell of a column that is not editable; observed on macOS 27.0.1 through NSTableView.shouldFocusCell(_:atColumn:row:), pinned by ListControlTests.
    @objc(shouldFocusCell:atColumn:row:) func shouldFocusCell(_ cell: NSCell, atColumn column: Int, row: Int) -> Bool {
        guard tableColumns.indices.contains(column), tableColumns[column].isEditable, cell.isEnabled else { return false }
        return !(cell is NSButtonCell)
    }
    /// The column whose cell has the focus, or -1.
    @objc func focusedColumn() -> Int { tableFocusedColumn }
    /// Sets the column whose cell has the focus; any number is kept.
    @objc(setFocusedColumn:) func setFocusedColumn(_ focusedColumn: Int) { tableFocusedColumn = focusedColumn }

    /// Clicks a button cell: it takes its next state, and the data source is given the new value; other cells do nothing.
    /// QUIRK: the table's action is not sent; observed on macOS 27.0.1 through NSTableView.performClickOnCell(atColumn:row:), pinned by ListControlTests.
    @objc(performClickOnCellAtColumn:row:) func performClickOnCell(atColumn column: Int, row: Int) {
        guard tableColumns.indices.contains(column), let cell = preparedCell(atColumn: column, row: row) as? NSButtonCell else { return }
        cell.setNextState()
        _ = TableMessage.send(tableModel.dataSource, #selector(NSTableViewDataSource.tableView(_:setObjectValue:for:row:)), self, NSNumber(value: cell.state.rawValue), tableColumns[column], row: row)
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeTableViewState(coder)
    }
}

extension NSTableView {
    /// Posts a control text notification with the field editor, after telling the delegate.
    @nonobjc func postTextNotification(_ name: Notification.Name, editor: Any?, _ selector: Selector) {
        let notification = Notification(name: name, object: self, userInfo: editor.map { ["NSFieldEditor": $0] })
        _ = TableMessage.send(tableModel.delegate, selector, notification as NSNotification)
        NotificationCenter.default.post(notification)
    }

    /// The table's state, for the classes of the table family.
    @nonobjc var tableModel: TableState { tableState }

    /// The columns that are shown.
    @nonobjc var visibleColumns: [NSTableColumn] { tableColumns.filter { !$0.isHidden } }

    /// The geometry with the shown columns' widths.
    @nonobjc var geometry: TableGeometry {
        _ = numberOfRows
        var value = tableModel.geometry
        value.columnWidths = visibleColumns.map { Double($0.width) }
        return value
    }

    /// Whether the selection shows in the accent color: while the table, or a view in it, is the key window's first responder.
    @nonobjc var drawsEmphasized: Bool {
        guard let window, window.isKeyWindow, let responder = window.firstResponder as? NSView else { return false }
        return responder === self || responder.isDescendant(of: self)
    }

    /// A new data source: the rows are read again, at once for an outline when it is next asked, else when the run loop turns.
    @nonobjc func setDataSourceObject(_ value: AnyObject?) {
        tableModel.dataSource = value
        tableModel.loaded = false
        scheduleReload()
    }

    @nonobjc func setDelegateObject(_ value: AnyObject?) {
        tableModel.delegate = value
        scheduleReload()
    }

    /// The first reload, when the run loop next turns, as a table loads itself once it has a data source.
    @nonobjc func scheduleReload() {
        guard !tableModel.loaded else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self, !self.tableModel.loaded else { return }
            self.reloadData()
        }
    }

    /// Asks for the rows' heights again, keeping the row count.
    @nonobjc func measureRows() { measureRows(count: tableModel.geometry.rowCount) }

    /// Gives `count` rows their heights: the delegate's, or the standard height.
    @nonobjc func measureRows(count: Int) {
        let queries = tableModel.queries
        tableModel.geometry.measure(rowCount: count, height: queries.hasHeights ? { row in queries.heightFromDelegate(row: row).map(Double.init) } : nil)
    }

    /// The selection changed: the rows show it, and the delegate and the default center hear.
    @nonobjc func selectionChanged(from before: [Int]) {
        guard before != tableModel.selection.rows else { return }
        refreshSelection()
        guard tableModel.selectionPostingOff == 0 else {
            tableModel.selectionPostPending = true
            return
        }
        postSelectionChange()
    }

    /// The delegate and the default center hear that the selection changed.
    @nonobjc func postSelectionChange() {
        let names = tableModel.queries.selectionDidChange
        let notification = Notification(name: Notification.Name(names.notification), object: self)
        TableMessage.send(tableModel.delegate, names.selector, notification as NSNotification)
        NotificationCenter.default.post(notification)
    }

    /// Selects one row, as the arrow keys do, and the delegate hears.
    @nonobjc func selectOnly(_ row: Int) {
        let before = tableModel.selection.rows
        tableModel.selection.select([row], extending: false, rowCount: numberOfRows)
        tableModel.anchor = row
        selectionChanged(from: before)
    }

    /// The row views show the selection.
    @nonobjc func refreshSelection() {
        for (row, rowView) in tableModel.rowViews {
            rowView.isSelected = isRowSelected(row)
            rowView.updateBackgroundStyle()
        }
        needsDisplay = true
    }

    /// The clip view changed size: the columns fill its width as the autoresizing style asks, and the table is laid out again.
    @nonobjc func clipResized() {
        if columnAutoresizingStyle != .noColumnAutoresizing, let clip = superview as? NSClipView {
            let visible = visibleColumns
            let widths = ColumnSizing.fit(visible.map(\.sizing), spacing: intercellSpacing.width, available: clip.bounds.width,
                                          style: Int(columnAutoresizingStyle.rawValue))
            for (column, width) in zip(visible, widths) where column.width != width { column.width = width }
        }
        tile()
    }

    /// A column's width changed: the table and its rows are laid out again.
    @nonobjc func columnResized() {
        for (_, rowView) in tableModel.rowViews { recycle(rowView) }
        tableModel.rowViews = [:]
        tile()
        headerView?.needsDisplay = true
    }

    /// The rows shown have views, made at once; so do those a screen above and below, made one at a time later, ready to scroll in. The others' views are kept for reuse.
    @nonobjc func updateRowViews() {
        let count = tableModel.geometry.rowCount
        guard tableModel.loaded, tableModel.queries.isViewBased, count > 0 else {
            for (_, rowView) in tableModel.rowViews { recycle(rowView) }
            tableModel.rowViews = [:]
            return
        }
        let shown = visibleRect
        let visible: Set<Int>, nearby: Set<Int>
        func rowSet(_ rect: NSRect) -> Set<Int> {
            let range = rows(in: rect)
            return Set(range.location..<(range.location + range.length))
        }
        if shown.height <= 0 {
            visible = Set(0..<min(count, 50))
            nearby = visible
        } else {
            visible = rowSet(NSRect(x: 0, y: shown.minY, width: frame.width, height: shown.height))
            nearby = rowSet(NSRect(x: 0, y: shown.minY - shown.height, width: frame.width, height: shown.height * 3))
        }
        for (row, rowView) in tableModel.rowViews where !nearby.contains(row) && !visible.contains(row) {
            recycle(rowView)
            tableModel.rowViews[row] = nil
        }
        for row in visible.sorted() where tableModel.rowViews[row] == nil { makeRowView(row) }
        if nearby.contains(where: { tableModel.rowViews[$0] == nil }) { prepareNearbyRows() }
    }

    /// Makes the view of the row nearest the middle that has none, when the app is next idle, then the next.
    @nonobjc func prepareNearbyRows() {
        guard !tableModel.preparingRows else { return }
        tableModel.preparingRows = true
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(1)) { [weak self] in
            guard let self else { return }
            self.tableModel.preparingRows = false
            let count = self.tableModel.geometry.rowCount
            guard self.tableModel.loaded, self.tableModel.queries.isViewBased, count > 0 else { return }
            let shown = self.visibleRect
            guard shown.height > 0 else { return }
            let range = self.rows(in: NSRect(x: 0, y: shown.minY - shown.height, width: self.frame.width, height: shown.height * 3))
            let middle = shown.midY
            let missing = (range.location..<(range.location + range.length)).filter { self.tableModel.rowViews[$0] == nil }
                .min { abs(self.rect(ofRow: $0).midY - middle) < abs(self.rect(ofRow: $1).midY - middle) }
            guard let row = missing else { return }
            self.makeRowView(row)
            self.prepareNearbyRows()
        }
    }

    /// Makes a row's view: the delegate's or a plain one, with the delegate's cell views for each shown column (one across the row for a group row) placed in their cells' frames.
    @nonobjc @discardableResult func makeRowView(_ row: Int) -> NSTableRowView {
        let queries = tableModel.queries
        let rowView = queries.rowViewFromDelegate(row: row) ?? NSTableRowView(frame: .zero)
        rowView.tableView = self
        rowView.row = row
        rowView.isGroupRowStyle = queries.isGroup(row: row)
        rowView.isSelected = isRowSelected(row)
        placeRowView(rowView, row: row)
        let respondsToValues = TableMessage.responds(tableModel.dataSource, queries.objectValueSelector)
        for (index, column) in visibleColumns.enumerated() {
            guard let cell = queries.viewFromDelegate(column: rowView.isGroupRowStyle ? nil : column, row: row) else { continue }
            if cell.superview !== rowView { rowView.addSubview(cell) }
            var frame = frameOfCell(atColumn: index, row: row)
            frame.origin.y = (rowView.frame.height - frame.height) / 2
            if rowView.isGroupRowStyle { frame = NSRect(origin: .zero, size: rowView.frame.size) }
            cell.frame = frame
            if let cellView = cell as? NSTableCellView {
                if respondsToValues {
                    cellView.objectValue = queries.objectValue(column: column, row: row)
                } else if cellView.objectValue == nil, let item = queries.item(forRow: row) {
                    cellView.objectValue = item
                }
            }
            rowView.cellViews.append(cell)
            if rowView.isGroupRowStyle { break }
        }
        rowView.updateBackgroundStyle()
        tableModel.rowViews[row] = rowView
        if rowView.superview !== self { addSubview(rowView) }
        didAdd(rowView, forRow: row)
        return rowView
    }

    /// A row view's frame: its row's rectangle across the table.
    @nonobjc func placeRowView(_ rowView: NSTableRowView, row: Int) {
        let rect = rect(ofRow: row)
        rowView.frame = NSRect(x: 0, y: rect.minY, width: frame.width, height: rect.height)
    }

    /// A row view's cell views are kept to be made again for other rows, and the row view leaves the table.
    @nonobjc func recycle(_ rowView: NSTableRowView) {
        didRemove(rowView, forRow: rowView.row)
        for cell in rowView.cellViews {
            cell.removeFromSuperview()
            if let identifier = TableReuse.identifier(of: cell) { tableModel.reusable[identifier, default: []].append(cell) }
        }
        rowView.cellViews = []
        rowView.removeFromSuperview()
    }
}

/// The reuse identifier of a cell view a table made, kept with the view.
enum TableReuse {
    private static var key = 0

    /// The identifier a view was made for, or nil.
    static func identifier(of view: NSView) -> String? {
        withUnsafePointer(to: &key) { objc_getAssociatedObject(view, $0) as? String }
    }

    /// Records the identifier a view was made for.
    static func setIdentifier(_ identifier: String?, of view: NSView) {
        withUnsafePointer(to: &key) { objc_setAssociatedObject(view, $0, identifier, .OBJC_ASSOCIATION_COPY_NONATOMIC) }
    }
}

extension NSTableColumn {
    /// The column's width and limits, as the table's width is shared out.
    @nonobjc var sizing: ColumnSizing {
        ColumnSizing(width: Double(width), minWidth: Double(minWidth), maxWidth: Double(maxWidth), autoresizes: resizingMask.contains(.autoresizingMask))
    }
}
#endif
