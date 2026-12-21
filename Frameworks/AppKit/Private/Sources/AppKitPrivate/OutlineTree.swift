import Foundation

/// The rows of an outline: the items of a tree, each expanded item's
/// children under it, one level deeper. Items are told apart by identity.
public struct OutlineTree {
    /// One row: its item, how deep it is (0 at the top) and the item it is under.
    public struct Row {
        /// The item.
        public let item: AnyObject
        /// The level, 0 for the top items.
        public let level: Int
        /// The item it is a child of, or nil at the top.
        public let parent: AnyObject?
    }

    /// How a tree is read: the number of children of an item (nil for the top), a child, and whether an item can have children.
    public struct Source {
        /// The number of children of an item, or of the top for nil.
        public var count: (AnyObject?) -> Int
        /// A child of an item, or of the top for nil.
        public var child: (Int, AnyObject?) -> AnyObject?
        /// Whether an item can be expanded.
        public var expandable: (AnyObject) -> Bool

        /// Makes a source from its three questions.
        public init(count: @escaping (AnyObject?) -> Int, child: @escaping (Int, AnyObject?) -> AnyObject?, expandable: @escaping (AnyObject) -> Bool) {
            self.count = count
            self.child = child
            self.expandable = expandable
        }
    }

    /// The most rows an outline holds; a tree with more is cut off there.
    public static let rowLimit = 200_000

    /// The rows, top to bottom.
    public private(set) var rows: [Row] = []
    /// The expanded items, kept alive while they are expanded.
    public private(set) var expanded: [ObjectIdentifier: AnyObject] = [:]

    /// Makes an empty outline.
    public init() {}

    /// Reads the tree again: each top item, and under each expanded item that can still be expanded, its children. An item that can no longer be expanded stops being expanded; items hidden under a collapsed parent keep their state.
    public mutating func rebuild(from source: Source) {
        var result: [Row] = []
        func add(_ parent: AnyObject?, level: Int) {
            for index in 0..<max(0, source.count(parent)) {
                guard let item = source.child(index, parent), result.count < OutlineTree.rowLimit else { continue }
                result.append(Row(item: item, level: level, parent: parent))
                guard expanded[ObjectIdentifier(item)] != nil else { continue }
                if source.expandable(item) {
                    add(item, level: level + 1)
                } else {
                    expanded[ObjectIdentifier(item)] = nil
                }
            }
        }
        add(nil, level: 0)
        rows = result
    }

    /// The row of an item, or -1 when it is not shown.
    public func row(of item: AnyObject?) -> Int {
        guard let item else { return -1 }
        return rows.firstIndex { $0.item === item } ?? -1
    }

    /// The item at a row, or nil.
    public func item(atRow row: Int) -> AnyObject? { rows.indices.contains(row) ? rows[row].item : nil }

    /// The level of a shown item, or -1.
    public func level(of item: AnyObject?) -> Int {
        let row = row(of: item)
        return row >= 0 ? rows[row].level : -1
    }

    /// The level of a row, or -1.
    public func level(ofRow row: Int) -> Int { rows.indices.contains(row) ? rows[row].level : -1 }

    /// The item a shown item is a child of, or nil.
    public func parent(of item: AnyObject?) -> AnyObject? {
        let row = row(of: item)
        return row >= 0 ? rows[row].parent : nil
    }

    /// Where a shown item is among its parent's children, or -1.
    public func childIndex(of item: AnyObject?) -> Int {
        let row = row(of: item)
        guard row >= 0 else { return -1 }
        let entry = rows[row]
        return rows.filter { $0.parent === entry.parent && $0.level == entry.level }.firstIndex { $0.item === entry.item } ?? -1
    }

    /// Whether an item is expanded.
    public func isExpanded(_ item: AnyObject) -> Bool { expanded[ObjectIdentifier(item)] != nil }

    /// Marks an item expanded; the rows change at the next rebuild.
    public mutating func expand(_ item: AnyObject) { expanded[ObjectIdentifier(item)] = item }

    /// Marks an item collapsed, and with `descendants`, every shown item under it too.
    public mutating func collapse(_ item: AnyObject, descendants: Bool) {
        expanded[ObjectIdentifier(item)] = nil
        guard descendants else { return }
        let row = row(of: item)
        guard row >= 0 else { return }
        var next = row + 1
        while next < rows.count, rows[next].level > rows[row].level {
            expanded[ObjectIdentifier(rows[next].item)] = nil
            next += 1
        }
    }

    /// The rows the items selected before a change are on after it, for those still shown.
    public func rows(of items: [AnyObject]) -> [Int] {
        items.compactMap { item in
            let row = row(of: item)
            return row >= 0 ? row : nil
        }
    }

    /// What the right and left arrow keys do to the selected row.
    public enum KeyAction: Equatable {
        /// Nothing.
        case none
        /// Expand the row's item.
        case expand
        /// Collapse the row's item.
        case collapse
        /// Select another row.
        case select(Int)
    }

    /// The right arrow expands a collapsed item that can be expanded, else moves to its first child; the left arrow collapses an expanded item, else moves to its parent.
    public func keyAction(row: Int, right: Bool, expandable: Bool) -> KeyAction {
        guard rows.indices.contains(row) else { return .none }
        let entry = rows[row]
        if right {
            if expandable, !isExpanded(entry.item) { return .expand }
            if row + 1 < rows.count, rows[row + 1].level > entry.level { return .select(row + 1) }
            return .none
        }
        if isExpanded(entry.item) { return .collapse }
        if let parent = entry.parent {
            let parentRow = self.row(of: parent)
            if parentRow >= 0 { return .select(parentRow) }
        }
        return .none
    }
}

/// The geometry of an outline's rows: how far in each level is and where its disclosure triangle sits.
public enum OutlineLayout {
    /// How far each level is indented in a new outline.
    ///
    /// QUIRK: a new outline view indents 13 points a level; observed on macOS 27.0.1 through NSOutlineView.indentationPerLevel, pinned by OutlineTests.
    public static let indentationPerLevel = 13.0
    /// The width of the disclosure triangle's frame, before an outline's cells.
    ///
    /// QUIRK: the disclosure frame is 13 points wide whatever the indentation, and the cells of the outline column start after it; observed on macOS 27.0.1 through NSOutlineView.frameOfOutlineCell(atRow:) and frameOfCell(atColumn:row:) with indentations of 13 and 20, pinned by OutlineTests.
    public static let disclosureWidth = 13.0

    /// How far a row's cells in the outline column move right: its level's indentation and the disclosure frame.
    public static func indentation(level: Int, perLevel: Double) -> Double {
        Double(max(0, level)) * perLevel + disclosureWidth
    }

    /// The frame of a row's disclosure triangle, in a column starting at `columnX` (half the spacing in), for an item that can be expanded; empty for one that cannot.
    ///
    /// QUIRK: an item that cannot be expanded has an empty outline cell frame; observed on macOS 27.0.1 through NSOutlineView.frameOfOutlineCell(atRow:), pinned by OutlineTests.
    public static func disclosureFrame(row: LayoutRect, columnX: Double, level: Int, perLevel: Double, expandable: Bool) -> LayoutRect {
        guard expandable, row.width > 0 else { return .zero }
        return LayoutRect(x: columnX + Double(max(0, level)) * perLevel, y: row.y, width: disclosureWidth, height: row.height)
    }
}
