// The Swift face of diffable data sources: snapshot values and generic data sources over the
// Objective-C `…Reference` classes, which keep identifiers as objects.
import Foundation

/// The sections of a list and the items of each, by identifier, in order: the value a diffable data
/// source shows. Copies share storage until one of them changes.
@available(iOS 13.0, tvOS 13.0, *)
@available(watchOS, unavailable)
@preconcurrency public struct NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>: @unchecked Sendable
where SectionIdentifierType: Hashable, SectionIdentifierType: Sendable, ItemIdentifierType: Hashable, ItemIdentifierType: Sendable {
    fileprivate var reference: NSDiffableDataSourceSnapshotReference

    fileprivate init(reference: NSDiffableDataSourceSnapshotReference) { self.reference = reference }

    /// The snapshot to change: a copy of its own when the storage is shared.
    private mutating func unique() -> NSDiffableDataSourceSnapshotReference {
        if !isKnownUniquelyReferenced(&reference) {
            reference = reference.copy() as! NSDiffableDataSourceSnapshotReference
        }
        return reference
    }

    private static func object(_ identifier: some Hashable) -> AnyObject { identifier as AnyObject }
    private static func objects<T: Hashable>(_ identifiers: [T]) -> [Any] { identifiers.map { $0 as AnyObject } }
    private static func found(_ index: Int) -> Int? { index == NSNotFound ? nil : index }

    /// An empty snapshot.
    public init() { reference = NSDiffableDataSourceSnapshotReference() }

    /// How many items there are in all sections.
    public var numberOfItems: Int { reference.numberOfItems }

    /// How many sections there are.
    public var numberOfSections: Int { reference.numberOfSections }

    /// The sections, in order.
    public var sectionIdentifiers: [SectionIdentifierType] { reference.sectionIdentifiers.map { $0 as! SectionIdentifierType } }

    /// Every item, section after section.
    public var itemIdentifiers: [ItemIdentifierType] { reference.itemIdentifiers.map { $0 as! ItemIdentifierType } }

    /// The sections marked to be shown again.
    @available(iOS 15.0, tvOS 15.0, *)
    @available(watchOS, unavailable)
    public var reloadedSectionIdentifiers: [SectionIdentifierType] {
        reference.reloadedSectionIdentifiers.map { $0 as! SectionIdentifierType }
    }

    /// The items marked to be shown again.
    @available(iOS 15.0, tvOS 15.0, *)
    @available(watchOS, unavailable)
    public var reloadedItemIdentifiers: [ItemIdentifierType] { reference.reloadedItemIdentifiers.map { $0 as! ItemIdentifierType } }

    /// The items marked to have their cells configured again.
    @available(iOS 15.0, tvOS 15.0, *)
    @available(watchOS, unavailable)
    public var reconfiguredItemIdentifiers: [ItemIdentifierType] {
        reference.reconfiguredItemIdentifiers.map { $0 as! ItemIdentifierType }
    }

    /// How many items a section has.
    public func numberOfItems(inSection identifier: SectionIdentifierType) -> Int { reference.numberOfItems(inSection: Self.object(identifier)) }

    /// The items of a section, in order.
    public func itemIdentifiers(inSection identifier: SectionIdentifierType) -> [ItemIdentifierType] {
        reference.itemIdentifiersInSection(withIdentifier: Self.object(identifier)).map { $0 as! ItemIdentifierType }
    }

    /// The section holding an item, or nil.
    public func sectionIdentifier(containingItem identifier: ItemIdentifierType) -> SectionIdentifierType? {
        reference.sectionIdentifier(forSectionContainingItemIdentifier: Self.object(identifier)).map { $0 as! SectionIdentifierType }
    }

    /// Where an item is among all items, or nil.
    public func indexOfItem(_ identifier: ItemIdentifierType) -> Int? { Self.found(reference.index(ofItemIdentifier: Self.object(identifier))) }

    /// Where a section is, or nil.
    public func indexOfSection(_ identifier: SectionIdentifierType) -> Int? {
        Self.found(reference.index(ofSectionIdentifier: Self.object(identifier)))
    }

    /// Adds items at the end of a section, or of the last section when none is named.
    public mutating func appendItems(_ identifiers: [ItemIdentifierType], toSection sectionIdentifier: SectionIdentifierType? = nil) {
        if let sectionIdentifier {
            unique().appendItems(withIdentifiers: Self.objects(identifiers), intoSectionWithIdentifier: Self.object(sectionIdentifier))
        } else {
            unique().appendItems(withIdentifiers: Self.objects(identifiers))
        }
    }

    /// Puts items just before an item.
    public mutating func insertItems(_ identifiers: [ItemIdentifierType], beforeItem beforeIdentifier: ItemIdentifierType) {
        unique().insertItems(withIdentifiers: Self.objects(identifiers), beforeItemWithIdentifier: Self.object(beforeIdentifier))
    }

    /// Puts items just after an item.
    public mutating func insertItems(_ identifiers: [ItemIdentifierType], afterItem afterIdentifier: ItemIdentifierType) {
        unique().insertItems(withIdentifiers: Self.objects(identifiers), afterItemWithIdentifier: Self.object(afterIdentifier))
    }

    /// Takes items out; ones the snapshot lacks are passed over.
    public mutating func deleteItems(_ identifiers: [ItemIdentifierType]) { unique().deleteItems(withIdentifiers: Self.objects(identifiers)) }

    /// Takes every section and item out.
    public mutating func deleteAllItems() { unique().deleteAllItems() }

    /// Moves an item just before another.
    public mutating func moveItem(_ identifier: ItemIdentifierType, beforeItem toIdentifier: ItemIdentifierType) {
        unique().moveItem(withIdentifier: Self.object(identifier), beforeItemWithIdentifier: Self.object(toIdentifier))
    }

    /// Moves an item just after another.
    public mutating func moveItem(_ identifier: ItemIdentifierType, afterItem toIdentifier: ItemIdentifierType) {
        unique().moveItem(withIdentifier: Self.object(identifier), afterItemWithIdentifier: Self.object(toIdentifier))
    }

    /// Marks items to be shown again when the snapshot is applied.
    public mutating func reloadItems(_ identifiers: [ItemIdentifierType]) { unique().reloadItems(withIdentifiers: Self.objects(identifiers)) }

    /// Marks items to have their cells configured again when the snapshot is applied.
    @available(iOS 15.0, tvOS 15.0, *)
    @available(watchOS, unavailable)
    public mutating func reconfigureItems(_ identifiers: [ItemIdentifierType]) {
        unique().reconfigureItems(withIdentifiers: Self.objects(identifiers))
    }

    /// Adds sections at the end.
    public mutating func appendSections(_ identifiers: [SectionIdentifierType]) {
        unique().appendSections(withIdentifiers: Self.objects(identifiers))
    }

    /// Puts sections just before a section.
    public mutating func insertSections(_ identifiers: [SectionIdentifierType], beforeSection toIdentifier: SectionIdentifierType) {
        unique().insertSections(withIdentifiers: Self.objects(identifiers), beforeSectionWithIdentifier: Self.object(toIdentifier))
    }

    /// Puts sections just after a section.
    public mutating func insertSections(_ identifiers: [SectionIdentifierType], afterSection toIdentifier: SectionIdentifierType) {
        unique().insertSections(withIdentifiers: Self.objects(identifiers), afterSectionWithIdentifier: Self.object(toIdentifier))
    }

    /// Takes sections out, with their items.
    public mutating func deleteSections(_ identifiers: [SectionIdentifierType]) {
        unique().deleteSections(withIdentifiers: Self.objects(identifiers))
    }

    /// Moves a section just before another.
    public mutating func moveSection(_ identifier: SectionIdentifierType, beforeSection toIdentifier: SectionIdentifierType) {
        unique().moveSection(withIdentifier: Self.object(identifier), beforeSectionWithIdentifier: Self.object(toIdentifier))
    }

    /// Moves a section just after another.
    public mutating func moveSection(_ identifier: SectionIdentifierType, afterSection toIdentifier: SectionIdentifierType) {
        unique().moveSection(withIdentifier: Self.object(identifier), afterSectionWithIdentifier: Self.object(toIdentifier))
    }

    /// Marks sections to be shown again when the snapshot is applied.
    public mutating func reloadSections(_ identifiers: [SectionIdentifierType]) {
        unique().reloadSections(withIdentifiers: Self.objects(identifiers))
    }
}

