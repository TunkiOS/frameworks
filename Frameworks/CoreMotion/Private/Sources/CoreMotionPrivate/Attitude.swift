import Foundation

/// A vector in the device's axes: x to the right of the screen, y to its top, z out of it.
public struct Vector: Equatable, Sendable {
    public var x, y, z: Double
    public init(_ x: Double, _ y: Double, _ z: Double) { (self.x, self.y, self.z) = (x, y, z) }
    public static let zero = Vector(0, 0, 0)

    public var length: Double { (x * x + y * y + z * z).squareRoot() }
    static func * (vector: Vector, factor: Double) -> Vector { Vector(vector.x * factor, vector.y * factor, vector.z * factor) }
    static func - (a: Vector, b: Vector) -> Vector { Vector(a.x - b.x, a.y - b.y, a.z - b.z) }
    func dot(_ other: Vector) -> Double { x * other.x + y * other.y + z * other.z }
    func cross(_ other: Vector) -> Vector { Vector(y * other.z - z * other.y, z * other.x - x * other.z, x * other.y - y * other.x) }
}

/// How the device is turned: the rotation from its axes to the ones of the reference frame, whose z points up.
public struct Attitude: Equatable, Sendable {
    public var x, y, z, w: Double
    public init(x: Double, y: Double, z: Double, w: Double) { (self.x, self.y, self.z, self.w) = (x, y, z, w) }
    public static let identity = Attitude(x: 0, y: 0, z: 0, w: 1)

    /// Roll about the device's y axis comes first, then pitch about its x axis, then yaw about z.
    public init(roll: Double, pitch: Double, yaw: Double) {
        self = Attitude(angle: yaw, about: Vector(0, 0, 1)) * Attitude(angle: pitch, about: Vector(1, 0, 0)) * Attitude(angle: roll, about: Vector(0, 1, 0))
    }

    /// A turn about an axis of length 1.
    public init(angle: Double, about axis: Vector) {
        let sine = sin(angle / 2)
        self.init(x: axis.x * sine, y: axis.y * sine, z: axis.z * sine, w: cos(angle / 2))
    }

    /// The second turn, and then the first one.
    public static func * (a: Attitude, b: Attitude) -> Attitude {
        Attitude(x: a.w * b.x + a.x * b.w + a.y * b.z - a.z * b.y, y: a.w * b.y - a.x * b.z + a.y * b.w + a.z * b.x,
                 z: a.w * b.z + a.x * b.y - a.y * b.x + a.z * b.w, w: a.w * b.w - a.x * b.x - a.y * b.y - a.z * b.z)
    }

    public var inverse: Attitude { Attitude(x: -x, y: -y, z: -z, w: w) }
    var normalized: Attitude {
        let length = (x * x + y * y + z * z + w * w).squareRoot()
        return length > 0 ? Attitude(x: x / length, y: y / length, z: z / length, w: w / length) : .identity
    }

    /// What turned the device from another attitude to this one.
    public func relative(to other: Attitude) -> Attitude { other.inverse * self }

    /// The matrix that takes vectors of the reference frame to the device's axes, by rows. The quaternion isn't normalized first.
    public var matrix: [[Double]] {
        [[1 - 2 * (y * y + z * z), 2 * (x * y + w * z), 2 * (x * z - w * y)],
         [2 * (x * y - w * z), 1 - 2 * (x * x + z * z), 2 * (y * z + w * x)],
         [2 * (x * z + w * y), 2 * (y * z - w * x), 1 - 2 * (x * x + y * y)]]
    }

    public var roll: Double { atan2(-matrix[0][2], matrix[2][2]) }
    public var pitch: Double { asin(min(max(matrix[1][2], -1), 1)) }
    public var yaw: Double { atan2(-matrix[1][0], matrix[1][1]) }

    /// The reference frame's up, in the device's axes.
    var up: Vector { Vector(matrix[0][2], matrix[1][2], matrix[2][2]) }
    /// Gravity in the device's axes, 1 long.
    public var gravity: Vector { up * -1 }

    /// A vector of the device in the reference frame.
    func toReference(_ vector: Vector) -> Vector {
        let rows = matrix
        return Vector(rows[0][0] * vector.x + rows[1][0] * vector.y + rows[2][0] * vector.z, rows[0][1] * vector.x + rows[1][1] * vector.y + rows[2][1] * vector.z,
                      rows[0][2] * vector.x + rows[1][2] * vector.y + rows[2][2] * vector.z)
    }
}
