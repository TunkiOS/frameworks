import CoreFoundation
import VideoToolboxPrivate

// Nothing here makes Dolby Vision's metadata, so there is never a session: creating one says so,
// rather than a session that attaches nothing.

/// The type identifier of HDR metadata sessions.
@c(VTHDRPerFrameMetadataGenerationSessionGetTypeID)
public func hdrMetadataSessionGetTypeID() -> CFTypeID { 0x56540007 }

/// Fails: for a frame rate that isn't positive as a wrong parameter, and otherwise because there is no generator.
@c(VTHDRPerFrameMetadataGenerationSessionCreate)
public func hdrMetadataSessionCreate(
    _ allocator: UnsafeRawPointer?, _ framesPerSecond: Float, _ options: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?
) -> OSStatus {
    status { () throws(Status) in
        guard let out else { throw .parameter }
        out.pointee = nil
        try checkHDRMetadataSession(framesPerSecond: framesPerSecond)
    }
}

/// Fails, as no session can be passed to it.
@c(VTHDRPerFrameMetadataGenerationSessionAttachMetadata)
public func hdrMetadataSessionAttachMetadata(_ session: UnsafeRawPointer?, _ pixelBuffer: UnsafeRawPointer?, _ sceneChange: UInt8) -> OSStatus {
    Status.parameter.rawValue
}

/// Why a session can't be made.
func checkHDRMetadataSession(framesPerSecond: Float) throws(Status) {
    throw framesPerSecond > 0 ? .couldNotCreateInstance : .parameter
}
