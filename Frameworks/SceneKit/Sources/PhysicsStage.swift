import AppKit
import SceneKitPrivate

// Bodies, joints, vehicles, fields and contacts of a stage.

private func makeKey() -> UnsafeRawPointer { UnsafeRawPointer(UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)) }
private let bodyKey = makeKey(), behaviorKey = makeKey(), engineBodyKey = makeKey()

final class BodyMirror {
    let engine = EnginePhysicsBody(type: .dynamic, shape: nil)
    unowned let model: SCNPhysicsBody
    var node: NodeMirror?
    var shape: SCNPhysicsShape?
    var geometry: SCNGeometry?
    var isShaped = false
    /// Pushes that wait for the body to be in a world.
    var waiting: [() -> Void] = []

    init(_ model: SCNPhysicsBody) { self.model = model }
    static func of(_ body: SCNPhysicsBody) -> BodyMirror { companion(of: body, bodyKey) { BodyMirror(body) } }
    static func existing(_ body: SCNPhysicsBody) -> BodyMirror? { objc_getAssociatedObject(body, bodyKey) as? BodyMirror }

    func push(_ change: @escaping () -> Void) { if engine.engineBody != nil { change() } else { waiting.append(change) } }
    /// The body's place and turn in the world.
    var world: simd_float4x4 { node?.engine.simdWorldTransform ?? matrix_identity_float4x4 }
}

final class BehaviorMirror {
    unowned let model: SCNPhysicsBehavior
    var engine: EnginePhysicsBehavior?
    var numbers: [Double] = []
    /// How far each of a vehicle's wheels has turned, and how fast it does.
    var spins: [Double] = []
    var speeds: [Double] = []

    init(_ model: SCNPhysicsBehavior) { self.model = model }
    static func of(_ behavior: SCNPhysicsBehavior) -> BehaviorMirror { companion(of: behavior, behaviorKey) { BehaviorMirror(behavior) } }
}

/// Hears of the engine's contacts and tells the program's delegate.
final class ContactRelay: EnginePhysicsContactDelegate {

    private weak var stage: Stage?
    private var touching: [[ObjectIdentifier]: SCNPhysicsContact] = [:]
    private var fresh: Set<[ObjectIdentifier]> = []

    init(_ stage: Stage) { self.stage = stage }

    private func contact(_ contact: EnginePhysicsContact) -> (key: [ObjectIdentifier], made: SCNPhysicsContact)? {
        guard let a = NodeMirror.model(of: contact.nodeA), let b = NodeMirror.model(of: contact.nodeB) else { return nil }
        let made = hidden(SCNPhysicsContact.self).scnx_contact(a, b, point: SCNVector3(Vector3(contact.simdContactPoint)),
            normal: SCNVector3(Vector3(contact.simdContactNormal)), impulse: contact.collisionImpulse, penetration: contact.penetrationDistance, fraction: 0)
        return ([ObjectIdentifier(a), ObjectIdentifier(b)].sorted { $0 < $1 }, made)
    }
    private var target: (SCNPhysicsWorld, SCNPhysicsContactDelegate)? {
        guard let world = stage?.scene?.physicsWorld, let delegate = world.contactDelegate else { return nil }
        return (world, delegate)
    }
    func physicsWorld(_ world: EnginePhysicsWorld, didBegin contact: EnginePhysicsContact) {
        guard let (key, made) = self.contact(contact), touching[key] == nil else { return }
        touching[key] = made
        fresh.insert(key)
        if let (world, delegate) = target { delegate.physicsWorld?(world, didBegin: made) }
    }
    func physicsWorld(_ world: EnginePhysicsWorld, didEnd contact: EnginePhysicsContact) {
        guard let (key, made) = self.contact(contact), touching.removeValue(forKey: key) != nil else { return }
        if let (world, delegate) = target { delegate.physicsWorld?(world, didEnd: made) }
    }
    /// Tells of the contacts that go on.
    func goOn() {
        defer { fresh = [] }
        guard let (world, delegate) = target else { return }
        for (key, made) in touching where !fresh.contains(key) { delegate.physicsWorld?(world, didUpdate: made) }
    }
}

extension Stage {

    // MARK: Following the program's objects

