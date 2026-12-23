import Foundation

/// Three numbers: a position, a direction, a size or three angles.
public typealias Vector3 = SIMD3<Double>

/// Four numbers: a quaternion (its imaginary part, then its real one), or an axis and an angle.
public typealias Vector4 = SIMD4<Double>

extension SIMD3 where Scalar == Double {

    /// The sum of the products of the components.
    public func dot(_ other: Vector3) -> Double { (self * other).sum() }

    /// The vector at right angles to both.
    public func cross(_ other: Vector3) -> Vector3 {
        Vector3(y * other.z - z * other.y, z * other.x - x * other.z, x * other.y - y * other.x)
    }

    /// How long the vector is.
    public var length: Double { dot(self).squareRoot() }

    /// The same direction, one unit long; zero stays zero.
    public var normalized: Vector3 {
        let length = self.length
        return length > 1e-12 ? self / length : self
    }
}

/// Rotations, as quaternions, angles about the axes, and an angle about one axis.
public enum Rotation {

    /// No rotation.
    public static let identity = Vector4(0, 0, 0, 1)

    /// The rotation `first` followed by `second`.
    public static func concatenate(_ first: Vector4, then second: Vector4) -> Vector4 {
        let a = second, b = first
        return Vector4(
            a.w * b.x + a.x * b.w + a.y * b.z - a.z * b.y,
            a.w * b.y - a.x * b.z + a.y * b.w + a.z * b.x,
            a.w * b.z + a.x * b.y - a.y * b.x + a.z * b.w,
            a.w * b.w - a.x * b.x - a.y * b.y - a.z * b.z
        )
    }

    /// The rotation that undoes another.
    public static func inverse(_ q: Vector4) -> Vector4 { Vector4(-q.x, -q.y, -q.z, q.w) }

    /// The quaternion, one unit long.
    public static func normalize(_ q: Vector4) -> Vector4 {
        let length = (q * q).sum().squareRoot()
        return length > 1e-12 ? q / length : identity
    }

    /// The rotation about an axis (x, y, z) by an angle (w), in radians.
    public static func quaternion(axisAngle: Vector4) -> Vector4 {
        let axis = Vector3(axisAngle.x, axisAngle.y, axisAngle.z).normalized
        let half = axisAngle.w / 2
        guard axis != .zero else { return identity }
        return Vector4(axis * sin(half), cos(half))
    }

    /// The axis and the angle of a rotation; no axis for none.
    public static func axisAngle(quaternion q: Vector4) -> Vector4 {
        let axis = Vector3(q.x, q.y, q.z)
        let size = axis.length
        guard size > 1e-9 else { return .zero }
        return Vector4(axis / size, 2 * atan2(size, q.w))
    }

    /// The rotation about x, then y, then z, each about the scene's own axes.
    public static func quaternion(eulerAngles e: Vector3) -> Vector4 {
        let x = Vector4(sin(e.x / 2), 0, 0, cos(e.x / 2))
        let y = Vector4(0, sin(e.y / 2), 0, cos(e.y / 2))
        let z = Vector4(0, 0, sin(e.z / 2), cos(e.z / 2))
        return concatenate(concatenate(x, then: y), then: z)
    }

    /// The angles about x, y and z that make a rotation.
    public static func eulerAngles(quaternion q: Vector4) -> Vector3 {
        let sine = 2 * (q.w * q.y - q.x * q.z)
        guard abs(sine) < 1 - 1e-9 else {
            return Vector3(0, sine > 0 ? .pi / 2 : -.pi / 2, -2 * atan2(q.x, q.w) * (sine > 0 ? 1 : -1))
        }
        return Vector3(
            atan2(2 * (q.w * q.x + q.y * q.z), 1 - 2 * (q.x * q.x + q.y * q.y)),
            asin(sine),
            atan2(2 * (q.w * q.z + q.x * q.y), 1 - 2 * (q.y * q.y + q.z * q.z))
        )
    }

    /// A direction turned by a rotation.
    public static func rotate(_ v: Vector3, by q: Vector4) -> Vector3 {
        let u = Vector3(q.x, q.y, q.z)
        let t = 2 * u.cross(v)
        return v + q.w * t + u.cross(t)
    }

    /// The shortest rotation from one direction to another.
    public static func from(_ a: Vector3, to b: Vector3) -> Vector4 {
        let a = a.normalized, b = b.normalized
        let cosine = a.dot(b)
        if cosine > 1 - 1e-12 { return identity }
        if cosine < -1 + 1e-9 {
            let side = abs(a.x) < 0.9 ? Vector3(1, 0, 0) : Vector3(0, 1, 0)
            return Vector4(a.cross(side).normalized, 0)
        }
        return normalize(Vector4(a.cross(b), 1 + cosine))
    }

    /// A rotation part of the way from one to another, the short way round.
    public static func interpolate(_ a: Vector4, _ b: Vector4, _ t: Double) -> Vector4 {
        var cosine = (a * b).sum()
        let end = cosine < 0 ? -b : b
        cosine = abs(cosine)
        if cosine > 0.9995 { return normalize(a + (end - a) * t) }
        let angle = acos(min(cosine, 1))
        return (a * sin((1 - t) * angle) + end * sin(t * angle)) / sin(angle)
    }

    /// The rotation that points a front at a target, with a direction kept up.
    public static func look(along direction: Vector3, up: Vector3, front: Vector3 = Vector3(0, 0, -1)) -> Vector4 {
        let forward = direction.normalized
        guard forward != .zero else { return identity }
        var right = forward.cross(up)
        if right.length < 1e-9 { right = forward.cross(abs(forward.x) < 0.9 ? Vector3(1, 0, 0) : Vector3(0, 0, 1)) }
        right = right.normalized
        let above = right.cross(forward)
        let look = quaternion(columns: right, above, -forward)
        let own = from(front, to: Vector3(0, 0, -1))
        return concatenate(own, then: look)
    }

    /// The rotation whose axes are three directions at right angles.
    public static func quaternion(columns x: Vector3, _ y: Vector3, _ z: Vector3) -> Vector4 {
        let trace = x.x + y.y + z.z
        if trace > 0 {
            let s = (trace + 1).squareRoot() * 2
            return Vector4((y.z - z.y) / s, (z.x - x.z) / s, (x.y - y.x) / s, s / 4)
        }
        if x.x > y.y, x.x > z.z {
            let s = (1 + x.x - y.y - z.z).squareRoot() * 2
            return Vector4(s / 4, (y.x + x.y) / s, (z.x + x.z) / s, (y.z - z.y) / s)
        }
        if y.y > z.z {
            let s = (1 + y.y - x.x - z.z).squareRoot() * 2
            return Vector4((y.x + x.y) / s, s / 4, (z.y + y.z) / s, (z.x - x.z) / s)
        }
        let s = (1 + z.z - x.x - y.y).squareRoot() * 2
        return Vector4((z.x + x.z) / s, (z.y + y.z) / s, s / 4, (x.y - y.x) / s)
    }
}
