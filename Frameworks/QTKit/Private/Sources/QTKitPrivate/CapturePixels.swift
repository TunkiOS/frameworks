#if canImport(CoreVideo)
import CoreVideo
import Foundation
import MediaCore
import PixelBuffers
import VideoCodec

/// The pixels the engine has in common with Core Video.
enum CapturePixels {
    /// The engine's layout for Core Video's four characters, or for its number.
    static func format(_ type: OSType) -> PixelFormat? {
        switch type {
        case kCVPixelFormatType_32BGRA: .bgra8
        case kCVPixelFormatType_32RGBA: .rgba8
        case kCVPixelFormatType_32ARGB: PixelFormat(ffmpegName: "argb")
        case kCVPixelFormatType_32ABGR: PixelFormat(ffmpegName: "abgr")
        case kCVPixelFormatType_24RGB: PixelFormat(ffmpegName: "rgb24")
        case kCVPixelFormatType_24BGR: PixelFormat(ffmpegName: "bgr24")
        case kCVPixelFormatType_422YpCbCr8: PixelFormat(ffmpegName: "uyvy422")
        case kCVPixelFormatType_422YpCbCr8_yuvs, kCVPixelFormatType_422YpCbCr8FullRange: PixelFormat(ffmpegName: "yuyv422")
        case kCVPixelFormatType_420YpCbCr8Planar, kCVPixelFormatType_420YpCbCr8PlanarFullRange: .i420
        case kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange, kCVPixelFormatType_420YpCbCr8BiPlanarFullRange: .nv12
        default: nil
        }
    }

    static func color(of buffer: CVPixelBuffer) -> ColorInfo {
        let type = CVPixelBufferGetPixelFormatType(buffer)
        guard format(type)?.isYUV == true else { return .sRGB }
        let isFull = [kCVPixelFormatType_420YpCbCr8BiPlanarFullRange, kCVPixelFormatType_420YpCbCr8PlanarFullRange,
                      kCVPixelFormatType_422YpCbCr8FullRange].contains(type)
        // One that doesn't say has the usual matrix for its size.
        let matrix = CVBufferCopyAttachment(buffer, kCVImageBufferYCbCrMatrixKey, nil) as? String
        let isLarge = matrix.map { $0 == kCVImageBufferYCbCrMatrix_ITU_R_709_2 as String } ?? (CVPixelBufferGetHeight(buffer) >= 720)
        return ColorInfo(primaries: .bt709, transferFunction: .bt709, matrix: isLarge ? .bt709 : .smpte170M, range: isFull ? .full : .video, chromaLocation: .left)
    }

    /// The buffer's own memory, locked as long as the engine has it.
    static func view(_ buffer: CVPixelBuffer, isForWriting: Bool) throws -> PixelBuffer {
        guard let format = format(CVPixelBufferGetPixelFormatType(buffer)) else { throw MovieError.unsupportedType }
        let flags: CVPixelBufferLockFlags = isForWriting ? [] : .readOnly
        guard CVPixelBufferLockBaseAddress(buffer, flags) == kCVReturnSuccess else { throw MovieError.invalid }
        let planes = CVPixelBufferIsPlanar(buffer)
            ? (0..<CVPixelBufferGetPlaneCount(buffer)).map { (CVPixelBufferGetBaseAddressOfPlane(buffer, $0), CVPixelBufferGetBytesPerRowOfPlane(buffer, $0)) }
            : [(CVPixelBufferGetBaseAddress(buffer), CVPixelBufferGetBytesPerRow(buffer))]
        nonisolated(unsafe) let locked = buffer
        let release: @Sendable () -> Void = { CVPixelBufferUnlockBaseAddress(locked, flags) }
        guard planes.count == format.planes.count, planes.allSatisfy({ $0.0 != nil }) else {
            release()
            throw MovieError.invalid
        }
        return PixelBuffer(width: CVPixelBufferGetWidth(buffer), height: CVPixelBufferGetHeight(buffer), format: format, color: color(of: buffer),
                           planesNoCopy: planes.map { (base: $0.0!, bytesPerRow: $0.1) }, release: release)
    }

    static func make(_ width: Int, _ height: Int, _ type: OSType, _ attributes: [String: Any] = [:]) -> CVPixelBuffer? {
        var buffer: CVPixelBuffer?
        let options = attributes.merging([kCVPixelBufferIOSurfacePropertiesKey as String: [:] as [String: Any]]) { given, _ in given }
        CVPixelBufferCreate(nil, width, height, type, options as CFDictionary, &buffer)
        return buffer
    }
}

extension CapturePicture {
    /// A picture a camera has given.
    public init(_ buffer: CVPixelBuffer) {
        nonisolated(unsafe) let kept = buffer
        self.init(width: CVPixelBufferGetWidth(buffer), height: CVPixelBufferGetHeight(buffer),
                  pixels: FourCharacterCode.text(CVPixelBufferGetPixelFormatType(buffer)), color: CapturePixels.color(of: buffer), native: buffer) {
            try CapturePixels.view(kept, isForWriting: false)
        }
    }

