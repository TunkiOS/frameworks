#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif
import SceneModel

/// The shape an out-of-focus point makes: the opening of a camera's aperture.
public enum Bokeh {
    /// An eight-bit RGBA picture of the opening, white on black: a disc, or with three blades or more a regular polygon
    /// with a corner to the right.
    public static func kernel(size: SIMD2<Int32>, bladeCount: Int) -> ModelTexture {
        let width = max(Int(size.x), 0), height = max(Int(size.y), 0)
        let radius = Float(min(width, height)) / 2
        let center = SIMD2<Float>(Float(width), Float(height)) / 2
        var texels: [UInt8] = []
        texels.reserveCapacity(width * height * 4)
        for row in 0..<height {
            for column in 0..<width {
                let inside = contains(SIMD2(Float(column), Float(row)) - center, radius: radius, bladeCount: bladeCount)
                texels += [UInt8](repeating: inside ? 255 : 0, count: 3) + [255]
            }
        }
        return ModelTexture(data: texels, topLeftOrigin: true, name: "bokeh", dimensions: SIMD2(Int32(width), Int32(height)),
                            rowStride: width * 4, channelCount: 4, channelEncoding: .uInt8, isCube: false)
    }

    /// Whether the opening holds a point, given from its center.
    static func contains(_ point: SIMD2<Float>, radius: Float, bladeCount: Int) -> Bool {
        guard bladeCount >= 3 else { return (point * point).sum() < radius * radius }
        // Inside when on the inner side of every edge: the edge's middle direction, half a corner on from each corner.
        let corner = 2 * Float.pi / Float(bladeCount)
        let apothem = radius * cos(corner / 2)
        return (0..<bladeCount).allSatisfy { blade in
            let angle = (Float(blade) + 0.5) * corner
            return point.x * cos(angle) + point.y * sin(angle) <= apothem
        }
    }
}
