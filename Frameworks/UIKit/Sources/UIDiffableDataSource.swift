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

@objc @implementation
extension NSDiffableDataSourceSnapshotReference {
    @nonobjc final var model = SnapshotModel<IdentifierKey, IdentifierKey>()

    /// An empty snapshot.
    @objc override init() {
        super.init()
    }

    /// A copy with the same sections, items and marks.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = NSDiffableDataSourceSnapshotReference()
        copy.model = model
        return copy
    }

    /// How many items there are in all sections.
    @objc var numberOfItems: Int { model.numberOfItems }

    /// How many sections there are.
    @objc var numberOfSections: Int { model.numberOfSections }

    /// The sections, in order.
    @objc var sectionIdentifiers: [Any] { model.sections.map(\.object) }

    /// Every item, section after section.
    @objc var itemIdentifiers: [Any] { model.items.map(\.object) }

    /// The sections marked to be shown again.
    @objc var reloadedSectionIdentifiers: [Any] { model.reloadedSections.map(\.object) }

    /// The items marked to be shown again.
    @objc var reloadedItemIdentifiers: [Any] { model.reloadedItems.map(\.object) }

    /// The items marked to have their cells configured again.
    @objc var reconfiguredItemIdentifiers: [Any] { model.reconfiguredItems.map(\.object) }

    /// How many items a section has; raises for a section the snapshot lacks.
    @objc(numberOfItemsInSection:) func numberOfItems(inSection sectionIdentifier: Any) -> Int {
        itemIdentifiersInSection(withIdentifier: sectionIdentifier).count
    }

    /// The items of a section, in order; raises for a section the snapshot lacks.
    @objc(itemIdentifiersInSectionWithIdentifier:) func itemIdentifiersInSection(withIdentifier sectionIdentifier: Any) -> [Any] {
        guard let items = model.items(in: identifierKey(sectionIdentifier)) else {
            raiseSnapshotError(.missingSection, "NSDiffableDataSourceSnapshot")
            return []
        }
        return items.map(\.object)
    }

    /// The section holding an item, or nil.
    @objc(sectionIdentifierForSectionContainingItemIdentifier:)
    func sectionIdentifier(forSectionContainingItemIdentifier itemIdentifier: Any) -> Any? {
        model.section(containing: identifierKey(itemIdentifier))?.object
    }

    /// Where an item is among all items, or NSNotFound.
    @objc(indexOfItemIdentifier:) func index(ofItemIdentifier itemIdentifier: Any) -> Int {
        model.items.firstIndex(of: identifierKey(itemIdentifier)) ?? NSNotFound
    }

    /// Where a section is, or NSNotFound.
    @objc(indexOfSectionIdentifier:) func index(ofSectionIdentifier sectionIdentifier: Any) -> Int {
        model.sections.firstIndex(of: identifierKey(sectionIdentifier)) ?? NSNotFound
    }

    /// Adds items at the end of the last section.
    @objc(appendItemsWithIdentifiers:) func appendItems(withIdentifiers identifiers: [Any]) {
        change { model throws(SnapshotError) in try model.appendItems(identifiers.map(identifierKey)) }
    }

    /// Adds items at the end of a section.
    @objc(appendItemsWithIdentifiers:intoSectionWithIdentifier:)
    func appendItems(withIdentifiers identifiers: [Any], intoSectionWithIdentifier sectionIdentifier: Any) {
        change { model throws(SnapshotError) in try model.appendItems(identifiers.map(identifierKey), to: identifierKey(sectionIdentifier)) }
    }

    /// Puts items just before an item.
    @objc(insertItemsWithIdentifiers:beforeItemWithIdentifier:)
    func insertItems(withIdentifiers identifiers: [Any], beforeItemWithIdentifier itemIdentifier: Any) {
        change { model throws(SnapshotError) in
            try model.insertItems(identifiers.map(identifierKey), next: identifierKey(itemIdentifier), after: false)
        }
    }

    /// Puts items just after an item.
    @objc(insertItemsWithIdentifiers:afterItemWithIdentifier:)
    func insertItems(withIdentifiers identifiers: [Any], afterItemWithIdentifier itemIdentifier: Any) {
        change { model throws(SnapshotError) in
            try model.insertItems(identifiers.map(identifierKey), next: identifierKey(itemIdentifier), after: true)
        }
    }

    /// Takes items out; ones the snapshot lacks are passed over.
    @objc(deleteItemsWithIdentifiers:) func deleteItems(withIdentifiers identifiers: [Any]) {
        model.deleteItems(identifiers.map(identifierKey))
    }

    /// Takes every section and item out.
    @objc func deleteAllItems() {
        model.deleteAllItems()
    }

    /// Moves an item just before another.
    @objc(moveItemWithIdentifier:beforeItemWithIdentifier:)
    func moveItem(withIdentifier fromIdentifier: Any, beforeItemWithIdentifier toIdentifier: Any) {
        change { model throws(SnapshotError) in try model.moveItem(identifierKey(fromIdentifier), next: identifierKey(toIdentifier), after: false) }
    }

    /// Moves an item just after another.
    @objc(moveItemWithIdentifier:afterItemWithIdentifier:)
    func moveItem(withIdentifier fromIdentifier: Any, afterItemWithIdentifier toIdentifier: Any) {
        change { model throws(SnapshotError) in try model.moveItem(identifierKey(fromIdentifier), next: identifierKey(toIdentifier), after: true) }
    }

    /// Marks items to be shown again when the snapshot is applied.
    @objc(reloadItemsWithIdentifiers:) func reloadItems(withIdentifiers identifiers: [Any]) {
        change { model throws(SnapshotError) in try model.reloadItems(identifiers.map(identifierKey)) }
    }

    /// Marks items to have their cells configured again when the snapshot is applied.
    @objc(reconfigureItemsWithIdentifiers:) func reconfigureItems(withIdentifiers identifiers: [Any]) {
        change { model throws(SnapshotError) in try model.reconfigureItems(identifiers.map(identifierKey)) }
    }

    /// Adds sections at the end.
    @objc(appendSectionsWithIdentifiers:) func appendSections(withIdentifiers sectionIdentifiers: [Any]) {
        change { model throws(SnapshotError) in try model.appendSections(sectionIdentifiers.map(identifierKey)) }
    }

    /// Puts sections just before a section.
    @objc(insertSectionsWithIdentifiers:beforeSectionWithIdentifier:)
    func insertSections(withIdentifiers sectionIdentifiers: [Any], beforeSectionWithIdentifier toSectionIdentifier: Any) {
        change { model throws(SnapshotError) in
            try model.insertSections(sectionIdentifiers.map(identifierKey), next: identifierKey(toSectionIdentifier), after: false)
        }
    }

    /// Puts sections just after a section.
    @objc(insertSectionsWithIdentifiers:afterSectionWithIdentifier:)
    func insertSections(withIdentifiers sectionIdentifiers: [Any], afterSectionWithIdentifier toSectionIdentifier: Any) {
        change { model throws(SnapshotError) in
            try model.insertSections(sectionIdentifiers.map(identifierKey), next: identifierKey(toSectionIdentifier), after: true)
        }
    }

    /// Takes sections out, with their items.
    @objc(deleteSectionsWithIdentifiers:) func deleteSections(withIdentifiers sectionIdentifiers: [Any]) {
        model.deleteSections(sectionIdentifiers.map(identifierKey))
    }

    /// Moves a section just before another.
    @objc(moveSectionWithIdentifier:beforeSectionWithIdentifier:)
    func moveSection(withIdentifier fromSectionIdentifier: Any, beforeSectionWithIdentifier toSectionIdentifier: Any) {
        change { model throws(SnapshotError) in
            try model.moveSection(identifierKey(fromSectionIdentifier), next: identifierKey(toSectionIdentifier), after: false)
        }
    }

    /// Moves a section just after another.
    @objc(moveSectionWithIdentifier:afterSectionWithIdentifier:)
    func moveSection(withIdentifier fromSectionIdentifier: Any, afterSectionWithIdentifier toSectionIdentifier: Any) {
        change { model throws(SnapshotError) in
            try model.moveSection(identifierKey(fromSectionIdentifier), next: identifierKey(toSectionIdentifier), after: true)
        }
    }

    /// Marks sections to be shown again when the snapshot is applied.
    @objc(reloadSectionsWithIdentifiers:) func reloadSections(withIdentifiers sectionIdentifiers: [Any]) {
        change { model throws(SnapshotError) in try model.reloadSections(sectionIdentifiers.map(identifierKey)) }
    }
}

