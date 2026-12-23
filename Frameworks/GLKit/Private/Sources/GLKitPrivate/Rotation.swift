import Foundation

/// A quaternion: x, y and z, and the scalar w last.
public struct Rotation: Equatable {
    public var x, y, z, w: Double

    public init(_ x: Double, _ y: Double, _ z: Double, _ w: Double) {
        (self.x, self.y, self.z, self.w) = (x, y, z, w)
    }

    /// The rotation of a matrix, whose columns should be at right angles and as long as 1. Any other matrix gets a result too.
    public init(_ matrix: Matrix) {
        let trace = matrix[0, 0] + matrix[1, 1] + matrix[2, 2]
        if trace >= 0 {
            let double = (trace + 1).squareRoot()
            self.init((matrix[1, 2] - matrix[2, 1]) / (2 * double), (matrix[2, 0] - matrix[0, 2]) / (2 * double),
                      (matrix[0, 1] - matrix[1, 0]) / (2 * double), double / 2)
            return
        }
        // The largest part comes from the diagonal, as dividing by a small one loses precision.
        let first = matrix[0, 0] > matrix[1, 1] ? (matrix[0, 0] > matrix[2, 2] ? 0 : 2) : (matrix[1, 1] > matrix[2, 2] ? 1 : 2)
        let second = (first + 1) % 3, third = (first + 2) % 3
        let double = (1 + matrix[first, first] - matrix[second, second] - matrix[third, third]).squareRoot()
        var parts = [0.0, 0, 0]
        parts[first] = double / 2
        parts[second] = (matrix[first, second] + matrix[second, first]) / (2 * double)
        parts[third] = (matrix[first, third] + matrix[third, first]) / (2 * double)
        self.init(parts[0], parts[1], parts[2], (matrix[second, third] - matrix[third, second]) / (2 * double))
    }

    private var length: Double { (x * x + y * y + z * z + w * w).squareRoot() }

    /// How far this turns, from 0 to a whole turn. The quaternion should be as long as 1; one that is so long that its scalar is
    /// no cosine is shortened.
    public var angle: Double { 2 * acos(abs(w) > 1 ? w / length : w) }

    /// What this turns around, as long as 1, or 0 for no rotation.
    public var axis: [Double] {
        let part = (x * x + y * y + z * z).squareRoot()
        return part == 0 ? [0, 0, 0] : [x / part, y / part, z / part]
    }

    /// A rotation between two, on the shorter way, and on along it when the fraction isn't from 0 to 1.
    public func interpolated(to end: Rotation, _ fraction: Double) -> Rotation {
        let dot = x * end.x + y * end.y + z * end.z + w * end.w
        let near = abs(dot), sign = dot < 0 ? -1.0 : 1
        var from = 1 - fraction, to = fraction
        // Rotations that are nearly the same lie on a line, and an angle between them would be too small to divide by.
        if near < 0.9999 {
            let angle = acos(near)
            from = sin(from * angle) / sin(angle)
            to = sin(to * angle) / sin(angle)
        }
        to *= sign
        return Rotation(x * from + end.x * to, y * from + end.y * to, z * from + end.z * to, w * from + end.w * to)
    }

    /// Turns a vector, without a change of its length whatever that of the quaternion is.
    public func turn(_ vector: [Double]) -> [Double] {
        let length = length, x = x / length, y = y / length, z = z / length, w = w / length
        // q v q*, with the products of the vector parts written out.
        let cross = [y * vector[2] - z * vector[1], z * vector[0] - x * vector[2], x * vector[1] - y * vector[0]].map { 2 * $0 }
        return [vector[0] + w * cross[0] + y * cross[2] - z * cross[1],
                vector[1] + w * cross[1] + z * cross[0] - x * cross[2],
                vector[2] + w * cross[2] + x * cross[1] - y * cross[0]]
    }
}
