import AppKit
import SceneKitPrivate

// A stage keeps the engine's copy of a scene like the program's objects, moves it on, and holds what it looks like now.

/// One thread at a time moves, draws or asks about scenes.
let stageLock = NSRecursiveLock()

/// Something kept with an object of the program's for as long as it lives.
func companion<Made: AnyObject>(of object: AnyObject, _ key: UnsafeRawPointer, _ make: () -> Made) -> Made {
    if let made = objc_getAssociatedObject(object, key) as? Made { return made }
    let made = make()
    objc_setAssociatedObject(object, key, made, .OBJC_ASSOCIATION_RETAIN)
    return made
}
private func makeKey() -> UnsafeRawPointer { UnsafeRawPointer(UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)) }
private let nodeKey = makeKey(), ownerKey = makeKey(), geometryKey = makeKey(), lightKey = makeKey(), cameraKey = makeKey()
private let constraintKey = makeKey(), systemKey = makeKey()

/// The engine's node for a node, and what of the program's node it was last told.
final class NodeMirror {
    let engine = EngineNode()
    weak var model: SCNNode?
    weak var stage: Stage?
    var transform: SCNMatrix4?
    var pivot: SCNMatrix4?
    var constraints: [SCNConstraint] = []
    var particles: [(system: SCNParticleSystem, engine: EngineParticleSystem)] = []
    var body: SCNPhysicsBody?
    /// The geometry bent by a skinner or a morpher, and what it was bent by.
    var bent: (state: [Float], source: [ObjectIdentifier], geometry: EngineGeometry)?

    init(_ model: SCNNode) { self.model = model }

    static func of(_ node: SCNNode) -> NodeMirror {
        let node = hidden(node).scnx_model as? SCNNode ?? node
        return companion(of: node, nodeKey) {
            let made = NodeMirror(node)
            objc_setAssociatedObject(made.engine, ownerKey, Weak(made), .OBJC_ASSOCIATION_RETAIN)
            return made
        }
    }
    static func existing(_ node: SCNNode) -> NodeMirror? { objc_getAssociatedObject(node, nodeKey) as? NodeMirror }
    /// The program's node for one of the engine's.
    static func model(of engine: EngineNode) -> SCNNode? { (objc_getAssociatedObject(engine, ownerKey) as? Weak)?.mirror?.model }

    private final class Weak {
        weak var mirror: NodeMirror?
        init(_ mirror: NodeMirror) { self.mirror = mirror }
    }
}

final class GeometryMirror {
    var engine = EngineGeometry()
    var sources: [SCNGeometrySource] = []
    var elements: [SCNGeometryElement] = []
    var materials: [SCNMaterial]?
    /// The solid the physics takes the geometry for, made when a body needs it.
    var solid: EngineGeometry?
}

/// A particle system's copies in the engine, one for each node it's on.
final class SystemMirror {
    let copies = NSHashTable<EngineParticleSystem>.weakObjects()
}

final class Stage: NSObject {

    private(set) weak var scene: SCNScene?
    let engine = EngineScene()
    /// Where frames are seen from when that isn't one of the scene's nodes.
    let eye = EngineNode()
    /// Nodes that look different from their models in each frame.
    var bentNodes: [NodeMirror] = []
    var leveledNodes: [NodeMirror] = []
    var bodies: [BodyMirror] = []
    var fields: [(node: NodeMirror, field: SCNPhysicsField)] = []
    var behaviors: [BehaviorMirror] = []
    lazy var relay = ContactRelay(self)
    /// Time that the physics hasn't taken a step for.
    var owed = 0.0
    var time = 0.0
    private(set) var isSynced = false

    init(_ scene: SCNScene) { self.scene = scene }

    // MARK: Following the program's objects

    func sync() {
        guard let scene else { return }
        isSynced = true
        bentNodes = []
        leveledNodes = []
        bodies = []
        fields = []
        let tops = [hidden(scene).scnx_root] + hidden(scene).scnx_particleNodes
        arrange(tops.map { NodeMirror.of($0).engine }, under: engine.rootNode)
        for node in tops { sync(node) }
        syncPhysics(scene)
    }

