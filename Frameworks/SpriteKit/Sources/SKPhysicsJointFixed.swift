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
extension SKPhysicsJointFixed {
    @objc(jointWithBodyA:bodyB:anchor:) class func joint(withBodyA bodyA: SKPhysicsBody, bodyB: SKPhysicsBody, anchor: CGPoint) -> SKPhysicsJointFixed {
        let joint = Self()
        joint.join(bodyA, bodyB, anchor: anchor)
        return joint
    }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}

extension SKPhysicsJointFixed {
    /// Joins the bodies at points of the scene.
    @nonobjc final func join(_ bodyA: SKPhysicsBody, _ bodyB: SKPhysicsBody, anchor: CGPoint) {
        hold(bodyA, bodyB, at: anchor, anchor) { FixedJoint(bodyA: $0, bodyB: $1, anchor: anchor.vector) }
    }
}
