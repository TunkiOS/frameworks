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

@objc @implementation
extension SKPhysicsBody {
    /// The engine body that holds this body's state.
    @nonobjc final var engineBody: PhysicsBody = SKPhysicsLinks.makeBody(.circle(radius: 1))
    /// Whether the body is dynamic as the SDK reports it.
    ///
    /// QUIRK: an edge body, which has no area, reports `isDynamic` true although it never moves
    /// (observed on macOS 27.0.1 with `SKPhysicsBody(edgeFrom:to:)`; pinned by the physics section of
    /// Tests/main.swift).
    @nonobjc final fileprivate var dynamicFlag: Bool = true
    @objc(bodyWithCircleOfRadius:) convenience init(circleOfRadius r: CGFloat) { self.init(); configure(circleOfRadius: r, center: .zero) }
    @objc(bodyWithCircleOfRadius:center:) convenience init(circleOfRadius r: CGFloat, center: CGPoint) { self.init(); configure(circleOfRadius: r, center: center) }
    @objc(bodyWithRectangleOfSize:) convenience init(rectangleOf s: CGSize) { self.init(); configure(rectangleOf: s, center: .zero) }
    @objc(bodyWithRectangleOfSize:center:) convenience init(rectangleOf s: CGSize, center: CGPoint) { self.init(); configure(rectangleOf: s, center: center) }
    @objc(bodyWithPolygonFromPath:) convenience init(polygonFrom path: CGPath) { self.init(); configure(polygonFrom: path) }
    @objc(bodyWithEdgeFromPoint:toPoint:) convenience init(edgeFrom p1: CGPoint, to p2: CGPoint) { self.init(); configure(edgeFrom: p1, to: p2) }
    @objc(bodyWithEdgeChainFromPath:) convenience init(edgeChainFrom path: CGPath) { self.init(); configure(edgeChainFrom: path) }
    @objc(bodyWithEdgeLoopFromPath:) convenience init(edgeLoopFrom path: CGPath) { self.init(); configure(edgeLoopFrom: path) }
    @objc(bodyWithEdgeLoopFromRect:) convenience init(edgeLoopFrom rect: CGRect) { self.init(); configure(edgeLoopFrom: rect) }
    @objc(bodyWithTexture:size:) convenience init(texture: SKTexture, size: CGSize) { self.init(); configure(texture: texture, alphaThreshold: 0, size: size) }
    @objc(bodyWithTexture:alphaThreshold:size:) convenience init(texture: SKTexture, alphaThreshold: Float, size: CGSize) { self.init(); configure(texture: texture, alphaThreshold: alphaThreshold, size: size) }
    @objc(bodyWithBodies:) convenience init(bodies: [SKPhysicsBody]) { self.init(); configure(bodies: bodies) }
    @objc(dynamic) var isDynamic: Bool {
        @objc(isDynamic) get { dynamicFlag }
        @objc(setDynamic:) set {
            dynamicFlag = newValue
            engineBody.isDynamic = newValue && engineBody.area > 0
        }
    }
    var usesPreciseCollisionDetection: Bool { get { engineBody.usesContinuousCollisionDetection } set { engineBody.usesContinuousCollisionDetection = newValue } }
    var allowsRotation: Bool { get { engineBody.allowsRotation } set { engineBody.allowsRotation = newValue } }
    var pinned: Bool { get { engineBody.isPinned } set { engineBody.isPinned = newValue } }
    @objc(resting) var isResting: Bool { @objc(isResting) get { engineBody.isResting } @objc(setResting:) set { engineBody.isResting = newValue } }
    var friction: CGFloat { get { CGFloat(engineBody.friction) } set { engineBody.friction = Float(newValue) } }
    var charge: CGFloat { get { CGFloat(engineBody.charge) } set { engineBody.charge = Float(newValue) } }
    var restitution: CGFloat { get { CGFloat(engineBody.restitution) } set { engineBody.restitution = Float(newValue) } }
    var linearDamping: CGFloat { get { CGFloat(engineBody.linearDamping) } set { engineBody.linearDamping = Float(newValue) } }
    var angularDamping: CGFloat { get { CGFloat(engineBody.angularDamping) } set { engineBody.angularDamping = Float(newValue) } }
    var density: CGFloat {
        get { CGFloat(PhysicsUnits.density(fromEngine: engineBody.density)) }
        set { engineBody.density = PhysicsUnits.engineDensity(Float(newValue)) }
    }
    var mass: CGFloat { get { CGFloat(engineBody.mass) } set { engineBody.mass = Float(newValue) } }
    var area: CGFloat { CGFloat(PhysicsUnits.area(fromEngine: engineBody.area)) }
    var affectedByGravity: Bool { get { engineBody.affectedByGravity } set { engineBody.affectedByGravity = newValue } }
    var fieldBitMask: UInt32 { get { engineBody.fieldBitMask.rawValue } set { engineBody.fieldBitMask = PhysicsCategory(rawValue: newValue) } }
    var categoryBitMask: UInt32 { get { engineBody.categoryBitMask.rawValue } set { engineBody.categoryBitMask = PhysicsCategory(rawValue: newValue) } }
    var collisionBitMask: UInt32 { get { engineBody.collisionBitMask.rawValue } set { engineBody.collisionBitMask = PhysicsCategory(rawValue: newValue) } }
    var contactTestBitMask: UInt32 { get { engineBody.contactTestBitMask.rawValue } set { engineBody.contactTestBitMask = PhysicsCategory(rawValue: newValue) } }
    var joints: [SKPhysicsJoint] { SKPhysicsLinks.joints(of: self) }
    weak var node: SKNode?
    /// Records the node the body is attached to.
    @nonobjc final func link(to owner: SKNode?) { setValue(owner, forKey: "node") }
    var velocity: CGVector { get { CGVector(dx: CGFloat(engineBody.velocity.x), dy: CGFloat(engineBody.velocity.y)) } set { engineBody.velocity = newValue.vector } }
    var angularVelocity: CGFloat { get { CGFloat(engineBody.angularVelocity) } set { engineBody.angularVelocity = Float(newValue) } }
    @objc(applyForce:) func applyForce(_ force: CGVector) { engineBody.applyForce(force.vector) }
    @objc(applyForce:atPoint:) func applyForce(_ force: CGVector, at point: CGPoint) { engineBody.applyForce(force.vector, at: point.vector) }
    @objc(applyTorque:) func applyTorque(_ torque: CGFloat) { engineBody.applyTorque(PhysicsUnits.engineAngular(Float(torque))) }
    @objc(applyImpulse:) func applyImpulse(_ impulse: CGVector) { engineBody.applyImpulse(impulse.vector) }
    @objc(applyImpulse:atPoint:) func applyImpulse(_ impulse: CGVector, at point: CGPoint) { engineBody.applyImpulse(impulse.vector, at: point.vector) }
    @objc(applyAngularImpulse:) func applyAngularImpulse(_ impulse: CGFloat) { engineBody.applyAngularImpulse(PhysicsUnits.engineAngular(Float(impulse))) }
    @objc(allContactedBodies) func allContactedBodies() -> [SKPhysicsBody] { engineBody.allContactedBodies().map { SKPhysicsLinks.wrapper(for: $0) } }
    @objc(init) public required override init() {
        super.init()
        SKPhysicsLinks.adopt(engineBody, into: self)
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        SKPhysicsLinks.adopt(engineBody, into: self)
        guard coder.containsValue(forKey: "mass") else { return }
        isDynamic = coder.decodeBool(forKey: "dynamic")
        affectedByGravity = coder.decodeBool(forKey: "affectedByGravity")
        allowsRotation = coder.decodeBool(forKey: "allowsRotation")
        usesPreciseCollisionDetection = coder.decodeBool(forKey: "usesPreciseCollisionDetection")
        friction = CGFloat(coder.decodeDouble(forKey: "friction"))
        restitution = CGFloat(coder.decodeDouble(forKey: "restitution"))
        linearDamping = CGFloat(coder.decodeDouble(forKey: "linearDamping"))
        angularDamping = CGFloat(coder.decodeDouble(forKey: "angularDamping"))
        charge = CGFloat(coder.decodeDouble(forKey: "charge"))
        mass = CGFloat(coder.decodeDouble(forKey: "mass"))
        categoryBitMask = UInt32(truncatingIfNeeded: coder.decodeInt32(forKey: "categoryBitMask"))
        collisionBitMask = UInt32(truncatingIfNeeded: coder.decodeInt32(forKey: "collisionBitMask"))
        contactTestBitMask = UInt32(truncatingIfNeeded: coder.decodeInt32(forKey: "contactTestBitMask"))
        fieldBitMask = UInt32(truncatingIfNeeded: coder.decodeInt32(forKey: "fieldBitMask"))
        velocity = CGVector(dx: coder.decodeDouble(forKey: "velocityX"), dy: coder.decodeDouble(forKey: "velocityY"))
        angularVelocity = CGFloat(coder.decodeDouble(forKey: "angularVelocity"))
    }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(isDynamic, forKey: "dynamic")
        coder.encode(affectedByGravity, forKey: "affectedByGravity")
        coder.encode(allowsRotation, forKey: "allowsRotation")
        coder.encode(usesPreciseCollisionDetection, forKey: "usesPreciseCollisionDetection")
        coder.encode(Double(friction), forKey: "friction")
        coder.encode(Double(restitution), forKey: "restitution")
        coder.encode(Double(linearDamping), forKey: "linearDamping")
        coder.encode(Double(angularDamping), forKey: "angularDamping")
        coder.encode(Double(charge), forKey: "charge")
        coder.encode(Double(mass), forKey: "mass")
        coder.encode(Int32(bitPattern: categoryBitMask), forKey: "categoryBitMask")
        coder.encode(Int32(bitPattern: collisionBitMask), forKey: "collisionBitMask")
        coder.encode(Int32(bitPattern: contactTestBitMask), forKey: "contactTestBitMask")
        coder.encode(Int32(bitPattern: fieldBitMask), forKey: "fieldBitMask")
        coder.encode(Double(velocity.dx), forKey: "velocityX")
        coder.encode(Double(velocity.dy), forKey: "velocityY")
        coder.encode(Double(angularVelocity), forKey: "angularVelocity")
    }
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let source = engineBody
        let engine = SKPhysicsLinks.makeBody(source.shape)
        engine.density = source.density
        engine.friction = source.friction
        engine.restitution = source.restitution
        engine.linearDamping = source.linearDamping
        engine.angularDamping = source.angularDamping
        engine.isDynamic = source.isDynamic
        engine.isPinned = source.isPinned
        engine.affectedByGravity = source.affectedByGravity
        engine.allowsRotation = source.allowsRotation
        engine.usesContinuousCollisionDetection = source.usesContinuousCollisionDetection
        engine.categoryBitMask = source.categoryBitMask
        engine.collisionBitMask = source.collisionBitMask
        engine.contactTestBitMask = source.contactTestBitMask
        engine.fieldBitMask = source.fieldBitMask
        engine.charge = source.charge
        engine.velocity = source.velocity
        engine.angularVelocity = source.angularVelocity
        let copy = SKPhysicsBody()
        SKPhysicsLinks.adopt(engine, into: copy)
        copy.dynamicFlag = dynamicFlag
        return copy
    }
}

