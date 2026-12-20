import Foundation
import CoreGraphics
import ObjectiveC
import SpriteKitPrivate
import SpriteCore
import SpriteGraph
import SpritePhysics

// How the SpriteKit classes find the engine objects behind them, and the other way round.
// The engine's bodies, joints and worlds know nothing of the classes that wrap them, so each wrapper
// is looked up here, and nodes keep their wrappers alive.

/// A reference that does not keep its target alive.
struct SKWeakReference<Target: AnyObject> {
    weak var value: Target?
    init(_ value: Target) { self.value = value }
}

/// The wrappers of engine objects that are not owned by a node.
enum SKPhysicsLinks {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var bodies: [ObjectIdentifier: SKWeakReference<SKPhysicsBody>] = [:]
    nonisolated(unsafe) private static var joints: [SKWeakReference<SKPhysicsJoint>] = []

    /// Drops the entries whose wrappers are gone, once a table has grown past a size.
    private static func prune() {
        if bodies.count > 256 { bodies = bodies.filter { $0.value.value != nil } }
        if joints.count > 256 { joints = joints.filter { $0.value != nil } }
    }

    /// Makes `engine` the body behind `wrapper` and records the pair.
    static func adopt(_ engine: PhysicsBody, into wrapper: SKPhysicsBody) {
        lock.lock()
        defer { lock.unlock() }
        wrapper.engineBody = engine
        prune()
        bodies[ObjectIdentifier(engine)] = SKWeakReference(wrapper)
    }

    /// The wrapper of an engine body, made when the body came from somewhere else.
    static func wrapper(for engine: PhysicsBody) -> SKPhysicsBody {
        lock.lock()
        if let found = bodies[ObjectIdentifier(engine)]?.value, found.engineBody === engine {
            lock.unlock()
            return found
        }
        lock.unlock()
        let wrapper = SKPhysicsBody()
        adopt(engine, into: wrapper)
        return wrapper
    }

    /// A new engine body with SpriteKit's default density.
    static func makeBody(_ shape: PhysicsShape) -> PhysicsBody {
        let body = PhysicsBody(shape: shape)
        body.density = PhysicsUnits.engineDensity(1)
        return body
    }

    /// Records a joint that has been added to a world.
    static func activate(_ joint: SKPhysicsJoint) {
        lock.lock()
        defer { lock.unlock() }
        prune()
        if !joints.contains(where: { $0.value === joint }) { joints.append(SKWeakReference(joint)) }
    }

    /// Forgets a joint that has left its world.
    static func deactivate(_ joint: SKPhysicsJoint) {
        lock.lock()
        defer { lock.unlock() }
        joints.removeAll { $0.value == nil || $0.value === joint }
    }

    /// The joints in worlds that hold `body`.
    static func joints(of body: SKPhysicsBody) -> [SKPhysicsJoint] {
        lock.lock()
        defer { lock.unlock() }
        return joints.compactMap(\.value).filter { $0.bodyA === body || $0.bodyB === body }
    }

    /// The points of a Core Graphics path, flattened, one list for each subpath.
    static func subpaths(of path: CGPath) -> [[Vector2]] {
        SKAction.path(path).flattened().map(\.points)
    }
}

private let physicsBodyKey = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
private let constraintsKey = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)
private let reachKey = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)

extension SKNode {
    /// The wrapper of the node's body. The node keeps it alive, since the engine's body does not.
    @nonobjc final var linkedPhysicsBody: SKPhysicsBody? {
        get {
            guard let engine = engineNode.physicsBody else { return nil }
            if let held = objc_getAssociatedObject(self, physicsBodyKey) as? SKPhysicsBody, held.engineBody === engine { return held }
            let wrapper = SKPhysicsLinks.wrapper(for: engine)
            wrapper.link(to: self)
            objc_setAssociatedObject(self, physicsBodyKey, wrapper, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            return wrapper
        }
        set {
            guard let body = newValue else {
                if let current = engineNode.physicsBody { SKPhysicsLinks.wrapper(for: current).link(to: nil) }
                engineNode.physicsBody = nil
                objc_setAssociatedObject(self, physicsBodyKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                return
            }
            // A body belongs to one node: moving it takes it from the node that had it.
            if let previous = body.node, previous !== self { previous.linkedPhysicsBody = nil }
            if let current = engineNode.physicsBody, current !== body.engineBody { SKPhysicsLinks.wrapper(for: current).link(to: nil) }
            engineNode.physicsBody = body.engineBody
            body.link(to: self)
            objc_setAssociatedObject(self, physicsBodyKey, body, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    /// The constraints in the order they were set; the engine applies them in that order.
    @nonobjc final var linkedConstraints: [SKConstraint]? {
        get { objc_getAssociatedObject(self, constraintsKey) as? [SKConstraint] }
        set {
            engineNode.constraints = (newValue ?? []).map(\.engineConstraint)
            objc_setAssociatedObject(self, constraintsKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }

    /// The limits on how far the node may turn when it is a joint of a reach.
    @nonobjc final var linkedReachConstraints: SKReachConstraints? {
        get { objc_getAssociatedObject(self, reachKey) as? SKReachConstraints }
        set {
            engineNode.reachConstraints = newValue?.engineLimits
            objc_setAssociatedObject(self, reachKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            newValue?.watch(self)
        }
    }
}
