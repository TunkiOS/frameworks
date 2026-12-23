import MediaCore
import PixelBuffers
import VideoCodec

/// A kind of pixels, by the number a program asks for it by.
public struct PictureKind: Equatable, Sendable {
    public let code: UInt32
    /// The pixels the codecs have for it, which the rest is made from.
    public var format: PixelFormat { base }
    let base: PixelFormat
    let range: ColorRange
    /// For kinds that aren't the same as the base: how many bytes go together, and where they are in the base's.
    private let order: [Int]?
    private let isPacked: Bool

    private static func number(_ text: StaticString) -> UInt32 { FourCharacterCode("\(text)").rawValue }
    public static let bgra = PictureKind(1_111_970_369)!

    public init?(_ code: UInt32) {
        self.code = code
        switch code {
        case PictureKind.number("BGRA"): (base, range, order, isPacked) = (.bgra8, .full, nil, false)
        case PictureKind.number("RGBA"): (base, range, order, isPacked) = (.rgba8, .full, nil, false)
        case PictureKind.number("420v"): (base, range, order, isPacked) = (.nv12, .video, nil, false)
        case PictureKind.number("420f"): (base, range, order, isPacked) = (.nv12, .full, nil, false)
        case PictureKind.number("y420"): (base, range, order, isPacked) = (.i420, .video, nil, false)
        case PictureKind.number("x420"): (base, range, order, isPacked) = (.p010, .video, nil, false)
        case PictureKind.number("L008"): (base, range, order, isPacked) = (.gray8, .full, nil, false)
        // Red, green and blue in other orders.
        case 32: (base, range, order, isPacked) = (.bgra8, .full, [3, 2, 1, 0], false)
        case 24: (base, range, order, isPacked) = (.bgra8, .full, [2, 1, 0], false)
        case PictureKind.number("24BG"): (base, range, order, isPacked) = (.bgra8, .full, [0, 1, 2], false)
        // Two pixels in four bytes: where the first luma, the blue, the second luma and the red are.
        case PictureKind.number("2vuy"): (base, range, order, isPacked) = (.i420, .video, [1, 0, 3, 2], true)
        case PictureKind.number("yuvs"): (base, range, order, isPacked) = (.i420, .video, [0, 1, 2, 3], true)
        default: return nil
        }
    }
    public var planeCount: Int { order == nil ? base.planes.count : 1 }

    /// How many bytes a row of a plane has at least.
    func rowLength(_ plane: Int, width: Int) -> Int {
        guard let order else { return base.planes[plane].size(width: width, height: 1).width * base.planes[plane].bytesPerElement }
        return isPacked ? (width + 1) / 2 * 4 : width * order.count
    }

    /// Writes a plane of a picture whose pixels are the base's.
    func write(_ buffer: PixelBuffer, plane: Int, to bytes: UnsafeMutableRawPointer, row: Int, rows: Int) {
        guard let order else {
            let from = buffer.planes[plane], length = min(row, rowLength(plane, width: buffer.width))
            buffer.withPlane(plane) { source in
                for line in 0..<min(rows, from.height) { (bytes + line * row).copyMemory(from: source.baseAddress! + line * from.bytesPerRow, byteCount: length) }
            }
            return
        }
        let lines = min(rows, buffer.height), out = bytes.assumingMemoryBound(to: UInt8.self)
        guard isPacked else {
            let step = order.count, stride = buffer.planes[0].bytesPerRow
            return buffer.withPlane(0) { source in
                for line in 0..<lines {
                    for x in 0..<buffer.width { for part in 0..<step { out[line * row + x * step + part] = source[line * stride + x * 4 + order[part]] } }
                }
            }
        }
        let strides = buffer.planes.map(\.bytesPerRow)
        buffer.withPlane(0) { luma in
            buffer.withPlane(1) { blue in
                buffer.withPlane(2) { red in
                    for line in 0..<lines {
                        for pair in 0..<(buffer.width + 1) / 2 {
                            let to = out + line * row + pair * 4, x = line * strides[0] + pair * 2
                            to[order[0]] = luma[x]
                            to[order[1]] = blue[line / 2 * strides[1] + pair]
                            to[order[2]] = luma[pair * 2 + 1 < buffer.width ? x + 1 : x]
                            to[order[3]] = red[line / 2 * strides[2] + pair]
                        }
                    }
                }
            }
        }
    }
    /// Reads a plane into a picture whose pixels are the base's.
    func read(_ buffer: PixelBuffer, plane: Int, from bytes: UnsafeRawPointer, row: Int) {
        guard let order else {
            let to = buffer.planes[plane], length = min(row, rowLength(plane, width: buffer.width))
            return buffer.withMutablePlane(plane) { target in
                for line in 0..<to.height { (target.baseAddress! + line * to.bytesPerRow).copyMemory(from: bytes + line * row, byteCount: length) }
            }
        }
        let from = bytes.assumingMemoryBound(to: UInt8.self)
        guard isPacked else {
            let step = order.count, stride = buffer.planes[0].bytesPerRow
            return buffer.withMutablePlane(0) { target in
                for line in 0..<buffer.height {
                    for x in 0..<buffer.width {
                        target[line * stride + x * 4 + 3] = 255
                        for part in 0..<step { target[line * stride + x * 4 + order[part]] = from[line * row + x * step + part] }
                    }
                }
            }
        }
        let strides = buffer.planes.map(\.bytesPerRow)
        buffer.withMutablePlane(0) { luma in
            buffer.withMutablePlane(1) { blue in
                buffer.withMutablePlane(2) { red in
                    for line in 0..<buffer.height {
                        for pair in 0..<(buffer.width + 1) / 2 {
                            let pixels = from + line * row + pair * 4, x = line * strides[0] + pair * 2
                            luma[x] = pixels[order[0]]
                            if pair * 2 + 1 < buffer.width { luma[x + 1] = pixels[order[2]] }
                            blue[line / 2 * strides[1] + pair] = pixels[order[1]]
                            red[line / 2 * strides[2] + pair] = pixels[order[3]]
                        }
                    }
                }
            }
        }
    }
}

