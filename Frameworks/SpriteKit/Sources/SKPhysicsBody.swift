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
        guard coder.containsValue(forKey: "_shapeType") else { return }
        if let shape = SKPhysicsBody.decodeShape(coder) { become(shape) }
        isDynamic = coder.decodeBool(forKey: "dynamic")
        affectedByGravity = coder.decodeBool(forKey: "affectedByGravity")
        allowsRotation = coder.decodeBool(forKey: "allowRotation")
        pinned = coder.decodeBool(forKey: "pinned")
        usesPreciseCollisionDetection = coder.decodeBool(forKey: "needsContinuousCollsionDetection")
        friction = CGFloat(coder.decodeFloat(forKey: "friction"))
        restitution = CGFloat(coder.decodeFloat(forKey: "restitution"))
        linearDamping = CGFloat(coder.decodeFloat(forKey: "linearDamping"))
        angularDamping = CGFloat(coder.decodeFloat(forKey: "angularDamping"))
        density = CGFloat(coder.decodeFloat(forKey: "density"))
        charge = CGFloat(coder.decodeFloat(forKey: "charge"))
        categoryBitMask = UInt32(bitPattern: coder.decodeInt32(forKey: "categoryBitMask"))
        collisionBitMask = UInt32(bitPattern: coder.decodeInt32(forKey: "collisionBitMask"))
        contactTestBitMask = UInt32(bitPattern: coder.decodeInt32(forKey: "intersectionTestBitMask"))
        fieldBitMask = UInt32(bitPattern: coder.decodeInt32(forKey: "fieldBitMask"))
        let velocity = coder.decodePoint(forKey: "linearVelocity")
        self.velocity = CGVector(dx: velocity.x, dy: velocity.y)
        angularVelocity = CGFloat(coder.decodeFloat(forKey: "angularVelocity"))
    }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    /// Writes the body under the keys and in the types SpriteKit writes (see `PhysicsShapeArchive`).
    /// The mass is not written: the density and the shape give it back.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        SKPhysicsBody.encodeShape(engineBody.shape, coder)
        coder.encode(isDynamic, forKey: "dynamic")
        coder.encode(affectedByGravity, forKey: "affectedByGravity")
        coder.encode(allowsRotation, forKey: "allowRotation")
        coder.encode(pinned, forKey: "pinned")
        coder.encode(usesPreciseCollisionDetection, forKey: "needsContinuousCollsionDetection")
        coder.encode(Float(friction), forKey: "friction")
        coder.encode(Float(restitution), forKey: "restitution")
        coder.encode(Float(linearDamping), forKey: "linearDamping")
        coder.encode(Float(angularDamping), forKey: "angularDamping")
        coder.encode(Float(density), forKey: "density")
        coder.encode(Float(charge), forKey: "charge")
        coder.encode(Int32(bitPattern: categoryBitMask), forKey: "categoryBitMask")
        coder.encode(Int32(bitPattern: collisionBitMask), forKey: "collisionBitMask")
        coder.encode(Int32(bitPattern: contactTestBitMask), forKey: "intersectionTestBitMask")
        coder.encode(Int32(bitPattern: fieldBitMask), forKey: "fieldBitMask")
        coder.encode(CGPoint(x: velocity.dx, y: velocity.dy), forKey: "linearVelocity")
        coder.encode(Float(angularVelocity), forKey: "angularVelocity")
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

// Archives a body's shape under SpriteKit's keys.
extension SKPhysicsBody {
    @nonobjc fileprivate static func encodeShape(_ shape: PhysicsShape, _ coder: NSCoder) {
        let record = PhysicsShapeArchive.record(for: shape)
        coder.encode(Int32(record.kind.rawValue), forKey: "_shapeType")
        coder.encode(record.edgeRadius, forKey: "_edgeRadius")
        switch record.kind {
        case .circle:
            coder.encode(record.radius, forKey: "_radius")
            coder.encode(CGPoint(record.start), forKey: "_p0")
        case .rectangle:
            coder.encode(CGSize(width: CGFloat(record.size.x), height: CGFloat(record.size.y)), forKey: "_size")
            coder.encode(CGPoint(record.start), forKey: "_p0")
        case .edge:
            coder.encode(CGPoint(record.start), forKey: "_p0")
            coder.encode(CGPoint(record.end), forKey: "_p1")
        case .polygon, .edgeChain, .edgeLoop:
            coder.encode(archivedPath(record.path), forKey: "_path")
        case .compound:
            coder.encode(Int32(record.partCount), forKey: "_compoundBodyCount")
            // The parts are written without keys, which a keyed archive files under "$0", "$1"…, as
            // SpriteKit's are; a point is its string form.
            for part in record.parts {
                switch part {
                case let .name(name): coder.encode(name as NSString)
                case let .point(point): coder.encode(NSStringFromPoint(NSPoint(x: CGFloat(point.x), y: CGFloat(point.y))) as NSString)
                case let .path(steps): coder.encode(archivedPath(steps))
                }
            }
        }
    }