extension NSDiffableDataSourceSnapshot: _ObjectiveCBridgeable {
    /// A copy of the snapshot as the Objective-C class.
    @_semantics("convertToObjectiveC") public func _bridgeToObjectiveC() -> NSDiffableDataSourceSnapshotReference {
        reference.copy() as! NSDiffableDataSourceSnapshotReference
    }

    /// The snapshot of a copy of the Objective-C one.
    public static func _forceBridgeFromObjectiveC(_ input: NSDiffableDataSourceSnapshotReference,
                                                  result: inout NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>?) {
        result = _unconditionallyBridgeFromObjectiveC(input)
    }

    /// The snapshot of a copy of the Objective-C one; always succeeds.
    public static func _conditionallyBridgeFromObjectiveC(_ input: NSDiffableDataSourceSnapshotReference,
                                                          result: inout NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>?) -> Bool {
        result = _unconditionallyBridgeFromObjectiveC(input)
        return true
    }

    /// The snapshot of a copy of the Objective-C one; an empty snapshot for nil.
    @_effects(readonly) public static func _unconditionallyBridgeFromObjectiveC(
        _ snapshot: NSDiffableDataSourceSnapshotReference?
    ) -> NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType> {
        guard let snapshot else { return Self() }
        return Self(reference: snapshot.copy() as! NSDiffableDataSourceSnapshotReference)
    }

    public typealias _ObjectiveCType = NSDiffableDataSourceSnapshotReference
}

