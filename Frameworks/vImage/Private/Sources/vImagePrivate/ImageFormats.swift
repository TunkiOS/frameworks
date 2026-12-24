/// Pixel formats described by their bits, converters between them, and the pixel formats of video buffers.
///
/// A converter takes each pixel to red, green, blue and alpha as floats, and writes it again. Color spaces are told
/// apart by their model only, gray or RGB: between two RGB spaces, or from a Y'CbCr format's RGB space to another,
/// colors go across as they are. RGB becomes gray by the luma weights of Rec. 709.

/// The names buffers and channels go by, and the errors of video formats.
public enum BufferType {
    /// The end of a list.
    public static let end: UInt32 = 0
    /// Alpha.
    public static let alpha: UInt32 = 17
    /// Luma and both chromas together.
    public static let yCbCr: UInt32 = 19
    /// Luma.
    public static let luminance: UInt32 = 20
    /// Both chromas together.
    public static let chroma: UInt32 = 21
    /// Blue chroma.
    public static let cb: UInt32 = 22
    /// Red chroma.
    public static let cr: UInt32 = 23
    /// A chunky format of red, green, blue or gray.
    public static let graphicsFormat: UInt32 = 24
    /// All the channels together.
    public static let chunky: UInt32 = 25
}

extension Failure {
    /// A Y'CbCr format has no matrix.
    public static let formatConversionMatrix = -21600
    /// A format of two planes does not say where its chroma lies.
    public static let formatChromaSiting = -21601
    /// A format has no color space.
    public static let formatColorSpace = -21602
}

/// How one pixel whose channels are side by side is laid out.
public struct PixelLayout {
    /// What a channel is stored as.
    public enum Component { case byte, word, half, float }
    /// Whether there is alpha, and whether it means anything.
    public enum Alpha { case none, real, skip }

    /// The type of each channel.
    public var component = Component.byte
    var componentBytes = 1
    /// Bytes in a pixel.
    public var pixelBytes = 1
    /// 1 for gray, 3 for RGB.
    public var colors = 3
    /// The kind of alpha.
    public var alpha = Alpha.none
    var alphaFirst = false
    /// Whether colors were multiplied by alpha.
    public var premultiplied = false
    /// Bytes kept in 16-bit or 32-bit words of the other byte order.
    var reverse2 = false, reverse4 = false
    /// The byte order of components wider than a byte.
    var littleComponents = false
    /// Colors kept blue first, as one video format has them.
    var bgr = false

    /// The layout a format of so many bits, colors and such bitmap information has, or why it has none.
    public static func describe(bitsPerComponent: UInt32, bitsPerPixel: UInt32, colors: Int, bitmapInfo: UInt32) -> (PixelLayout, Int) {
        var l = PixelLayout()
        let alpha = bitmapInfo & 0x1f, order = bitmapInfo & 0x7000, isFloat = bitmapInfo & 0x100 != 0
        l.colors = colors
        if colors != 1 && colors != 3 { return (l, Failure.unsupportedConversion) }
        if alpha > 6 { return (l, Failure.unsupportedConversion) }
        switch bitsPerComponent {
        case 8:
            if isFloat { return (l, Failure.invalidImageFormat) }
            (l.component, l.componentBytes) = (.byte, 1)
        case 16:
            (l.component, l.componentBytes) = (isFloat ? .half : .word, 2)
        case 32:
            if !isFloat { return (l, Failure.unsupportedConversion) }
            (l.component, l.componentBytes) = (.float, 4)
        default:
            return (l, Failure.unsupportedConversion)
        }
        l.alpha = alpha == 0 ? .none : alpha >= 5 ? .skip : .real
        l.alphaFirst = alpha == 2 || alpha == 4 || alpha == 6
        l.premultiplied = alpha == 1 || alpha == 2
        let channels = l.colors + (l.alpha != .none ? 1 : 0)
        if bitsPerPixel % 8 != 0 || Int(bitsPerPixel) < channels * Int(bitsPerComponent) || bitsPerPixel > 128 {
            return (l, Failure.invalidImageFormat)
        }
        l.pixelBytes = Int(bitsPerPixel) / 8
        if l.component == .byte {
            if order == 0x2000 {
                if l.pixelBytes % 4 != 0 { return (l, Failure.invalidImageFormat) }
                l.reverse4 = true
            }
            if order == 0x1000 {
                if l.pixelBytes % 2 != 0 { return (l, Failure.invalidImageFormat) }
                l.reverse2 = true
            }
        } else {
            l.littleComponents = order == 0x1000 || order == 0x2000
        }
        return (l, Failure.none)
    }

