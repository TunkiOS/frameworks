import Foundation
import ModelIOPrivate
import SceneCore
import SceneModel
import simd

// MDLTransform, and MDLTransformStack with its operations. The engine's transforms key, interpolate, compose and decompose;
// an operation's animated value reads and writes the operation's own keys, so a change through it is the stack's.

@objc @implementation extension MDLTransform {
    @nonobjc final var engine = ModelTransform()

    override init() { super.init() }
    convenience init(identity: ()) { self.init() }
    convenience init(matrix: matrix_float4x4) { self.init(matrix: matrix, resetsTransform: false) }
    convenience init(matrix: matrix_float4x4, resetsTransform: Bool) {
        self.init()
        engine = ModelTransform(matrix: matrix, resetsTransform: resetsTransform)
    }
    convenience init(transformComponent component: any MDLTransformComponent) {
        self.init(transformComponent: component, resetsTransform: component.resetsTransform)
    }
    convenience init(transformComponent component: any MDLTransformComponent, resetsTransform: Bool) {
        self.init(matrix: component.matrix, resetsTransform: resetsTransform)
    }

    func setIdentity() { engine.setIdentity() }

    func translation(atTime time: TimeInterval) -> vector_float3 { engine.translation(at: time) }
    func rotation(atTime time: TimeInterval) -> vector_float3 { engine.rotation(at: time) }
    func shear(atTime time: TimeInterval) -> vector_float3 { engine.shear(at: time) }
    func scale(atTime time: TimeInterval) -> vector_float3 { engine.scale(at: time) }
    func rotationMatrix(atTime time: TimeInterval) -> matrix_float4x4 { engine.rotationMatrix(at: time) }

    func setMatrix(_ matrix: matrix_float4x4, forTime time: TimeInterval) { engine.setLocalTransform(matrix, at: time) }
    func setTranslation(_ translation: vector_float3, forTime time: TimeInterval) { engine.setTranslation(translation, at: time) }
    func setRotation(_ rotation: vector_float3, forTime time: TimeInterval) { engine.setRotation(rotation, at: time) }
    func setShear(_ shear: vector_float3, forTime time: TimeInterval) { engine.setShear(shear, at: time) }
    func setScale(_ scale: vector_float3, forTime time: TimeInterval) { engine.setScale(scale, at: time) }

    var translation: vector_float3 { get { engine.translation } set { engine.translation = newValue } }
    var rotation: vector_float3 { get { engine.rotation } set { engine.rotation = newValue } }
    var shear: vector_float3 { get { engine.shear } set { engine.shear = newValue } }
    var scale: vector_float3 { get { engine.scale } set { engine.scale = newValue } }

    var matrix: matrix_float4x4 { get { engine.matrix } set { engine.matrix = newValue } }
    var resetsTransform: Bool { get { engine.resetsTransform } set { engine.resetsTransform = newValue } }
    var minimumTime: TimeInterval { engine.minimumTime }
    var maximumTime: TimeInterval { engine.maximumTime }
    var keyTimes: [NSNumber] { engine.keyTimes.map { NSNumber(value: $0) } }

    func setLocalTransform(_ transform: matrix_float4x4, forTime time: TimeInterval) { setMatrix(transform, forTime: time) }
    func setLocalTransform(_ transform: matrix_float4x4) { engine.setLocalTransform(transform) }
    func localTransform(atTime time: TimeInterval) -> matrix_float4x4 { engine.localTransform(at: time) }

    @objc(globalTransformWithObject:atTime:)
    class func globalTransform(with object: MDLObject, atTime time: TimeInterval) -> matrix_float4x4 {
        engineGlobalTransform(of: object, at: time)
    }

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { MDLTransform(engine: engine.copy()) }
}

extension MDLTransform {
    convenience init(engine: ModelTransform) {
        self.init()
        self.engine = engine
    }
}

/// An object's place in the space of the top of its hierarchy.
private func engineGlobalTransform(of object: MDLObject, at time: Double) -> matrix_float4x4 {
    let scene = EngineScene()
    _ = scene.object(for: object.root)
    return ModelTransform.globalTransform(of: scene.object(for: object), at: time)
}

/// The engine's transform for a component: a transform's or a stack's own, or one that asks the object.
func engineTransform(_ component: any MDLTransformComponent) -> any ModelTransformComponent {
    switch component {
    case let transform as MDLTransform: transform.engine
    case let stack as MDLTransformStack: stack.engine
    default: PeerTransform(component)
    }
}

/// A program's own transform component as the engine's.
final class PeerTransform: ModelTransformComponent {
    let object: any MDLTransformComponent

