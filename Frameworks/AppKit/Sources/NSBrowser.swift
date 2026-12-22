#if os(macOS)
import AppKitPrivate
import Foundation

// A browser shows a hierarchy as columns. Its delegate gives the rows either
// as items (the root item's children, then each selected item's children) or,
// for an older delegate, as cells of a matrix per column. The loaded columns
// and their selections are a BrowserColumns model; the browser makes and
// keeps the cells that show the rows, places the columns in equal slots and
// draws them.

/// What a browser keeps beyond its settings: the loaded columns, their cells and matrices, and the clicked row.
final class BrowserState {
    var columns = BrowserColumns<AnyObject>()
    var cells: [[Int: NSCell]] = []
    var matrices: [NSMatrix] = []
    var matrixClass: AnyClass = NSMatrix.self
    var firstVisible = 0
    var clickedColumn = -1
    var clickedRow = -1
    var widths: [Int: CGFloat] = [:]
    var defaultWidth: CGFloat = -1
    var rowHeight: CGFloat = 24
    var autosaveName = ""
    var localMask: NSDragOperation = .every
    var remoteMask: NSDragOperation = []
    var backgroundColor: NSColor = .controlBackgroundColor
}

/// The messages a browser sends its delegate, each when the delegate answers it.
private enum BrowserMessage {
    static func function<F>(_ receiver: AnyObject?, _ selector: Selector, as type: F.Type) -> (AnyObject, F)? {
        guard let object = receiver as? NSObject, object.responds(to: selector) else { return nil }
        return (object, unsafeBitCast(object.method(for: selector), to: F.self))
    }
    /// (browser) -> id.
    static func object(_ receiver: AnyObject?, _ selector: Selector, _ browser: NSBrowser) -> AnyObject?? {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject) -> Unmanaged<AnyObject>?
        return function(receiver, selector, as: F.self).map { $0.1($0.0, selector, browser)?.takeUnretainedValue() }
    }
    /// (browser, NSInteger) -> NSInteger.
    static func integer(_ receiver: AnyObject?, _ selector: Selector, _ browser: NSBrowser, _ index: Int) -> Int? {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject, Int) -> Int
        return function(receiver, selector, as: F.self).map { $0.1($0.0, selector, browser, index) }
    }
    /// (browser, NSInteger) -> id.
    static func object(_ receiver: AnyObject?, _ selector: Selector, _ browser: NSBrowser, _ index: Int) -> AnyObject?? {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject, Int) -> Unmanaged<AnyObject>?
        return function(receiver, selector, as: F.self).map { $0.1($0.0, selector, browser, index)?.takeUnretainedValue() }
    }
    /// (browser, id, NSInteger, NSInteger) -> void, as browser:willDisplayCell:atRow:column:.
    static func send(_ receiver: AnyObject?, _ selector: Selector, _ browser: NSBrowser, _ object: AnyObject, _ row: Int, _ column: Int) {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject, AnyObject, Int, Int) -> Void
        function(receiver, selector, as: F.self).map { $0.1($0.0, selector, browser, object, row, column) }
    }
    /// (browser, NSInteger, id) -> void, as browser:createRowsForColumn:inMatrix:.
    static func send(_ receiver: AnyObject?, _ selector: Selector, _ browser: NSBrowser, _ column: Int, _ object: AnyObject) -> Bool {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject, Int, AnyObject) -> Void
        guard let (target, call) = function(receiver, selector, as: F.self) else { return false }
        call(target, selector, browser, column, object)
        return true
    }
    /// (browser, NSInteger) -> BOOL, as browser:isColumnValid:.
    static func bool(_ receiver: AnyObject?, _ selector: Selector, _ browser: NSBrowser, _ index: Int) -> Bool? {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject, Int) -> ObjCBool
        return function(receiver, selector, as: F.self).map { $0.1($0.0, selector, browser, index).boolValue }
    }
    /// (browser, id, NSInteger) -> BOOL, as browser:selectCellWithString:inColumn:.
    static func bool(_ receiver: AnyObject?, _ selector: Selector, _ browser: NSBrowser, _ object: AnyObject, _ column: Int) -> Bool? {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject, AnyObject, Int) -> ObjCBool
        return function(receiver, selector, as: F.self).map { $0.1($0.0, selector, browser, object, column).boolValue }
    }
    /// (browser, id, NSInteger, id) -> BOOL, as browser:canDragRowsWithIndexes:inColumn:withEvent:.
    static func bool(_ receiver: AnyObject?, _ selector: Selector, _ browser: NSBrowser, _ a: AnyObject, _ column: Int, _ b: AnyObject) -> Bool? {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject, AnyObject, Int, AnyObject) -> ObjCBool
        return function(receiver, selector, as: F.self).map { $0.1($0.0, selector, browser, a, column, b).boolValue }
    }
    /// (browser, id, NSInteger, id, NSPointPointer) -> id, as browser:draggingImageForRowsWithIndexes:inColumn:withEvent:offset:.
    static func image(_ receiver: AnyObject?, _ selector: Selector, _ browser: NSBrowser, _ a: AnyObject, _ column: Int, _ b: AnyObject, _ offset: NSPointPointer?) -> AnyObject?? {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject, AnyObject, Int, AnyObject, NSPointPointer?) -> Unmanaged<AnyObject>?
        return function(receiver, selector, as: F.self).map { $0.1($0.0, selector, browser, a, column, b, offset)?.takeUnretainedValue() }
    }
    /// (browser, NSInteger, NSInteger) -> void, as browser:didChangeLastColumn:toColumn:.
    static func send(_ receiver: AnyObject?, _ selector: Selector, _ browser: NSBrowser, _ a: Int, _ b: Int) {
        typealias F = @convention(c) (AnyObject, Selector, AnyObject, Int, Int) -> Void
        function(receiver, selector, as: F.self).map { $0.1($0.0, selector, browser, a, b) }
    }
}

