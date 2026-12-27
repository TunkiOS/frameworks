// The trees of AVLTree.h: items of a program's, which its function puts in
// order, in a binary tree whose two sides are never more than one level apart.
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Android)
import Android
#endif

public enum TreeStatus {
    public static let alreadyThere: Int16 = -960, invalidTree: Int16 = -961, notFound: Int16 = -962, isWalked: Int16 = -963, isLocked: Int16 = -964
}

public final class BalancedTree {

    /// What a node has below it.
    public enum Kind: UInt16, Sendable { case bothSides, leftOnly, rightOnly, leaf, none }
    /// When a walk tells of a node: before those below it, between its two sides, and after them.
    public enum Stage: UInt16, Sendable { case before, between, after }

    /// One of the times a walk tells of a node.
    public struct Visit {
        public let item: UnsafeMutableRawPointer
        public let stage: Stage
        public let kind: Kind
        /// 1 for the root.
        public let level: Int
        /// How many levels more the right side has than the left.
        public let balance: Int
    }

    private final class Node {
        let item: UnsafeMutableRawPointer
        let size: Int
        var left: Node?, right: Node?
        var height = 1

        init(copying data: UnsafeRawPointer, _ size: Int) {
            // Aligned for anything a program keeps there.
            item = malloc(max(size, 1))!
            item.copyMemory(from: data, byteCount: size)
            self.size = size
        }

        deinit { free(item) }

        var balance: Int { (right?.height ?? 0) - (left?.height ?? 0) }
        var kind: Kind {
            switch (left != nil, right != nil) {
            case (true, true): .bothSides
            case (true, false): .leftOnly
            case (false, true): .rightOnly
            case (false, false): .leaf
            }
        }
        func measure() { height = max(left?.height ?? 0, right?.height ?? 0) + 1 }
    }

    /// Whether an item comes before another (below 0), is the same (0) or comes after it. The second is one of the tree's.
    public typealias Order = (_ item: UnsafeRawPointer, _ known: UnsafeRawPointer, Kind) -> Int32

    private let order: Order
    private let size: (UnsafeRawPointer) -> Int
    private let dispose: (UnsafeRawPointer) -> Void
    private var root: Node?
    public private(set) var count = 0
    /// How many walks are under way.
    private var walks = 0
    private var isEmptying = false

    public init(order: @escaping Order, size: @escaping (UnsafeRawPointer) -> Int, dispose: @escaping (UnsafeRawPointer) -> Void) {
        (self.order, self.size, self.dispose) = (order, size, dispose)
    }

    // MARK: Looking

    private func node(_ key: UnsafeRawPointer) -> Node? {
        var next = root
        while let node = next {
            let side = order(key, node.item, node.kind)
            if side == 0 { return node }
            next = side < 0 ? node.left : node.right
        }
        return nil
    }

    /// The item that is the same as another one. It is the tree's.
    public func find(_ key: UnsafeRawPointer) -> UnsafeRawBufferPointer? { node(key).map { UnsafeRawBufferPointer(start: $0.item, count: $0.size) } }

    /// The item at a place, from 1, in their order.
    public func item(at place: Int) -> UnsafeRawBufferPointer? {
        guard place >= 1, place <= count else { return nil }
        var left = place
        func search(_ node: Node?) -> Node? {
            guard let node else { return nil }
            if let found = search(node.left) { return found }
            left -= 1
            return left == 0 ? node : search(node.right)
        }
        return search(root).map { UnsafeRawBufferPointer(start: $0.item, count: $0.size) }
    }

