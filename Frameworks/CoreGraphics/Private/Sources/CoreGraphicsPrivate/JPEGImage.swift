#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import JPEG

/// The decoded samples and storage layout of a JPEG image.
public struct JPEGImage {
    public let layout: ImagePixelLayout
    public let space: ColorSpaceDescriptor
    public let data: Data

    public init?(data: Data) {
        var stream = Array(data)
        guard stream.starts(with: [0xFF, 0xD8]),
              let image = try? JPEG.Data.Rectangular<JPEG.Common>.decompress(stream: &stream) else { return nil }

        let components: Int
        let pixelBytes: Int
        let bitmapInfo: UInt32
        let model: Int32
        let pixels: [UInt8]
        switch image.layout.format {
        case .y:
            components = 1
            pixelBytes = 1
            bitmapInfo = 0
            model = 0
            pixels = image.unpack(as: JPEG.YCbCr.self).map(\.y)
        case .rgb, .ycc:
            components = 3
            pixelBytes = 4
            bitmapInfo = 5
            model = 1
            pixels = image.unpack(as: JPEG.RGB.self).flatMap { [$0.r, $0.g, $0.b, 255] }
        case .nonconforming(let keys, let precision):
            guard keys.count == 4, precision == 8 else { return nil }
            components = 4
            pixelBytes = 4
            bitmapInfo = 0
            model = 2
            let transform = image.metadata.compactMap { metadata -> UInt8? in
                guard case .application(14, let bytes) = metadata,
                      bytes.count >= 12, bytes.prefix(5).elementsEqual("Adobe".utf8) else { return nil }
                return bytes[11]
            }.first
            switch transform {
            case 0, nil:
                pixels = image.values.map { UInt8(clamping: $0) }
            case 2:
                // Adobe YCCK stores the first three channels in a
                // YCbCr transform of the CMY samples.
                let values = image.values.map { UInt8(clamping: $0) }
                pixels = stride(from: 0, to: values.count, by: 4).flatMap { index in
                    let rgb = JPEG.YCbCr(y: values[index], cb: values[index + 1], cr: values[index + 2]).rgb
                    return [rgb.r, rgb.g, rgb.b, values[index + 3]]
                }
            default:
                return nil
            }
        }
        guard let layout = ImagePixelLayout(width: image.width, height: image.height,
                                            bitsPerComponent: 8, bitsPerPixel: pixelBytes * 8,
                                            bytesPerRow: image.width * pixelBytes,
                                            colorComponents: components, bitmapInfo: bitmapInfo),
              let space = ColorSpaceDescriptor.device(model: model),
              pixels.count == layout.bytesPerRow * layout.height else { return nil }
        self.layout = layout
        self.space = space
        self.data = Data(pixels)
    }
}
