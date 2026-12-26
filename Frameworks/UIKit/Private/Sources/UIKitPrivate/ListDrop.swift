import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

// Where a drop on a list goes, and the places a list keeps for items whose data is still on its way.

/// What a list does with a drop, as `UITableViewDropIntent` and `UICollectionViewDropIntent` number it.
public enum ListDropIntent: Int, Sendable {
    /// The list shows nothing about the place.
    case unspecified = 0
    /// The items go between two rows.
    case insertAt
    /// The items go into a row.
    case insertInto
    /// One of the two, by where on the row the drag is.
    case automatic
}

/// Where a drop on a table goes and what it does there.
public struct TableDropPlace: Equatable, Sendable {
    /// The row to insert at or into, nil away from every row.
    public var path: RowPath?
    public var intent: ListDropIntent

    public init(path: RowPath?, intent: ListDropIntent) {
        self.path = path
        self.intent = intent
    }
}

extension TableLayout {
    /// The part of a row at its top and bottom where a drop goes beside it and not into it.
    static let dropEdge: CGFloat = 0.2

    /// The row a drag at a height is over, which is what the drop delegate is asked about.
    ///
    /// QUIRK: a header counts as the first row of its section, the bottom fifth of a section's last row as the row after
    /// it, unless the dragged row comes from that section, and the space past every row as none. Observed by sending a
    /// drop session down the public drop interaction of a table on Mac Catalyst 27.0, pinned by ListDropTests. A
    /// footer was not observed; it counts as the place after the last row, as it is where a row added there would show.
    public func dropDestination(at y: CGFloat, source: RowPath?) -> RowPath? {
        guard let section = sections.indices.last(where: { rect(forSection: $0).minY <= y }), y < rect(forSection: section).maxY else { return nil }
        if let row = row(at: CGPoint(x: width / 2, y: y)) {
            let rect = rect(forRow: row)
            let isLast = row.row + 1 == numberOfRows(in: section)
            if isLast, source?.section != section, y >= rect.maxY - rect.height * Self.dropEdge { return RowPath(section: section, row: row.row + 1) }
            return row
        }
        // Over a header, over space kept between rows, or over the footer.
        let rows = numberOfRows(in: section)
        return RowPath(section: section, row: (0..<rows).first { rect(forRow: RowPath(section: section, row: $0)).minY > y } ?? rows)
    }

    /// Where a drop at a height goes, once the delegate has proposed an intent for the row the drag is over.
    ///
    /// QUIRK: a drop between rows goes before or after the row by the half of it the drag is on, less one place when
    /// the dragged row comes from above in the same section; a drop into a row, or with no intent, goes to the row as it
    /// was reported. Left automatic, a drop on the outer fifths of a row goes beside it and one on the rest of it into
    /// it. Past every row a row of the table's own goes back to its place, and anything else goes nowhere, with no
    /// intent. All of it observed as for `dropDestination`, pinned by ListDropTests.
    public func dropPlace(at y: CGFloat, intent: ListDropIntent, source: RowPath?) -> TableDropPlace {
        guard let over = dropDestination(at: y, source: source) else {
            guard let source, intent == .insertAt || intent == .automatic else { return TableDropPlace(path: nil, intent: .unspecified) }
            return TableDropPlace(path: source, intent: .insertAt)
        }
        guard intent == .insertAt || intent == .automatic else { return TableDropPlace(path: over, intent: intent) }
        guard let row = row(at: CGPoint(x: width / 2, y: y)) else { return TableDropPlace(path: over, intent: .insertAt) }
        let rect = rect(forRow: row), depth = y - rect.minY
        let after: Bool
        if intent == .insertAt {
            after = depth > rect.height / 2
        } else if depth <= rect.height * Self.dropEdge {
            after = false
        } else if depth >= rect.height * (1 - Self.dropEdge) {
            after = true
        } else {
            return TableDropPlace(path: row, intent: .insertInto)
        }
        var place = RowPath(section: row.section, row: after ? row.row + 1 : row.row)
        if let source, source.section == place.section, source.row < place.row { place.row -= 1 }
        return TableDropPlace(path: place, intent: .insertAt)
    }
}

/// The places a list keeps for dropped items until their data is there. A placeholder stands before a row of the data
/// source, which does not know of it, so the list has two numberings: the data source's rows, and the places on show.
public struct ListPlaceholders<Key: Hashable>: Equatable {
    /// One placeholder: the row of the data source it stands before, which is where its data goes in.
    public struct Entry: Equatable {
        public let key: Key
        public var before: RowPath
        /// Its height in a table.
        public var height: CGFloat
        /// How many rows committed at the same place go above it with the next change of the data source's rows.
        fileprivate var committedAbove = 0
    }

