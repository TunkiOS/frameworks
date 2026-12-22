import AppKit
import SceneKitPrivate

// The functions of Internal.h: values, actions, meshes and the camera controller's movements.

/// What the framework's Objective-C files declare to each other, for Swift to call.
@objc protocol Hidden {
    var scnx_model: AnyObject? { get }
    var scnx_root: SCNNode { get }
    var scnx_stage: AnyObject? { get }
    var scnx_scene: SCNScene? { get }
    var scnx_particleNodes: [SCNNode] { get }
    var scnx_node: SCNNode? { get }
    var scnx_uniforms: NSDictionary? { get }
    var scnx_kind: Int { get }
    var scnx_smoothness: CGFloat { get }
    var scnx_animationSpeed: CGFloat { get }
    var scnx_evaluator: AnyObject? { get }
    var scnx_isWorld: Bool { get }
    var scnx_block: AnyObject { get }
    var scnx_controls: UnsafeMutablePointer<Double> { get }
    func scnx_owningScene() -> SCNScene?
    static func scnx_hit(_ node: SCNNode, geometry: Int, face: Int, point: SCNVector3, normal: SCNVector3, world: SCNMatrix4,
                         coordinates: [NSValue]) -> SCNHitTestResult
    static func scnx_contact(_ a: SCNNode, _ b: SCNNode, point: SCNVector3, normal: SCNVector3, impulse: CGFloat, penetration: CGFloat,
                             fraction: CGFloat) -> SCNPhysicsContact
}

func hidden(_ object: AnyObject) -> Hidden { unsafeBitCast(object, to: Hidden.self) }
func hidden(_ type: AnyClass) -> Hidden.Type { unsafeBitCast(type, to: Hidden.Type.self) }

// MARK: Values

extension Vector3 {
    init(_ v: SCNVector3) { self.init(Double(v.x), Double(v.y), Double(v.z)) }
    init(_ v: SIMD3<Float>) { self.init(Double(v.x), Double(v.y), Double(v.z)) }
}
extension Vector4 {
    init(_ v: SCNVector4) { self.init(Double(v.x), Double(v.y), Double(v.z), Double(v.w)) }
}
extension SCNVector3 {
    init(_ v: Vector3) { self.init(x: v.x, y: v.y, z: v.z) }
    var floats: SIMD3<Float> { SIMD3(Float(x), Float(y), Float(z)) }
}
extension SCNVector4 {
    init(_ v: Vector4) { self.init(x: v.x, y: v.y, z: v.z, w: v.w) }
}
extension SCNMatrix4 {
    init(_ m: simd_float4x4) {
        let (a, b, c, d) = m.columns
        self.init(rows: [a, b, c, d].flatMap { [Double($0.x), Double($0.y), Double($0.z), Double($0.w)] })
    }
    var floats: simd_float4x4 {
        func row(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat) -> SIMD4<Float> { SIMD4(Float(x), Float(y), Float(z), Float(w)) }
        return simd_float4x4(columns: (row(m11, m12, m13, m14), row(m21, m22, m23, m24), row(m31, m32, m33, m34), row(m41, m42, m43, m44)))
    }
    init(rows n: [Double]) {
        self.init(m11: n[0], m12: n[1], m13: n[2], m14: n[3], m21: n[4], m22: n[5], m23: n[6], m24: n[7],
                  m31: n[8], m32: n[9], m33: n[10], m34: n[11], m41: n[12], m42: n[13], m43: n[14], m44: n[15])
    }
}

