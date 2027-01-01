import Foundation
import CoreGraphics
import UIKitPrivate

// Dragging a table's rows, and dropping on them. What both have in common is in ListDragAndDrop.swift.

@objc(UITableViewDragAndDrop) @implementation
extension UITableView {
    /// The object that gives the items to drag; the table's rows can be dragged while there is one.
    @objc weak var dragDelegate: (any UITableViewDragDelegate)? {
        get { table.dragDelegate }
        set {
            table.dragDelegate = newValue
            dragController.setDrags(newValue != nil, enabled: table.dragInteractionEnabled)
        }
    }

    /// The object that takes dropped items; the table can be dropped on while there is one.
    @objc weak var dropDelegate: (any UITableViewDropDelegate)? {
        get { table.dropDelegate }
        set {
            table.dropDelegate = newValue
            dragController.setDrops(newValue != nil)
        }
    }
}

extension UITableView {
    /// The table's drag and drop interactions, made when first needed.
    @nonobjc var dragController: ListDragController {
        if let made = table.dragging { return made }
        let made = ListDragController(self)
        table.dragging = made
        return made
    }
}

extension UITableView: DragDropList {
    @nonobjc func dragPath(at point: CGPoint) -> RowPath? { tableLayout.row(at: point) }
    @nonobjc func dragCell(_ path: RowPath) -> UIView? { table.visibleCells[path] }
    @nonobjc func setDragState(_ state: Int, at path: RowPath) { table.visibleCells[path]?.setDragState(state) }
    @nonobjc func endDragStates() { for cell in table.visibleCells.values { cell.setDragState(0) } }

    @nonobjc func dragItems(for session: any UIDragSession, at path: RowPath) -> [UIDragItem] {
        dragDelegate?.tableView(self, itemsForBeginning: session, at: IndexPath(path)) ?? []
    }

    @nonobjc func dragItems(adding session: any UIDragSession, at path: RowPath, point: CGPoint) -> [UIDragItem] {
        dragDelegate?.tableView?(self, itemsForAddingTo: session, at: IndexPath(path), point: point) ?? []
    }

    @nonobjc func dragPreviewParameters(at path: RowPath) -> UIDragPreviewParameters? {
        dragDelegate?.tableView?(self, dragPreviewParametersForRowAt: IndexPath(path)) ?? nil
    }

    @nonobjc func dragBegins(_ session: any UIDragSession) { dragDelegate?.tableView?(self, dragSessionWillBegin: session) }
    @nonobjc func dragEnds(_ session: any UIDragSession) { dragDelegate?.tableView?(self, dragSessionDidEnd: session) }
    @nonobjc func dragAllowsMove(_ session: any UIDragSession) -> Bool { dragDelegate?.tableView?(self, dragSessionAllowsMoveOperation: session) ?? true }
    @nonobjc func dragIsRestricted(_ session: any UIDragSession) -> Bool {
        dragDelegate?.tableView?(self, dragSessionIsRestrictedToDraggingApplication: session) ?? false
    }

    @nonobjc func dropIsTaken(_ session: any UIDropSession) -> Bool { dropDelegate?.tableView?(self, canHandle: session) ?? (dropDelegate != nil) }
    @nonobjc func dropEnters(_ session: any UIDropSession) { dropDelegate?.tableView?(self, dropSessionDidEnter: session) }
    @nonobjc func dropExits(_ session: any UIDropSession) { dropDelegate?.tableView?(self, dropSessionDidExit: session) }
    @nonobjc func dropEnds(_ session: any UIDropSession) { dropDelegate?.tableView?(self, dropSessionDidEnd: session) }
    @nonobjc func dropDestination(at point: CGPoint, source: RowPath?) -> RowPath? { tableLayout.dropDestination(at: point.y, source: source) }
    @nonobjc var refusesDropOverSource: Bool { true }
    @nonobjc func dropProposal(_ session: any UIDropSession, over path: RowPath?) -> UIDropProposal? {
        dropDelegate?.tableView?(self, dropSessionDidUpdate: session, withDestinationIndexPath: path.map(IndexPath.init))
    }
    @nonobjc func plainProposal(_ operation: UIDropOperation) -> UIDropProposal { UITableViewDropProposal(operation: operation) }

