import Foundation
import SpriteCore

/// Builds the pixels of procedural noise textures.
public enum NoiseTexture {
    /// What each pixel holds.
    public enum Kind: Sendable {
        /// One brightness on all three color channels.
        case grayscale
        /// Independent noise on each color channel.
        case color
        /// A direction: x and y of a unit vector, mapped from -1...1 to 0...1 in red and green.
        case vector
    }

    /// Noise of the given size. `smoothness` runs from 0, where every pixel is
    /// independent, to 1, where values change slowly across the image. The same
    /// seed always gives the same pixels.
    public static func make(width: Int, height: Int, smoothness: Float, kind: Kind, seed: UInt64) -> PixelBuffer {
        let width = max(width, 1), height = max(height, 1)
        let smooth = min(max(smoothness.isFinite ? smoothness : 0, 0), 1)
        // The distance between lattice points that values are drawn at.
        let spacing = 1 + smooth * smooth * Float(max(width, height)) * 0.5
        var buffer = PixelBuffer(width: width, height: height)
        for y in 0..<height {
            for x in 0..<width {
                let u = Float(x) / spacing, v = Float(y) / spacing
                let i = (y * width + x) * 4
                switch kind {
                case .grayscale:
                    let value = byte(sample(u, v, channel: 0, seed: seed))
                    buffer.pixels[i] = value; buffer.pixels[i + 1] = value; buffer.pixels[i + 2] = value
                case .color:
                    for channel in 0..<3 { buffer.pixels[i + channel] = byte(sample(u, v, channel: UInt64(channel), seed: seed)) }
                case .vector:
                    let angle = sample(u, v, channel: 0, seed: seed) * 2 * .pi
                    buffer.pixels[i] = byte(0.5 + 0.5 * cos(angle))
                    buffer.pixels[i + 1] = byte(0.5 + 0.5 * sin(angle))
                    buffer.pixels[i + 2] = 0
                }
                buffer.pixels[i + 3] = 255
            }
        }
        return buffer
    }

    private static func byte(_ value: Float) -> UInt8 { UInt8((min(max(value, 0), 1) * 255).rounded()) }

    /// A value in 0...1 for a lattice point.
    private static func lattice(_ x: Int, _ y: Int, channel: UInt64, seed: UInt64) -> Float {
        var z = seed &+ UInt64(bitPattern: Int64(x)) &* 0x9E37_79B9_7F4A_7C15 &+ UInt64(bitPattern: Int64(y)) &* 0xC2B2_AE3D_27D4_EB4F &+ channel &* 0x1656_67B1_9E37_79F9
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        z ^= z >> 31
        return Float(z >> 40) / Float(1 << 24)
    }

    /// Smoothly interpolated lattice values.
    private static func sample(_ u: Float, _ v: Float, channel: UInt64, seed: UInt64) -> Float {
        let x0 = Int(u.rounded(.down)), y0 = Int(v.rounded(.down))
        let fx = u - Float(x0), fy = v - Float(y0)
        let sx = fx * fx * (3 - 2 * fx), sy = fy * fy * (3 - 2 * fy)
        let a = lattice(x0, y0, channel: channel, seed: seed), b = lattice(x0 + 1, y0, channel: channel, seed: seed)
        let c = lattice(x0, y0 + 1, channel: channel, seed: seed), d = lattice(x0 + 1, y0 + 1, channel: channel, seed: seed)
        return (a + (b - a) * sx) + ((c + (d - c) * sx) - (a + (b - a) * sx)) * sy
    }
}
