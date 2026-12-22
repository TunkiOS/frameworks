import CoreMedia
import CoreVideo
import Foundation
import VideoToolboxPrivate

// The arguments are the header's, with Core Foundation references, blocks and structures' addresses
// as raw pointers, and flags as the integers they are.

private func decompressionSession(_ reference: UnsafeRawPointer?) throws(Status) -> DecompressionSession {
    guard reference != nil else { throw .parameter }
    // QUIRK: an object of another type gives the error of an invalidated session, not of a NULL one.
    // Observed by passing a CFString on macOS 27.0.1; the public tests' runDecompressionArgumentTests pins it.
    guard let session = object(reference, as: DecompressionSession.self) else { throw .invalidSession }
    return session
}

private func sample(_ reference: UnsafeRawPointer?) throws(Status) -> CMSampleBuffer {
    guard let value = cfValue(reference), CFGetTypeID(value) == CMSampleBufferGetTypeID() else { throw .parameter }
    return value as! CMSampleBuffer
}

/// A block argument, copied so that it can be called after the function returns.
private func block<Block>(_ reference: UnsafeRawPointer?, as type: Block.Type) throws(Status) -> Block {
    guard let copy = (cfValue(reference) as? NSObject)?.copy() else { throw .parameter }
    return unsafeBitCast(copy as AnyObject, to: type)
}

private func decode(
    _ session: UnsafeRawPointer?, _ sampleBuffer: UnsafeRawPointer?, _ flags: UInt32, _ infoFlagsOut: UnsafeMutablePointer<UInt32>?,
    _ receiver: () throws(Status) -> DecompressionSession.Receiver
) -> OSStatus {
    // What becomes of a decode is told with its picture; nothing is dropped before the function returns.
    infoFlagsOut?.pointee = 0
    return status { () throws(Status) in
        let session = try decompressionSession(session)
        try session.decode(sample(sampleBuffer), flags: VTDecodeFrameFlags(rawValue: flags), to: receiver())
    }
}

/// Makes a session that decodes video of a format; with no callback, each decode names a handler.
@c(VTDecompressionSessionCreate)
public func decompressionSessionCreate(
    _ allocator: UnsafeRawPointer?, _ formatDescription: UnsafeRawPointer?, _ decoderSpecification: UnsafeRawPointer?,
    _ imageBufferAttributes: UnsafeRawPointer?, _ outputCallback: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?
) -> OSStatus {
    status { () throws(Status) in
        guard let out, let value = cfValue(formatDescription), CFGetTypeID(value) == CMFormatDescriptionGetTypeID() else { throw .parameter }
        out.pointee = nil
        let description = value as! CMFormatDescription
        let specification = cfValue(decoderSpecification) as? [String: Any] ?? [:]
        // Every decoder here is a software one.
        guard CMFormatDescriptionGetMediaType(description) == kCMMediaType_Video,
              specification[kVTVideoDecoderSpecification_RequireHardwareAcceleratedVideoDecoder as String] as? Bool != true,
              specification[kVTVideoDecoderSpecification_RequiredDecoderGPURegistryID as String] == nil
        else { throw .couldNotFindVideoDecoder }
        out.pointee = retained(try DecompressionSession(
            format: CodedVideoFormat(description), bufferAttributes: cfValue(imageBufferAttributes) as? [String: Any] ?? [:],
            callback: outputCallback?.load(as: VTDecompressionOutputCallbackRecord.self)
        ))
    }
}

/// Ends a session: it decodes nothing more, and calls nobody.
@c(VTDecompressionSessionInvalidate)
public func decompressionSessionInvalidate(_ session: UnsafeRawPointer?) {
    object(session, as: DecompressionSession.self)?.invalidate()
}

/// The type identifier of decompression sessions.
@c(VTDecompressionSessionGetTypeID)
public func decompressionSessionGetTypeID() -> CFTypeID {
    DecompressionSession.typeID
}

/// Decodes a buffer's samples to the session's callback, which gets `frameRefCon` with each.
@c(VTDecompressionSessionDecodeFrame)
public func decompressionSessionDecodeFrame(
    _ session: UnsafeRawPointer?, _ sampleBuffer: UnsafeRawPointer?, _ flags: UInt32, _ frameRefCon: UnsafeMutableRawPointer?,
    _ infoFlagsOut: UnsafeMutablePointer<UInt32>?
) -> OSStatus {
    decode(session, sampleBuffer, flags, infoFlagsOut) { .callback(frameRefCon: frameRefCon) }
}

/// Decodes a buffer's samples to the session's callback. The options are for analyzing RAW and
/// other content, which the decoders here don't do.
@c(VTDecompressionSessionDecodeFrameWithOptions)
public func decompressionSessionDecodeFrameWithOptions(
    _ session: UnsafeRawPointer?, _ sampleBuffer: UnsafeRawPointer?, _ flags: UInt32, _ options: UnsafeRawPointer?,
    _ frameRefCon: UnsafeMutableRawPointer?, _ infoFlagsOut: UnsafeMutablePointer<UInt32>?
) -> OSStatus {
    decode(session, sampleBuffer, flags, infoFlagsOut) { .callback(frameRefCon: frameRefCon) }
}

