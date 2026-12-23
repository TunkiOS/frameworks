#if os(macOS)
import AppKitPrivate
import Foundation

/// The selection, layout numbers, views and settings of a table, kept as one
/// object the table family's classes share.
final class TableState: NSObject {
    var selection = TableSelection()
    var geometry = TableGeometry()
    var anchor = -1
    /// How many times telling of the selection was turned off and not yet on again.
    var selectionPostingOff = 0
    /// Whether the selection changed while telling of it was off.
    var selectionPostPending = false
    weak var dataSource: AnyObject?
    weak var delegate: AnyObject?
    /// What the table asks its data source and delegate; an outline replaces it.
    lazy var queries = TableQueries()
    /// Whether the rows were read once.
    var loaded = false
    var reloading = false
    var rowViews: [Int: NSTableRowView] = [:]
    /// Cell views that scrolled away, by identifier, to be made again.
    var reusable: [String: [NSView]] = [:]
    var nibs: [String: NSNib] = [:]
    var sortDescriptors: [NSSortDescriptor] = []
    weak var highlightedColumn: NSTableColumn?
    var backgroundColor = NSColor.controlBackgroundColor
    var gridColor = NSColor.separatorColor
    var floatsGroupRows = true
    var usesAutomaticRowHeights = false
    var autosaveName: String?
    var autosaveColumns = false
    var preparingRows = false
}

/// What a table asks its data source and delegate about its rows. A table
/// asks by row; an outline replaces this with questions by item.
class TableQueries {
    weak var table: NSTableView?

    var dataSource: AnyObject? { table?.tableModel.dataSource }
    var delegate: AnyObject? { table?.tableModel.delegate }

    /// Whether the delegate makes a view for each cell.
    var isViewBased: Bool { TableMessage.responds(delegate, #selector(NSTableViewDelegate.tableView(_:viewFor:row:))) }

    /// Before rows are counted: an outline gathers its items.
    func prepareRows() {}

    func numberOfRowsFromSource() -> Int {
        max(0, TableMessage.integer(dataSource, #selector(NSTableViewDataSource.numberOfRows(in:)), table) ?? 0)
    }

    var objectValueSelector: Selector { #selector(NSTableViewDataSource.tableView(_:objectValueFor:row:)) }

    func objectValue(column: NSTableColumn?, row: Int) -> AnyObject? {
        TableMessage.object(dataSource, objectValueSelector, table, column, row: row)
    }

    func viewFromDelegate(column: NSTableColumn?, row: Int) -> NSView? {
        TableMessage.object(delegate, #selector(NSTableViewDelegate.tableView(_:viewFor:row:)), table, column, row: row) as? NSView
    }

    func rowViewFromDelegate(row: Int) -> NSTableRowView? {
        TableMessage.object(delegate, #selector(NSTableViewDelegate.tableView(_:rowViewForRow:)), table, row: row) as? NSTableRowView
    }

    /// Whether the delegate gives rows heights of their own.
    var hasHeights: Bool { TableMessage.responds(delegate, #selector(NSTableViewDelegate.tableView(_:heightOfRow:))) }

    func heightFromDelegate(row: Int) -> CGFloat? {
        TableMessage.float(delegate, #selector(NSTableViewDelegate.tableView(_:heightOfRow:)), table, row: row)
    }

    func isGroup(row: Int) -> Bool {
        TableMessage.bool(delegate, #selector(NSTableViewDelegate.tableView(_:isGroupRow:)), table, row: row) ?? false
    }

    func shouldSelect(row: Int) -> Bool {
        TableMessage.bool(delegate, #selector(NSTableViewDelegate.tableView(_:shouldSelectRow:)), table, row: row) ?? true
    }

    /// Before a cell draws; with no column, a cell that spans the row.
    func willDisplay(cell: NSCell, column: NSTableColumn?, row: Int) {
        TableMessage.send(delegate, #selector(NSTableViewDelegate.tableView(_:willDisplayCell:for:row:)), table, cell, column, row: row)
    }

    /// The delegate's cell for a column and row, or with no column, one that spans the row; nil when it gives none.
    func delegateDataCell(column: NSTableColumn?, row: Int) -> NSCell? {
        TableMessage.object(delegate, #selector(NSTableViewDelegate.tableView(_:dataCellFor:row:)), table, column, row: row) as? NSCell
    }

    func didAdd(rowView: NSTableRowView, row: Int) {
        TableMessage.send(delegate, #selector(NSTableViewDelegate.tableView(_:didAdd:forRow:)), table, rowView, row: row)
    }

    func didRemove(rowView: NSTableRowView, row: Int) {
        TableMessage.send(delegate, #selector(NSTableViewDelegate.tableView(_:didRemove:forRow:)), table, rowView, row: row)
    }

    /// The delegate method and notification that tell of a new selection.
    var selectionDidChange: (selector: Selector, notification: String) {
        (#selector(NSTableViewDelegate.tableViewSelectionDidChange(_:)), "NSTableViewSelectionDidChangeNotification")
    }

    /// How far a row's cells sit inside the outline column.
    func indentation(row: Int) -> CGFloat { 0 }
    /// The column an outline indents, or nil.
    var outlineColumn: NSTableColumn? { nil }
    /// The item a row shows, for an outline.
    func item(forRow row: Int) -> AnyObject? { nil }

    /// An outline's disclosure triangle; whether the click was on it.
    func handleDisclosureClick(at point: NSPoint, row: Int) -> Bool { false }
    /// An outline's arrow keys; whether the key was taken.
    func handleKey(_ event: NSEvent) -> Bool { false }
    /// An outline's triangle, for cell-based rows.
    func drawDisclosure(row: Int, column: NSTableColumn) {}
    /// An outline's triangle, in a row view's rectangle.
    func drawTriangle(row: Int, in rowRect: NSRect, light: Bool) {}

    /// The data source hears the sort changed.
    func sortDescriptorsDidChange(_ old: [NSSortDescriptor]) {
        TableMessage.send(dataSource, #selector(NSTableViewDataSource.tableView(_:sortDescriptorsDidChange:)), table, old as NSArray)
    }

    /// The delegate hears of a mouse down in a column's header.
    func mouseDownInHeader(of column: NSTableColumn) {
        TableMessage.send(delegate, #selector(NSTableViewDelegate.tableView(_:mouseDownInHeaderOf:)), table, column)
    }

    /// The delegate hears of a click on a column's header.
    func didClick(_ column: NSTableColumn) {
        TableMessage.send(delegate, #selector(NSTableViewDelegate.tableView(_:didClick:)), table, column)
    }
}
#endif
