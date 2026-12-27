import CoreVideo
import Foundation
import VideoToolboxPrivate

extension PictureFormat {
    /// The layout of a CoreVideo pixel format; nil for one the converters don't take.
    init?(pixelFormatType: OSType) {
        switch pixelFormatType {
        case kCVPixelFormatType_32BGRA: self = .bgra8
        case kCVPixelFormatType_OneComponent8: self = .gray8
        case kCVPixelFormatType_420YpCbCr8Planar, kCVPixelFormatType_420YpCbCr8PlanarFullRange: self = .planar420
        case kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange, kCVPixelFormatType_420YpCbCr8BiPlanarFullRange: self = .biplanar420
        case kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange, kCVPixelFormatType_420YpCbCr10BiPlanarFullRange: self = .biplanar420TenBit
        default: return nil
        }
    }
}

extension PictureColor {
    /// The color a buffer's format and attachments give it.
    init(_ buffer: CVPixelBuffer) {
        self.init()
        switch CVPixelBufferGetPixelFormatType(buffer) {
        case kCVPixelFormatType_420YpCbCr8Planar, kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange,
             kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange: isFullRange = false
        default: isFullRange = true
        }
        func code(_ key: CFString, _ find: (CFString) -> Int32) -> UInt8 {
            guard let name = CVBufferCopyAttachment(buffer, key, nil) as? String else { return 2 }
            return UInt8(exactly: find(name as CFString)) ?? 2
        }
        primaries = code(kCVImageBufferColorPrimariesKey, CVColorPrimariesGetIntegerCodePointForString)
        transferFunction = code(kCVImageBufferTransferFunctionKey, CVTransferFunctionGetIntegerCodePointForString)
        matrix = code(kCVImageBufferYCbCrMatrixKey, CVYCbCrMatrixGetIntegerCodePointForString)
    }

    /// Attaches what the color specifies to a buffer that carries it.
    func attach(to buffer: CVPixelBuffer, isYUV: Bool) {
        func set(_ key: CFString, _ code: UInt8, _ name: (Int32) -> Unmanaged<CFString>?) {
            guard code != 2, let name = name(Int32(code))?.takeUnretainedValue() else { return }
            CVBufferSetAttachment(buffer, key, name, .shouldPropagate)
        }
        set(kCVImageBufferColorPrimariesKey, primaries, CVColorPrimariesGetStringForIntegerCodePoint)
        set(kCVImageBufferTransferFunctionKey, transferFunction, CVTransferFunctionGetStringForIntegerCodePoint)
        if isYUV { set(kCVImageBufferYCbCrMatrixKey, matrix, CVYCbCrMatrixGetStringForIntegerCodePoint) }
    }
}

/// Runs a body with a pixel buffer's memory, locked while it runs.
func withPicture<Result>(
    _ buffer: CVPixelBuffer, readOnly: Bool, _ body: (VideoToolboxPrivate.Picture) throws(Status) -> Result
) throws(Status) -> Result {
    guard let format = PictureFormat(pixelFormatType: CVPixelBufferGetPixelFormatType(buffer)) else { throw .pixelTransferNotSupported }
    let flags: CVPixelBufferLockFlags = readOnly ? .readOnly : []
    guard CVPixelBufferLockBaseAddress(buffer, flags) == kCVReturnSuccess else { throw .pixelTransferNotSupported }
    defer { CVPixelBufferUnlockBaseAddress(buffer, flags) }
    var planes: [VideoToolboxPrivate.Picture.Plane] = []
    for plane in 0..<format.planeCount {
        let isPlanar = CVPixelBufferIsPlanar(buffer)
        guard let base = isPlanar ? CVPixelBufferGetBaseAddressOfPlane(buffer, plane) : CVPixelBufferGetBaseAddress(buffer) else {
            throw .pixelTransferNotSupported
        }
        planes.append(.init(base: base, bytesPerRow: isPlanar ? CVPixelBufferGetBytesPerRowOfPlane(buffer, plane) : CVPixelBufferGetBytesPerRow(buffer)))
    }
    return try body(VideoToolboxPrivate.Picture(
        width: CVPixelBufferGetWidth(buffer), height: CVPixelBufferGetHeight(buffer), format: format, color: PictureColor(buffer), planes: planes
    ))
}