    var channels: Int { colors + (alpha != .none ? 1 : 0) }

    /// Puts a pixel's bytes in the order its channels are in.
    @inline(__always) func reorder(_ bytes: UnsafeMutablePointer<UInt8>) {
        if reverse4 {
            var i = 0
            while i + 3 < pixelBytes {
                (bytes[i], bytes[i + 3]) = (bytes[i + 3], bytes[i])
                (bytes[i + 1], bytes[i + 2]) = (bytes[i + 2], bytes[i + 1])
                i += 4
            }
        }
        if reverse2 {
            var i = 0
            while i + 1 < pixelBytes {
                (bytes[i], bytes[i + 1]) = (bytes[i + 1], bytes[i])
                i += 2
            }
        }
    }

    /// A pixel as red, green, blue and alpha, whole numbers taken to 0...1. Alpha is 1 when there is none.
    func decode(_ pixel: UnsafeRawPointer) -> SIMD4<Float> {
        var storage: (UInt64, UInt64) = (0, 0)
        return withUnsafeMutableBytes(of: &storage) { raw in
            let bytes = raw.baseAddress.unsafelyUnwrapped.assumingMemoryBound(to: UInt8.self)
            raw.baseAddress.unsafelyUnwrapped.copyMemory(from: pixel, byteCount: pixelBytes)
            reorder(bytes)
            var values = SIMD4<Float>(repeating: 0)
            for c in 0..<channels {
                let q = bytes + c * componentBytes
                switch component {
                case .byte:
                    values[c] = Float(q[0]) / 255
                case .word:
                    values[c] = Float(word(q)) / 65535
                case .half:
                    values[c] = halfToFloat(word(q))
                case .float:
                    let v = littleComponents ? UInt32(q[0]) | UInt32(q[1]) << 8 | UInt32(q[2]) << 16 | UInt32(q[3]) << 24
                        : UInt32(q[0]) << 24 | UInt32(q[1]) << 16 | UInt32(q[2]) << 8 | UInt32(q[3])
                    values[c] = Float(bitPattern: v)
                }
            }
            let first = alpha != .none && alphaFirst ? 1 : 0
            var out = SIMD4<Float>(repeating: 1)
            for c in 0..<3 { out[c] = values[first + (colors == 3 ? (bgr ? 2 - c : c) : 0)] }
            if alpha != .none { out[3] = values[alphaFirst ? 0 : colors] }
            return out
        }
    }

    @inline(__always) private func word(_ q: UnsafeMutablePointer<UInt8>) -> UInt16 {
        littleComponents ? UInt16(q[0]) | UInt16(q[1]) << 8 : UInt16(q[0]) << 8 | UInt16(q[1])
    }

    /// Writes colors, gray from RGB by luma, and alpha.
    func encode(_ rgba: SIMD4<Float>, to pixel: UnsafeMutableRawPointer) {
        var values = SIMD4<Float>(repeating: 0), count = 0
        let opacity: Float = alpha != .none ? rgba[3] : 1
        if alpha != .none && alphaFirst {
            values[count] = opacity
            count += 1
        }
        if colors == 3 {
            for c in 0..<3 {
                values[count] = rgba[bgr ? 2 - c : c]
                count += 1
            }
        } else {
            values[count] = 0.2126 * rgba[0] + 0.7152 * rgba[1] + 0.0722 * rgba[2]
            count += 1
        }
        if alpha != .none && !alphaFirst {
            values[count] = opacity
            count += 1
        }
        var storage: (UInt64, UInt64) = (0, 0)
        withUnsafeMutableBytes(of: &storage) { raw in
            let bytes = raw.baseAddress.unsafelyUnwrapped.assumingMemoryBound(to: UInt8.self)
            for c in 0..<count {
                let q = bytes + c * componentBytes
                let v: UInt32
                switch component {
                case .byte:
                    q[0] = UInt8(unit(values[c], 255))
                    continue
                case .word: v = unit(values[c], 65535)
                case .half: v = UInt32(floatToHalf(values[c]))
                case .float: v = values[c].bitPattern
                }
                for i in 0..<componentBytes {
                    q[i] = UInt8(truncatingIfNeeded: littleComponents ? v >> (8 * UInt32(i)) : v >> (8 * UInt32(componentBytes - 1 - i)))
                }
            }
            reorder(bytes)
            pixel.copyMemory(from: bytes, byteCount: pixelBytes)
        }
    }
}

