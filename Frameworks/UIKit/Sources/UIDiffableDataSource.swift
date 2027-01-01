import UIKitPrivate
import Foundation

/// An Objective-C identifier as a snapshot keeps it: the object itself, compared with `isEqual:` and
/// `hash`, so that what comes back out is the object that went in.
struct IdentifierKey: Hashable {
    let object: NSObject

    static func == (lhs: IdentifierKey, rhs: IdentifierKey) -> Bool { lhs.object.isEqual(rhs.object) }

    func hash(into hasher: inout Hasher) { hasher.combine(object.hash) }
}

/// The key an Objective-C identifier is kept under.
func identifierKey(_ identifier: Any) -> IdentifierKey {
    IdentifierKey(object: identifier as AnyObject as! NSObject)
}

/// Raises the exception a snapshot raises for a change it cannot make.
func raiseSnapshotError(_ error: SnapshotError, _ name: String) {
    let reason: String
    switch error {
    case .noSections: reason = "there are no sections to add the items to"
    case .missingSection: reason = "a section identifier is not in the snapshot"
    case .missingItem: reason = "an item identifier is not in the snapshot"
    case .duplicateSection: reason = "a section identifier is already in the snapshot or given twice"
    case .duplicateItem: reason = "an item identifier is already in the snapshot or given twice"
    case .moveToSelf: reason = "an item cannot be moved next to itself"
    }
    NSException(name: .internalInconsistencyException, reason: "\(name): \(reason)", userInfo: nil).raise()
}

// The snapshot of a whole data source is CollectionViewCore's class. The data sources here work on
// UIKitPrivate's model of one, read from a snapshot's sections, items and marks and written back the same
// way.
extension NSDiffableDataSourceSnapshotReference {
    @nonobjc var model: SnapshotModel<IdentifierKey, IdentifierKey> {
        get {
            var model = SnapshotModel<IdentifierKey, IdentifierKey>()
            // What a snapshot holds is unique, and its marks may name what it no longer holds: those are left out.
            try? model.appendSections(sectionIdentifiers.map(identifierKey))
            for section in sectionIdentifiers {
                try? model.appendItems(itemIdentifiersInSection(withIdentifier: section).map(identifierKey), to: identifierKey(section))
            }
            for section in reloadedSectionIdentifiers { try? model.reloadSections([identifierKey(section)]) }
            for item in reloadedItemIdentifiers { try? model.reloadItems([identifierKey(item)]) }
            for item in reconfiguredItemIdentifiers { try? model.reconfigureItems([identifierKey(item)]) }
            return model
        }
        set {
            deleteAllItems()
            appendSections(withIdentifiers: newValue.sections.map(\.object))
            for section in newValue.sections {
                appendItems(withIdentifiers: (newValue.items(in: section) ?? []).map(\.object), intoSectionWithIdentifier: section.object)
            }
            reloadSections(withIdentifiers: newValue.reloadedSections.map(\.object))
            reloadItems(withIdentifiers: newValue.reloadedItems.map(\.object))
            reconfigureItems(withIdentifiers: newValue.reconfiguredItems.map(\.object))
        }
    }
}

@objc @implementation
extension NSDiffableDataSourceSectionSnapshotReference {
    @nonobjc final var model = SectionSnapshotModel<IdentifierKey>()

    /// An empty snapshot.
    @objc override init() {
        super.init()
    }

