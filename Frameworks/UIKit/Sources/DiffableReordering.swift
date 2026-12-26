import UIKitPrivate
import Foundation

// What the user does to a diffable list: moving items, told to the reordering handlers with a transaction, and
// opening and closing an outline's items through the section snapshot handlers.

/// A section's part of a move: its items before and after.
private final class SectionChange: __NSDiffableDataSourceSectionTransaction, @unchecked Sendable {
    let section: IdentifierKey
    let before: SectionSnapshotModel<IdentifierKey>
    let after: SectionSnapshotModel<IdentifierKey>

    init(section: IdentifierKey, before: SectionSnapshotModel<IdentifierKey>, after: SectionSnapshotModel<IdentifierKey>) {
        self.section = section
        self.before = before
        self.after = after
        super.init()
    }

    override var sectionIdentifier: Any { section.object }
    override var initialSnapshot: NSDiffableDataSourceSectionSnapshotReference { .init(before) }
    override var finalSnapshot: NSDiffableDataSourceSectionSnapshotReference { .init(after) }
    override var difference: CollectionDifference<Any> { orderedDifference(from: before.items, to: after.items) }
}

/// A move: the snapshots before and after, and each section that changed.
private final class SnapshotChange: __NSDiffableDataSourceTransaction, @unchecked Sendable {
    let before: SnapshotModel<IdentifierKey, IdentifierKey>
    let after: SnapshotModel<IdentifierKey, IdentifierKey>
    let sections: [SectionChange]

    init(before: SnapshotModel<IdentifierKey, IdentifierKey>, after: SnapshotModel<IdentifierKey, IdentifierKey>, sections: [SectionChange]) {
        self.before = before
        self.after = after
        self.sections = sections
        super.init()
    }

    private func reference(_ model: SnapshotModel<IdentifierKey, IdentifierKey>) -> NSDiffableDataSourceSnapshotReference {
        let made = NSDiffableDataSourceSnapshotReference()
        made.model = model
        return made
    }

    override var initialSnapshot: NSDiffableDataSourceSnapshotReference { reference(before) }
    override var finalSnapshot: NSDiffableDataSourceSnapshotReference { reference(after) }
    override var difference: CollectionDifference<Any> { orderedDifference(from: before.items, to: after.items) }
    override var sectionTransactions: [__NSDiffableDataSourceSectionTransaction] { sections }
}

extension NSDiffableDataSourceSectionSnapshotReference {
    @nonobjc fileprivate convenience init(_ model: SectionSnapshotModel<IdentifierKey>) {
        self.init()
        self.model = model
    }
}

/// The removals and insertions between two lists, those of one item paired as a move.
private func orderedDifference(from old: [IdentifierKey], to new: [IdentifierKey]) -> CollectionDifference<Any> {
    CollectionDifference<Any>(new.difference(from: old).inferringMoves().map { change -> CollectionDifference<Any>.Change in
        switch change {
        case .insert(let offset, let element, let associated): return .insert(offset: offset, element: element.object, associatedWith: associated)
        case .remove(let offset, let element, let associated): return .remove(offset: offset, element: element.object, associatedWith: associated)
        }
    })!
}

extension UICollectionViewDiffableDataSourceReference {
    /// Whether the reordering handlers allow the item to move; NO without them.
    @nonobjc func allowsMove(at indexPath: IndexPath) -> Bool {
        guard let item = diffable.item(at: indexPath) else { return false }
        return diffable.reorderingHandlers?.canReorderItemHandler?(item) ?? false
    }