/// A value from 0 to 1 as a whole number up to `full`, rounded to even. A NaN is 0.
@inline(__always) func unit(_ value: Float, _ full: Float) -> UInt32 {
    if !(value > 0) { return 0 }
    if value >= 1 { return UInt32(full) }
    return UInt32((value * full).rounded(.toNearestOrEven))
}

/// A code up to 255, rounded to even. A NaN is 0.
@inline(__always) func code8(_ value: Float) -> UInt8 {
    if !(value > 0) { return 0 }
    if value >= 255 { return 255 }
    return UInt8(value.rounded(.toNearestOrEven))
}

/// What is known of a video pixel format.
public struct VideoFormat: Sendable {
    /// How the pixels lie in memory.
    public enum Kind: Sendable { case chunky, biplanar420, packed422 }

    /// The four-character code.
    public let code: UInt32
    /// The layout.
    public let kind: Kind
    /// For chunky formats: bits in a component, bits in a pixel, and the bitmap information.
    let bits: (component: UInt32, pixel: UInt32, info: UInt32)
    let bgr: Bool
    let fullRange: Bool
    /// For 4:2:2: whether luma comes before chroma in each pair.
    let lumaFirst: Bool
    /// The channels, by name.
    public let names: [UInt32]

    /// Whether it holds luma and chroma.
    public var isYCbCr: Bool { kind != .chunky }
    /// Whether one of the channels is alpha.
    public var hasAlpha: Bool { names.contains(BufferType.alpha) }
    /// The colors a color space for this format must have.
    public var colors: Int { names.count >= 3 ? 3 : 1 }

    static func code(_ text: StaticString) -> UInt32 {
        text.withUTF8Buffer { $0.reduce(UInt32(0)) { $0 << 8 | UInt32($1) } }
    }

    static func chunky(_ code: UInt32, _ component: UInt32, _ pixel: UInt32, _ info: UInt32, _ names: [UInt32], bgr: Bool = false) -> VideoFormat {
        VideoFormat(code: code, kind: .chunky, bits: (component, pixel, info), bgr: bgr, fullRange: false, lumaFirst: false, names: names)
    }

    static func yCbCr(_ text: StaticString, _ kind: Kind, full: Bool = false, lumaFirst: Bool = false, _ names: [UInt32]) -> VideoFormat {
        VideoFormat(code: code(text), kind: kind, bits: (0, 0, 0), bgr: false, fullRange: full, lumaFirst: lumaFirst, names: names)
    }

    static let floats = code("RGfA"), halves = code("RGhA")

    static let all: [VideoFormat] = [
        .chunky(code("BGRA"), 8, 32, 4 | 0x2000, [3, 2, 1, 17]),
        .chunky(32, 8, 32, 4, [17, 1, 2, 3]),
        .chunky(code("RGBA"), 8, 32, 3, [1, 2, 3, 17]),
        .chunky(code("ABGR"), 8, 32, 3 | 0x2000, [17, 3, 2, 1]),
        .chunky(24, 8, 24, 0, [1, 2, 3]),
        .chunky(code("24BG"), 8, 24, 0, [3, 2, 1], bgr: true),
        .chunky(code("L008"), 8, 8, 0, [1]),
        .chunky(floats, 32, 128, 3 | 0x100 | 0x2000, [1, 2, 3, 17]),
        .chunky(halves, 16, 64, 3 | 0x100 | 0x1000, [1, 2, 3, 17]),
        .yCbCr("420v", .biplanar420, [20, 22, 23]),
        .yCbCr("420f", .biplanar420, full: true, [20, 22, 23]),
        .yCbCr("2vuy", .packed422, [22, 20, 23]),
        .yCbCr("yuvs", .packed422, lumaFirst: true, [20, 22, 23]),
        .yCbCr("yuvf", .packed422, full: true, lumaFirst: true, [20, 22, 23]),
    ]