    private func arrange(_ children: [EngineNode], under parent: EngineNode) {
        let now = parent.childNodes
        guard now.count != children.count || !zip(now, children).allSatisfy({ $0 === $1 }) else { return }
        for child in now where !children.contains(where: { $0 === child }) { child.removeFromParentNode() }
        for (index, child) in children.enumerated() {
            guard index >= parent.childNodes.count || parent.childNodes[index] !== child else { continue }
            if child.parent != nil { child.removeFromParentNode() }
            parent.insertChildNode(child, at: index)
        }
    }

    private func sync(_ node: SCNNode) {
        let mirror = NodeMirror.of(node), engine = mirror.engine
        mirror.stage = self
        let pivot = node.pivot
        if mirror.pivot.map({ !SCNMatrix4EqualToMatrix4($0, pivot) }) ?? !SCNMatrix4IsIdentity(pivot) { engine.simdPivot = pivot.floats }
        mirror.pivot = pivot
        // What moved a node other than the program stays, until the program moves it. Constraints that aren't incremental start over.
        let transform = node.transform, constraints = node.constraints ?? []
        if mirror.transform.map({ !SCNMatrix4EqualToMatrix4($0, transform) }) ?? true
            || node.physicsBody == nil && !constraints.isEmpty && constraints.allSatisfy({ !$0.isIncremental }) {
            engine.simdTransform = transform.floats
            mirror.transform = transform
        }
        if engine.isHidden != node.isHidden { engine.isHidden = node.isHidden }
        if engine.opacity != node.opacity { engine.opacity = node.opacity }
        if engine.renderingOrder != node.renderingOrder { engine.renderingOrder = node.renderingOrder }
        if engine.categoryBitMask != Int(bitPattern: UInt(node.categoryBitMask)) { engine.categoryBitMask = Int(bitPattern: UInt(node.categoryBitMask)) }
        if engine.castsShadow != node.castsShadow { engine.castsShadow = node.castsShadow }
        if engine.isPaused != node.isPaused { engine.isPaused = node.isPaused }
        if engine.name != node.name { engine.name = node.name }

        if node.skinner != nil || !(node.morpher?.targets.isEmpty ?? true) {
            bentNodes.append(mirror)
        } else {
            mirror.bent = nil
            show(node.geometry.map(engineGeometry), on: engine)
        }
        if node.geometry?.levelsOfDetail?.isEmpty == false { leveledNodes.append(mirror) }
        let light = node.light.map(engineLight)
        if engine.light !== light { engine.light = light }
        let camera = node.camera.map(engineCamera)
        if engine.camera !== camera { engine.camera = camera }
        sync(constraints, on: mirror)
        sync(node.particleSystems ?? [], on: mirror)
        if let body = node.physicsBody { sync(body, on: mirror) } else if mirror.body != nil {
            engine.enginePhysicsBody = nil
            mirror.body = nil
        }
        if let field = node.physicsField, field.isActive { fields.append((mirror, field)) }

        let children = node.childNodes
        arrange(children.map { NodeMirror.of($0).engine }, under: engine)
        for child in children { sync(child) }
    }

    func show(_ geometry: EngineGeometry?, on node: EngineNode) { if node.geometry !== geometry { node.geometry = geometry } }

    // MARK: Constraints

    private func sync(_ constraints: [SCNConstraint], on mirror: NodeMirror) {
        let made = constraints.map(engineConstraint)
        guard constraints.count != mirror.constraints.count || !zip(constraints, mirror.constraints).allSatisfy({ $0 === $1 }) else { return }
        mirror.constraints = constraints
        mirror.engine.constraints = made.isEmpty ? nil : made
    }

