/// An image Core Graphics can show, made of a picture's pixels.
public struct RenderedImage: Equatable, Sendable {
    public var bytes: [UInt8]
    public var bytesPerRow: Int
    /// 8, or 16 for floating point.
    public var bitsPerComponent: Int
    /// Core Graphics' description of the components' order, type and alpha.
    public var bitmapInfo: UInt32

    static let alphaPremultipliedLast: UInt32 = 1, alphaPremultipliedFirst: UInt32 = 2
    static let alphaSkippedLast: UInt32 = 5, alphaSkippedFirst: UInt32 = 6
    static let floatComponents: UInt32 = 0x100
    static let little16: UInt32 = 0x1000, little32: UInt32 = 0x2000, big32: UInt32 = 0x4000

    /// Makes an image of a picture: RGB as it is, or luma, chroma and gray converted to it, by the
    /// matrix with a code of ITU-T H.273's. Components of more than 8 bits are made half floats.
    ///
    /// Throws `parameter` for a format no image has, and `pixelTransferNotSupported` for one
    /// that isn't converted here.
    public init(of picture: PictureMemory, matrix: UInt8) throws(Status) {
        let reader = PixelReader(picture)
        switch picture.pixelFormatType {
        case code("BGRA"): self.init(rowsOf: picture, bitsPerComponent: 8, bitmapInfo: Self.alphaPremultipliedFirst | Self.little32)
        case 32: self.init(rowsOf: picture, bitsPerComponent: 8, bitmapInfo: Self.alphaPremultipliedFirst | Self.big32)
        case code("RGhA"):
            self.init(rowsOf: picture, bitsPerComponent: 16, bitmapInfo: Self.alphaPremultipliedLast | Self.floatComponents | Self.little16)
        case code("RGfA"):
            self.init(halvesOf: picture, hasAlpha: true) { x, y in
                let at = x * 16
                return (reader.float(y, at), reader.float(y, at + 4), reader.float(y, at + 8), reader.float(y, at + 12))
            }
        case code("b64a"):
            self.init(halvesOf: picture, hasAlpha: true) { x, y in
                func component(_ index: Int) -> Float { Float(reader.uint16(0, y, x * 8 + index * 2).byteSwapped) / 65535 }
                return (component(1), component(2), component(3), component(0))
            }
        case code("l64r"):
            self.init(halvesOf: picture, hasAlpha: true) { x, y in
                func component(_ index: Int) -> Float { Float(reader.uint16(0, y, x * 8 + index * 2)) / 65535 }
                return (component(0), component(1), component(2), component(3))
            }
        case code("L016"):
            self.init(halvesOf: picture, hasAlpha: false) { x, y in
                let gray = Float(reader.uint16(0, y, x * 2)) / 65535
                return (gray, gray, gray, 1)
            }
        case code("L00f"):
            self.init(halvesOf: picture, hasAlpha: false) { x, y in
                let gray = reader.float(y, x * 4)
                return (gray, gray, gray, 1)
            }
        case code("L008"):
            self.init(bytesOf: picture) { x, y in
                let gray = reader.uint8(0, y, x)
                return (gray, gray, gray)
            }
        case 24, code("b48r"), code("2C08"): throw .parameter
        default:
            guard let layout = ChromaLayout(pixelFormatType: picture.pixelFormatType) else { throw .pixelTransferNotSupported }
            let conversion = ChromaConversion(matrix: matrix, isFullRange: picture.isFullRange, bitDepth: layout.isTenBit ? 10 : 8)
            if layout.isTenBit {
                self.init(halvesOf: picture, hasAlpha: false) { x, y in
                    // The bits are at the top of each 16.
                    let (red, green, blue) = conversion.rgb(
                        luma: Int(reader.uint16(0, y, x * 2) >> 6),
                        cb: Int(reader.uint16(1, y >> layout.verticalShift, (x >> layout.horizontalShift) * 4) >> 6),
                        cr: Int(reader.uint16(1, y >> layout.verticalShift, (x >> layout.horizontalShift) * 4 + 2) >> 6)
                    )
                    return (red, green, blue, 1)
                }
            } else {
                self.init(bytesOf: picture) { x, y in
                    let chromaRow = y >> layout.verticalShift, column = x >> layout.horizontalShift
                    let (red, green, blue) = conversion.rgb(
                        luma: Int(reader.uint8(0, y, layout.luma.offset + x * layout.luma.stride)),
                        cb: Int(reader.uint8(layout.cb.plane, chromaRow, layout.cb.offset + column * layout.cb.stride)),
                        cr: Int(reader.uint8(layout.cr.plane, chromaRow, layout.cr.offset + column * layout.cr.stride))
                    )
                    return (UInt8(red * 255 + 0.5), UInt8(green * 255 + 0.5), UInt8(blue * 255 + 0.5))
                }
            }
        }
    }