    /// The format with a code, if it is one of those known.
    public static func named(_ code: UInt32) -> VideoFormat? { all.first { $0.code == code } }

    /// The least, zero, full and greatest values of each channel.
    var ranges: [(Double, Double, Double, Double)] {
        names.map { name in
            if code == VideoFormat.floats || code == VideoFormat.halves { return (-.infinity, 0, 1, .infinity) }
            if name == BufferType.luminance { return fullRange ? (0, 0, 255, 255) : (0, 16, 235, 255) }
            if name == BufferType.cb || name == BufferType.cr { return fullRange ? (0, 128, 255, 255) : (0, 128, 240, 255) }
            return (0, 0, 255, 255)
        }
    }
}

/// What a video image format holds besides the objects of other frameworks: its pixel format, its matrix, whether
/// alpha is known to be one, and each channel's range.
public final class VideoImageFormat {
    /// The pixel format.
    public let format: VideoFormat
    /// The eight weights that take RGB to Y'CbCr, when there are some.
    var matrix: [Float]?
    /// 2 for a format with no alpha, which stays.
    public private(set) var alphaHint: Int32
    /// The channels' names, for as long as the format lives.
    public let names: UnsafeMutablePointer<UInt32>
    /// Four doubles for each channel: least, zero, full, greatest.
    public let ranges: UnsafeMutablePointer<Double>

    /// A format of a pixel format, with the matrix a Y'CbCr one uses. A chunky format has none.
    public init(_ format: VideoFormat, matrix: UnsafeRawPointer?, alphaIsOne: Int32) {
        self.format = format
        if format.isYCbCr, let matrix { self.matrix = (0..<8).map { matrix.load(fromByteOffset: $0 * 4, as: Float.self) } }
        alphaHint = format.hasAlpha ? alphaIsOne : 2
        names = .allocate(capacity: 5)
        names.initialize(repeating: 0, count: 5)
        names.update(from: format.names, count: format.names.count)
        ranges = .allocate(capacity: 16)
        ranges.initialize(repeating: 0, count: 16)
        for (i, range) in format.ranges.enumerated() {
            (ranges[i * 4], ranges[i * 4 + 1], ranges[i * 4 + 2], ranges[i * 4 + 3]) = range
        }
    }

    deinit {
        names.deallocate()
        ranges.deallocate()
    }

    /// Says whether alpha is one everywhere; a format with no alpha keeps what it has.
    public func setAlphaHint(_ alphaIsOne: Int32) {
        if alphaHint != 2 { alphaHint = alphaIsOne }
    }

    /// Where a channel's range is, if the format has the channel.
    public func range(of name: UInt32) -> UnsafePointer<Double>? {
        format.names.firstIndex(of: name).map { UnsafePointer(ranges + $0 * 4) }
    }

    /// This format as one side of a conversion. `colors` is how many its color space has, or nil when it has no
    /// color space.
    public func side(colors: Int?, hasChromaSiting: Bool) -> (ConversionSide, Int) {
        var side = ConversionSide()
        side.video = format
        guard let colors else { return (side, Failure.formatColorSpace) }
        if format.kind == .chunky {
            // The one with blue first has no layout of the usual kind.
            side.order = [format.bgr ? BufferType.chunky : BufferType.graphicsFormat, BufferType.end, 0]
            let (layout, failure) = PixelLayout.describe(bitsPerComponent: format.bits.component, bitsPerPixel: format.bits.pixel,
                                                         colors: colors, bitmapInfo: format.bits.info)
            side.layout = layout
            side.layout.bgr = format.bgr
            return (side, failure)
        }
        if format.kind == .biplanar420 && !hasChromaSiting { return (side, Failure.formatChromaSiting) }
        guard let m = matrix else { return (side, Failure.formatConversionMatrix) }
        side.fromRGB = [m[0], m[1], m[2], m[3], m[4], m[5], m[5], m[6], m[7]]
        side.toRGB = inverse(side.fromRGB)
        let luma = range(of: BufferType.luminance).unsafelyUnwrapped, chroma = range(of: BufferType.cb).unsafelyUnwrapped
        side.yZero = Float(luma[1])
        side.yRange = Float(luma[2] - luma[1])
        side.cZero = Float(chroma[1])
        side.cRange = Float(chroma[2] - chroma[1]) * 2
        if format.kind == .biplanar420 {
            side.order = [BufferType.luminance, BufferType.chroma, BufferType.end]
            side.buffers = 2
        } else {
            side.order = [BufferType.yCbCr, BufferType.end, 0]
        }
        return (side, Failure.none)
    }
}