    private func engineConstraint(_ constraint: SCNConstraint) -> EngineConstraint {
        let engine: EngineConstraint = companion(of: constraint, constraintKey) { Self.makeConstraint(constraint) }
        if engine.isEnabled != constraint.isEnabled { engine.isEnabled = constraint.isEnabled }
        if engine.influenceFactor != constraint.influenceFactor { engine.influenceFactor = constraint.influenceFactor }
        engine.isIncremental = constraint.isIncremental
        func place(_ v: SCNVector3) -> EngineVector3 { EngineVector3(v.floats) }
        switch (constraint, engine) {
        case (let from as SCNLookAtConstraint, let to as EngineLookAtConstraint):
            to.target = from.target.map { NodeMirror.of($0).engine }
            to.targetOffset = place(from.targetOffset)
            to.localFront = place(from.localFront)
            to.worldUp = place(from.worldUp)
            to.isGimbalLockEnabled = from.isGimbalLockEnabled
        case (let from as SCNBillboardConstraint, let to as EngineBillboardConstraint):
            to.freeAxes = EngineBillboardAxis(rawValue: from.freeAxes.rawValue)
        case (let from as SCNDistanceConstraint, let to as EngineDistanceConstraint):
            to.target = from.target.map { NodeMirror.of($0).engine }
            to.minimumDistance = from.minimumDistance
            to.maximumDistance = from.maximumDistance >= CGFloat(Float.greatestFiniteMagnitude) ? .infinity : from.maximumDistance
        case (let from as SCNAccelerationConstraint, let to as EngineAccelerationConstraint):
            to.maximumLinearAcceleration = from.maximumLinearAcceleration
            to.maximumLinearVelocity = from.maximumLinearVelocity
            to.decelerationDistance = from.decelerationDistance
            to.damping = from.damping
        default: break
        }
        return engine
    }

    private static func makeConstraint(_ constraint: SCNConstraint) -> EngineConstraint {
        /// A constraint that puts a node where a function says.
        func moving(world: Bool = true, _ body: @escaping (EngineNode, simd_float4x4) -> simd_float4x4) -> EngineConstraint {
            EngineTransformConstraint(inWorldSpace: world) { node, matrix in EngineMatrix4(body(node, simd_float4x4(engine: matrix))) }
        }
        switch constraint {
        case is SCNLookAtConstraint: return EngineLookAtConstraint(target: nil)
        case is SCNBillboardConstraint: return EngineBillboardConstraint()
        case is SCNDistanceConstraint: return EngineDistanceConstraint(target: nil)
        case is SCNAccelerationConstraint: return EngineAccelerationConstraint()
        case let own as SCNTransformConstraint:
            return moving(world: hidden(own).scnx_isWorld) { [weak own] node, matrix in
                guard let own, let model = NodeMirror.model(of: node) else { return matrix }
                let block = unsafeBitCast(hidden(own).scnx_block, to: (@convention(block) (SCNNode, SCNMatrix4) -> SCNMatrix4).self)
                return block(model, SCNMatrix4(matrix)).floats
            }
        case let own as SCNReplicatorConstraint:
            return moving { [weak own] node, matrix in own.map { replicate($0, node, matrix) } ?? matrix }
        case let own as SCNSliderConstraint:
            return moving { [weak own] node, matrix in own.map { slide($0, node, matrix) } ?? matrix }
        case let own as SCNAvoidOccluderConstraint:
            return moving { [weak own] node, matrix in own.map { avoid($0, node, matrix) } ?? matrix }
        case let own as SCNIKConstraint:
            return moving { [weak own] node, matrix in own.map { reach($0, node, matrix) } ?? matrix }
        default: return moving { $1 }
        }
    }

    /// The place, turn and size of another node, each with an offset, where they're to be copied.
    private static func replicate(_ constraint: SCNReplicatorConstraint, _ node: EngineNode, _ matrix: simd_float4x4) -> simd_float4x4 {
        guard let target = constraint.target else { return matrix }
        let own = SCNNode(), other = SCNNode()
        own.transform = SCNMatrix4(matrix)
        other.transform = SCNMatrix4(NodeMirror.of(target).engine.simdWorldTransform)
        if constraint.replicatesPosition { own.position = SCNVector3(Vector3(other.position) + Vector3(constraint.positionOffset)) }
        if constraint.replicatesOrientation {
            own.orientation = SCNVector4(Rotation.concatenate(Vector4(constraint.orientationOffset), then: Vector4(other.orientation)))
        }
        if constraint.replicatesScale { own.scale = SCNVector3(Vector3(other.scale) * Vector3(constraint.scaleOffset)) }
        return own.transform.floats
    }

