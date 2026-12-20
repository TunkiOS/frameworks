import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKNode {
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(nodeWithFileNamed:) convenience init?(fileNamed filename: String) { self.init() }
    @objc(nodeWithFileNamed:securelyWithClasses:andError:) convenience init(fileNamed filename: String, securelyWithClasses classes: Set<AnyHashable>) throws { self.init() }
    var frame: CGRect { .zero }
    @objc(calculateAccumulatedFrame) func calculateAccumulatedFrame() -> CGRect { .zero }
    var position: CGPoint = .zero
    var zPosition: CGFloat = 0
    var zRotation: CGFloat = 0
    var xScale: CGFloat = 1
    var yScale: CGFloat = 1
    var speed: CGFloat = 1
    var alpha: CGFloat = 1
    @nonobjc private var _isPaused: Bool = false
    @objc(paused) var isPaused: Bool { @objc(isPaused) get { _isPaused } @objc(setPaused:) set { _isPaused = newValue } }
    @nonobjc private var _isHidden: Bool = false
    @objc(hidden) var isHidden: Bool { @objc(isHidden) get { _isHidden } @objc(setHidden:) set { _isHidden = newValue } }
    @nonobjc private var _isUserInteractionEnabled: Bool = false
    @objc(userInteractionEnabled) var isUserInteractionEnabled: Bool { @objc(isUserInteractionEnabled) get { _isUserInteractionEnabled } @objc(setUserInteractionEnabled:) set { _isUserInteractionEnabled = newValue } }
    var parent: SKNode? { nil }
    var children: [SKNode] { [] }
    var name: String? = nil
    var scene: SKScene? { nil }
    var physicsBody: SKPhysicsBody? = nil
    var userData: NSMutableDictionary? = nil
    var reachConstraints: SKReachConstraints? = nil
    var constraints: [SKConstraint]? = nil
    var attributeValues: [String : SKAttributeValue] = [:]
    @objc(valueForAttributeNamed:) func value(forAttributeNamed key: String) -> SKAttributeValue? { nil }
    @objc(setValue:forAttributeNamed:) func setValue(_ value: SKAttributeValue, forAttribute key: String) {}
    @objc(setScale:) func setScale(_ scale: CGFloat) {}
    @objc(addChild:) func addChild(_ node: SKNode) {}
    @objc(insertChild:atIndex:) func insertChild(_ node: SKNode, at index: Int) {}
    @objc(removeChildrenInArray:) func removeChildren(in nodes: [SKNode]) {}
    @objc(removeAllChildren) func removeAllChildren() {}
    @objc(removeFromParent) func removeFromParent() {}
    @objc(moveToParent:) func move(toParent parent: SKNode) {}
    @objc(childNodeWithName:) func childNode(withName name: String) -> SKNode? { nil }
    @objc(enumerateChildNodesWithName:usingBlock:) func enumerateChildNodes(withName name: String, using block: @escaping (SKNode, UnsafeMutablePointer<ObjCBool>) -> Void) {}
    subscript(name: String) -> [SKNode] { [] }
    @objc(inParentHierarchy:) func inParentHierarchy(_ parent: SKNode) -> Bool { false }
    @objc(runAction:) func run(_ action: SKAction) {}
    @objc(runAction:completion:) func run(_ action: SKAction, completion block: @escaping () -> Void) {}
    @objc(runAction:withKey:) func run(_ action: SKAction, withKey key: String) {}
    @objc(hasActions) func hasActions() -> Bool { false }
    @objc(actionForKey:) func action(forKey key: String) -> SKAction? { nil }
    @objc(removeActionForKey:) func removeAction(forKey key: String) {}
    @objc(removeAllActions) func removeAllActions() {}
    @objc(containsPoint:) func contains(_ p: CGPoint) -> Bool { false }
    @objc(nodeAtPoint:) func atPoint(_ p: CGPoint) -> SKNode { self }
    @objc(nodesAtPoint:) func nodes(at p: CGPoint) -> [SKNode] { [] }
    @objc(convertPoint:fromNode:) func convert(_ point: CGPoint, from node: SKNode) -> CGPoint { .zero }
    @objc(convertPoint:toNode:) func convert(_ point: CGPoint, to node: SKNode) -> CGPoint { .zero }
    @objc(intersectsNode:) func intersects(_ node: SKNode) -> Bool { false }
    @objc(isEqualToNode:) func isEqual(to node: SKNode) -> Bool { false }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }
#if os(macOS) && !targetEnvironment(macCatalyst)
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) { super.encode(with: coder) }
#endif
#if (os(iOS) && !targetEnvironment(macCatalyst)) || (targetEnvironment(macCatalyst))
    var focusBehavior: SKNodeFocusBehavior = SKNodeFocusBehavior(rawValue: 0)!
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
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
