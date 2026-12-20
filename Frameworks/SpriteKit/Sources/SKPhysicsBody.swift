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
extension SKPhysicsBody {
    @objc(bodyWithCircleOfRadius:) convenience init(circleOfRadius r: CGFloat) { self.init() }
    @objc(bodyWithCircleOfRadius:center:) convenience init(circleOfRadius r: CGFloat, center: CGPoint) { self.init() }
    @objc(bodyWithRectangleOfSize:) convenience init(rectangleOf s: CGSize) { self.init() }
    @objc(bodyWithRectangleOfSize:center:) convenience init(rectangleOf s: CGSize, center: CGPoint) { self.init() }
    @objc(bodyWithPolygonFromPath:) convenience init(polygonFrom path: CGPath) { self.init() }
    @objc(bodyWithEdgeFromPoint:toPoint:) convenience init(edgeFrom p1: CGPoint, to p2: CGPoint) { self.init() }
    @objc(bodyWithEdgeChainFromPath:) convenience init(edgeChainFrom path: CGPath) { self.init() }
    @objc(bodyWithEdgeLoopFromPath:) convenience init(edgeLoopFrom path: CGPath) { self.init() }
    @objc(bodyWithEdgeLoopFromRect:) convenience init(edgeLoopFrom rect: CGRect) { self.init() }
    @objc(bodyWithTexture:size:) convenience init(texture: SKTexture, size: CGSize) { self.init() }
    @objc(bodyWithTexture:alphaThreshold:size:) convenience init(texture: SKTexture, alphaThreshold: Float, size: CGSize) { self.init() }
    @objc(bodyWithBodies:) convenience init(bodies: [SKPhysicsBody]) { self.init() }
    @nonobjc private var _isDynamic: Bool = false
    @objc(dynamic) var isDynamic: Bool { @objc(isDynamic) get { _isDynamic } @objc(setDynamic:) set { _isDynamic = newValue } }
    var usesPreciseCollisionDetection: Bool = false
    var allowsRotation: Bool = false
    var pinned: Bool = false
    @nonobjc private var _isResting: Bool = false
    @objc(resting) var isResting: Bool { @objc(isResting) get { _isResting } @objc(setResting:) set { _isResting = newValue } }
    var friction: CGFloat = 0
    var charge: CGFloat = 0
    var restitution: CGFloat = 0
    var linearDamping: CGFloat = 0
    var angularDamping: CGFloat = 0
    var density: CGFloat = 0
    var mass: CGFloat = 0
    var area: CGFloat { 0 }
    var affectedByGravity: Bool = false
    var fieldBitMask: UInt32 = 0
    var categoryBitMask: UInt32 = 0
    var collisionBitMask: UInt32 = 0
    var contactTestBitMask: UInt32 = 0
    var joints: [SKPhysicsJoint] { [] }
    weak var node: SKNode?
    var velocity: CGVector = .zero
    var angularVelocity: CGFloat = 0
    @objc(applyForce:) func applyForce(_ force: CGVector) {}
    @objc(applyForce:atPoint:) func applyForce(_ force: CGVector, at point: CGPoint) {}
    @objc(applyTorque:) func applyTorque(_ torque: CGFloat) {}
    @objc(applyImpulse:) func applyImpulse(_ impulse: CGVector) {}
    @objc(applyImpulse:atPoint:) func applyImpulse(_ impulse: CGVector, at point: CGPoint) {}
    @objc(applyAngularImpulse:) func applyAngularImpulse(_ impulse: CGFloat) {}
    @objc(allContactedBodies) func allContactedBodies() -> [SKPhysicsBody] { [] }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }
}
