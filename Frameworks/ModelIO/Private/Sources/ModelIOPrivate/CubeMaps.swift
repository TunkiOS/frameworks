#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif
import SceneModel

/// Cube textures: six square faces in one image, one under the other, in the order +X, -X, +Y, -Y, +Z, -Z.
public enum CubeMaps {

    /// A cube of six images of one size and format, or nil if they differ or aren't six.
    public static func cube(faces: [ModelTexture]) -> ModelTexture? {
        guard faces.count == 6, let first = faces.first, let encoding = first.channelEncoding else { return nil }
        var texels: [UInt8] = []
        for face in faces {
            guard face.dimensions == first.dimensions, face.rowStride == first.rowStride, face.channelCount == first.channelCount,
                  face.channelEncoding == encoding, let bytes = face.texelDataWithTopLeftOrigin() else { return nil }
            texels += bytes
        }
        return ModelTexture(data: texels, topLeftOrigin: true, name: "",
                            dimensions: SIMD2(first.dimensions.x, first.dimensions.y * 6), rowStride: first.rowStride,
                            channelCount: first.channelCount, channelEncoding: encoding, isCube: true)
    }

    /// The direction through the point (u, v) of a face, both from -1 to 1, v downward.
    public static func direction(face: Int, u: Float, v: Float) -> SIMD3<Float> {
        let vector: SIMD3<Float> = switch face {
        case 0: SIMD3(1, -v, -u)
        case 1: SIMD3(-1, -v, u)
        case 2: SIMD3(u, 1, v)
        case 3: SIMD3(u, -1, -v)
        case 4: SIMD3(u, -v, 1)
        default: SIMD3(-u, -v, -1)
        }
        return normalized(vector)
    }

    /// The face a direction goes through, and where on it, both from -1 to 1.
    public static func place(of direction: SIMD3<Float>) -> (face: Int, u: Float, v: Float) {
        let (x, y, z) = (direction.x, direction.y, direction.z)
        if abs(x) >= abs(y), abs(x) >= abs(z), x != 0 {
            return x > 0 ? (0, -z / x, -y / x) : (1, -z / x, y / x)
        }
        if abs(y) >= abs(z), y != 0 {
            return y > 0 ? (2, x / y, z / y) : (3, -x / y, z / y)
        }
        guard z != 0 else { return (4, 0, 0) }
        return z > 0 ? (4, x / z, -y / z) : (5, x / z, y / z)
    }

    /// A cube texture's colors as floats: `size` by `size` for each face.
    struct Faces {
        let size: Int
        var colors: [SIMD4<Float>]

        /// The faces of an eight-bit or float texture; nil for another kind, or one that isn't a cube.
        init?(_ texture: ModelTexture) {
            let size = Int(texture.dimensions.x), channels = texture.channelCount
            guard size > 0, Int(texture.dimensions.y) == size * 6, (1...4).contains(channels),
                  let encoding = texture.channelEncoding, encoding == .uInt8 || encoding == .float32,
                  let texels = texture.texelDataWithTopLeftOrigin() else { return nil }
            self.size = size
            colors = []
            colors.reserveCapacity(size * size * 6)
            texels.withUnsafeBytes { bytes in
                for row in 0..<(size * 6) {
                    for column in 0..<size {
                        var color = SIMD4<Float>(0, 0, 0, 1)
                        for channel in 0..<channels {
                            let offset = row * texture.rowStride + (column * channels + channel) * encoding.bytesPerChannel
                            guard offset + encoding.bytesPerChannel <= bytes.count else { continue }
                            color[channel] = encoding == .uInt8 ? Float(bytes[offset]) / 255
                                                                : bytes.loadUnaligned(fromByteOffset: offset, as: Float.self)
                        }
                        colors.append(color)
                    }
                }
            }
        }

        /// The color a direction sees, blended between the texels around it.
        func color(_ direction: SIMD3<Float>) -> SIMD4<Float> {
            let place = CubeMaps.place(of: direction)
            let x = min(max((place.u + 1) / 2 * Float(size) - 0.5, 0), Float(size - 1))
            let y = min(max((place.v + 1) / 2 * Float(size) - 0.5, 0), Float(size - 1))
            let (x0, y0) = (Int(x), Int(y))
            let (x1, y1) = (min(x0 + 1, size - 1), min(y0 + 1, size - 1))
            let start = place.face * size * size
            func texel(_ x: Int, _ y: Int) -> SIMD4<Float> { colors[start + y * size + x] }
            let (fx, fy) = (x - Float(x0), y - Float(y0))
            let top = texel(x0, y0) * (1 - fx) + texel(x1, y0) * fx
            let bottom = texel(x0, y1) * (1 - fx) + texel(x1, y1) * fx
            return top * (1 - fy) + bottom * fy
        }
    }

