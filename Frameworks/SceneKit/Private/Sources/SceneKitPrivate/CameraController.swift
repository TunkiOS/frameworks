import Foundation

/// Where a camera is and how it's turned.
public struct CameraPose: Equatable, Sendable {

    public var position: Vector3
    public var orientation: Vector4

    public init(position: Vector3, orientation: Vector4) {
        self.position = position
        self.orientation = orientation
    }

    public var front: Vector3 { Rotation.rotate(Vector3(0, 0, -1), by: orientation) }
    public var right: Vector3 { Rotation.rotate(Vector3(1, 0, 0), by: orientation) }
    public var up: Vector3 { Rotation.rotate(Vector3(0, 1, 0), by: orientation) }

    /// Moves along the camera's own axes.
    public mutating func translate(by delta: Vector3) {
        position += Rotation.rotate(delta, by: orientation)
    }

    /// Turns the camera, and carries it, about a point.
    public mutating func turn(by rotation: Vector4, about target: Vector3) {
        position = target + Rotation.rotate(position - target, by: rotation)
        orientation = Rotation.normalize(Rotation.concatenate(orientation, then: rotation))
    }

    /// Circles a target: `yaw` about the direction up, then `pitch` about the camera's right, in degrees, kept within
    /// limits where the lower one is less than the upper. A limit is on how far above the target's level the camera is,
    /// or how far round it from +z.
    public mutating func orbit(yaw: Double, pitch: Double, target: Vector3, up: Vector3,
                               vertical: (Double, Double) = (0, 0), horizontal: (Double, Double) = (0, 0)) {
        let up = up.normalized
        var yaw = yaw, pitch = pitch
        let away = position - target
        if horizontal.0 < horizontal.1 {
            let angle = atan2(away.x, away.z) * 180 / .pi
            yaw = min(max(angle + yaw, horizontal.0), horizontal.1) - angle
        }
        let height = away.length > 0 ? asin(min(max(away.normalized.dot(up), -1), 1)) * 180 / .pi : 0
        let limits = vertical.0 < vertical.1 ? vertical : (-89.9, 89.9)
        // Looking further down puts the camera higher.
        pitch = height - min(max(height - pitch, limits.0), limits.1)
        turn(by: Rotation.quaternion(axisAngle: Vector4(up, yaw * .pi / 180)), about: target)
        turn(by: Rotation.quaternion(axisAngle: Vector4(right, pitch * .pi / 180)), about: target)
    }

    /// Circles a target freely, about the camera's own axes, in degrees.
    public mutating func tumble(x: Double, y: Double, target: Vector3) {
        let own = Rotation.concatenate(Rotation.quaternion(axisAngle: Vector4(up, x * .pi / 180)),
                                       then: Rotation.quaternion(axisAngle: Vector4(right, y * .pi / 180)))
        turn(by: own, about: target)
    }

    /// Rolls about the way to a target, in degrees.
    public mutating func roll(by degrees: Double, about target: Vector3) {
        let axis = (target - position).length > 1e-9 ? (target - position).normalized : front
        turn(by: Rotation.quaternion(axisAngle: Vector4(axis, degrees * .pi / 180)), about: target)
    }

    /// Turns about an axis, the least it can, until the horizon is level.
    public mutating func level(about axis: Vector3, up: Vector3) {
        let axis = axis.length > 1e-9 ? axis.normalized : front
        // Turned by an angle t, the way right goes up by a cos t + b sin t + c.
        let c = up.dot(axis) * axis.dot(right), a = up.dot(right) - c, b = up.dot(axis.cross(right))
        let size = (a * a + b * b).squareRoot()
        guard size > 1e-9, abs(c) <= size else { return }
        let middle = atan2(b, a), half = acos(-c / size)
        let turns = [middle + half, middle - half].map { angle -> (angle: Double, pose: CameraPose) in
            let angle = angle.remainder(dividingBy: 2 * .pi)
            var turned = self
            turned.turn(by: Rotation.quaternion(axisAngle: Vector4(axis, angle)), about: position)
            return (angle, turned)
        }
        let upright = turns.filter { $0.pose.up.dot(up) >= 0 }
        if let least = (upright.isEmpty ? turns : upright).min(by: { abs($0.angle) < abs($1.angle) }) { self = least.pose }
    }

    /// Goes toward a target, never past it.
    public mutating func dolly(by distance: Double, to target: Vector3) {
        let way = target - position
        let length = way.length
        position += way.normalized * min(distance, length - 1e-3)
    }

    /// Goes back until a ball fits in a field of view, in degrees, looking at its middle.
    public mutating func frame(center: Vector3, radius: Double, fieldOfView: Double) {
        let distance = max(radius, 1e-3) / sin(max(fieldOfView, 1) * .pi / 360)
        position = center - front * distance
    }
}

/// Turns the joints of a chain so that its end reaches a target.
public enum InverseKinematics {

    /// The world rotation to add to each joint, root first. `points` are the joints' places and, last, the end's.
    /// `limits` are the most each joint may turn away from where it started, in degrees.
    public static func solve(points: [Vector3], target: Vector3, limits: [Double], passes: Int = 16) -> [Vector4] {
        var points = points
        let joints = max(points.count - 1, 0)
        var turns = [Vector4](repeating: Rotation.identity, count: joints)
        guard joints > 0 else { return turns }
        for _ in 0..<passes {
            if (points[joints] - target).length < 1e-6 { break }
            for joint in stride(from: joints - 1, through: 0, by: -1) {
                let pivot = points[joint]
                var turn = Rotation.from(points[joints] - pivot, to: target - pivot)
                let whole = Rotation.normalize(Rotation.concatenate(turns[joint], then: turn))
                let allowed = clamp(whole, to: limits.indices.contains(joint) ? limits[joint] : 180)
                turn = Rotation.concatenate(Rotation.inverse(turns[joint]), then: allowed)
                turns[joint] = allowed
                for i in (joint + 1)...joints { points[i] = pivot + Rotation.rotate(points[i] - pivot, by: turn) }
                for later in (joint + 1)..<max(joints, joint + 1) {
                    turns[later] = Rotation.normalize(Rotation.concatenate(turns[later], then: turn))
                }
            }
        }
        return turns
    }

    private static func clamp(_ q: Vector4, to degrees: Double) -> Vector4 {
        let q = q.w < 0 ? -q : q
        let axisAngle = Rotation.axisAngle(quaternion: q)
        let limit = degrees * .pi / 180
        guard axisAngle.w > limit else { return q }
        return Rotation.quaternion(axisAngle: Vector4(axisAngle.x, axisAngle.y, axisAngle.z, limit))
    }
}
