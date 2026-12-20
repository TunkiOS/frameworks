#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif
import Silica

/// Describes the dimensions, component layout and row arrangement of a bitmap.
public struct ImagePixelLayout: Equatable, Sendable {
    /// Dimensions in pixels.
    public let width: Int
    public let height: Int
    /// Number of bits used by a component and a complete pixel.
    public let bitsPerComponent: Int
    public let bitsPerPixel: Int
    /// Number of bytes from one row to the next.
    public let bytesPerRow: Int
    /// Color component count, excluding alpha.
    public let colorComponents: Int
    /// The component, alpha, byte order and packed-pixel flags.
    public let bitmapInfo: UInt32
    /// Whether the layout represents an inverse-alpha image mask.
    public let isMask: Bool

    /// Alpha channel placement and representation.
    public var alphaInfo: UInt32 { bitmapInfo & 0x1f }
    /// The order of bytes in storage words.
    public var byteOrder: UInt32 { bitmapInfo & 0x7000 }
    /// Whether components use floating point.
    public var isFloatingPoint: Bool { bitmapInfo & 0x100 != 0 }
    /// The special packed pixel format, when present.
    public var pixelFormat: UInt32 { bitmapInfo & 0xf0000 }
    /// Whether there is a real alpha component.
    public var hasAlpha: Bool { [UInt32(1), 2, 3, 4, 7].contains(alphaInfo) }

    /// Bytes necessary to store a row, excluding padding.
    public var minimumRowBytes: Int { (width * bitsPerPixel + 7) / 8 }
    /// Required bytes up to the final pixel, without the last row's padding.
    public var minimumDataBytes: Int { (height - 1) * bytesPerRow + minimumRowBytes }

    /// Validates bitmap dimensions and the layout of integer or floating-point components.
    public init?(width: Int, height: Int, bitsPerComponent: Int, bitsPerPixel: Int,
                 bytesPerRow: Int, colorComponents: Int, bitmapInfo: UInt32, isMask: Bool = false) {
        guard width > 0, height > 0, bitsPerComponent > 0, bitsPerPixel > 0,
              width <= (Int.max - 7) / bitsPerPixel,
              bytesPerRow >= (width * bitsPerPixel + 7) / 8,
              bytesPerRow <= Int.max / 8 / height,
              colorComponents >= 0, colorComponents <= 32 else { return nil }
        let alpha = bitmapInfo & 0x1f
        let format = bitmapInfo & 0xf0000
        let order = bitmapInfo & 0x7000
        let floating = bitmapInfo & 0x100 != 0
        guard alpha <= 7, order <= 0x4000, format <= 0x40000,
              bitmapInfo & ~UInt32(0xf711f) == 0 else { return nil }
        if isMask {
            guard bitmapInfo == 0, colorComponents == 1, [1, 2, 4, 8].contains(bitsPerComponent),
                  bitsPerPixel == bitsPerComponent else { return nil }
        } else if format != 0 {
            guard colorComponents == 3, !floating else { return nil }
            switch format {
            case 0x10000: guard bitsPerPixel == 16, bitsPerComponent == 5, alpha != 0 else { return nil }
            case 0x20000: guard bitsPerPixel == 16, bitsPerComponent == 5, alpha == 0 else { return nil }
            default: guard bitsPerPixel == 32, bitsPerComponent == 10 else { return nil }
            }
        } else {
            let channels = alpha == 7 ? 1 : colorComponents + (alpha == 0 ? 0 : 1)
            guard channels > 0, [1, 2, 4, 8, 16, 32].contains(bitsPerComponent),
                  (!floating || bitsPerComponent == 16 || bitsPerComponent == 32),
                  channels * bitsPerComponent == bitsPerPixel else { return nil }
        }
        self.width = width
        self.height = height
        self.bitsPerComponent = bitsPerComponent
        self.bitsPerPixel = bitsPerPixel
        self.bytesPerRow = bytesPerRow
        self.colorComponents = colorComponents
        self.bitmapInfo = bitmapInfo
        self.isMask = isMask
    }