    private init(rowsOf picture: PictureMemory, bitsPerComponent: Int, bitmapInfo: UInt32) {
        let plane = picture.planes[0]
        bytes = Array(UnsafeRawBufferPointer(start: plane.base, count: plane.bytesPerRow * picture.height))
        bytesPerRow = plane.bytesPerRow
        self.bitsPerComponent = bitsPerComponent
        self.bitmapInfo = bitmapInfo
    }

    private init(bytesOf picture: PictureMemory, _ pixel: (Int, Int) -> (red: UInt8, green: UInt8, blue: UInt8)) {
        let bytesPerRow = (picture.width * 4 + 63) & ~63
        bytes = [UInt8](repeating: 0, count: bytesPerRow * picture.height)
        bytes.withUnsafeMutableBufferPointer { out in
            for y in 0..<picture.height {
                for x in 0..<picture.width {
                    let (red, green, blue) = pixel(x, y), at = y * bytesPerRow + x * 4
                    (out[at], out[at + 1], out[at + 2], out[at + 3]) = (blue, green, red, 255)
                }
            }
        }
        self.bytesPerRow = bytesPerRow
        bitsPerComponent = 8
        bitmapInfo = Self.alphaSkippedFirst | Self.little32
    }

    private init(halvesOf picture: PictureMemory, hasAlpha: Bool, _ pixel: (Int, Int) -> (Float, Float, Float, Float)) {
        let bytesPerRow = (picture.width * 8 + 63) & ~63
        bytes = [UInt8](repeating: 0, count: bytesPerRow * picture.height)
        bytes.withUnsafeMutableBytes { out in
            for y in 0..<picture.height {
                for x in 0..<picture.width {
                    let (red, green, blue, alpha) = pixel(x, y), at = y * bytesPerRow + x * 8
                    out.storeBytes(of: halfBits(red).littleEndian, toByteOffset: at, as: UInt16.self)
                    out.storeBytes(of: halfBits(green).littleEndian, toByteOffset: at + 2, as: UInt16.self)
                    out.storeBytes(of: halfBits(blue).littleEndian, toByteOffset: at + 4, as: UInt16.self)
                    out.storeBytes(of: halfBits(alpha).littleEndian, toByteOffset: at + 6, as: UInt16.self)
                }
            }
        }
        self.bytesPerRow = bytesPerRow
        bitsPerComponent = 16
        bitmapInfo = (hasAlpha ? Self.alphaPremultipliedLast : Self.alphaSkippedLast) | Self.floatComponents | Self.little16
    }
}

/// A number's IEEE 754 half, rounded to the nearest. Swift's own type isn't on every Mac.
func halfBits(_ value: Float) -> UInt16 {
    let sign = UInt16(truncatingIfNeeded: value.bitPattern >> 16) & 0x8000
    let magnitude = value.magnitude
    if value.isNaN { return sign | 0x7E00 }
    // The first number that rounds past the largest half.
    if magnitude >= 65520 { return sign | 0x7C00 }
    // Below the smallest normal half, the steps are all 2^-24.
    if magnitude < 0x1p-14 { return sign | UInt16((magnitude * 0x1p24).rounded(.toNearestOrEven)) }
    let bits = magnitude.bitPattern - (112 << 23)
    let dropped = bits & 0x1FFF, kept = UInt16(truncatingIfNeeded: bits >> 13)
    let roundsUp = dropped > 0x1000 || (dropped == 0x1000 && kept & 1 == 1)
    return sign | (roundsUp ? kept + 1 : kept)
}

/// The code CoreVideo gives a pixel format of four characters.
func code(_ name: StaticString) -> UInt32 {
    name.withUTF8Buffer { $0.reduce(0) { $0 << 8 | UInt32($1) } }
}

private struct PixelReader {
    let planes: [Picture.Plane]

    init(_ picture: PictureMemory) { planes = picture.planes }

    func uint8(_ plane: Int, _ row: Int, _ offset: Int) -> UInt8 {
        planes[plane].base.load(fromByteOffset: row * planes[plane].bytesPerRow + offset, as: UInt8.self)
    }

    func uint16(_ plane: Int, _ row: Int, _ offset: Int) -> UInt16 {
        planes[plane].base.loadUnaligned(fromByteOffset: row * planes[plane].bytesPerRow + offset, as: UInt16.self)
    }

    func float(_ row: Int, _ offset: Int) -> Float {
        planes[0].base.loadUnaligned(fromByteOffset: row * planes[0].bytesPerRow + offset, as: Float.self)
    }
}

