import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
import SpriteCore
import SpriteGraph
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKNode {
    /// The engine node that holds this node's state.
    @nonobjc final var engineNode: SpriteGraph.Node = SpriteGraph.Node()
    /// The actions the node was told to run, for its archive: the engine keeps only their engine forms.
    @nonobjc final fileprivate var actionRecords: [SKActionRecord] = []
    @objc(init) public required override init() { super.init(); engineNode.retainedOwner = self }
    /// Reads the node from an archive: its place and look, children, body, limits, user data and running actions.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        engineNode.retainedOwner = self
        installEngineNode()
        readArchive(coder)
    }
    @objc(nodeWithFileNamed:) convenience init?(fileNamed filename: String) { self.init() }
    @objc(nodeWithFileNamed:securelyWithClasses:andError:) convenience init(fileNamed filename: String, securelyWithClasses classes: Set<AnyHashable>) throws { self.init() }
    var frame: CGRect { CGRect(engineNode.frame) }
    @objc(calculateAccumulatedFrame) func calculateAccumulatedFrame() -> CGRect { CGRect(engineNode.calculateAccumulatedFrame()) }
    var position: CGPoint { get { CGPoint(engineNode.position) } set { engineNode.position = newValue.vector } }
    var zPosition: CGFloat { get { CGFloat(engineNode.zPosition) } set { engineNode.zPosition = Float(newValue) } }
    var zRotation: CGFloat { get { CGFloat(engineNode.zRotation) } set { engineNode.zRotation = Float(newValue) } }
    var xScale: CGFloat { get { CGFloat(engineNode.xScale) } set { engineNode.xScale = Float(newValue) } }
    var yScale: CGFloat { get { CGFloat(engineNode.yScale) } set { engineNode.yScale = Float(newValue) } }
    var speed: CGFloat { get { CGFloat(engineNode.speed) } set { engineNode.speed = Float(newValue) } }
    var alpha: CGFloat { get { CGFloat(engineNode.alpha) } set { engineNode.alpha = Float(newValue) } }
    @objc(paused) var isPaused: Bool { @objc(isPaused) get { engineNode.isPaused } @objc(setPaused:) set { engineNode.isPaused = newValue } }
    @objc(hidden) var isHidden: Bool { @objc(isHidden) get { engineNode.isHidden } @objc(setHidden:) set { engineNode.isHidden = newValue } }
    @objc(userInteractionEnabled) var isUserInteractionEnabled: Bool { @objc(isUserInteractionEnabled) get { engineNode.isUserInteractionEnabled } @objc(setUserInteractionEnabled:) set { engineNode.isUserInteractionEnabled = newValue } }
    var parent: SKNode? { engineNode.parent?.owner as? SKNode }
    var children: [SKNode] { engineNode.children.compactMap { $0.owner as? SKNode } }
    var name: String? { get { engineNode.name } set { engineNode.name = newValue } }
    var scene: SKScene? { engineNode.scene?.owner as? SKScene }
    var physicsBody: SKPhysicsBody? { get { linkedPhysicsBody } set { linkedPhysicsBody = newValue } }
    @nonobjc final private var userDataStore: NSMutableDictionary? = nil
    /// App-defined values kept with the node, shared with the engine node.
    var userData: NSMutableDictionary? {
        get {
            // Values the node was loaded with appear the first time they are asked for.
            if userDataStore == nil, let loaded = engineNode.userData { userDataStore = SKUserDataBridge.dictionary(from: loaded) }
            if let store = userDataStore { engineNode.userData = SKUserDataBridge.engine(from: store) }
            return userDataStore
        }
        set {
            userDataStore = newValue
            engineNode.userData = newValue.map { SKUserDataBridge.engine(from: $0) }
        }
    }
    var reachConstraints: SKReachConstraints? { get { linkedReachConstraints } set { linkedReachConstraints = newValue } }
    var constraints: [SKConstraint]? { get { linkedConstraints } set { linkedConstraints = newValue } }
    var attributeValues: [String : SKAttributeValue] = [:]
    @objc(valueForAttributeNamed:) func value(forAttributeNamed key: String) -> SKAttributeValue? { attributeValues[key] }
    @objc(setValue:forAttributeNamed:) func setValue(_ value: SKAttributeValue, forAttribute key: String) { attributeValues[key] = value }
    @objc(setScale:) func setScale(_ scale: CGFloat) { engineNode.xScale = Float(scale); engineNode.yScale = Float(scale) }
    @objc(addChild:) func addChild(_ node: SKNode) {
        if node.parent != nil { NSException(name: .invalidArgumentException, reason: "Attemped to add a SKNode which already has a parent", userInfo: nil).raise() }
        engineNode.addChild(node.engineNode)
    }
    @objc(insertChild:atIndex:) func insertChild(_ node: SKNode, at index: Int) {
        if node.parent != nil { NSException(name: .invalidArgumentException, reason: "Attemped to add a SKNode which already has a parent", userInfo: nil).raise() }
        engineNode.insertChild(node.engineNode, at: min(max(index, 0), engineNode.children.count))
    }
    @objc(removeChildrenInArray:) func removeChildren(in nodes: [SKNode]) { for node in nodes where node.parent === self { node.engineNode.removeFromParent() } }
    @objc(removeAllChildren) func removeAllChildren() { engineNode.removeAllChildren() }
    @objc(removeFromParent) func removeFromParent() { engineNode.removeFromParent() }
    @objc(moveToParent:) func move(toParent parent: SKNode) { engineNode.move(toParent: parent.engineNode) }
    @objc(childNodeWithName:) func childNode(withName name: String) -> SKNode? { engineNode.childNode(withName: name)?.owner as? SKNode }
    @objc(enumerateChildNodesWithName:usingBlock:) func enumerateChildNodes(withName name: String, using block: @escaping (SKNode, UnsafeMutablePointer<ObjCBool>) -> Void) {
        var stop = ObjCBool(false)
        for node in engineNode.nodes(matching: name) {
            guard let wrapper = node.owner as? SKNode else { continue }
            block(wrapper, &stop)
            if stop.boolValue { break }
        }
    }
    subscript(name: String) -> [SKNode] { engineNode.nodes(matching: name).compactMap { $0.owner as? SKNode } }
    @objc(inParentHierarchy:) func inParentHierarchy(_ parent: SKNode) -> Bool { self === parent || engineNode.isDescendant(of: parent.engineNode) }
    @objc(runAction:) func run(_ action: SKAction) {
        let record = record(action, key: nil)
        engineNode.run(action.engineAction, completion: { record.isFinished = true })
    }
    @objc(runAction:completion:) func run(_ action: SKAction, completion block: @escaping () -> Void) {
        nonisolated(unsafe) let done = block
        let record = record(action, key: nil)
        engineNode.run(action.engineAction, completion: { record.isFinished = true; done() })
    }
    @objc(runAction:withKey:) func run(_ action: SKAction, withKey key: String) {
        let record = record(action, key: key)
        engineNode.run(action.engineAction, withKey: key, completion: { record.isFinished = true })
    }
    @objc(hasActions) func hasActions() -> Bool { engineNode.hasActions }
    @objc(actionForKey:) func action(forKey key: String) -> SKAction? { engineNode.action(forKey: key).map { SKAction.wrap(.plain, $0) } }
    @objc(removeActionForKey:) func removeAction(forKey key: String) {
        actionRecords.removeAll { $0.key == key }
        engineNode.removeAction(forKey: key)
    }
    @objc(removeAllActions) func removeAllActions() {
        actionRecords = []
        engineNode.removeAllActions()
    }
    @objc(containsPoint:) func contains(_ p: CGPoint) -> Bool { engineNode.contains(p.vector) }
    @objc(nodeAtPoint:) func atPoint(_ p: CGPoint) -> SKNode { engineNode.atPoint(p.vector).owner as? SKNode ?? self }
    @objc(nodesAtPoint:) func nodes(at p: CGPoint) -> [SKNode] { engineNode.nodes(at: p.vector).compactMap { $0.owner as? SKNode } }
    @objc(convertPoint:fromNode:) func convert(_ point: CGPoint, from node: SKNode) -> CGPoint { CGPoint(engineNode.convert(point.vector, from: node.engineNode)) }
    @objc(convertPoint:toNode:) func convert(_ point: CGPoint, to node: SKNode) -> CGPoint { CGPoint(engineNode.convert(point.vector, to: node.engineNode)) }
    @objc(intersectsNode:) func intersects(_ node: SKNode) -> Bool { engineNode.intersects(node.engineNode) }
    @objc(isEqualToNode:) func isEqual(to node: SKNode) -> Bool { self === node }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }
