#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import SilicaOnyx2D

/// Raw eight-bit image samples decoded by the Onyx2D PNG backend.
public struct PNGImage {
    /// The decoded pixel dimensions and component ordering.
    public let layout: ImagePixelLayout
    /// The color model of the decoded samples.
    public let space: ColorSpaceDescriptor
    /// The decoded, straight-alpha samples in row order.
    public let data: Data

    /// Reads a PNG stream and exposes its pixels in a CoreGraphics layout.
    public init?(data: Data) {
        let bytes = Array(data)
        guard bytes.count >= 33, bytes.prefix(8).elementsEqual([137, 80, 78, 71, 13, 10, 26, 10]),
              let decoded = Onyx2DBackend.decodePNG(data) else { return nil }
        let colorType = bytes[25]
        let grayscale = colorType == 0 || colorType == 4
        var alpha = colorType == 4 || colorType == 6
        var offset = 8
        while offset <= bytes.count - 12 {
            let length = Int(bytes[offset]) << 24 | Int(bytes[offset + 1]) << 16 |
                Int(bytes[offset + 2]) << 8 | Int(bytes[offset + 3])
            guard length <= bytes.count - offset - 12 else { return nil }
            if bytes[offset + 4..<offset + 8].elementsEqual([116, 82, 78, 83]) { alpha = true }
            offset += 12 + length
        }
        let components = grayscale ? 1 : 3
        let pixelBytes = grayscale ? (alpha ? 2 : 1) : 4
        let info: UInt32 = alpha ? 3 : grayscale ? 0 : 5
        let row = decoded.width * pixelBytes
        guard let layout = ImagePixelLayout(width: decoded.width, height: decoded.height,
                                             bitsPerComponent: 8, bitsPerPixel: pixelBytes * 8,
                                             bytesPerRow: row, colorComponents: components, bitmapInfo: info),
              let space = ColorSpaceDescriptor.device(model: grayscale ? 0 : 1) else { return nil }
        self.layout = layout
        self.space = space
        var pixels = Data(count: row * layout.height)
        decoded.data.withUnsafeBytes { (source: UnsafeRawBufferPointer) in
            pixels.withUnsafeMutableBytes { (output: UnsafeMutableRawBufferPointer) in
                for y in 0..<layout.height {
                    for x in 0..<layout.width {
                        let input = y * decoded.bytesPerRow + x * 4
                        let target = y * row + x * pixelBytes
                        let opacity = Int(source[input + 3])
                        for channel in 0..<components {
                            let value = Int(source[input + channel])
                            output[target + channel] = opacity == 0 ? 0 : UInt8(min(255, (value * 255 + opacity / 2) / opacity))
                        }
                        if pixelBytes > components { output[target + components] = alpha ? UInt8(opacity) : 255 }
                    }
                }
            }
        }
        self.data = pixels
    }
}