    init(_ object: any MDLTransformComponent) { self.object = object }

    var matrix: Matrix4x4 { get { object.matrix } set { object.matrix = newValue } }
    var resetsTransform: Bool { get { object.resetsTransform } set { object.resetsTransform = newValue } }
    var minimumTime: Double { object.minimumTime }
    var maximumTime: Double { object.maximumTime }
    var keyTimes: [Double] { object.keyTimes.map(\.doubleValue) }
    func localTransform(at time: Double) -> Matrix4x4 { object.localTransform?(atTime: time).engine ?? matrix }
    func setLocalTransform(_ transform: Matrix4x4, at time: Double) {
        if object.setLocalTransform?(transform, forTime: time) == nil { matrix = transform }
    }
    func setLocalTransform(_ transform: Matrix4x4) {
        if object.setLocalTransform?(transform) == nil { matrix = transform }
    }
}

extension matrix_float4x4 {
    fileprivate var engine: Matrix4x4 { self }
}

// MARK: - Operations

/// What the operation classes share: the engine's operation, and the animated value over its keys.
final class OperationState {
    let engine: ModelTransformOp
    let animatedValue: MDLAnimatedValue

    init(_ engine: ModelTransformOp) {
        self.engine = engine
        animatedValue = switch engine.valueKind {
        case .scalar: MDLAnimatedScalar()
        case .vector: MDLAnimatedVector3()
        case .quaternion: MDLAnimatedQuaternion()
        case .matrix: MDLAnimatedMatrix4x4()
        }
        animatedValue.keys = engine.sharedKeys()
    }

    func float4x4(_ time: Double) -> matrix_float4x4 { engine.matrix(at: time) }
    func double4x4(_ time: Double) -> matrix_double4x4 { matrix_double4x4(doubles: engine.matrix(at: time).doubles) }
}

/// The operation object of an engine operation.
private func operationPeer(_ operation: ModelTransformOp) -> any MDLTransformOp {
    let state = OperationState(operation)
    switch operation.kind {
    case .translate: return MDLTransformTranslateOp(state)
    case .rotateX: return MDLTransformRotateXOp(state)
    case .rotateY: return MDLTransformRotateYOp(state)
    case .rotateZ: return MDLTransformRotateZOp(state)
    case .rotate: return MDLTransformRotateOp(state)
    case .scale: return MDLTransformScaleOp(state)
    case .matrix: return MDLTransformMatrixOp(state)
    case .orient: return MDLTransformOrientOp(state)
    }
}

@objc @implementation extension MDLTransformTranslateOp {
    @nonobjc final var state = OperationState(ModelTransformOp(name: "", kind: .translate))

    var name: String { state.engine.name }
    var animatedValue: MDLAnimatedVector3 { state.animatedValue as! MDLAnimatedVector3 }
    @objc(IsInverseOp) func isInverseOp() -> Bool { state.engine.isInverse }
    func float4x4(atTime time: TimeInterval) -> matrix_float4x4 { state.float4x4(time) }
    func double4x4(atTime time: TimeInterval) -> matrix_double4x4 { state.double4x4(time) }
}

extension MDLTransformTranslateOp {
    fileprivate convenience init(_ state: OperationState) {
        self.init()
        self.state = state
    }
}

@objc @implementation extension MDLTransformRotateXOp {
    @nonobjc final var state = OperationState(ModelTransformOp(name: "", kind: .rotateX))

    var name: String { state.engine.name }
    var animatedValue: MDLAnimatedScalar { state.animatedValue as! MDLAnimatedScalar }
    @objc(IsInverseOp) func isInverseOp() -> Bool { state.engine.isInverse }
    func float4x4(atTime time: TimeInterval) -> matrix_float4x4 { state.float4x4(time) }
    func double4x4(atTime time: TimeInterval) -> matrix_double4x4 { state.double4x4(time) }
}

extension MDLTransformRotateXOp {
    fileprivate convenience init(_ state: OperationState) {
        self.init()
        self.state = state
    }
}

@objc @implementation extension MDLTransformRotateYOp {
    @nonobjc final var state = OperationState(ModelTransformOp(name: "", kind: .rotateY))

    var name: String { state.engine.name }
    var animatedValue: MDLAnimatedScalar { state.animatedValue as! MDLAnimatedScalar }
    @objc(IsInverseOp) func isInverseOp() -> Bool { state.engine.isInverse }
    func float4x4(atTime time: TimeInterval) -> matrix_float4x4 { state.float4x4(time) }
    func double4x4(atTime time: TimeInterval) -> matrix_double4x4 { state.double4x4(time) }
}

