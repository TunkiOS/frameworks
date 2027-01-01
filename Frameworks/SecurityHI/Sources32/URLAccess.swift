// URLAccess.h in the 32-bit SecurityHI on Linux, where the URL Access Manager
// isn't there to transfer anything: URLGetURLAccessVersion answers
// kURLAccessNotAvailableError, which is how a program learns that, and so do
// the calls that would begin with a URL. No URL reference can be made, so a
// call that takes one answers kURLInvalidURLReferenceError. What a call
// would give back is cleared first.
#if !canImport(Darwin) && !_pointerBitWidth(_64)

/// kURLAccessNotAvailableError.
private let notAvailable: Int32 = -30787
/// kURLInvalidURLReferenceError.
private let invalidReference: Int32 = -30770

/// URLGetURLAccessVersion: kURLAccessNotAvailableError, with nothing given back.
@c(URLGetURLAccessVersion)
public func urlGetURLAccessVersion(_ returnVers: UnsafeMutableRawPointer?) -> Int32 {
    returnVers?.storeBytes(of: 0, as: UInt32.self)
    return notAvailable
}

/// URLSimpleDownload: kURLAccessNotAvailableError.
@c(URLSimpleDownload)
public func urlSimpleDownload(_ url: UnsafeRawPointer?, _ destination: UnsafeMutableRawPointer?, _ destinationHandle: UnsafeMutableRawPointer?,
        _ openFlags: UInt32, _ eventProc: UnsafeMutableRawPointer?, _ userContext: UnsafeMutableRawPointer?) -> Int32 { notAvailable }

/// URLDownload: kURLInvalidURLReferenceError.
@c(URLDownload)
public func urlDownload(_ urlRef: UnsafeMutableRawPointer?, _ destination: UnsafeMutableRawPointer?, _ destinationHandle: UnsafeMutableRawPointer?,
        _ openFlags: UInt32, _ eventProc: UnsafeMutableRawPointer?, _ userContext: UnsafeMutableRawPointer?) -> Int32 { invalidReference }

/// URLSimpleUpload: kURLAccessNotAvailableError.
@c(URLSimpleUpload)
public func urlSimpleUpload(_ url: UnsafeRawPointer?, _ source: UnsafeRawPointer?, _ openFlags: UInt32,
        _ eventProc: UnsafeMutableRawPointer?, _ userContext: UnsafeMutableRawPointer?) -> Int32 { notAvailable }

/// URLUpload: kURLInvalidURLReferenceError.
@c(URLUpload)
public func urlUpload(_ urlRef: UnsafeMutableRawPointer?, _ source: UnsafeRawPointer?, _ openFlags: UInt32,
        _ eventProc: UnsafeMutableRawPointer?, _ userContext: UnsafeMutableRawPointer?) -> Int32 { invalidReference }

/// URLNewReference: kURLAccessNotAvailableError, with nothing given back.
@c(URLNewReference)
public func urlNewReference(_ url: UnsafeRawPointer?, _ urlRef: UnsafeMutableRawPointer?) -> Int32 {
    urlRef?.storeBytes(of: 0, as: UInt.self)
    return notAvailable
}

/// URLDisposeReference: kURLInvalidURLReferenceError.
@c(URLDisposeReference)
public func urlDisposeReference(_ urlRef: UnsafeMutableRawPointer?) -> Int32 { invalidReference }

/// URLOpen: kURLInvalidURLReferenceError.
@c(URLOpen)
public func urlOpen(_ urlRef: UnsafeMutableRawPointer?, _ fileSpec: UnsafeMutableRawPointer?, _ openFlags: UInt32,
        _ notifyProc: UnsafeMutableRawPointer?, _ eventRegister: UInt32, _ userContext: UnsafeMutableRawPointer?) -> Int32 { invalidReference }

/// URLAbort: kURLInvalidURLReferenceError.
@c(URLAbort)
public func urlAbort(_ urlRef: UnsafeMutableRawPointer?) -> Int32 { invalidReference }

/// URLGetDataAvailable: kURLInvalidURLReferenceError, with nothing given back.
@c(URLGetDataAvailable)
public func urlGetDataAvailable(_ urlRef: UnsafeMutableRawPointer?, _ dataSize: UnsafeMutableRawPointer?) -> Int32 {
    dataSize?.storeBytes(of: 0, as: Int.self)
    return invalidReference
}

/// URLGetBuffer: kURLInvalidURLReferenceError, with nothing given back.
@c(URLGetBuffer)
public func urlGetBuffer(_ urlRef: UnsafeMutableRawPointer?, _ buffer: UnsafeMutableRawPointer?, _ bufferSize: UnsafeMutableRawPointer?) -> Int32 {
    buffer?.storeBytes(of: 0, as: UInt.self)
    bufferSize?.storeBytes(of: 0, as: Int.self)
    return invalidReference
}