    func sync(_ body: SCNPhysicsBody, on node: NodeMirror) {
        let mirror = BodyMirror.of(body), engine = mirror.engine
        mirror.node = node
        node.body = body
        bodies.append(mirror)
        let geometry = body.physicsShape == nil ? node.model?.geometry : nil
        if !mirror.isShaped || mirror.shape !== body.physicsShape || mirror.geometry !== geometry {
            mirror.isShaped = true
            mirror.shape = body.physicsShape
            mirror.geometry = geometry
            // The engine takes a shape when a body joins a world.
            node.engine.enginePhysicsBody = nil
            engine.physicsShape = body.physicsShape.map(engineShape) ?? geometry.map { geometry in
                let scale = node.model.map(\.worldScale) ?? SIMD3(1, 1, 1)
                return EnginePhysicsShape(geometry: solid(of: geometry), options: [
                    .type: body.type == .static ? SCNPhysicsShape.ShapeType.concavePolyhedron.rawValue : SCNPhysicsShape.ShapeType.convexHull.rawValue, .scale: scale])
            }
        }
        func set<Value: Equatable>(_ path: ReferenceWritableKeyPath<EnginePhysicsBody, Value>, _ value: Value) { if engine[keyPath: path] != value { engine[keyPath: path] = value } }
        set(\.type, .init(rawValue: body.type.rawValue) ?? .dynamic)
        set(\.mass, body.mass)
        // QUIRK: two bodies' frictions multiply, and so do their restitutions. Observed on macOS 27 by how far a box slides and how
        // high a ball bounces; pinned by the bounce and the slide in Tests/main.swift. The engine takes the root of the product of
        // two frictions and the greater of two restitutions, so the squares give the same, for restitutions when both are equal.
        set(\.friction, body.friction * body.friction)
        set(\.restitution, body.restitution * body.restitution)
        set(\.rollingFriction, body.rollingFriction)
        set(\.damping, body.damping)
        set(\.angularDamping, body.angularDamping)
        set(\.isAffectedByGravity, body.isAffectedByGravity)
        set(\.allowsResting, body.allowsResting)
        set(\.continuousCollisionDetectionThreshold, body.continuousCollisionDetectionThreshold)
        set(\.categoryBitMask, Int(bitPattern: UInt(body.categoryBitMask)))
        set(\.collisionBitMask, Int(bitPattern: UInt(body.collisionBitMask)))
        set(\.contactTestBitMask, Int(bitPattern: UInt(body.contactTestBitMask)))
        if node.engine.enginePhysicsBody !== engine { node.engine.enginePhysicsBody = engine }
    }

    /// The engine's geometry for a geometry, as the solid it is where the engine has one.
    private func solid(of geometry: SCNGeometry) -> EngineGeometry {
        let plain = engineGeometry(geometry), mirror = Self.mirror(of: geometry)
        if let solid = mirror.solid { return solid }
        let made: EngineGeometry
        switch geometry {
        case let ball as SCNSphere: made = EngineSphere(radius: ball.radius)
        case let box as SCNBox where box.chamferRadius == 0: made = EngineBox(width: box.width, height: box.height, length: box.length, chamferRadius: 0)
        case let capsule as SCNCapsule: made = EngineCapsule(capRadius: capsule.capRadius, height: capsule.height)
        case let floor as SCNFloor:
            let flat = EngineFloor()
            flat.width = floor.width
            flat.length = floor.length
            made = flat
        default: made = plain
        }
        mirror.solid = made
        return made
    }

    private func engineShape(_ shape: SCNPhysicsShape) -> EnginePhysicsShape {
        var options: [EnginePhysicsShape.Option: Any] = [:]
        for (key, value) in shape.options ?? [:] {
            switch key {
            case .type: options[.type] = (value as? SCNPhysicsShape.ShapeType)?.rawValue ?? value as? String
            case .scale: if let scale = value as? NSValue { options[.scale] = scale.scnVector3Value.floats }
            default: break
            }
        }
        switch shape.sourceObject {
        case let geometry as SCNGeometry: return EnginePhysicsShape(geometry: solid(of: geometry), options: options)
        case let node as SCNNode: return EnginePhysicsShape(node: copy(of: node), options: options)
        case let shapes as [SCNPhysicsShape]:
            let transforms = shape.transforms?.map { EngineMatrix4($0.scnMatrix4Value.floats) as Any }
            return EnginePhysicsShape(shapes: shapes.map(engineShape), transforms: transforms)
        default: return EnginePhysicsShape(shapes: [], transforms: nil)
        }
    }
    /// A tree of only places and solids, so that a node's shape doesn't take it from where it is.
    private func copy(of node: SCNNode) -> EngineNode {
        let made = EngineNode()
        made.simdPivot = node.pivot.floats
        made.simdTransform = node.transform.floats
        made.geometry = node.geometry.map(solid)
        for child in node.childNodes { made.addChildNode(copy(of: child)) }
        return made
    }

