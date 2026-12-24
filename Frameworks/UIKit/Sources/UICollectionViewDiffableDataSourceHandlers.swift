import UIKitPrivate
import Foundation

@objc @implementation
extension __UICollectionViewDiffableDataSourceReorderingHandlers {
    /// Whether an item can be moved; nil by default.
    @objc var canReorderItemHandler: ((Any) -> Bool)?
    /// Called before a move; nil by default.
    @objc var willReorderHandler: ((__NSDiffableDataSourceTransaction) -> Void)?
    /// Called after a move; nil by default.
    @objc var didReorderHandler: ((__NSDiffableDataSourceTransaction) -> Void)?

    /// A copy with the same blocks.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = __UICollectionViewDiffableDataSourceReorderingHandlers()
        copy.canReorderItemHandler = canReorderItemHandler
        copy.willReorderHandler = willReorderHandler
        copy.didReorderHandler = didReorderHandler
        return copy
    }
}

@objc @implementation
extension __UICollectionViewDiffableDataSourceSectionSnapshotHandlers {
    /// Whether an item may expand; nil by default.
    @objc var shouldExpandItemHandler: ((Any) -> Bool)?
    /// Called before an item expands; nil by default.
    @objc var willExpandItemHandler: ((Any) -> Void)?
    /// Whether an item may collapse; nil by default.
    @objc var shouldCollapseItemHandler: ((Any) -> Bool)?
    /// Called before an item collapses; nil by default.
    @objc var willCollapseItemHandler: ((Any) -> Void)?
    /// The children an item shows when it expands; nil by default.
    @objc var snapshotForExpandingParentItemHandler: ((Any, NSDiffableDataSourceSectionSnapshotReference) -> NSDiffableDataSourceSectionSnapshotReference)?

    /// A copy with the same blocks.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = __UICollectionViewDiffableDataSourceSectionSnapshotHandlers()
        copy.shouldExpandItemHandler = shouldExpandItemHandler
        copy.willExpandItemHandler = willExpandItemHandler
        copy.shouldCollapseItemHandler = shouldCollapseItemHandler
        copy.willCollapseItemHandler = willCollapseItemHandler
        copy.snapshotForExpandingParentItemHandler = snapshotForExpandingParentItemHandler
        return copy
    }
}

@objc(UICollectionViewDiffableDataSourceSectionSnapshots) @implementation
extension UICollectionViewDiffableDataSourceReference {
    /// The blocks asked while the user reorders items. Reading gives the object the data source
    /// keeps, the same one each time, so a block set on it is asked from then on; setting keeps a
    /// copy of the object given.
    @objc var reorderingHandlers: __UICollectionViewDiffableDataSourceReorderingHandlers {
        get {
            if let kept = diffable.reorderingHandlers { return kept }
            let made = __UICollectionViewDiffableDataSourceReorderingHandlers()
            diffable.reorderingHandlers = made
            return made
        }
        set { diffable.reorderingHandlers = newValue.copy() as? __UICollectionViewDiffableDataSourceReorderingHandlers }
    }

    /// The blocks asked when the user expands or collapses items. Reading gives the object the
    /// data source keeps, the same one each time; setting keeps a copy of the object given.
    @objc var sectionSnapshotHandlers: __UICollectionViewDiffableDataSourceSectionSnapshotHandlers {
        get {
            if let kept = diffable.sectionSnapshotHandlers { return kept }
            let made = __UICollectionViewDiffableDataSourceSectionSnapshotHandlers()
            diffable.sectionSnapshotHandlers = made
            return made
        }
        set { diffable.sectionSnapshotHandlers = newValue.copy() as? __UICollectionViewDiffableDataSourceSectionSnapshotHandlers }
    }

    /// Shows a section snapshot's visible items as a section.
    @objc(applySnapshot:toSection:animatingDifferences:)
    func applySnapshot(_ snapshot: NSDiffableDataSourceSectionSnapshotReference, toSection sectionIdentifier: Any, animatingDifferences: Bool) {
        applySnapshot(snapshot, toSection: sectionIdentifier, animatingDifferences: animatingDifferences, completion: nil)
    }

    /// Shows a section snapshot's visible items as a section, adding the section at the end when it
    /// is new, then calls the completion.
    @objc(applySnapshot:toSection:animatingDifferences:completion:)
    func applySnapshot(_ snapshot: NSDiffableDataSourceSectionSnapshotReference, toSection sectionIdentifier: Any, animatingDifferences: Bool,
               completion: (() -> Void)?) {
        let section = identifierKey(sectionIdentifier)
        diffable.sectionSnapshots[section] = snapshot.model
        var model = diffable.model
        do throws(SnapshotError) {
            if !model.sections.contains(section) { try model.appendSections([section]) }
            try model.replaceItems(in: section, with: snapshot.model.visibleItems)
        } catch {
            raiseSnapshotError(error, "UICollectionViewDiffableDataSource")
            return
        }
        let whole = NSDiffableDataSourceSnapshotReference()
        whole.model = model
        applySnapshot(whole, animatingDifferences: animatingDifferences, completion: completion)
    }

    /// The section snapshot last applied to the section, or one holding the section's items as roots.
    @objc(snapshotForSection:) func snapshot(forSection section: Any) -> NSDiffableDataSourceSectionSnapshotReference {
        let key = identifierKey(section)
        let made = NSDiffableDataSourceSectionSnapshotReference()
        if let kept = diffable.sectionSnapshots[key] {
            made.model = kept
        } else if let items = diffable.model.items(in: key) {
            made.appendItems(items.map(\.object))
        }
        return made
    }
}
