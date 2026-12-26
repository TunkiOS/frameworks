// Moving an item of a diffable data source's snapshot, as the user reorders a list.

extension SnapshotModel {
    /// Moves the item at a place to another, counted without the item. Returns whether there was one to move.
    @discardableResult
    public mutating func moveItem(from: RowPath, to: RowPath) -> Bool {
        guard let item = item(section: from.section, item: from.row), sections.indices.contains(to.section) else { return false }
        let source = sections[from.section], destination = sections[to.section]
        var left = items(in: source) ?? []
        left.remove(at: from.row)
        try? replaceItems(in: source, with: left)
        var received = items(in: destination) ?? []
        received.insert(item, at: min(max(0, to.row), received.count))
        try? replaceItems(in: destination, with: received)
        return true
    }

    /// The sections whose items are not those of an older snapshot, in order.
    public func changedSections(from old: SnapshotModel) -> [Section] {
        sections.filter { items(in: $0) != old.items(in: $0) }
    }
}

extension SectionSnapshotModel {
    /// Takes an item out with its children, as a snapshot of its own; nil when it is not here.
    public mutating func takeOut(_ item: Item) -> SectionSnapshotModel? {
        guard contains(item) else { return nil }
        let taken = snapshot(of: item, includingParent: true)
        delete([item])
        return taken
    }

    /// Puts an outline in at a place among the items that show: before the item now there when that is a child of
    /// the one above, else after the one above.
    public mutating func insert(_ other: SectionSnapshotModel, atVisible index: Int) {
        let shown = visibleItems
        let next = index < shown.count ? shown[max(0, index)] : nil
        let previous = index > 0 && !shown.isEmpty ? shown[min(index, shown.count) - 1] : nil
        if let next, previous.map({ level(of: next) > level(of: $0) }) ?? true {
            try? insert(other, next: next, after: false)
        } else if let previous {
            try? insert(other, next: previous, after: true)
        } else {
            self = other
        }
    }
}