    /// Kept out of what's in a radius, by going around it.
    private static func slide(_ constraint: SCNSliderConstraint, _ node: EngineNode, _ matrix: simd_float4x4) -> simd_float4x4 {
        guard let root = root(of: node) else { return matrix }
        var matrix = matrix
        let offset = Vector3(constraint.offset), radius = constraint.radius
        var place = Vector3(SIMD3(matrix.columns.3.x, matrix.columns.3.y, matrix.columns.3.z)) + offset
        for _ in 0..<4 {
            var pushed = false
            for (box, other) in boxes(under: root, category: UInt(constraint.collisionCategoryBitMask), except: node) {
                // The nearest place of the other's box, in its own space.
                let inside = place.transformed(by: other.inverse)
                let nearest = Vector3(simd_clamp(inside, box.low, box.high)).transformed(by: other)
                let away = place - nearest
                if inside == simd_clamp(inside, box.low, box.high) {
                    let middle = ((box.low + box.high) / 2).transformed(by: other)
                    let out = (place - middle).length > 0 ? (place - middle).normalized : Vector3(0, 1, 0)
                    place += out * radius
                    pushed = true
                } else if away.length < radius - 1e-9 {
                    place = nearest + away.normalized * radius
                    pushed = true
                }
            }
            if !pushed { break }
        }
        let moved = SCNVector3(place - offset).floats
        matrix.columns.3 = SIMD4(moved, 1)
        return matrix
    }

    /// Moved up to what hides a target.
    private static func avoid(_ constraint: SCNAvoidOccluderConstraint, _ node: EngineNode, _ matrix: simd_float4x4) -> simd_float4x4 {
        guard let target = constraint.target, let root = root(of: node) else { return matrix }
        let from = NodeMirror.of(target).engine.simdWorldPosition, to = SIMD3(matrix.columns.3.x, matrix.columns.3.y, matrix.columns.3.z)
        let hits = root.hitTestWithSegment(from: EngineVector3(from), to: EngineVector3(to), options: [
            EngineHitTestOption.searchMode.rawValue: 1, EngineHitTestOption.backFaceCulling.rawValue: false,
            EngineHitTestOption.categoryBitMask.rawValue: Int(bitPattern: UInt(constraint.occluderCategoryBitMask))])
        let targetNode = NodeMirror.of(target).engine
        // The header calls the delegate never nil, though it is until it's set.
        let delegate = constraint.value(forKey: "delegate") as? SCNAvoidOccluderConstraintDelegate
        for hit in hits where !isNode(hit.node, in: node) && !isNode(hit.node, in: targetNode) {
            guard let occluder = NodeMirror.model(of: hit.node), let model = NodeMirror.model(of: node) else { continue }
            if delegate?.avoidOccluderConstraint?(constraint, shouldAvoidOccluder: occluder, for: model) == false { continue }
            delegate?.avoidOccluderConstraint?(constraint, didAvoidOccluder: occluder, for: model)
            var moved = matrix
            let way = simd_normalize(from - to)
            moved.columns.3 = SIMD4(hit.simdWorldCoordinates + way * Float(constraint.bias), 1)
            return moved
        }
        return matrix
    }

    /// Turns the joints of a chain so its end, which has the constraint, is at a place.
    private static func reach(_ constraint: SCNIKConstraint, _ node: EngineNode, _ matrix: simd_float4x4) -> simd_float4x4 {
        let root = NodeMirror.of(constraint.chainRootNode).engine
        var chain: [EngineNode] = []
        var next = node.parent
        while let joint = next {
            chain.insert(joint, at: 0)
            if joint === root { break }
            next = joint.parent
        }
        guard chain.first === root else { return matrix }
        let limits = chain.map { joint in NodeMirror.model(of: joint).map { constraint.maxAllowedRotationAngle(forJoint: $0) } ?? 180 }
        let turns = InverseKinematics.solve(points: (chain + [node]).map { Vector3($0.simdWorldPosition) },
                                            target: Vector3(constraint.targetPosition), limits: limits.map { Double($0) })
        // Each turn is in the world, and carries what's below the joint with it.
        let starts = chain.map { $0.simdWorldOrientation }
        for (index, joint) in chain.enumerated() {
            let turn = turns[index]
            joint.simdWorldOrientation = simd_quatf(ix: Float(turn.x), iy: Float(turn.y), iz: Float(turn.z), r: Float(turn.w)) * starts[index]
        }
        return node.simdWorldTransform
    }

