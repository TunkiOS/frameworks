/// A box, whose third side is empty for a rectangle.
public struct Region: Equatable {
    public var minimum: SIMD3<Float>, maximum: SIMD3<Float>
    public init(_ minimum: SIMD3<Float>, _ maximum: SIMD3<Float>) { (self.minimum, self.maximum) = (minimum, maximum) }

    public func contains(_ other: Region) -> Bool { all(minimum .<= other.minimum) && all(maximum .>= other.maximum) }
    public func overlaps(_ other: Region) -> Bool { all(minimum .<= other.maximum) && all(maximum .>= other.minimum) }
    var center: SIMD3<Float> { (minimum + maximum) / 2 }
    func union(_ other: Region) -> Region {
        Region(pointwiseMin(minimum, other.minimum), pointwiseMax(maximum, other.maximum))
    }
    /// Half the length of its edges, which also tells apart flat boxes.
    var size: Float { (maximum - minimum).sum() }
}

/// Elements in the smallest cells that hold them, each of which is halved each way down to a size.
public final class CellTree<Element: Equatable> {
    /// A cell with what is in it but in no smaller one.
    public final class Cell {
        public let region: Region
        fileprivate var children: [Cell] = []
        fileprivate var items: [(element: Element, region: Region)] = []
        fileprivate init(_ region: Region) { self.region = region }
    }

    public let root: Cell
    private let minimumSize: Float

    public init(region: Region, minimumSize: Float) {
        root = Cell(region)
        self.minimumSize = max(minimumSize, .leastNormalMagnitude)
    }

    private func split(_ cell: Cell) {
        let half = (cell.region.maximum - cell.region.minimum) / 2, axes = (0..<3).filter { half[$0] > 0 }
        guard cell.children.isEmpty, let least = axes.map({ half[$0] }).min(), least >= minimumSize else { return }
        for corner in 0..<(1 << axes.count) {
            var minimum = cell.region.minimum
            for (bit, axis) in axes.enumerated() where corner >> bit & 1 == 1 { minimum[axis] += half[axis] }
            cell.children.append(Cell(Region(minimum, minimum + half)))
        }
    }

    /// The smallest cell that holds a region, or the largest one for what is outside.
    private func cell(for region: Region, splitting: Bool) -> Cell {
        var cell = root
        while true {
            if splitting { split(cell) }
            guard let next = cell.children.last(where: { $0.region.contains(region) }) else { return cell }
            cell = next
        }
    }

    @discardableResult public func add(_ element: Element, in region: Region) -> Cell {
        let cell = cell(for: region, splitting: true)
        cell.items.append((element, region))
        return cell
    }

    /// The elements whose regions a test accepts. No region reaches out of its cell, except those outside of the tree.
    public func elements(overlapping region: Region, where test: (Region) -> Bool) -> [Element] {
        var found: [Element] = []
        func visit(_ cell: Cell) {
            guard cell === root || cell.region.overlaps(region) else { return }
            for item in cell.items where test(item.region) { found.append(item.element) }
            cell.children.forEach(visit)
        }
        visit(root)
        return found
    }

    /// The elements at a point: those whose region has it, and those that are points of the same smallest cell.
    public func elements(at point: SIMD3<Float>) -> [Element] {
        let region = Region(point, point), cell = cell(for: region, splitting: true)
        return elements(overlapping: region) { $0.contains(region) || ($0.size == 0 && cell !== root && cell.region.contains($0)) }
    }

    public func remove(_ element: Element, from cell: Cell) -> Bool {
        guard let index = cell.items.firstIndex(where: { $0.element == element }) else { return false }
        cell.items.remove(at: index)
        return true
    }

    /// Removes an element from one cell that has it.
    public func remove(_ element: Element) -> Bool {
        func visit(_ cell: Cell) -> Bool { remove(element, from: cell) || cell.children.contains(where: visit) }
        return visit(root)
    }
}

/// Elements in nested boxes that follow where they are, with a limit of how many are together.
public final class RectangleTree<Element: Equatable> {
    /// How the contents of a full box are divided.
    public enum Split: Int { case halve, linear, quadratic, reduceOverlap }

