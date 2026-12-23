#if os(macOS)
import AppKitPrivate
import Foundation

// An outline: the items of a tree, its expanded items' children under them,
// indented a level each, with a disclosure triangle to open and close each
// item that can be expanded. The table's rows are the outline's items; what
// the table asks by row, the outline asks its data source and delegate by
// item.

@objc @implementation
extension NSOutlineView {
    private final var outlineQueries = OutlineQueries()
    private var outlineIndentation = CGFloat(OutlineLayout.indentationPerLevel)
    private var outlineColumnSet: NSTableColumn?
    private var outlineMarkerFollows = true
    private var outlineAutoresizes = true
    private var outlineAutosaves = false
    private var outlineStrong = true

    /// Makes an outline view from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        installQueries()
        applyArchivedOutlineState(coder)
    }

    /// Makes an outline with no columns.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        installQueries()
    }

    /// Makes an outline with an empty frame.
    @objc override init() {
        super.init()
        installQueries()
    }

    /// The outline column.
    @objc unowned(unsafe) var outlineTableColumn: NSTableColumn? {
        get { outlineColumnSet ?? visibleColumns.first }
        set { outlineColumnSet = newValue; tile() }
    }

    /// The indentation of a level.
    @objc var indentationPerLevel: CGFloat {
        get { outlineIndentation }
        set { outlineIndentation = newValue; reloadData() }
    }
    /// Whether the indentation marker follows the cell.
    @objc var indentationMarkerFollowsCell: Bool {
        get { outlineMarkerFollows }
        set { outlineMarkerFollows = newValue }
    }
    /// Whether the outline column widens.
    @objc var autoresizesOutlineColumn: Bool {
        get { outlineAutoresizes }
        set { outlineAutoresizes = newValue }
    }
    /// Whether expanded items are saved.
    @objc var autosaveExpandedItems: Bool {
        get { outlineAutosaves }
        set { outlineAutosaves = newValue }
    }
    /// Whether items are kept alive.
    @objc var stronglyReferencesItems: Bool {
        get { outlineStrong }
        set { outlineStrong = newValue }
    }

    // MARK: The data source's tree

    /// QUIRK: nil, the top of the tree, counts as expandable and expanded; observed on macOS 27.0.1 through NSOutlineView.isExpandable(nil) and isItemExpanded(nil), pinned by OutlineTests.
    @objc(isExpandable:) func isExpandable(_ item: Any?) -> Bool {
        guard let item else { return true }
        return outlineQueries.expandable(item as AnyObject)
    }

    /// The data source's count.
    @objc(numberOfChildrenOfItem:) func numberOfChildren(ofItem item: Any?) -> Int {
        outlineQueries.numberOfChildren(of: item.map { $0 as AnyObject })
    }

    /// The data source's child.
    @objc(child:ofItem:) func child(_ index: Int, ofItem item: Any?) -> Any? {
        outlineQueries.child(index, of: item.map { $0 as AnyObject })
    }

    // MARK: Items and rows

    /// The item at a row.
    @objc(itemAtRow:) func item(atRow row: Int) -> Any? {
        _ = numberOfRows
        return outlineQueries.tree.item(atRow: row)
    }
    /// The row of an item.
    @objc(rowForItem:) func row(forItem item: Any?) -> Int {
        _ = numberOfRows
        return outlineQueries.tree.row(of: item.map { $0 as AnyObject })
    }
    /// The level of an item.
    @objc(levelForItem:) func level(forItem item: Any?) -> Int {
        _ = numberOfRows
        return outlineQueries.tree.level(of: item.map { $0 as AnyObject })
    }
    /// The level of a row.
    @objc(levelForRow:) func level(forRow row: Int) -> Int {
        _ = numberOfRows
        return outlineQueries.tree.level(ofRow: row)
    }
    /// The parent of an item.
    @objc(parentForItem:) func parent(forItem item: Any?) -> Any? {
        _ = numberOfRows
        return outlineQueries.tree.parent(of: item.map { $0 as AnyObject })
    }
    /// The index of an item among its parent's children.
    @objc(childIndexForItem:) func childIndex(forItem item: Any) -> Int {
        _ = numberOfRows
        return outlineQueries.tree.childIndex(of: item as AnyObject)
    }
    /// Whether an item is expanded.
    @objc(isItemExpanded:) func isItemExpanded(_ item: Any?) -> Bool {
        guard let item else { return true }
        return outlineQueries.tree.isExpanded(item as AnyObject)
    }

    /// The frame of the disclosure triangle.
    @objc(frameOfOutlineCellAtRow:) func frameOfOutlineCell(atRow row: Int) -> NSRect {
        _ = numberOfRows
        let tree = outlineQueries.tree
        guard tree.rows.indices.contains(row), let column = outlineTableColumn,
              let index = visibleColumns.firstIndex(where: { $0 === column }) else { return .zero }
        let layout = geometry
        let columnX = layout.columnSpans[index].x + (intercellSpacing.width / 2).rounded(.down)
        return OutlineLayout.disclosureFrame(row: LayoutRect(rect(ofRow: row)), columnX: columnX, level: tree.rows[row].level,
                                             perLevel: Double(indentationPerLevel), expandable: outlineQueries.expandable(tree.rows[row].item)).rect
    }

    // MARK: Expanding and collapsing

    /// Expands an item.
    @objc(expandItem:) func expandItem(_ item: Any?) { expandItem(item, expandChildren: false) }

    /// Expands an item that is shown and can be expanded, if the delegate agrees, telling the delegate and the default center before and after; then, with `expandChildren`, each of its children.
    /// QUIRK: expanding nil without its children does nothing, and with them expands the whole tree; observed on macOS 27.0.1 through NSOutlineView.expandItem(nil) and expandItem(nil, expandChildren: true), pinned by OutlineTests.
    @objc(expandItem:expandChildren:) func expandItem(_ item: Any?, expandChildren: Bool) {
        if !tableModel.loaded { reloadData() }
        guard let item else {
            guard expandChildren else { return }
            for top in outlineQueries.tree.rows.filter({ $0.level == 0 }) { expandItem(top.item, expandChildren: true) }
            return
        }
        let object = item as AnyObject
        // Only an item that has a row: the data source isn't asked about one the outline doesn't show.
        guard outlineQueries.tree.row(of: object) >= 0, outlineQueries.expandable(object) else { return }
        if !outlineQueries.tree.isExpanded(object) {
            if TableMessage.bool(tableModel.delegate, #selector(NSOutlineViewDelegate.outlineView(_:shouldExpandItem:)), self, object) == false { return }
            notify(#selector(NSOutlineViewDelegate.outlineViewItemWillExpand(_:)), "NSOutlineViewItemWillExpandNotification", object)
            outlineQueries.tree.expand(object)
            reloadKeepingSelection()
            notify(#selector(NSOutlineViewDelegate.outlineViewItemDidExpand(_:)), "NSOutlineViewItemDidExpandNotification", object)
        }
        if expandChildren {
            for index in 0..<outlineQueries.numberOfChildren(of: object) {
                if let child = outlineQueries.child(index, of: object) { expandItem(child, expandChildren: true) }
            }
        }
    }

    /// Collapses an item.
    @objc(collapseItem:) func collapseItem(_ item: Any?) { collapseItem(item, collapseChildren: false) }

    /// Collapses an expanded item, if the delegate agrees, telling the delegate and the default center before and after; with `collapseChildren`, the items under it are collapsed too.
    @objc(collapseItem:collapseChildren:) func collapseItem(_ item: Any?, collapseChildren: Bool) {
        guard let item else {
            guard collapseChildren else { return }
            for top in outlineQueries.tree.rows.filter({ $0.level == 0 }) { collapseItem(top.item, collapseChildren: true) }
            return
        }
        let object = item as AnyObject
        guard outlineQueries.tree.isExpanded(object) else { return }
        if TableMessage.bool(tableModel.delegate, #selector(NSOutlineViewDelegate.outlineView(_:shouldCollapseItem:)), self, object) == false { return }
        notify(#selector(NSOutlineViewDelegate.outlineViewItemWillCollapse(_:)), "NSOutlineViewItemWillCollapseNotification", object)
        outlineQueries.tree.collapse(object, descendants: collapseChildren)
        reloadKeepingSelection()
        notify(#selector(NSOutlineViewDelegate.outlineViewItemDidCollapse(_:)), "NSOutlineViewItemDidCollapseNotification", object)
    }

    // MARK: Reloading

    /// Reads an item's row again.
    @objc(reloadItem:) func reloadItem(_ item: Any?) { reloadItem(item, reloadChildren: false) }

    /// Reads an item's row again, or the whole tree for nil or with `reloadChildren`.
    @objc(reloadItem:reloadChildren:) func reloadItem(_ item: Any?, reloadChildren: Bool) {
        guard let item, !reloadChildren else {
            reloadKeepingSelection()
            return
        }
        let row = outlineQueries.tree.row(of: item as AnyObject)
        if row >= 0, let rowView = tableModel.rowViews.removeValue(forKey: row) {
            recycle(rowView)
            updateRowViews()
        }
        needsDisplay = true
    }

    /// Items were added.
    @objc(insertItemsAtIndexes:inParent:withAnimation:) func insertItems(at indexes: IndexSet, inParent parent: Any?, withAnimation animationOptions: NSTableView.AnimationOptions) {
        reloadKeepingSelection()
    }
    /// Items were taken out.
    @objc(removeItemsAtIndexes:inParent:withAnimation:) func removeItems(at indexes: IndexSet, inParent parent: Any?, withAnimation animationOptions: NSTableView.AnimationOptions) {
        reloadKeepingSelection()
    }
    /// An item moved.
    @objc(moveItemAtIndex:inParent:toIndex:inParent:) func moveItem(at fromIndex: Int, inParent oldParent: Any?, to toIndex: Int, inParent newParent: Any?) {
        reloadKeepingSelection()
    }

    /// A drop's target is not kept.
    @objc(setDropItem:dropChildIndex:) func setDropItem(_ item: Any?, dropChildIndex index: Int) {}
    /// Items expanded during a drag collapse again.
    @objc(shouldCollapseAutoExpandedItemsForDeposited:) func shouldCollapseAutoExpandedItems(forDeposited deposited: Bool) -> Bool { true }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeOutlineViewState(coder)
    }
}

extension NSOutlineView {
    /// Puts the outline's questions in place of the table's.
    @nonobjc private func installQueries() {
        outlineQueries.table = self
        tableModel.queries = outlineQueries
    }

    /// Tells the delegate and the default center of an item, as an outline does.
    @nonobjc private func notify(_ selector: Selector, _ name: String, _ item: AnyObject) {
        let notification = Notification(name: Notification.Name(name), object: self, userInfo: ["NSObject": item])
        TableMessage.send(tableModel.delegate, selector, notification as NSNotification)
        NotificationCenter.default.post(notification)
    }

    /// Reads the tree again, keeping the same items selected; the delegate hears when the selection changes.
    @nonobjc func reloadKeepingSelection() {
        let tree = outlineQueries.tree
        let selected = selectedRowIndexes.compactMap { tree.item(atRow: $0) }
        let before = tableModel.selection.rows
        reloadData()
        let rows = outlineQueries.tree.rows(of: selected)
        if rows != before {
            tableModel.selection.select(rows, extending: false, rowCount: outlineQueries.tree.rows.count)
            selectionChanged(from: before)
        }
    }
}

/// What an outline asks its data source and delegate: by item, where a table asks by row.
final class OutlineQueries: TableQueries {
    var tree = OutlineTree()

    var outline: NSOutlineView? { table as? NSOutlineView }

    func numberOfChildren(of item: AnyObject?) -> Int {
        max(0, TableMessage.integer(dataSource, #selector(NSOutlineViewDataSource.outlineView(_:numberOfChildrenOfItem:)), table, item) ?? 0)
    }

    func child(_ index: Int, of item: AnyObject?) -> AnyObject? {
        TableMessage.object(dataSource, #selector(NSOutlineViewDataSource.outlineView(_:child:ofItem:)), table, index: index, item)
    }

    func expandable(_ item: AnyObject) -> Bool {
        TableMessage.bool(dataSource, #selector(NSOutlineViewDataSource.outlineView(_:isItemExpandable:)), table, item) ?? false
    }

    override func prepareRows() {
        tree.rebuild(from: OutlineTree.Source(count: { [unowned self] in numberOfChildren(of: $0) },
                                             child: { [unowned self] in child($0, of: $1) },
                                             expandable: { [unowned self] in expandable($0) }))
    }

    override func numberOfRowsFromSource() -> Int { tree.rows.count }

    override var isViewBased: Bool { TableMessage.responds(delegate, #selector(NSOutlineViewDelegate.outlineView(_:viewFor:item:))) }

    override var objectValueSelector: Selector { #selector(NSOutlineViewDataSource.outlineView(_:objectValueFor:byItem:)) }

    override func item(forRow row: Int) -> AnyObject? { tree.item(atRow: row) }

    override func objectValue(column: NSTableColumn?, row: Int) -> AnyObject? {
        guard let item = tree.item(atRow: row) else { return nil }
        return TableMessage.object(dataSource, objectValueSelector, table, column, item)
    }

    override func viewFromDelegate(column: NSTableColumn?, row: Int) -> NSView? {
        guard let item = tree.item(atRow: row) else { return nil }
        return TableMessage.object(delegate, #selector(NSOutlineViewDelegate.outlineView(_:viewFor:item:)), table, column, item) as? NSView
    }

    override func rowViewFromDelegate(row: Int) -> NSTableRowView? {
        guard let item = tree.item(atRow: row) else { return nil }
        return TableMessage.object(delegate, #selector(NSOutlineViewDelegate.outlineView(_:rowViewForItem:)), table, item) as? NSTableRowView
    }

    override var hasHeights: Bool { TableMessage.responds(delegate, #selector(NSOutlineViewDelegate.outlineView(_:heightOfRowByItem:))) }

    override func heightFromDelegate(row: Int) -> CGFloat? {
        guard let item = tree.item(atRow: row) else { return nil }
        return TableMessage.float(delegate, #selector(NSOutlineViewDelegate.outlineView(_:heightOfRowByItem:)), table, item)
    }

    override func isGroup(row: Int) -> Bool {
        guard let item = tree.item(atRow: row) else { return false }
        return TableMessage.bool(delegate, #selector(NSOutlineViewDelegate.outlineView(_:isGroupItem:)), table, item) ?? false
    }

    override func shouldSelect(row: Int) -> Bool {
        guard let item = tree.item(atRow: row) else { return true }
        return TableMessage.bool(delegate, #selector(NSOutlineViewDelegate.outlineView(_:shouldSelectItem:)), table, item) ?? true
    }

    override func willDisplay(cell: NSCell, column: NSTableColumn?, row: Int) {
        guard let item = tree.item(atRow: row) else { return }
        TableMessage.send(delegate, #selector(NSOutlineViewDelegate.outlineView(_:willDisplayCell:for:item:)), table, cell, column, item)
    }

    override func delegateDataCell(column: NSTableColumn?, row: Int) -> NSCell? {
        guard let item = tree.item(atRow: row) else { return nil }
        return TableMessage.object(delegate, #selector(NSOutlineViewDelegate.outlineView(_:dataCellFor:item:)), table, column, item) as? NSCell
    }

    override func didAdd(rowView: NSTableRowView, row: Int) {
        if !TableMessage.send(delegate, #selector(NSOutlineViewDelegate.outlineView(_:didAdd:forRow:)), table, rowView, row: row) {
            super.didAdd(rowView: rowView, row: row)
        }
    }

    override func didRemove(rowView: NSTableRowView, row: Int) {
        if !TableMessage.send(delegate, #selector(NSOutlineViewDelegate.outlineView(_:didRemove:forRow:)), table, rowView, row: row) {
            super.didRemove(rowView: rowView, row: row)
        }
    }

    override var selectionDidChange: (selector: Selector, notification: String) {
        (#selector(NSOutlineViewDelegate.outlineViewSelectionDidChange(_:)), "NSOutlineViewSelectionDidChangeNotification")
    }

    override func indentation(row: Int) -> CGFloat {
        guard tree.rows.indices.contains(row), let outline else { return 0 }
        return CGFloat(OutlineLayout.indentation(level: tree.rows[row].level, perLevel: Double(outline.indentationPerLevel)))
    }

    override var outlineColumn: NSTableColumn? { outline?.outlineTableColumn }

    override func sortDescriptorsDidChange(_ old: [NSSortDescriptor]) {
        TableMessage.send(dataSource, #selector(NSOutlineViewDataSource.outlineView(_:sortDescriptorsDidChange:)), table, old as NSArray)
    }

    override func mouseDownInHeader(of column: NSTableColumn) {
        TableMessage.send(delegate, #selector(NSOutlineViewDelegate.outlineView(_:mouseDownInHeaderOf:)), table, column)
    }

    override func didClick(_ column: NSTableColumn) {
        TableMessage.send(delegate, #selector(NSOutlineViewDelegate.outlineView(_:didClick:)), table, column)
    }

    /// The triangle's frame, for an item that can be expanded.
    private func disclosureRect(row: Int) -> NSRect? {
        guard let outline, tree.rows.indices.contains(row) else { return nil }
        let frame = outline.frameOfOutlineCell(atRow: row)
        return frame.width > 0 ? frame : nil
    }

    /// A click on the triangle opens or closes its item, with the option key its items under it too.
    override func handleDisclosureClick(at point: NSPoint, row: Int) -> Bool {
        guard let outline, let rect = disclosureRect(row: row), rect.contains(point) else { return false }
        let item = tree.rows[row].item
        let all = NSEvent.modifierFlags.contains(.option)
        if tree.isExpanded(item) { outline.collapseItem(item, collapseChildren: all) } else { outline.expandItem(item, expandChildren: all) }
        return true
    }

    /// The right arrow opens the selected item or moves to its first child; the left arrow closes it or moves to its parent.
    override func handleKey(_ event: NSEvent) -> Bool {
        guard let outline, event.keyCode == 124 || event.keyCode == 123 else { return false }
        let row = outline.selectedRow
        guard tree.rows.indices.contains(row) else { return false }
        let item = tree.rows[row].item
        switch tree.keyAction(row: row, right: event.keyCode == 124, expandable: expandable(item)) {
        case .expand: outline.expandItem(item)
        case .collapse: outline.collapseItem(item)
        case .select(let next): outline.selectOnly(next)
        default: break
        }
        return true
    }

    override func drawDisclosure(row: Int, column: NSTableColumn) {
        guard let outline, column === outline.outlineTableColumn else { return }
        drawTriangle(row: row, in: outline.rect(ofRow: row), light: outline.isRowSelected(row) && outline.drawsEmphasized)
    }

    /// The triangle, pointing right when closed and down when open; a sidebar's group rows show none.
    override func drawTriangle(row: Int, in rowRect: NSRect, light: Bool) {
        guard let outline, !(outline.isSourceList && isGroup(row: row)), let rect = disclosureRect(row: row) else { return }
        let open = tree.isExpanded(tree.rows[row].item)
        let cx = rect.midX, cy = rowRect.midY
        let points = open ? [NSPoint(x: cx - 4, y: cy - 2), NSPoint(x: cx + 4, y: cy - 2), NSPoint(x: cx, y: cy + 3)]
            : [NSPoint(x: cx - 2, y: cy - 4), NSPoint(x: cx + 3, y: cy), NSPoint(x: cx - 2, y: cy + 4)]
        let path = NSBezierPath()
        path.move(to: points[0])
        path.line(to: points[1])
        path.line(to: points[2])
        path.close()
        NSGraphicsContext.saveGraphicsState()
        (light ? NSColor.white : NSColor.tertiaryLabelColor).setFill()
        path.fill()
        NSGraphicsContext.restoreGraphicsState()
    }
}
#endif
