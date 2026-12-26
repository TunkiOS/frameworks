import Foundation
import CoreGraphics
import UIKitPrivate

// Dragging a collection view's items, and dropping on them. What this has in common with a table is in
// ListDragAndDrop.swift.

@objc(UICollectionViewDragAndDrop) @implementation
extension UICollectionView {
    /// The object that gives the items to drag; the view's items can be dragged while there is one.
    @objc weak var dragDelegate: (any UICollectionViewDragDelegate)? {
        get { collection.dragDelegate }
        set {
            collection.dragDelegate = newValue
            dragController.setDrags(newValue != nil, enabled: collection.dragInteractionEnabled)
        }
    }

    /// The object that takes dropped items; the view can be dropped on while there is one.
    @objc weak var dropDelegate: (any UICollectionViewDropDelegate)? {
        get { collection.dropDelegate }
        set {
            collection.dropDelegate = newValue
            dragController.setDrops(newValue != nil)
        }
    }
}

extension UICollectionView {
    /// The view's drag and drop interactions, made when first needed.
    @nonobjc var dragController: ListDragController {
        if let made = collection.dragging { return made }
        let made = ListDragController(self)
        collection.dragging = made
        return made
    }
}

extension UICollectionView: DragDropList {
    @nonobjc func dragPath(at point: CGPoint) -> RowPath? { indexPathForItem(at: point).map(RowPath.init) }
    @nonobjc func dragCell(_ path: RowPath) -> UIView? { collection.visibleCells[path] }
    @nonobjc func setDragState(_ state: Int, at path: RowPath) { collection.visibleCells[path]?.setDragState(state) }
    @nonobjc func endDragStates() { for cell in collection.visibleCells.values { cell.setDragState(0) } }

    @nonobjc func dragItems(for session: any UIDragSession, at path: RowPath) -> [UIDragItem] {
        dragDelegate?.collectionView(self, itemsForBeginning: session, at: IndexPath(path)) ?? []
    }

    @nonobjc func dragItems(adding session: any UIDragSession, at path: RowPath, point: CGPoint) -> [UIDragItem] {
        dragDelegate?.collectionView?(self, itemsForAddingTo: session, at: IndexPath(path), point: point) ?? []
    }

    @nonobjc func dragPreviewParameters(at path: RowPath) -> UIDragPreviewParameters? {
        dragDelegate?.collectionView?(self, dragPreviewParametersForItemAt: IndexPath(path)) ?? nil
    }

    @nonobjc func dragBegins(_ session: any UIDragSession) { dragDelegate?.collectionView?(self, dragSessionWillBegin: session) }
    @nonobjc func dragEnds(_ session: any UIDragSession) { dragDelegate?.collectionView?(self, dragSessionDidEnd: session) }
    @nonobjc func dragAllowsMove(_ session: any UIDragSession) -> Bool { dragDelegate?.collectionView?(self, dragSessionAllowsMoveOperation: session) ?? true }
    @nonobjc func dragIsRestricted(_ session: any UIDragSession) -> Bool {
        dragDelegate?.collectionView?(self, dragSessionIsRestrictedToDraggingApplication: session) ?? false
    }

    @nonobjc func dropIsTaken(_ session: any UIDropSession) -> Bool { dropDelegate?.collectionView?(self, canHandle: session) ?? (dropDelegate != nil) }
    @nonobjc func dropEnters(_ session: any UIDropSession) { dropDelegate?.collectionView?(self, dropSessionDidEnter: session) }
    @nonobjc func dropExits(_ session: any UIDropSession) { dropDelegate?.collectionView?(self, dropSessionDidExit: session) }
    @nonobjc func dropEnds(_ session: any UIDropSession) { dropDelegate?.collectionView?(self, dropSessionDidEnd: session) }

    /// QUIRK: a drop goes to the item under it and to none in the space between items, whatever the intent, and the
    /// intent the delegate proposed is handed back as it is; observed as the rest, pinned by runListDropTests.
    @nonobjc func dropDestination(at point: CGPoint, source: RowPath?) -> RowPath? { dragPath(at: point) }
    @nonobjc var refusesDropOverSource: Bool { false }
    @nonobjc func dropProposal(_ session: any UIDropSession, over path: RowPath?) -> UIDropProposal? {
        dropDelegate?.collectionView?(self, dropSessionDidUpdate: session, withDestinationIndexPath: path.map(IndexPath.init))
    }
    @nonobjc func plainProposal(_ operation: UIDropOperation) -> UIDropProposal { UICollectionViewDropProposal(operation: operation) }