func inverse(_ m: [Float]) -> [Float] {
    let a = m[0], b = m[1], c = m[2], d = m[3], e = m[4], f = m[5], g = m[6], h = m[7], i = m[8]
    let det = a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g)
    return [(e * i - f * h) / det, (c * h - b * i) / det, (b * f - c * e) / det,
            (f * g - d * i) / det, (a * i - c * g) / det, (c * d - a * f) / det,
            (d * h - e * g) / det, (b * g - a * h) / det, (a * e - b * d) / det]
}

/// One side of a conversion: a layout of channels side by side, or a Y'CbCr video format.
public struct ConversionSide {
    var layout = PixelLayout()
    var video: VideoFormat?
    /// For Y'CbCr: between RGB and Y', Cb and Cr.
    var toRGB: [Float] = [], fromRGB: [Float] = []
    var yZero: Float = 0, yRange: Float = 1, cZero: Float = 0, cRange: Float = 1
    /// The buffers in order, by name, ending with the end mark.
    public var order: [UInt32] = [BufferType.graphicsFormat, BufferType.end, 0]
    /// How many buffers.
    public var buffers = 1

    public init() {}

    /// Whether it is a video format.
    public var isVideo: Bool { video != nil }
    /// Whether all the channels are in one buffer of whole pixels.
    public var isChunky: Bool { video.map { $0.kind == .chunky } ?? true }
    /// Whether luma and chroma are in buffers of their own.
    public var isBiplanar: Bool { video?.kind == .biplanar420 }
    var pixelBytes: Int { isChunky ? layout.pixelBytes : video?.kind == .packed422 ? 2 : 1 }

    /// A side of channels side by side, from the bits of its format, or why there is none.
    public static func chunky(bitsPerComponent: UInt32, bitsPerPixel: UInt32, colors: Int, bitmapInfo: UInt32) -> (ConversionSide, Int) {
        var side = ConversionSide()
        let (layout, failure) = PixelLayout.describe(bitsPerComponent: bitsPerComponent, bitsPerPixel: bitsPerPixel, colors: colors,
                                                     bitmapInfo: bitmapInfo)
        side.layout = layout
        return (side, failure)
    }

    @inline(__always) func rgb(y: Float, cb: Float, cr: Float) -> SIMD4<Float> {
        let v0 = (y - yZero) / yRange, v1 = (cb - cZero) / cRange, v2 = (cr - cZero) / cRange
        return SIMD4(toRGB[0] * v0 + toRGB[1] * v1 + toRGB[2] * v2, toRGB[3] * v0 + toRGB[4] * v1 + toRGB[5] * v2,
                     toRGB[6] * v0 + toRGB[7] * v1 + toRGB[8] * v2, 1)
    }

    /// The codes of Y', Cb and Cr for a color.
    @inline(__always) func yCbCr(_ c: SIMD4<Float>) -> SIMD3<Float> {
        SIMD3(yZero + (fromRGB[0] * c[0] + fromRGB[1] * c[1] + fromRGB[2] * c[2]) * yRange,
              cZero + (fromRGB[3] * c[0] + fromRGB[4] * c[1] + fromRGB[5] * c[2]) * cRange,
              cZero + (fromRGB[6] * c[0] + fromRGB[7] * c[1] + fromRGB[8] * c[2]) * cRange)
    }
}