extension MDLTransformRotateYOp {
    fileprivate convenience init(_ state: OperationState) {
        self.init()
        self.state = state
    }
}

@objc @implementation extension MDLTransformRotateZOp {
    @nonobjc final var state = OperationState(ModelTransformOp(name: "", kind: .rotateZ))

    var name: String { state.engine.name }
    var animatedValue: MDLAnimatedScalar { state.animatedValue as! MDLAnimatedScalar }
    @objc(IsInverseOp) func isInverseOp() -> Bool { state.engine.isInverse }
    func float4x4(atTime time: TimeInterval) -> matrix_float4x4 { state.float4x4(time) }
    func double4x4(atTime time: TimeInterval) -> matrix_double4x4 { state.double4x4(time) }
}

extension MDLTransformRotateZOp {
    fileprivate convenience init(_ state: OperationState) {
        self.init()
        self.state = state
    }
}

@objc @implementation extension MDLTransformRotateOp {
    @nonobjc final var state = OperationState(ModelTransformOp(name: "", kind: .rotate(order: .xyz)))

    var name: String { state.engine.name }
    var animatedValue: MDLAnimatedVector3 { state.animatedValue as! MDLAnimatedVector3 }
    @objc(IsInverseOp) func isInverseOp() -> Bool { state.engine.isInverse }
    func float4x4(atTime time: TimeInterval) -> matrix_float4x4 { state.float4x4(time) }
    func double4x4(atTime time: TimeInterval) -> matrix_double4x4 { state.double4x4(time) }
}

extension MDLTransformRotateOp {
    fileprivate convenience init(_ state: OperationState) {
        self.init()
        self.state = state
    }
}

@objc @implementation extension MDLTransformScaleOp {
    @nonobjc final var state = OperationState(ModelTransformOp(name: "", kind: .scale))

    var name: String { state.engine.name }
    var animatedValue: MDLAnimatedVector3 { state.animatedValue as! MDLAnimatedVector3 }
    @objc(IsInverseOp) func isInverseOp() -> Bool { state.engine.isInverse }
    func float4x4(atTime time: TimeInterval) -> matrix_float4x4 { state.float4x4(time) }
    func double4x4(atTime time: TimeInterval) -> matrix_double4x4 { state.double4x4(time) }
}

extension MDLTransformScaleOp {
    fileprivate convenience init(_ state: OperationState) {
        self.init()
        self.state = state
    }
}

@objc @implementation extension MDLTransformMatrixOp {
    @nonobjc final var state = OperationState(ModelTransformOp(name: "", kind: .matrix))

    var name: String { state.engine.name }
    var animatedValue: MDLAnimatedMatrix4x4 { state.animatedValue as! MDLAnimatedMatrix4x4 }
    @objc(IsInverseOp) func isInverseOp() -> Bool { state.engine.isInverse }
    func float4x4(atTime time: TimeInterval) -> matrix_float4x4 { state.float4x4(time) }
    func double4x4(atTime time: TimeInterval) -> matrix_double4x4 { state.double4x4(time) }
}

extension MDLTransformMatrixOp {
    fileprivate convenience init(_ state: OperationState) {
        self.init()
        self.state = state
    }
}

@objc @implementation extension MDLTransformOrientOp {
    @nonobjc final var state = OperationState(ModelTransformOp(name: "", kind: .orient))

    var name: String { state.engine.name }
    var animatedValue: MDLAnimatedQuaternion { state.animatedValue as! MDLAnimatedQuaternion }
    @objc(IsInverseOp) func isInverseOp() -> Bool { state.engine.isInverse }
    func float4x4(atTime time: TimeInterval) -> matrix_float4x4 { state.float4x4(time) }
    func double4x4(atTime time: TimeInterval) -> matrix_double4x4 { state.double4x4(time) }
}

extension MDLTransformOrientOp {
    fileprivate convenience init(_ state: OperationState) {
        self.init()
        self.state = state
    }
}

// MARK: - The stack

@objc @implementation extension MDLTransformStack {
    @nonobjc final var engine = ModelTransformStack()
    /// The operations' objects, so a program gets the same one for an operation each time.
    @nonobjc final var peers: [ObjectIdentifier: any MDLTransformOp] = [:]

    override init() { super.init() }

    func addTranslateOp(_ animatedValueName: String, inverse: Bool) -> MDLTransformTranslateOp {
        peer(engine.addTranslateOp(named: animatedValueName, inverse: inverse)) as! MDLTransformTranslateOp
    }

