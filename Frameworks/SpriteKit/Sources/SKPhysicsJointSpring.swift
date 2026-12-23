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
extension SKPhysicsJointSpring {
    @nonobjc final fileprivate var spring: SpringJoint? { engineJoint as? SpringJoint }
    @objc(jointWithBodyA:bodyB:anchorA:anchorB:) class func joint(withBodyA bodyA: SKPhysicsBody, bodyB: SKPhysicsBody, anchorA: CGPoint, anchorB: CGPoint) -> SKPhysicsJointSpring {
        let joint = Self()
        joint.join(bodyA, bodyB, anchorA: anchorA, anchorB: anchorB)
        return joint
    }
    var damping: CGFloat { get { CGFloat(spring?.damping ?? 0) } set { spring?.damping = Float(newValue) } }
    var frequency: CGFloat { get { CGFloat(spring?.frequency ?? 0) } set { spring?.frequency = Float(newValue) } }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}

extension SKPhysicsJointSpring {
    /// Joins the bodies at points of the scene.
    @nonobjc final func join(_ bodyA: SKPhysicsBody, _ bodyB: SKPhysicsBody, anchorA: CGPoint, anchorB: CGPoint) {
        // QUIRK: SpriteKit's spring joints start with no frequency and no damping (observed on
        // macOS 27.0.1; pinned by the spring joint test in Tests/main.swift).
        hold(bodyA, bodyB, at: anchorA, anchorB) { SpringJoint(bodyA: $0, bodyB: $1, anchorA: anchorA.vector, anchorB: anchorB.vector, frequency: 0, damping: 0) }
    }
}
