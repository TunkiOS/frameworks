/// Why a change to a snapshot cannot be made.
public enum SnapshotError: Error, Equatable, Sendable {
    /// Items were added with no section to put them in.
    case noSections
    /// An identifier the change names is not in the snapshot.
    case missingSection
    case missingItem
    /// An identifier being added is already in the snapshot, or given twice.
    case duplicateSection
    case duplicateItem
    /// An item cannot be moved next to itself.
    case moveToSelf
}

/// The sections of a list and the items in each, by identifier, as a diffable data source holds them.
/// Every section and item identifier appears once.
public struct SnapshotModel<Section: Hashable, Item: Hashable> {
    public private(set) var sections: [Section] = []
    private var itemsBySection: [Section: [Item]] = [:]
    private var sectionOfItem: [Item: Section] = [:]
    public private(set) var reloadedSections: [Section] = []
    public private(set) var reloadedItems: [Item] = []
    public private(set) var reconfiguredItems: [Item] = []

    public init() {}

    // MARK: Reading

    public var numberOfSections: Int { sections.count }
    public var numberOfItems: Int { sectionOfItem.count }

    /// Every item, section by section.
    public var items: [Item] { sections.flatMap { itemsBySection[$0] ?? [] } }

    public func items(in section: Section) -> [Item]? { itemsBySection[section] }

    public func section(containing item: Item) -> Section? { sectionOfItem[item] }

    public func index(of section: Section) -> Int? { sections.firstIndex(of: section) }

    /// The position of an item in the list of every item.
    public func index(of item: Item) -> Int? {
        guard let section = sectionOfItem[item], let start = sections.firstIndex(of: section) else { return nil }
        let before = sections[..<start].reduce(0) { $0 + (itemsBySection[$1]?.count ?? 0) }
        return itemsBySection[section]?.firstIndex(of: item).map { before + $0 }
    }

    /// The section index and item index of an item.
    public func location(of item: Item) -> (section: Int, item: Int)? {
        guard let section = sectionOfItem[item], let sectionIndex = sections.firstIndex(of: section),
              let itemIndex = itemsBySection[section]?.firstIndex(of: item) else { return nil }
        return (sectionIndex, itemIndex)
    }

    /// The item at a section index and item index.
    public func item(section: Int, item: Int) -> Item? {
        guard sections.indices.contains(section), let list = itemsBySection[sections[section]], list.indices.contains(item) else {
            return nil
        }
        return list[item]
    }

    // MARK: Items

    /// Adds items at the end of a section, or of the last section when none is named.
    public mutating func appendItems(_ items: [Item], to section: Section? = nil) throws(SnapshotError) {
        guard let target = section ?? sections.last else { throw .noSections }
        guard let list = itemsBySection[target] else { throw .missingSection }
        try checkNew(items)
        itemsBySection[target] = list + items
        for item in items { sectionOfItem[item] = target }
    }

    /// Adds items before or after an item, in its section.
    public mutating func insertItems(_ items: [Item], next anchor: Item, after: Bool) throws(SnapshotError) {
        guard let section = sectionOfItem[anchor], var list = itemsBySection[section],
              let index = list.firstIndex(of: anchor) else { throw .missingItem }
        try checkNew(items)
        list.insert(contentsOf: items, at: after ? index + 1 : index)
        itemsBySection[section] = list
        for item in items { sectionOfItem[item] = section }
    }

    /// Removes items; those not in the snapshot are ignored.
    public mutating func deleteItems(_ items: [Item]) {
        let doomed = Set(items)
        for item in items {
            guard let section = sectionOfItem.removeValue(forKey: item) else { continue }
            itemsBySection[section]?.removeAll { doomed.contains($0) }
        }
    }

    /// Removes every item, keeping no sections.
    public mutating func deleteAllItems() {
        self = SnapshotModel()
    }

    /// Moves an item before or after another, which may be in another section.
    public mutating func moveItem(_ item: Item, next anchor: Item, after: Bool) throws(SnapshotError) {
        guard item != anchor else { throw .moveToSelf }
        guard sectionOfItem[item] != nil, sectionOfItem[anchor] != nil else { throw .missingItem }
        deleteItems([item])
        try insertItems([item], next: anchor, after: after)
    }

    /// Marks items to be asked for again.
    public mutating func reloadItems(_ items: [Item]) throws(SnapshotError) {
        guard items.allSatisfy({ sectionOfItem[$0] != nil }) else { throw .missingItem }
        for item in items where !reloadedItems.contains(item) { reloadedItems.append(item) }
    }

