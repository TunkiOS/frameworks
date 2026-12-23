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
import SpritePhysics
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation @MainActor
extension SKPhysicsWorld {
    @nonobjc final fileprivate var storedWorld: PhysicsWorld? = nil
    @nonobjc final fileprivate var sceneBox: SKWeakReference<SpriteGraph.Scene>? = nil
    /// The joints added to this world, which keeps them alive.
    @nonobjc final fileprivate var addedJoints: [SKPhysicsJoint] = []
    /// The bodies an archive gave this world, kept alive for it.
    @nonobjc final fileprivate var archivedBodies: [SKPhysicsBody] = []
    /// The engine world behind this one, made on first use for a world that is not a scene's.
    @nonobjc final var engineWorld: PhysicsWorld {
        if let world = storedWorld { return world }
        let world = PhysicsWorld()
        world.gravity = PhysicsUnits.engineGravity(Vector2(0, -9.8))
        world.collisionRule = .oneSided
        install(world)
        return world
    }
    var gravity: CGVector {
        get {
            let value = PhysicsUnits.gravity(fromEngine: engineWorld.gravity)
            return CGVector(dx: CGFloat(value.x), dy: CGFloat(value.y))
        }
        set { engineWorld.gravity = PhysicsUnits.engineGravity(newValue.vector) }
    }
    var speed: CGFloat { get { CGFloat(engineWorld.speed) } set { engineWorld.speed = Float(newValue) } }
    unowned(unsafe) var contactDelegate: (any SKPhysicsContactDelegate)?
    @objc(addJoint:) func add(_ joint: SKPhysicsJoint) {
        guard let engine = joint.engineJoint else { return }
        engineWorld.add(engine)
        if !addedJoints.contains(where: { $0 === joint }) { addedJoints.append(joint) }
        SKPhysicsLinks.activate(joint)
    }
    @objc(removeJoint:) func remove(_ joint: SKPhysicsJoint) {
        guard let engine = joint.engineJoint else { return }
        engineWorld.remove(engine)
        addedJoints.removeAll { $0 === joint }
        SKPhysicsLinks.deactivate(joint)
    }
    @objc(removeAllJoints) func removeAllJoints() {
        engineWorld.removeAllJoints()
        addedJoints.forEach { SKPhysicsLinks.deactivate($0) }
        addedJoints.removeAll()
    }
    @objc(sampleFieldsAt:) func sampleFields(at position: vector_float3) -> vector_float3 {
        let force = engineWorld.sampleFields(at: Vector2(position.x, position.y))
        return vector_float3(force.x, force.y, 0)
    }
    @objc(bodyAtPoint:) func body(at point: CGPoint) -> SKPhysicsBody? {
        syncBodies()
        return engineWorld.body(at: point.vector).map { SKPhysicsLinks.wrapper(for: $0) }
    }
    @objc(bodyInRect:) func body(in rect: CGRect) -> SKPhysicsBody? {
        syncBodies()
        return engineWorld.bodies(in: rect.engine).first.map { SKPhysicsLinks.wrapper(for: $0) }
    }
    @objc(bodyAlongRayStart:end:) func body(alongRayStart start: CGPoint, end: CGPoint) -> SKPhysicsBody? {
        syncBodies()
        return engineWorld.rayCast(from: start.vector, to: end.vector).map { SKPhysicsLinks.wrapper(for: $0.body) }
    }
    @objc(enumerateBodiesAtPoint:usingBlock:) func enumerateBodies(at point: CGPoint, using block: @escaping (SKPhysicsBody, UnsafeMutablePointer<ObjCBool>) -> Void) {
        syncBodies()
        var stop = ObjCBool(false)
        for body in engineWorld.bodies(at: point.vector) {
            block(SKPhysicsLinks.wrapper(for: body), &stop)
            if stop.boolValue { break }
        }
    }
    @objc(enumerateBodiesInRect:usingBlock:) func enumerateBodies(in rect: CGRect, using block: @escaping (SKPhysicsBody, UnsafeMutablePointer<ObjCBool>) -> Void) {
        syncBodies()
        var stop = ObjCBool(false)
        for body in engineWorld.bodies(in: rect.engine) {
            block(SKPhysicsLinks.wrapper(for: body), &stop)
            if stop.boolValue { break }
        }
    }
    @objc(enumerateBodiesAlongRayStart:end:usingBlock:) func enumerateBodies(alongRayStart start: CGPoint, end: CGPoint, using block: @escaping (SKPhysicsBody, CGPoint, CGVector, UnsafeMutablePointer<ObjCBool>) -> Void) {
        syncBodies()
        var stop = ObjCBool(false)
        for hit in engineWorld.rayCastAll(from: start.vector, to: end.vector) {
            block(SKPhysicsLinks.wrapper(for: hit.body), CGPoint(hit.point), CGVector(dx: CGFloat(hit.normal.x), dy: CGFloat(hit.normal.y)), &stop)
            if stop.boolValue { break }
        }
    }
    @objc(init) public required override init() { super.init() }
    /// Reads the gravity, the speed, the bodies and the joints.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        let pull = coder.archivedPoint(forKey: "gravity")
        gravity = CGVector(dx: pull.x, dy: pull.y)
        speed = coder.number("speedMultiplier", 1)
        engineWorld.bodies = coder.objects(of: SKPhysicsBody.self, forKey: "_bodies").map(\.engineBody)
        archivedBodies = coder.objects(of: SKPhysicsBody.self, forKey: "_bodies")
        for joint in coder.objects(of: SKPhysicsJoint.self, forKey: "_joints") { add(joint) }
    }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    /// Writes the gravity, the speed, the bodies and the joints.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        syncBodies()
        coder.archive(CGPoint(x: gravity.dx, y: gravity.dy), forKey: "gravity")
        coder.encode(Double(speed), forKey: "speedMultiplier")
        coder.encode(engineWorld.bodies.map { SKPhysicsLinks.wrapper(for: $0) } as NSArray, forKey: "_bodies")
        coder.encode(addedJoints as NSArray, forKey: "_joints")
    }
}