    /// A crop quantizes the input rectangle to pixel boundaries and intersects the bitmap.
    public func cropped(x: Double, y: Double, width: Double, height: Double) -> (layout: Self, x: Int, y: Int)? {
        guard x.isFinite, y.isFinite, width.isFinite, height.isFinite, width != 0, height != 0,
              (x + width).isFinite, (y + height).isFinite else { return nil }
        let left = max(0, min(Double(self.width), min(x, x + width).rounded(.down)))
        let top = max(0, min(Double(self.height), min(y, y + height).rounded(.down)))
        let right = max(0, min(Double(self.width), max(x, x + width).rounded(.up)))
        let bottom = max(0, min(Double(self.height), max(y, y + height).rounded(.up)))
        guard left < right, top < bottom, let x = Int(exactly: left), let y = Int(exactly: top),
              let width = Int(exactly: right - left), let height = Int(exactly: bottom - top),
              let layout = Self(width: width, height: height, bitsPerComponent: bitsPerComponent,
                                bitsPerPixel: bitsPerPixel, bytesPerRow: bytesPerRow,
                                colorComponents: colorComponents, bitmapInfo: bitmapInfo, isMask: isMask) else { return nil }
        return (layout, x, y)
    }

    /// Copies the byte span of a crop, preserving the original row stride.
    public func cropData(_ data: Data, layout: Self, x: Int, y: Int) -> Data? {
        guard data.count >= minimumDataBytes, x >= 0, y >= 0,
              layout.width <= width - x, layout.height <= height - y,
              layout.bitsPerPixel == bitsPerPixel, layout.bytesPerRow == bytesPerRow,
              layout.minimumDataBytes > 0 else { return nil }
        let start = y * bytesPerRow + x * bitsPerPixel / 8
        let bitOffset = x * bitsPerPixel % 8
        if bitOffset == 0 {
            guard layout.minimumDataBytes <= data.count - start else { return nil }
            let lower = data.startIndex + start
            return data.subdata(in: lower..<lower + layout.minimumDataBytes)
        }
        var result = Data(count: layout.minimumDataBytes)
        for row in 0..<layout.height {
            for bit in 0..<(layout.width * bitsPerPixel) {
                let input = bit + bitOffset
                let source = start + row * bytesPerRow + input / 8
                let flag = (data[data.startIndex + source] >> (7 - input % 8)) & 1
                result[row * bytesPerRow + bit / 8] |= flag << (7 - bit % 8)
            }
        }
        return result
    }

    private func integer(_ data: UnsafeRawBufferPointer, offset: Int, count: Int, littleEndian: Bool) -> UInt32 {
        var value: UInt32 = 0
        for index in 0..<count {
            let position = littleEndian ? count - 1 - index : index
            value = (value << 8) | UInt32(data[offset + position])
        }
        return value
    }

    private func channel(_ data: UnsafeRawBufferPointer, pixelBit: Int, index: Int) -> Double {
        let bits = bitsPerComponent
        if bits < 8 {
            let bit = pixelBit + index * bits
            let mask = (1 << bits) - 1
            return Double(Int(data[bit / 8] >> (8 - bits - bit % 8)) & mask) / Double(mask)
        }
        let bytes = bits / 8
        let word = byteOrder == 0x1000 || byteOrder == 0x3000 ? 2 : byteOrder == 0x2000 || byteOrder == 0x4000 ? 4 : bytes
        let littleEndian = byteOrder == 0x1000 || byteOrder == 0x2000
        let address = index * bytes
        let offset = littleEndian && word > bytes && bitsPerPixel % (word * 8) == 0
            ? address / word * word + word - bytes - address % word : address
        let value = integer(data, offset: pixelBit / 8 + offset, count: bytes, littleEndian: littleEndian)
        if isFloatingPoint {
            if bits == 16 {
                let sign: FloatingPointSign = value & 0x8000 == 0 ? .plus : .minus
                let exponent = Int((value >> 10) & 31)
                let fraction = Double(value & 1023) / 1024
                if exponent == 31 {
                    return fraction == 0 ? Double(sign: sign, exponent: 0, significand: .infinity) : .nan
                }
                return Double(sign: sign, exponent: exponent == 0 ? -14 : exponent - 15,
                              significand: exponent == 0 ? fraction : 1 + fraction)
            }
            return Double(Float(bitPattern: value))
        }
        return Double(value) / Double((UInt64(1) << bits) - 1)
    }

