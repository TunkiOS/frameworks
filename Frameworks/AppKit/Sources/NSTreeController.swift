#if os(macOS)
import AppKitPrivate
import Foundation
import ObjectiveC

/// The keys whose values follow a tree controller's selection.
private let treeSelectionKeys = ["selectionIndexPaths", "selectionIndexPath", "selectedObjects", "selectedNodes", "selection",
                                 "canRemove"]

/// Whether the object has the key path's first key, by an accessor or an
/// instance variable, where key-value coding looks for it; a dictionary
/// has every key.
private func has(_ object: AnyObject, _ keyPath: String) -> Bool {
    let key = String(keyPath.prefix { $0 != "." })
    if object is NSDictionary || object.responds(to: NSSelectorFromString(key)) { return true }
    let cls: AnyClass = type(of: object)
    return class_getInstanceVariable(cls, key) != nil || class_getInstanceVariable(cls, "_" + key) != nil
}

@objc @implementation
extension NSTreeController {
    private var treeRoot = NSTreeNode(representedObject: nil)
    private var treeChildrenKeyPath: String?
    private var treeCountKeyPath: String?
    private var treeLeafKeyPath: String?
    private var treeSortDescriptors: [NSSortDescriptor] = []
    private var treeSelectionPaths: [[Int]] = []
    /// The selection, kept as its paths.
    private final var treeSelection: TreeSelection {
        get { TreeSelection(treeSelectionPaths) }
        set { treeSelectionPaths = newValue.paths }
    }
    private var treeAvoidsEmptySelection = true
    private var treePreservesSelection = true
    private var treeSelectsInserted = true
    private var treeAlwaysMultiple = false

    /// Makes a controller with no content.
    @objc public override init() { super.init() }

    /// Makes a controller of the objects.
    @objc(initWithContent:) public override init(content: Any?) { super.init(content: content) }

    /// Makes a controller from an archive: its key paths.
    @objc public required init?(coder: NSCoder) {
        super.init(coder: coder)
        treeChildrenKeyPath = coder.decodeObject(forKey: "NSTreeContentChildrenKey") as? String
        treeCountKeyPath = coder.decodeObject(forKey: "NSTreeContentCountKey") as? String
        treeLeafKeyPath = coder.decodeObject(forKey: "NSTreeContentLeafKey") as? String
        treeAvoidsEmptySelection = coder.decodeBool(forKey: "NSAvoidsEmptySelection")
        treePreservesSelection = coder.decodeBool(forKey: "NSPreservesSelection")
        treeSelectsInserted = coder.decodeBool(forKey: "NSSelectsInsertedObjects")
        treeAlwaysMultiple = coder.decodeBool(forKey: "NSAlwaysUsesMultipleValuesMarker")
        treeSortDescriptors = coder.decodeObject(forKey: "NSSortDescriptors") as? [NSSortDescriptor] ?? []
    }