    /// Marks items for their cells to be configured again.
    public mutating func reconfigureItems(_ items: [Item]) throws(SnapshotError) {
        guard items.allSatisfy({ sectionOfItem[$0] != nil }) else { throw .missingItem }
        for item in items where !reconfiguredItems.contains(item) { reconfiguredItems.append(item) }
    }

    // MARK: Sections

    /// Adds empty sections at the end.
    public mutating func appendSections(_ new: [Section]) throws(SnapshotError) {
        try checkNew(new)
        sections.append(contentsOf: new)
        for section in new { itemsBySection[section] = [] }
    }

    /// Adds empty sections before or after a section.
    public mutating func insertSections(_ new: [Section], next anchor: Section, after: Bool) throws(SnapshotError) {
        guard let index = sections.firstIndex(of: anchor) else { throw .missingSection }
        try checkNew(new)
        sections.insert(contentsOf: new, at: after ? index + 1 : index)
        for section in new { itemsBySection[section] = [] }
    }

    /// Removes sections and their items; those not in the snapshot are ignored.
    public mutating func deleteSections(_ doomed: [Section]) {
        for section in doomed {
            guard let items = itemsBySection.removeValue(forKey: section) else { continue }
            for item in items { sectionOfItem[item] = nil }
        }
        let gone = Set(doomed)
        sections.removeAll { gone.contains($0) }
    }

    /// Moves a section, with its items, before or after another.
    public mutating func moveSection(_ section: Section, next anchor: Section, after: Bool) throws(SnapshotError) {
        guard section != anchor else { throw .moveToSelf }
        guard sections.contains(section), sections.contains(anchor) else { throw .missingSection }
        sections.removeAll { $0 == section }
        let index = sections.firstIndex(of: anchor)!
        sections.insert(section, at: after ? index + 1 : index)
    }

    /// Marks sections to be asked for again.
    public mutating func reloadSections(_ list: [Section]) throws(SnapshotError) {
        guard list.allSatisfy({ itemsBySection[$0] != nil }) else { throw .missingSection }
        for section in list where !reloadedSections.contains(section) { reloadedSections.append(section) }
    }

    /// Replaces the items of a section, as applying a section snapshot does.
    public mutating func replaceItems(in section: Section, with items: [Item]) throws(SnapshotError) {
        guard let old = itemsBySection[section] else { throw .missingSection }
        for item in old { sectionOfItem[item] = nil }
        itemsBySection[section] = []
        do {
            try checkNew(items)
        } catch {
            for item in old { sectionOfItem[item] = section }
            itemsBySection[section] = old
            throw error
        }
        itemsBySection[section] = items
        for item in items { sectionOfItem[item] = section }
    }

    /// The same sections and items without the marks of reloads and reconfigurations.
    public var clearingMarks: SnapshotModel {
        var copy = self
        copy.reloadedSections = []
        copy.reloadedItems = []
        copy.reconfiguredItems = []
        return copy
    }

    private func checkNew(_ new: [Section]) throws(SnapshotError) {
        var seen = Set<Section>()
        for section in new where itemsBySection[section] != nil || !seen.insert(section).inserted {
            throw .duplicateSection
        }
    }

    private func checkNew(_ new: [Item]) throws(SnapshotError) {
        var seen = Set<Item>()
        for item in new where sectionOfItem[item] != nil || !seen.insert(item).inserted {
            throw .duplicateItem
        }
    }

    // MARK: Differences