    /// Decodes a pixel to straight color components and alpha in the source space.
    public func components(_ data: UnsafeRawBufferPointer, x: Int, y: Int, decode: [Double]? = nil,
                           indexed: Bool = false) -> (color: [Double], alpha: Double)? {
        guard x >= 0, x < width, y >= 0, y < height, data.count >= minimumDataBytes else { return nil }
        let pixelBit = (y * bytesPerRow) * 8 + x * bitsPerPixel
        let firstAlpha = [UInt32(2), 4, 6].contains(alphaInfo)
        var color: [Double]
        var alpha = 1.0
        if pixelFormat == 0 {
            if alphaInfo == 7 {
                return ([], channel(data, pixelBit: pixelBit, index: 0))
            }
            color = (0..<colorComponents).map { channel(data, pixelBit: pixelBit, index: $0 + (firstAlpha ? 1 : 0)) }
            if hasAlpha { alpha = channel(data, pixelBit: pixelBit, index: firstAlpha ? 0 : colorComponents) }
        } else {
            let raw = integer(data, offset: pixelBit / 8, count: bitsPerPixel / 8,
                              littleEndian: byteOrder == 0x1000 || byteOrder == 0x2000)
            if pixelFormat == 0x10000 {
                color = [Double((raw >> 10) & 31), Double((raw >> 5) & 31), Double(raw & 31)].map { $0 / 31 }
            } else if pixelFormat == 0x20000 {
                color = [Double((raw >> 11) & 31) / 31, Double((raw >> 5) & 63) / 63, Double(raw & 31) / 31]
            } else if pixelFormat == 0x30000 {
                color = [Double((raw >> 20) & 1023), Double((raw >> 10) & 1023), Double(raw & 1023)].map { $0 / 1023 }
            } else {
                return nil
            }
        }
        if alphaInfo == 1 || alphaInfo == 2, alpha > 0 {
            color = color.map { $0 / alpha }
        }
        if let decode, decode.count == color.count * 2 {
            color = color.enumerated().map { index, value in
                decode[index * 2] + value * (decode[index * 2 + 1] - decode[index * 2])
            }
        } else if indexed {
            let scale = Double((UInt64(1) << bitsPerComponent) - 1)
            color = color.map { ($0 * scale).rounded() }
        }
        return (color, alpha)
    }

    private func renderPremultipliedRGB(_ data: Data) -> Silica.Image? {
        guard bitsPerComponent == 8, bitsPerPixel == 32, colorComponents == 3,
              [UInt32(1), 2, 5, 6].contains(alphaInfo),
              [UInt32(0), 0x2000, 0x4000].contains(byteOrder), pixelFormat == 0 else { return nil }
        let first = alphaInfo == 2 || alphaInfo == 6
        let opaque = alphaInfo == 5 || alphaInfo == 6
        let reverse = byteOrder == 0x2000
        let offsets = first ? (reverse ? (2, 1, 0, 3) : (1, 2, 3, 0))
                            : (reverse ? (3, 2, 1, 0) : (0, 1, 2, 3))
        var rgba = Data(count: width * height * 4)
        data.withUnsafeBytes { (source: UnsafeRawBufferPointer) in
            rgba.withUnsafeMutableBytes { (target: UnsafeMutableRawBufferPointer) in
                for y in 0..<height {
                    let row = y * bytesPerRow
                    let output = y * width * 4
                    if !first && !reverse && !opaque {
                        target.baseAddress!.advanced(by: output).copyMemory(from: source.baseAddress!.advanced(by: row),
                                                                            byteCount: width * 4)
                        continue
                    }
                    for x in 0..<width {
                        let input = row + x * 4
                        let destination = output + x * 4
                        target[destination] = source[input + offsets.0]
                        target[destination + 1] = source[input + offsets.1]
                        target[destination + 2] = source[input + offsets.2]
                        target[destination + 3] = opaque ? 255 : source[input + offsets.3]
                    }
                }
            }
        }
        return Silica.Image(width: width, height: height, data: rgba)
    }

