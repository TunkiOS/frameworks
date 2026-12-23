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
extension SKPhysicsJointLimit {
    @nonobjc final fileprivate var rope: DistanceJoint? { engineJoint as? DistanceJoint }
    var maxLength: CGFloat { get { CGFloat(rope?.maxLength ?? 0) } set { rope?.maxLength = Float(newValue) } }
    @objc(jointWithBodyA:bodyB:anchorA:anchorB:) class func joint(withBodyA bodyA: SKPhysicsBody, bodyB: SKPhysicsBody, anchorA: CGPoint, anchorB: CGPoint) -> SKPhysicsJointLimit {
        let joint = Self()
        joint.join(bodyA, bodyB, anchorA: anchorA, anchorB: anchorB)
        return joint
    }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}

extension SKPhysicsJointLimit {
    /// Joins the bodies at points of the scene.
    @nonobjc final func join(_ bodyA: SKPhysicsBody, _ bodyB: SKPhysicsBody, anchorA: CGPoint, anchorB: CGPoint) {
        hold(bodyA, bodyB, at: anchorA, anchorB) { DistanceJoint.rope(bodyA: $0, bodyB: $1, anchorA: anchorA.vector, anchorB: anchorB.vector) }
    }
}