@_cdecl("SCNXQuaternionFromEuler")
func quaternionFromEuler(_ angles: SCNVector3) -> SCNVector4 { SCNVector4(Rotation.quaternion(eulerAngles: Vector3(angles))) }
@_cdecl("SCNXEulerFromQuaternion")
func eulerFromQuaternion(_ q: SCNVector4) -> SCNVector3 { SCNVector3(Rotation.eulerAngles(quaternion: Vector4(q))) }
@_cdecl("SCNXQuaternionFromAxisAngle")
func quaternionFromAxisAngle(_ v: SCNVector4) -> SCNVector4 { SCNVector4(Rotation.quaternion(axisAngle: Vector4(v))) }
@_cdecl("SCNXAxisAngleFromQuaternion")
func axisAngleFromQuaternion(_ q: SCNVector4) -> SCNVector4 { SCNVector4(Rotation.axisAngle(quaternion: Vector4(q))) }
@_cdecl("SCNXQuaternionThen")
func quaternionThen(_ a: SCNVector4, _ b: SCNVector4) -> SCNVector4 { SCNVector4(Rotation.concatenate(Vector4(a), then: Vector4(b))) }
@_cdecl("SCNXQuaternionFromMatrix")
func quaternionFromMatrix(_ m: SCNMatrix4) -> SCNVector4 {
    SCNVector4(Rotation.quaternion(columns: Vector3(m.m11, m.m12, m.m13), Vector3(m.m21, m.m22, m.m23), Vector3(m.m31, m.m32, m.m33)))
}
@_cdecl("SCNXQuaternionBetween")
func quaternionBetween(_ a: SCNVector4, _ b: SCNVector4, _ t: Double) -> SCNVector4 { SCNVector4(Rotation.interpolate(Vector4(a), Vector4(b), t)) }
@_cdecl("SCNXQuaternionLooking")
func quaternionLooking(_ direction: SCNVector3, _ up: SCNVector3, _ front: SCNVector3) -> SCNVector4 {
    SCNVector4(Rotation.look(along: Vector3(direction), up: Vector3(up), front: Vector3(front)))
}
@_cdecl("SCNXRotate")
func rotate(_ v: SCNVector3, _ q: SCNVector4) -> SCNVector3 { SCNVector3(Rotation.rotate(Vector3(v), by: Vector4(q))) }

@_cdecl("SCNXTimingMode")
func timingMode(_ mode: Int, _ time: Double) -> Double { TimingCurve(mode: mode).value(at: time) }
@_cdecl("SCNXBezier")
func bezier(_ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ time: Double) -> Double { TimingCurve.bezier(x1, y1, x2, y2).value(at: time) }

@_cdecl("SCNXClock")
func clock(_ time: Double, _ duration: Double, _ repeatCount: Double, _ autoreverses: ObjCBool, _ delay: Double, _ offset: Double,
           _ fillsForward: ObjCBool, _ fillsBackward: ObjCBool, _ fraction: UnsafeMutablePointer<Double>, _ pass: UnsafeMutablePointer<Int>) -> Int {
    var clock = AnimationClock(duration: duration)
    clock.repeatCount = repeatCount
    clock.autoreverses = autoreverses.boolValue
    clock.delay = delay
    clock.timeOffset = offset
    clock.fillsForward = fillsForward.boolValue
    clock.fillsBackward = fillsBackward.boolValue
    switch clock.moment(at: time) {
    case .waiting: return 0
    case .playing(let part, let count):
        fraction.pointee = part
        pass.pointee = count
        return 1
    case .holding(let part):
        fraction.pointee = part
        return 2
    case .over: return 3
    }
}

@_cdecl("SCNXKeyframe")
func keyframe(_ fraction: Double, _ count: Int, _ times: NSArray?, _ discrete: ObjCBool, _ part: UnsafeMutablePointer<Double>) -> Int {
    let place = Keyframes.position(at: fraction, count: count, times: (times as? [NSNumber])?.map(\.doubleValue), isDiscrete: discrete.boolValue)
    part.pointee = place.part
    return place.index
}

func model(of camera: SCNCamera?) -> CameraModel {
    var model = CameraModel()
    guard let camera else { return model }
    model.fieldOfView = camera.fieldOfView
    model.isHorizontal = camera.projectionDirection == .horizontal
    model.sensorHeight = camera.sensorHeight
    model.zNear = camera.zNear
    model.zFar = camera.zFar
    model.isOrthographic = camera.usesOrthographicProjection
    model.orthographicScale = camera.orthographicScale
    return model
}
@_cdecl("SCNXProjection")
func projection(_ camera: SCNCamera, _ aspect: Double) -> SCNMatrix4 { SCNMatrix4(rows: model(of: camera).projection(aspectRatio: aspect)) }

