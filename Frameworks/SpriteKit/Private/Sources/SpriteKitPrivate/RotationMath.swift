#if canImport(simd)
import Darwin
import simd

/// Rotation about the three axes, as a node that turns in 3D keeps it.
///
/// A rotation is applied about x first, then y, then z.
public enum RotationMath {
    /// The matrix for rotations about x, y and z, in radians.
    public static func matrix(euler angles: SIMD3<Float>) -> simd_float3x3 {
        let (sx, cx) = (sin(angles.x), cos(angles.x))
        let (sy, cy) = (sin(angles.y), cos(angles.y))
        let (sz, cz) = (sin(angles.z), cos(angles.z))
        let x = simd_float3x3(columns: (SIMD3(1, 0, 0), SIMD3(0, cx, sx), SIMD3(0, -sx, cx)))
        let y = simd_float3x3(columns: (SIMD3(cy, 0, -sy), SIMD3(0, 1, 0), SIMD3(sy, 0, cy)))
        let z = simd_float3x3(columns: (SIMD3(cz, sz, 0), SIMD3(-sz, cz, 0), SIMD3(0, 0, 1)))
        return z * y * x
    }

    /// The angles about x, y and z that make the matrix.
    public static func euler(from matrix: simd_float3x3) -> SIMD3<Float> {
        let sinY = min(max(-matrix.columns.0.z, -1), 1)
        let y = asin(sinY)
        if abs(sinY) > 0.999_999 {
            // Looking straight along an axis, x and z turn the same way; give it all to z.
            return SIMD3(0, y, atan2(-matrix.columns.1.x, matrix.columns.1.y))
        }
        return SIMD3(atan2(matrix.columns.1.z, matrix.columns.2.z), y, atan2(matrix.columns.0.y, matrix.columns.0.x))
    }

    /// How a node turned by the matrix looks from the front, as a turn, then a stretch of
    /// each axis. A negative `scaleY` means the node faces away.
    public static func flatten(_ matrix: simd_float3x3) -> (rotation: Float, scaleX: Float, scaleY: Float) {
        let column0 = SIMD2(matrix.columns.0.x, matrix.columns.0.y)
        let column1 = SIMD2(matrix.columns.1.x, matrix.columns.1.y)
        let scaleX = length(column0)
        let facing: Float = (column0.x * column1.y - column0.y * column1.x) < 0 ? -1 : 1
        let scaleY = length(column1) * facing
        let rotation = scaleX > 1e-6 ? atan2(column0.y, column0.x) : atan2(column1.x * -facing, column1.y * facing)
        return (rotation, scaleX, scaleY)
    }
}
#endif