    func syncPhysics(_ scene: SCNScene) {
        guard let world = scene.physicsWorld else { return }
        let all = world.allBehaviors
        guard !bodies.isEmpty || !all.isEmpty || !behaviors.isEmpty else { return }
        let engine = self.engine.enginePhysicsWorld
        let gravity = EngineVector3(world.gravity.floats)
        if engine.gravity != gravity { engine.gravity = gravity }
        engine.speed = world.speed
        engine.timeStep = world.timeStep
        if engine.contactDelegate !== relay { engine.contactDelegate = relay }
        let now = all.map(BehaviorMirror.of)
        for old in behaviors where !now.contains(where: { $0 === old }) {
            if let joint = old.engine { engine.removeBehavior(joint) }
            old.engine = nil
        }
        behaviors = now
        for behavior in now { sync(behavior, in: engine) }
    }

    private func sync(_ behavior: BehaviorMirror, in world: EnginePhysicsWorld) {
        func body(_ body: SCNPhysicsBody) -> EnginePhysicsBody { BodyMirror.of(body).engine }
        func place(_ v: SCNVector3) -> EngineVector3 { EngineVector3(v.floats) }
        func list(_ v: SCNVector3) -> [Double] { [v.x, v.y, v.z] }
        /// Makes the joint again when its numbers have changed.
        func join(_ numbers: [Double], _ make: () -> EnginePhysicsBehavior) {
            guard behavior.engine == nil || behavior.numbers != numbers else { return }
            if let old = behavior.engine { world.removeBehavior(old) }
            behavior.numbers = numbers
            let made = make()
            behavior.engine = made
            world.addBehavior(made)
        }
        func identity(_ body: SCNPhysicsBody?) -> Double { body.map { Double(ObjectIdentifier($0).hashValue) } ?? 0 }
        switch behavior.model {
        case let hinge as SCNPhysicsHingeJoint:
            join(list(hinge.axisA) + list(hinge.anchorA) + list(hinge.axisB) + list(hinge.anchorB) + [identity(hinge.bodyB)]) {
                if let other = hinge.bodyB {
                    return EnginePhysicsHingeJoint(bodyA: body(hinge.bodyA), axisA: place(hinge.axisA), anchorA: place(hinge.anchorA),
                                                   bodyB: body(other), axisB: place(hinge.axisB), anchorB: place(hinge.anchorB))
                }
                return EnginePhysicsHingeJoint(body: body(hinge.bodyA), axis: place(hinge.axisA), anchor: place(hinge.anchorA))
            }
        case let ball as SCNPhysicsBallSocketJoint:
            join(list(ball.anchorA) + list(ball.anchorB) + [identity(ball.bodyB)]) {
                if let other = ball.bodyB {
                    return EnginePhysicsBallSocketJoint(bodyA: body(ball.bodyA), anchorA: place(ball.anchorA), bodyB: body(other), anchorB: place(ball.anchorB))
                }
                return EnginePhysicsBallSocketJoint(body: body(ball.bodyA), anchor: place(ball.anchorA))
            }
        case let slider as SCNPhysicsSliderJoint:
            join(list(slider.axisA) + list(slider.anchorA) + list(slider.axisB) + list(slider.anchorB) + [identity(slider.bodyB)]) {
                if let other = slider.bodyB {
                    return EnginePhysicsSliderJoint(bodyA: body(slider.bodyA), axisA: place(slider.axisA), anchorA: place(slider.anchorA),
                                                    bodyB: body(other), axisB: place(slider.axisB), anchorB: place(slider.anchorB))
                }
                return EnginePhysicsSliderJoint(body: body(slider.bodyA), axis: place(slider.axisA), anchor: place(slider.anchorA))
            }
            guard let engine = behavior.engine as? EnginePhysicsSliderJoint else { return }
            // The engine takes limits that are equal for none.
            let isLimited = slider.minimumLinearLimit.isFinite && slider.maximumLinearLimit.isFinite
            let low = isLimited ? slider.minimumLinearLimit : 0, high = isLimited ? slider.maximumLinearLimit : 0
            if engine.minimumLinearLimit != low { engine.minimumLinearLimit = low }
            if engine.maximumLinearLimit != high { engine.maximumLinearLimit = high }
            if engine.motorTargetLinearVelocity != slider.motorTargetLinearVelocity {
                engine.motorTargetLinearVelocity = slider.motorTargetLinearVelocity
                engine.motorMaximumForce = slider.motorMaximumForce
            }
        case let cone as SCNPhysicsConeTwistJoint:
            // A cone's limits aren't kept: the bodies turn freely about the point they share.
            func origin(_ m: SCNMatrix4) -> SCNVector3 { SCNVector3(x: m.m41, y: m.m42, z: m.m43) }
            join(list(origin(cone.frameA)) + list(origin(cone.frameB)) + [identity(cone.bodyB)]) {
                if let other = cone.bodyB {
                    return EnginePhysicsBallSocketJoint(bodyA: body(cone.bodyA), anchorA: place(origin(cone.frameA)), bodyB: body(other), anchorB: place(origin(cone.frameB)))
                }
                return EnginePhysicsBallSocketJoint(body: body(cone.bodyA), anchor: place(origin(cone.frameA)))
            }
        default: break
        }
    }