/// The items of one section as a tree of identifiers, with the expanded state of each parent.
/// Copies share storage until one of them changes.
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
@preconcurrency public struct NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>: @unchecked Sendable
where ItemIdentifierType: Hashable, ItemIdentifierType: Sendable {
    fileprivate var reference: NSDiffableDataSourceSectionSnapshotReference

    fileprivate init(reference: NSDiffableDataSourceSectionSnapshotReference) { self.reference = reference }

    private mutating func unique() -> NSDiffableDataSourceSectionSnapshotReference {
        if !isKnownUniquelyReferenced(&reference) {
            reference = reference.copy() as! NSDiffableDataSourceSectionSnapshotReference
        }
        return reference
    }

    private static func objects(_ items: [ItemIdentifierType]) -> [Any] { items.map { $0 as AnyObject } }

    /// An empty snapshot.
    public init() { reference = NSDiffableDataSourceSectionSnapshotReference() }

    /// A copy of another snapshot.
    public init(_ snapshot: NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>) { reference = snapshot.reference }

    /// Adds items at the end of a parent's children, or of the roots.
    public mutating func append(_ items: [ItemIdentifierType], to parent: ItemIdentifierType? = nil) {
        unique().appendItems(Self.objects(items), intoParentItem: parent.map { $0 as AnyObject })
    }

    /// Puts items just before an item.
    public mutating func insert(_ items: [ItemIdentifierType], before item: ItemIdentifierType) {
        unique().insertItems(Self.objects(items), beforeItem: item as AnyObject)
    }

    /// Puts items just after an item.
    public mutating func insert(_ items: [ItemIdentifierType], after item: ItemIdentifierType) {
        unique().insertItems(Self.objects(items), afterItem: item as AnyObject)
    }

    /// Takes items out with their children.
    public mutating func delete(_ items: [ItemIdentifierType]) { unique().deleteItems(Self.objects(items)) }

    /// Takes every item out.
    public mutating func deleteAll() { unique().deleteAllItems() }

    /// Expands items.
    public mutating func expand(_ items: [ItemIdentifierType]) { unique().expandItems(Self.objects(items)) }

    /// Collapses items.
    public mutating func collapse(_ items: [ItemIdentifierType]) { unique().collapseItems(Self.objects(items)) }

    /// Replaces a parent's children with another snapshot's items.
    public mutating func replace(childrenOf parent: ItemIdentifierType, using snapshot: NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>) {
        unique().replaceChildren(ofParentItem: parent as AnyObject, with: snapshot.reference)
    }

    /// Puts another snapshot's items just before an item.
    public mutating func insert(_ snapshot: NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>, before item: ItemIdentifierType) {
        unique().insert(snapshot.reference, beforeItem: item as AnyObject)
    }

    /// Puts another snapshot's items just after an item.
    public mutating func insert(_ snapshot: NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>, after item: ItemIdentifierType) {
        _ = unique().insertAnswering(snapshot.reference, afterItem: item as AnyObject)
    }

    /// Whether an item is expanded.
    public func isExpanded(_ item: ItemIdentifierType) -> Bool { reference.isExpanded(item as AnyObject) }

    /// Whether an item shows.
    public func isVisible(_ item: ItemIdentifierType) -> Bool { reference.isVisible(item as AnyObject) }

    /// Whether the snapshot has an item.
    public func contains(_ item: ItemIdentifierType) -> Bool { reference.containsItem(item as AnyObject) }

    /// How deep an item is; 0 for a root.
    public func level(of item: ItemIdentifierType) -> Int { reference.level(ofItem: item as AnyObject) }

    /// Where an item is among all items, or nil.
    public func index(of item: ItemIdentifierType) -> Int? {
        let index = reference.index(ofItem: item as AnyObject)
        return index == NSNotFound ? nil : index
    }

    /// An item's parent, or nil for a root.
    public func parent(of child: ItemIdentifierType) -> ItemIdentifierType? {
        reference.parent(ofChildItem: child as AnyObject).map { $0 as! ItemIdentifierType }
    }

    /// A snapshot of a parent's children, under the parent when asked.
    public func snapshot(of parent: ItemIdentifierType, includingParent: Bool = false) -> NSDiffableDataSourceSectionSnapshot<ItemIdentifierType> {
        Self(reference: reference.ofParentItem(parent as AnyObject, includingParentItem: includingParent))
    }

    /// Every item, each followed by its children.
    public var items: [ItemIdentifierType] { reference.items.map { $0 as! ItemIdentifierType } }

    /// The root items.
    public var rootItems: [ItemIdentifierType] { reference.rootItems.map { $0 as! ItemIdentifierType } }

    /// The items that show.
    public var visibleItems: [ItemIdentifierType] { reference.visibleItems.map { $0 as! ItemIdentifierType } }

    /// The expanded items.
    @available(iOS 18.1, tvOS 18.1, visionOS 2.1, *)
    @available(watchOS, unavailable)
    public var expandedItems: [ItemIdentifierType] { reference.expandedItems().map { $0 as! ItemIdentifierType } }

    /// A text picture of the tree.
    public func visualDescription() -> String { reference.visualDescription() }
}

extension NSDiffableDataSourceSectionSnapshot: _ObjectiveCBridgeable {
    /// A copy of the snapshot as the Objective-C class.
    @_semantics("convertToObjectiveC") public func _bridgeToObjectiveC() -> NSDiffableDataSourceSectionSnapshotReference {
        reference.copy() as! NSDiffableDataSourceSectionSnapshotReference
    }

    /// The snapshot of a copy of the Objective-C one.
    public static func _forceBridgeFromObjectiveC(_ input: NSDiffableDataSourceSectionSnapshotReference,
                                                  result: inout NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>?) {
        result = _unconditionallyBridgeFromObjectiveC(input)
    }

