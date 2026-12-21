import Foundation

/// A tree controller's selection: index paths into its tree, each a list of
/// child indexes from the top, kept sorted and without repeats, and how they
/// follow nodes put in and taken out.
public struct TreeSelection: Equatable {
    /// The selected paths, in tree order.
    public private(set) var paths: [[Int]]

    /// Makes a selection of the paths.
    public init(_ paths: [[Int]] = []) {
        self.paths = Self.normalized(paths)
    }

    private static func normalized(_ paths: [[Int]]) -> [[Int]] {
        var unique: [[Int]] = []
        for path in paths.sorted(by: Self.precedes) where !path.isEmpty && !unique.contains(path) { unique.append(path) }
        return unique
    }

    /// Whether one path comes before another in the tree: a parent before its
    /// children, siblings by index.
    public static func precedes(_ one: [Int], _ other: [Int]) -> Bool {
        for (a, b) in zip(one, other) where a != b { return a < b }
        return one.count < other.count
    }

    /// Selects the paths.
    public mutating func select(_ wanted: [[Int]]) { paths = Self.normalized(wanted) }

    /// Adds the paths.
    public mutating func add(_ more: [[Int]]) { paths = Self.normalized(paths + more) }

    /// Takes the paths out.
    public mutating func remove(_ fewer: [[Int]]) { paths = paths.filter { !fewer.contains($0) } }

    /// The paths after a node was put in at the path: the inserted node if
    /// inserted nodes are selected, else the same nodes as before, their
    /// later siblings and those siblings' descendants moved one on.
    public mutating func insert(at inserted: [Int], selectingInserted: Bool) {
        guard !inserted.isEmpty else { return }
        if selectingInserted {
            paths = [inserted]
            return
        }
        paths = paths.map { Self.shifted($0, at: inserted, by: 1) }
    }

    /// The paths after the node at the path was taken out with its
    /// descendants: the others, later siblings moved one back. If nothing is
    /// left selected and empty selections are avoided, the first of: the same
    /// path, the sibling before it, its parent, among those `exists` accepts.
    public mutating func remove(at removed: [Int], avoiding: Bool, exists: ([Int]) -> Bool) {
        guard !removed.isEmpty else { return }
        let wasSelected = paths.contains { Self.isPrefix(removed, of: $0) }
        paths = paths.filter { !Self.isPrefix(removed, of: $0) }.map { Self.shifted($0, at: removed, by: -1) }
        guard paths.isEmpty, avoiding, wasSelected else { return }
        var candidates = [removed]
        if let last = removed.last, last > 0 { candidates.append(Array(removed.dropLast()) + [last - 1]) }
        if removed.count > 1 { candidates.append(Array(removed.dropLast())) }
        if let fallback = candidates.first(where: exists) { paths = [fallback] }
    }

    /// Whether the path is the other or one of its ancestors.
    public static func isPrefix(_ path: [Int], of other: [Int]) -> Bool {
        path.count <= other.count && Array(other.prefix(path.count)) == path
    }

    /// The path moved by `delta` if it is the sibling at or after `at`, or below one.
    private static func shifted(_ path: [Int], at position: [Int], by delta: Int) -> [Int] {
        let depth = position.count - 1
        guard path.count > depth, Array(path.prefix(depth)) == Array(position.prefix(depth)), path[depth] >= position[depth] else {
            return path
        }
        var moved = path
        moved[depth] += delta
        return moved
    }
}