    /// The light a surface of a roughness (0 a mirror, 1 fully rough) shows from each direction, as an eight-bit RGBA cube
    /// of faces `size` across. Each texel weighs the source over the GGX distribution of the square of the roughness, seen
    /// along the normal, with a fixed sequence of samples: the environment prefilter of Karis's "Real Shading in Unreal
    /// Engine 4" (SIGGRAPH 2013).
    public static func prefiltered(_ source: ModelTexture, size: Int, roughness: Float, samples: Int = 1024) -> [UInt8]? {
        guard size > 0, let faces = Faces(source) else { return nil }
        let alpha = roughness * roughness
        let halves = halfVectors(alpha: alpha, count: alpha == 0 ? 1 : samples)
        var texels = [UInt8]()
        texels.reserveCapacity(size * size * 24)
        for face in 0..<6 {
            for row in 0..<size {
                for column in 0..<size {
                    let normal = direction(face: face, u: (Float(column) + 0.5) / Float(size) * 2 - 1,
                                           v: (Float(row) + 0.5) / Float(size) * 2 - 1)
                    let color = filtered(faces, normal: normal, halves: halves)
                    for channel in 0..<4 { texels.append(UInt8(min(max(color[channel], 0), 1) * 255 + 0.5)) }
                }
            }
        }
        return texels
    }

    /// A cube of a source's light prefiltered for one roughness.
    public static func irradiance(_ source: ModelTexture, name: String, dimensions: SIMD2<Int32>, roughness: Float) -> ModelTexture? {
        let size = Int(min(dimensions.x, dimensions.y))
        guard let texels = prefiltered(source, size: size, roughness: min(max(roughness, 0), 1)) else { return nil }
        return ModelTexture(data: texels, topLeftOrigin: true, name: name, dimensions: SIMD2(Int32(size), Int32(size * 6)),
                            rowStride: size * 4, channelCount: 4, channelEncoding: .uInt8, isCube: true)
    }

    /// A cube of a source's prefiltered light, and the texels of its mip levels, from a mirror's to a fully rough surface's.
    public static func irradianceLevels(_ source: ModelTexture, name: String, dimensions: SIMD2<Int32>)
        -> (texture: ModelTexture, levels: [[UInt8]])? {
        let size = Int(min(dimensions.x, dimensions.y))
        guard size > 0, Faces(source) != nil else { return nil }
        let count = Int.bitWidth - size.leadingZeroBitCount
        let levels = (0..<count).compactMap { level in
            prefiltered(source, size: max(size >> level, 1), roughness: count > 1 ? Float(level) / Float(count - 1) : 0)
        }
        let texture = ModelTexture(data: levels[0], topLeftOrigin: true, name: name, dimensions: SIMD2(Int32(size), Int32(size * 6)),
                                   rowStride: size * 4, channelCount: 4, channelEncoding: .uInt8, isCube: true)
        return (texture, levels)
    }

    private static func filtered(_ faces: Faces, normal: SIMD3<Float>, halves: [SIMD3<Float>]) -> SIMD4<Float> {
        let up: SIMD3<Float> = abs(normal.z) < 0.999 ? SIMD3(0, 0, 1) : SIMD3(1, 0, 0)
        let tangent = normalized(cross(up, normal)), bitangent = cross(normal, tangent)
        var (sum, weight) = (SIMD4<Float>.zero, Float(0))
        for half in halves {
            let h = tangent * half.x + bitangent * half.y + normal * half.z
            let cosine = 2 * half.z * half.z - 1
            guard cosine > 0 else { continue }
            sum += faces.color(h * (2 * half.z) - normal) * cosine
            weight += cosine
        }
        return weight > 0 ? sum / weight : faces.color(normal)
    }

    /// Half vectors around +Z spread as GGX does, over the Hammersley points.
    private static func halfVectors(alpha: Float, count: Int) -> [SIMD3<Float>] {
        (0..<count).map { index in
            guard count > 1 else { return SIMD3(0, 0, 1) }
            var bits = UInt32(index), reversed: UInt32 = 0
            for _ in 0..<32 { reversed = reversed << 1 | bits & 1; bits >>= 1 }
            let x = (Float(index) + 0.5) / Float(count), y = Float(Double(reversed) / 4294967296)
            let angle = 2 * Float.pi * x
            let cosine = ((1 - y) / (1 + (alpha * alpha - 1) * y)).squareRoot()
            let sine = max(1 - cosine * cosine, 0).squareRoot()
            return SIMD3(cos(angle) * sine, sin(angle) * sine, cosine)
        }
    }

    private static func cross(_ a: SIMD3<Float>, _ b: SIMD3<Float>) -> SIMD3<Float> {
        SIMD3(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x)
    }

    private static func normalized(_ v: SIMD3<Float>) -> SIMD3<Float> {
        let length = (v * v).sum().squareRoot()
        return length > 0 ? v / length : v
    }
}