    /// The placeholders in the order they show.
    public private(set) var entries: [Entry] = []

    public init() {}

    public var isEmpty: Bool { entries.isEmpty }

    /// Adds a placeholder before a row, after those that stand there already.
    public mutating func add(_ key: Key, before path: RowPath, height: CGFloat = 0) {
        let index = entries.firstIndex { $0.before > path } ?? entries.count
        entries.insert(Entry(key: key, before: path, height: height), at: index)
    }

    /// Takes a placeholder away. Returns the row it stood before, or nil when there is none.
    @discardableResult
    public mutating func remove(_ key: Key) -> RowPath? {
        guard let index = entries.firstIndex(where: { $0.key == key }) else { return nil }
        return entries.remove(at: index).before
    }

    /// Takes a placeholder away to put its row in, with the change that `apply` follows next. Returns where the row goes,
    /// or nil when there is no such placeholder. The ones that show after it at the same place stay after the row.
    ///
    /// QUIRK: two placeholders at one place come in in the order they were added, whichever is committed first: the
    /// second goes in after the first's row, or at the same place before it. Observed by committing the placeholders of
    /// one drop on a table and on a collection view on Mac Catalyst 27.0, pinned by ListDropTests and
    /// runListPlaceholderTests. Of three or more, a table there does the same; a collection view that commits a middle
    /// one first leaves the later ones before its row, which is not followed here.
    public mutating func commit(_ key: Key) -> RowPath? {
        guard let index = entries.firstIndex(where: { $0.key == key }) else { return nil }
        let entry = entries.remove(at: index)
        for later in entries.indices[index...] where entries[later].before == entry.before { entries[later].committedAbove += 1 }
        return RowPath(section: entry.before.section, row: entry.before.row + entry.committedAbove)
    }

    public mutating func removeAll() { entries.removeAll() }

    public func path(before key: Key) -> RowPath? { entries.first { $0.key == key }?.before }

    /// How many placeholders a section has.
    public func count(in section: Int) -> Int { entries.lazy.filter { $0.before.section == section }.count }

    /// The place a row of the data source shows at.
    public func place(ofRow path: RowPath) -> RowPath {
        RowPath(section: path.section, row: path.row + entries.lazy.filter { $0.before.section == path.section && $0.before.row <= path.row }.count)
    }

    /// The place a placeholder shows at.
    public func place(of key: Key) -> RowPath? {
        guard let index = entries.firstIndex(where: { $0.key == key }) else { return nil }
        let before = entries[index].before
        return RowPath(section: before.section, row: before.row + entries[..<index].lazy.filter { $0.before.section == before.section }.count)
    }

    /// The placeholder at a place, if there is one.
    public func placeholder(at place: RowPath) -> Key? { entries.first { self.place(of: $0.key) == place }?.key }

    /// The data source's row at a place, nil for a placeholder's.
    public func row(at place: RowPath) -> RowPath? {
        var row = place.row
        for entry in entries where entry.before.section == place.section {
            guard let shown = self.place(of: entry.key) else { continue }
            if shown == place { return nil }
            if shown.row < place.row { row -= 1 }
        }
        return RowPath(section: place.section, row: row)
    }

    /// Follows a change of the data source's rows: a placeholder stays after the row it was after, or first in its
    /// section, and goes with its section. One committed before it, at the same place, goes above it.
    ///
    /// QUIRK: a row inserted above a placeholder moves the place its data goes to; observed on Mac Catalyst 27.0 by
    /// inserting a row above a table's placeholder and committing it, pinned by ListDropTests.
    public mutating func apply(_ update: ListUpdate, before: [Int], after: [Int]) {
        let sections = update.sectionMap(before: before.count, after: after.count)
        let map = update.rowMap(before: before, after: after)
        entries = entries.compactMap { entry in
            guard sections.indices.contains(entry.before.section), let section = sections[entry.before.section] else { return nil }
            var moved = entry
            moved.committedAbove = 0
            moved.before = RowPath(section: section, row: entry.committedAbove)
            for row in stride(from: entry.before.row - 1, through: 0, by: -1) {
                let path = RowPath(section: entry.before.section, row: row)
                if update.reloadedRows.contains(path) {
                    // A reloaded row is not in the map; the one it would have gone to is counted from its neighbours.
                    moved.before.row += 1
                } else if let destination = map[path], destination.section == section {
                    moved.before.row += destination.row + 1
                    break
                }
            }
            return moved
        }.sorted { $0.before < $1.before }
    }
}