    /// A copy with the same items and expansion.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = NSDiffableDataSourceSectionSnapshotReference()
        copy.model = model
        return copy
    }

    /// Adds root items at the end.
    @objc(appendItems:) func appendItems(_ items: [Any]) {
        change { model throws(SnapshotError) in try model.append(items.map(identifierKey)) }
    }

    /// Adds items at the end of a parent's children, or of the roots for nil.
    @objc(appendItems:intoParentItem:) func appendItems(_ items: [Any], intoParentItem parentItem: Any?) {
        change { model throws(SnapshotError) in try model.append(items.map(identifierKey), to: parentItem.map(identifierKey)) }
    }

    /// Puts items just before an item, under its parent.
    @objc(insertItems:beforeItem:) func insertItems(_ items: [Any], beforeItem beforeIdentifier: Any) {
        change { model throws(SnapshotError) in try model.insert(items.map(identifierKey), next: identifierKey(beforeIdentifier), after: false) }
    }

    /// Puts items just after an item, under its parent.
    @objc(insertItems:afterItem:) func insertItems(_ items: [Any], afterItem afterIdentifier: Any) {
        change { model throws(SnapshotError) in try model.insert(items.map(identifierKey), next: identifierKey(afterIdentifier), after: true) }
    }

    /// Takes items out with their children; ones the snapshot lacks are passed over.
    @objc(deleteItems:) func deleteItems(_ items: [Any]) {
        model.delete(items.map(identifierKey))
    }

    /// Takes every item out.
    @objc func deleteAllItems() {
        model.deleteAll()
    }

    /// Expands items, showing their children.
    @objc(expandItems:) func expandItems(_ items: [Any]) {
        model.expand(items.map(identifierKey))
    }

    /// Collapses items, hiding their children.
    @objc(collapseItems:) func collapseItems(_ items: [Any]) {
        model.collapse(items.map(identifierKey))
    }

    /// Replaces a parent's children with another snapshot's items.
    @objc(replaceChildrenOfParentItem:withSnapshot:)
    func replaceChildren(ofParentItem parentItem: Any, with snapshot: NSDiffableDataSourceSectionSnapshotReference) {
        let other = snapshot.model
        change { model throws(SnapshotError) in try model.replace(childrenOf: identifierKey(parentItem), using: other) }
    }

    /// Puts another snapshot's items just before an item.
    @objc(insertSnapshot:beforeItem:) func insert(_ snapshot: NSDiffableDataSourceSectionSnapshotReference, beforeItem item: Any) {
        let other = snapshot.model
        change { model throws(SnapshotError) in try model.insert(other, next: identifierKey(item), after: false) }
    }

    /// Puts another snapshot's items just after an item, answering the item the model works out, for the
    /// category that declares it.
    @objc(insertSnapshot:afterItem:) final func insertAnswering(_ snapshot: NSDiffableDataSourceSectionSnapshotReference, afterItem item: Any) -> Any? {
        let other = snapshot.model, anchor = identifierKey(item)
        let answer = model.itemAnswered(insertingAfter: anchor, from: other)
        change { model throws(SnapshotError) in try model.insert(other, next: anchor, after: true) }
        return answer?.object
    }

    /// Whether an item is expanded.
    @objc(isExpanded:) func isExpanded(_ item: Any) -> Bool { model.isExpanded(identifierKey(item)) }

    /// Whether an item shows.
    @objc(isVisible:) func isVisible(_ item: Any) -> Bool { model.isVisible(identifierKey(item)) }

    /// Whether the snapshot has an item.
    @objc(containsItem:) func containsItem(_ item: Any) -> Bool { model.contains(identifierKey(item)) }

    /// How deep an item is; 0 for a root.
    @objc(levelOfItem:) func level(ofItem item: Any) -> Int { model.level(of: identifierKey(item)) }

    /// Where an item is among all items, or NSNotFound.
    @objc(indexOfItem:) func index(ofItem item: Any) -> Int { model.index(of: identifierKey(item)) ?? NSNotFound }

    /// An item's parent, or nil for a root.
    @objc(parentOfChildItem:) func parent(ofChildItem childItem: Any) -> Any? { model.parent(of: identifierKey(childItem))?.object }

    /// A snapshot of a parent's children.
    @objc(snapshotOfParentItem:) func ofParentItem(_ parentItem: Any) -> NSDiffableDataSourceSectionSnapshotReference {
        ofParentItem(parentItem, includingParentItem: false)
    }

    /// A snapshot of a parent's children, under the parent when asked.
    @objc(snapshotOfParentItem:includingParentItem:)
    func ofParentItem(_ parentItem: Any, includingParentItem: Bool) -> NSDiffableDataSourceSectionSnapshotReference {
        let made = NSDiffableDataSourceSectionSnapshotReference()
        made.model = model.snapshot(of: identifierKey(parentItem), includingParent: includingParentItem)
        return made
    }

    /// Every item, each followed by its children.
    @objc var items: [Any] { model.items.map(\.object) }

    /// The root items.
    @objc var rootItems: [Any] { model.rootItems.map(\.object) }

    /// The items that show.
    @objc var visibleItems: [Any] { model.visibleItems.map(\.object) }

    /// The expanded items.
    @objc func expandedItems() -> [Any] { model.expandedItems.map(\.object) }

    /// A line for each item, indented two spaces a level, with a mark for expanded parents.
    @objc func visualDescription() -> String {
        model.items.map { item in
            let indent = String(repeating: "  ", count: model.level(of: item))
            let mark = model.isExpanded(item) ? "+ " : "- "
            return indent + mark + String(describing: item.object)
        }.joined(separator: "\n")
    }
}