// MARK: Actions

extension SCNNode: ActionTarget {
    public var actionPosition: Vector3 { get { Vector3(position) } set { position = SCNVector3(newValue) } }
    public var actionEulerAngles: Vector3 { get { Vector3(eulerAngles) } set { eulerAngles = SCNVector3(newValue) } }
    public var actionOrientation: Vector4 { get { Vector4(orientation) } set { orientation = SCNVector4(newValue) } }
    public var actionScale: Vector3 { get { Vector3(scale) } set { scale = SCNVector3(newValue) } }
    public var actionOpacity: Double { get { opacity } set { opacity = newValue } }
    public var actionIsHidden: Bool { get { isHidden } set { isHidden = newValue } }
    public func actionRemoveFromParent() { removeFromParentNode() }
}

private func kept(_ object: AnyObject) -> Unmanaged<AnyObject> { .passRetained(object) }

@_cdecl("SCNXActionMake")
func makeAction(_ kind: Int, _ value: SCNVector4, _ duration: Double, _ parts: NSArray?, _ block: AnyObject?) -> Unmanaged<AnyObject> {
    let v = Vector4(value), vector = Vector3(v.x, v.y, v.z)
    let actions = (parts as? [AnyObject] ?? []).compactMap { $0 as? ActionModel }
    let made: ActionModel.Kind = switch kind {
    case 0: .moveBy(vector)
    case 1: .moveTo(vector)
    case 2: .rotateBy(vector)
    case 3: .rotateTo(vector, shortestArc: false)
    case 4: .rotateTo(vector, shortestArc: true)
    case 5: .turnBy(angle: v.w, axis: vector)
    case 6: .turnTo(axisAngle: v)
    case 7: .scaleBy(v.x)
    case 8: .scaleTo(v.x)
    case 9: .fadeBy(v.x)
    case 10: .fadeTo(v.x)
    case 11: .fade(isIn: true)
    case 12: .fade(isIn: false)
    case 13: .hide(true)
    case 14: .hide(false)
    case 16: .remove
    case 17:
        if let block {
            // Which node runs it is known only when it does, so it's a custom action over at once.
            .custom { node, _ in
                if let node = node as? SCNNode { unsafeBitCast(block, to: (@convention(block) (SCNNode) -> Void).self)(node) }
            }
        } else { .wait(range: 0) }
    case 18:
        if let block {
            .custom { node, time in
                if let node = node as? SCNNode { unsafeBitCast(block, to: (@convention(block) (SCNNode, CGFloat) -> Void).self)(node, time) }
            }
        } else { .wait(range: 0) }
    case 19: .sequence(actions)
    case 20: .group(actions)
    case 21: actions.first.map { .repeat($0, count: v.x < 0 ? nil : Int(v.x)) } ?? .wait(range: 0)
    default: .wait(range: v.x)
    }
    return kept(ActionModel(made, duration: duration))
}
@_cdecl("SCNXActionCopy")
func copyAction(_ model: AnyObject) -> Unmanaged<AnyObject> { kept((model as! ActionModel).copy()) }
@_cdecl("SCNXActionReversed")
func reverseAction(_ model: AnyObject) -> Unmanaged<AnyObject> { kept((model as! ActionModel).reversed()) }
@_cdecl("SCNXActionDuration")
func actionDuration(_ model: AnyObject) -> Double { (model as! ActionModel).duration }
@_cdecl("SCNXActionConfigure")
func configureAction(_ model: AnyObject, _ duration: Double, _ mode: Int, _ speed: Double, _ timing: (@convention(block) (Float) -> Float)?) {
    let model = model as! ActionModel
    model.duration = duration
    model.curve = TimingCurve(mode: mode)
    model.speed = speed
    model.customCurve = timing.map { curve in { curve($0) } }
}
@_cdecl("SCNXActionStart")
func startAction(_ model: AnyObject) -> Unmanaged<AnyObject> { kept(ActionRun((model as! ActionModel).copy())) }
@_cdecl("SCNXActionAdvance")
func advanceAction(_ run: AnyObject, _ node: SCNNode, _ delta: Double) -> ObjCBool { ObjCBool((run as! ActionRun).advance(by: delta, on: node) != nil) }

