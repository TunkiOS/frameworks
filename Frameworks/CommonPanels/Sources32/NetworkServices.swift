// NSL.h in the 32-bit CommonPanels on Linux: the dialog that lets the user
// pick a service found on the network, by its URL. There is no dialog to
// show and nothing looks for services, so a choice ends as if the user
// cancelled it, with no URL.
#if !canImport(Darwin) && !_pointerBitWidth(_64)

/// userCanceledErr.
private let userCanceled: Int32 = -128
/// kNSLErrNullPtrError.
private let nullPointer: Int32 = -4176
/// kNSLNotImplementedYet.
private let notImplementedYet: Int16 = -4175
/// The size of an NSLDialogOptions, its fields two bytes apart at the
/// least: a version, the flags, and four strings of 256 bytes.
private let optionsSize = 2 + 4 + 4 * 256

/// A dialog's filter: a URL and the string to show for it, and whether to show it.
private typealias URLFilter = @convention(c) (UnsafeMutablePointer<CChar>?, UnsafeMutablePointer<UInt8>?) -> UInt8
/// A dialog's event procedure: an event and the program's context.
private typealias DialogEvent = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void

/// NSLGetDefaultDialogOptions: clears the options, which is the default
/// flags and the default for each string; kNSLErrNullPtrError with none.
@c(NSLGetDefaultDialogOptions)
public func nslGetDefaultDialogOptions(_ options: UnsafeMutableRawPointer?) -> Int32 {
    guard let options else { return nullPointer }
    options.initializeMemory(as: UInt8.self, repeating: 0, count: optionsSize)
    return 0
}

/// NSLStandardGetURL: userCanceledErr, with no URL given back and neither
/// procedure called; kNSLErrNullPtrError with no place for the URL.
@c(NSLStandardGetURL)
public func nslStandardGetURL(_ options: UnsafeMutableRawPointer?, _ eventProcedure: UnsafeMutableRawPointer?,
                              _ context: UnsafeMutableRawPointer?, _ filter: UnsafeMutableRawPointer?,
                              _ serviceTypes: UnsafeMutablePointer<CChar>?,
                              _ selectedURL: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?) -> Int32 {
    guard let selectedURL else { return nullPointer }
    selectedURL.pointee = nil
    return userCanceled
}

/// NSLFreeURL: NULL. No URL is ever given by the dialog, so none is freed.
@c(NSLFreeURL)
public func nslFreeURL(_ url: UnsafeMutablePointer<CChar>?) -> UnsafeMutablePointer<CChar>? { nil }

/// NSLSaveURLAliasToFolder: kNSLErrNullPtrError with no URL or name, and
/// otherwise kNSLNotImplementedYet: the file it would make isn't written.
@c(NSLSaveURLAliasToFolder)
public func nslSaveURLAliasToFolder(_ folder: UInt32, _ url: UnsafePointer<CChar>?, _ name: UnsafePointer<CChar>?) -> Int16 {
    url == nil || name == nil ? Int16(nullPointer) : notImplementedYet
}

/// NewNSLURLFilterUPP: the procedure itself.
@c(NewNSLURLFilterUPP)
public func newNSLURLFilterUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// NewNSLEventUPP: the procedure itself.
@c(NewNSLEventUPP)
public func newNSLEventUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// DisposeNSLURLFilterUPP: nothing to free.
@c(DisposeNSLURLFilterUPP)
public func disposeNSLURLFilterUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// DisposeNSLEventUPP: nothing to free.
@c(DisposeNSLEventUPP)
public func disposeNSLEventUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// InvokeNSLURLFilterUPP: calls the procedure; false with none.
@c(InvokeNSLURLFilterUPP)
public func invokeNSLURLFilterUPP(_ url: UnsafeMutablePointer<CChar>?, _ displayString: UnsafeMutablePointer<UInt8>?,
                                  _ userUPP: UnsafeMutableRawPointer?) -> UInt8 {
    userUPP.map { unsafeBitCast($0, to: URLFilter.self)(url, displayString) } ?? 0
}

/// InvokeNSLEventUPP: calls the procedure.
@c(InvokeNSLEventUPP)
public func invokeNSLEventUPP(_ event: UnsafeMutableRawPointer?, _ context: UnsafeMutableRawPointer?, _ userUPP: UnsafeMutableRawPointer?) {
    userUPP.map { unsafeBitCast($0, to: DialogEvent.self)(event, context) }
}
#endif
