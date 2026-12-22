// The codec library's types stay inside this module, so what uses it needs none of the library's.
#if canImport(VideoCodec) && (os(macOS) || os(Linux))
internal import MediaCore
internal import PixelBuffers
internal import VideoCodec

extension PictureFormat {
    var pixelFormat: PixelFormat {
        switch self {
        case .bgra8: .bgra8
        case .gray8: .gray8
        case .planar420: .i420
        case .biplanar420: .nv12
        case .biplanar420TenBit: .p010
        }
    }

    init?(_ format: PixelFormat) {
        guard let match = Self.allCases.first(where: { $0.pixelFormat == format }) else { return nil }
        self = match
    }
}

extension PictureColor {
    var colorInfo: ColorInfo {
        ColorInfo(
            primaries: ColorPrimaries(rawValue: primaries), transferFunction: TransferFunction(rawValue: transferFunction),
            matrix: MatrixCoefficients(rawValue: matrix), range: isFullRange ? .full : .video
        )
    }

    init(_ color: ColorInfo) {
        self.init(
            primaries: color.primaries.rawValue, transferFunction: color.transferFunction.rawValue,
            matrix: color.matrix.rawValue, isFullRange: color.range == .full
        )
    }
}

extension Picture {
    /// The same memory as the library's pixel buffer, which must not outlive it.
    var pixelBuffer: PixelBuffer {
        PixelBuffer(
            width: width, height: height, format: format.pixelFormat, color: color.colorInfo,
            planesNoCopy: planes.map { (base: $0.base, bytesPerRow: $0.bytesPerRow) }, release: {}
        )
    }
}
#endif

/// Converts pictures' formats, ranges, matrices and sizes.
public final class PictureConverter {
    #if canImport(VideoCodec) && (os(macOS) || os(Linux))
    private var converters: [PictureFormat: Any] = [:]
    #endif

    public init() {}

    /// Writes `source` over the whole of `destination`, which must not share its memory.
    public func convert(_ source: Picture, into destination: Picture) throws(Status) {
        #if canImport(VideoCodec) && (os(macOS) || os(Linux))
        do {
            let converter = try converters[destination.format] as? PixelConverter ?? PixelConverter(to: destination.format.pixelFormat)
            converters[destination.format] = converter
            try converter.convert(source.pixelBuffer, into: destination.pixelBuffer)
        } catch {
            throw .pixelTransferNotSupported
        }
        #else
        throw .pixelTransferNotSupported
        #endif
    }
}
