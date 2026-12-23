#if os(macOS)
import AppKitPrivate
import Foundation

/// What a grid view keeps.
final class GridState {
    var rows: [NSGridRow] = []
    var columns: [NSGridColumn] = []
    /// By row, then column.
    var cells: [[NSGridCell]] = []
    // QUIRK: a new grid places views at the leading edge and the top, aligns
    // rows by nothing and has 6 points between rows and columns. Observed
    // by reading a new grid's properties on macOS 27.0.1; pinned by
    // GridViewTests.
    var xPlacement = NSGridCell.Placement.leading
    var yPlacement = NSGridCell.Placement.top
    var rowAlignment = NSGridRow.Alignment.none
    var rowSpacing: CGFloat = 6
    var columnSpacing: CGFloat = 6
}

/// A view that stands for an empty cell.
private let emptyCellView = NSView(frame: .zero)

@objc @implementation
extension NSGridView {
    @nonobjc final let gridState = GridState()

    /// Makes a grid view from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        applyArchivedGrid(coder)
    }

    @objc(initWithFrame:) override init(frame frameRect: NSRect) { super.init(frame: frameRect) }
    @objc override init() { super.init() }

    @objc var numberOfRows: Int { gridState.rows.count }
    @objc var numberOfColumns: Int { gridState.columns.count }
    @objc(rowAtIndex:) func row(at index: Int) -> NSGridRow { gridState.rows[index] }
    @objc(columnAtIndex:) func column(at index: Int) -> NSGridColumn { gridState.columns[index] }
    @objc(indexOfRow:) func index(of row: NSGridRow) -> Int { gridState.rows.firstIndex { $0 === row } ?? NSNotFound }
    @objc(indexOfColumn:) func index(of column: NSGridColumn) -> Int { gridState.columns.firstIndex { $0 === column } ?? NSNotFound }

    @objc(cellAtColumnIndex:rowIndex:) func cell(atColumnIndex columnIndex: Int, rowIndex: Int) -> NSGridCell {
        gridState.cells[rowIndex][columnIndex]
    }

    @objc(cellForView:) func cell(for view: NSView) -> NSGridCell? {
        var ancestor: NSView? = view
        while let candidate = ancestor, candidate !== self {
            for row in gridState.cells {
                if let cell = row.first(where: { $0.cellState.head == nil && $0.cellState.content === candidate }) { return cell }
            }
            ancestor = candidate.superview
        }
        return nil
    }

    @objc(addRowWithViews:) func addRow(with views: [NSView]) -> NSGridRow { insertRow(at: gridState.rows.count, with: views) }

    /// Columns are added for views beyond the last one.
    @objc(insertRowAtIndex:withViews:) func insertRow(at index: Int, with views: [NSView]) -> NSGridRow {
        while gridState.columns.count < views.count { _ = insertColumn(at: gridState.columns.count, with: []) }
        let row = NSGridRow()
        row.trackState.grid = self
        let at = max(0, min(index, gridState.rows.count))
        gridState.rows.insert(row, at: at)
        gridState.cells.insert(gridState.columns.map { _ in NSGridCell() }, at: at)
        for (column, cell) in gridState.cells[at].enumerated() {
            cell.cellState.grid = self
            if column < views.count { cell.contentView = views[column] }
        }
        needsLayout = true
        return row
    }

    @objc(addColumnWithViews:) func addColumn(with views: [NSView]) -> NSGridColumn { insertColumn(at: gridState.columns.count, with: views) }

    /// Rows are added for views beyond the last one.
    @objc(insertColumnAtIndex:withViews:) func insertColumn(at index: Int, with views: [NSView]) -> NSGridColumn {
        while gridState.rows.count < views.count { _ = insertRow(at: gridState.rows.count, with: []) }
        let column = NSGridColumn()
        column.trackState.grid = self
        let at = max(0, min(index, gridState.columns.count))
        gridState.columns.insert(column, at: at)
        for row in gridState.cells.indices {
            let cell = NSGridCell()
            cell.cellState.grid = self
            gridState.cells[row].insert(cell, at: at)
            if row < views.count { cell.contentView = views[row] }
        }
        needsLayout = true
        return column
    }

    /// Whether any cell of the row or column is part of a merged cell.
    @nonobjc private final func hasMerged(row: Int? = nil, column: Int? = nil) -> Bool {
        let cells = row.map { gridState.cells[$0] } ?? gridState.cells.map { $0[column!] }
        return cells.contains { cell in
            cell.cellState.head != nil || gridState.cells.joined().contains { $0.cellState.head === cell }
        }
    }

    /// QUIRK: a row or column holding a merged cell cannot be moved or
    /// removed: that raises NSInternalInconsistencyException. Observed for
    /// rows with -moveRowAtIndex:toIndex: and -removeRowAtIndex: on macOS
    /// 27.0.1; pinned by GridViewTests.
    @nonobjc private final func refuseMerged(row: Int? = nil, column: Int? = nil, _ what: String) {
        guard hasMerged(row: row, column: column) else { return }
        NSException(name: .internalInconsistencyException, reason: "The \(row != nil ? "row" : "column") at index \(row ?? column!) contains a merged cell and cannot be \(what).").raise()
    }

    @objc(moveRowAtIndex:toIndex:) func moveRow(at fromIndex: Int, to toIndex: Int) {
        refuseMerged(row: fromIndex, "moved")
        gridState.rows.insert(gridState.rows.remove(at: fromIndex), at: toIndex)
        gridState.cells.insert(gridState.cells.remove(at: fromIndex), at: toIndex)
        needsLayout = true
    }

    @objc(moveColumnAtIndex:toIndex:) func moveColumn(at fromIndex: Int, to toIndex: Int) {
        refuseMerged(column: fromIndex, "moved")
        gridState.columns.insert(gridState.columns.remove(at: fromIndex), at: toIndex)
        for row in gridState.cells.indices { gridState.cells[row].insert(gridState.cells[row].remove(at: fromIndex), at: toIndex) }
        needsLayout = true
    }

    /// QUIRK: the removed cells' views stay subviews of the grid. Observed
    /// from a removed row's view's superview on macOS 27.0.1; pinned by
    /// GridViewTests.
    @objc(removeRowAtIndex:) func removeRow(at index: Int) {
        refuseMerged(row: index, "removed")
        for cell in gridState.cells.remove(at: index) { cell.cellState.grid = nil }
        gridState.rows.remove(at: index).trackState.grid = nil
        needsLayout = true
    }

    @objc(removeColumnAtIndex:) func removeColumn(at index: Int) {
        refuseMerged(column: index, "removed")
        for row in gridState.cells.indices { gridState.cells[row].remove(at: index).cellState.grid = nil }
        gridState.columns.remove(at: index).trackState.grid = nil
        needsLayout = true
    }

    @objc(mergeCellsInHorizontalRange:verticalRange:) func mergeCells(inHorizontalRange hRange: NSRange, verticalRange vRange: NSRange) {
        let columns = hRange.location..<(hRange.location + hRange.length), rows = vRange.location..<(vRange.location + vRange.length)
        guard !columns.isEmpty, !rows.isEmpty, rows.upperBound <= gridState.cells.count, columns.upperBound <= gridState.columns.count else { return }
        let head = gridState.cells[rows.lowerBound][columns.lowerBound]
        head.cellState.head = nil
        for row in rows {
            for column in columns where !(row == rows.lowerBound && column == columns.lowerBound) {
                gridState.cells[row][column].cellState.head = head
            }
        }
        needsLayout = true
    }

    @objc var xPlacement: NSGridCell.Placement {
        get { gridState.xPlacement }
        set { gridState.xPlacement = newValue; needsLayout = true }
    }

    @objc var yPlacement: NSGridCell.Placement {
        get { gridState.yPlacement }
        set { gridState.yPlacement = newValue; needsLayout = true }
    }

    @objc var rowAlignment: NSGridRow.Alignment {
        get { gridState.rowAlignment }
        set { gridState.rowAlignment = newValue; needsLayout = true }
    }

    @objc var rowSpacing: CGFloat {
        get { gridState.rowSpacing }
        set { gridState.rowSpacing = newValue; needsLayout = true }
    }

    @objc var columnSpacing: CGFloat {
        get { gridState.columnSpacing }
        set { gridState.columnSpacing = newValue; needsLayout = true }
    }

    // MARK: Layout

    /// The grid's rows, columns and views, as the layout reads them.
    @nonobjc final var gridLayout: (layout: GridLayout, views: [NSView]) {
        func track(_ size: CGFloat, _ before: CGFloat, _ after: CGFloat, _ hidden: Bool) -> GridTrack {
            GridTrack(size: size == NSGridView.sizedForContent ? nil : Double(size), padding: (Double(before), Double(after)), hidden: hidden)
        }
        let rows = gridState.rows.map { track($0.height, $0.topPadding, $0.bottomPadding, $0.isHidden) }
        let columns = gridState.columns.map { track($0.width, $0.leadingPadding, $0.trailingPadding, $0.isHidden) }
        var items: [GridItem] = [], views: [NSView] = []
        for (r, row) in gridState.cells.enumerated() {
            for (c, cell) in row.enumerated() where cell.cellState.head == nil {
                guard let view = cell.cellState.content else { continue }
                var rowSpan = 1, columnSpan = 1
                while r + rowSpan < gridState.cells.count, gridState.cells[r + rowSpan][c].cellState.head === cell { rowSpan += 1 }
                while c + columnSpan < gridState.columns.count, gridState.cells[r][c + columnSpan].cellState.head === cell { columnSpan += 1 }
                // A view with no width of its own takes the cell's.
                let flexible = view.intrinsicContentSize.width < 0
                items.append(GridItem(row: r, column: c, rows: rowSpan, columns: columnSpan, size: NSGridView.naturalSize(view).viewSize,
                                      x: flexible ? .fill : GridPlacement(rawValue: cell.resolvedX.rawValue) ?? .leading,
                                      y: GridPlacement(rawValue: cell.resolvedY.rawValue) ?? .leading))
                views.append(view)
            }
        }
        return (GridLayout(rows: rows, columns: columns, items: items, rowSpacing: Double(gridState.rowSpacing),
                           columnSpacing: Double(gridState.columnSpacing)), views)
    }

    /// A view's intrinsic size where it has one, else its fitting size.
    @nonobjc static func naturalSize(_ view: NSView) -> NSSize {
        let intrinsic = view.intrinsicContentSize
        if intrinsic.width >= 0 && intrinsic.height >= 0 { return intrinsic }
        let fitting = view.fittingSize
        return NSSize(width: intrinsic.width >= 0 ? intrinsic.width : fitting.width, height: intrinsic.height >= 0 ? intrinsic.height : fitting.height)
    }

    @objc public override var fittingSize: NSSize { NSSize(gridLayout.layout.fittingSize) }

    @objc(setFrameSize:) public override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        needsLayout = true
    }

    /// Views in hidden rows and columns are hidden; the rest go in their cells.
    @objc public override func layout() {
        let (layout, views) = gridLayout
        let frames = layout.frames(in: bounds.size.viewSize)
        for (index, view) in views.enumerated() {
            let hidden = layout.isHidden(layout.items[index])
            if view.isHidden != hidden { view.isHidden = hidden }
            guard let frame = frames[index] else { continue }
            let y = isFlipped ? frame.minY : Double(bounds.height) - frame.minY - frame.height
            let rect = NSRect(x: frame.minX, y: y, width: frame.width, height: frame.height)
            if view.frame != rect { view.frame = rect }
        }
        super.layout()
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeGridViewState(coder)
    }
}