    /// A path as SpriteKit archives one: a dictionary for each step, of its type and its one point.
    @nonobjc fileprivate static func archivedPath(_ steps: [PhysicsShapeArchive.PathStep]) -> NSMutableArray {
        NSMutableArray(array: steps.map { step -> NSMutableDictionary in
            let point = NSValue(point: NSPoint(x: CGFloat(step.point.x), y: CGFloat(step.point.y)))
            return NSMutableDictionary(dictionary: ["type": NSNumber(value: step.type), "points": NSMutableArray(object: point)])
        })
    }

    @nonobjc fileprivate static let pathClasses: [AnyClass] = [NSArray.self, NSDictionary.self, NSString.self, NSNumber.self, NSValue.self]

    /// The steps of an archived path.
    @nonobjc fileprivate static func pathSteps(_ object: Any?) -> [PhysicsShapeArchive.PathStep] {
        guard let elements = object as? [NSDictionary] else { return [] }
        return elements.compactMap { element in
            guard let point = (element["points"] as? [NSValue])?.first?.pointValue else { return nil }
            return PhysicsShapeArchive.PathStep(type: (element["type"] as? NSNumber)?.intValue ?? 1, point: Vector2(Float(point.x), Float(point.y)))
        }
    }

    /// The parts of a body of several, read in the order they were written.
    ///
    /// A secure archive cannot give back a polygon part's path without a key, so there reading stops at
    /// the first polygon and the body keeps the parts before it.
    @nonobjc fileprivate static func decodeParts(_ coder: NSCoder, count: Int) -> [PhysicsShapeArchive.Part] {
        var parts: [PhysicsShapeArchive.Part] = []
        func point() -> PhysicsShapeArchive.Part {
            .point(((coder.decodeObject() as? String).map(NSPointFromString) ?? .zero).vector)
        }
        for _ in 0 ..< max(count, 0) {
            guard let name = coder.decodeObject() as? String else { break }
            parts.append(.name(name))
            switch name {
            case "circle", "edge":
                parts.append(point())
                parts.append(point())
            case "polygon":
                if coder.requiresSecureCoding { parts.removeLast(); return parts }
                parts.append(.path(pathSteps(coder.decodeObject())))
            case "chain":
                continue
            default:
                return parts
            }
        }
        return parts
    }

    @nonobjc fileprivate static func decodeShape(_ coder: NSCoder) -> PhysicsShape? {
        guard let kind = PhysicsShapeArchive.Kind(rawValue: Int(coder.decodeInt32(forKey: "_shapeType"))) else { return nil }
        var record = PhysicsShapeArchive.Record(kind: kind)
        record.start = coder.decodePoint(forKey: "_p0").vector
        record.end = coder.decodePoint(forKey: "_p1").vector
        record.radius = coder.decodeFloat(forKey: "_radius")
        record.size = coder.decodeSize(forKey: "_size").vector
        record.path = pathSteps(coder.decodeObject(of: pathClasses, forKey: "_path"))
        record.partCount = Int(coder.decodeInt32(forKey: "_compoundBodyCount"))
        if kind == .compound { record.parts = decodeParts(coder, count: record.partCount) }
        return PhysicsShapeArchive.shape(for: record)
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
        // QUIRK: only the first subpath with an area becomes the polygon, as SpriteKit's area and archive
        // of a two-rectangle path show (macOS 27.0.1; pinned by the physics archive checks in Tests/main.swift).
        become(.polygon(SKPhysicsLinks.subpaths(of: path).first { $0.count > 2 } ?? []))
    }

    @objc(sk_configureWithEdgeFromPoint:toPoint:) func configure(edgeFrom start: CGPoint, to end: CGPoint) {
        become(.edge(from: start.vector, to: end.vector))
    }

    @objc(sk_configureWithEdgeChainFromPath:) func configure(edgeChainFrom path: CGPath) {
        // QUIRK: only the first subpath is kept, as with polygons: a ray across SpriteKit's chain of two
        // separate lines meets the first and misses the second (macOS 27.0.1; pinned in Tests/main.swift).
        become(.edgeChain(SKPhysicsLinks.subpaths(of: path).first { $0.count > 1 } ?? []))
    }

    @objc(sk_configureWithEdgeLoopFromPath:) func configure(edgeLoopFrom path: CGPath) {
        become(.edgeLoop(SKPhysicsLinks.subpaths(of: path).first { $0.count > 1 } ?? []))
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
        // QUIRK: the body takes the first body's density, friction and restitution and nothing else of
        // it (observed on macOS 27.0.1 with bodies in both orders; pinned in Tests/main.swift).
        guard let first = bodies.first else { return }
        engineBody.density = first.engineBody.density
        engineBody.friction = first.engineBody.friction
        engineBody.restitution = first.engineBody.restitution
    }
}