    // MARK: Moving on

    func advancePhysics(by delta: Double) {
        guard let world = scene?.physicsWorld else { return }
        guard !bodies.isEmpty else { return engine.advance(by: delta) }
        if bodies.contains(where: { $0.engine.engineBody == nil && !$0.waiting.isEmpty }) {
            // A step of no time puts new bodies in the world.
            engine.advance(by: 0)
            for body in bodies where body.engine.engineBody != nil {
                let waiting = body.waiting
                body.waiting = []
                for change in waiting { change() }
            }
        }
        let vehicles = behaviors.filter { $0.model is SCNPhysicsVehicle }
        let isHeld = bodies.contains { body in
            let a = body.model.velocityFactor, b = body.model.angularVelocityFactor
            return a.x != 1 || a.y != 1 || a.z != 1 || b.x != 1 || b.y != 1 || b.z != 1
        }
        if delta > 0, !fields.isEmpty || !vehicles.isEmpty || isHeld, world.timeStep > 0, world.speed > 0 {
            // What pushes all the time has to push before each step.
            let step = world.timeStep
            owed = min(owed + delta * world.speed, step * 8)
            if owed < step { engine.advance(by: 0) }
            while owed >= step - 1e-9 {
                owed -= step
                pushFields(step)
                for vehicle in vehicles { drive(vehicle, step) }
                if isHeld { hold(world) }
                engine.advance(by: step / world.speed + 2e-9)
            }
        } else {
            engine.advance(by: delta)
        }
        if delta > 0 { relay.goOn() }
    }

    private func pushFields(_ step: Double) {
        guard !fields.isEmpty else { return }
        for body in bodies where body.model.type == .dynamic {
            guard let engine = body.engine.engineBody else { continue }
            let place = Vector3(engine.worldCenterOfMass), velocity = Vector3(engine.linearVelocity), mass = Double(engine.mass), charge = Double(body.model.charge)
            var isAlone = false
            for wantsExclusive in [true, false] where !isAlone {
                for (node, field) in fields where field.isExclusive == wantsExclusive && UInt(field.categoryBitMask) & UInt(body.model.categoryBitMask) != 0 {
                    let world = node.engine.simdWorldTransform
                    guard let force = force(of: field, world: world, at: place, velocity: velocity, mass: mass, charge: charge) else { continue }
                    engine.applyForce(SCNVector3(force).floats)
                    isAlone = isAlone || wantsExclusive
                }
            }
        }
    }

