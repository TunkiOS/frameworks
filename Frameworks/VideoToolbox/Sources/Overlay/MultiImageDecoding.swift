import CoreMedia
import CoreVideo
import Foundation
import VideoToolboxPrivate

private func reference(_ value: AnyObject?) -> UnsafeRawPointer? {
    value.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }
}

/// Makes a session without a callback: each decode names where its pictures go.
@available(macOS 14.0, iOS 17.0, tvOS 17.0, visionOS 1.0, *)
@available(watchOS, unavailable)
public func VTDecompressionSessionCreate(allocator: CFAllocator?, formatDescription videoFormatDescription: CMVideoFormatDescription, decoderSpecification videoDecoderSpecification: CFDictionary?, imageBufferAttributes destinationImageBufferAttributes: CFDictionary?, decompressionSessionOut: UnsafeMutablePointer<VTDecompressionSession?>) -> OSStatus {
    var made: UnsafeRawPointer?
    let status = decompressionSessionCreate(
        reference(allocator), reference(videoFormatDescription), reference(videoDecoderSpecification),
        reference(destinationImageBufferAttributes), nil, &made
    )
    decompressionSessionOut.pointee = made.map { unsafeBitCast(Unmanaged<AnyObject>.fromOpaque($0).takeRetainedValue(), to: VTDecompressionSession.self) }
    return status
}

/// Decodes a buffer's samples to a handler that takes one picture or a group of them. The
/// decoders here make no groups, so `taggedBuffers` is always nil.
@available(macOS 14.0, iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public func VTDecompressionSessionDecodeFrame(_ session: VTDecompressionSession, sampleBuffer: CMSampleBuffer, flags decodeFlags: VTDecodeFrameFlags, infoFlagsOut: UnsafeMutablePointer<VTDecodeInfoFlags>?, completionHandler: @escaping @Sendable (_ status: OSStatus, _ infoFlags: VTDecodeInfoFlags, _ imageBuffer: CVImageBuffer?, _ taggedBuffers: [CMTaggedBuffer]?, _ presentationTimeStamp: CMTime, _ presentationDuration: CMTime) -> Void) -> OSStatus {
    infoFlagsOut?.pointee = []
    return status { () throws(Status) in
        guard let session = object(reference(session), as: DecompressionSession.self) else { throw .invalidSession }
        try session.decode(sampleBuffer, flags: decodeFlags, to: .handler { status, flags, image, time, duration in
            completionHandler(status, flags, image, nil, time, duration)
        })
    }
}
