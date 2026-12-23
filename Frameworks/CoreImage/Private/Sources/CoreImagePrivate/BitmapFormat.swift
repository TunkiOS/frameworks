import Foundation

/// Conversions between 16-bit half floats and floats, without the `Float16` type that Intel Macs lack.
public enum HalfFloat {
    /// The float a half-float bit pattern stands for.
    public static func float(from bits: UInt16) -> Float {
        let sign = UInt32(bits >> 15) << 31
        let exponent = Int((bits >> 10) & 0x1F)
        let fraction = UInt32(bits & 0x3FF)
        if exponent == 0 {
            if fraction == 0 { return Float(bitPattern: sign) }
            // A subnormal: fraction / 2^10 * 2^-14.
            let value = Float(fraction) * Float(sign: .plus, exponent: -24, significand: 1)
            return sign == 0 ? value : -value
        }
        if exponent == 31 { return Float(bitPattern: sign | 0x7F80_0000 | (fraction << 13)) }
        return Float(bitPattern: sign | UInt32(exponent + 112) << 23 | fraction << 13)
    }

    /// The half-float bit pattern nearest a float; large values become infinity.
    public static func bits(from value: Float) -> UInt16 {
        if value.isNaN { return 0x7E00 }
        let sign: UInt16 = value.sign == .minus ? 0x8000 : 0
        let magnitude = abs(value)
        if magnitude >= 65520 { return sign | 0x7C00 }
        if magnitude < Float(sign: .plus, exponent: -24, significand: 1) / 2 { return sign }
        if magnitude < Float(sign: .plus, exponent: -14, significand: 1) {
            return sign | UInt16((magnitude * Float(sign: .plus, exponent: 24, significand: 1)).rounded(.toNearestOrEven))
        }
        let pattern = magnitude.bitPattern
        let exponent = Int(pattern >> 23) - 127 + 15
        let fraction = (pattern & 0x7F_FFFF)
        var half = UInt32(exponent) << 10 | fraction >> 13
        let rest = fraction & 0x1FFF
        if rest > 0x1000 || (rest == 0x1000 && half & 1 == 1) { half += 1 }
        return sign | UInt16(half)
    }
}

/// How the pixels of a Core Image format are laid out in memory: which components, in which order, of which kind.
public struct BitmapFormat: Sendable {
    /// The kind of number each component is.
    public enum Component: Sendable {
        /// An unsigned byte, 0...255.
        case byte
        /// An unsigned 16-bit integer, 0...65535.
        case short
        /// A half float.
        case half
        /// A 32-bit float.
        case float

        /// The bytes one component takes.
        public var size: Int {
            switch self {
            case .byte: return 1
            case .short, .half: return 2
            case .float: return 4
            }
        }
    }

    /// What one slot of a pixel holds.
    public enum Channel: Sendable {
        /// Red.
        case red
        /// Green.
        case green
        /// Blue.
        case blue
        /// Alpha.
        case alpha
        /// Luminance, shared by red, green and blue.
        case luma
        /// A slot that is skipped on reading and left at zero on writing.
        case unused
    }

    /// The format's `CIFormat` number.
    public let code: Int32
    /// The kind of number in each slot.
    public let component: Component
    /// The slots of a pixel in memory order.
    public let channels: [Channel]

    /// The bytes one pixel takes.
    public var pixelBytes: Int { channels.count * component.size }

    /// Whether the format stores alpha.
    public var hasAlpha: Bool { channels.contains(.alpha) }

    /// The format with a `CIFormat` number, or nil for a number this implementation does not read and write.
    public static func format(code: Int32) -> BitmapFormat? { table[code] }

    private static func make(_ code: Int32, _ component: Component, _ channels: [Channel]) -> (Int32, BitmapFormat) {
        (code, BitmapFormat(code: code, component: component, channels: channels))
    }