    private static func root(of node: EngineNode) -> EngineNode? {
        var top: EngineNode? = node
        while let next = top?.parent { top = next }
        return top
    }
    private static func isNode(_ node: EngineNode, in tree: EngineNode) -> Bool {
        var next: EngineNode? = node
        while let now = next {
            if now === tree { return true }
            next = now.parent
        }
        return false
    }
    private static func boxes(under root: EngineNode, category: UInt, except: EngineNode) -> [((low: Vector3, high: Vector3), simd_float4x4)] {
        var found: [((low: Vector3, high: Vector3), simd_float4x4)] = []
        root.enumerateHierarchy { node, _ in
            guard !isNode(node, in: except), let model = NodeMirror.model(of: node), let body = model.physicsBody,
                  UInt(body.categoryBitMask) & category != 0, let geometry = node.geometry else { return }
            let box = geometry.boundingBox
            found.append(((Vector3(SIMD3<Float>(box.min)), Vector3(SIMD3<Float>(box.max))), node.simdWorldTransform))
        }
        return found
    }

    // MARK: Particles

    private func sync(_ systems: [SCNParticleSystem], on mirror: NodeMirror) {
        if systems.count != mirror.particles.count || !zip(systems, mirror.particles).allSatisfy({ $0 === $1.system }) {
            let old = mirror.particles
            for entry in old where !systems.contains(where: { $0 === entry.system }) { mirror.engine.removeParticleSystem(entry.engine) }
            mirror.particles = systems.map { system in
                if let kept = old.first(where: { $0.system === system }) { return kept }
                let made = EngineParticleSystem()
                companion(of: system, systemKey) { SystemMirror() }.copies.add(made)
                mirror.engine.addParticleSystem(made)
                return (system, made)
            }
        }
        for entry in mirror.particles { push(entry.system, to: entry.engine) }
    }

    static func reset(_ system: SCNParticleSystem) {
        for copy in companion(of: system, systemKey, { SystemMirror() }).copies.allObjects { copy.reset() }
    }

    // MARK: Moving on

    func advance(by delta: Double) {
        guard isSynced else { return }
        time += delta
        advancePhysics(by: delta)
    }
}

extension simd_float4x4 {
    init(engine m: EngineMatrix4) {
        self.init(columns: (SIMD4(m.m11, m.m12, m.m13, m.m14), SIMD4(m.m21, m.m22, m.m23, m.m24),
                            SIMD4(m.m31, m.m32, m.m33, m.m34), SIMD4(m.m41, m.m42, m.m43, m.m44)))
    }
}
extension Vector3 {
    func transformed(by m: simd_float4x4) -> Vector3 {
        let p = m * SIMD4(Float(x), Float(y), Float(z), 1)
        return Vector3(Double(p.x), Double(p.y), Double(p.z))
    }
}

// MARK: What Objective-C calls

@_cdecl("SCNXStageMake")
func makeStage(_ scene: SCNScene) -> Unmanaged<AnyObject> { .passRetained(Stage(scene)) }
@_cdecl("SCNXStageSync")
func syncStage(_ stage: AnyObject) {
    stageLock.lock()
    defer { stageLock.unlock() }
    (stage as! Stage).sync()
}
@_cdecl("SCNXStageAdvance")
func advanceStage(_ stage: AnyObject, _ delta: Double) {
    stageLock.lock()
    defer { stageLock.unlock() }
    (stage as! Stage).advance(by: delta)
}

