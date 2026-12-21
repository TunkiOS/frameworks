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
extension SKPhysicsJoint {
    /// The engine joint behind this one; none when the bodies could not be joined.
    @nonobjc final var engineJoint: PhysicsJoint? = nil
    var bodyA: SKPhysicsBody = SKPhysicsBody()
    var bodyB: SKPhysicsBody = SKPhysicsBody()
    var reactionForce: CGVector {
        guard let force = engineJoint?.reactionForce else { return .zero }
        let converted = PhysicsUnits.reactionForce(fromEngine: force)
        return CGVector(dx: CGFloat(converted.x), dy: CGFloat(converted.y))
    }
    var reactionTorque: CGFloat { CGFloat(PhysicsUnits.reactionTorque(fromEngine: engineJoint?.reactionTorque ?? 0)) }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
}

extension SKPhysicsJoint {
    /// Joins two bodies, which must differ, with the engine joint `make` builds.
    @nonobjc static func joining(_ bodyA: SKPhysicsBody, _ bodyB: SKPhysicsBody, _ make: (PhysicsBody, PhysicsBody) -> PhysicsJoint) -> Self {
        let joint = Self()
        joint.bodyA = bodyA
        joint.bodyB = bodyB
        if bodyA.engineBody !== bodyB.engineBody { joint.engineJoint = make(bodyA.engineBody, bodyB.engineBody) }
        return joint
    }
}