@objc @implementation
extension NSGridCell {
    @nonobjc final let cellState = GridCellState()

    @objc override init() { super.init() }

    /// Reads a cell from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        read(coder)
    }

    /// Writes a cell to an archive.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) { write(coder) }

    @objc class var emptyContentView: NSView { emptyCellView }

    /// QUIRK: replacing or clearing a cell's view leaves the old view a
    /// subview of the grid, and the empty content view clears the cell
    /// without being added. Observed from the views' superviews on macOS
    /// 27.0.1; pinned by GridViewTests.
    @objc var contentView: NSView? {
        get { (cellState.head ?? self).cellState.content }
        set {
            let view = newValue === emptyCellView ? nil : newValue
            cellState.content = view
            guard let grid = cellState.grid else { return }
            if let view, view.superview !== grid { grid.addSubview(view) }
            grid.needsLayout = true
        }
    }

    /// The cell's row and column indexes in its grid.
    @nonobjc private final var position: (row: Int, column: Int)? {
        guard let grid = cellState.grid else { return nil }
        for (r, row) in grid.gridState.cells.enumerated() {
            if let c = row.firstIndex(where: { $0 === self }) { return (r, c) }
        }
        return nil
    }

    @objc weak var row: NSGridRow? { position.flatMap { cellState.grid?.gridState.rows[$0.row] } }
    @objc weak var column: NSGridColumn? { position.flatMap { cellState.grid?.gridState.columns[$0.column] } }

    @objc var xPlacement: NSGridCell.Placement {
        get { cellState.xPlacement }
        set { cellState.xPlacement = newValue; cellState.grid?.needsLayout = true }
    }

    @objc var yPlacement: NSGridCell.Placement {
        get { cellState.yPlacement }
        set { cellState.yPlacement = newValue; cellState.grid?.needsLayout = true }
    }

    @objc var rowAlignment: NSGridRow.Alignment {
        get { cellState.rowAlignment }
        set { cellState.rowAlignment = newValue; cellState.grid?.needsLayout = true }
    }

    @objc var customPlacementConstraints: [NSLayoutConstraint] {
        get { cellState.customPlacementConstraints }
        set { cellState.customPlacementConstraints = newValue }
    }

    /// The placement across: the cell's, its column's, then the grid's.
    @nonobjc final var resolvedX: NSGridCell.Placement {
        if cellState.xPlacement != .inherited { return cellState.xPlacement }
        if let column, column.xPlacement != .inherited { return column.xPlacement }
        return cellState.grid?.xPlacement ?? .leading
    }

    /// The placement down: the cell's, its row's, then the grid's. A row
    /// aligned by baseline centres its views, which lines them up when they
    /// are about as tall as their text.
    @nonobjc final var resolvedY: NSGridCell.Placement {
        if cellState.yPlacement != .inherited { return cellState.yPlacement }
        guard let grid = cellState.grid, let row else { return .top }
        if row.yPlacement != .inherited { return row.yPlacement }
        let alignment = cellState.rowAlignment != .inherited ? cellState.rowAlignment
            : row.rowAlignment != .inherited ? row.rowAlignment : grid.rowAlignment
        if alignment == .firstBaseline || alignment == .lastBaseline { return .center }
        return grid.yPlacement
    }
}