    /// The changes that take a list showing `old` to one showing this snapshot, including the
    /// reloads this snapshot marks.
    public func update(from old: SnapshotModel) -> ListUpdate {
        var update = ListUpdate()
        let oldSections = Dictionary(uniqueKeysWithValues: old.sections.enumerated().map { ($1, $0) })
        let newSections = Dictionary(uniqueKeysWithValues: sections.enumerated().map { ($1, $0) })
        for (index, section) in old.sections.enumerated() where newSections[section] == nil {
            update.deletedSections.insert(index)
        }
        for (index, section) in sections.enumerated() where oldSections[section] == nil {
            update.insertedSections.insert(index)
        }
        // Sections in both that keep their order relative to each other stay; the rest move.
        let common = old.sections.filter { newSections[$0] != nil }
        let staying = Set(longestIncreasing(common.map { newSections[$0]! }).map { common[$0] })
        for section in common where !staying.contains(section) {
            update.movedSections.append((oldSections[section]!, newSections[section]!))
        }
        for section in reloadedSections {
            guard let before = oldSections[section], let after = newSections[section] else { continue }
            update.deletedSections.insert(before)
            update.insertedSections.insert(after)
            update.movedSections.removeAll { $0.from == before }
        }
        let rebuilt = Set(update.deletedSections)

        for section in sections {
            guard let after = newSections[section], let before = oldSections[section], !rebuilt.contains(before) else { continue }
            let newItems = itemsBySection[section] ?? []
            let oldItems = old.itemsBySection[section] ?? []
            // Items that were in this same section before and keep their relative order stay.
            let kept = newItems.filter { old.sectionOfItem[$0] == section }
            let oldIndex = Dictionary(uniqueKeysWithValues: oldItems.enumerated().map { ($1, $0) })
            let keptIndexes = longestIncreasing(kept.map { oldIndex[$0]! })
            let staying = Set(keptIndexes.map { kept[$0] })
            for (row, item) in newItems.enumerated() where !staying.contains(item) {
                let destination = RowPath(section: after, row: row)
                if let source = old.location(of: item), !update.deletedSections.contains(source.section) {
                    update.movedRows.append((RowPath(section: source.section, row: source.item), destination))
                } else {
                    update.insertedRows.insert(destination)
                }
            }
            for (row, item) in oldItems.enumerated() {
                let gone = sectionOfItem[item] == nil
                let movedToRebuilt = sectionOfItem[item].map { newSection in
                    newSections[newSection].map { update.insertedSections.contains($0) } ?? true
                } ?? false
                if gone || movedToRebuilt { update.deletedRows.insert(RowPath(section: before, row: row)) }
            }
        }
        for item in reloadedItems {
            guard let before = old.location(of: item), location(of: item) != nil,
                  !update.deletedSections.contains(before.section),
                  !update.movedRows.contains(where: { $0.from == RowPath(section: before.section, row: before.item) }) else { continue }
            update.reloadedRows.insert(RowPath(section: before.section, row: before.item))
        }
        return update
    }
}

/// The positions, in `values`, of a longest run of values that increase.
func longestIncreasing(_ values: [Int]) -> [Int] {
    var tails: [Int] = []
    var previous = Array(repeating: -1, count: values.count)
    for (index, value) in values.enumerated() {
        var low = 0, high = tails.count
        while low < high {
            let middle = (low + high) / 2
            if values[tails[middle]] < value { low = middle + 1 } else { high = middle }
        }
        if low > 0 { previous[index] = tails[low - 1] }
        if low == tails.count { tails.append(index) } else { tails[low] = index }
    }
    var result: [Int] = []
    var current = tails.last ?? -1
    while current >= 0 {
        result.append(current)
        current = previous[current]
    }
    return result.reversed()
}

/// The items of one section as a tree: each item may have children, shown only while it is expanded.
public struct SectionSnapshotModel<Item: Hashable> {
    private var roots: [Item] = []
    private var children: [Item: [Item]] = [:]
    private var parents: [Item: Item] = [:]
    private var expanded: Set<Item> = []

    public init() {}

    /// The top-level items.
    public var rootItems: [Item] { roots }

    /// Every item, depth first.
    public var items: [Item] { flatten(roots, visibleOnly: false) }

    /// The items shown: those whose ancestors are all expanded, depth first.
    public var visibleItems: [Item] { flatten(roots, visibleOnly: true) }

    public func contains(_ item: Item) -> Bool { isMember(item) }

    public func parent(of item: Item) -> Item? { parents[item] }

    public func level(of item: Item) -> Int {
        var level = 0
        var current = item
        while let parent = parents[current] {
            level += 1
            current = parent
        }
        return level
    }

    public func isExpanded(_ item: Item) -> Bool { expanded.contains(item) }

    /// The expanded items, in tree order.
    public var expandedItems: [Item] { items.filter { expanded.contains($0) } }

    /// Whether an item is shown.
    public func isVisible(_ item: Item) -> Bool {
        guard isMember(item) else { return false }
        var current = item
        while let parent = parents[current] {
            if !expanded.contains(parent) { return false }
            current = parent
        }
        return true
    }

    public func index(of item: Item) -> Int? { items.firstIndex(of: item) }

    /// An item and its descendants, as a snapshot of their own.
    public func snapshot(of parent: Item, includingParent: Bool) -> SectionSnapshotModel {
        var result = SectionSnapshotModel()
        if includingParent {
            result.roots = [parent]
            result.copySubtree(of: parent, from: self)
        } else {
            for child in children[parent] ?? [] {
                result.roots.append(child)
                result.copySubtree(of: child, from: self)
            }
        }
        return result
    }

    private mutating func copySubtree(of item: Item, from other: SectionSnapshotModel) {
        if other.expanded.contains(item) { expanded.insert(item) }
        guard let list = other.children[item], !list.isEmpty else { return }
        children[item] = list
        for child in list {
            parents[child] = item
            copySubtree(of: child, from: other)
        }
    }

