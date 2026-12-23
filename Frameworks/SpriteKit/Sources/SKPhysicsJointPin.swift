import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
import SpriteCore
import SpritePhysics
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKPhysicsJointPin {
    @nonobjc final fileprivate var pin: PinJoint? { engineJoint as? PinJoint }
    @objc(jointWithBodyA:bodyB:anchor:) class func joint(withBodyA bodyA: SKPhysicsBody, bodyB: SKPhysicsBody, anchor: CGPoint) -> SKPhysicsJointPin {
        let joint = Self()
        joint.join(bodyA, bodyB, anchor: anchor)
        return joint
    }
    var shouldEnableLimits: Bool { get { pin?.shouldEnableLimits ?? false } set { pin?.shouldEnableLimits = newValue } }
    var lowerAngleLimit: CGFloat { get { CGFloat(pin?.lowerAngleLimit ?? 0) } set { pin?.lowerAngleLimit = Float(newValue) } }
    var upperAngleLimit: CGFloat { get { CGFloat(pin?.upperAngleLimit ?? 0) } set { pin?.upperAngleLimit = Float(newValue) } }
    var frictionTorque: CGFloat { get { CGFloat(pin?.frictionTorque ?? 0) } set { pin?.frictionTorque = Float(newValue) } }
    var rotationSpeed: CGFloat { get { CGFloat(pin?.rotationSpeed ?? 0) } set { pin?.rotationSpeed = Float(newValue) } }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}

extension SKPhysicsJointPin {
    /// Joins the bodies at points of the scene.
    @nonobjc final func join(_ bodyA: SKPhysicsBody, _ bodyB: SKPhysicsBody, anchor: CGPoint) {
        hold(bodyA, bodyB, at: anchor, anchor) { PinJoint(bodyA: $0, bodyB: $1, anchor: anchor.vector) }
    }
}