/// What a grid cell keeps.
final class GridCellState {
    weak var grid: NSGridView?
    /// The first cell of the merged cells this one is part of.
    weak var head: NSGridCell?
    var content: NSView?
    var xPlacement = NSGridCell.Placement.inherited
    var yPlacement = NSGridCell.Placement.inherited
    var rowAlignment = NSGridRow.Alignment.inherited
    var customPlacementConstraints: [NSLayoutConstraint] = []
}

/// What a grid row or column keeps.
final class GridTrackState {
    weak var grid: NSGridView?
    var placement = NSGridCell.Placement.inherited
    var rowAlignment = NSGridRow.Alignment.inherited
    // QUIRK: a row's height and a column's width start as
    // NSGridViewSizeForContent, the smallest normal float. Observed on
    // macOS 27.0.1; pinned by GridViewTests.
    var size = NSGridView.sizedForContent
    var before: CGFloat = 0
    var after: CGFloat = 0
    var hidden = false
    /// The cells an archived row holds, until its grid takes them.
    var archivedCells: [NSGridCell] = []
}

@objc @implementation
extension NSGridRow {
    @nonobjc final let trackState = GridTrackState()

    @objc override init() { super.init() }

    /// Reads a row from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        read(coder)
    }

    /// Writes a row to an archive.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) { write(coder) }

    @nonobjc private final var index: Int? { trackState.grid?.gridState.rows.firstIndex { $0 === self } }

    @objc weak var gridView: NSGridView? { trackState.grid }
    @objc var numberOfCells: Int { trackState.grid?.numberOfColumns ?? 0 }
    @objc(cellAtIndex:) func cell(at index: Int) -> NSGridCell { trackState.grid!.cell(atColumnIndex: index, rowIndex: self.index!) }

    @objc var yPlacement: NSGridCell.Placement {
        get { trackState.placement }
        set { trackState.placement = newValue; trackState.grid?.needsLayout = true }
    }

    @objc var rowAlignment: NSGridRow.Alignment {
        get { trackState.rowAlignment }
        set { trackState.rowAlignment = newValue; trackState.grid?.needsLayout = true }
    }

    @objc var height: CGFloat {
        get { trackState.size }
        set { trackState.size = newValue; trackState.grid?.needsLayout = true }
    }

    @objc var topPadding: CGFloat {
        get { trackState.before }
        set { trackState.before = newValue; trackState.grid?.needsLayout = true }
    }

    @objc var bottomPadding: CGFloat {
        get { trackState.after }
        set { trackState.after = newValue; trackState.grid?.needsLayout = true }
    }

    @objc(hidden) var isHidden: Bool {
        @objc(isHidden) get { trackState.hidden }
        set { trackState.hidden = newValue; trackState.grid?.needsLayout = true }
    }

    @objc(mergeCellsInRange:) func mergeCells(in range: NSRange) {
        guard let index else { return }
        trackState.grid?.mergeCells(inHorizontalRange: range, verticalRange: NSRange(location: index, length: 1))
    }
}

