import CoreGraphics
import Foundation
import ModelIOPrivate
import SceneCore
import SceneModel
import simd

// The values that pass between the framework's C types and the engine's.

extension matrix_double4x4 {
    /// The matrix of 16 numbers, a column after the other.
    init(doubles: [Double]) {
        self.init((0..<4).map { SIMD4(doubles: doubles.dropFirst($0 * 4)) })
    }

    var doubles: [Double] { [columns.0, columns.1, columns.2, columns.3].flatMap(\.doubles) }
}

extension MDLAxisAlignedBoundingBox {
    init(_ box: BoundingBox) { self.init(maxBounds: box.max, minBounds: box.min) }
    var engine: BoundingBox { BoundingBox(min: minBounds, max: maxBounds) }
}

extension CGColor {
    /// An sRGB color of an engine's red, green, blue and alpha.
    static func make(_ color: SIMD4<Float>) -> CGColor {
        CGColor(srgbRed: CGFloat(color.x), green: CGFloat(color.y), blue: CGFloat(color.z), alpha: CGFloat(color.w))
    }

    /// The color's components as red, green, blue and alpha, converted to sRGB if its space isn't gray or RGB.
    var engine: SIMD4<Float>? {
        let model = colorSpace?.model
        let color = model == .rgb || model == .monochrome ? self
            : converted(to: CGColorSpace(name: CGColorSpace.sRGB)!, intent: .defaultIntent, options: nil) ?? self
        guard let values = color.components?.map({ Float($0) }) else { return nil }
        switch values.count {
        case 2: return SIMD4(values[0], values[0], values[0], values[1])
        case 4...: return SIMD4(values[0], values[1], values[2], values[3])
        default: return nil
        }
    }
}

extension ImageBuffer {
    /// A CGImage of the pixels, eight-bit or float RGBA with alpha multiplied in; nil for another format.
    var image: CGImage? {
        let bits: Int, info: UInt32
        switch format {
        case .rgba8:
            (bits, info) = (8, CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue)
        case .rgba32Float:
            (bits, info) = (32, CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.floatComponents.rawValue
                | CGBitmapInfo.byteOrder32Little.rawValue)
        default: return nil
        }
        guard let provider = CGDataProvider(data: Data(pixels) as CFData) else { return nil }
        return CGImage(width: width, height: height, bitsPerComponent: bits, bitsPerPixel: bits * 4, bytesPerRow: bytesPerRow,
                       space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGBitmapInfo(rawValue: info), provider: provider,
                       decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }
}

extension Array where Element == Float {
    /// The numbers' bytes.
    var data: Data { withUnsafeBytes { Data($0) } }
}

/// The errors loads and exports give.
func modelError(_ message: String, code: Int = 0) -> NSError {
    NSError(domain: "MDLErrorDomain", code: code, userInfo: [NSLocalizedDescriptionKey: message])
}