    @nonobjc func performDrop(_ drop: ListDrop, at point: CGPoint) {
        let proposal = drop.proposal as? UICollectionViewDropProposal ?? UICollectionViewDropProposal(operation: drop.proposal.operation)
        dropDelegate?.collectionView(self, performDropWith: CollectionDropCoordinator(self, drop, proposal, destination: indexPathForItem(at: point)))
    }
}

extension UICollectionViewCell {
    /// Shows where the cell is in a drag, telling a subclass of a change.
    @nonobjc func setDragState(_ state: Int) {
        guard collectionCell.dragState != state else { return }
        collectionCell.dragState = state
        dragStateDidChange(UICollectionViewCell.DragState(rawValue: state) ?? .none)
        setNeedsUpdate()
    }
}

/// One item of a drop on a collection view.
final class CollectionDropItem: NSObject, UICollectionViewDropItem {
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
final class CollectionDropCoordinator: NSObject, UICollectionViewDropCoordinator {
    private weak var view: UICollectionView?
    private let drop: ListDrop
    let items: [any UICollectionViewDropItem]
    let destinationIndexPath: IndexPath?
    let proposal: UICollectionViewDropProposal
    var session: any UIDropSession { drop.session }

    init(_ view: UICollectionView, _ drop: ListDrop, _ proposal: UICollectionViewDropProposal, destination: IndexPath?) {
        self.view = view
        self.drop = drop
        self.proposal = proposal
        destinationIndexPath = destination
        items = drop.session.items.map { CollectionDropItem($0, in: drop) }
        super.init()
    }

    private func settle(_ item: UIDragItem, at indexPath: IndexPath, rect: CGRect?) -> any UIDragAnimating {
        drop.settle(item, on: { [weak view] in view?.cellForItem(at: indexPath) }, rect: rect,
                    parameters: { [weak view] in view.flatMap { $0.dropDelegate?.collectionView?($0, dropPreviewParametersForItemAt: indexPath) ?? nil } })
    }

    func drop(_ dragItem: UIDragItem, toItemAt indexPath: IndexPath) -> any UIDragAnimating { settle(dragItem, at: indexPath, rect: nil) }
    func drop(_ dragItem: UIDragItem, intoItemAt indexPath: IndexPath, rect: CGRect) -> any UIDragAnimating { settle(dragItem, at: indexPath, rect: rect) }

    func drop(_ dragItem: UIDragItem, to target: UIDragPreviewTarget) -> any UIDragAnimating {
        drop.settle(dragItem, with: DragAnimator()) { $0.retargetedPreview(with: target) }
    }

    func drop(_ dragItem: UIDragItem, to placeholder: UICollectionViewDropPlaceholder) -> any UICollectionViewDropPlaceholderContext {
        let context = CollectionPlaceholderContext(view, dragItem, placeholder)
        view?.insertPlaceholder(context)
        return drop.settle(dragItem, with: context) { [weak view] _ in
            guard let cell = view?.collection.placeholderCells[ObjectIdentifier(context)], cell.window != nil else { return nil }
            return UITargetedDragPreview(view: cell, parameters: placeholder.previewParametersProvider?(cell) ?? UIDragPreviewParameters())
        }
    }
}

/// A placeholder in a collection view that waits for an item's data.
final class CollectionPlaceholderContext: DragAnimator, UICollectionViewDropPlaceholderContext {
    private weak var view: UICollectionView?
    let dragItem: UIDragItem
    let placeholder: UICollectionViewDropPlaceholder

    init(_ view: UICollectionView?, _ item: UIDragItem, _ placeholder: UICollectionViewDropPlaceholder) {
        self.view = view
        dragItem = item
        self.placeholder = placeholder
        super.init()
    }

    func commitInsertion(dataSourceUpdates: (IndexPath) -> Void) -> Bool { view?.commitPlaceholder(self, dataSourceUpdates) ?? false }
    func deletePlaceholder() -> Bool { view?.removePlaceholder(self) != nil }

