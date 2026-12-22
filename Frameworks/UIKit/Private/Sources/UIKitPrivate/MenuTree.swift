/// What a menu builder finds an element by: a menu's identifier, an
/// action's identifier, or a command's action and property list.
public enum MenuKey: Hashable {
    /// A menu, by identifier.
    case menu(String)
    /// An action, by identifier.
    case action(String)
    /// A command, by its action's name and its property list.
    case command(String, AnyHashable?)
    /// An element nothing can look up.
    case other
}

/// One element of a menu tree: the element itself, its key, and, for a
/// menu, its children.
public struct MenuNode<Element> {
    /// The element this node stands for.
    public var element: Element
    /// What the element is found by.
    public var key: MenuKey
    /// A menu's children; nil for any other element.
    public var children: [MenuNode]?

    /// Makes a node.
    public init(element: Element, key: MenuKey, children: [MenuNode]? = nil) {
        self.element = element
        self.key = key
        self.children = children
    }
}

/// A tree of menu elements that a menu builder edits: it finds elements by
/// key anywhere below the root, and replaces, inserts and removes them.
/// Every edit reports whether it found what it was given; one that did not
/// changes nothing.
public struct MenuTree<Element> {
    /// The root menu.
    public var root: MenuNode<Element>

    /// Makes a tree from its root.
    public init(root: MenuNode<Element>) {
        self.root = root
    }

    /// The positions leading from the root to the first element with the
    /// key, in depth-first order; empty for the root itself.
    public func path(to key: MenuKey) -> [Int]? {
        if root.key == key { return [] }
        return Self.search(root, for: key)
    }

    private static func search(_ node: MenuNode<Element>, for key: MenuKey) -> [Int]? {
        guard let children = node.children else { return nil }
        for (index, child) in children.enumerated() {
            if child.key == key { return [index] }
            if let rest = search(child, for: key) { return [index] + rest }
        }
        return nil
    }

    /// The node with the key, if the tree has one.
    public func node(for key: MenuKey) -> MenuNode<Element>? {
        guard let path = path(to: key) else { return nil }
        return node(at: path)
    }

    /// The node at a path.
    public func node(at path: [Int]) -> MenuNode<Element> {
        var node = root
        for index in path { node = node.children![index] }
        return node
    }

    private mutating func update(at path: [Int], _ body: (inout MenuNode<Element>) -> Void) {
        func walk(_ node: inout MenuNode<Element>, _ rest: ArraySlice<Int>) {
            guard let first = rest.first else { return body(&node) }
            walk(&node.children![first], rest.dropFirst())
        }
        walk(&root, path[...])
    }

    /// Puts the nodes where the element with the key was. The root can only
    /// be replaced by a single menu.
    @discardableResult
    public mutating func replace(_ key: MenuKey, with nodes: [MenuNode<Element>]) -> Bool {
        guard let path = path(to: key) else { return false }
        guard let index = path.last else {
            guard nodes.count == 1, nodes[0].children != nil else { return false }
            root = nodes[0]
            return true
        }
        update(at: path.dropLast()) { $0.children!.replaceSubrange(index...index, with: nodes) }
        return true
    }

    /// Gives the menu with the identifier the children the transform makes
    /// from its current ones.
    @discardableResult
    public mutating func replaceChildren(ofMenu identifier: String, _ transform: ([MenuNode<Element>]) -> [MenuNode<Element>]) -> Bool {
        guard let path = path(to: .menu(identifier)) else { return false }
        update(at: path) { $0.children = transform($0.children ?? []) }
        return true
    }

    /// Puts the nodes just before the element with the key, among its
    /// siblings; the root has no siblings.
    @discardableResult
    public mutating func insert(_ nodes: [MenuNode<Element>], before key: MenuKey) -> Bool {
        insertBeside(key, nodes, offset: 0)
    }

    /// Puts the nodes just after the element with the key, among its
    /// siblings; the root has no siblings.
    @discardableResult
    public mutating func insert(_ nodes: [MenuNode<Element>], after key: MenuKey) -> Bool {
        insertBeside(key, nodes, offset: 1)
    }

    private mutating func insertBeside(_ key: MenuKey, _ nodes: [MenuNode<Element>], offset: Int) -> Bool {
        guard let path = path(to: key), let index = path.last else { return false }
        update(at: path.dropLast()) { $0.children!.insert(contentsOf: nodes, at: index + offset) }
        return true
    }

    /// Puts the nodes first among the children of the menu with the
    /// identifier.
    @discardableResult
    public mutating func insert(_ nodes: [MenuNode<Element>], atStartOfMenu identifier: String) -> Bool {
        replaceChildren(ofMenu: identifier) { nodes + $0 }
    }

    /// Puts the nodes last among the children of the menu with the
    /// identifier.
    @discardableResult
    public mutating func insert(_ nodes: [MenuNode<Element>], atEndOfMenu identifier: String) -> Bool {
        replaceChildren(ofMenu: identifier) { $0 + nodes }
    }

    /// Takes the element with the key out of the tree; the root stays.
    @discardableResult
    public mutating func remove(_ key: MenuKey) -> Bool {
        guard let path = path(to: key), let index = path.last else { return false }
        update(at: path.dropLast()) { $0.children!.remove(at: index) }
        return true
    }
}
