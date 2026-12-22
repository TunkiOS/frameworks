import CoreMedia
import CoreVideo
import Foundation
import VideoToolboxPrivate

/// The codec to encode with, if there is an encoder a specification allows.
func encoderCodec(width: Int32, height: Int32, codecType: UInt32, specification: [String: Any]?) throws(Status) -> EncoderCodec {
    guard width > 0, height > 0 else { throw .parameter }
    guard let codec = EncoderCodec(fourCharacterCode: codecType), PictureEncoder.isAvailable(codec) else { throw .couldNotFindVideoEncoder }
    // The encoders here are software.
    let needsHardware = specification?[kVTVideoEncoderSpecification_RequireHardwareAcceleratedVideoEncoder as String] as? NSNumber
    guard needsHardware?.boolValue != true else { throw .couldNotFindVideoEncoder }
    if let identifier = specification?[kVTVideoEncoderSpecification_EncoderID as String] as? String, identifier != codec.encoderIdentifier {
        throw .couldNotFindVideoEncoder
    }
    return codec
}

private func session(_ reference: UnsafeRawPointer?) throws(Status) -> CompressionSession {
    guard let session = object(reference, as: CompressionSession.self) else { throw .parameter }
    return session
}

/// Creates a session that encodes pictures to a codec, for the caller to release.
@c(VTCompressionSessionCreate)
public func compressionSessionCreate(
    _ allocator: UnsafeRawPointer?, _ width: Int32, _ height: Int32, _ codecType: UInt32, _ specification: UnsafeRawPointer?,
    _ sourceAttributes: UnsafeRawPointer?, _ dataAllocator: UnsafeRawPointer?,
    _ callback: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, OSStatus, UInt32, UnsafeRawPointer?) -> Void)?,
    _ callbackContext: UnsafeMutableRawPointer?, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?
) -> OSStatus {
    status { () throws(Status) in
        guard let out else { throw .parameter }
        let codec = try encoderCodec(width: width, height: height, codecType: codecType, specification: cfValue(specification) as? [String: Any])
        guard codec.takes(width: Int(width), height: Int(height)) else { throw .couldNotCreateInstance }
        out.pointee = retained(CompressionSession(
            width: Int(width), height: Int(height), codec: codec, sourceAttributes: cfValue(sourceAttributes) as? [String: Any] ?? [:],
            dataAllocator: cfValue(dataAllocator).map { unsafeDowncast($0, to: CFAllocator.self) }, callback: callback, callbackContext: callbackContext
        ))
    }
}

/// Ends a session: it encodes nothing more, and forgets the samples it holds.
@c(VTCompressionSessionInvalidate)
public func compressionSessionInvalidate(_ reference: UnsafeRawPointer?) {
    object(reference, as: CompressionSession.self)?.invalidate()
}

/// The type of compression sessions.
@c(VTCompressionSessionGetTypeID)
public func compressionSessionGetTypeID() -> UInt { CompressionSession.typeID }

/// The session's pool of pixel buffers; NULL once it's invalid. The session keeps it.
@c(VTCompressionSessionGetPixelBufferPool)
public func compressionSessionGetPixelBufferPool(_ reference: UnsafeRawPointer?) -> UnsafeRawPointer? {
    object(reference, as: CompressionSession.self)?.pixelBufferPool().map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) }
}

/// Readies a session for its first picture, which here takes nothing.
// QUIRK: an invalid session gives no error. Observed on macOS 27.0.1; the compression tests pin it.
@c(VTCompressionSessionPrepareToEncodeFrames)
public func compressionSessionPrepareToEncodeFrames(_ reference: UnsafeRawPointer?) -> OSStatus {
    status { () throws(Status) in _ = try session(reference) }
}

private func encode(
    _ reference: UnsafeRawPointer?, _ image: UnsafeRawPointer?, _ time: CMTime, _ duration: CMTime, _ options: UnsafeRawPointer?,
    _ flags: UnsafeMutablePointer<UInt32>?, _ output: CompressionSession.Output
) -> OSStatus {
    status { () throws(Status) in
        guard let image = cfValue(image), CFGetTypeID(image) == CVPixelBufferGetTypeID() else { throw .parameter }
        try session(reference).encode(
            unsafeDowncast(image, to: CVPixelBuffer.self), at: time, duration: duration, options: cfValue(options) as? [String: Any], output: output
        )
        flags?.pointee = VTEncodeInfoFlags.asynchronous.rawValue
    }
}

/// Encodes a picture, whose sample goes to the session's callback.
@c(VTCompressionSessionEncodeFrame)
public func compressionSessionEncodeFrame(
    _ reference: UnsafeRawPointer?, _ image: UnsafeRawPointer?, _ time: CMTime, _ duration: CMTime, _ options: UnsafeRawPointer?,
    _ frameContext: UnsafeMutableRawPointer?, _ flags: UnsafeMutablePointer<UInt32>?
) -> OSStatus {
    encode(reference, image, time, duration, options, flags, .callback(frameContext))
}