    /// The snapshot of a copy of the Objective-C one; always succeeds.
    public static func _conditionallyBridgeFromObjectiveC(_ input: NSDiffableDataSourceSectionSnapshotReference,
                                                          result: inout NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>?) -> Bool {
        result = _unconditionallyBridgeFromObjectiveC(input)
        return true
    }

    /// The snapshot of a copy of the Objective-C one; an empty snapshot for nil.
    @_effects(readonly) public static func _unconditionallyBridgeFromObjectiveC(
        _ snapshot: NSDiffableDataSourceSectionSnapshotReference?
    ) -> NSDiffableDataSourceSectionSnapshot<ItemIdentifierType> {
        guard let snapshot else { return Self() }
        return Self(reference: snapshot.copy() as! NSDiffableDataSourceSectionSnapshotReference)
    }

    public typealias _ObjectiveCType = NSDiffableDataSourceSectionSnapshotReference
}

/// The data source of a table view that shows a snapshot of typed identifiers.
@available(iOS 13.0, tvOS 13.0, *)
@available(watchOS, unavailable)
@preconcurrency @MainActor open class UITableViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType>: NSObject, UITableViewDataSource
where SectionIdentifierType: Hashable, SectionIdentifierType: Sendable, ItemIdentifierType: Hashable, ItemIdentifierType: Sendable {
    /// Makes the cell for an item at an index path.
    public typealias CellProvider = (_ tableView: UITableView, _ indexPath: IndexPath, _ itemIdentifier: ItemIdentifierType) -> UITableViewCell?

    private let reference: UITableViewDiffableDataSourceReference

    /// Makes an empty data source and makes it the table view's data source.
    @MainActor @preconcurrency public init(tableView: UITableView, cellProvider: @escaping CellProvider) {
        reference = UITableViewDiffableDataSourceReference(tableView: tableView) { tableView, indexPath, identifier in
            cellProvider(tableView, indexPath, identifier as! ItemIdentifierType)
        }
        super.init()
        tableView.dataSource = self
    }

    /// Shows the snapshot, updating the table view by the differences; the completion runs on the main
    /// queue's next turn.
    @MainActor @preconcurrency open func apply(_ snapshot: NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>,
                    animatingDifferences: Bool = true, completion: (() -> Void)? = nil) {
        reference.applySnapshot(snapshot.reference, animatingDifferences: animatingDifferences, completion: completion)
    }

    /// Shows the snapshot and waits for the completion.
    @available(iOS 15.0, tvOS 15.0, *)
    @available(watchOS, unavailable)
    @MainActor @preconcurrency open func apply(_ snapshot: NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>,
                    animatingDifferences: Bool = true) async {
        await withCheckedContinuation { continuation in
            apply(snapshot, animatingDifferences: animatingDifferences) { continuation.resume() }
        }
    }

    /// Shows the snapshot by reloading the table view.
    @available(iOS 15.0, tvOS 15.0, *)
    @available(watchOS, unavailable)
    @MainActor @preconcurrency open func applySnapshotUsingReloadData(_ snapshot: NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>,
                                           completion: (() -> Void)? = nil) {
        reference.applySnapshot(usingReloadData: snapshot.reference, completion: completion)
    }

    /// Shows the snapshot by reloading the table view and waits for the completion.
    @available(iOS 15.0, tvOS 15.0, *)
    @available(watchOS, unavailable)
    @MainActor @preconcurrency open func applySnapshotUsingReloadData(_ snapshot: NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>) async {
        await withCheckedContinuation { continuation in
            applySnapshotUsingReloadData(snapshot) { continuation.resume() }
        }
    }

    /// A copy of the snapshot shown.
    @MainActor @preconcurrency open func snapshot() -> NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType> {
        ._unconditionallyBridgeFromObjectiveC(reference.snapshot())
    }

    /// The section at an index, or nil.
    @available(iOS 15.0, tvOS 15.0, *)
    @available(watchOS, unavailable)
    @MainActor @preconcurrency open func sectionIdentifier(for index: Int) -> SectionIdentifierType? {
        reference.sectionIdentifier(for: index).map { $0 as! SectionIdentifierType }
    }

    /// The index of a section, or nil.
    @available(iOS 15.0, tvOS 15.0, *)
    @available(watchOS, unavailable)
    @MainActor @preconcurrency open func index(for sectionIdentifier: SectionIdentifierType) -> Int? {
        let index = reference.index(forSectionIdentifier: sectionIdentifier as AnyObject)
        return index == NSNotFound ? nil : index
    }

    /// The item at an index path, or nil.
    @MainActor @preconcurrency open func itemIdentifier(for indexPath: IndexPath) -> ItemIdentifierType? {
        reference.itemIdentifier(for: indexPath).map { $0 as! ItemIdentifierType }
    }

    /// The index path of an item, or nil.
    @MainActor @preconcurrency open func indexPath(for itemIdentifier: ItemIdentifierType) -> IndexPath? {
        reference.indexPath(forItemIdentifier: itemIdentifier as AnyObject)
    }

    /// The animation updates use; kept, as updates are not animated.
    @MainActor @preconcurrency public var defaultRowAnimation: UITableView.RowAnimation {
        get { reference.defaultRowAnimation }
        set { reference.defaultRowAnimation = newValue }
    }

    /// The snapshot's number of sections.
    @MainActor @preconcurrency @objc open func numberOfSections(in tableView: UITableView) -> Int { reference.numberOfSections(in: tableView) }

    /// The number of items in the snapshot's section.
    @MainActor @preconcurrency @objc open func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        reference.tableView(tableView, numberOfRowsInSection: section)
    }

    /// The cell the cell provider makes for the item.
    @MainActor @preconcurrency @objc open func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        reference.tableView(tableView, cellForRowAt: indexPath)
    }

    /// No section header titles.
    @MainActor @preconcurrency @objc open func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? { nil }

    /// No section footer titles.
    @MainActor @preconcurrency @objc open func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? { nil }

    /// Rows cannot be edited unless a subclass says so.
    @MainActor @preconcurrency @objc open func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool { false }

    /// Rows cannot be moved unless a subclass says so.
    @MainActor @preconcurrency @objc open func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool { false }

    /// No section index.
    @MainActor @preconcurrency @objc open func sectionIndexTitles(for tableView: UITableView) -> [String]? { nil }

    /// The section an index title goes to: the one at its index.
    @MainActor @preconcurrency @objc open func tableView(_ tableView: UITableView, sectionForSectionIndexTitle title: String, at index: Int) -> Int { index }

    /// Does nothing; subclasses commit edits here.
    @MainActor @preconcurrency @objc open func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {}

    /// Does nothing; subclasses apply moves here.
    @MainActor @preconcurrency @objc open func tableView(_ tableView: UITableView, moveRowAt sourceIndexPath: IndexPath, to destinationIndexPath: IndexPath) {}

    /// A description of the data source and its snapshot's counts.
    @MainActor @preconcurrency public func description() -> String {
        let shown = reference.snapshot()
        return "<UITableViewDiffableDataSource: \(shown.numberOfSections) sections, \(shown.numberOfItems) items>"
    }
}

