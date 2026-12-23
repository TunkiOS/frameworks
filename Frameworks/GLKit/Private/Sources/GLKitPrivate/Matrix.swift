import Foundation

/// A square matrix with 2, 3 or 4 columns, which lie one after another as OpenGL has them. It counts with double precision, so
/// that only the results are rounded.
public struct Matrix: Equatable, Sendable {
    public let size: Int
    public var values: [Double]

    public init(size: Int, _ values: [Double]) {
        precondition(values.count == size * size)
        self.size = size
        self.values = values
    }

    public init(size: Int, _ values: [Float]) { self.init(size: size, values.map(Double.init)) }

    public static func identity(_ size: Int) -> Matrix {
        Matrix(size: size, (0..<size * size).map { $0 % (size + 1) == 0 ? 1.0 : 0 })
    }

    public var floats: [Float] { values.map(Float.init) }

    public subscript(column: Int, row: Int) -> Double {
        get { values[column * size + row] }
        set { values[column * size + row] = newValue }
    }

    public var transposed: Matrix {
        var result = self
        for column in 0..<size {
            for row in 0..<size { result[row, column] = self[column, row] }
        }
        return result
    }

    /// The first rows of the first columns.
    public func corner(_ size: Int) -> Matrix {
        Matrix(size: size, (0..<size).flatMap { column in (0..<size).map { self[column, $0] } })
    }

    public static func * (left: Matrix, right: [Double]) -> [Double] {
        (0..<left.size).map { row in (0..<left.size).reduce(0) { $0 + left[$1, row] * right[$1] } }
    }

    public static func * (left: Matrix, right: Matrix) -> Matrix {
        let size = left.size
        return Matrix(size: size, (0..<size).flatMap { left * Array(right.values[$0 * size..<($0 + 1) * size]) })
    }

    /// The matrix that undoes this one, or nil when there is none. Rows are eliminated with the largest number first.
    public var inverse: Matrix? {
        var left = self, right = Matrix.identity(size)
        let largest = values.map(abs).max() ?? 0
        guard largest > 0, values.allSatisfy(\.isFinite) else { return nil }
        for step in 0..<size {
            guard let pivot = (step..<size).max(by: { abs(left[step, $0]) < abs(left[step, $1]) }) else { return nil }
            // What is left of a dependent row is the rounding of the steps before.
            let rowSize = (0..<size).map { abs(self[$0, pivot]) }.max() ?? 0
            guard abs(left[step, pivot]) > 1e-15 * max(rowSize, .leastNormalMagnitude), left[step, pivot] != 0 else { return nil }
            for column in 0..<size {
                (left[column, step], left[column, pivot]) = (left[column, pivot], left[column, step])
                (right[column, step], right[column, pivot]) = (right[column, pivot], right[column, step])
            }
            let divisor = left[step, step]
            for column in 0..<size {
                left[column, step] /= divisor
                right[column, step] /= divisor
            }
            for row in 0..<size where row != step {
                let factor = left[step, row]
                guard factor != 0 else { continue }
                for column in 0..<size {
                    left[column, row] -= factor * left[column, step]
                    right[column, row] -= factor * right[column, step]
                }
            }
        }
        return right
    }

    public static func translation(_ x: Double, _ y: Double, _ z: Double) -> Matrix {
        Matrix(size: 4, [1.0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, x, y, z, 1])
    }

    public static func scale(_ x: Double, _ y: Double, _ z: Double) -> Matrix {
        Matrix(size: 4, [x, 0, 0, 0, 0, y, 0, 0, 0, 0, z, 0, 0, 0, 0, 1])
    }

    /// Turns around an axis of any length but 0.
    public static func rotation(_ radians: Double, _ x: Double, _ y: Double, _ z: Double) -> Matrix {
        let length = (x * x + y * y + z * z).squareRoot()
        let axis = [x / length, y / length, z / length], cosine = cos(radians), sine = sin(radians)
        var result = Matrix.identity(4)
        for column in 0..<3 {
            for row in 0..<3 { result[column, row] = axis[column] * axis[row] * (1 - cosine) + (column == row ? cosine : 0) }
            // The part that is the cross product with the axis.
            result[column, (column + 1) % 3] += axis[(column + 2) % 3] * sine
            result[column, (column + 2) % 3] -= axis[(column + 1) % 3] * sine
        }
        return result
    }
}

/// From a scene to a window and back.
public enum Projection {
    /// Where a point of the scene is in the window, and its depth from 0 to 1.
    public static func project(_ point: [Double], model: Matrix, projection: Matrix, viewport: [Double]) -> [Double] {
        let clip = projection * (model * (point + [1]))
        let device = clip.prefix(3).map { $0 / clip[3] }
        return [viewport[0] + viewport[2] * (device[0] + 1) / 2, viewport[1] + viewport[3] * (device[1] + 1) / 2, (device[2] + 1) / 2]
    }

    /// Which point of the scene is at a place of the window, or nil when the matrices can't be undone.
    public static func unproject(_ point: [Double], model: Matrix, projection: Matrix, viewport: [Double]) -> [Double]? {
        guard let inverse = (projection * model).inverse else { return nil }
        let device = [(point[0] - viewport[0]) / viewport[2] * 2 - 1, (point[1] - viewport[1]) / viewport[3] * 2 - 1, point[2] * 2 - 1, 1]
        let scene = inverse * device
        return scene.prefix(3).map { $0 / scene[3] }
    }
}

/// The matrices that a drawing goes through, the last one on top.
public final class MatrixStack {
    private var matrices = [Matrix.identity(4)]

    public init() {}

    public var count: Int { matrices.count }

    public var top: Matrix {
        get { matrices[matrices.count - 1] }
        set { matrices[matrices.count - 1] = newValue }
    }

    /// Puts the top matrix on the stack once more.
    public func push() { matrices.append(top) }

    /// Takes the top matrix away, but never the last one.
    public func pop() {
        if matrices.count > 1 { matrices.removeLast() }
    }

    public func multiply(_ matrix: Matrix) {
        // Each result is rounded as it is given back, so that what's drawn is the same matrix that is counted with.
        top = Matrix(size: 4, (top * matrix).floats)
    }
}

/// The strings that vectors and matrices have.
public enum Description {
    public static func vector(_ values: [Float]) -> String {
        "{" + values.map { String(format: "%g", Double($0)) }.joined(separator: ", ") + "}"
    }

    /// The columns in braces of their own.
    public static func matrix(_ values: [Float], size: Int) -> String {
        "{" + (0..<size).map { vector(Array(values[$0 * size..<($0 + 1) * size])) }.joined(separator: ", ") + "}"
    }

    /// The vector part and then the scalar.
    public static func quaternion(_ values: [Float]) -> String {
        "{" + vector(Array(values[..<3])) + String(format: ", %g}", Double(values[3]))
    }
}