@objc @implementation
extension NSBrowser {
    private var browserCellClass: AnyClass = NSBrowserCell.self
    private var browserPrototype: Any?
    private var browserDoubleAction: Selector?
    private var browserMaxVisible = 3
    private var browserMinWidth: CGFloat = 100
    private var browserSeparates = true
    private var browserTitled = true
    private var browserScroller = true
    private var browserMultiple = false
    private var browserEmpty = true
    private var browserSeparator = "/"
    private var browserTitles: [Int: String] = [:]
    private var browserReuses = false
    private var browserAutohides = false
    private var browserBranchSelection = false
    private var browserTitleFromPrevious = true
    private var browserArrowAction = false
    private var browserResizing = NSBrowser.ColumnResizingType.autoColumnResizing
    private var browserAllColumnResizing = false
    private var browserTypeSelect = true
    private var browserArrowKeys = true
    private final let browserState = BrowserState()

    /// Starts over with the first column alone, nothing selected.
    @objc func loadColumnZero() {
        let old = browserState.columns.lastColumn
        browserState.columns.loadFirst(parent: rootItem, count: 0)
        browserState.cells = [[:]]
        browserState.matrices = []
        browserState.firstVisible = 0
        fillColumn(0)
        noteLastColumn(from: old)
        needsDisplay = true
    }
    /// The double-click message.
    @objc var doubleAction: Selector? {
        get { browserDoubleAction }
        set { browserDoubleAction = newValue }
    }
    /// Sets the row cell class; the prototype follows it.
    @objc(setCellClass:) func setCellClass(_ factoryId: AnyClass) {
        browserCellClass = factoryId
        browserPrototype = nil
    }
    /// The row cell copied for each row; a new cell of the row cell class until set.
    @objc var cellPrototype: Any! {
        get {
            if browserPrototype == nil, let kind = browserCellClass as? NSObject.Type { browserPrototype = kind.init() }
            return browserPrototype
        }
        set { browserPrototype = newValue }
    }
    /// The row source; not retained. A different delegate drops the loaded columns.
    ///
    /// QUIRK: after a different delegate, nil included, the browser is no longer loaded and its
    /// last column is -1; setting the same one keeps the columns; observed on macOS 27.0.1
    /// through NSBrowser.delegate, isLoaded and lastColumn, pinned by BrowserTests.
    @objc weak var delegate: (any NSBrowserDelegate)? {
        didSet { if delegate !== oldValue { browserState.columns = BrowserColumns() } }
    }
    /// Whether a horizontal scroller shows.
    @objc var hasHorizontalScroller: Bool {
        get { browserScroller }
        set { browserScroller = newValue }
    }
    /// Whether columns are drawn apart.
    @objc var separatesColumns: Bool {
        get { browserSeparates }
        set { browserSeparates = newValue }
    }
    /// Whether columns are titled.
    @objc(titled) var isTitled: Bool {
        @objc(isTitled) get { browserTitled }
        set { browserTitled = newValue; needsDisplay = true }
    }
    /// The narrowest column.
    @objc var minColumnWidth: CGFloat {
        get { browserMinWidth }
        set { browserMinWidth = newValue }
    }
    /// The most columns shown.
    @objc var maxVisibleColumns: Int {
        get { browserMaxVisible }
        set { browserMaxVisible = max(1, newValue); needsDisplay = true }
    }
    /// Whether several rows can be selected.
    @objc var allowsMultipleSelection: Bool {
        get { browserMultiple }
        set { browserMultiple = newValue }
    }
    /// Whether the selection can be empty.
    @objc var allowsEmptySelection: Bool {
        get { browserEmpty }
        set { browserEmpty = newValue }
    }
    /// Sets a column title.
    @objc(setTitle:ofColumn:) func setTitle(_ string: String, ofColumn column: Int) {
        browserTitles[column] = string
        needsDisplay = true
    }
    /// A column's title: one set for it; else the delegate's; else, when titles follow the selection, the selected row of the column before.
    /// QUIRK: once loaded, the first column's title is empty and a later column's is the string of the row selected before it; a column not loaded has none; observed on macOS 27.0.1 through NSBrowser.title(ofColumn:), pinned by BrowserTests.
    @objc(titleOfColumn:) func title(ofColumn column: Int) -> String? {
        if let title = browserTitles[column] { return title }
        guard browserState.columns.isLoaded(column) else { return nil }
        if let title = BrowserMessage.object(delegate, #selector(NSBrowserDelegate.browser(_:titleOfColumn:)), self, column) {
            return title as? String
        }
        guard browserTitleFromPrevious, column > 0 else { return "" }
        return selectedCell(inColumn: column - 1).map { ($0 as? NSCell)?.stringValue ?? "" } ?? ""
    }
    /// The path separator; "/" until set.
    @objc var pathSeparator: String {
        get { browserSeparator }
        set { browserSeparator = newValue }
    }
    /// Selects along a path of row strings from the first column; whether every part was found.
    @objc(setPath:) func setPath(_ path: String) -> Bool {
        loadColumnZero()
        let parts = path.components(separatedBy: browserSeparator).filter { !$0.isEmpty }
        for (column, part) in parts.enumerated() {
            guard browserState.columns.isLoaded(column) else { return false }
            if let chosen = BrowserMessage.bool(delegate, #selector(NSBrowserDelegate.browser(_:selectCellWith:inColumn:)), self, part as NSString, column) {
                guard chosen else { return false }
                continue
            }
            let count = browserState.columns.columns[column].count
            guard let row = (0..<count).first(where: { (loadedCell(atRow: $0, column: column) as? NSCell)?.stringValue == part }) else { return false }
            selectRow(row, inColumn: column)
        }
        return true
    }
    /// The path to the selection: the separator before the string of each selected row, or empty with no selection.
    /// QUIRK: a browser with nothing selected, or no delegate, gives an empty path rather than the separator alone; observed on macOS 27.0.1 through NSBrowser.path(), pinned by BrowserTests.
    @objc func path() -> String { path(toColumn: selectedColumn + 1) }
    /// The rightmost column with a selection.
    @objc var selectedColumn: Int { browserState.columns.selectedColumn }
    /// Selects a row; columns to the right go, and the row's children, if it has any, load in the next.
    @objc(selectRow:inColumn:) func selectRow(_ row: Int, inColumn column: Int) {
        selectRowIndexes(IndexSet(integer: row), inColumn: column)
    }
    /// The row selected in a column.
    @objc(selectedRowInColumn:) func selectedRow(inColumn column: Int) -> Int { browserState.columns.selectedRow(inColumn: column) }
    /// Asks for a column's rows again, keeping its selection where it still fits.
    @objc(reloadColumn:) func reloadColumn(_ column: Int) {
        guard browserState.columns.isLoaded(column) else { return }
        let selection = browserState.columns.columns[column].selection
        browserState.columns.keep(through: column)
        trimCaches()
        browserState.cells[column] = [:]
        fillColumn(column)
        browserState.columns.select(selection, inColumn: column)
        needsDisplay = true
    }
    /// Reloads each loaded column the delegate says is no longer valid.
    @objc func validateVisibleColumns() {
        let selector = #selector(NSBrowserDelegate.browser(_:isColumnValid:))
        for column in 0...max(0, lastColumn) where browserState.columns.isLoaded(column) {
            if BrowserMessage.bool(delegate, selector, self, column) == false { reloadColumn(column) }
        }
    }
    /// Scrolls the fewest columns that bring the column into the visible ones.
    @objc(scrollColumnToVisible:) func scrollColumnToVisible(_ column: Int) {
        let visible = max(1, browserMaxVisible)
        if column < browserState.firstVisible { browserState.firstVisible = max(0, column) }
        else if column >= browserState.firstVisible + visible { browserState.firstVisible = column - visible + 1 }
        needsDisplay = true
    }
    /// The last loaded column; setting it drops the columns to its right.
    @objc var lastColumn: Int {
        get { browserState.columns.lastColumn }
        set {
            let old = browserState.columns.lastColumn
            browserState.columns.keep(through: max(0, newValue))
            trimCaches()
            noteLastColumn(from: old)
        }
    }
    /// The column slots that share the width: the most columns shown.
    /// QUIRK: the count is the most columns shown even while fewer are loaded; observed on macOS 27.0.1 through NSBrowser.numberOfVisibleColumns, pinned by BrowserTests.
    @objc var numberOfVisibleColumns: Int { browserMaxVisible }
    /// The first column shown.
    @objc var firstVisibleColumn: Int { browserState.firstVisible }
    /// The last loaded column shown.
    @objc var lastVisibleColumn: Int { max(0, min(lastColumn, browserState.firstVisible + browserMaxVisible - 1)) }
    /// Keeps the last loaded column in sight.
    @objc func tile() {
        if lastColumn >= browserState.firstVisible + browserMaxVisible { scrollColumnToVisible(lastColumn) }
        needsDisplay = true
    }