    /// Has the placeholder's block set its cell up again.
    func setNeedsCellUpdate() {
        if let cell = view?.collection.placeholderCells[ObjectIdentifier(self)] { placeholder.cellUpdateHandler?(cell) }
    }
}

// MARK: Placeholders

// QUIRK: the layout sees a placeholder as an item, as does `numberOfItems(inSection:)`, while the items on show, their
// cells and what the data source is asked are numbered as if it were not there. Observed on Mac Catalyst 27.0 by
// dropping on a collection view with a layout that logs what it sees, pinned by runListPlaceholderTests.

extension UICollectionView {
    /// Makes room for a placeholder; its cell comes with the next layout.
    @nonobjc func insertPlaceholder(_ context: CollectionPlaceholderContext) {
        let key = ObjectIdentifier(context)
        placeholdersChange { $0.add(key, before: RowPath(context.placeholder.insertionIndexPath as IndexPath)) }
        collection.placeholderContexts[key] = context
    }

    /// Takes a placeholder away. Returns the item it stood before, or where its own item goes when it is
    /// committed; nil when it is gone already.
    @nonobjc @discardableResult func removePlaceholder(_ context: CollectionPlaceholderContext, committed: Bool = false) -> RowPath? {
        let key = ObjectIdentifier(context)
        var path: RowPath?
        placeholdersChange { path = committed ? $0.commit(key) : $0.remove(key) }
        guard let path else { return nil }
        forgetPlaceholder(key)
        return path
    }

    /// Has the data source take the item in, and shows it in the placeholder's place.
    @nonobjc func commitPlaceholder(_ context: CollectionPlaceholderContext, _ updates: (IndexPath) -> Void) -> Bool {
        guard collection.placeholders.path(before: ObjectIdentifier(context)) != nil else { return false }
        _ = counts
        beginBatch()
        if let path = removePlaceholder(context, committed: true) {
            updates(IndexPath(path))
            collection.pendingUpdate?.insertedRows.insert(path)
        }
        endBatch()
        return true
    }

    /// Changes the placeholders, and with them the items the layout sees.
    @nonobjc private func placeholdersChange(_ change: (inout ListPlaceholders<ObjectIdentifier>) -> Void) {
        let old = collection.placeholders
        change(&collection.placeholders)
        moveMeasurements(from: old) { $0 }
        invalidateLayoutState()
    }

    /// Takes the measured sizes of the layout's items along to their places, by where each item of the data goes.
    @nonobjc func moveMeasurements(from old: ListPlaceholders<ObjectIdentifier>, _ map: (RowPath) -> RowPath?) {
        let new = collection.placeholders
        collectionViewLayout.moveMeasurements { place in old.row(at: place).flatMap(map).map(new.place(ofRow:)) }
    }

    @nonobjc func forgetPlaceholder(_ key: ObjectIdentifier) {
        collection.placeholderContexts[key] = nil
        if let cell = collection.placeholderCells.removeValue(forKey: key) { enqueue(cell) }
    }

    /// Takes every placeholder away, as a reload does.
    @nonobjc func forgetPlaceholders() {
        collection.placeholders.removeAll()
        for key in Array(collection.placeholderContexts.keys) { forgetPlaceholder(key) }
    }

    /// Places the cells of the placeholders that are wanted, and takes the others away.
    @nonobjc func layOutPlaceholders(_ wanted: [ObjectIdentifier: UICollectionViewLayoutAttributes]) {
        for (key, cell) in collection.placeholderCells where wanted[key] == nil {
            collection.placeholderCells[key] = nil
            enqueue(cell)
        }
        for (key, attributes) in wanted {
            guard let context = collection.placeholderContexts[key] else { continue }
            let cell: UICollectionViewCell
            if let shown = collection.placeholderCells[key] { cell = shown } else {
                cell = dequeueReusableCell(withReuseIdentifier: context.placeholder.reuseIdentifier, for: context.placeholder.insertionIndexPath as IndexPath)
                collection.placeholderCells[key] = cell
                context.placeholder.cellUpdateHandler?(cell)
            }
            cell.apply(attributes)
            if cell.superview !== self { addSubview(cell) }
        }
    }
}