/// The data source of a collection view that shows a snapshot of typed identifiers.
@available(iOS 13.0, tvOS 13.0, *)
@available(watchOS, unavailable)
@preconcurrency @MainActor open class UICollectionViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType>: NSObject, UICollectionViewDataSource
where SectionIdentifierType: Hashable, SectionIdentifierType: Sendable, ItemIdentifierType: Hashable, ItemIdentifierType: Sendable {
    /// Makes the cell for an item at an index path.
    public typealias CellProvider = (_ collectionView: UICollectionView, _ indexPath: IndexPath, _ itemIdentifier: ItemIdentifierType) -> UICollectionViewCell?
    /// Makes a supplementary view of a kind at an index path.
    public typealias SupplementaryViewProvider = (_ collectionView: UICollectionView, _ elementKind: String, _ indexPath: IndexPath) -> UICollectionReusableView?

    private let reference: UICollectionViewDiffableDataSourceReference
    private var supplementaryProvider: SupplementaryViewProvider?

    /// The block that makes supplementary views, such as headers.
    @MainActor @preconcurrency public var supplementaryViewProvider: SupplementaryViewProvider? {
        get { supplementaryProvider }
        set {
            supplementaryProvider = newValue
            reference.supplementaryViewProvider = newValue.map { provider in { provider($0, $1, $2) } }
        }
    }

    /// Makes an empty data source and makes it the collection view's data source.
    @MainActor @preconcurrency public init(collectionView: UICollectionView, cellProvider: @escaping CellProvider) {
        reference = UICollectionViewDiffableDataSourceReference(collectionView: collectionView) { collectionView, indexPath, identifier in
            cellProvider(collectionView, indexPath, identifier as! ItemIdentifierType)
        }
        super.init()
        collectionView.dataSource = self
    }

    /// Shows the snapshot, updating the collection view by the differences; the completion runs on the
    /// main queue's next turn.
    @MainActor @preconcurrency open func apply(_ snapshot: NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>,
                    animatingDifferences: Bool = true, completion: (() -> Void)? = nil) {
        reference.applySnapshot(snapshot.reference, animatingDifferences: animatingDifferences, completion: completion)
    }

    /// Shows the snapshot and waits for the completion.
    @available(iOS 15.0, tvOS 15.0, *)
    @available(watchOS, unavailable)
    @MainActor @preconcurrency open func apply(_ snapshot: NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>,
                    animatingDifferences: Bool = true) async {
        await withCheckedContinuation { continuation in
            apply(snapshot, animatingDifferences: animatingDifferences) { continuation.resume() }
        }
    }

    /// Shows the snapshot by reloading the collection view.
    @available(iOS 15.0, tvOS 15.0, *)
    @available(watchOS, unavailable)
    @MainActor @preconcurrency open func applySnapshotUsingReloadData(_ snapshot: NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>,
                                           completion: (() -> Void)? = nil) {
        reference.applySnapshot(usingReloadData: snapshot.reference, completion: completion)
    }

    /// Shows the snapshot by reloading the collection view and waits for the completion.
    @available(iOS 15.0, tvOS 15.0, *)
    @available(watchOS, unavailable)
    @MainActor @preconcurrency open func applySnapshotUsingReloadData(_ snapshot: NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType>) async {
        await withCheckedContinuation { continuation in
            applySnapshotUsingReloadData(snapshot) { continuation.resume() }
        }
    }

    /// A copy of the snapshot shown.
    @MainActor @preconcurrency open func snapshot() -> NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType> {
        ._unconditionallyBridgeFromObjectiveC(reference.snapshot())
    }

    /// The section at an index, or nil.
    @available(iOS 15.0, tvOS 15.0, *)
    @available(watchOS, unavailable)
    @MainActor @preconcurrency open func sectionIdentifier(for index: Int) -> SectionIdentifierType? {
        reference.sectionIdentifier(for: index).map { $0 as! SectionIdentifierType }
    }

    /// The index of a section, or nil.
    @available(iOS 15.0, tvOS 15.0, *)
    @available(watchOS, unavailable)
    @MainActor @preconcurrency open func index(for sectionIdentifier: SectionIdentifierType) -> Int? {
        let index = reference.index(forSectionIdentifier: sectionIdentifier as AnyObject)
        return index == NSNotFound ? nil : index
    }

    /// The item at an index path, or nil.
    @MainActor @preconcurrency open func itemIdentifier(for indexPath: IndexPath) -> ItemIdentifierType? {
        reference.itemIdentifier(for: indexPath).map { $0 as! ItemIdentifierType }
    }

    /// The index path of an item, or nil.
    @MainActor @preconcurrency open func indexPath(for itemIdentifier: ItemIdentifierType) -> IndexPath? {
        reference.indexPath(forItemIdentifier: itemIdentifier as AnyObject)
    }

    /// The snapshot's number of sections.
    @MainActor @preconcurrency @objc open func numberOfSections(in collectionView: UICollectionView) -> Int { reference.numberOfSections(in: collectionView) }

    /// The number of items in the snapshot's section.
    @MainActor @preconcurrency @objc open func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        reference.collectionView(collectionView, numberOfItemsInSection: section)
    }

    /// The cell the cell provider makes for the item.
    @MainActor @preconcurrency @objc open func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        reference.collectionView(collectionView, cellForItemAt: indexPath)
    }

    /// The view the supplementary view provider makes.
    @MainActor @preconcurrency @objc open func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String,
                                   at indexPath: IndexPath) -> UICollectionReusableView {
        reference.collectionView(collectionView, viewForSupplementaryElementOfKind: kind, at: indexPath)
    }

    /// Whether the reordering handlers allow the item to move; NO without them.
    @MainActor @preconcurrency @objc open func collectionView(_ collectionView: UICollectionView, canMoveItemAt indexPath: IndexPath) -> Bool {
        guard let item = itemIdentifier(for: indexPath) else { return false }
        return reference.reorderingHandlers.canReorderItemHandler?(item as AnyObject) ?? false
    }

    /// Moves the item in the snapshot, telling the reordering handlers before and after.
    @MainActor @preconcurrency @objc open func collectionView(_ collectionView: UICollectionView, moveItemAt sourceIndexPath: IndexPath, to destinationIndexPath: IndexPath) {
        reference.moveItem(from: sourceIndexPath, to: destinationIndexPath)
    }

    /// No index.
    @MainActor @preconcurrency @objc open func indexTitles(for collectionView: UICollectionView) -> [String]? { nil }

    /// The first item of the section at an index title's index.
    @MainActor @preconcurrency @objc open func collectionView(_ collectionView: UICollectionView, indexPathForIndexTitle title: String, at index: Int) -> IndexPath {
        IndexPath(indexes: [index, 0])
    }

    /// A description of the data source and its snapshot's counts.
    @MainActor @preconcurrency public func description() -> String {
        let shown = reference.snapshot()
        return "<UICollectionViewDiffableDataSource: \(shown.numberOfSections) sections, \(shown.numberOfItems) items>"
    }
}