/// The mirror of a node that's shown in the scene it's in now.
func shown(_ node: SCNNode) -> NodeMirror? {
    let node = hidden(node).scnx_model as? SCNNode ?? node
    guard let mirror = NodeMirror.existing(node), let stage = mirror.stage, stage.scene != nil, hidden(node).scnx_owningScene() === stage.scene else { return nil }
    return mirror
}
@_cdecl("SCNXShownTransform")
func shownTransform(_ node: SCNNode, _ local: UnsafeMutablePointer<SCNMatrix4>, _ world: UnsafeMutablePointer<SCNMatrix4>) -> ObjCBool {
    stageLock.lock()
    defer { stageLock.unlock() }
    guard let mirror = shown(node) else { return false }
    local.pointee = SCNMatrix4(mirror.engine.simdTransform)
    world.pointee = SCNMatrix4(mirror.engine.simdWorldTransform)
    return true
}
func shownWorld(_ node: SCNNode) -> SCNMatrix4 { shown(node).map { SCNMatrix4($0.engine.simdWorldTransform) } ?? node.worldTransform }

@_cdecl("SCNXParticlesReset")
func resetParticles(_ system: SCNParticleSystem) { Stage.reset(system) }

// MARK: Lights and cameras

extension Stage {

    func engineLight(_ light: SCNLight) -> EngineLight {
        let engine: EngineLight = companion(of: light, lightKey) { EngineLight() }
        engine.type = .init(rawValue: light.type.rawValue)
        engine.color = engineColor(light.color) ?? SIMD4(1, 1, 1, 1)
        engine.intensity = light.intensity
        engine.temperature = light.temperature
        engine.castsShadow = light.castsShadow
        engine.attenuationStartDistance = light.attenuationStartDistance
        engine.attenuationEndDistance = light.attenuationEndDistance
        engine.attenuationFalloffExponent = light.attenuationFalloffExponent
        engine.spotInnerAngle = light.spotInnerAngle
        engine.spotOuterAngle = light.spotOuterAngle
        engine.shadowColor = engineColor(light.shadowColor) ?? SIMD4(0, 0, 0, 0.5)
        engine.shadowBias = light.shadowBias
        engine.maximumShadowDistance = light.maximumShadowDistance
        engine.shadowRadius = light.shadowRadius
        engine.shadowSampleCount = Int(light.shadowSampleCount)
        engine.shadowMapSize = light.shadowMapSize
        engine.categoryBitMask = Int(bitPattern: UInt(light.categoryBitMask))
        return engine
    }

    func engineCamera(_ camera: SCNCamera) -> EngineCamera {
        let engine: EngineCamera = companion(of: camera, cameraKey) { EngineCamera() }
        engine.usesOrthographicProjection = camera.usesOrthographicProjection
        engine.projectionDirection = .init(rawValue: camera.projectionDirection.rawValue) ?? .vertical
        engine.fieldOfView = camera.fieldOfView
        engine.orthographicScale = camera.orthographicScale
        engine.zNear = camera.zNear
        engine.zFar = camera.zFar
        // A projection of the program's own is taken apart, for what the engine can do of it.
        let own = camera.projectionTransform(withViewportSize: CGSize(width: 1, height: 1)), plain = projection(camera, 1)
        if !SCNMatrix4EqualToMatrix4(own, plain), own.m22 != 0 {
            engine.projectionDirection = .vertical
            if own.m34 != 0 {
                engine.usesOrthographicProjection = false
                engine.fieldOfView = 2 * atan(1 / own.m22) * 180 / .pi
                if own.m33 != 1, own.m33 != -1 {
                    engine.zNear = own.m43 / (own.m33 - 1)
                    engine.zFar = own.m43 / (own.m33 + 1)
                }
            } else if own.m33 != 0 {
                engine.usesOrthographicProjection = true
                engine.orthographicScale = 1 / own.m22
                engine.zNear = (own.m43 + 1) / own.m33
                engine.zFar = (own.m43 - 1) / own.m33
            }
        }
        return engine
    }

    // MARK: Geometry

    static func mirror(of geometry: SCNGeometry) -> GeometryMirror { companion(of: geometry, geometryKey) { GeometryMirror() } }