    /// The planes' base, rows and stride, and how many bytes of each row are pixels.
    private static func layout(of buffer: CVPixelBuffer) -> [(base: UnsafeMutableRawPointer?, rows: Int, stride: Int, used: Int)] {
        guard let format = CapturePixels.format(CVPixelBufferGetPixelFormatType(buffer)) else { return [] }
        let size = (CVPixelBufferGetWidth(buffer), CVPixelBufferGetHeight(buffer))
        return format.planes.enumerated().map { index, plane in
            let isPlanar = CVPixelBufferIsPlanar(buffer), pixels = plane.size(width: size.0, height: size.1)
            return (isPlanar ? CVPixelBufferGetBaseAddressOfPlane(buffer, index) : CVPixelBufferGetBaseAddress(buffer), pixels.height,
                    isPlanar ? CVPixelBufferGetBytesPerRowOfPlane(buffer, index) : CVPixelBufferGetBytesPerRow(buffer), pixels.width * plane.bytesPerElement)
        }
    }

    /// How many bytes a picture's pixels are, without what fills up its rows.
    public static func length(of buffer: CVPixelBuffer) -> Int { layout(of: buffer).reduce(0) { $0 + $1.rows * $1.used } }

    /// A copy of a picture's pixels, plane after plane and row after row, to be deallocated by
    /// the caller.
    public static func rows(of buffer: CVPixelBuffer) -> UnsafeMutableRawBufferPointer? {
        guard CVPixelBufferLockBaseAddress(buffer, .readOnly) == kCVReturnSuccess else { return nil }
        defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }
        let copy = UnsafeMutableRawBufferPointer.allocate(byteCount: max(length(of: buffer), 1), alignment: 16)
        var place = copy.baseAddress!
        for plane in layout(of: buffer) {
            guard let base = plane.base else { continue }
            for row in 0..<plane.rows {
                place.copyMemory(from: base + row * plane.stride, byteCount: plane.used)
                place += plane.used
            }
        }
        return copy
    }

    /// It as Core Video has it.
    public func pixelBuffer() -> CVPixelBuffer? {
        if let native, CFGetTypeID(native) == CVPixelBufferGetTypeID() { return (native as! CVPixelBuffer) }
        guard let made = CapturePixels.make(width, height, kCVPixelFormatType_32BGRA) else { return nil }
        do {
            try PixelConverter(to: .bgra8).convert(buffer(), into: CapturePixels.view(made, isForWriting: true))
        } catch { return nil }
        return made
    }
}

/// Gives pictures the pixels and the size that Core Video's attributes ask for.
public final class CapturePixelConverter {
    private let types: [OSType]
    private let width: Int?, height: Int?
    private let attributes: [String: Any]
    private var converter: PixelConverter?

    /// Nil for attributes that ask for pixels which can't be made. Of several, the first that
    /// can is taken, unless pictures come in one of them.
    public init?(_ attributes: [String: Any]) {
        self.attributes = attributes.filter { ![kCVPixelBufferPixelFormatTypeKey, kCVPixelBufferWidthKey, kCVPixelBufferHeightKey].contains($0.key as CFString) }
        let asked = attributes[kCVPixelBufferPixelFormatTypeKey as String]
        let numbers = asked as? [NSNumber] ?? (asked as? NSNumber).map { [$0] } ?? []
        types = numbers.map(\.uint32Value).filter { CapturePixels.format($0) != nil }
        guard types.isEmpty == (asked == nil) else { return nil }
        func length(_ key: CFString) -> Int? { (attributes[key as String] as? NSNumber).map(\.intValue).flatMap { $0 > 0 ? $0 : nil } }
        (width, height) = (length(kCVPixelBufferWidthKey), length(kCVPixelBufferHeightKey))
    }

    public func convert(_ buffer: CVPixelBuffer) -> CVPixelBuffer? {
        let own = CVPixelBufferGetPixelFormatType(buffer), size = (CVPixelBufferGetWidth(buffer), CVPixelBufferGetHeight(buffer))
        let type = types.isEmpty || types.contains(own) ? own : types[0], wanted = (width ?? size.0, height ?? size.1)
        // As it is, unless something else about its memory is asked for.
        if type == own, wanted == size, attributes.isEmpty { return buffer }
        guard let format = CapturePixels.format(type), let made = CapturePixels.make(wanted.0, wanted.1, type, attributes) else { return nil }
        do {
            let source = try CapturePixels.view(buffer, isForWriting: false)
            if converter?.format != format { converter = try PixelConverter(to: format) }
            // What is made of RGB has BT.601's matrix, and other YUV keeps its own.
            if format.isYUV {
                let matrix = source.format.isYUV && source.color.matrix == .bt709 ? kCVImageBufferYCbCrMatrix_ITU_R_709_2 : kCVImageBufferYCbCrMatrix_ITU_R_601_4
                CVBufferSetAttachment(made, kCVImageBufferYCbCrMatrixKey, matrix, .shouldPropagate)
            }
            try converter?.convert(source, into: CapturePixels.view(made, isForWriting: true))
        } catch { return nil }
        return made
    }
}
#endif
