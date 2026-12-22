import CoreFoundation
import VideoToolboxPrivate

// RAW pictures are processed by media extensions. None are looked for here, so there is never a
// session, and the functions that take one refuse whatever they are given.

/// Says that no extension processes the format.
@c(VTCopyRAWProcessorExtensionProperties)
public func copyRAWProcessorExtensionProperties(_ format: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?) -> OSStatus {
    status { () throws(Status) in
        guard format != nil, let out else { throw .parameter }
        out.pointee = nil
        throw .couldNotFindExtension
    }
}

#if os(macOS) || targetEnvironment(macCatalyst)
/// Fails, as no extension processes the format.
@c(VTRAWProcessingSessionCreate)
public func rawProcessingSessionCreate(
    _ allocator: UnsafeRawPointer?, _ format: UnsafeRawPointer?, _ outputAttributes: UnsafeRawPointer?, _ options: UnsafeRawPointer?,
    _ out: UnsafeMutablePointer<UnsafeRawPointer?>?
) -> OSStatus {
    status { () throws(Status) in
        guard format != nil, let out else { throw .parameter }
        out.pointee = nil
        throw .couldNotCreateInstance
    }
}

/// Does nothing, as there is no session to end.
@c(VTRAWProcessingSessionInvalidate)
public func rawProcessingSessionInvalidate(_ session: UnsafeRawPointer?) {}

/// The type identifier of RAW processing sessions.
@c(VTRAWProcessingSessionGetTypeID)
public func rawProcessingSessionGetTypeID() -> CFTypeID { 0x56540009 }

/// Refuses a handler for changed parameters.
@c(VTRAWProcessingSessionSetParameterChangedHandler)
public func rawProcessingSessionSetParameterChangedHandler(
    _ session: UnsafeRawPointer?, _ handler: (@convention(block) (UnsafeRawPointer?) -> Void)?
) -> OSStatus { Status.parameter.rawValue }

/// The same by the misspelled name it first had.
@c(VTRAWProcessingSessionSetParameterChangedHander)
public func rawProcessingSessionSetParameterChangedHander(
    _ session: UnsafeRawPointer?, _ handler: (@convention(block) (UnsafeRawPointer?) -> Void)?
) -> OSStatus { Status.parameter.rawValue }

/// Refuses a picture, and doesn't call the handler.
@c(VTRAWProcessingSessionProcessFrame)
public func rawProcessingSessionProcessFrame(
    _ session: UnsafeRawPointer?, _ pixelBuffer: UnsafeRawPointer?, _ options: UnsafeRawPointer?,
    _ handler: (@convention(block) (OSStatus, UnsafeRawPointer?) -> Void)?
) -> OSStatus { Status.parameter.rawValue }

/// Refuses to wait, as there is no session to wait for.
@c(VTRAWProcessingSessionCompleteFrames)
public func rawProcessingSessionCompleteFrames(_ session: UnsafeRawPointer?) -> OSStatus { Status.parameter.rawValue }

/// Refuses to copy a session's parameters.
@c(VTRAWProcessingSessionCopyProcessingParameters)
public func rawProcessingSessionCopyProcessingParameters(_ session: UnsafeRawPointer?, _ out: UnsafeMutablePointer<UnsafeRawPointer?>?) -> OSStatus {
    out?.pointee = nil
    return Status.parameter.rawValue
}

/// Refuses to change a session's parameters.
@c(VTRAWProcessingSessionSetProcessingParameters)
public func rawProcessingSessionSetProcessingParameters(_ session: UnsafeRawPointer?, _ parameters: UnsafeRawPointer?) -> OSStatus {
    Status.parameter.rawValue
}
#endif