extension NSDiffableDataSourceSectionSnapshotReference {
    @nonobjc func change(_ body: (inout SectionSnapshotModel<IdentifierKey>) throws(SnapshotError) -> Void) {
        var copy = model
        do {
            try body(&copy)
            model = copy
        } catch {
            raiseSnapshotError(error, "NSDiffableDataSourceSectionSnapshot")
        }
    }
}

@objc @implementation
extension UITableViewDiffableDataSourceReference {
    @nonobjc final let diffable = DiffableRecord()
    @nonobjc final var cellProvider: UITableViewDiffableDataSourceReferenceCellProvider

    /// Makes a data source of no table view, which stays empty.
    /// QUIRK: it keeps nothing of a snapshot applied to it; observed on Mac Catalyst 27.0, pinned by
    /// runMadeConfigurationTests.
    @objc override init() {
        cellProvider = { _, _, _ in nil }
        super.init()
        diffable.keepsNothing = true
        diffable.rowAnimation = UITableView.RowAnimation.fade.rawValue
    }

    /// Makes an empty data source and makes it the table view's data source.
    @objc(initWithTableView:cellProvider:)
    init(tableView: UITableView, cellProvider: @escaping UITableViewDiffableDataSourceReferenceCellProvider) {
        self.cellProvider = cellProvider
        super.init()
        diffable.view = tableView
        tableView.dataSource = self
    }

    /// A copy of the snapshot shown.
    @objc func snapshot() -> NSDiffableDataSourceSnapshotReference { diffable.snapshotReference() }

    /// Shows a copy of a snapshot, updating the table view by the differences.
    @objc(applySnapshot:animatingDifferences:)
    func applySnapshot(_ snapshot: NSDiffableDataSourceSnapshotReference, animatingDifferences: Bool) {
        applySnapshot(snapshot, animatingDifferences: animatingDifferences, completion: nil)
    }

    /// Shows a copy of a snapshot, then calls the completion on the main queue's next turn.
    @objc(applySnapshot:animatingDifferences:completion:)
    func applySnapshot(_ snapshot: NSDiffableDataSourceSnapshotReference, animatingDifferences: Bool, completion: (() -> Void)?) {
        let new = snapshot.model
        // QUIRK: applying a snapshot without animation to a table in no window asks for every visible cell again, as
        // reloading does, and forgets the selection; in a window, or with animation, only new and reloaded items are asked
        // for. Observed on Mac Catalyst 27.0 by logging the cell provider's calls, pinned by runTableDiffableTests and
        // runDiffableSelectionTests.
        if let table = diffable.view as? UITableView, animatingDifferences || table.window != nil, table.table.layout != nil {
            let update = new.update(from: diffable.model)
            table.update { pending in
                diffable.model = new.clearingMarks
                pending = update
            }
            table.reconfigureRows(at: new.reconfiguredItems.compactMap(diffable.indexPath(of:)))
        } else {
            diffable.model = new.clearingMarks
            (diffable.view as? UITableView)?.reloadData()
        }
        diffable.finish(completion)
    }

