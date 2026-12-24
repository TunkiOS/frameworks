/// A rectangle of pixels in memory: rows of `rowBytes` bytes, of which the first `width` pixels count.
public struct Plane {
    /// The first row.
    public var data: UnsafeMutableRawPointer?
    /// How many rows.
    public var height: Int
    /// How many pixels in a row.
    public var width: Int
    /// Bytes from one row to the next.
    public var rowBytes: Int

    /// A rectangle of pixels at an address.
    public init(data: UnsafeMutableRawPointer?, height: Int, width: Int, rowBytes: Int) {
        (self.data, self.height, self.width, self.rowBytes) = (data, height, width, rowBytes)
    }

    /// Where row `y` starts.
    @inline(__always) func row(_ y: Int) -> UnsafeMutableRawPointer { data.unsafelyUnwrapped + y * rowBytes }

    /// Row `y` as elements of one type.
    @inline(__always) func row<T>(_ y: Int, as type: T.Type) -> UnsafeMutablePointer<T> {
        row(y).assumingMemoryBound(to: type)
    }

    /// Where the pixel at (x, y) starts, for pixels of `bytes` bytes.
    @inline(__always) func pixel(_ x: Int, _ y: Int, _ bytes: Int) -> UnsafeMutablePointer<UInt8> {
        (row(y) + x * bytes).assumingMemoryBound(to: UInt8.self)
    }
}

/// What a function answers: zero, or why it did nothing.
public enum Failure {
    /// It worked.
    public static let none = 0
    /// The source is smaller than what was asked of it.
    public static let roiLargerThanInputBuffer = -21766
    /// A kernel of even or no size.
    public static let invalidKernelSize = -21767
    /// No way, or more than one, of treating the edges.
    public static let invalidEdgeStyle = -21768
    /// A column outside the picture.
    public static let invalidOffsetX = -21769
    /// A row outside the picture.
    public static let invalidOffsetY = -21770
    /// No memory.
    public static let memoryAllocation = -21771
    /// A pointer that is needed was missing.
    public static let nullPointerArgument = -21772
    /// A value that makes no sense.
    public static let invalidParameter = -21773
    /// Buffers that must be of one size are not.
    public static let bufferSizeMismatch = -21774
    /// A flag the function does not take.
    public static let unknownFlagsBit = -21775
    /// A fault of the library.
    public static let internalError = -21776
    /// Rows too short for their pixels.
    public static let invalidRowBytes = -21777
    /// A pixel format that cannot be.
    public static let invalidImageFormat = -21778
    /// Color matching is not there.
    public static let colorSyncIsAbsent = -21779
    /// The source and destination must be apart.
    public static let outOfPlaceOperationRequired = -21780
    /// An image that is missing or unreadable.
    public static let invalidImageObject = -21781
    /// A video format that is missing or unknown.
    public static let invalidCVImageFormat = -21782
    /// A conversion that is not written.
    public static let unsupportedConversion = -21783
    /// Video buffers are not there.
    public static let coreVideoIsAbsent = -21784
}

/// The bits of a function's flags.
public enum Flag {
    /// Alpha is copied, not worked on.
    public static let leaveAlphaUnchanged: UInt32 = 1
    /// Pixels beyond the edge are left as the source has them.
    public static let copyInPlace: UInt32 = 2
    /// Pixels beyond the edge are the background color.
    public static let backgroundColorFill: UInt32 = 4
    /// Pixels beyond the edge repeat the edge.
    public static let edgeExtend: UInt32 = 8
    /// The work stays on one thread.
    public static let doNotTile: UInt32 = 16
    /// The slower, sharper resampling.
    public static let highQualityResampling: UInt32 = 32
    /// Only the part of the kernel over the picture counts.
    public static let truncateKernel: UInt32 = 64
    /// The answer is the size of the temporary buffer, and nothing is done.
    public static let getTempBufferSize: UInt32 = 128
    /// Failures are written to the console.
    public static let printDiagnosticsToConsole: UInt32 = 256
    /// The caller allocates the pixels.
    public static let noAllocate: UInt32 = 512
    /// Values may go beyond zero to one.
    public static let hdrContent: UInt32 = 1024
    /// Results are not kept within the range.
    public static let doNotClamp: UInt32 = 2048
    /// Sums are kept in half floats.
    public static let useFP16Accumulator: UInt32 = 4096
}

/// The usual check: both buffers have pixels, and the destination is no larger than the source. Gives the two when
/// it holds.
@inline(__always) func checked(_ src: Plane?, _ dest: Plane?) -> (Plane, Plane, Int) {
    guard let src, let dest, src.data != nil, dest.data != nil else {
        return (Plane.empty, Plane.empty, Failure.nullPointerArgument)
    }
    if dest.width > src.width || dest.height > src.height { return (src, dest, Failure.roiLargerThanInputBuffer) }
    return (src, dest, Failure.none)
}

extension Plane {
    static var empty: Plane { Plane(data: nil, height: 0, width: 0, rowBytes: 0) }
}

/// A value as an 8-bit sample, rounded and kept in range.
@inline(__always) func clamp8(_ value: Float) -> UInt8 { value <= 0 ? 0 : value >= 255 ? 255 : UInt8(value + 0.5) }
/// A value as a 16-bit sample, rounded and kept in range.
@inline(__always) func clamp16(_ value: Float) -> UInt16 { value <= 0 ? 0 : value >= 65535 ? 65535 : UInt16(value + 0.5) }
/// The product of two 8-bit samples as fractions of 255, rounded.
@inline(__always) func multiply8(_ a: UInt32, _ b: UInt32) -> UInt8 {
    let t = a * b + 128
    return UInt8(truncatingIfNeeded: (t + (t >> 8)) >> 8)
}

/// Visits every pixel of the destination with the pixel of a source at least as large: pointers to the first `S` of
/// the source's pixel and the first `D` of the destination's.
@inline(__always)
func eachPixel<S, D>(_ src: Plane?, _ dest: Plane?, _ from: S.Type, _ sourceChannels: Int, _ to: D.Type, _ destChannels: Int,
                     _ body: (UnsafePointer<S>, UnsafeMutablePointer<D>) -> Void) -> Int {
    let (src, dest, failure) = checked(src, dest)
    if failure != 0 { return failure }
    for y in 0..<dest.height {
        let s = src.row(y, as: S.self), d = dest.row(y, as: D.self)
        for x in 0..<dest.width { body(s + x * sourceChannels, d + x * destChannels) }
    }
    return Failure.none
}

/// A float as a byte: rounded, and zero for what isn't above zero, a NaN too.
@inline(__always) func roundedByte(_ value: Float) -> UInt8 {
    if !(value > 0) { return 0 }
    return value >= 255 ? 255 : UInt8(value + 0.5)
}

/// A float as a 16-bit sample: rounded with ties to even, and zero for what isn't above zero.
@inline(__always) func roundedWord(_ value: Float) -> UInt16 {
    if !(value > 0) { return 0 }
    return value >= 65535 ? 65535 : UInt16(value.rounded(.toNearestOrEven))
}