    private func force(of field: SCNPhysicsField, world: simd_float4x4, at place: Vector3, velocity: Vector3, mass: Double, charge: Double) -> Vector3? {
        let kinds: [FieldModel.Kind] = [.drag, .vortex, .radialGravity, .linearGravity,
            .noise(smoothness: hidden(field).scnx_smoothness, speed: hidden(field).scnx_animationSpeed),
            .turbulence(smoothness: hidden(field).scnx_smoothness, speed: hidden(field).scnx_animationSpeed), .spring, .electric, .magnetic]
        let kind = hidden(field).scnx_kind
        var model = FieldModel(kinds.indices.contains(kind) ? kinds[kind] : .drag)
        model.strength = field.strength
        model.falloffExponent = field.falloffExponent
        model.minimumDistance = field.minimumDistance
        model.halfExtent = Vector3(field.halfExtent)
        model.isEllipsoid = field.usesEllipsoidalExtent
        model.isOutside = field.scope == .outsideExtent
        model.offset = Vector3(field.offset)
        model.direction = Vector3(field.direction)
        let inverse = world.inverse
        let local = place.transformed(by: inverse)
        guard model.contains(local) else { return nil }
        func turned(_ v: Vector3, by m: simd_float4x4) -> Vector3 {
            let r = m * SIMD4(SCNVector3(v).floats, 0)
            return Vector3(Double(r.x), Double(r.y), Double(r.z))
        }
        if kind == 9 {
            guard let evaluator = hidden(field).scnx_evaluator else { return nil }
            typealias Evaluator = @convention(block) (SCNVector3, SCNVector3, Float, Float, TimeInterval) -> SCNVector3
            return Vector3(unsafeBitCast(evaluator, to: Evaluator.self)(SCNVector3(place), SCNVector3(velocity), Float(mass), Float(charge), time))
        }
        return turned(model.force(at: local, velocity: turned(velocity, by: inverse), mass: mass, charge: charge, time: time), by: world)
    }

    /// Slows bodies along the axes they may not go along.
    private func hold(_ world: SCNPhysicsWorld) {
        for body in bodies where body.model.type == .dynamic {
            guard let engine = body.engine.engineBody else { continue }
            let along = body.model.velocityFactor.floats, about = body.model.angularVelocityFactor.floats
            if along != SIMD3(1, 1, 1) {
                engine.linearVelocity *= along
                // Gravity would still pull a little in each step.
                if body.model.isAffectedByGravity { engine.applyForce(world.gravity.floats * (along - 1) * engine.mass) }
            }
            if about != SIMD3(1, 1, 1) { engine.angularVelocity *= about }
        }
    }

    private func drive(_ behavior: BehaviorMirror, _ step: Double) {
        guard let vehicle = behavior.model as? SCNPhysicsVehicle, let chassis = BodyMirror.existing(vehicle.chassisBody), let body = chassis.engine.engineBody else { return }
        let world = chassis.world, controls = hidden(vehicle).scnx_controls, mass = Double(body.mass)
        func turned(_ v: Vector3) -> Vector3 {
            let r = world * SIMD4(SCNVector3(v).floats, 0)
            return Vector3(Double(r.x), Double(r.y), Double(r.z)).normalized
        }
        let wheels = vehicle.wheels
        if behavior.spins.count != wheels.count {
            behavior.spins = wheels.map { _ in 0 }
            behavior.speeds = behavior.spins
        }
        let center = Vector3(body.worldCenterOfMass), linear = Vector3(body.linearVelocity), angular = Vector3(body.angularVelocity)
        for (index, wheel) in wheels.enumerated() {
            var model = WheelModel()
            model.stiffness = wheel.suspensionStiffness
            model.compression = wheel.suspensionCompression
            model.damping = wheel.suspensionDamping
            model.restLength = wheel.suspensionRestLength
            // The travel is in centimeters.
            model.maximumTravel = wheel.maximumSuspensionTravel / 100
            model.maximumForce = wheel.maximumSuspensionForce
            model.frictionSlip = wheel.frictionSlip
            model.radius = wheel.radius
            let down = Vector3(wheel.steeringAxis).normalized, connection = Vector3(wheel.connectionPosition)
            let steering = Rotation.quaternion(axisAngle: Vector4(-down, controls[index * 3 + 1]))
            let axle = Rotation.rotate(Vector3(wheel.axle).normalized, by: steering)
            let start = connection.transformed(by: world), way = turned(down), side = turned(axle), forward = side.cross(-way).normalized
            let reach = model.restLength + model.maximumTravel + model.radius
            var length = model.restLength + model.maximumTravel
            let hits = engine.enginePhysicsWorld.engine.castRay(from: SCNVector3(start).floats, along: SCNVector3(way * reach).floats, categories: .max, all: true)
            if let hit = hits.filter({ $0.body !== body }).min(by: { $0.fraction < $1.fraction }),
               let spring = model.springLength(ground: Double(hit.fraction) * reach) {
                length = spring
                let arm = Vector3(hit.point) - center, speed = linear + angular.cross(arm)
                let load = model.suspensionForce(length: spring, closing: speed.dot(way), mass: mass)
                body.applyForce(SCNVector3(way * -load).floats, at: SCNVector3(start).floats)
                let along = speed.dot(forward), across = speed.dot(side)
                let push = model.impulses(engine: controls[index * 3], brake: controls[index * 3 + 2], forwardSpeed: along, sideSpeed: across,
                                          load: load, sharedMass: mass / Double(wheels.count), time: step)
                // Pushed at the height of the middle, so that the chassis doesn't roll over.
                let level = Vector3(hit.point) + way * (center - Vector3(hit.point)).dot(way) * 0.9
                body.applyImpulse(SCNVector3(forward * push.forward + side * push.side).floats, at: SCNVector3(level).floats)
                behavior.speeds[index] = model.radius > 0 ? along / model.radius : 0
            } else {
                behavior.speeds[index] *= 0.99
            }
            behavior.spins[index] += behavior.speeds[index] * step
            // The wheel is shown where the ground lets it be.
            let spin = Rotation.quaternion(axisAngle: Vector4(Vector3(wheel.axle).normalized, -behavior.spins[index]))
            let node = NodeMirror.of(wheel.node).engine
            let whole = Rotation.concatenate(Rotation.concatenate(spin, then: steering), then: Vector4(0, 0, 0, 1))
            node.simdPosition = SCNVector3(connection + down * length).floats
            node.simdOrientation = simd_quatf(ix: Float(whole.x), iy: Float(whole.y), iz: Float(whole.z), r: Float(whole.w))
        }
    }

