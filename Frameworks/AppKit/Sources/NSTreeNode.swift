#if os(macOS)
import Foundation

/// A node's children as a mutable array: nodes put in take the node as
/// their parent, and nodes taken out lose it.
final class TreeNodeChildren: NSMutableArray {
    private weak var node: NSTreeNode?

    init(node: NSTreeNode) {
        self.node = node
        super.init()
    }

    override init() { super.init() }

    required init?(coder: NSCoder) { nil }

    override init(capacity numItems: Int) { super.init() }

    override var count: Int { node?.children?.count ?? 0 }

    override func object(at index: Int) -> Any { node!.children![index] }

    override func insert(_ anObject: Any, at index: Int) {
        guard let child = anObject as? NSTreeNode else { return }
        node?.insertChild(child, at: index)
    }

    override func removeObject(at index: Int) { node?.removeChild(at: index) }

    override func add(_ anObject: Any) { insert(anObject, at: count) }

    override func removeLastObject() { if count > 0 { removeObject(at: count - 1) } }

    override func replaceObject(at index: Int, with anObject: Any) {
        removeObject(at: index)
        insert(anObject, at: index)
    }
}

@objc @implementation
extension NSTreeNode {
    private var nodeRepresented: Any?
    private weak var nodeParent: NSTreeNode?
    private var nodeChildren: [NSTreeNode] = []

    /// A node standing for the object.
    @objc(treeNodeWithRepresentedObject:) class func treeNode(representedObject modelObject: Any?) -> Self {
        let node = (self as NSObject.Type).init() as! Self
        node.nodeRepresented = modelObject
        return node
    }

    /// Makes a node standing for nothing.
    @objc override init() { super.init() }

    /// Makes a node standing for the object.
    @objc(initWithRepresentedObject:) init(representedObject modelObject: Any?) {
        nodeRepresented = modelObject
        super.init()
    }

    /// Keys a node does not have are its represented object's, so that a
    /// view whose object value is a node can bind to its object's keys.
    @objc public override func value(forUndefinedKey key: String) -> Any? {
        guard let nodeRepresented else { return nil }
        return (nodeRepresented as AnyObject).value(forKey: key)
    }

    /// The object the node stands for.
    @objc var representedObject: Any? { nodeRepresented }

    /// The node's index in each of its ancestors, from the top.
    @objc var indexPath: IndexPath {
        var indexes: [Int] = []
        var node: NSTreeNode = self
        while let parent = node.nodeParent, let index = parent.nodeChildren.firstIndex(where: { $0 === node }) {
            indexes.insert(index, at: 0)
            node = parent
        }
        return IndexPath(indexes: indexes)
    }

    /// Whether the node has no children.
    @objc(leaf) var isLeaf: Bool {
        @objc(isLeaf) get { nodeChildren.isEmpty }
    }

    /// The children.
    @objc(childNodes) var children: [NSTreeNode]? { nodeChildren }

    /// The children as an array that keeps the parents right as it changes.
    @objc(mutableChildNodes) var mutableChildren: NSMutableArray { TreeNodeChildren(node: self) }

    /// The node at the path below this one.
    @objc(descendantNodeAtIndexPath:) func descendant(at indexPath: IndexPath) -> NSTreeNode? {
        var node: NSTreeNode = self
        for index in indexPath {
            guard node.nodeChildren.indices.contains(index) else { return nil }
            node = node.nodeChildren[index]
        }
        return node
    }

    /// The parent.
    @objc(parentNode) weak var parent: NSTreeNode? { nodeParent }

    /// Sorts the children by the descriptors, read from the nodes, and their children too if asked.
    @objc(sortWithSortDescriptors:recursively:) func sort(with sortDescriptors: [NSSortDescriptor], recursively: Bool) {
        if !sortDescriptors.isEmpty {
            nodeChildren = (nodeChildren as NSArray).sortedArray(using: sortDescriptors) as? [NSTreeNode] ?? nodeChildren
        }
        if recursively {
            for child in nodeChildren { child.sort(with: sortDescriptors, recursively: true) }
        }
    }

    /// Puts the child at the index, taking it from its old parent.
    @nonobjc final func insertChild(_ child: NSTreeNode, at index: Int) {
        child.nodeParent?.nodeChildren.removeAll { $0 === child }
        nodeChildren.insert(child, at: max(0, min(index, nodeChildren.count)))
        child.nodeParent = self
    }

    /// Takes the child at the index out.
    @nonobjc final func removeChild(at index: Int) {
        guard nodeChildren.indices.contains(index) else { return }
        nodeChildren.remove(at: index).nodeParent = nil
    }

    /// Replaces the children.
    @nonobjc final func replaceChildren(_ nodes: [NSTreeNode]) {
        for child in nodeChildren { child.nodeParent = nil }
        nodeChildren = []
        for node in nodes { insertChild(node, at: nodeChildren.count) }
    }
}
#endif