// MARK: Meshes

private func packed(_ mesh: ShapeMesh) -> Unmanaged<NSArray> {
    let vertices = mesh.interleaved.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
    let parts = mesh.parts.map { part in part.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) } }
    return .passRetained([vertices, parts as NSArray] as NSArray)
}

@_cdecl("SCNXShapeMesh")
func shapeMesh(_ shape: NSString, _ n: UnsafePointer<Double>) -> Unmanaged<NSArray> {
    func count(_ i: Int) -> Int { max(Int(n[i]), 1) }
    let mesh: ShapeMesh = switch shape as String {
    case "Plane": .plane(width: n[0], height: n[1], widthSegments: count(2), heightSegments: count(3), cornerRadius: n[4], cornerSegments: count(5))
    case "Box": .box(width: n[0], height: n[1], length: n[2], chamferRadius: n[3], widthSegments: count(4), heightSegments: count(5),
                     lengthSegments: count(6), chamferSegments: count(7))
    case "Pyramid": .pyramid(width: n[0], height: n[1], length: n[2], widthSegments: count(3), heightSegments: count(4), lengthSegments: count(5))
    case "Sphere": n[1] != 0 ? .geodesicSphere(radius: n[0], segments: count(2)) : .sphere(radius: n[0], segments: count(2))
    case "Cylinder": .cone(topRadius: n[0], bottomRadius: n[0], height: n[1], radialSegments: count(2), heightSegments: count(3))
    case "Cone": .cone(topRadius: n[0], bottomRadius: n[1], height: n[2], radialSegments: count(3), heightSegments: count(4))
    case "Tube": .tube(innerRadius: n[0], outerRadius: n[1], height: n[2], radialSegments: count(3), heightSegments: count(4))
    case "Capsule": .capsule(capRadius: n[0], height: n[1], radialSegments: count(2), heightSegments: count(3), capSegments: count(4))
    case "Torus": .torus(ringRadius: n[0], pipeRadius: n[1], ringSegments: count(2), pipeSegments: count(3))
    default: .floor(width: n[0], length: n[1])
    }
    return packed(mesh)
}

@_cdecl("SCNXExtrusion")
func extrusion(_ outlines: NSArray, _ depth: Double, _ chamfer: Double, _ mode: Int) -> Unmanaged<NSArray> {
    let points = (outlines as? [Data] ?? []).map { data in
        data.withUnsafeBytes { bytes in
            let numbers = bytes.bindMemory(to: Double.self)
            return stride(from: 0, to: numbers.count - 1, by: 2).map { SIMD2(numbers[$0], numbers[$0 + 1]) }
        }
    }
    return packed(.extrusion(of: points, depth: depth, chamferRadius: chamfer, chamfersFront: mode != SCNChamferMode.back.rawValue,
                             chamfersBack: mode != SCNChamferMode.front.rawValue))
}

@_cdecl("SCNXGeometryBounds")
func geometryBounds(_ geometry: SCNGeometry, _ min: UnsafeMutablePointer<SCNVector3>, _ max: UnsafeMutablePointer<SCNVector3>) -> ObjCBool {
    let points = positions(of: geometry)
    guard var low = points.first else { return false }
    var high = low
    for point in points {
        low = low.lowest(point)
        high = high.highest(point)
    }
    min.pointee = SCNVector3(Vector3(low))
    max.pointee = SCNVector3(Vector3(high))
    return true
}
extension SIMD3<Float> {
    func lowest(_ o: Self) -> Self { Self(Swift.min(x, o.x), Swift.min(y, o.y), Swift.min(z, o.z)) }
    func highest(_ o: Self) -> Self { Self(Swift.max(x, o.x), Swift.max(y, o.y), Swift.max(z, o.z)) }
}