    func addRotateXOp(_ animatedValueName: String, inverse: Bool) -> MDLTransformRotateXOp {
        peer(engine.addRotateXOp(named: animatedValueName, inverse: inverse)) as! MDLTransformRotateXOp
    }

    func addRotateYOp(_ animatedValueName: String, inverse: Bool) -> MDLTransformRotateYOp {
        peer(engine.addRotateYOp(named: animatedValueName, inverse: inverse)) as! MDLTransformRotateYOp
    }

    func addRotateZOp(_ animatedValueName: String, inverse: Bool) -> MDLTransformRotateZOp {
        peer(engine.addRotateZOp(named: animatedValueName, inverse: inverse)) as! MDLTransformRotateZOp
    }

    func addScaleOp(_ animatedValueName: String, inverse: Bool) -> MDLTransformScaleOp {
        peer(engine.addScaleOp(named: animatedValueName, inverse: inverse)) as! MDLTransformScaleOp
    }

    func addMatrixOp(_ animatedValueName: String, inverse: Bool) -> MDLTransformMatrixOp {
        peer(engine.addMatrixOp(named: animatedValueName, inverse: inverse)) as! MDLTransformMatrixOp
    }

    func addOrientOp(_ animatedValueName: String, inverse: Bool) -> MDLTransformOrientOp {
        peer(engine.addOrientOp(named: animatedValueName, inverse: inverse)) as! MDLTransformOrientOp
    }

    func addRotateOp(_ animatedValueName: String, order: MDLTransformOpRotationOrder, inverse: Bool) -> MDLTransformRotateOp {
        peer(engine.addRotateOp(named: animatedValueName, order: TransformRotationOrder(rawValue: order.rawValue) ?? .xyz,
                                inverse: inverse)) as! MDLTransformRotateOp
    }

    func animatedValue(withName name: String) -> MDLAnimatedValue {
        orNil(engine.operation(named: name).flatMap { Self.animatedValue(peer($0)) })
    }

    var transformOps: [any MDLTransformOp] { engine.operations.map(peer) }
    func count() -> UInt { UInt(engine.count) }
    func float4x4(atTime time: TimeInterval) -> matrix_float4x4 { engine.localTransform(at: time) }
    func double4x4(atTime time: TimeInterval) -> matrix_double4x4 { matrix_double4x4(doubles: engine.localTransform(at: time).doubles) }

    var matrix: matrix_float4x4 { get { engine.matrix } set { engine.matrix = newValue } }
    var resetsTransform: Bool { get { engine.resetsTransform } set { engine.resetsTransform = newValue } }
    var minimumTime: TimeInterval { engine.minimumTime }
    var maximumTime: TimeInterval { engine.maximumTime }
    var keyTimes: [NSNumber] { engine.keyTimes.map { NSNumber(value: $0) } }

    func setLocalTransform(_ transform: matrix_float4x4, forTime time: TimeInterval) {
        engine.setLocalTransform(transform, at: time)
    }
    func setLocalTransform(_ transform: matrix_float4x4) { engine.setLocalTransform(transform) }
    func localTransform(atTime time: TimeInterval) -> matrix_float4x4 { engine.localTransform(at: time) }

    @objc(globalTransformWithObject:atTime:)
    class func globalTransform(with object: MDLObject, atTime time: TimeInterval) -> matrix_float4x4 {
        engineGlobalTransform(of: object, at: time)
    }

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { MDLTransformStack(engine: engine.copy()) }
}

extension MDLTransformStack {
    convenience init(engine: ModelTransformStack) {
        self.init()
        self.engine = engine
    }

    /// The object of one of the stack's operations.
    fileprivate final func peer(_ operation: ModelTransformOp) -> any MDLTransformOp {
        if let made = peers[ObjectIdentifier(operation)] { return made }
        let made = operationPeer(operation)
        peers[ObjectIdentifier(operation)] = made
        return made
    }

    fileprivate static func animatedValue(_ operation: any MDLTransformOp) -> MDLAnimatedValue? {
        switch operation {
        case let operation as MDLTransformTranslateOp: operation.animatedValue
        case let operation as MDLTransformRotateXOp: operation.animatedValue
        case let operation as MDLTransformRotateYOp: operation.animatedValue
        case let operation as MDLTransformRotateZOp: operation.animatedValue
        case let operation as MDLTransformRotateOp: operation.animatedValue
        case let operation as MDLTransformScaleOp: operation.animatedValue
        case let operation as MDLTransformMatrixOp: operation.animatedValue
        case let operation as MDLTransformOrientOp: operation.animatedValue
        default: nil
        }
    }
}