@MainActor extension SKPhysicsWorld {
    /// Makes `world` the engine world behind this one and routes its contacts to the delegate.
    @nonobjc fileprivate func install(_ world: PhysicsWorld) {
        storedWorld = world
        world.onContactBegin = { [weak self] contact in
            MainActor.assumeIsolated {
                guard let delegate = self?.contactDelegate else { return }
                delegate.didBegin?(SKPhysicsContact.report(contact))
            }
        }
        world.onContactEnd = { [weak self] contact in
            MainActor.assumeIsolated {
                guard let delegate = self?.contactDelegate else { return }
                delegate.didEnd?(SKPhysicsContact.report(contact))
            }
        }
    }

    /// The wrapper of a scene's world, made on first use and kept by the scene.
    @nonobjc static func wrapper(for scene: SpriteGraph.Scene) -> SKPhysicsWorld {
        let hosted = scene as? SKHostedScene
        if let existing = hosted?.physicsWrapper { return existing }
        let wrapper = SKPhysicsWorld()
        wrapper.install(scene.physicsWorld)
        wrapper.sceneBox = SKWeakReference(scene)
        hosted?.physicsWrapper = wrapper
        return wrapper
    }

    /// Takes the settings and joints of a world read from an archive. The bodies come with the scene's nodes.
    @nonobjc final func take(_ source: SKPhysicsWorld) {
        gravity = source.gravity
        speed = source.speed
        let joints = source.addedJoints
        source.removeAllJoints()
        source.engineWorld.bodies = []
        source.archivedBodies = []
        // The bodies are where their nodes are before the joints take hold of them.
        syncBodies()
        for joint in joints {
            joint.refit()
            add(joint)
        }
    }

    /// Puts the bodies of the scene's nodes in the engine's world, where the scene would at its
    /// next step, so questions asked before then find them.
    @nonobjc fileprivate func syncBodies() {
        guard let scene = sceneBox?.value else { return }
        var nodes: [Node] = scene.physicsBody == nil ? [] : [scene]
        scene.enumerateDescendants { node, _ in if node.physicsBody != nil { nodes.append(node) } }
        let bodies = nodes.compactMap(\.physicsBody)
        let world = engineWorld
        let current = world.bodies
        guard bodies.count != current.count || !zip(bodies, current).allSatisfy({ $0 === $1 }) else { return }
        let inverse = scene.worldMatrix.inverse ?? .identity
        for node in nodes {
            guard let body = node.physicsBody, body.world !== world else { continue }
            let matrix = inverse * node.worldMatrix
            let heading = matrix.transform(vector: Vector2(1, 0))
            body.position = matrix.translation
            body.rotation = atan2(heading.y, heading.x)
        }
        world.bodies = bodies
    }
}