@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UICollectionViewDiffableDataSource {
    /// Shows a section snapshot's visible items as a section, adding the section at the end when it is
    /// new; the completion runs on the main queue's next turn.
    @MainActor @preconcurrency public func apply(_ snapshot: NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>, to section: SectionIdentifierType,
                                                 animatingDifferences: Bool = true, completion: (() -> Void)? = nil) {
        reference.applySnapshot(snapshot.reference, toSection: section as AnyObject, animatingDifferences: animatingDifferences, completion: completion)
    }

    /// Shows a section snapshot as a section and waits for the completion.
    @available(iOS 15.0, tvOS 15.0, *)
    @available(watchOS, unavailable)
    @MainActor @preconcurrency public func apply(_ snapshot: NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>, to section: SectionIdentifierType,
                                                 animatingDifferences: Bool = true) async {
        await withCheckedContinuation { continuation in
            apply(snapshot, to: section, animatingDifferences: animatingDifferences) { continuation.resume() }
        }
    }

    /// The section snapshot last applied to the section, or one holding the section's items as roots.
    @MainActor @preconcurrency public func snapshot(for section: SectionIdentifierType) -> NSDiffableDataSourceSectionSnapshot<ItemIdentifierType> {
        NSDiffableDataSourceSectionSnapshot(reference: reference.snapshot(forSection: section as AnyObject))
    }
}