    func speed(of vehicle: SCNPhysicsVehicle) -> Double {
        guard let chassis = BodyMirror.existing(vehicle.chassisBody), let body = chassis.engine.engineBody else { return 0 }
        let velocity = Vector3(body.linearVelocity)
        guard let wheel = vehicle.wheels.first else { return velocity.length }
        let axis = chassis.world * SIMD4(SCNVector3(Vector3(wheel.axle).cross(-Vector3(wheel.steeringAxis))).floats, 0)
        return velocity.dot(Vector3(Double(axis.x), Double(axis.y), Double(axis.z)).normalized)
    }

    // MARK: Questions

    func rays(from: SCNVector3, to: SCNVector3, options: [SCNPhysicsWorld.TestOption: Any]) -> [SCNHitTestResult] {
        if !isSynced { sync() }
        guard !bodies.isEmpty else { return [] }
        let mode = options[.searchMode] as? SCNPhysicsWorld.TestSearchMode ?? (options[.searchMode] as? String).map { .init(rawValue: $0) } ?? .any
        var asked: [EnginePhysicsWorld.TestOption: Any] = [.searchMode: mode == .all ? "all" : mode == .closest ? "closest" : "any"]
        if let mask = options[.collisionBitMask] as? NSNumber { asked[.collisionBitMask] = mask.intValue }
        return engine.enginePhysicsWorld.rayTestWithSegment(from: EngineVector3(from.floats), to: EngineVector3(to.floats), options: asked).compactMap(result)
    }

    /// The solids a body is made of, in the world.
    private func solids(of body: SCNPhysicsBody) -> [ConvexSolid] {
        guard let mirror = BodyMirror.existing(body), let node = mirror.node else { return [] }
        let world = node.engine.simdWorldTransform
        // A shape of its own isn't sized with the node.
        if let shape = body.physicsShape { return solids(of: shape).map { ConvexSolid($0.points.map { $0.transformed(by: world.withoutScale) }) } }
        return node.model?.geometry.map { [ConvexSolid(corners(of: $0).map { $0.transformed(by: world) })] } ?? []
    }
    private func solids(of shape: SCNPhysicsShape) -> [ConvexSolid] {
        let scale = (shape.options?[.scale] as? NSValue).map { Vector3($0.scnVector3Value) } ?? Vector3(1, 1, 1)
        switch shape.sourceObject {
        case let geometry as SCNGeometry: return [ConvexSolid(corners(of: geometry).map { $0 * scale })]
        case let node as SCNNode:
            var found: [ConvexSolid] = []
            func visit(_ child: SCNNode, _ place: SCNMatrix4) {
                if let geometry = child.geometry { found.append(ConvexSolid(corners(of: geometry).map { ($0 * scale).transformed(by: place.floats) })) }
                for next in child.childNodes { visit(next, SCNMatrix4Mult(next.transform, place)) }
            }
            visit(node, SCNMatrix4Identity)
            return found
        case let shapes as [SCNPhysicsShape]:
            return shapes.enumerated().flatMap { index, part in
                let place = shape.transforms.flatMap { index < $0.count ? $0[index].scnMatrix4Value.floats : nil } ?? matrix_identity_float4x4
                return solids(of: part).map { ConvexSolid($0.points.map { $0.transformed(by: place) }) }
            }
        default: return []
        }
    }
    private func corners(of geometry: SCNGeometry) -> [Vector3] {
        if let floor = geometry as? SCNFloor {
            let x = floor.width > 0 ? floor.width / 2 : 1000, z = floor.length > 0 ? floor.length / 2 : 1000
            return (0..<8).map { Vector3($0 & 1 == 0 ? -x : x, $0 & 2 == 0 ? 0 : -100, $0 & 4 == 0 ? -z : z) }
        }
        return Array(Set(positions(of: geometry))).map { Vector3($0) }
    }

