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
    /// Where the joint holds its bodies; unknown for a joint that a scene file made.
    @nonobjc final var places: JointPlaces? = nil
    var bodyA: SKPhysicsBody = SKPhysicsBody()
    var bodyB: SKPhysicsBody = SKPhysicsBody()
    var reactionForce: CGVector {
        guard let force = engineJoint?.reactionForce else { return .zero }
        let converted = PhysicsUnits.reactionForce(fromEngine: force)
        return CGVector(dx: CGFloat(converted.x), dy: CGFloat(converted.y))
    }
    var reactionTorque: CGFloat { CGFloat(PhysicsUnits.reactionTorque(fromEngine: engineJoint?.reactionTorque ?? 0)) }
    @objc(init) public required override init() { super.init() }
    /// Reads the bodies, the points they are held at and the limits, and joins the bodies.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        readArchive(coder)
    }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    /// Writes the bodies, the points they are held at now and the limits.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) { writeArchive(coder) }
}

extension SKPhysicsJoint {
    /// Joins two bodies, which must differ, with the engine joint `make` builds.
    @nonobjc final func hold(_ bodyA: SKPhysicsBody, _ bodyB: SKPhysicsBody, at first: CGPoint, _ second: CGPoint, axis: CGVector = .zero,
                             _ make: @escaping (PhysicsBody, PhysicsBody) -> PhysicsJoint) {
        self.bodyA = bodyA
        self.bodyB = bodyB
        places = JointPlaces(first, second, axis: axis, bodyA, bodyB, make: make)
        if bodyA.engineBody !== bodyB.engineBody { engineJoint = make(bodyA.engineBody, bodyB.engineBody) }
    }

    /// A joint of the class that stands for an engine joint made elsewhere, such as by a scene file,
    /// joining the wrappers of its bodies.
    @nonobjc static func wrapping(_ engine: PhysicsJoint) -> SKPhysicsJoint {
        let joint: SKPhysicsJoint
        switch engine {
        case is PinJoint: joint = SKPhysicsJointPin()
        case is FixedJoint: joint = SKPhysicsJointFixed()
        case is SlidingJoint: joint = SKPhysicsJointSliding()
        case is SpringJoint: joint = SKPhysicsJointSpring()
        case is DistanceJoint: joint = SKPhysicsJointLimit()
        default: joint = SKPhysicsJoint()
        }
        joint.bodyA = SKPhysicsLinks.wrapper(for: engine.bodyA)
        joint.bodyB = SKPhysicsLinks.wrapper(for: engine.bodyB)
        joint.engineJoint = engine
        return joint
    }

    /// Moves the joints of an engine world, such as a loaded scene's, into a scene's world.
    @MainActor @nonobjc static func adoptJoints(of source: PhysicsWorld, into world: SKPhysicsWorld) {
        for engine in source.joints {
            source.remove(engine)
            world.add(wrapping(engine))
        }
    }
}