extension NSDiffableDataSourceSnapshotReference {
    /// Makes a change to a copy of the model, keeping it only when the change succeeds; raises otherwise.
    @nonobjc func change(_ body: (inout SnapshotModel<IdentifierKey, IdentifierKey>) throws(SnapshotError) -> Void) {
        var copy = model
        do {
            try body(&copy)
            model = copy
        } catch {
            raiseSnapshotError(error, "NSDiffableDataSourceSnapshot")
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
        // QUIRK: applying a snapshot to a table without animation asks for every visible cell again, as
        // reloading does; with animation only new and reloaded items are asked for. Observed on Mac Catalyst
        // 27.0 by logging the cell provider's calls, pinned by runTableDiffableTests.
        if animatingDifferences, let table = diffable.view as? UITableView, table.table.layout != nil {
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

    /// Makes an empty data source and makes it the collection view's data source.
    @objc(initWithCollectionView:cellProvider:)
    init(collectionView: UICollectionView, cellProvider: @escaping UICollectionViewDiffableDataSourceReferenceCellProvider) {
        self.cellProvider = cellProvider
        super.init()
        diffable.view = collectionView
        collectionView.dataSource = self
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
            collection.update { pending in
                diffable.model = new.clearingMarks
                pending = update
            }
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
    var model = SnapshotModel<IdentifierKey, IdentifierKey>()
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