    private func mask(_ options: [SCNPhysicsWorld.TestOption: Any]) -> UInt { (options[.collisionBitMask] as? NSNumber)?.uintValue ?? .max }
    private func isEnough(_ found: Int, _ options: [SCNPhysicsWorld.TestOption: Any]) -> Bool {
        let mode = options[.searchMode] as? SCNPhysicsWorld.TestSearchMode ?? (options[.searchMode] as? String).map { .init(rawValue: $0) }
        return mode == .any && found > 0
    }

    func contacts(of body: SCNPhysicsBody, with other: SCNPhysicsBody?, options: [SCNPhysicsWorld.TestOption: Any]) -> [SCNPhysicsContact] {
        if !isSynced { sync() }
        guard let node = BodyMirror.existing(body)?.node?.model else { return [] }
        let own = solids(of: body)
        var found: [SCNPhysicsContact] = []
        for next in bodies where next.model !== body && (other == nil || other === next.model) && UInt(next.model.categoryBitMask) & mask(options) != 0 {
            guard let nextNode = next.node?.model, !isEnough(found.count, options) else { continue }
            for a in own {
                for b in solids(of: next.model) {
                    guard let place = a.separation(from: b), place.distance <= 1e-6 else { continue }
                    found.append(hidden(SCNPhysicsContact.self).scnx_contact(node, nextNode, point: SCNVector3(place.point), normal: SCNVector3(place.normal),
                                                                             impulse: 0, penetration: -min(place.distance, 0), fraction: 0))
                }
            }
        }
        return found
    }

    func sweep(_ shape: SCNPhysicsShape, from: SCNMatrix4, to: SCNMatrix4, options: [SCNPhysicsWorld.TestOption: Any]) -> [SCNPhysicsContact] {
        if !isSynced { sync() }
        let start = from.floats.withoutScale
        let own = solids(of: shape).map { ConvexSolid($0.points.map { $0.transformed(by: start) }) }
        let move = Vector3(to.m41 - from.m41, to.m42 - from.m42, to.m43 - from.m43)
        var found: [SCNPhysicsContact] = []
        for next in bodies where UInt(next.model.categoryBitMask) & mask(options) != 0 {
            guard let node = next.node?.model else { continue }
            for a in own {
                for b in solids(of: next.model) {
                    guard let hit = a.sweep(by: move, against: b) else { continue }
                    found.append(hidden(SCNPhysicsContact.self).scnx_contact(node, node, point: SCNVector3(hit.contact.point), normal: SCNVector3(hit.contact.normal),
                                                                             impulse: 0, penetration: -min(hit.contact.distance, 0), fraction: hit.fraction))
                }
            }
        }
        found.sort { $0.sweepTestFraction < $1.sweepTestFraction }
        let mode = options[.searchMode] as? SCNPhysicsWorld.TestSearchMode ?? (options[.searchMode] as? String).map { .init(rawValue: $0) }
        return mode == nil || mode == .all ? found : Array(found.prefix(1))
    }
}

extension simd_float4x4 {
    var withoutScale: simd_float4x4 {
        func unit(_ v: SIMD4<Float>) -> SIMD4<Float> { let size = simd_length(v); return size > 0 ? v / size : v }
        return simd_float4x4(columns: (unit(columns.0), unit(columns.1), unit(columns.2), columns.3))
    }
}
extension SCNNode {
    /// How large the node's space is in the world, along its axes.
    var worldScale: SIMD3<Float> {
        let m = worldTransform.floats
        func size(_ v: SIMD4<Float>) -> Float { simd_length(SIMD3(v.x, v.y, v.z)) }
        return SIMD3(size(m.columns.0), size(m.columns.1), size(m.columns.2))
    }
}

