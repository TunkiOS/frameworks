import Foundation

/// Moves a mesh's vertices with a skeleton, or toward other meshes.
public enum Deformation {

    /// Vectors moved by bones. Each vertex has as many weights and bones as `perVertex`; each bone's matrix is sixteen
    /// numbers, rows that multiply row vectors. Normals are turned and not moved.
    public static func skin(_ vectors: [Float], isNormal: Bool, weights: [Float], bones: [Int], perVertex: Int, matrices: [[Float]]) -> [Float] {
        var result = vectors
        let count = vectors.count / 3
        guard perVertex > 0, weights.count >= count * perVertex, bones.count >= count * perVertex else { return vectors }
        let w: Float = isNormal ? 0 : 1
        for vertex in 0..<count {
            let x = vectors[vertex * 3], y = vectors[vertex * 3 + 1], z = vectors[vertex * 3 + 2]
            var moved = SIMD3<Float>.zero
            var total: Float = 0
            for i in vertex * perVertex ..< (vertex + 1) * perVertex where weights[i] != 0 && matrices.indices.contains(bones[i]) {
                let m = matrices[bones[i]]
                let point = SIMD3(x * m[0] + y * m[4] + z * m[8] + w * m[12], x * m[1] + y * m[5] + z * m[9] + w * m[13],
                                  x * m[2] + y * m[6] + z * m[10] + w * m[14])
                moved += point * weights[i]
                total += weights[i]
            }
            guard total > 0 else { continue }
            if isNormal {
                let length = (moved * moved).sum().squareRoot()
                if length > 0 { moved /= length }
            } else {
                moved /= total
            }
            result[vertex * 3] = moved.x
            result[vertex * 3 + 1] = moved.y
            result[vertex * 3 + 2] = moved.z
        }
        return result
    }

    /// Values mixed with targets'. A normalized mix takes the base's share down as the targets' go up; an additive one
    /// adds the targets' to the base's. Targets of another length are left out.
    public static func morph(_ base: [Float], targets: [(values: [Float], weight: Float)], isAdditive: Bool) -> [Float] {
        let used = targets.filter { $0.weight != 0 && $0.values.count == base.count }
        guard !used.isEmpty else { return base }
        let share = isAdditive ? 1 : 1 - used.reduce(0) { $0 + $1.weight }
        var result = base.map { $0 * share }
        for target in used {
            for i in result.indices { result[i] += target.values[i] * target.weight }
        }
        return result
    }
}