    @nonobjc func performDrop(_ drop: ListDrop, at point: CGPoint) {
        let proposal = drop.proposal as? UITableViewDropProposal ?? UITableViewDropProposal(operation: drop.proposal.operation)
        let place = tableLayout.dropPlace(at: point.y, intent: ListDropIntent(rawValue: proposal.intent.rawValue) ?? .unspecified, source: drop.source)
        let settled = UITableViewDropProposal(operation: proposal.operation, intent: UITableViewDropProposal.Intent(rawValue: place.intent.rawValue) ?? .unspecified)
        dropDelegate?.tableView(self, performDropWith: TableDropCoordinator(self, drop, settled, destination: place.path.map(IndexPath.init)))
    }
}

extension UITableViewCell {
    /// Shows where the cell is in a drag, telling a subclass of a change. A cell being dragged takes no touches unless
    /// it asks to.
    @nonobjc func setDragState(_ state: Int) {
        guard cell.dragState != state else { return }
        if cell.dragState != 2, state == 2, !cell.userInteractionEnabledWhileDragging {
            cell.touchesHeldByDrag = isUserInteractionEnabled
            isUserInteractionEnabled = false
        } else if cell.dragState == 2, state != 2, let held = cell.touchesHeldByDrag {
            isUserInteractionEnabled = held
            cell.touchesHeldByDrag = nil
        }
        cell.dragState = state
        dragStateDidChange(UITableViewCell.DragState(rawValue: state) ?? .none)
        setNeedsUpdate()
    }
}

/// One item of a drop on a table.
final class TableDropItem: NSObject, UITableViewDropItem {
    let dragItem: UIDragItem
    let sourceIndexPath: IndexPath?
    let previewSize: CGSize

    init(_ item: UIDragItem, in drop: ListDrop) {
        dragItem = item
        sourceIndexPath = drop.source(of: item).map(IndexPath.init)
        previewSize = drop.previewSize(of: item)
        super.init()
    }
}

/// What the drop delegate is given to take a drop with.
final class TableDropCoordinator: NSObject, UITableViewDropCoordinator {
    private weak var table: UITableView?
    private let drop: ListDrop
    let items: [any UITableViewDropItem]
    let destinationIndexPath: IndexPath?
    let proposal: UITableViewDropProposal
    var session: any UIDropSession { drop.session }

    init(_ table: UITableView, _ drop: ListDrop, _ proposal: UITableViewDropProposal, destination: IndexPath?) {
        self.table = table
        self.drop = drop
        self.proposal = proposal
        destinationIndexPath = destination
        items = drop.session.items.map { TableDropItem($0, in: drop) }
        super.init()
    }

    private func settle(_ item: UIDragItem, at indexPath: IndexPath, rect: CGRect?) -> any UIDragAnimating {
        drop.settle(item, on: { [weak table] in table?.cellForRow(at: indexPath) }, rect: rect,
                    parameters: { [weak table] in table.flatMap { $0.dropDelegate?.tableView?($0, dropPreviewParametersForRowAt: indexPath) ?? nil } })
    }

    func drop(_ dragItem: UIDragItem, toRowAt indexPath: IndexPath) -> any UIDragAnimating { settle(dragItem, at: indexPath, rect: nil) }
    func drop(_ dragItem: UIDragItem, intoRowAt indexPath: IndexPath, rect: CGRect) -> any UIDragAnimating { settle(dragItem, at: indexPath, rect: rect) }

    func drop(_ dragItem: UIDragItem, to target: UIDragPreviewTarget) -> any UIDragAnimating {
        drop.settle(dragItem, with: DragAnimator()) { $0.retargetedPreview(with: target) }
    }

    func drop(_ dragItem: UIDragItem, to placeholder: UITableViewDropPlaceholder) -> any UITableViewDropPlaceholderContext {
        let context = TablePlaceholderContext(table, dragItem)
        table?.insertPlaceholder(placeholder, for: context)
        return drop.settle(dragItem, with: context) { [weak table] _ in
            guard let cell = table?.table.placeholderCells[ObjectIdentifier(context)], cell.window != nil else { return nil }
            return UITargetedDragPreview(view: cell, parameters: placeholder.previewParametersProvider?(cell) ?? UIDragPreviewParameters())
        }
    }
}

/// A placeholder in a table that waits for an item's data.
final class TablePlaceholderContext: DragAnimator, UITableViewDropPlaceholderContext {
    private weak var table: UITableView?
    let dragItem: UIDragItem