// MARK: What Objective-C calls

@_cdecl("SCNXBodyPush")
func pushBody(_ body: SCNPhysicsBody, _ kind: Int, _ value: SCNVector4, _ position: SCNVector3) {
    stageLock.lock()
    defer { stageLock.unlock() }
    let mirror = BodyMirror.of(body), engine = mirror.engine
    let vector = EngineVector3(SIMD3(Float(value.x), Float(value.y), Float(value.z)))
    let turn = EngineVector4(SIMD4(Float(value.x), Float(value.y), Float(value.z), Float(value.w)))
    switch kind {
    case 0, 1: mirror.push { engine.applyForce(vector, asImpulse: kind == 1) }
    case 2, 3: mirror.push { engine.applyForce(vector, at: EngineVector3(position.floats), asImpulse: kind == 3) }
    case 4, 5: mirror.push { engine.applyTorque(turn, asImpulse: kind == 5) }
    case 6: mirror.waiting = []
    case 7:
        // The body goes back to where the node is put.
        guard let node = mirror.node, let model = node.model else { return }
        node.engine.simdTransform = model.transform.floats
        node.transform = model.transform
        engine.resetTransform()
    case 8: mirror.push { engine.setResting(value.x != 0) }
    case 9: engine.velocity = vector
    default: engine.angularVelocity = turn
    }
}
@_cdecl("SCNXBodyVelocity")
func bodyVelocity(_ body: SCNPhysicsBody, _ angular: ObjCBool, _ fallback: SCNVector4) -> SCNVector4 {
    stageLock.lock()
    defer { stageLock.unlock() }
    guard let engine = BodyMirror.existing(body)?.engine, engine.engineBody != nil else { return fallback }
    if angular.boolValue {
        let v = SIMD4<Float>(engine.angularVelocity)
        return SCNVector4(x: CGFloat(v.x), y: CGFloat(v.y), z: CGFloat(v.z), w: CGFloat(v.w))
    }
    let v = SIMD3<Float>(engine.velocity)
    return SCNVector4(x: CGFloat(v.x), y: CGFloat(v.y), z: CGFloat(v.z), w: 0)
}
@_cdecl("SCNXBodyRests")
func bodyRests(_ body: SCNPhysicsBody) -> ObjCBool {
    stageLock.lock()
    defer { stageLock.unlock() }
    return ObjCBool(BodyMirror.existing(body)?.engine.isResting ?? false)
}
private func testOptions(_ options: NSDictionary?) -> [SCNPhysicsWorld.TestOption: Any] {
    var made: [SCNPhysicsWorld.TestOption: Any] = [:]
    for (key, value) in options ?? [:] { if let key = key as? String { made[.init(rawValue: key)] = value } }
    return made
}
@_cdecl("SCNXWorldRayTest")
func rayTestWorld(_ stage: AnyObject, _ from: SCNVector3, _ to: SCNVector3, _ options: NSDictionary?) -> Unmanaged<NSArray> {
    stageLock.lock()
    defer { stageLock.unlock() }
    return .passRetained((stage as! Stage).rays(from: from, to: to, options: testOptions(options)) as NSArray)
}
@_cdecl("SCNXWorldContacts")
func contactTestWorld(_ stage: AnyObject, _ body: SCNPhysicsBody, _ other: SCNPhysicsBody?, _ options: NSDictionary?) -> Unmanaged<NSArray> {
    stageLock.lock()
    defer { stageLock.unlock() }
    return .passRetained((stage as! Stage).contacts(of: body, with: other, options: testOptions(options)) as NSArray)
}
@_cdecl("SCNXWorldSweep")
func sweepWorld(_ stage: AnyObject, _ shape: SCNPhysicsShape, _ from: SCNMatrix4, _ to: SCNMatrix4, _ options: NSDictionary?) -> Unmanaged<NSArray> {
    stageLock.lock()
    defer { stageLock.unlock() }
    return .passRetained((stage as! Stage).sweep(shape, from: from, to: to, options: testOptions(options)) as NSArray)
}
@_cdecl("SCNXVehicleSpeed")
func vehicleSpeed(_ vehicle: SCNPhysicsVehicle) -> Double {
    stageLock.lock()
    defer { stageLock.unlock() }
    return BodyMirror.existing(vehicle.chassisBody)?.node?.stage?.speed(of: vehicle) ?? 0
}