    // MARK: Settings

    /// Whether the first column was ever loaded.
    @objc(loaded) var isLoaded: Bool {
        @objc(isLoaded) get { browserState.columns.isLoaded }
    }
    /// Whether scrolled-away columns are kept for reuse.
    @objc var reusesColumns: Bool {
        get { browserReuses }
        set { browserReuses = newValue }
    }
    /// Whether the scroller hides when every column fits.
    @objc var autohidesScroller: Bool {
        get { browserAutohides }
        set { browserAutohides = newValue }
    }
    /// Whether rows with children can be selected.
    /// QUIRK: a new browser does not allow branch selection, takes titles from the previous column, accepts the arrow keys and type selection, and sends no action on the arrow keys; observed on macOS 27.0.1 through NSBrowser, pinned by BrowserTests.
    @objc var allowsBranchSelection: Bool {
        get { browserBranchSelection }
        set { browserBranchSelection = newValue }
    }
    /// Whether a column takes its title from the row selected before it.
    @objc var takesTitleFromPreviousColumn: Bool {
        get { browserTitleFromPrevious }
        set { browserTitleFromPrevious = newValue }
    }
    /// Whether the arrow keys send the action.
    @objc var sendsActionOnArrowKeys: Bool {
        get { browserArrowAction }
        set { browserArrowAction = newValue }
    }
    /// Whether typing selects a row by its start.
    @objc var allowsTypeSelect: Bool {
        get { browserTypeSelect }
        set { browserTypeSelect = newValue }
    }
    /// The color behind the columns; the control background color until set.
    @objc var backgroundColor: NSColor {
        get { browserState.backgroundColor }
        set { browserState.backgroundColor = newValue; needsDisplay = true }
    }
    /// Sets whether the arrow keys move the selection.
    @objc(setAcceptsArrowKeys:) func setAcceptsArrowKeys(_ flag: Bool) { browserArrowKeys = flag }
    /// Whether the arrow keys move the selection.
    @objc func acceptsArrowKeys() -> Bool { browserArrowKeys }

    // MARK: Items