    private func isMember(_ item: Item) -> Bool { parents[item] != nil || roots.contains(item) }

    private func flatten(_ list: [Item], visibleOnly: Bool) -> [Item] {
        var result: [Item] = []
        for item in list {
            result.append(item)
            if !visibleOnly || expanded.contains(item) {
                result.append(contentsOf: flatten(children[item] ?? [], visibleOnly: visibleOnly))
            }
        }
        return result
    }

    private func checkNew(_ new: [Item]) throws(SnapshotError) {
        var seen = Set<Item>()
        for item in new where isMember(item) || !seen.insert(item).inserted { throw .duplicateItem }
    }

    /// Adds items at the end of the top level, or of a parent's children.
    public mutating func append(_ new: [Item], to parent: Item? = nil) throws(SnapshotError) {
        try checkNew(new)
        if let parent {
            guard isMember(parent) else { throw .missingItem }
            children[parent, default: []].append(contentsOf: new)
            for item in new { parents[item] = parent }
        } else {
            roots.append(contentsOf: new)
        }
    }

    /// Adds items next to an item, as its siblings.
    public mutating func insert(_ new: [Item], next anchor: Item, after: Bool) throws(SnapshotError) {
        guard isMember(anchor) else { throw .missingItem }
        try checkNew(new)
        if let parent = parents[anchor] {
            var list = children[parent] ?? []
            let index = list.firstIndex(of: anchor)!
            list.insert(contentsOf: new, at: after ? index + 1 : index)
            children[parent] = list
            for item in new { parents[item] = parent }
        } else {
            let index = roots.firstIndex(of: anchor)!
            roots.insert(contentsOf: new, at: after ? index + 1 : index)
        }
    }

    /// Adds another snapshot's items next to an item, keeping their tree and expansion.
    public mutating func insert(_ other: SectionSnapshotModel, next anchor: Item, after: Bool) throws(SnapshotError) {
        try checkNew(other.items)
        try insert(other.roots, next: anchor, after: after)
        for root in other.roots { copySubtree(of: root, from: other) }
    }

    /// The item that inserting a snapshot after an item answers, worked out before the insertion.
    /// QUIRK: nothing when the snapshot is empty or nothing follows the anchor and its descendants;
    /// otherwise the anchor itself when it has no children, and the item that follows its descendants
    /// when it has. Observed with -[NSDiffableDataSourceSectionSnapshot insertSnapshot:afterItem:] on
    /// Mac Catalyst 27.0, pinned by SectionSnapshotModelTests.insertionAnswer and runDiffableTests.
    public func itemAnswered(insertingAfter anchor: Item, from other: SectionSnapshotModel) -> Item? {
        guard !other.roots.isEmpty, isMember(anchor) else { return nil }
        let all = items
        let start = all.firstIndex(of: anchor)!
        let descendants = flatten(children[anchor] ?? [], visibleOnly: false).count
        let next = start + descendants + 1
        guard next < all.count else { return nil }
        return descendants == 0 ? all[start] : all[next]
    }

    /// Replaces a parent's children with another snapshot's items.
    public mutating func replace(childrenOf parent: Item, using other: SectionSnapshotModel) throws(SnapshotError) {
        guard isMember(parent) else { throw .missingItem }
        removeDescendants(of: parent)
        try checkNew(other.items)
        children[parent] = other.roots
        for root in other.roots {
            parents[root] = parent
            copySubtree(of: root, from: other)
        }
    }

    /// Removes items with their descendants.
    public mutating func delete(_ doomed: [Item]) {
        for item in doomed where isMember(item) {
            removeDescendants(of: item)
            if let parent = parents.removeValue(forKey: item) {
                children[parent]?.removeAll { $0 == item }
                if children[parent]?.isEmpty == true { children[parent] = nil }
            } else {
                roots.removeAll { $0 == item }
            }
            expanded.remove(item)
        }
    }

    private mutating func removeDescendants(of item: Item) {
        for child in children.removeValue(forKey: item) ?? [] {
            removeDescendants(of: child)
            parents[child] = nil
            expanded.remove(child)
        }
    }

    public mutating func deleteAll() { self = SectionSnapshotModel() }

    /// Marks items expanded; those not in the snapshot are ignored.
    public mutating func expand(_ items: [Item]) {
        for item in items where isMember(item) { expanded.insert(item) }
    }

    /// Marks items collapsed.
    public mutating func collapse(_ items: [Item]) {
        for item in items { expanded.remove(item) }
    }
}