/// URLReleaseBuffer: kURLInvalidURLReferenceError.
@c(URLReleaseBuffer)
public func urlReleaseBuffer(_ urlRef: UnsafeMutableRawPointer?, _ buffer: UnsafeMutableRawPointer?) -> Int32 { invalidReference }

/// URLGetProperty: kURLInvalidURLReferenceError.
@c(URLGetProperty)
public func urlGetProperty(_ urlRef: UnsafeMutableRawPointer?, _ property: UnsafeRawPointer?,
        _ propertyBuffer: UnsafeMutableRawPointer?, _ bufferSize: Int) -> Int32 { invalidReference }

/// URLGetPropertySize: kURLInvalidURLReferenceError, with nothing given back.
@c(URLGetPropertySize)
public func urlGetPropertySize(_ urlRef: UnsafeMutableRawPointer?, _ property: UnsafeRawPointer?, _ propertySize: UnsafeMutableRawPointer?) -> Int32 {
    propertySize?.storeBytes(of: 0, as: Int.self)
    return invalidReference
}

/// URLSetProperty: kURLInvalidURLReferenceError.
@c(URLSetProperty)
public func urlSetProperty(_ urlRef: UnsafeMutableRawPointer?, _ property: UnsafeRawPointer?,
        _ propertyBuffer: UnsafeMutableRawPointer?, _ bufferSize: Int) -> Int32 { invalidReference }

/// URLGetCurrentState: kURLInvalidURLReferenceError, with nothing given back.
@c(URLGetCurrentState)
public func urlGetCurrentState(_ urlRef: UnsafeMutableRawPointer?, _ state: UnsafeMutableRawPointer?) -> Int32 {
    state?.storeBytes(of: 0, as: UInt32.self)
    return invalidReference
}

/// URLGetError: kURLInvalidURLReferenceError, with nothing given back.
@c(URLGetError)
public func urlGetError(_ urlRef: UnsafeMutableRawPointer?, _ urlError: UnsafeMutableRawPointer?) -> Int32 {
    urlError?.storeBytes(of: 0, as: Int32.self)
    return invalidReference
}

/// URLIdle: kURLAccessNotAvailableError.
@c(URLIdle)
public func urlIdle() -> Int32 { notAvailable }

/// URLGetFileInfo: kURLAccessNotAvailableError, with nothing given back.
@c(URLGetFileInfo)
public func urlGetFileInfo(_ fName: UnsafeMutableRawPointer?, _ fType: UnsafeMutableRawPointer?, _ fCreator: UnsafeMutableRawPointer?) -> Int32 {
    fType?.storeBytes(of: 0, as: UInt32.self)
    fCreator?.storeBytes(of: 0, as: UInt32.self)
    return notAvailable
}

// MARK: Universal procedure pointers, each of which is its procedure

/// A notification procedure: the program's context, the event, and what it is about.
private typealias Notify = @convention(c) (UnsafeMutableRawPointer?, UInt32, UnsafeMutableRawPointer?) -> Int32
/// A system event procedure: the program's context and an event.
private typealias SystemEvent = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int32
private let parameterError: Int32 = -50

/// NewURLNotifyUPP: the procedure itself.
@c(NewURLNotifyUPP)
public func newURLNotifyUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// NewURLSystemEventUPP: the procedure itself.
@c(NewURLSystemEventUPP)
public func newURLSystemEventUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// DisposeURLNotifyUPP: nothing to free.
@c(DisposeURLNotifyUPP)
public func disposeURLNotifyUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// DisposeURLSystemEventUPP: nothing to free.
@c(DisposeURLSystemEventUPP)
public func disposeURLSystemEventUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// InvokeURLNotifyUPP: calls the procedure and gives its result; paramErr with none.
@c(InvokeURLNotifyUPP)
public func invokeURLNotifyUPP(_ userContext: UnsafeMutableRawPointer?, _ event: UInt32, _ callbackInfo: UnsafeMutableRawPointer?,
                               _ userUPP: UnsafeMutableRawPointer?) -> Int32 {
    userUPP.map { unsafeBitCast($0, to: Notify.self)(userContext, event, callbackInfo) } ?? parameterError
}

/// InvokeURLSystemEventUPP: calls the procedure and gives its result; paramErr with none.
@c(InvokeURLSystemEventUPP)
public func invokeURLSystemEventUPP(_ userContext: UnsafeMutableRawPointer?, _ event: UnsafeMutableRawPointer?,
                                    _ userUPP: UnsafeMutableRawPointer?) -> Int32 {
    userUPP.map { unsafeBitCast($0, to: SystemEvent.self)(userContext, event) } ?? parameterError
}
#endif