/// Where a format of luma and chroma keeps each.
private struct ChromaLayout {
    typealias Component = (plane: Int, offset: Int, stride: Int)

    var luma: Component = (0, 0, 1)
    var cb: Component = (1, 0, 2)
    var cr: Component = (1, 1, 2)
    var horizontalShift = 1
    var verticalShift = 1
    /// Whether each component is 10 bits in 16; those formats keep chroma interleaved.
    var isTenBit = false

    init?(pixelFormatType: UInt32) {
        switch pixelFormatType {
        case code("420v"), code("420f"): break
        case code("422v"), code("422f"): verticalShift = 0
        case code("444v"), code("444f"): (horizontalShift, verticalShift) = (0, 0)
        case code("y420"), code("f420"): (cb, cr) = ((1, 0, 1), (2, 0, 1))
        case code("2vuy"): (luma, cb, cr, verticalShift) = ((0, 1, 2), (0, 0, 4), (0, 2, 4), 0)
        case code("yuvs"): (luma, cb, cr, verticalShift) = ((0, 0, 2), (0, 1, 4), (0, 3, 4), 0)
        case code("x420"), code("xf20"): isTenBit = true
        case code("x422"), code("xf22"): (isTenBit, verticalShift) = (true, 0)
        case code("x444"), code("xf44"): (isTenBit, horizontalShift, verticalShift) = (true, 0, 0)
        default: return nil
        }
    }
}

/// Makes RGB from luma and chroma, by ITU-T H.273's equations.
private struct ChromaConversion {
    private let lumaScale: Float, lumaOffset: Float, chromaScale: Float, chromaOffset: Float
    private let redOfCr: Float, greenOfCb: Float, greenOfCr: Float, blueOfCb: Float

    init(matrix: UInt8, isFullRange: Bool, bitDepth: Int) {
        let (red, blue): (Float, Float) = switch matrix {
        case 5, 6: (0.299, 0.114)
        case 7: (0.212, 0.087)
        case 9, 10: (0.2627, 0.0593)
        default: (0.2126, 0.0722)
        }
        let green = 1 - red - blue
        redOfCr = 2 * (1 - red)
        blueOfCb = 2 * (1 - blue)
        greenOfCr = -redOfCr * red / green
        greenOfCb = -blueOfCb * blue / green
        let unit = Float(1 << (bitDepth - 8)), largest = Float(1 << bitDepth) - 1
        lumaOffset = isFullRange ? 0 : 16 * unit
        lumaScale = 1 / (isFullRange ? largest : 219 * unit)
        chromaOffset = 128 * unit
        chromaScale = 1 / (isFullRange ? largest : 224 * unit)
    }

    func rgb(luma: Int, cb: Int, cr: Int) -> (Float, Float, Float) {
        let luma = (Float(luma) - lumaOffset) * lumaScale
        let cb = (Float(cb) - chromaOffset) * chromaScale, cr = (Float(cr) - chromaOffset) * chromaScale
        func limited(_ value: Float) -> Float { min(max(value, 0), 1) }
        return (limited(luma + redOfCr * cr), limited(luma + greenOfCb * cb + greenOfCr * cr), limited(luma + blueOfCb * cb))
    }
}

extension PictureMemory {
    /// Makes the whole picture black, opaque where it has alpha.
    public func fillWithBlack() throws(Status) {
        let luma: UInt8 = isFullRange ? 0 : 16
        // The bytes that repeat along each plane's rows.
        let patterns: [[UInt8]]
        switch pixelFormatType {
        case code("BGRA"), code("RGBA"): patterns = [[0, 0, 0, 255]]
        case 32: patterns = [[255, 0, 0, 0]]
        case 24, code("L008"): patterns = [[0]]
        case code("2vuy"): patterns = [[128, luma]]
        case code("yuvs"): patterns = [[luma, 128]]
        case code("y420"), code("f420"): patterns = [[luma], [128], [128]]
        default:
            guard let layout = ChromaLayout(pixelFormatType: pixelFormatType) else { throw .pixelTransferNotSupported }
            // In 16 bits, little-endian, the same fractions are in the high byte.
            patterns = layout.isTenBit ? [[0, luma], [0, 128]] : [[luma], [128]]
        }
        guard patterns.count == planes.count else { throw .pixelTransferNotSupported }
        for (index, (plane, pattern)) in zip(planes, patterns).enumerated() {
            let isHalved = index > 0 && ChromaLayout(pixelFormatType: pixelFormatType)?.verticalShift == 1
            let count = plane.bytesPerRow * (isHalved ? (height + 1) / 2 : height)
            let bytes = UnsafeMutableRawBufferPointer(start: plane.base, count: count)
            for offset in 0..<count { bytes[offset] = pattern[offset % pattern.count] }
        }
    }
}
