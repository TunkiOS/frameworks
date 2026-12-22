import CoreGraphics
import CoreMedia
import CoreVideo
import Foundation
import VideoToolboxPrivate

/// Makes an image of a pixel buffer's picture. There are no options.
///
/// Its color space is the buffer's, or what the buffer's attachments describe, or sRGB.
@c(VTCreateCGImageFromCVPixelBuffer)
public func createCGImageFromCVPixelBuffer(
    _ pixelBuffer: UnsafeRawPointer?, _ options: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?
) -> OSStatus {
    status { () throws(Status) in
        guard let out, let value = cfValue(pixelBuffer), CFGetTypeID(value) == CVPixelBufferGetTypeID() else { throw .parameter }
        let buffer = value as! CVPixelBuffer
        // Luma and chroma that don't say their matrix are BT.709's.
        let matrix = PictureColor(buffer).matrix
        let rendered = try withPictureMemory(buffer, readOnly: true) { memory throws(Status) in try RenderedImage(of: memory, matrix: matrix) }
        let attachments = CVBufferCopyAttachments(buffer, .shouldPropagate) ?? [:] as CFDictionary
        let space = CVImageBufferGetColorSpace(buffer)?.takeUnretainedValue()
            ?? CVImageBufferCreateColorSpaceFromAttachments(attachments)?.takeRetainedValue() ?? CGColorSpace(name: CGColorSpace.sRGB)
        guard let space, let provider = CGDataProvider(data: Data(rendered.bytes) as CFData), let image = CGImage(
            width: CVPixelBufferGetWidth(buffer), height: CVPixelBufferGetHeight(buffer), bitsPerComponent: rendered.bitsPerComponent,
            bitsPerPixel: rendered.bitsPerComponent * 4, bytesPerRow: rendered.bytesPerRow, space: space,
            bitmapInfo: CGBitmapInfo(rawValue: rendered.bitmapInfo), provider: provider, decode: nil, shouldInterpolate: true,
            intent: .defaultIntent
        ) else { throw .allocationFailed }
        out.pointee = retained(image)
    }
}

/// Asks for a decoder that isn't there by default. Every decoder here always is.
@c(VTRegisterSupplementalVideoDecoderIfAvailable)
public func registerSupplementalVideoDecoderIfAvailable(_ codec: UInt32) {}

#if os(macOS) || targetEnvironment(macCatalyst)
/// Describes the media extension that decodes a format. No session here uses extensions, so there's none.
@c(VTCopyVideoDecoderExtensionProperties)
public func copyVideoDecoderExtensionProperties(_ formatDescription: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?) -> OSStatus {
    guard formatDescription != nil, out != nil else { return Status.parameter.rawValue }
    return Status.couldNotFindExtension.rawValue
}

/// Asks for the decoders of professional video workflows. Those there are here need no asking.
@c(VTRegisterProfessionalVideoWorkflowVideoDecoders)
public func registerProfessionalVideoWorkflowVideoDecoders() {}

/// Asks for the encoders of professional video workflows, as above.
@c(VTRegisterProfessionalVideoWorkflowVideoEncoders)
public func registerProfessionalVideoWorkflowVideoEncoders() {}
#endif