    init(_ table: UITableView?, _ item: UIDragItem) {
        self.table = table
        dragItem = item
        super.init()
    }

    func commitInsertion(dataSourceUpdates: (IndexPath) -> Void) -> Bool { table?.commitPlaceholder(self, dataSourceUpdates) ?? false }
    func deletePlaceholder() -> Bool { table?.removePlaceholder(self) != nil }
}

// MARK: Placeholders

extension UITableView {
    /// Shows a placeholder's cell before a row, which the data source knows nothing of.
    @nonobjc func insertPlaceholder(_ placeholder: UITableViewDropPlaceholder, for context: TablePlaceholderContext) {
        let cell = dequeueReusableCell(withIdentifier: placeholder.reuseIdentifier, for: placeholder.insertionIndexPath as IndexPath)
        placeholder.cellUpdateHandler?(cell)
        cell.frame.size.width = bounds.width
        let height = placeholder.rowHeight >= 0 ? placeholder.rowHeight : table.rowHeight >= 0 ? table.rowHeight : cell.fittingRowHeight
        let key = ObjectIdentifier(context)
        table.placeholders.add(key, before: RowPath(placeholder.insertionIndexPath as IndexPath), height: height)
        table.placeholderCells[key] = cell
        placeholdersChanged()
    }

    /// Takes a placeholder away. Returns the row it stood before, or where its own row goes when it is committed;
    /// nil when it is gone already.
    @nonobjc @discardableResult func removePlaceholder(_ context: TablePlaceholderContext, committed: Bool = false) -> RowPath? {
        let key = ObjectIdentifier(context)
        guard let path = committed ? table.placeholders.commit(key) : table.placeholders.remove(key) else { return nil }
        if let cell = table.placeholderCells.removeValue(forKey: key) { enqueuePlaceholder(cell) }
        placeholdersChanged()
        return path
    }

    /// Has the data source take the item in, and shows its row in the placeholder's place.
    @nonobjc func commitPlaceholder(_ context: TablePlaceholderContext, _ updates: (IndexPath) -> Void) -> Bool {
        guard table.placeholders.path(before: ObjectIdentifier(context)) != nil else { return false }
        beginUpdates()
        if let path = removePlaceholder(context, committed: true) {
            updates(IndexPath(path))
            table.pendingUpdate?.insertedRows.insert(path)
        }
        endUpdates()
        return true
    }

    /// Takes every placeholder away, as a reload does.
    @nonobjc func forgetPlaceholders() {
        table.placeholders.removeAll()
        for cell in table.placeholderCells.values { enqueuePlaceholder(cell) }
        table.placeholderCells.removeAll()
    }

    @nonobjc private func enqueuePlaceholder(_ cell: UITableViewCell) {
        cell.removeFromSuperview()
        if let identifier = cell.reuseIdentifier { table.reusableCells[identifier, default: []].append(cell) }
    }

    /// Makes room in the layout for the placeholders there are now.
    @nonobjc private func placeholdersChanged() {
        guard var layout = table.layout else { return }
        for section in layout.sections.indices { for row in layout.sections[section].gaps.keys { layout.setGap(0, above: RowPath(section: section, row: row)) } }
        makeRoom(in: &layout)
        table.layout = layout
        contentSize = CGSize(width: bounds.width, height: layout.contentHeight)
        setNeedsLayout()
    }

    /// Keeps space in a layout for the placeholders.
    @nonobjc func makeRoom(in layout: inout TableLayout) {
        for (path, entries) in Dictionary(grouping: table.placeholders.entries, by: \.before) {
            layout.setGap(entries.reduce(0) { $0 + $1.height }, above: path)
        }
    }

    /// Places the placeholders' cells in the space kept for them.
    @nonobjc func layOutPlaceholders() {
        let layout = tableLayout
        for (path, entries) in Dictionary(grouping: table.placeholders.entries, by: \.before) {
            var y = layout.gapTop(above: path)
            for entry in entries {
                guard let cell = table.placeholderCells[entry.key] else { continue }
                cell.frame = CGRect(x: layout.rowMargins.left, y: y, width: max(0, layout.width - layout.rowMargins.left - layout.rowMargins.right), height: entry.height)
                if cell.superview !== self { addSubview(cell) }
                y += entry.height
            }
        }
    }
}