    /// Moves an item in the snapshot shown, telling the reordering handlers before and after.
    ///
    /// QUIRK: the first handler still sees the old snapshot in the data source, and both get the same transaction,
    /// whose sections are only those that changed; observed on Mac Catalyst 27.0 by moving items through the
    /// interactive movement methods, pinned by runDiffableReorderingTests.
    @nonobjc func moveItem(from: IndexPath, to: IndexPath) {
        let before = diffable.model
        var after = before
        let source = RowPath(from), target = RowPath(to)
        guard let item = before.item(section: source.section, item: source.row), after.moveItem(from: source, to: target) else { return }
        var outlines = diffable.sectionSnapshots
        let outline: (IdentifierKey) -> SectionSnapshotModel<IdentifierKey>? = { outlines[$0] }
        let sourceSection = before.sections[source.section], targetSection = before.sections[target.section]
        if outline(sourceSection) != nil || outline(targetSection) != nil {
            // An outline's item takes its children along.
            var left = outline(sourceSection) ?? .flat(before.items(in: sourceSection))
            let moved = left.takeOut(item) ?? .flat([item])
            outlines[sourceSection] = left
            var received = sourceSection == targetSection ? left : outline(targetSection) ?? .flat(before.items(in: targetSection))
            received.insert(moved, atVisible: target.row)
            outlines[targetSection] = received
            try? after.replaceItems(in: sourceSection, with: left.visibleItems)
            try? after.replaceItems(in: targetSection, with: received.visibleItems)
        }
        let transaction = SnapshotChange(before: before, after: after, sections: after.changedSections(from: before).map {
            SectionChange(section: $0, before: diffable.sectionSnapshots[$0] ?? .flat(before.items(in: $0)), after: outlines[$0] ?? .flat(after.items(in: $0)))
        })
        diffable.reorderingHandlers?.willReorderHandler?(transaction)
        diffable.sectionSnapshots = outlines
        show(after)
        diffable.reorderingHandlers?.didReorderHandler?(transaction)
    }

    @nonobjc private func show(_ model: SnapshotModel<IdentifierKey, IdentifierKey>) {
        guard let view = diffable.view as? UICollectionView, view.collection.counts != nil else {
            diffable.model = model
            return
        }
        let update = model.update(from: diffable.model)
        view.update { pending in
            diffable.model = model
            pending = update
        }
    }

    // MARK: Outlines

    @nonobjc private func outlineItem(at path: IndexPath) -> (section: IdentifierKey, item: IdentifierKey, outline: SectionSnapshotModel<IdentifierKey>)? {
        guard path.count == 2, let item = diffable.model.item(section: path[0], item: path[1]) else { return nil }
        let section = diffable.model.sections[path[0]]
        guard let outline = diffable.sectionSnapshots[section], outline.contains(item) else { return nil }
        return (section, item, outline)
    }

    /// How deep the item at a place is in its section's outline.
    @nonobjc func level(at path: RowPath) -> Int { outlineItem(at: IndexPath(path)).map { $0.outline.level(of: $0.item) } ?? 0 }

    /// Whether the item's children show.
    @nonobjc func isExpanded(at path: IndexPath) -> Bool { outlineItem(at: path).map { $0.outline.isExpanded($0.item) } ?? false }

    /// Opens or closes an item as its disclosure is tapped, when the section snapshot handlers allow it.
    @nonobjc func toggleExpansion(at path: IndexPath) {
        guard var (section, item, outline) = outlineItem(at: path) else { return }
        let handlers = diffable.sectionSnapshotHandlers
        if outline.isExpanded(item) {
            guard handlers?.shouldCollapseItemHandler?(item.object) ?? true else { return }
            handlers?.willCollapseItemHandler?(item.object)
            outline.collapse([item])
        } else {
            guard handlers?.shouldExpandItemHandler?(item.object) ?? true else { return }
            handlers?.willExpandItemHandler?(item.object)
            if let children = handlers?.snapshotForExpandingParentItemHandler?(item.object, .init(outline.snapshot(of: item, includingParent: false))) {
                try? outline.replace(childrenOf: item, using: children.model)
            }
            outline.expand([item])
        }
        applySnapshot(NSDiffableDataSourceSectionSnapshotReference(outline), toSection: section.object, animatingDifferences: true)
    }
}

extension SectionSnapshotModel {
    /// An outline whose items are all roots.
    fileprivate static func flat(_ items: [Item]?) -> SectionSnapshotModel {
        var made = SectionSnapshotModel()
        try? made.append(items ?? [])
        return made
    }
}