/// A source's numbers, one vector after another.
func values(of source: SCNGeometrySource) -> [Float] {
    let count = source.vectorCount, parts = source.componentsPerVector, size = source.bytesPerComponent, isFloat = source.usesFloatComponents
    let start = source.dataOffset, stride = source.dataStride > 0 ? source.dataStride : parts * size
    let data = source.data as NSData, bytes = data.bytes
    var numbers = [Float](repeating: 0, count: count * parts)
    for vector in 0..<count {
        for part in 0..<parts {
            let place = start + vector * stride + part * size
            guard place >= 0, place + size <= data.length else { break }
            numbers[vector * parts + part] = switch (isFloat, size) {
            case (true, 4): bytes.loadUnaligned(fromByteOffset: place, as: Float.self)
            case (true, 8): Float(bytes.loadUnaligned(fromByteOffset: place, as: Double.self))
            case (true, 2): half(bytes.loadUnaligned(fromByteOffset: place, as: UInt16.self))
            case (false, 1): Float(bytes.loadUnaligned(fromByteOffset: place, as: UInt8.self))
            case (false, 2): Float(bytes.loadUnaligned(fromByteOffset: place, as: UInt16.self))
            case (false, 4): Float(bytes.loadUnaligned(fromByteOffset: place, as: UInt32.self))
            default: 0
            }
        }
    }
    return numbers
}
private func half(_ bits: UInt16) -> Float {
    let sign: Float = bits & 0x8000 != 0 ? -1 : 1, exponent = Int(bits >> 10 & 31), fraction = Float(bits & 1023) / 1024
    if exponent == 31 { return fraction == 0 ? sign * .infinity : .nan }
    return exponent == 0 ? sign * fraction * 0x1p-14 : sign * (1 + fraction) * Float(sign: .plus, exponent: exponent - 15, significand: 1)
}
func positions(of geometry: SCNGeometry) -> [SIMD3<Float>] {
    guard let source = geometry.sources(for: .vertex).first, source.componentsPerVector >= 3 else { return [] }
    let numbers = values(of: source), size = source.componentsPerVector
    return (0..<source.vectorCount).map { SIMD3(numbers[$0 * size], numbers[$0 * size + 1], numbers[$0 * size + 2]) }
}

// MARK: The camera controller

@_cdecl("SCNXCameraMove")
func moveCamera(_ camera: SCNNode, _ movement: Int, _ x: Double, _ y: Double, _ z: Double, _ target: SCNVector3, _ up: SCNVector3,
                _ limits: UnsafePointer<Float>?) {
    var pose = CameraPose(position: Vector3(camera.worldPosition), orientation: Vector4(camera.worldOrientation))
    let place = Vector3(target), up = Vector3(up)
    switch movement {
    case 0: pose.translate(by: Vector3(x, y, z))
    case 1:
        pose.turn(by: Rotation.quaternion(axisAngle: Vector4(up.normalized, x * .pi / 180)), about: pose.position)
        pose.turn(by: Rotation.quaternion(axisAngle: Vector4(pose.right, y * .pi / 180)), about: pose.position)
    case 2:
        func limit(_ i: Int) -> (Double, Double) { limits.map { (Double($0[i]), Double($0[i + 1])) } ?? (0, 0) }
        pose.orbit(yaw: x, pitch: y, target: place, up: up, vertical: limit(0), horizontal: limit(2))
    case 3: pose.tumble(x: x, y: y, target: place)
    case 4: pose.roll(by: x, about: place)
    case 5: pose.dolly(by: x, to: place)
    case 6: pose.level(about: Vector3(x, y, z), up: up)
    default: pose.frame(center: place, radius: x, fieldOfView: y)
    }
    camera.worldPosition = SCNVector3(pose.position)
    camera.worldOrientation = SCNVector4(pose.orientation)
}
