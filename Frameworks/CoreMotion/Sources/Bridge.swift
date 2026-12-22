import CoreMotionPrivate
import Foundation

private extension Attitude {
    init(_ quaternion: CMQuaternion) { self.init(x: quaternion.x, y: quaternion.y, z: quaternion.z, w: quaternion.w) }
}

@_cdecl("CMMatrixOfQuaternion") func matrix(of quaternion: CMQuaternion) -> CMRotationMatrix {
    let rows = Attitude(quaternion).matrix
    return CMRotationMatrix(m11: rows[0][0], m12: rows[0][1], m13: rows[0][2], m21: rows[1][0], m22: rows[1][1], m23: rows[1][2], m31: rows[2][0], m32: rows[2][1], m33: rows[2][2])
}
@_cdecl("CMAnglesOfQuaternion") func angles(of quaternion: CMQuaternion) -> CMAcceleration {
    let attitude = Attitude(quaternion)
    return CMAcceleration(x: attitude.roll, y: attitude.pitch, z: attitude.yaw)
}
@_cdecl("CMGravityOfQuaternion") func gravity(of quaternion: CMQuaternion) -> CMAcceleration {
    let gravity = Attitude(quaternion).gravity
    return CMAcceleration(x: gravity.x, y: gravity.y, z: gravity.z)
}
@_cdecl("CMQuaternionRelative") func relative(_ quaternion: CMQuaternion, _ other: CMQuaternion) -> CMQuaternion {
    let change = Attitude(quaternion).relative(to: Attitude(other))
    return CMQuaternion(x: change.x, y: change.y, z: change.z, w: change.w)
}

@_cdecl("CMActivityKindsOfNumber") func activityKinds(_ number: Int) -> UInt {
    let kind = ActivityKind(archived: number)
    let flags = [kind.isUnknown, kind.isStationary, kind.isWalking, kind.isRunning, kind.isAutomotive, kind.isCycling]
    return flags.enumerated().reduce(0) { $0 | ($1.element ? 1 << UInt($1.offset) : 0) }
}

private func stream(_ object: AnyObject) -> SensorStream { unsafeDowncast(object, to: SensorStream.self) }

@_cdecl("CMStreamIsAvailable") func streamIsAvailable(_ kind: Int) -> ObjCBool {
    ObjCBool(MotionStream(rawValue: kind).map { !$0.sensors(among: PlatformSensors.present, frame: .arbitrary).isEmpty } ?? false)
}
@_cdecl("CMStreamReferenceFrames") func streamReferenceFrames() -> UInt { PlatformSensors.frames.rawValue }
@_cdecl("CMStreamCreate") func streamCreate(_ kind: Int) -> Unmanaged<AnyObject> { .passRetained(SensorStream(MotionStream(rawValue: kind) ?? .accelerometer)) }
@_cdecl("CMStreamGetInterval") func streamGetInterval(_ object: AnyObject) -> Double { stream(object).interval }
@_cdecl("CMStreamSetInterval") func streamSetInterval(_ object: AnyObject, _ interval: Double) { stream(object).setInterval(interval) }
@_cdecl("CMStreamStart") func streamStart(_ object: AnyObject, _ frame: UInt, _ handler: (@convention(block) (UnsafePointer<Double>) -> Void)?) -> ObjCBool {
    ObjCBool(stream(object).start(frame: ReferenceFrames(rawValue: frame), handler: handler))
}
@_cdecl("CMStreamStop") func streamStop(_ object: AnyObject) { stream(object).stop() }
@_cdecl("CMStreamIsActive") func streamIsActive(_ object: AnyObject) -> ObjCBool { ObjCBool(stream(object).isActive) }
@_cdecl("CMStreamCopyLatest") func streamCopyLatest(_ object: AnyObject, _ reading: UnsafeMutablePointer<Double>) -> ObjCBool {
    guard let latest = stream(object).latest else { return false }
    for (index, value) in latest.enumerated() { reading[index] = value }
    return true
}