    /// Shows a copy of a snapshot by reloading the table view.
    @objc(applySnapshotUsingReloadData:) func applySnapshot(usingReloadData snapshot: NSDiffableDataSourceSnapshotReference) {
        applySnapshot(usingReloadData: snapshot, completion: nil)
    }

    /// Shows a copy of a snapshot by reloading the table view, then calls the completion.
    @objc(applySnapshotUsingReloadData:completion:)
    func applySnapshot(usingReloadData snapshot: NSDiffableDataSourceSnapshotReference, completion: (() -> Void)?) {
        diffable.model = snapshot.model.clearingMarks
        (diffable.view as? UITableView)?.reloadData()
        diffable.finish(completion)
    }

    /// The section at an index, or nil.
    @objc(sectionIdentifierForIndex:) func sectionIdentifier(for index: Int) -> Any? { diffable.section(at: index) }

    /// The index of a section, or NSNotFound.
    @objc(indexForSectionIdentifier:) func index(forSectionIdentifier identifier: Any) -> Int {
        diffable.model.sections.firstIndex(of: identifierKey(identifier)) ?? NSNotFound
    }

    /// The item at an index path, or nil.
    @objc(itemIdentifierForIndexPath:) func itemIdentifier(for indexPath: IndexPath) -> Any? { diffable.item(at: indexPath) }

    /// The index path of an item, or nil.
    @objc(indexPathForItemIdentifier:) func indexPath(forItemIdentifier identifier: Any) -> IndexPath? {
        diffable.indexPath(of: identifierKey(identifier))
    }

    /// The animation updates use; kept.
    @objc var defaultRowAnimation: UITableView.RowAnimation {
        get { UITableView.RowAnimation(rawValue: diffable.rowAnimation) ?? .automatic }
        set { diffable.rowAnimation = newValue.rawValue }
    }

    /// The snapshot's number of sections.
    @objc(numberOfSectionsInTableView:) func numberOfSections(in tableView: UITableView) -> Int { diffable.model.numberOfSections }

    /// The number of items in the snapshot's section.
    @objc(tableView:numberOfRowsInSection:) func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        diffable.count(inSection: section)
    }

    /// The cell the cell provider makes for the item; raises when it makes none.
    @objc(tableView:cellForRowAtIndexPath:) func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let item = diffable.item(at: indexPath), let cell = cellProvider(tableView, indexPath, item) else {
            NSException(name: .internalInconsistencyException,
                        reason: "UITableViewDiffableDataSource's cell provider gave no cell for \(indexPath)", userInfo: nil).raise()
            return UITableViewCell(style: .default, reuseIdentifier: nil)
        }
        return cell
    }
}

@objc @implementation
extension UICollectionViewDiffableDataSourceReference {
    @nonobjc final let diffable = DiffableRecord()
    @nonobjc final var cellProvider: UICollectionViewDiffableDataSourceReferenceCellProvider

    /// Makes a data source of no collection view, which stays empty.
    /// QUIRK: it keeps nothing of a snapshot applied to it; observed on Mac Catalyst 27.0, pinned by
    /// runMadeConfigurationTests.
    @objc override init() {
        cellProvider = { _, _, _ in nil }
        super.init()
        diffable.keepsNothing = true
    }

    /// Makes an empty data source and makes it the collection view's data source.
    @objc(initWithCollectionView:cellProvider:)
    init(collectionView: UICollectionView, cellProvider: @escaping UICollectionViewDiffableDataSourceReferenceCellProvider) {
        self.cellProvider = cellProvider
        super.init()
        diffable.view = collectionView
        collectionView.dataSource = self
        collectionView.collection.outline = self
    }