    func engineGeometry(_ geometry: SCNGeometry) -> EngineGeometry {
        let mirror = Self.mirror(of: geometry)
        let sources = geometry.sources ?? [], elements = geometry.elements ?? []
        if !same(sources, mirror.sources) || !same(elements, mirror.elements) {
            mirror.sources = sources
            mirror.elements = elements
            mirror.engine = EngineGeometry(sources: sources.compactMap { engineSource($0) }, elements: elements.map(engineElement))
            mirror.materials = nil
            mirror.solid = nil
        }
        if mirror.engine.name != geometry.name { mirror.engine.name = geometry.name }
        dress(mirror.engine, as: geometry, last: &mirror.materials)
        return mirror.engine
    }
    private func same(_ a: [AnyObject], _ b: [AnyObject]) -> Bool { a.count == b.count && zip(a, b).allSatisfy { $0 === $1 } }

    private func dress(_ engine: EngineGeometry, as geometry: SCNGeometry, last: inout [SCNMaterial]?) {
        let materials = geometry.materials
        let made = materials.map { engineMaterial($0, on: geometry) }
        if last.map({ !same($0, materials) }) ?? true {
            engine.materials = made.isEmpty ? [EngineMaterial()] : made
            last = materials
        }
    }

    private func engineSource(_ source: SCNGeometrySource, values own: [Float]? = nil) -> EngineGeometrySource? {
        guard source.vectorCount > 0 else { return nil }
        return EngineGeometrySource(semantic: .init(rawValue: source.semantic.rawValue), values: own ?? SceneKit.values(of: source), componentsPerVector: source.componentsPerVector)
    }

    private func engineElement(_ element: SCNGeometryElement) -> EngineGeometryElement {
        let size = element.bytesPerIndex, data = element.data as NSData, bytes = data.bytes
        let channels = max(element.indicesChannelCount, 1), total = size > 0 ? data.length / size : 0
        // Only the first channel's indices are followed.
        let count = total / channels, step = element.hasInterleavedIndicesChannels ? channels : 1
        func index(_ i: Int) -> Int {
            switch size {
            case 1: Int(bytes.loadUnaligned(fromByteOffset: i, as: UInt8.self))
            case 2: Int(bytes.loadUnaligned(fromByteOffset: i * 2, as: UInt16.self))
            case 4: Int(bytes.loadUnaligned(fromByteOffset: i * 4, as: UInt32.self))
            default: Int(bytes.loadUnaligned(fromByteOffset: i * 8, as: UInt64.self))
            }
        }
        let primitives = element.primitiveCount
        var indices: [Int] = []
        if element.primitiveType == .polygon {
            // How many corners each polygon has comes first, then the corners. Each is cut into a fan.
            guard total >= primitives else { return EngineGeometryElement(indices: indices, primitiveType: .triangles) }
            var place = primitives
            for polygon in 0..<primitives {
                let corners = index(polygon)
                guard place + corners * channels <= total else { break }
                for corner in 1..<max(corners - 1, 1) {
                    indices += [index(place), index(place + corner * step), index(place + (corner + 1) * step)]
                }
                place += corners * channels
            }
            return EngineGeometryElement(indices: indices, primitiveType: .triangles)
        }
        let used = switch element.primitiveType {
        case .triangles: primitives * 3
        case .triangleStrip: primitives + 2
        case .line: primitives * 2
        default: primitives
        }
        // An element without data is the vertices in order.
        if data.length == 0 { indices = Array(0..<used) } else { indices = (0..<min(used, count)).map { index($0 * step) } }
        return EngineGeometryElement(indices: indices, primitiveType: .init(rawValue: element.primitiveType.rawValue) ?? .triangles)
    }

    // MARK: Bending

