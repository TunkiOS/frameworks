/// The layouts of pixels the codecs and converters take.
public enum PictureFormat: Hashable, Sendable, CaseIterable {
    /// Blue, green, red and alpha bytes.
    case bgra8
    /// One gray byte.
    case gray8
    /// 8-bit luma, Cb and Cr planes, chroma halved both ways.
    case planar420
    /// 8-bit luma, and Cb and Cr interleaved, chroma halved both ways.
    case biplanar420
    /// As `biplanar420`, with 10 bits at the top of each 16.
    case biplanar420TenBit

    /// The bytes an element of each plane takes.
    public var bytesPerElement: [Int] {
        switch self {
        case .bgra8: [4]
        case .gray8: [1]
        case .planar420: [1, 1, 1]
        case .biplanar420: [1, 2]
        case .biplanar420TenBit: [2, 4]
        }
    }

    public var planeCount: Int { bytesPerElement.count }

    /// Whether it holds luma and chroma.
    public var isYUV: Bool { planeCount > 1 }

    /// A plane's size in elements, for a picture of a size.
    public func planeSize(_ plane: Int, width: Int, height: Int) -> (width: Int, height: Int) {
        plane == 0 ? (width, height) : ((width + 1) / 2, (height + 1) / 2)
    }
}

/// A picture's color, in ITU-T H.273's code points; 2 is unspecified.
public struct PictureColor: Hashable, Sendable {
    public var primaries: UInt8
    public var transferFunction: UInt8
    public var matrix: UInt8
    /// Whether the values use their whole range, not video's part of it.
    public var isFullRange: Bool

    public init(primaries: UInt8 = 2, transferFunction: UInt8 = 2, matrix: UInt8 = 2, isFullRange: Bool = false) {
        self.primaries = primaries
        self.transferFunction = transferFunction
        self.matrix = matrix
        self.isFullRange = isFullRange
    }
}

/// A picture in memory somebody else keeps, valid as long as they keep it.
public struct Picture {
    public struct Plane {
        public var base: UnsafeMutableRawPointer
        public var bytesPerRow: Int

        public init(base: UnsafeMutableRawPointer, bytesPerRow: Int) {
            self.base = base
            self.bytesPerRow = bytesPerRow
        }
    }

    public var width: Int
    public var height: Int
    public var format: PictureFormat
    public var color: PictureColor
    public var planes: [Plane]

    public init(width: Int, height: Int, format: PictureFormat, color: PictureColor, planes: [Plane]) {
        precondition(planes.count == format.planeCount)
        self.width = width
        self.height = height
        self.format = format
        self.color = color
        self.planes = planes
    }
}