/// A conversion from one side to another.
public final class PixelConverter {
    /// What is read.
    public let source: ConversionSide
    /// What is written.
    public let destination: ConversionSide
    let background: SIMD3<Float>
    let background8: SIMD3<UInt32>
    /// Each side's buffer order, for as long as the converter lives.
    public let sourceOrder: UnsafeMutablePointer<UInt32>
    /// The destination's buffers by name, kept for as long as the converter.
    public let destinationOrder: UnsafeMutablePointer<UInt32>

    /// A converter that puts pixels losing their alpha onto a background color, black when there is none.
    public init(from source: ConversionSide, to destination: ConversionSide, background: (Double, Double, Double)?) {
        self.source = source
        self.destination = destination
        var color = SIMD3<Float>(repeating: 0)
        if let background {
            color = SIMD3(Float(background.0), Float(background.1), Float(background.2))
            // A gray destination's background is one value.
            if !destination.isVideo && destination.layout.colors == 1 { color = SIMD3(repeating: color[0]) }
        }
        self.background = color
        var bytes = SIMD3<UInt32>(repeating: 0)
        for i in 0..<3 {
            let v = color[i] * 255
            bytes[i] = v <= 0 ? 0 : v >= 255 ? 255 : UInt32(v.rounded(.toNearestOrEven))
        }
        background8 = bytes
        sourceOrder = .allocate(capacity: 3)
        sourceOrder.initialize(from: source.order, count: 3)
        destinationOrder = .allocate(capacity: 3)
        destinationOrder.initialize(from: destination.order, count: 3)
    }

    deinit {
        sourceOrder.deallocate()
        destinationOrder.deallocate()
    }

    /// Whether the conversion can't be done in place, which goes by the sizes of pixels alone: each destination
    /// pixel must be no larger than its source pixel.
    public var mustOperateOutOfPlace: Bool {
        destination.pixelBytes > source.pixelBytes || source.buffers != destination.buffers
    }

    /// A source pixel as RGB and alpha not multiplied in, put onto the background when the destination has no alpha.
    func read(_ planes: (Plane, Plane), _ x: Int, _ y: Int) -> SIMD4<Float> {
        let s = source
        if s.isChunky {
            var rgba = s.layout.decode(planes.0.row(y) + x * s.layout.pixelBytes)
            let chunkyDestination = destination.isChunky
            let destinationAlpha = chunkyDestination && destination.layout.alpha == .real
            // A channel that is skipped goes over into one that is skipped; otherwise it is opaque.
            if s.layout.alpha != .real && !(s.layout.alpha == .skip && chunkyDestination && destination.layout.alpha == .skip) {
                rgba[3] = 1
            }
            if s.layout.alpha == .real && s.layout.component == .byte && chunkyDestination && destination.layout.component == .byte {
                // Bytes to bytes are done in whole numbers.
                var a = UInt32((rgba[3] * 255).rounded(.toNearestOrEven))
                var v = SIMD3<UInt32>(repeating: 0)
                for i in 0..<3 { v[i] = UInt32((rgba[i] * 255).rounded(.toNearestOrEven)) }
                if !destinationAlpha {
                    for i in 0..<3 {
                        let back = background8[i]
                        if s.layout.premultiplied {
                            v[i] = min(min(v[i], a) + ((255 - a) * back + 127) / 255, 255)
                        } else {
                            v[i] = (v[i] * a + (255 - a) * back + 127) / 255
                        }
                    }
                    a = 255
                } else if s.layout.premultiplied && !destination.layout.premultiplied {
                    for i in 0..<3 { v[i] = a != 0 ? (min(v[i], a) * 255 + a / 2) / a : 0 }
                } else if !s.layout.premultiplied && destination.layout.premultiplied {
                    for i in 0..<3 { v[i] = (v[i] * a + 127) / 255 }
                }
                return SIMD4(Float(v[0]) / 255, Float(v[1]) / 255, Float(v[2]) / 255, Float(a) / 255)
            }
            if s.layout.alpha == .real {
                let a = rgba[3]
                if !destinationAlpha {
                    for i in 0..<3 {
                        let color = s.layout.premultiplied ? min(rgba[i], a) : rgba[i] * a
                        rgba[i] = color + (1 - a) * background[i]
                    }
                    rgba[3] = 1
                } else if s.layout.premultiplied && !destination.layout.premultiplied {
                    for i in 0..<3 { rgba[i] = a > 0 ? min(rgba[i], a) / a : 0 }
                } else if !s.layout.premultiplied && destination.layout.premultiplied {
                    for i in 0..<3 { rgba[i] *= a }
                }
            }
            return rgba
        }
        if s.isBiplanar {
            let chroma = planes.1.row(y / 2, as: UInt8.self) + (x / 2) * 2
            return s.rgb(y: Float(planes.0.row(y, as: UInt8.self)[x]), cb: Float(chroma[0]), cr: Float(chroma[1]))
        }
        let pair = planes.0.row(y, as: UInt8.self) + (x & ~1) * 2
        if s.video?.lumaFirst == true { return s.rgb(y: Float(pair[x & 1 != 0 ? 2 : 0]), cb: Float(pair[1]), cr: Float(pair[3])) }
        return s.rgb(y: Float(pair[x & 1 != 0 ? 3 : 1]), cb: Float(pair[0]), cr: Float(pair[2]))
    }