    /// Renders raw provider data as Silica's premultiplied RGBA bitmap.
    public func renderedImage(_ data: Data, space: ColorSpaceDescriptor?, decode: [Double]? = nil,
                              indexedTable: [UInt8] = [], base: ColorSpaceDescriptor? = nil,
                              maskingColors: [Double]? = nil) -> Silica.Image? {
        guard data.count >= minimumDataBytes, width <= Int.max / 4 / height else { return nil }
        if decode == nil, maskingColors == nil, !isMask, space?.model == 1,
           let image = renderPremultipliedRGB(data) { return image }
        var rgba = Data(count: width * height * 4)
        func byte(_ component: Double) -> UInt8 {
            guard component.isFinite else { return 0 }
            return UInt8((max(0, min(1, component)) * 255).rounded())
        }
        let success = data.withUnsafeBytes { source in
            rgba.withUnsafeMutableBytes { (output: UnsafeMutableRawBufferPointer) in
                for row in 0..<height {
                    for column in 0..<width {
                        guard let pixel = components(source, x: column, y: row, decode: decode, indexed: space?.model == 5) else { return false }
                        let value: (Double, Double, Double, Double)
                        if isMask {
                            value = (0, 0, 0, 1 - pixel.color[0])
                        } else if alphaInfo == 7 {
                            value = (0, 0, 0, pixel.alpha)
                        } else {
                            guard let space, let color = ColorValue(space: space, components: pixel.color + [pixel.alpha]),
                                  let converted = color.rgba(indexedTable: indexedTable, base: base) else { return false }
                            value = converted
                        }
                        var alpha = value.3
                        if let maskingColors, maskingColors.count == pixel.color.count * 2 {
                            let maximum = Double((UInt64(1) << bitsPerComponent) - 1)
                            if pixel.color.enumerated().allSatisfy({ index, component in
                                let sample = component * maximum
                                return sample >= maskingColors[index * 2] && sample <= maskingColors[index * 2 + 1]
                            }) { alpha = 0 }
                        }
                        let destination = (row * width + column) * 4
                        output[destination] = byte(value.0 * alpha)
                        output[destination + 1] = byte(value.1 * alpha)
                        output[destination + 2] = byte(value.2 * alpha)
                        output[destination + 3] = byte(alpha)
                    }
                }
                return true
            }
        }
        return success ? Silica.Image(width: width, height: height, data: rgba) : nil
    }
}


/// Applies a grayscale or inverse-alpha bitmap mask to premultiplied image pixels.
public func applyImageMask(_ image: Silica.Image, coverage: Silica.Image, inverseMask: Bool) -> Silica.Image? {
    guard image.width > 0, image.height > 0, coverage.width > 0, coverage.height > 0,
          image.width <= Int.max / 4 / image.height else { return nil }
    var masked = Data(count: image.width * image.height * 4)
    image.data.withUnsafeBytes { (pixels: UnsafeRawBufferPointer) in
        coverage.data.withUnsafeBytes { (source: UnsafeRawBufferPointer) in
            masked.withUnsafeMutableBytes { (output: UnsafeMutableRawBufferPointer) in
                for y in 0..<image.height {
                    for x in 0..<image.width {
                        let sx = min(coverage.width - 1, Int(Double(x) * Double(coverage.width) / Double(image.width)))
                        let sy = min(coverage.height - 1, Int(Double(y) * Double(coverage.height) / Double(image.height)))
                        let input = sy * coverage.bytesPerRow + sx * 4
                        let opacity = Int(inverseMask ? source[input + 3] : source[input])
                        let original = y * image.bytesPerRow + x * 4
                        let destination = (y * image.width + x) * 4
                        for component in 0..<4 {
                            output[destination + component] = UInt8((Int(pixels[original + component]) * opacity + 127) / 255)
                        }
                    }
                }
            }
        }
    }
    return Silica.Image(width: image.width, height: image.height, data: masked)
}
