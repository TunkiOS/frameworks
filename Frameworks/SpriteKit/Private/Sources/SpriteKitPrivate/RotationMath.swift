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

    /// Where the unit vectors along x and y of a node turned by the matrix land on the screen, as
    /// seen straight on without perspective: the node's own x axis goes to `x` and its y axis to `y`.
    ///
    /// QUIRK: observed on macOS 27.0.1 by converting points of a child of a transform node to
    /// the scene at several angles and by drawing it. The picture is the matrix's transpose with
    /// its depth dropped: `x` is `(columns.0.x, columns.1.x)`
    /// and `y` is `(columns.0.y, columns.1.y)`. A node turned about z alone therefore turns clockwise on
    /// the screen, and one turned about x alone is as tall as the cosine of the angle. Pinned by
    /// `aNodeTurnedAboutXAndYIsSeenOrthographically`.
    public static func projection(_ matrix: simd_float3x3) -> (x: SIMD2<Float>, y: SIMD2<Float>) {
        (SIMD2(matrix.columns.0.x, matrix.columns.1.x), SIMD2(matrix.columns.0.y, matrix.columns.1.y))
    }
}
#endif