    /// Tells of each item three times, until the function doesn't answer 0. An item may be removed when it is told of for the last time. The answer
    /// that ended the walk, or 0.
    public func walk(backward: Bool, _ body: (Visit) -> Int16) -> Int16 {
        // As the tree is now: an item that goes meanwhile isn't told of again.
        var visits: [(Node, Visit)] = []
        func list(_ node: Node?, _ level: Int) {
            guard let node else { return }
            func add(_ stage: Stage) { visits.append((node, Visit(item: node.item, stage: stage, kind: node.kind, level: level, balance: node.balance))) }
            add(.before)
            list(backward ? node.right : node.left, level + 1)
            add(.between)
            list(backward ? node.left : node.right, level + 1)
            add(.after)
        }
        list(root, 1)
        walks += 1
        defer {
            walks -= 1
            if walks == 0 { removed = [] }
        }
        for (node, visit) in visits where !removed.contains(ObjectIdentifier(node)) {
            let answer = body(visit)
            if answer != 0 { return answer }
        }
        return 0
    }

    /// The items that went during a walk, which the walk keeps.
    private var removed: Set<ObjectIdentifier> = []

    // MARK: Changing

    /// Adds a copy of an item.
    public func insert(_ data: UnsafeRawPointer) -> Int16 {
        guard !isEmptying else { return TreeStatus.isLocked }
        guard walks == 0 else { return TreeStatus.isWalked }
        let new = Node(copying: data, max(size(data), 0))
        var status: Int16 = 0
        func add(_ node: Node?) -> Node {
            guard let node else { return new }
            let side = order(data, node.item, node.kind)
            if side == 0 { status = TreeStatus.alreadyThere } else if side < 0 { node.left = add(node.left) } else { node.right = add(node.right) }
            return balanced(node)
        }
        root = add(root)
        if status == 0 { count += 1 }
        return status
    }

    /// Takes out the item that is the same as another one. The body sees it before the program's function disposes of what it holds.
    public func remove(_ key: UnsafeRawPointer, _ body: (UnsafeRawBufferPointer) -> Void = { _ in }) -> Int16 {
        guard !isEmptying else { return TreeStatus.isLocked }
        guard let found = node(key) else { return TreeStatus.notFound }
        body(UnsafeRawBufferPointer(start: found.item, count: found.size))
        func take(_ node: Node?) -> Node? {
            guard let node else { return nil }
            if node === found {
                guard let left = node.left else { return node.right }
                guard let right = node.right else { return left }
                // The next one in order takes its place.
                let (next, rest) = first(right)
                (next.left, next.right) = (left, rest)
                return balanced(next)
            }
            if order(key, node.item, node.kind) < 0 { node.left = take(node.left) } else { node.right = take(node.right) }
            return balanced(node)
        }
        root = take(root)
        count -= 1
        if walks > 0 { removed.insert(ObjectIdentifier(found)) }
        dispose(found.item)
        return 0
    }

    /// Takes out every item, from the first or from the last.
    public func removeAll(backward: Bool) -> Int16 {
        guard walks == 0, !isEmptying else { return TreeStatus.isLocked }
        isEmptying = true
        defer { isEmptying = false }
        _ = walk(backward: backward) { visit in
            if visit.stage == .between { dispose(visit.item) }
            return 0
        }
        root = nil
        count = 0
        return 0
    }

    /// The first node of a side, and the side without it.
    private func first(_ node: Node) -> (Node, Node?) {
        guard let left = node.left else { return (node, node.right) }
        let (found, rest) = first(left)
        node.left = rest
        return (found, balanced(node))
    }

    // MARK: Balance

    private func turnedLeft(_ node: Node) -> Node {
        let top = node.right!
        node.right = top.left
        top.left = node
        node.measure()
        top.measure()
        return top
    }

    private func turnedRight(_ node: Node) -> Node {
        let top = node.left!
        node.left = top.right
        top.right = node
        node.measure()
        top.measure()
        return top
    }

    /// The top of a side whose two sides are again at most a level apart.
    private func balanced(_ node: Node) -> Node {
        node.measure()
        if node.balance > 1 {
            if node.right!.balance < 0 { node.right = turnedRight(node.right!) }
            return turnedLeft(node)
        }
        if node.balance < -1 {
            if node.left!.balance > 0 { node.left = turnedLeft(node.left!) }
            return turnedRight(node)
        }
        return node
    }
}