#if os(macOS) && !targetEnvironment(macCatalyst)
    /// Writes the node and all below it.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeArchive(coder)
    }
#endif
#if (os(iOS) && !targetEnvironment(macCatalyst)) || (targetEnvironment(macCatalyst))
    var focusBehavior: SKNodeFocusBehavior = SKNodeFocusBehavior(rawValue: 0)!
    /// Writes the node and all below it.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) { writeArchive(coder) }
    var canBecomeFocused: Bool { false }
    var preferredFocusEnvironments: [any UIFocusEnvironment] { [] }
    weak var parentFocusEnvironment: (any UIFocusEnvironment)? = nil
    var focusItemContainer: (any UIFocusItemContainer)? { nil }
    var coordinateSpace: any UICoordinateSpace { self }
    var bounds: CGRect { .zero }
    func setNeedsFocusUpdate() {}
    func updateFocusIfNeeded() {}
    @objc(shouldUpdateFocusInContext:) func shouldUpdateFocus(in context: UIFocusUpdateContext) -> Bool { false }
    @objc(didUpdateFocusInContext:withAnimationCoordinator:) func didUpdateFocus(in context: UIFocusUpdateContext, with coordinator: UIFocusAnimationCoordinator) {}
    @objc(focusItemsInRect:) func focusItems(in rect: CGRect) -> [any UIFocusItem] { [] }
    @objc(convertPoint:toCoordinateSpace:) func convert(_ point: CGPoint, to coordinateSpace: any UICoordinateSpace) -> CGPoint { point }
    @objc(convertPoint:fromCoordinateSpace:) func convert(_ point: CGPoint, from coordinateSpace: any UICoordinateSpace) -> CGPoint { point }
    @objc(convertRect:toCoordinateSpace:) func convert(_ rect: CGRect, to coordinateSpace: any UICoordinateSpace) -> CGRect { rect }
    @objc(convertRect:fromCoordinateSpace:) func convert(_ rect: CGRect, from coordinateSpace: any UICoordinateSpace) -> CGRect { rect }
#endif
}

/// An action a node was told to run.
final class SKActionRecord: @unchecked Sendable {
    let action: SKAction
    let key: String?
    var isFinished = false

    init(_ action: SKAction, key: String?) {
        self.action = action
        self.key = key
    }
}

extension SKNode {
    /// The actions still running, in the order they were started, with their keys.
    @nonobjc final var runningActions: [(action: SKAction, key: String?)] {
        actionRecords.filter { !$0.isFinished }.map { ($0.action, $0.key) }
    }

    /// Remembers an action about to run. One with a key takes the place of the last with that key.
    @nonobjc final fileprivate func record(_ action: SKAction, key: String?) -> SKActionRecord {
        actionRecords.removeAll { $0.isFinished || (key != nil && $0.key == key) }
        let record = SKActionRecord(action, key: key)
        actionRecords.append(record)
        return record
    }
}