/// The output for a C block.
private func output(_ block: @escaping @convention(block) (OSStatus, UInt32, UnsafeRawPointer?) -> Void) -> CompressionSession.Output {
    .handler { status, flags, sample in
        block(status, flags.rawValue, sample.map { UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque()) })
    }
}

/// Encodes a picture, whose sample goes to a block.
@c(VTCompressionSessionEncodeFrameWithOutputHandler)
public func compressionSessionEncodeFrameWithOutputHandler(
    _ reference: UnsafeRawPointer?, _ image: UnsafeRawPointer?, _ time: CMTime, _ duration: CMTime, _ options: UnsafeRawPointer?,
    _ flags: UnsafeMutablePointer<UInt32>?, _ handler: (@convention(block) (OSStatus, UInt32, UnsafeRawPointer?) -> Void)?
) -> OSStatus {
    guard let handler else { return Status.parameter.rawValue }
    return encode(reference, image, time, duration, options, flags, output(handler))
}

/// Calls back the samples of the pictures up to a time, or of all for a time that is no number,
/// before it returns. Encoding goes on from a new keyframe.
@c(VTCompressionSessionCompleteFrames)
public func compressionSessionCompleteFrames(_ reference: UnsafeRawPointer?, _ time: CMTime) -> OSStatus {
    status { () throws(Status) in try session(reference).completeFrames(until: time) }
}

/// Whether two eyes' pictures can go in one HEVC stream, which no encoder here does.
@c(VTIsStereoMVHEVCEncodeSupported)
public func isStereoMVHEVCEncodeSupported() -> UInt8 { 0 }

private func encodeGroup(
    _ reference: UnsafeRawPointer?, _ group: UnsafeRawPointer?, _ flags: UnsafeMutablePointer<UInt32>?, _ output: CompressionSession.Output
) -> OSStatus {
    status { () throws(Status) in
        guard let group = cfValue(group) else { throw .parameter }
        try session(reference).encodeGroup(count: __CMTaggedBufferGroupGetCount(unsafeBitCast(group, to: __CMTaggedBufferGroup.self)), output: output)
        flags?.pointee = VTEncodeInfoFlags.asynchronous.rawValue
    }
}

/// Encodes pictures that go together. No codec here keeps them: the callback gets the error.
@c(VTCompressionSessionEncodeMultiImageFrame)
public func compressionSessionEncodeMultiImageFrame(
    _ reference: UnsafeRawPointer?, _ group: UnsafeRawPointer?, _ time: CMTime, _ duration: CMTime, _ options: UnsafeRawPointer?,
    _ frameContext: UnsafeMutableRawPointer?, _ flags: UnsafeMutablePointer<UInt32>?
) -> OSStatus {
    encodeGroup(reference, group, flags, .callback(frameContext))
}

/// Encodes pictures that go together. No codec here keeps them: the block gets the error.
@c(VTCompressionSessionEncodeMultiImageFrameWithOutputHandler)
public func compressionSessionEncodeMultiImageFrameWithOutputHandler(
    _ reference: UnsafeRawPointer?, _ group: UnsafeRawPointer?, _ time: CMTime, _ duration: CMTime, _ options: UnsafeRawPointer?,
    _ flags: UnsafeMutablePointer<UInt32>?, _ handler: (@convention(block) (OSStatus, UInt32, UnsafeRawPointer?) -> Void)?
) -> OSStatus {
    guard let handler else { return Status.parameter.rawValue }
    return encodeGroup(reference, group, flags, output(handler))
}

/// Begins a pass over the pictures, in a session with multi-pass storage.
@c(VTCompressionSessionBeginPass)
public func compressionSessionBeginPass(_ reference: UnsafeRawPointer?, _ flags: UInt32, _ reserved: UnsafeMutablePointer<UInt32>?) -> OSStatus {
    status { () throws(Status) in
        try session(reference).beginPass(isFinal: VTCompressionSessionOptionFlags(rawValue: flags).contains(.beginFinalPass))
    }
}

/// Ends a pass, and says whether another would do better.
@c(VTCompressionSessionEndPass)
public func compressionSessionEndPass(
    _ reference: UnsafeRawPointer?, _ wantsMore: UnsafeMutablePointer<UInt8>?, _ reserved: UnsafeMutablePointer<UInt32>?
) -> OSStatus {
    status { () throws(Status) in
        let isWanted = try session(reference).endPass()
        wantsMore?.pointee = isWanted ? 1 : 0
    }
}

/// Gives the times the next pass should go over, in memory the session keeps.
@c(VTCompressionSessionGetTimeRangesForNextPass)
public func compressionSessionGetTimeRangesForNextPass(
    _ reference: UnsafeRawPointer?, _ countOut: UnsafeMutablePointer<Int>?, _ rangesOut: UnsafeMutablePointer<UnsafePointer<CMTimeRange>?>?
) -> OSStatus {
    status { () throws(Status) in
        guard let countOut, let rangesOut else { throw .parameter }
        let ranges = try session(reference).timeRangesForNextPass()
        countOut.pointee = ranges.count
        rangesOut.pointee = ranges.baseAddress
    }
}