@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UICollectionViewDiffableDataSource {
    // QUIRK: reflection shows the handlers' storage: an `_impl` field holding the Objective-C
    // handlers object, then one field for each block, named after the Objective-C properties
    // (`_shouldExpandItemHandler` and so on). Setting a block also sets it on `_impl`, which copies
    // of the value share. The data source's getter answers a value around the object it keeps,
    // the same object on every read, whose block fields are nil whatever was set; a block set on
    // that value therefore reaches the data source without the value being set back. Its setter
    // keeps a copy of `_impl`. Observed with Mirror, print and dump on Mac Catalyst 27.0, pinned
    // by runDiffableHandlersReflectionTests.

    /// The blocks a collection view's data source asks while the user expands or collapses items.
    #if compiler(>=5.3) && $TildeSendable
    @preconcurrency public struct SectionSnapshotHandlers<ItemIdentifierType>: ~Sendable where ItemIdentifierType: Hashable, ItemIdentifierType: Sendable {
        fileprivate var _impl: __UICollectionViewDiffableDataSourceSectionSnapshotHandlers
        private var _shouldExpandItemHandler: ((ItemIdentifierType) -> Bool)?
        private var _willExpandItemHandler: ((ItemIdentifierType) -> Void)?
        private var _shouldCollapseItemHandler: ((ItemIdentifierType) -> Bool)?
        private var _willCollapseItemHandler: ((ItemIdentifierType) -> Void)?
        private var _snapshotForExpandingParentHandler: ((ItemIdentifierType, NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>) -> NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>)?

        /// Whether an item may expand; nil by default.
        public var shouldExpandItem: ((ItemIdentifierType) -> Bool)? {
            get { _shouldExpandItemHandler }
            set(handler) {
                _shouldExpandItemHandler = handler
                _impl.shouldExpandItemHandler = handler.map { handler in { handler($0 as! ItemIdentifierType) } }
            }
        }
        /// Called before an item expands; nil by default.
        public var willExpandItem: ((ItemIdentifierType) -> Void)? {
            get { _willExpandItemHandler }
            set(handler) {
                _willExpandItemHandler = handler
                _impl.willExpandItemHandler = handler.map { handler in { handler($0 as! ItemIdentifierType) } }
            }
        }
        /// Whether an item may collapse; nil by default.
        public var shouldCollapseItem: ((ItemIdentifierType) -> Bool)? {
            get { _shouldCollapseItemHandler }
            set(handler) {
                _shouldCollapseItemHandler = handler
                _impl.shouldCollapseItemHandler = handler.map { handler in { handler($0 as! ItemIdentifierType) } }
            }
        }
        /// Called before an item collapses; nil by default.
        public var willCollapseItem: ((ItemIdentifierType) -> Void)? {
            get { _willCollapseItemHandler }
            set(handler) {
                _willCollapseItemHandler = handler
                _impl.willCollapseItemHandler = handler.map { handler in { handler($0 as! ItemIdentifierType) } }
            }
        }
        /// The children an item shows when it expands; nil by default.
        public var snapshotForExpandingParent: ((ItemIdentifierType, NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>) -> NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>)? {
            get { _snapshotForExpandingParentHandler }
            set(handler) {
                _snapshotForExpandingParentHandler = handler
                _impl.snapshotForExpandingParentItemHandler = handler.map { handler in
                    { handler($0 as! ItemIdentifierType, NSDiffableDataSourceSectionSnapshot(reference: $1)).reference }
                }
            }
        }
        /// Handlers that are all nil.
        public init() { _impl = __UICollectionViewDiffableDataSourceSectionSnapshotHandlers() }

        /// Handlers around a data source's own object; the block fields stay nil.
        fileprivate init(_impl: __UICollectionViewDiffableDataSourceSectionSnapshotHandlers) { self._impl = _impl }
    }
    #else
    @preconcurrency public struct SectionSnapshotHandlers<ItemIdentifierType> where ItemIdentifierType: Hashable, ItemIdentifierType: Sendable {
        fileprivate var _impl: __UICollectionViewDiffableDataSourceSectionSnapshotHandlers
        private var _shouldExpandItemHandler: ((ItemIdentifierType) -> Bool)?
        private var _willExpandItemHandler: ((ItemIdentifierType) -> Void)?
        private var _shouldCollapseItemHandler: ((ItemIdentifierType) -> Bool)?
        private var _willCollapseItemHandler: ((ItemIdentifierType) -> Void)?
        private var _snapshotForExpandingParentHandler: ((ItemIdentifierType, NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>) -> NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>)?

        /// Whether an item may expand; nil by default.
        public var shouldExpandItem: ((ItemIdentifierType) -> Bool)? {
            get { _shouldExpandItemHandler }
            set(handler) {
                _shouldExpandItemHandler = handler
                _impl.shouldExpandItemHandler = handler.map { handler in { handler($0 as! ItemIdentifierType) } }
            }
        }
        /// Called before an item expands; nil by default.
        public var willExpandItem: ((ItemIdentifierType) -> Void)? {
            get { _willExpandItemHandler }
            set(handler) {
                _willExpandItemHandler = handler
                _impl.willExpandItemHandler = handler.map { handler in { handler($0 as! ItemIdentifierType) } }
            }
        }
        /// Whether an item may collapse; nil by default.
        public var shouldCollapseItem: ((ItemIdentifierType) -> Bool)? {
            get { _shouldCollapseItemHandler }
            set(handler) {
                _shouldCollapseItemHandler = handler
                _impl.shouldCollapseItemHandler = handler.map { handler in { handler($0 as! ItemIdentifierType) } }
            }
        }
        /// Called before an item collapses; nil by default.
        public var willCollapseItem: ((ItemIdentifierType) -> Void)? {
            get { _willCollapseItemHandler }
            set(handler) {
                _willCollapseItemHandler = handler
                _impl.willCollapseItemHandler = handler.map { handler in { handler($0 as! ItemIdentifierType) } }
            }
        }
        /// The children an item shows when it expands; nil by default.
        public var snapshotForExpandingParent: ((ItemIdentifierType, NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>) -> NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>)? {
            get { _snapshotForExpandingParentHandler }
            set(handler) {
                _snapshotForExpandingParentHandler = handler
                _impl.snapshotForExpandingParentItemHandler = handler.map { handler in
                    { handler($0 as! ItemIdentifierType, NSDiffableDataSourceSectionSnapshot(reference: $1)).reference }
                }
            }
        }
        /// Handlers that are all nil.
        public init() { _impl = __UICollectionViewDiffableDataSourceSectionSnapshotHandlers() }

        /// Handlers around a data source's own object; the block fields stay nil.
        fileprivate init(_impl: __UICollectionViewDiffableDataSourceSectionSnapshotHandlers) { self._impl = _impl }
    }
    #endif

    /// The blocks asked when the user expands or collapses items; all nil by default.
    @MainActor @preconcurrency public var sectionSnapshotHandlers: SectionSnapshotHandlers<ItemIdentifierType> {
        get { SectionSnapshotHandlers(_impl: reference.sectionSnapshotHandlers) }
        set { reference.sectionSnapshotHandlers = newValue._impl }
    }

    /// The blocks a collection view's data source asks while the user reorders items.
    public struct ReorderingHandlers {
        fileprivate var _impl: __UICollectionViewDiffableDataSourceReorderingHandlers
        private var _canReorderItemHandler: ((ItemIdentifierType) -> Bool)?
        private var _willReorderItemHandler: ((NSDiffableDataSourceTransaction<SectionIdentifierType, ItemIdentifierType>) -> Void)?
        private var _didReorderItemHandler: ((NSDiffableDataSourceTransaction<SectionIdentifierType, ItemIdentifierType>) -> Void)?

        /// Whether an item can be moved; nothing can when it is nil, the default.
        public var canReorderItem: ((ItemIdentifierType) -> Bool)? {
            get { _canReorderItemHandler }
            set(handler) {
                _canReorderItemHandler = handler
                _impl.canReorderItemHandler = handler.map { handler in { handler($0 as! ItemIdentifierType) } }
            }
        }
        /// Called before a move changes the snapshot; nil by default.
        public var willReorder: ((NSDiffableDataSourceTransaction<SectionIdentifierType, ItemIdentifierType>) -> Void)? {
            get { _willReorderItemHandler }
            set(handler) {
                _willReorderItemHandler = handler
                _impl.willReorderHandler = handler.map { handler in { handler(Self.transaction($0)) } }
            }
        }
        /// Called after a move changed the snapshot; nil by default.
        public var didReorder: ((NSDiffableDataSourceTransaction<SectionIdentifierType, ItemIdentifierType>) -> Void)? {
            get { _didReorderItemHandler }
            set(handler) {
                _didReorderItemHandler = handler
                _impl.didReorderHandler = handler.map { handler in { handler(Self.transaction($0)) } }
            }
        }
        /// Handlers that are all nil.
        public init() { _impl = __UICollectionViewDiffableDataSourceReorderingHandlers() }

        /// Handlers around a data source's own object; the block fields stay nil.
        fileprivate init(_impl: __UICollectionViewDiffableDataSourceReorderingHandlers) { self._impl = _impl }

        /// The typed value of an Objective-C transaction.
        private static func transaction(_ object: __NSDiffableDataSourceTransaction) -> NSDiffableDataSourceTransaction<SectionIdentifierType, ItemIdentifierType> {
            NSDiffableDataSourceTransaction(initialSnapshot: NSDiffableDataSourceSnapshot(reference: object.initialSnapshot),
                                            finalSnapshot: NSDiffableDataSourceSnapshot(reference: object.finalSnapshot),
                                            sectionTransactions: object.sectionTransactions.map {
                                                NSDiffableDataSourceSectionTransaction(
                                                    sectionIdentifier: $0.sectionIdentifier as! SectionIdentifierType,
                                                    initialSnapshot: NSDiffableDataSourceSectionSnapshot(reference: $0.initialSnapshot),
                                                    finalSnapshot: NSDiffableDataSourceSectionSnapshot(reference: $0.finalSnapshot))
                                            })
        }
    }

    /// The blocks asked while the user reorders items; all nil by default.
    @MainActor @preconcurrency public var reorderingHandlers: ReorderingHandlers {
        get { ReorderingHandlers(_impl: reference.reorderingHandlers) }
        set { reference.reorderingHandlers = newValue._impl }
    }
}