    private static let table: [Int32: BitmapFormat] = Dictionary(uniqueKeysWithValues: [
        make(265, .byte, [.alpha, .red, .green, .blue]), make(266, .byte, [.blue, .green, .red, .alpha]),
        make(264, .byte, [.red, .green, .blue, .alpha]), make(268, .byte, [.red, .green, .blue, .unused]),
        make(267, .byte, [.alpha, .blue, .green, .red]),
        make(2056, .half, [.red, .green, .blue, .alpha]), make(1800, .short, [.red, .green, .blue, .alpha]),
        make(2312, .float, [.red, .green, .blue, .alpha]), make(1804, .short, [.red, .green, .blue, .unused]),
        make(2060, .half, [.red, .green, .blue, .unused]), make(2316, .float, [.red, .green, .blue, .unused]),
        make(257, .byte, [.alpha]), make(1793, .short, [.alpha]), make(2049, .half, [.alpha]), make(2305, .float, [.alpha]),
        make(261, .byte, [.red]), make(1797, .short, [.red]), make(2053, .half, [.red]), make(2309, .float, [.red]),
        make(262, .byte, [.red, .green]), make(1798, .short, [.red, .green]), make(2054, .half, [.red, .green]),
        make(2310, .float, [.red, .green]),
        make(259, .byte, [.luma]), make(1795, .short, [.luma]), make(2051, .half, [.luma]), make(2307, .float, [.luma]),
        make(260, .byte, [.luma, .alpha]), make(1796, .short, [.luma, .alpha]), make(2052, .half, [.luma, .alpha]),
        make(2308, .float, [.luma, .alpha]),
    ])

    private func load(_ bytes: UnsafeRawPointer) -> Float {
        switch component {
        case .byte: return Float(bytes.loadUnaligned(as: UInt8.self)) / 255
        case .short: return Float(bytes.loadUnaligned(as: UInt16.self)) / 65535
        case .half: return HalfFloat.float(from: bytes.loadUnaligned(as: UInt16.self))
        case .float: return bytes.loadUnaligned(as: Float.self)
        }
    }

    private func store(_ value: Float, to bytes: UnsafeMutableRawPointer) {
        switch component {
        case .byte: bytes.storeBytes(of: UInt8(min(max(value, 0), 1) * 255 + 0.5), as: UInt8.self)
        case .short: bytes.storeBytes(of: UInt16(min(max(value, 0), 1) * 65535 + 0.5), as: UInt16.self)
        case .half: bytes.storeBytes(of: HalfFloat.bits(from: value), as: UInt16.self)
        case .float: bytes.storeBytes(of: value, as: Float.self)
        }
    }

    /// The pixel at an address as a premultiplied color; the memory is taken to hold premultiplied values.
    public func read(_ bytes: UnsafeRawPointer) -> PixelColor {
        var color = PixelColor(0, 0, 0, hasAlpha ? 0 : 1)
        for (slot, channel) in channels.enumerated() {
            let value = load(bytes + slot * component.size)
            switch channel {
            case .red: color.x = value
            case .green: color.y = value
            case .blue: color.z = value
            case .alpha: color.w = value
            case .luma: (color.x, color.y, color.z) = (value, value, value)
            case .unused: break
            }
        }
        return color
    }

    /// Writes a premultiplied color to an address.
    public func write(_ color: PixelColor, to bytes: UnsafeMutableRawPointer) {
        let luma = 0.2125 * color.x + 0.7154 * color.y + 0.0721 * color.z
        for (slot, channel) in channels.enumerated() {
            let at = bytes + slot * component.size
            switch channel {
            case .red: store(color.x, to: at)
            case .green: store(color.y, to: at)
            case .blue: store(color.z, to: at)
            case .alpha: store(color.w, to: at)
            case .luma: store(luma, to: at)
            case .unused: store(0, to: at)
            }
        }
    }

    /// Reads a block of pixels, `rowBytes` apart, into a buffer whose rows run from the top.
    public func read(_ bytes: UnsafeRawPointer, rowBytes: Int, width: Int, height: Int) -> PixelBuffer {
        var pixels = PixelBuffer(PixelRect(x: 0, y: 0, width: width, height: height))
        for row in 0..<height {
            for column in 0..<width {
                pixels.data[row * width + column] = read(bytes + row * rowBytes + column * pixelBytes)
            }
        }
        return pixels
    }

    /// Writes a buffer's pixels as rows `rowBytes` apart, the top row first.
    public func write(_ pixels: PixelBuffer, to bytes: UnsafeMutableRawPointer, rowBytes: Int) {
        let width = pixels.rect.width
        for row in 0..<pixels.rect.height {
            for column in 0..<width {
                write(pixels.data[row * width + column], to: bytes + row * rowBytes + column * pixelBytes)
            }
        }
    }
}