    /// Archives the key paths.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encodePresent(treeChildrenKeyPath, forKey: "NSTreeContentChildrenKey")
        coder.encodePresent(treeCountKeyPath, forKey: "NSTreeContentCountKey")
        coder.encodePresent(treeLeafKeyPath, forKey: "NSTreeContentLeafKey")
        for (setting, key) in [(treeAvoidsEmptySelection, "NSAvoidsEmptySelection"), (treePreservesSelection, "NSPreservesSelection"),
                               (treeSelectsInserted, "NSSelectsInsertedObjects"), (treeAlwaysMultiple, "NSAlwaysUsesMultipleValuesMarker")] where setting {
            coder.encode(true, forKey: key)
        }
        if !treeSortDescriptors.isEmpty { coder.encode(treeSortDescriptors, forKey: "NSSortDescriptors") }
    }

    /// Observers of the nodes and the selection are told by the controller itself.
    @objc public override class func automaticallyNotifiesObservers(forKey key: String) -> Bool {
        key == "arrangedObjects" || treeSelectionKeys.contains(key) ? false : super.automaticallyNotifiesObservers(forKey: key)
    }

    /// Nothing depends on the content but through the nodes.
    @objc public override class func keyPathsForValuesAffectingValue(forKey key: String) -> Set<String> {
        treeSelectionKeys.contains(key) ? [] : super.keyPathsForValuesAffectingValue(forKey: key)
    }

    /// The content; setting it builds the nodes again.
    @objc public override var content: Any? {
        get { super.content }
        set {
            super.content = newValue
            build(avoidingEmpty: true)
        }
    }

    /// The top-level objects: the content's, or the children of a content
    /// object that is not a collection and has the children key.
    private var topObjects: [AnyObject] {
        switch super.content {
        case nil: return []
        case let array as NSArray: return array.map { $0 as AnyObject }
        case let set as NSSet: return set.allObjects.map { $0 as AnyObject }
        case let object?:
            let single = object as AnyObject
            if let childrenKeyPath = treeChildrenKeyPath, has(single, childrenKeyPath),
               let children = single.value(forKeyPath: childrenKeyPath) as? NSArray {
                return children.map { $0 as AnyObject }
            }
            return [single]
        }
    }

    /// Objects sorted by the controller's sort descriptors.
    private func sorted(_ objects: [AnyObject]) -> [AnyObject] {
        guard !treeSortDescriptors.isEmpty else { return objects }
        return (objects as NSArray).sortedArray(using: treeSortDescriptors).map { $0 as AnyObject }
    }

    private func isLeaf(_ object: AnyObject) -> Bool {
        guard let leafKeyPath = treeLeafKeyPath, has(object, leafKeyPath) else { return false }
        return (object.value(forKeyPath: leafKeyPath) as? NSNumber)?.boolValue ?? false
    }

    /// The children of an object, by the children key path.
    private func children(of object: AnyObject) -> [AnyObject] {
        guard !isLeaf(object), let childrenKeyPath = treeChildrenKeyPath, has(object, childrenKeyPath),
              let children = object.value(forKeyPath: childrenKeyPath) as? NSArray else { return [] }
        return children.map { $0 as AnyObject }
    }

    /// The node of an object, and those of its children below it.
    private func node(for object: AnyObject, depth: Int) -> NSTreeNode {
        let node = NSTreeNode(representedObject: object)
        guard depth < 64 else { return node }
        for child in sorted(children(of: object)) { node.insertChild(self.node(for: child, depth: depth + 1), at: Int.max) }
        return node
    }

    /// The paths of the nodes standing for the objects.
    private final func paths(of objects: Set<ObjectIdentifier>) -> [[Int]] {
        var found: [[Int]] = []
        func visit(_ node: NSTreeNode, _ path: [Int]) {
            for (index, child) in (node.children ?? []).enumerated() {
                let childPath = path + [index]
                if let object = child.representedObject, objects.contains(ObjectIdentifier(object as AnyObject)) { found.append(childPath) }
                visit(child, childPath)
            }
        }
        visit(treeRoot, [])
        return found
    }

    /// Tells observers of the keys around a change.
    private func telling(_ keys: [String], _ change: () -> Void) {
        for key in keys { willChangeValue(forKey: key) }
        change()
        for key in keys.reversed() { didChangeValue(forKey: key) }
    }

    /// Builds the nodes again, keeping the selected objects selected if the
    /// controller preserves its selection.
    private func build(avoidingEmpty: Bool) {
        let selected = Set(selectedObjects.map { ObjectIdentifier($0 as AnyObject) })
        telling(["arrangedObjects"] + treeSelectionKeys) {
            treeRoot.replaceChildren(sorted(topObjects).map { node(for: $0, depth: 0) })
            treeSelection.select(treePreservesSelection ? paths(of: selected) : [])
            if avoidingEmpty, treeAvoidsEmptySelection, treeSelection.paths.isEmpty, !(treeRoot.children ?? []).isEmpty {
                treeSelection.select([[0]])
            }
        }
    }

    /// Builds the nodes again from the content.
    @objc func rearrangeObjects() { build(avoidingEmpty: false) }

    /// The node above the top-level nodes, the same object for the controller's life.
    @objc var arrangedObjects: NSTreeNode { treeRoot }

    /// The key path of an object's children.
    @objc var childrenKeyPath: String? {
        get { treeChildrenKeyPath }
        set {
            treeChildrenKeyPath = newValue
            rearrangeObjects()
        }
    }

    /// The key path of an object's number of children.
    @objc var countKeyPath: String? {
        get { treeCountKeyPath }
        set { treeCountKeyPath = newValue }
    }

    /// The key path saying whether an object has no children.
    @objc var leafKeyPath: String? {
        get { treeLeafKeyPath }
        set {
            treeLeafKeyPath = newValue
            rearrangeObjects()
        }
    }

    /// The order of each node's children; setting it builds the nodes again.
    @objc var sortDescriptors: [NSSortDescriptor] {
        get { treeSortDescriptors }
        set {
            treeSortDescriptors = newValue
            rearrangeObjects()
        }
    }

    /// Runs the change on the next pass of the run loop, as the action methods do.
    private func later(_ change: @escaping (NSTreeController) -> Void) {
        RunLoop.current.perform(inModes: [.common]) { [weak self] in
            guard let self else { return }
            change(self)
        }
    }

    /// Adds a new object at the end of the top level.
    @objc(add:) public override func add(_ sender: Any?) {
        later { $0.insert($0.newObject(), atArrangedObjectIndexPath: IndexPath(index: $0.treeRoot.children?.count ?? 0)) }
    }

    /// Inserts a new object at the selected path, or at the end of the top level.
    @objc(insert:) func insert(_ sender: Any?) {
        later { controller in
            let path = controller.selectionIndexPath ?? IndexPath(index: controller.treeRoot.children?.count ?? 0)
            controller.insert(controller.newObject(), atArrangedObjectIndexPath: path)
        }
    }

    /// Inserts a new object as the first child of the selected node.
    @objc(insertChild:) func insertChild(_ sender: Any?) {
        later { controller in
            guard let path = controller.selectionIndexPath else { return }
            controller.insert(controller.newObject(), atArrangedObjectIndexPath: path.appending(0))
        }
    }

    /// Adds a new object as the last child of the selected node.
    @objc(addChild:) func addChild(_ sender: Any?) {
        later { controller in
            guard let path = controller.selectionIndexPath, let node = controller.treeRoot.descendant(at: path) else { return }
            controller.insert(controller.newObject(), atArrangedObjectIndexPath: path.appending(node.children?.count ?? 0))
        }
    }

    /// Whether objects can be inserted: when the controller is editable.
    @objc var canInsert: Bool { isEditable }
    /// Whether children can be inserted: when the controller is editable.
    @objc var canInsertChild: Bool { isEditable }
    /// Whether children can be added: when the controller is editable.
    @objc var canAddChild: Bool { isEditable }

    /// Adds the object at the end of the top level.
    @objc(addObject:) public override func addObject(_ object: Any) {
        insert(object, atArrangedObjectIndexPath: IndexPath(index: treeRoot.children?.count ?? 0))
    }

    /// Takes every node of the object out of the tree.
    @objc(removeObject:) public override func removeObject(_ object: Any) {
        let paths = self.paths(of: [ObjectIdentifier(object as AnyObject)]).map(IndexPath.init(indexes:))
        removeObjects(atArrangedObjectIndexPaths: paths)
    }

    /// Puts the object in the model, at the end of its parent's children (or
    /// of the content), and its node at the index path.
    /// QUIRK: the model object goes at the end of its parent's children while its node goes at the index path; observed on macOS 27.0.1 with NSTreeController's -insertObject:atArrangedObjectIndexPath:, pinned by BindingTests.
    @objc(insertObject:atArrangedObjectIndexPath:) func insert(_ object: Any?, atArrangedObjectIndexPath indexPath: IndexPath) {
        guard let object, let index = indexPath.last, let parent = treeRoot.descendant(at: indexPath.dropLast()) else { return }
        let model = object as AnyObject
        if indexPath.count == 1 {
            appendTopLevel(model)
        } else if let childrenKeyPath = treeChildrenKeyPath, let owner = parent.representedObject as? NSObject {
            owner.mutableArrayValue(forKeyPath: childrenKeyPath).add(model)
        }
        let made = node(for: model, depth: indexPath.count - 1)
        telling(["arrangedObjects"] + treeSelectionKeys) {
            parent.insertChild(made, at: index)
            treeSelection.insert(at: made.indexPath.map { $0 }, selectingInserted: treeSelectsInserted)
        }
    }

    /// Adds a top-level object to the content, without building the nodes again.
    private func appendTopLevel(_ object: AnyObject) {
        willChangeValue(forKey: "content")
        switch super.content {
        case nil, is NSArray, is NSSet:
            super.content = NSMutableArray(array: topObjects + [object])
        case let single?:
            if let childrenKeyPath = treeChildrenKeyPath, let owner = single as? NSObject {
                owner.mutableArrayValue(forKeyPath: childrenKeyPath).add(object)
            }
        }
        didChangeValue(forKey: "content")
    }

    /// Puts the objects in at the index paths, in order.
    @objc(insertObjects:atArrangedObjectIndexPaths:) func insert(_ objects: [Any], atArrangedObjectIndexPaths indexPaths: [IndexPath]) {
        for (object, path) in zip(objects, indexPaths) { insert(object, atArrangedObjectIndexPath: path) }
    }

    /// Takes the object at the index path, and its node, out of the tree.
    @objc(removeObjectAtArrangedObjectIndexPath:) func removeObject(atArrangedObjectIndexPath indexPath: IndexPath) {
        guard let index = indexPath.last, let parent = treeRoot.descendant(at: indexPath.dropLast()),
              let node = treeRoot.descendant(at: indexPath), let object = node.representedObject else { return }
        let model = object as AnyObject
        if indexPath.count == 1 {
            willChangeValue(forKey: "content")
            switch super.content {
            case nil, is NSArray, is NSSet:
                super.content = NSMutableArray(array: topObjects.filter { $0 !== model })
            case let single?:
                if let childrenKeyPath = treeChildrenKeyPath, let owner = single as? NSObject {
                    owner.mutableArrayValue(forKeyPath: childrenKeyPath).removeObject(identicalTo: model)
                }
            }
            didChangeValue(forKey: "content")
        } else if let childrenKeyPath = treeChildrenKeyPath, let owner = parent.representedObject as? NSObject {
            owner.mutableArrayValue(forKeyPath: childrenKeyPath).removeObject(identicalTo: model)
        }
        telling(["arrangedObjects"] + treeSelectionKeys) {
            parent.removeChild(at: index)
            treeSelection.remove(at: indexPath.map { $0 }, avoiding: treeAvoidsEmptySelection) { [treeRoot] path in
                treeRoot.descendant(at: IndexPath(indexes: path)) != nil
            }
        }
    }

    /// Takes the objects at the index paths out, the last first.
    @objc(removeObjectsAtArrangedObjectIndexPaths:) func removeObjects(atArrangedObjectIndexPaths indexPaths: [IndexPath]) {
        let ordered = indexPaths.map { $0.map { $0 } }.sorted(by: TreeSelection.precedes).reversed()
        for path in ordered { removeObject(atArrangedObjectIndexPath: IndexPath(indexes: path)) }
    }

    /// Removes the selected objects at once.
    @objc(remove:) public override func remove(_ sender: Any?) {
        removeObjects(atArrangedObjectIndexPaths: selectionIndexPaths)
    }

    /// Makes a new object the content's only object.
    @objc public override func prepareContent() { content = NSMutableArray(object: newObject()) }

    /// Whether new content selects its first node; yes by default.
    @objc var avoidsEmptySelection: Bool {
        get { treeAvoidsEmptySelection }
        set { treeAvoidsEmptySelection = newValue }
    }

    /// Whether building the nodes again keeps the selected objects; yes by default.
    @objc var preservesSelection: Bool {
        get { treePreservesSelection }
        set { treePreservesSelection = newValue }
    }

    /// Whether inserted objects become the selection; yes by default.
    @objc var selectsInsertedObjects: Bool {
        get { treeSelectsInserted }
        set { treeSelectsInserted = newValue }
    }

    /// Whether several equal values still read as several.
    @objc var alwaysUsesMultipleValuesMarker: Bool {
        get { treeAlwaysMultiple }
        set { treeAlwaysMultiple = newValue }
    }

    /// Changes the selection, observers hearing of it.
    private final func changeSelection(_ change: (inout TreeSelection) -> Void) {
        var next = treeSelection
        change(&next)
        next.select(next.paths.filter { treeRoot.descendant(at: IndexPath(indexes: $0)) != nil })
        guard next != treeSelection else { return }
        telling(treeSelectionKeys) { treeSelection = next }
    }

    /// Selects the nodes at the index paths that exist.
    @objc(setSelectionIndexPaths:) func setSelectionIndexPaths(_ indexPaths: [IndexPath]) -> Bool {
        changeSelection { $0.select(indexPaths.map { $0.map { $0 } }) }
        return true
    }

    /// The selected index paths, in tree order.
    @objc var selectionIndexPaths: [IndexPath] { treeSelection.paths.map(IndexPath.init(indexes:)) }

    /// Selects the node at the path alone, or nothing.
    @objc(setSelectionIndexPath:) func setSelectionIndexPath(_ indexPath: IndexPath?) -> Bool {
        setSelectionIndexPaths(indexPath.map { [$0] } ?? [])
    }

    /// The first selected index path.
    @objc var selectionIndexPath: IndexPath? { selectionIndexPaths.first }

    /// Adds the paths to the selection.
    @objc(addSelectionIndexPaths:) func addSelectionIndexPaths(_ indexPaths: [IndexPath]) -> Bool {
        changeSelection { $0.add(indexPaths.map { $0.map { $0 } }) }
        return true
    }

    /// Takes the paths out of the selection.
    @objc(removeSelectionIndexPaths:) func removeSelectionIndexPaths(_ indexPaths: [IndexPath]) -> Bool {
        changeSelection { $0.remove(indexPaths.map { $0.map { $0 } }) }
        return true
    }

    /// The selected nodes.
    @objc var selectedNodes: [NSTreeNode] { selectionIndexPaths.compactMap { treeRoot.descendant(at: $0) } }

    /// The objects of the selected nodes.
    @objc public override var selectedObjects: [Any] { selectedNodes.compactMap(\.representedObject) }

    /// Whether there is a selection to remove.
    @objc public override var canRemove: Bool { isEditable && !treeSelection.paths.isEmpty }

    /// Moves the node's object to the index path.
    @objc(moveNode:toIndexPath:) func move(_ node: NSTreeNode, to indexPath: IndexPath) {
        move([node], to: indexPath)
    }

    /// Moves the nodes' objects, in order, to start at the index path.
    @objc(moveNodes:toIndexPath:) func move(_ nodes: [NSTreeNode], to startingIndexPath: IndexPath) {
        guard let start = startingIndexPath.last else { return }
        let parentPath = startingIndexPath.dropLast()
        let objects = nodes.compactMap(\.representedObject)
        removeObjects(atArrangedObjectIndexPaths: nodes.map(\.indexPath))
        for (offset, object) in objects.enumerated() {
            insert(object, atArrangedObjectIndexPath: parentPath.appending(start + offset))
        }
    }

    /// The children key path, the same for every node.
    @objc(childrenKeyPathForNode:) func childrenKeyPath(for node: NSTreeNode) -> String? { treeChildrenKeyPath }
    /// The count key path, the same for every node.
    @objc(countKeyPathForNode:) func countKeyPath(for node: NSTreeNode) -> String? { treeCountKeyPath }
    /// The leaf key path, the same for every node.
    @objc(leafKeyPathForNode:) func leafKeyPath(for node: NSTreeNode) -> String? { treeLeafKeyPath }
}
#endif