    /// The block that makes supplementary views, such as headers.
    @objc var supplementaryViewProvider: UICollectionViewDiffableDataSourceReferenceSupplementaryViewProvider?

    /// A copy of the snapshot shown.
    @objc func snapshot() -> NSDiffableDataSourceSnapshotReference { diffable.snapshotReference() }

    /// Shows a copy of a snapshot, updating the collection view by the differences.
    @objc(applySnapshot:animatingDifferences:)
    func applySnapshot(_ snapshot: NSDiffableDataSourceSnapshotReference, animatingDifferences: Bool) {
        applySnapshot(snapshot, animatingDifferences: animatingDifferences, completion: nil)
    }

    /// Shows a copy of a snapshot, then calls the completion on the main queue's next turn.
    @objc(applySnapshot:animatingDifferences:completion:)
    func applySnapshot(_ snapshot: NSDiffableDataSourceSnapshotReference, animatingDifferences: Bool, completion: (() -> Void)?) {
        let new = snapshot.model
        if let collection = diffable.view as? UICollectionView, collection.collection.counts != nil {
            let update = new.update(from: diffable.model)
            let selected = (collection.indexPathsForSelectedItems ?? []).compactMap { diffable.model.item(section: $0[0], item: $0[1]) }
            collection.update { pending in
                diffable.model = new.clearingMarks
                pending = update
            }
            // QUIRK: an item loaded again stays selected, which it does not where the program reloads it; and the new cells of a
            // collection view in a window are asked for at once. Observed on Mac Catalyst 27.0, pinned by
            // runDiffableSelectionTests.
            for path in selected.compactMap(diffable.indexPath(of:)) where collection.indexPathsForSelectedItems?.contains(path) != true {
                collection.selectItem(at: path, animated: false, scrollPosition: [])
            }
            if collection.window != nil { collection.layoutIfNeeded() }
            collection.reconfigureItems(at: new.reconfiguredItems.compactMap(diffable.indexPath(of:)))
        } else {
            diffable.model = new.clearingMarks
            (diffable.view as? UICollectionView)?.reloadData()
        }
        diffable.finish(completion)
    }

    /// Shows a copy of a snapshot by reloading the collection view.
    @objc(applySnapshotUsingReloadData:) func applySnapshot(usingReloadData snapshot: NSDiffableDataSourceSnapshotReference) {
        applySnapshot(usingReloadData: snapshot, completion: nil)
    }

    /// Shows a copy of a snapshot by reloading the collection view, then calls the completion.
    @objc(applySnapshotUsingReloadData:completion:)
    func applySnapshot(usingReloadData snapshot: NSDiffableDataSourceSnapshotReference, completion: (() -> Void)?) {
        diffable.model = snapshot.model.clearingMarks
        (diffable.view as? UICollectionView)?.reloadData()
        diffable.finish(completion)
    }

    /// The section at an index, or nil.
    @objc(sectionIdentifierForIndex:) func sectionIdentifier(for index: Int) -> Any? { diffable.section(at: index) }

    /// The index of a section, or NSNotFound.
    @objc(indexForSectionIdentifier:) func index(forSectionIdentifier identifier: Any) -> Int {
        diffable.model.sections.firstIndex(of: identifierKey(identifier)) ?? NSNotFound
    }

    /// The item at an index path, or nil.
    @objc(itemIdentifierForIndexPath:) func itemIdentifier(for indexPath: IndexPath) -> Any? { diffable.item(at: indexPath) }

    /// The index path of an item, or nil.
    @objc(indexPathForItemIdentifier:) func indexPath(forItemIdentifier identifier: Any) -> IndexPath? {
        diffable.indexPath(of: identifierKey(identifier))
    }