@objc @implementation
extension NSGridColumn {
    @nonobjc final let trackState = GridTrackState()

    @objc override init() { super.init() }

    /// Reads a column from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        read(coder)
    }

    /// Writes a column to an archive.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) { write(coder) }

    @nonobjc private final var index: Int? { trackState.grid?.gridState.columns.firstIndex { $0 === self } }

    @objc weak var gridView: NSGridView? { trackState.grid }
    @objc var numberOfCells: Int { trackState.grid?.numberOfRows ?? 0 }
    @objc(cellAtIndex:) func cell(at index: Int) -> NSGridCell { trackState.grid!.cell(atColumnIndex: self.index!, rowIndex: index) }

    @objc var xPlacement: NSGridCell.Placement {
        get { trackState.placement }
        set { trackState.placement = newValue; trackState.grid?.needsLayout = true }
    }

    @objc var width: CGFloat {
        get { trackState.size }
        set { trackState.size = newValue; trackState.grid?.needsLayout = true }
    }

    @objc var leadingPadding: CGFloat {
        get { trackState.before }
        set { trackState.before = newValue; trackState.grid?.needsLayout = true }
    }

    @objc var trailingPadding: CGFloat {
        get { trackState.after }
        set { trackState.after = newValue; trackState.grid?.needsLayout = true }
    }

    @objc(hidden) var isHidden: Bool {
        @objc(isHidden) get { trackState.hidden }
        set { trackState.hidden = newValue; trackState.grid?.needsLayout = true }
    }

    @objc(mergeCellsInRange:) func mergeCells(in range: NSRange) {
        guard let index else { return }
        trackState.grid?.mergeCells(inHorizontalRange: NSRange(location: index, length: 1), verticalRange: range)
    }
}
#endif
