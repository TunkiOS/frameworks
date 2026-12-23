import Foundation
import CoreGraphics
import SpriteKitPrivate
import SpriteCore
import SpriteGraph
import SpritePhysics

// Joints and worlds in archives. Constants.m gives their classes the names SpriteKit's archives use.
//
// QUIRK: the keys are those SpriteKit writes, observed on macOS 27.0 by archiving a world with a joint of every kind
// but the limit joint, which crashes SpriteKit's coder; pinned by the physics archive checks in Tests/ArchiveTests.swift. The
// limit joint's keys are this framework's own.

extension SKPhysicsJoint {
    /// A place on body A as the archive holds it: where the point is now, since the bodies may have moved.
    @nonobjc final func current(_ point: CGPoint, on body: SKPhysicsBody) -> CGPoint {
        let heading = CGFloat(body.engineBody.rotation), origin = CGPoint(body.engineBody.position)
        return CGPoint(x: origin.x + point.x * cos(heading) - point.y * sin(heading), y: origin.y + point.x * sin(heading) + point.y * cos(heading))
    }

    @nonobjc final func writeArchive(_ coder: NSCoder) {
        coder.encode(bodyA, forKey: "_bodyA")
        coder.encode(bodyB, forKey: "_bodyB")
        coder.archive(boxed: false, forKey: "_implicit")
        guard let places else { return }
        let first = current(places.first, on: bodyA), second = current(places.second, on: bodyB)
        switch self {
        case let pin as SKPhysicsJointPin:
            coder.archive(first, forKey: "_anchor")
            coder.encode(pin.shouldEnableLimits, forKey: "enableLimits")
            coder.encode(Double(pin.lowerAngleLimit), forKey: "lowerAngleLimit")
            coder.encode(Double(pin.upperAngleLimit), forKey: "upperAngleLimit")
            coder.encode(Double(pin.frictionTorque), forKey: "frictionTorque")
        case is SKPhysicsJointFixed:
            coder.archive(first, forKey: "_anchor")
        case let slider as SKPhysicsJointSliding:
            coder.archive(first, forKey: "_anchor")
            coder.archive(CGPoint(x: places.axis.dx, y: places.axis.dy), forKey: "_axis")
            coder.encode(slider.shouldEnableLimits, forKey: "enableLimits")
            coder.encode(Double(slider.lowerDistanceLimit), forKey: "lowerDistanceLimit")
            coder.encode(Double(slider.upperDistanceLimit), forKey: "upperDistanceLimit")
        case let spring as SKPhysicsJointSpring:
            coder.archive(first, forKey: "_anchorA")
            coder.archive(second, forKey: "_anchorB")
            coder.encode(Double(spring.damping), forKey: "damping")
            coder.encode(Double(spring.frequency), forKey: "frequency")
        case let rope as SKPhysicsJointLimit:
            coder.archive(first, forKey: "_anchorA")
            coder.archive(second, forKey: "_anchorB")
            coder.encode(Double(rope.maxLength), forKey: "_maxLength")
        default: break
        }
    }

    @nonobjc final func readArchive(_ coder: NSCoder) {
        guard let first = coder.decodeObject(of: SKPhysicsBody.self, forKey: "_bodyA"),
              let second = coder.decodeObject(of: SKPhysicsBody.self, forKey: "_bodyB") else { return }
        let anchor = coder.archivedPoint(forKey: "_anchor"), axis = coder.archivedPoint(forKey: "_axis")
        let anchors = (coder.archivedPoint(forKey: "_anchorA"), coder.archivedPoint(forKey: "_anchorB"))
        switch self {
        case let pin as SKPhysicsJointPin:
            pin.join(first, second, anchor: anchor)
            pin.shouldEnableLimits = coder.flag("enableLimits")
            pin.lowerAngleLimit = coder.number("lowerAngleLimit")
            pin.upperAngleLimit = coder.number("upperAngleLimit")
            pin.frictionTorque = coder.number("frictionTorque")
        case let fixed as SKPhysicsJointFixed:
            fixed.join(first, second, anchor: anchor)
        case let slider as SKPhysicsJointSliding:
            slider.join(first, second, anchor: anchor, axis: CGVector(dx: axis.x, dy: axis.y))
            slider.shouldEnableLimits = coder.flag("enableLimits")
            slider.lowerDistanceLimit = coder.number("lowerDistanceLimit")
            slider.upperDistanceLimit = coder.number("upperDistanceLimit")
        case let spring as SKPhysicsJointSpring:
            spring.join(first, second, anchorA: anchors.0, anchorB: anchors.1)
            spring.damping = coder.number("damping")
            spring.frequency = coder.number("frequency")
        case let rope as SKPhysicsJointLimit:
            rope.join(first, second, anchorA: anchors.0, anchorB: anchors.1)
            rope.maxLength = coder.number("_maxLength", rope.maxLength)
        default:
            (bodyA, bodyB) = (first, second)
        }
    }

    /// Joins the bodies again from where they are now, at the same points of the scene. A joint read from an archive
    /// is made before its bodies have their places.
    @nonobjc final func refit() {
        guard let old = engineJoint, let places, let make = places.make else { return }
        let new = make(bodyA.engineBody, bodyB.engineBody)
        switch (old, new) {
        case let (old as PinJoint, new as PinJoint):
            new.shouldEnableLimits = old.shouldEnableLimits
            new.lowerAngleLimit = old.lowerAngleLimit
            new.upperAngleLimit = old.upperAngleLimit
            new.frictionTorque = old.frictionTorque
            new.rotationSpeed = old.rotationSpeed
        case let (old as SlidingJoint, new as SlidingJoint):
            new.shouldEnableLimits = old.shouldEnableLimits
            new.lowerDistanceLimit = old.lowerDistanceLimit
            new.upperDistanceLimit = old.upperDistanceLimit
        case let (old as SpringJoint, new as SpringJoint):
            new.damping = old.damping
            new.frequency = old.frequency
        case let (old as DistanceJoint, new as DistanceJoint):
            new.maxLength = old.maxLength
        default: break
        }
        engineJoint = new
        self.places = JointPlaces(places.sceneFirst, places.sceneSecond, axis: places.axis, bodyA, bodyB, make: make)
    }
}

/// Where a joint holds its bodies.
struct JointPlaces {
    /// The points in the scene when the joint was made.
    let sceneFirst: CGPoint
    let sceneSecond: CGPoint
    /// The first point as body A sees it, and the second as body B does.
    let first: CGPoint
    let second: CGPoint
    let axis: CGVector
    /// Makes the engine joint again.
    let make: ((PhysicsBody, PhysicsBody) -> PhysicsJoint)?

    init(_ first: CGPoint, _ second: CGPoint, axis: CGVector = .zero, _ bodyA: SKPhysicsBody, _ bodyB: SKPhysicsBody, make: ((PhysicsBody, PhysicsBody) -> PhysicsJoint)?) {
        func seen(_ point: CGPoint, by body: SKPhysicsBody) -> CGPoint {
            let heading = CGFloat(body.engineBody.rotation), origin = CGPoint(body.engineBody.position)
            let x = point.x - origin.x, y = point.y - origin.y
            return CGPoint(x: x * cos(heading) + y * sin(heading), y: y * cos(heading) - x * sin(heading))
        }
        sceneFirst = first
        sceneSecond = second
        self.first = seen(first, by: bodyA)
        self.second = seen(second, by: bodyB)
        self.axis = axis
        self.make = make
    }
}