    /// Converts the source's buffers into the destination's, over the first destination buffer's size.
    public func convert(_ sources: (Int) -> Plane, into destinations: (Int) -> Plane) -> Int {
        var from = (sources(0), Plane.empty)
        if source.buffers > 1 { from.1 = sources(1) }
        if from.0.data == nil || (source.buffers > 1 && from.1.data == nil) { return Failure.nullPointerArgument }
        let to = destinations(0)
        if to.data == nil { return Failure.nullPointerArgument }
        let width = to.width, height = to.height
        if !destination.isChunky {
            if from.0.width < width || from.0.height < height { return Failure.roiLargerThanInputBuffer }
            return destination.isBiplanar ? biplanar(from, to, destinations(1)) : packed(from, to)
        }
        if from.0.width < width || from.0.height < height { return Failure.roiLargerThanInputBuffer }
        let out = destination.layout
        for y in 0..<height {
            for x in 0..<width { out.encode(read(from, x, y), to: to.row(y) + x * out.pixelBytes) }
        }
        return Failure.none
    }

    /// Into a plane of luma and a plane of chroma a quarter the size, each chroma pair the mean of its pixels'.
    private func biplanar(_ from: (Plane, Plane), _ luma: Plane, _ chroma: Plane) -> Int {
        if chroma.data == nil { return Failure.nullPointerArgument }
        let width = luma.width, height = luma.height
        for y in stride(from: 0, to: height, by: 2) {
            for x in stride(from: 0, to: width, by: 2) {
                var sum = SIMD2<Float>(repeating: 0), count: Float = 0
                for j in y..<min(y + 2, height) {
                    for i in x..<min(x + 2, width) {
                        let codes = destination.yCbCr(read(from, i, j))
                        luma.row(j, as: UInt8.self)[i] = code8(codes[0])
                        sum += SIMD2(codes[1], codes[2])
                        count += 1
                    }
                }
                let pair = chroma.row(y / 2, as: UInt8.self) + (x / 2) * 2
                pair[0] = code8(sum[0] / count)
                pair[1] = code8(sum[1] / count)
            }
        }
        return Failure.none
    }

    /// Into pairs of pixels that share their chroma, which is the mean of the two.
    private func packed(_ from: (Plane, Plane), _ to: Plane) -> Int {
        let lumaFirst = destination.video?.lumaFirst == true
        for y in 0..<to.height {
            for x in stride(from: 0, to: to.width, by: 2) {
                let first = destination.yCbCr(read(from, x, y))
                let second = x + 1 < to.width ? destination.yCbCr(read(from, x + 1, y)) : first
                let y0 = code8(first[0]), y1 = code8(second[0])
                let cb = code8((first[1] + second[1]) / 2), cr = code8((first[2] + second[2]) / 2)
                let pair = to.row(y, as: UInt8.self) + x * 2
                (pair[0], pair[1]) = lumaFirst ? (y0, cb) : (cb, y0)
                if x + 1 < to.width { (pair[2], pair[3]) = lumaFirst ? (y1, cr) : (cr, y1) }
            }
        }
        return Failure.none
    }
}