// Sets up a body made by one of the factories: the shape the factory names, with SpriteKit's defaults.
extension SKPhysicsBody {
    /// Replaces the engine body with one of `shape`.
    @nonobjc private func become(_ shape: PhysicsShape) {
        SKPhysicsLinks.adopt(SKPhysicsLinks.makeBody(shape), into: self)
    }

    @objc(sk_configureWithCircleOfRadius:center:) func configure(circleOfRadius radius: CGFloat, center: CGPoint) {
        become(.circle(radius: Float(radius), center: center.vector))
    }

    @objc(sk_configureWithRectangleOfSize:center:) func configure(rectangleOf size: CGSize, center: CGPoint) {
        become(.rectangle(size: size.vector, center: center.vector))
    }

    @objc(sk_configureWithPolygonFromPath:) func configure(polygonFrom path: CGPath) {
        become(.compound(SKPhysicsLinks.subpaths(of: path).map { .polygon($0) }))
    }

    @objc(sk_configureWithEdgeFromPoint:toPoint:) func configure(edgeFrom start: CGPoint, to end: CGPoint) {
        become(.edge(from: start.vector, to: end.vector))
    }

    @objc(sk_configureWithEdgeChainFromPath:) func configure(edgeChainFrom path: CGPath) {
        become(.compound(SKPhysicsLinks.subpaths(of: path).map { .edgeChain($0) }))
    }

    @objc(sk_configureWithEdgeLoopFromPath:) func configure(edgeLoopFrom path: CGPath) {
        become(.compound(SKPhysicsLinks.subpaths(of: path).map { .edgeLoop($0) }))
    }

    @objc(sk_configureWithEdgeLoopFromRect:) func configure(edgeLoopFrom rect: CGRect) {
        become(.edgeLoop(rect: rect.engine))
    }

    @objc(sk_configureWithTexture:alphaThreshold:size:) func configure(texture: SKTexture, alphaThreshold: Float, size: CGSize) {
        // A texture with no solid pixel, or none known, gets a box of the size.
        let outline = TextureStore.shared.pixels(of: texture.engineTexture).flatMap {
            PhysicsShape(outlineOf: $0, alphaThreshold: alphaThreshold, size: size.vector)
        }
        become(outline ?? .rectangle(size: size.vector))
    }

    @objc(sk_configureWithBodies:) func configure(bodies: [SKPhysicsBody]) {
        become(.compound(bodies.map { $0.engineBody.shape }))
    }
}