/// A picture of some kind of pixels.
public final class Picture: @unchecked Sendable {
    public let kind: PictureKind
    public let buffer: PixelBuffer
    public var width: Int { buffer.width }
    public var height: Int { buffer.height }

    private init(_ buffer: PixelBuffer, _ kind: PictureKind) { (self.buffer, self.kind) = (buffer, kind) }

    /// A picture from the codecs, in a kind of pixels and a size.
    public init(_ picture: PixelBuffer, as kind: PictureKind, width: Int? = nil, height: Int? = nil) throws {
        let width = width ?? picture.width, height = height ?? picture.height
        self.kind = kind
        guard picture.format != kind.base || picture.width != width || picture.height != height || kind.base.isYUV && picture.color.range != kind.range else {
            buffer = picture
            return
        }
        var color = picture.color
        if kind.base.isYUV { color.range = kind.range } else { (color.range, color.matrix) = (.full, .identity) }
        buffer = try PixelBuffer(width: width, height: height, format: kind.base, color: color)
        try PixelConverter(to: kind.base, width: width, height: height).convert(picture, into: buffer)
    }
    /// A copy of pixels in memory, with where each plane begins and how long its rows are.
    public init?(width: Int, height: Int, kind: PictureKind, planes: [(bytes: UnsafeRawPointer, row: Int)]) {
        guard width > 0, height > 0, planes.count >= kind.planeCount else { return nil }
        var color = ColorInfo.bt709
        color.range = kind.range
        guard let buffer = try? PixelBuffer(width: width, height: height, format: kind.base, color: kind.base.isYUV ? color : .sRGB) else { return nil }
        for plane in 0..<kind.planeCount { kind.read(buffer, plane: plane, from: planes[plane].bytes, row: planes[plane].row) }
        (self.buffer, self.kind) = (buffer, kind)
    }
    public func converted(to kind: PictureKind, width: Int? = nil, height: Int? = nil) throws -> Picture { try Picture(buffer, as: kind, width: width, height: height) }
    public func copyPlane(_ plane: Int, to bytes: UnsafeMutableRawPointer, row: Int, rows: Int) { kind.write(buffer, plane: plane, to: bytes, row: row, rows: rows) }
}

extension Picture {
    /// The picture as a movie's matrix turns and mirrors it, in a box of its own. The kind of pixels becomes the common one.
    public func turned(a: Double, b: Double, c: Double, d: Double) throws -> Picture {
        let determinant = a * d - b * c
        guard (a, b, c, d) != (1, 0, 0, 1), abs(determinant) > 1e-6 else { return self }
        let source = try converted(to: .bgra)
        let (width, height) = (Double(source.width), Double(source.height))
        let corners = [(0, 0), (width, 0), (0, height), (width, height)].map { (x: a * $0.0 + c * $0.1, y: b * $0.0 + d * $0.1) }
        let left = corners.map(\.x).min()!, top = corners.map(\.y).min()!
        let wide = max(1, Int((corners.map(\.x).max()! - left).rounded())), high = max(1, Int((corners.map(\.y).max()! - top).rounded()))
        var pixels = [UInt32](repeating: 0, count: wide * high)
        let row = source.buffer.planes[0].bytesPerRow
        source.buffer.withPlane(0) { bytes in
            for y in 0..<high {
                for x in 0..<wide {
                    let px = Double(x) + 0.5 + left, py = Double(y) + 0.5 + top
                    let u = Int(((d * px - c * py) / determinant).rounded(.down)), v = Int(((a * py - b * px) / determinant).rounded(.down))
                    guard u >= 0, v >= 0, u < source.width, v < source.height else { continue }
                    pixels[y * wide + x] = bytes.loadUnaligned(fromByteOffset: v * row + u * 4, as: UInt32.self)
                }
            }
        }
        return try pixels.withUnsafeBytes { bytes in
            guard let made = Picture(width: wide, height: high, kind: .bgra, planes: [(bytes.baseAddress!, wide * 4)]) else { throw MovieFault.damaged }
            return made
        }
    }
}