    /// The item at the end of a path of rows from the root.
    @objc(itemAtIndexPath:) func item(at indexPath: IndexPath) -> Any? {
        requireItems("itemAtIndexPath:")
        var item: AnyObject? = rootItem
        for index in indexPath {
            guard index >= 0, index < childCount(of: item) else { return nil }
            item = child(index, of: item)
        }
        return item
    }
    /// The item a row of a loaded column shows.
    @objc(itemAtRow:inColumn:) func item(atRow row: Int, inColumn column: Int) -> Any? {
        requireItems("itemAtRow:inColumn:")
        guard browserState.columns.isLoaded(column), row >= 0, row < browserState.columns.columns[column].count else { return nil }
        return child(row, of: browserState.columns.columns[column].parent)
    }
    /// The rows selected on the way to a column.
    @objc(indexPathForColumn:) func indexPath(forColumn column: Int) -> IndexPath {
        requireItems("indexPathForColumn:")
        return IndexPath(indexes: browserState.columns.path(toColumn: column))
    }
    /// Whether the delegate says an item has no children.
    @objc(isLeafItem:) func isLeafItem(_ item: Any?) -> Bool {
        requireItems("isLeafItem:")
        return TableMessage.bool(delegate, #selector(NSBrowserDelegate.browser(_:isLeafItem:)), self, item as AnyObject?) ?? false
    }
    /// Makes the cells of rows of a column again.
    @objc(reloadDataForRowIndexes:inColumn:) func reloadData(forRowIndexes rowIndexes: IndexSet, inColumn column: Int) {
        requireItems("reloadDataForRowIndexes:inColumn:")
        guard browserState.cells.indices.contains(column) else { return }
        for row in rowIndexes { browserState.cells[column][row] = nil }
        needsDisplay = true
    }
    /// The item whose children a loaded column lists.
    @objc(parentForItemsInColumn:) func parentForItems(inColumn column: Int) -> Any? {
        requireItems("parentForItemsInColumn:")
        return browserState.columns.isLoaded(column) ? browserState.columns.columns[column].parent : nil
    }
    /// Brings the row's column into sight; its rows all show.
    @objc(scrollRowToVisible:inColumn:) func scrollRowToVisible(_ row: Int, inColumn column: Int) { scrollColumnToVisible(column) }
    /// The separator before the string of each row selected on the way to a column.
    @objc(pathToColumn:) func path(toColumn column: Int) -> String {
        var path = ""
        for (index, row) in browserState.columns.path(toColumn: column).enumerated() {
            path += browserSeparator + ((loadedCell(atRow: row, column: index) as? NSCell)?.stringValue ?? "")
        }
        return path
    }

    // MARK: Selection

    /// The column of the last click.
    @objc var clickedColumn: Int { browserState.clickedColumn }
    /// The row of the last click.
    @objc var clickedRow: Int { browserState.clickedRow }
    /// The cell of the first selected row of the rightmost column with a selection.
    @objc public override func selectedCell() -> NSCell? { selectedColumn < 0 ? nil : selectedCell(inColumn: selectedColumn) as? NSCell }
    /// The cell of the first row selected in a column.
    @objc(selectedCellInColumn:) func selectedCell(inColumn column: Int) -> Any? {
        let row = selectedRow(inColumn: column)
        return row < 0 ? nil : loadedCell(atRow: row, column: column)
    }
    /// The cells of the selected rows of the rightmost column with a selection.
    @objc var selectedCells: [NSCell]? {
        let column = selectedColumn
        guard column >= 0 else { return [] }
        return browserState.columns.columns[column].selection.compactMap { loadedCell(atRow: $0, column: column) as? NSCell }
    }
    /// The path of the first selected row; setting it selects along the path.
    /// QUIRK: before the first column is loaded the path is empty rather than nil, and the paths hold that one empty path; observed on macOS 27.0.1 through NSBrowser.selectionIndexPath, pinned by BrowserTests.
    @objc var selectionIndexPath: IndexPath? {
        get {
            guard browserState.columns.isLoaded else { return IndexPath() }
            return browserState.columns.selectionPaths.first.map { IndexPath(indexes: $0) }
        }
        set {
            loadColumnZero()
            guard let newValue else { return }
            for (column, row) in newValue.enumerated() {
                guard browserState.columns.isLoaded(column) else { break }
                selectRow(row, inColumn: column)
            }
        }
    }
    /// The paths of the selected rows; setting them selects the shared path, then the last rows together.
    @objc var selectionIndexPaths: [IndexPath] {
        get {
            guard browserState.columns.isLoaded else { return [IndexPath()] }
            return browserState.columns.selectionPaths.map { IndexPath(indexes: $0) }
        }
        set {
            guard let first = newValue.first, !first.isEmpty else { loadColumnZero(); return }
            selectionIndexPath = first.dropLast()
            let column = first.count - 1
            let rows = newValue.filter { $0.count == first.count && $0.dropLast() == first.dropLast() }.map { $0[column] }
            selectRowIndexes(IndexSet(rows), inColumn: column)
        }
    }
    /// Selects rows of a loaded column; the columns to its right go, and a single row's children load in the next.
    /// QUIRK: several rows are selected even when multiple selection is off; observed on macOS 27.0.1 through NSBrowser.selectRowIndexes(_:inColumn:), pinned by BrowserTests.
    @objc(selectRowIndexes:inColumn:) func selectRowIndexes(_ indexes: IndexSet, inColumn column: Int) {
        let old = browserState.columns.lastColumn
        guard browserState.columns.select(Array(indexes), inColumn: column) else { return }
        trimCaches()
        let selection = browserState.columns.columns[column].selection
        if selection.count == 1 { openChildColumn(of: selection[0], inColumn: column) }
        scrollColumnToVisible(lastColumn)
        noteLastColumn(from: old)
        needsDisplay = true
    }
    /// The rows selected in a loaded column.
    @objc(selectedRowIndexesInColumn:) func selectedRowIndexes(inColumn column: Int) -> IndexSet? {
        browserState.columns.isLoaded(column) ? IndexSet(browserState.columns.columns[column].selection) : nil
    }
    /// Scrolls to show columns further right, as far as the last loaded one.
    @objc(scrollColumnsRightBy:) func scrollColumnsRight(by shiftAmount: Int) {
        let limit = max(0, lastColumn - browserMaxVisible + 1)
        browserState.firstVisible = min(limit, max(0, browserState.firstVisible + shiftAmount))
        needsDisplay = true
    }
    /// Scrolls to show columns further left, as far as the first.
    @objc(scrollColumnsLeftBy:) func scrollColumnsLeft(by shiftAmount: Int) {
        browserState.firstVisible = max(0, browserState.firstVisible - shiftAmount)
        needsDisplay = true
    }
    /// Loads one more column: the children of the single row selected in the last, or an empty column.
    @objc func addColumn() {
        if !browserState.columns.isLoaded { loadColumnZero(); return }
        let old = browserState.columns.lastColumn
        let last = browserState.columns.lastColumn
        let selection = browserState.columns.columns[last].selection
        let parent: AnyObject? = selection.count == 1 && usesItems ? child(selection[0], of: browserState.columns.columns[last].parent) : nil
        browserState.columns.append(parent: parent, count: 0)
        browserState.cells.append([:])
        fillColumn(last + 1)
        noteLastColumn(from: old)
        needsDisplay = true
    }
    /// The cell showing a row of a loaded column, made and filled in the first time.
    @objc(loadedCellAtRow:column:) func loadedCell(atRow row: Int, column col: Int) -> Any? {
        guard browserState.columns.isLoaded(col), row >= 0, row < browserState.columns.columns[col].count else { return nil }
        if browserState.matrices.indices.contains(col) {
            let matrix = browserState.matrices[col]
            guard row < matrix.numberOfRows, let cell = matrix.cell(atRow: row, column: 0) else { return nil }
            if let browserCell = cell as? NSBrowserCell, !browserCell.isLoaded {
                BrowserMessage.send(delegate, #selector(NSBrowserDelegate.browser(_:willDisplayCell:atRow:column:)), self, cell, row, col)
                browserCell.isLoaded = true
            }
            return cell
        }
        if let cell = browserState.cells[col][row] { return cell }
        let cell = newCell()
        if usesItems {
            let item = child(row, of: browserState.columns.columns[col].parent)
            cell.objectValue = TableMessage.object(delegate, #selector(NSBrowserDelegate.browser(_:objectValueForItem:)), self, item)
            (cell as? NSBrowserCell)?.isLeaf = isLeafItem(item)
        }
        BrowserMessage.send(delegate, #selector(NSBrowserDelegate.browser(_:willDisplayCell:atRow:column:)), self, cell, row, col)
        browserState.cells[col][row] = cell
        return cell
    }
    /// Selects every row of the last column, when several may be selected.
    @objc(selectAll:) public override func selectAll(_ sender: Any?) {
        guard browserMultiple, browserState.columns.isLoaded else { return }
        let column = browserState.columns.lastColumn
        selectRowIndexes(IndexSet(integersIn: 0..<browserState.columns.columns[column].count), inColumn: column)
    }
    /// A click on a row sends the action.
    @objc(doClick:) func doClick(_ sender: Any?) { _ = sendAction() }
    /// A double click on a row sends the double action.
    @objc(doDoubleClick:) func doDoubleClick(_ sender: Any?) {
        if let doubleAction = browserDoubleAction { _ = sendAction(doubleAction, to: target) }
    }
    /// Sends the action to the target; whether it went.
    @objc func sendAction() -> Bool {
        guard let action else { return false }
        return sendAction(action, to: target)
    }

    // MARK: Geometry and drawing

    /// The frame of a column's title.
    /// QUIRK: a title sits 2 points above its column, as wide, 20 points high; observed on macOS 27.0.1 through NSBrowser.titleFrame(ofColumn:), pinned by BrowserTests.
    @objc(titleFrameOfColumn:) func titleFrame(ofColumn column: Int) -> NSRect { geometry.titleFrame(ofColumn: column).rect }
    /// Draws a column's title centred in a rectangle.
    @objc(drawTitleOfColumn:inRect:) func drawTitle(ofColumn column: Int, in rect: NSRect) {
        guard let title = title(ofColumn: column), !title.isEmpty else { return }
        let attributes: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: NSFont.smallSystemFontSize), .foregroundColor: NSColor.headerTextColor]
        let size = (title as NSString).size(withAttributes: attributes)
        let origin = NSPoint(x: rect.midX - size.width / 2, y: rect.midY - size.height / 2)
        (title as NSString).draw(at: origin, withAttributes: attributes)
    }
    /// The height of a title.
    @objc var titleHeight: CGFloat { CGFloat(geometry.titleHeight) }
    /// A column's frame: its slot, below the title.
    /// QUIRK: the slots share the width equally among the most columns shown, 2 points apart, whatever is loaded; observed on macOS 27.0.1 through NSBrowser.frame(ofColumn:), pinned by BrowserTests.
    @objc(frameOfColumn:) func frame(ofColumn column: Int) -> NSRect { geometry.frame(ofColumn: column).rect }
    /// The frame of a column's rows: the column's own.
    @objc(frameOfInsideOfColumn:) func frame(ofInsideOfColumn column: Int) -> NSRect { frame(ofColumn: column) }
    /// A row's frame in a loaded column.
    /// QUIRK: rows of items start 5 points below the top of their column and are a point narrower than it; matrix rows start at the top and are as wide; a row past the end is empty, at the top; a column not loaded raises a range exception; observed on macOS 27.0.1 through NSBrowser.frame(ofRow:inColumn:), pinned by BrowserTests.
    @objc(frameOfRow:inColumn:) func frame(ofRow row: Int, inColumn column: Int) -> NSRect {
        guard browserState.columns.isLoaded(column) else {
            NSException(name: .rangeException, reason: "column \(column) of the browser is not loaded").raise()
            return .zero
        }
        return geometry.frame(ofRow: row, inColumn: column, count: browserState.columns.columns[column].count, rowHeight: Double(currentRowHeight), items: usesItems).rect
    }
    /// The column and row under a point; whether there is a row.
    @objc(getRow:column:forPoint:) func getRow(_ row: UnsafeMutablePointer<Int>?, column: UnsafeMutablePointer<Int>?, for point: NSPoint) -> Bool {
        let g = geometry
        var foundColumn = g.column(atX: Double(point.x))
        if foundColumn >= 0, !(point.y >= 0 && Double(point.y) < g.columnHeight) { foundColumn = -1 }
        var foundRow = -1
        if foundColumn >= 0, browserState.columns.isLoaded(foundColumn) {
            let count = browserState.columns.columns[foundColumn].count
            foundRow = (0..<count).first { frame(ofRow: $0, inColumn: foundColumn).contains(point) } ?? -1
        }
        row?.pointee = foundRow
        column?.pointee = foundColumn
        return foundRow >= 0 && foundColumn >= 0
    }
    /// The width of a column holding content of a width.
    /// QUIRK: a column is one point wider than its content; observed on macOS 27.0.1 through NSBrowser.columnWidth(forColumnContentWidth:), pinned by BrowserTests.
    @objc(columnWidthForColumnContentWidth:) func columnWidth(forColumnContentWidth columnContentWidth: CGFloat) -> CGFloat {
        CGFloat(BrowserGeometry.columnWidth(forContentWidth: Double(columnContentWidth)))
    }
    /// The width of the content of a column of a width.
    @objc(columnContentWidthForColumnWidth:) func columnContentWidth(forColumnWidth columnWidth: CGFloat) -> CGFloat {
        CGFloat(BrowserGeometry.contentWidth(forColumnWidth: Double(columnWidth)))
    }
    /// Who resizes the columns.
    @objc var columnResizingType: NSBrowser.ColumnResizingType {
        get { browserResizing }
        set { browserResizing = newValue }
    }
    /// Whether resizing one column by hand resizes them all.
    @objc var prefersAllColumnUserResizing: Bool {
        get { browserAllColumnResizing }
        set { browserAllColumnResizing = newValue }
    }
    /// Sets a column's width, saved under the autosave name when there is one.
    @objc(setWidth:ofColumn:) func setWidth(_ columnWidth: CGFloat, ofColumn columnIndex: Int) {
        browserState.widths[columnIndex] = columnWidth
        saveWidths()
    }
    /// A column's width: one set for it, else the default width, else its slot's when loaded, else -1.
    /// QUIRK: a column not loaded has a width of -1 until a default width is set; observed on macOS 27.0.1 through NSBrowser.width(ofColumn:), pinned by BrowserTests.
    @objc(widthOfColumn:) func width(ofColumn column: Int) -> CGFloat {
        if let width = browserState.widths[column] { return width }
        if browserState.defaultWidth > 0 { return browserState.defaultWidth }
        return browserState.columns.isLoaded(column) ? CGFloat(geometry.columnWidth) : -1
    }
    /// The height of a row of a browser with items.
    /// QUIRK: rows are 24 points high; a browser without an item delegate raises an internal inconsistency exception instead; observed on macOS 27.0.1 through NSBrowser.rowHeight, pinned by BrowserTests.
    @objc var rowHeight: CGFloat {
        get { requireItems("rowHeight"); return browserState.rowHeight }
        set { requireItems("setRowHeight:"); browserState.rowHeight = newValue; needsDisplay = true }
    }
    /// The rows' heights may have changed: draws again.
    @objc(noteHeightOfRowsWithIndexesChanged:inColumn:) func noteHeightOfRowsWithIndexesChanged(_ indexSet: IndexSet, inColumn columnIndex: Int) { needsDisplay = true }
    /// Sets the width of columns given none of their own.
    @objc(setDefaultColumnWidth:) func setDefaultColumnWidth(_ columnWidth: CGFloat) { browserState.defaultWidth = columnWidth }
    /// The width of columns given none of their own, or -1.
    @objc func defaultColumnWidth() -> CGFloat { browserState.defaultWidth }
    /// The name widths are saved under; setting one reads the widths saved under it.
    @objc var columnsAutosaveName: NSBrowser.ColumnsAutosaveName {
        get { browserState.autosaveName }
        set {
            browserState.autosaveName = newValue
            if let saved = UserDefaults.standard.dictionary(forKey: Self.defaultsKey(newValue)) as? [String: Double] {
                for (key, width) in saved { if let column = Int(key) { browserState.widths[column] = CGFloat(width) } }
            }
        }
    }
    /// Forgets the widths saved under a name.
    @objc(removeSavedColumnsWithAutosaveName:) class func removeSavedColumns(withAutosaveName name: NSBrowser.ColumnsAutosaveName) {
        UserDefaults.standard.removeObject(forKey: defaultsKey(name))
    }

    /// Draws the background, each shown column's cells and, when titled, the titles.
    @objc(drawRect:) public override func draw(_ dirtyRect: NSRect) {
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        let first = browserState.firstVisible
        for column in first..<(first + browserMaxVisible) {
            let columnFrame = frame(ofColumn: column)
            guard columnFrame.intersects(dirtyRect) else { continue }
            browserState.backgroundColor.setFill()
            columnFrame.fill()
            if browserTitled { drawTitle(ofColumn: column, in: titleFrame(ofColumn: column)) }
            guard browserState.columns.isLoaded(column) else { continue }
            let selection = Set(browserState.columns.columns[column].selection)
            for row in 0..<browserState.columns.columns[column].count {
                let rowFrame = frame(ofRow: row, inColumn: column)
                guard rowFrame.intersects(dirtyRect), let cell = loadedCell(atRow: row, column: column) as? NSCell else { continue }
                if selection.contains(row) {
                    NSColor.selectedContentBackgroundColor.setFill()
                    rowFrame.fill()
                }
                cell.draw(withFrame: rowFrame, in: self)
            }
        }
    }
    /// A click selects the row under it and sends the action; a double click sends the double action too.
    @objc(mouseDown:) public override func mouseDown(with event: NSEvent) {
        var row = -1, column = -1
        let point = convert(event.locationInWindow, from: nil)
        let hit = getRow(&row, column: &column, for: point)
        browserState.clickedRow = row
        browserState.clickedColumn = column
        guard hit else { return }
        if browserMultiple, event.modifierFlags.contains(.command), var rows = selectedRowIndexes(inColumn: column) {
            if rows.contains(row) { rows.remove(row) } else { rows.insert(row) }
            selectRowIndexes(rows, inColumn: column)
        } else {
            selectRow(row, inColumn: column)
        }
        event.clickCount > 1 ? doDoubleClick(self) : doClick(self)
    }

    // MARK: Dragging

    /// Whether rows can be dragged: as the delegate says, else yes.
    /// QUIRK: without a delegate's answer rows can be dragged; observed on macOS 27.0.1 through NSBrowser.canDragRows(with:inColumn:with:), pinned by BrowserTests.
    @objc(canDragRowsWithIndexes:inColumn:withEvent:) func canDragRows(with rowIndexes: IndexSet, inColumn column: Int, with event: NSEvent) -> Bool {
        BrowserMessage.bool(delegate, #selector(NSBrowserDelegate.browser(_:canDragRowsWith:inColumn:with:)), self, rowIndexes as NSIndexSet, column, event) ?? true
    }
    /// The image dragged for rows: the delegate's, else the rows' cells drawn into an image of the rectangle that holds them.
    @objc(draggingImageForRowsWithIndexes:inColumn:withEvent:offset:) func draggingImageForRows(with rowIndexes: IndexSet, inColumn column: Int, with event: NSEvent, offset dragImageOffset: NSPointPointer?) -> NSImage? {
        let selector = #selector(NSBrowserDelegate.browser(_:draggingImageForRowsWith:inColumn:with:offset:))
        if let image = BrowserMessage.image(delegate, selector, self, rowIndexes as NSIndexSet, column, event, dragImageOffset) { return image as? NSImage }
        guard browserState.columns.isLoaded(column) else { return nil }
        let frames = rowIndexes.map { frame(ofRow: $0, inColumn: column) }.filter { !$0.isEmpty }
        guard let first = frames.first else { return nil }
        let bounds = frames.dropFirst().reduce(first) { $0.union($1) }
        dragImageOffset?.pointee = .zero
        return NSImage(size: bounds.size, flipped: false) { _ in
            for row in rowIndexes {
                guard let cell = self.loadedCell(atRow: row, column: column) as? NSCell else { continue }
                let rowFrame = self.frame(ofRow: row, inColumn: column).offsetBy(dx: -bounds.minX, dy: -bounds.minY)
                cell.draw(withFrame: rowFrame, in: self)
            }
            return true
        }
    }
    /// Keeps which operations a drag offers inside the application, or out of it.
    @objc(setDraggingSourceOperationMask:forLocal:) func setDraggingSourceOperationMask(_ mask: NSDragOperation, forLocal isLocal: Bool) {
        if isLocal { browserState.localMask = mask } else { browserState.remoteMask = mask }
    }

    /// Selects the item at a path when the delegate allows editing it.
    @objc(editItemAtIndexPath:withEvent:select:) func editItem(at indexPath: IndexPath, with event: NSEvent?, select: Bool) {
        requireItems("editItemAtIndexPath:withEvent:select:")
        let item = self.item(at: indexPath) as AnyObject?
        guard TableMessage.bool(delegate, #selector(NSBrowserDelegate.browser(_:shouldEditItem:)), self, item) ?? true else { return }
        selectionIndexPath = indexPath
    }

    // MARK: Drawing and scrolling by column

    /// Draws a column again.
    @objc(displayColumn:) func displayColumn(_ column: Int) { setNeedsDisplay(frame(ofColumn: column)) }
    /// Draws every column again.
    @objc func displayAllColumns() { needsDisplay = true }
    /// Scrolls so the scroller's value, from 0 to 1, picks the first column shown among those that can be.
    @objc(scrollViaScroller:) func scroll(via sender: NSScroller!) {
        guard let sender else { return }
        let range = max(0, lastColumn - browserMaxVisible + 1)
        browserState.firstVisible = Int((sender.doubleValue * Double(range)).rounded())
        needsDisplay = true
    }
    /// Nothing to bring in line: the browser draws no scroller of its own.
    @objc func updateScroller() {}

    // MARK: Matrices

    /// Sets the class of the matrices that hold the rows of a browser with cells.
    @objc(setMatrixClass:) func setMatrixClass(_ factoryId: AnyClass) { browserState.matrixClass = factoryId }
    /// The class of the matrices; NSMatrix until set.
    @objc func matrixClass() -> AnyClass { browserState.matrixClass }
    /// The column whose rows a matrix holds, or -1.
    @objc(columnOfMatrix:) func column(of matrix: NSMatrix) -> Int {
        browserState.matrices.firstIndex { $0 === matrix } ?? -1
    }
    /// The matrix of a loaded column of a browser with cells; nil for a browser with items.
    @objc(matrixInColumn:) func matrix(inColumn column: Int) -> NSMatrix? {
        browserState.matrices.indices.contains(column) ? browserState.matrices[column] : nil
    }
}

extension NSBrowser {
    /// Whether the delegate gives items rather than cells.
    @nonobjc var usesItems: Bool {
        TableMessage.responds(delegate, #selector(NSBrowserDelegate.browser(_:numberOfChildrenOfItem:)))
    }

    /// Raises when the delegate gives cells, for the methods only a browser with items has.
    @nonobjc func requireItems(_ name: String) {
        guard !usesItems else { return }
        NSException(name: .internalInconsistencyException, reason: "\(name) needs a browser delegate that gives items").raise()
    }

    /// The root item: the delegate's, or nil.
    @nonobjc var rootItem: AnyObject? {
        BrowserMessage.object(delegate, #selector(NSBrowserDelegate.rootItem(for:)), self) ?? nil
    }

    /// How many children the delegate gives an item.
    @nonobjc func childCount(of item: AnyObject?) -> Int {
        TableMessage.integer(delegate, #selector(NSBrowserDelegate.browser(_:numberOfChildrenOfItem:)), self, item) ?? 0
    }

    /// A child the delegate gives an item.
    @nonobjc func child(_ index: Int, of item: AnyObject?) -> AnyObject? {
        TableMessage.object(delegate, #selector(NSBrowserDelegate.browser(_:child:ofItem:)), self, index: index, item)
    }

    /// The geometry of the columns.
    @nonobjc var geometry: BrowserGeometry {
        var geometry = BrowserGeometry(size: LayoutSize(bounds.size), visibleColumns: maxVisibleColumns, titled: isTitled)
        geometry.firstVisibleColumn = firstVisibleColumn
        return geometry
    }

    /// The height of the rows: the item rows' height, or a matrix's cell height.
    @nonobjc var currentRowHeight: CGFloat {
        if usesItems { return rowHeight }
        return browserState.matrices.first.map { $0.cellSize.height } ?? 16
    }

    /// A new cell like the prototype.
    @nonobjc func newCell() -> NSCell {
        if let prototype = cellPrototype as? NSCell, let copy = prototype.copy() as? NSCell { return copy }
        return NSBrowserCell()
    }

    /// Counts a loaded column's rows: an item's children, or the matrix the delegate fills.
    @nonobjc func fillColumn(_ column: Int) {
        guard browserState.columns.isLoaded(column) else { return }
        while browserState.cells.count <= column { browserState.cells.append([:]) }
        if usesItems {
            browserState.columns.columns[column].count = childCount(of: browserState.columns.columns[column].parent)
            return
        }
        guard delegate != nil else { return }
        let prototype = newCell()
        (prototype as? NSBrowserCell)?.isLoaded = false
        let matrixType = (browserState.matrixClass as? NSMatrix.Type) ?? NSMatrix.self
        let width = width(ofColumn: column) > 0 ? width(ofColumn: column) : CGFloat(geometry.columnWidth)
        let matrix = newMatrix(matrixType)
        matrix.frame = NSRect(x: 0, y: 0, width: width, height: 0)
        matrix.mode = .listModeMatrix
        matrix.prototype = prototype
        matrix.cellSize = NSSize(width: width, height: 16)
        if !BrowserMessage.send(delegate, #selector(NSBrowserDelegate.browser(_:createRowsForColumn:in:)), self, column, matrix) {
            let rows = BrowserMessage.integer(delegate, #selector(NSBrowserDelegate.browser(_:numberOfRowsInColumn:)), self, column) ?? 0
            matrix.renewRows(rows, columns: 1)
            for cell in matrix.cells { (cell as? NSBrowserCell)?.isLoaded = false }
        }
        while browserState.matrices.count < column { browserState.matrices.append(newMatrix(matrixType)) }
        if browserState.matrices.count == column { browserState.matrices.append(matrix) } else { browserState.matrices[column] = matrix }
        browserState.columns.columns[column].count = matrix.numberOfRows
    }

    /// A new, empty matrix of a class.
    @nonobjc func newMatrix(_ type: NSMatrix.Type) -> NSMatrix {
        ((type as NSObject.Type).init() as? NSMatrix) ?? NSMatrix()
    }

    /// Loads the next column with a row's children, unless the row is a leaf.
    @nonobjc func openChildColumn(of row: Int, inColumn column: Int) {
        let leaf: Bool
        let parent: AnyObject?
        if usesItems {
            parent = child(row, of: browserState.columns.columns[column].parent)
            leaf = isLeafItem(parent)
        } else {
            parent = nil
            leaf = (loadedCell(atRow: row, column: column) as? NSBrowserCell)?.isLeaf ?? true
        }
        guard !leaf else { return }
        browserState.columns.append(parent: parent, count: 0)
        fillColumn(column + 1)
    }

    /// Drops the cells and matrices of columns that are no longer loaded.
    @nonobjc func trimCaches() {
        let count = browserState.columns.columns.count
        if browserState.cells.count > count { browserState.cells.removeSubrange(count...) }
        if browserState.matrices.count > count { browserState.matrices.removeSubrange(count...) }
    }

    /// Tells the delegate the last column changed.
    @nonobjc func noteLastColumn(from old: Int) {
        let new = browserState.columns.lastColumn
        guard new != old else { return }
        BrowserMessage.send(delegate, #selector(NSBrowserDelegate.browser(_:didChangeLastColumn:toColumn:)), self, old, new)
    }

    /// Keeps the widths under the autosave name.
    @nonobjc func saveWidths() {
        guard !browserState.autosaveName.isEmpty else { return }
        let saved = Dictionary(uniqueKeysWithValues: browserState.widths.map { (String($0.key), Double($0.value)) })
        UserDefaults.standard.set(saved, forKey: Self.defaultsKey(browserState.autosaveName))
    }

    /// The defaults key widths are saved under for a name.
    @nonobjc static func defaultsKey(_ name: String) -> String { "NSBrowser Column Widths " + name }
}

@objc @implementation
extension NSBrowserCell {
    private var cellLeaf = false
    private var cellLoaded = true
    private var cellAlternateImage: NSImage?

    /// Makes an empty cell.
    @objc override init() { super.init() }
    /// Makes a cell showing the text.
    @objc(initTextCell:) override init(textCell string: String) { super.init(textCell: string) }
    /// Makes a cell showing the image.
    @objc(initImageCell:) override init(imageCell image: NSImage?) { super.init(imageCell: image) }
    /// Makes a cell from an archive.
    @objc(initWithCoder:) public required init(coder: NSCoder) { super.init(coder: coder) }

    /// No branch arrow.
    @objc class var branchImage: NSImage? { nil }
    /// No highlighted branch arrow.
    @objc class var highlightedBranchImage: NSImage? { nil }
    /// Whether the row is a leaf.
    @objc(leaf) var isLeaf: Bool {
        @objc(isLeaf) get { cellLeaf }
        set { cellLeaf = newValue }
    }
    /// Whether the row is loaded.
    /// QUIRK: a new browser cell is already loaded; observed on macOS 27.0.1 with -[NSBrowserCell isLoaded], pinned by ControlParityTests.
    @objc(loaded) var isLoaded: Bool {
        @objc(isLoaded) get { cellLoaded }
        set { cellLoaded = newValue }
    }
    /// Unhighlighted and off.
    @objc func reset() {
        isHighlighted = false
        state = .off
    }
    /// Highlighted and on.
    @objc func set() {
        isHighlighted = true
        state = .on
    }
    /// The highlighted image.
    @objc var alternateImage: NSImage? {
        get { cellAlternateImage }
        set { cellAlternateImage = newValue }
    }
    /// The color a selected row is drawn in.
    /// QUIRK: the secondary selected control color, whatever the view; observed on macOS 27.0.1 through NSBrowserCell.highlightColor(in:), pinned by BrowserTests.
    @objc(highlightColorInView:) func highlightColor(in controlView: NSView) -> NSColor? { .secondarySelectedControlColor }
    /// The image the cell shows.
    @objc public override var image: NSImage? {
        get { super.image }
        set { super.image = newValue }
    }
}
#endif