    /// Gives the nodes that have skinners or morphers the shapes they have now, and the others their level of detail.
    func prepare(eye: SIMD3<Float>?, viewHeight: Double, scale: Double) {
        for mirror in bentNodes { bend(mirror) }
        guard let eye else { return }
        for mirror in leveledNodes {
            guard let node = mirror.model, let geometry = node.geometry, let levels = geometry.levelsOfDetail else { continue }
            let world = mirror.engine.simdWorldTransform
            var center = SCNVector3(), radius: CGFloat = 0
            withUnsafeMutablePointer(to: &center) { middle in withUnsafeMutablePointer(to: &radius) { size in _ = geometry.__getBoundingSphereCenter(middle, radius: size) } }
            let middle = world * SIMD4(center.floats, 1)
            let distance = Double(simd_distance(SIMD3(middle.x, middle.y, middle.z), eye))
            let size = Double(simd_length(SIMD3(world.columns.0.x, world.columns.0.y, world.columns.0.z))) * radius
            let pixels = distance > 0 ? size / distance * scale * viewHeight / 2 : .infinity
            var chosen: SCNGeometry? = geometry
            // The levels go from near to far, and from large to small.
            for level in levels where level.worldSpaceDistance > 0 ? distance >= level.worldSpaceDistance : pixels <= level.screenSpaceRadius { chosen = level.geometry }
            show(chosen.map(engineGeometry), on: mirror.engine)
        }
    }

    private func bend(_ mirror: NodeMirror) {
        guard let node = mirror.model, let geometry = node.skinner?.baseGeometry ?? node.geometry else { return show(nil, on: mirror.engine) }
        let morpher = node.morpher, skinner = node.skinner
        let targets = morpher?.targets ?? [], weights = targets.indices.map { Float(morpher!.weight(forTargetAt: .init($0))) }
        var matrices: [[Float]] = []
        if let skinner {
            let own = mirror.engine.simdWorldTransform.inverse, base = skinner.baseGeometryBindTransform.floats
            let inverses = skinner.boneInverseBindTransforms ?? []
            matrices = skinner.bones.enumerated().map { index, bone in
                let bind = index < inverses.count ? inverses[index].scnMatrix4Value.floats : matrix_identity_float4x4
                let world = bone.engineWorld
                let m = own * world * bind * base
                return [m.columns.0, m.columns.1, m.columns.2, m.columns.3].flatMap { [$0.x, $0.y, $0.z, $0.w] }
            }
        }
        let state = weights + matrices.flatMap { $0 }
        let identity = ([geometry] + targets).flatMap { shape in shape.sources.map { ObjectIdentifier($0) } }
        if let bent = mirror.bent, bent.state == state, bent.source == identity {
            var last: [SCNMaterial]?
            dress(bent.geometry, as: node.geometry ?? geometry, last: &last)
            return show(bent.geometry, on: mirror.engine)
        }
        let sources = geometry.sources.compactMap { source -> EngineGeometrySource? in
            guard source.semantic == .vertex || source.semantic == .normal, source.componentsPerVector == 3 else { return engineSource(source) }
            var numbers = SceneKit.values(of: source)
            if !targets.isEmpty {
                let shapes = zip(targets, weights).compactMap { target, weight in
                    weight == 0 ? nil : target.sources(for: source.semantic).first.map { (values: SceneKit.values(of: $0), weight: weight) }
                }
                numbers = Deformation.morph(numbers, targets: shapes, isAdditive: morpher?.calculationMode == .additive)
            }
            if let skinner {
                let indices = SceneKit.values(of: skinner.boneIndices)
                numbers = Deformation.skin(numbers, isNormal: source.semantic == .normal, weights: SceneKit.values(of: skinner.boneWeights),
                                           bones: indices.map { Int($0) }, perVertex: skinner.boneWeights.componentsPerVector, matrices: matrices)
            }
            return engineSource(source, values: numbers)
        }
        let made = EngineGeometry(sources: sources, elements: geometry.elements.map(engineElement))
        var last: [SCNMaterial]?
        dress(made, as: node.geometry ?? geometry, last: &last)
        mirror.bent = (state, identity, made)
        show(made, on: mirror.engine)
    }
}

extension SCNNode {
    /// Where the node is in the world, as shown if it's in a scene that is.
    var engineWorld: simd_float4x4 { shown(self)?.engine.simdWorldTransform ?? worldTransform.floats }
}
