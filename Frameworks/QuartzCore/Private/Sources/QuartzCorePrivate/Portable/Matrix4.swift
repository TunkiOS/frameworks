#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

/// 4x4 matrices as 16 numbers, row by row, rows multiplied from the left by points (as CATransform3D is).
public enum Matrix4 {
    public static let identity: [Double] = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]

    /// Whether the matrix only acts in the x-y plane.
    public static func isFlat(_ m: [Double]) -> Bool {
        [2, 3, 6, 7, 8, 9, 11, 14].allSatisfy { m[$0] == 0 } && m[10] == 1 && m[15] == 1
    }

    /// `a` then `b`.
    public static func multiply(_ a: [Double], _ b: [Double]) -> [Double] {
        var r = [Double](repeating: 0, count: 16)
        for row in 0..<4 { for column in 0..<4 {
            for k in 0..<4 { r[row * 4 + column] += a[row * 4 + k] * b[k * 4 + column] }
        } }
        return r
    }

    /// The inverse by Gauss-Jordan elimination; nil if the matrix is singular.
    public static func inverse(_ m: [Double]) -> [Double]? {
        var a = m
        var r = identity
        for column in 0..<4 {
            var pivot = column
            for row in column..<4 where abs(a[row * 4 + column]) > abs(a[pivot * 4 + column]) { pivot = row }
            guard abs(a[pivot * 4 + column]) > 1e-12 else { return nil }
            if pivot != column {
                for k in 0..<4 { a.swapAt(column * 4 + k, pivot * 4 + k); r.swapAt(column * 4 + k, pivot * 4 + k) }
            }
            let divisor = a[column * 4 + column]
            for k in 0..<4 { a[column * 4 + k] /= divisor; r[column * 4 + k] /= divisor }
            for row in 0..<4 where row != column {
                let factor = a[row * 4 + column]
                guard factor != 0 else { continue }
                for k in 0..<4 { a[row * 4 + k] -= factor * a[column * 4 + k]; r[row * 4 + k] -= factor * r[column * 4 + k] }
            }
        }
        return r
    }
}

/// A flat transform as scale, rotation, then translation, so that
/// mixing two turns instead of shearing.
public struct Decomposed2D {
    public var scaleX, scaleY, rotation, tx, ty: Double

    public init(a: Double, b: Double, c: Double, d: Double, tx: Double, ty: Double) {
        scaleX = (a * a + b * b).squareRoot()
        rotation = atan2(b, a)
        // The y axis's length, signed so a mirror image stays mirrored.
        let determinant = a * d - b * c
        scaleY = scaleX == 0 ? (c * c + d * d).squareRoot() : determinant / scaleX
        (self.tx, self.ty) = (tx, ty)
    }

    /// The four linear entries a, b, c, d.
    public var linear: (Double, Double, Double, Double) {
        let (c, s) = (cos(rotation), sin(rotation))
        return (scaleX * c, scaleX * s, -scaleY * s, scaleY * c)
    }

    public func mixed(with other: Decomposed2D, _ t: Double) -> Decomposed2D {
        var r = self
        func mix(_ x: Double, _ y: Double) -> Double { x + (y - x) * t }
        (r.scaleX, r.scaleY, r.rotation) = (mix(scaleX, other.scaleX), mix(scaleY, other.scaleY), mix(rotation, other.rotation))
        (r.tx, r.ty) = (mix(tx, other.tx), mix(ty, other.ty))
        return r
    }
}