/// Decodes a buffer's samples to a handler, in a session made without a callback.
@c(VTDecompressionSessionDecodeFrameWithOutputHandler)
public func decompressionSessionDecodeFrameWithOutputHandler(
    _ session: UnsafeRawPointer?, _ sampleBuffer: UnsafeRawPointer?, _ flags: UInt32, _ infoFlagsOut: UnsafeMutablePointer<UInt32>?,
    _ handler: UnsafeRawPointer?
) -> OSStatus {
    decode(session, sampleBuffer, flags, infoFlagsOut) { () throws(Status) in
        .handler(try block(handler, as: (@convention(block) (OSStatus, VTDecodeInfoFlags, CVImageBuffer?, CMTime, CMTime) -> Void).self))
    }
}

/// Decodes a buffer's samples to a handler. The options change nothing, as above.
@c(VTDecompressionSessionDecodeFrameWithOptionsAndOutputHandler)
public func decompressionSessionDecodeFrameWithOptionsAndOutputHandler(
    _ session: UnsafeRawPointer?, _ sampleBuffer: UnsafeRawPointer?, _ flags: UInt32, _ options: UnsafeRawPointer?,
    _ infoFlagsOut: UnsafeMutablePointer<UInt32>?, _ handler: UnsafeRawPointer?
) -> OSStatus {
    decompressionSessionDecodeFrameWithOutputHandler(session, sampleBuffer, flags, infoFlagsOut, handler)
}

/// Decodes a buffer's samples to a handler that also takes groups of pictures. The decoders here
/// make one picture of each sample, so it never gets a group.
@c(VTDecompressionSessionDecodeFrameWithMultiImageCapableOutputHandler)
public func decompressionSessionDecodeFrameWithMultiImageCapableOutputHandler(
    _ session: UnsafeRawPointer?, _ sampleBuffer: UnsafeRawPointer?, _ flags: UInt32, _ infoFlagsOut: UnsafeMutablePointer<UInt32>?,
    _ handler: UnsafeRawPointer?
) -> OSStatus {
    decode(session, sampleBuffer, flags, infoFlagsOut) { () throws(Status) in
        let handler = try block(
            handler, as: (@convention(block) (OSStatus, VTDecodeInfoFlags, CVImageBuffer?, UnsafeRawPointer?, CMTime, CMTime) -> Void).self
        )
        return .handler { status, flags, image, time, duration in handler(status, flags, image, nil, time, duration) }
    }
}

/// Takes a callback for groups of pictures. No decoder here makes one, so it's never called;
/// single pictures go to the session's own callback.
@c(VTDecompressionSessionSetMultiImageCallback)
public func decompressionSessionSetMultiImageCallback(
    _ session: UnsafeRawPointer?, _ callback: UnsafeRawPointer?, _ refCon: UnsafeMutableRawPointer?
) -> OSStatus {
    status { () throws(Status) in
        // QUIRK: it takes a callback in an invalidated session too, and calls a NULL session invalid.
        // Observed by trying both on macOS 27.0.1; the public tests' runDecompressionArgumentTests pins it.
        guard object(session, as: DecompressionSession.self) != nil else { throw .invalidSession }
        guard callback != nil else { throw .parameter }
    }
}

/// Has the decoder give the pictures it holds back, and waits for them.
@c(VTDecompressionSessionFinishDelayedFrames)
public func decompressionSessionFinishDelayedFrames(_ session: UnsafeRawPointer?) -> OSStatus {
    status { () throws(Status) in try decompressionSession(session).finish() }
}

/// Waits until every decode so far has called back.
@c(VTDecompressionSessionWaitForAsynchronousFrames)
public func decompressionSessionWaitForAsynchronousFrames(_ session: UnsafeRawPointer?) -> OSStatus {
    status { () throws(Status) in try decompressionSession(session).finish() }
}

/// Whether the session can go on to samples of another format.
@c(VTDecompressionSessionCanAcceptFormatDescription)
public func decompressionSessionCanAcceptFormatDescription(_ session: UnsafeRawPointer?, _ formatDescription: UnsafeRawPointer?) -> UInt8 {
    guard let session = object(session, as: DecompressionSession.self), let value = cfValue(formatDescription),
          CFGetTypeID(value) == CMFormatDescriptionGetTypeID() else { return 0 }
    return session.accepts(value as! CMFormatDescription) ? 1 : 0
}

/// Makes a black picture like those the session gives.
@c(VTDecompressionSessionCopyBlackPixelBuffer)
public func decompressionSessionCopyBlackPixelBuffer(_ session: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?) -> OSStatus {
    status { () throws(Status) in
        guard let out else { throw .parameter }
        out.pointee = retained(try decompressionSession(session).blackBuffer())
    }
}

/// Whether hardware decodes a codec: none does here, where decoders are software.
@c(VTIsHardwareDecodeSupported)
public func isHardwareDecodeSupported(_ codec: UInt32) -> UInt8 {
    0
}

/// Whether both eyes' pictures are decoded from one HEVC stream: they aren't, only the base layer.
@c(VTIsStereoMVHEVCDecodeSupported)
public func isStereoMVHEVCDecodeSupported() -> UInt8 {
    0
}