    /// The snapshot's number of sections.
    @objc(numberOfSectionsInCollectionView:) func numberOfSections(in collectionView: UICollectionView) -> Int {
        diffable.model.numberOfSections
    }

    /// The number of items in the snapshot's section.
    @objc(collectionView:numberOfItemsInSection:)
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        diffable.count(inSection: section)
    }

    /// The cell the cell provider makes for the item; raises when it makes none.
    @objc(collectionView:cellForItemAtIndexPath:)
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let item = diffable.item(at: indexPath), let cell = cellProvider(collectionView, indexPath, item) else {
            NSException(name: .internalInconsistencyException,
                        reason: "UICollectionViewDiffableDataSource's cell provider gave no cell for \(indexPath)", userInfo: nil).raise()
            return UICollectionViewCell(frame: .zero)
        }
        return cell
    }

    /// Whether the reordering handlers allow the item to move; NO without them.
    @objc(collectionView:canMoveItemAtIndexPath:) func collectionView(_ collectionView: UICollectionView, canMoveItemAt indexPath: IndexPath) -> Bool {
        allowsMove(at: indexPath)
    }

    /// Moves an item in the snapshot shown, telling the reordering handlers before and after.
    @objc(collectionView:moveItemAtIndexPath:toIndexPath:)
    func collectionView(_ collectionView: UICollectionView, moveItemAt sourceIndexPath: IndexPath, to destinationIndexPath: IndexPath) {
        moveItem(from: sourceIndexPath, to: destinationIndexPath)
    }

    /// The view the supplementary view provider makes; raises when there is no provider or it makes none.
    @objc(collectionView:viewForSupplementaryElementOfKind:atIndexPath:)
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String,
                        at indexPath: IndexPath) -> UICollectionReusableView {
        guard let view = supplementaryViewProvider?(collectionView, kind, indexPath) else {
            NSException(name: .internalInconsistencyException,
                        reason: "UICollectionViewDiffableDataSource gave no \(kind) view for \(indexPath)", userInfo: nil).raise()
            return UICollectionReusableView(frame: .zero)
        }
        return view
    }
}

/// What a diffable data source keeps: the view it serves and the snapshot it shows.
final class DiffableRecord {
    weak var view: UIScrollView?
    var model = SnapshotModel<IdentifierKey, IdentifierKey>() {
        didSet { if keepsNothing { model = SnapshotModel() } }
    }
    /// Whether the data source has no view and stays empty.
    var keepsNothing = false
    var rowAnimation = UITableView.RowAnimation.automatic.rawValue
    var sectionSnapshots: [IdentifierKey: SectionSnapshotModel<IdentifierKey>] = [:]
    var reorderingHandlers: __UICollectionViewDiffableDataSourceReorderingHandlers?
    var sectionSnapshotHandlers: __UICollectionViewDiffableDataSourceSectionSnapshotHandlers?

    func snapshotReference() -> NSDiffableDataSourceSnapshotReference {
        let made = NSDiffableDataSourceSnapshotReference()
        made.model = model
        return made
    }

    func count(inSection section: Int) -> Int {
        guard model.sections.indices.contains(section) else { return 0 }
        return model.items(in: model.sections[section])?.count ?? 0
    }

    func section(at index: Int) -> Any? {
        model.sections.indices.contains(index) ? model.sections[index].object : nil
    }

    func item(at indexPath: IndexPath) -> Any? {
        guard indexPath.count == 2 else { return nil }
        return model.item(section: indexPath[0], item: indexPath[1])?.object
    }

    func indexPath(of item: IdentifierKey) -> IndexPath? {
        model.location(of: item).map { IndexPath(indexes: [$0.section, $0.item]) }
    }

    /// Calls a completion on the main queue's next turn.
    func finish(_ completion: (() -> Void)?) {
        guard let completion else { return }
        DispatchQueue.main.async(execute: completion)
    }
}