    private final class Node {
        var region: Region
        var children: [Node] = []
        let element: Element?
        init(_ region: Region, _ element: Element? = nil) { (self.region, self.element) = (region, element) }
        var holdsElements: Bool { children.first.map { $0.element != nil } ?? true }
        func fit() { if let first = children.first { region = children.dropFirst().reduce(first.region) { $0.union($1.region) } } }
    }

    private var root = Node(Region(.zero, .zero))
    private let limit: Int
    public init(limit: Int) { self.limit = max(2, limit) }

    public func add(_ element: Element, in region: Region, split: Split) {
        if let other = insert(Node(region, element), into: root, split) {
            let top = Node(root.region)
            top.children = [root, other]
            top.fit()
            root = top
        }
    }

    /// Returns a second node if the first became too full.
    private func insert(_ item: Node, into node: Node, _ split: Split) -> Node? {
        if node.holdsElements {
            node.children.append(item)
        } else {
            let best = node.children.min { grown($0, item) < grown($1, item) }!
            if let other = insert(item, into: best, split) { node.children.append(other) }
        }
        defer { node.fit() }
        guard node.children.count > limit else { return nil }
        let other = Node(node.region)
        (node.children, other.children) = divide(node.children, split)
        other.fit()
        return other
    }

    /// By how much a node gets larger with another, and how large it is.
    private func grown(_ node: Node, _ item: Node) -> (Float, Float) { (node.region.union(item.region).size - node.region.size, node.region.size) }

    private func divide(_ nodes: [Node], _ split: Split) -> ([Node], [Node]) {
        func region(_ nodes: some Collection<Node>) -> Region { nodes.dropFirst().reduce(nodes.first!.region) { $0.union($1.region) } }
        let half = nodes.count / 2
        let ways = (0..<2).map { axis in nodes.sorted { $0.region.center[axis] < $1.region.center[axis] } }
        func common(_ way: [Node]) -> Float {
            let (a, b) = (region(way[..<half]), region(way[half...]))
            let sides = pointwiseMin(a.maximum, b.maximum) - pointwiseMax(a.minimum, b.minimum)
            return max(0, sides.x) * max(0, sides.y)
        }
        let best: [Node]
        switch split {
        case .halve: best = nodes
        case .linear:
            // Along the longer side.
            let sides = region(nodes).maximum - region(nodes).minimum
            best = ways[sides.x >= sides.y ? 0 : 1]
        case .quadratic: best = ways.min { region($0[..<half]).size + region($0[half...]).size < region($1[..<half]).size + region($1[half...]).size }!
        case .reduceOverlap: best = ways.min { common($0) < common($1) }!
        }
        return (Array(best[..<half]), Array(best[half...]))
    }

    /// Removes an element that was added with a region.
    @discardableResult public func remove(_ element: Element, in region: Region) -> Bool {
        func visit(_ node: Node) -> Bool {
            if let index = node.children.firstIndex(where: { $0.element == element && $0.region == region }) {
                node.children.remove(at: index)
            } else {
                guard let index = node.children.firstIndex(where: { $0.element == nil && $0.region.contains(region) && visit($0) }) else { return false }
                if node.children[index].children.isEmpty { node.children.remove(at: index) }
            }
            node.fit()
            return true
        }
        guard visit(root) else { return false }
        while root.children.count == 1, root.children[0].element == nil { root = root.children[0] }
        return true
    }

    /// The elements that are in a region as a whole.
    // QUIRK: those that are only partly in it are left out, though the documentation says that overlapping is enough.
    // Seen with one element and eight regions on macOS 27.0; pinned by "regions" in the tests. Quadtrees do the same.
    public func elements(in region: Region) -> [Element] {
        var found: [Element] = []
        func visit(_ node: Node) {
            guard node.region.overlaps(region) else { return }
            if let element = node.element { if region.contains(node.region) { found.append(element) } } else { node.children.forEach(visit) }
        }
        visit(root)
        return found
    }
}
