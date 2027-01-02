// Launch Services in the 32-bit LaunchServices on Linux: the calls that need
// no database of applications. There is none here, so no application is ever
// found for an item, a type or a URL, and none is known to accept an item.
// Where a file name's extension starts is Graphite's rule.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteFiles

/// paramErr.
private let parameterError: Int32 = -50
/// kLSApplicationNotFoundErr.
private let applicationNotFound: Int32 = -10814
/// The size of an FSRef.
private let fileReferenceSize = 80

/// Clears the two places a call gives an application back in.
private func clear(_ reference: UnsafeMutableRawPointer?, _ url: UnsafeMutablePointer<UnsafeRawPointer?>?) {
    reference?.initializeMemory(as: UInt8.self, repeating: 0, count: fileReferenceSize)
    url?.pointee = nil
}

/// LSInit: Launch Services needs no starting; does nothing.
@c(LSInit)
public func lsInit(_ flags: UInt32) -> Int32 { 0 }

/// LSTerm: does nothing.
@c(LSTerm)
public func lsTerm() -> Int32 { 0 }

/// LSGetExtensionInfo: the index of the first character of a file name's
/// extension, after its period, or kLSInvalidExtensionIndex when the name
/// has none.
@c(LSGetExtensionInfo)
public func lsGetExtensionInfo(_ length: UInt, _ name: UnsafePointer<UInt16>?, _ start: UnsafeMutablePointer<UInt>?) -> Int32 {
    // QUIRK: with no name buffer the call answers paramErr and leaves the
    // index alone, even for a length of zero; with no place for the index it
    // answers noErr. Seen by calling it on macOS 27.0.1; Tests/Load32.c
    // (extensions) holds us to it.
    guard let name else { return parameterError }
    let units = UnsafeBufferPointer(start: name, count: Int(length))
    start?.pointee = FileNameExtension.start(inName: units).map { UInt($0) } ?? UInt.max
    return 0
}

/// LSGetApplicationForItem: no application is found for the item.
@c(LSGetApplicationForItem)
public func lsGetApplicationForItem(_ item: UnsafeRawPointer?, _ roles: UInt32, _ application: UnsafeMutableRawPointer?,
                                    _ applicationURL: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    clear(application, applicationURL)
    return item == nil ? parameterError : applicationNotFound
}

/// LSGetApplicationForInfo: no application is found for the type, creator
/// and extension.
@c(LSGetApplicationForInfo)
public func lsGetApplicationForInfo(_ type: UInt32, _ creator: UInt32, _ pathExtension: UnsafeRawPointer?, _ roles: UInt32,
                                    _ application: UnsafeMutableRawPointer?,
                                    _ applicationURL: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    clear(application, applicationURL)
    return applicationNotFound
}

/// LSGetApplicationForURL: no application is found for the URL.
@c(LSGetApplicationForURL)
public func lsGetApplicationForURL(_ url: UnsafeRawPointer?, _ roles: UInt32, _ application: UnsafeMutableRawPointer?,
                                   _ applicationURL: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    clear(application, applicationURL)
    return url == nil ? parameterError : applicationNotFound
}

/// LSCopyApplicationForMIMEType: no application is found for the MIME type.
@c(LSCopyApplicationForMIMEType)
public func lsCopyApplicationForMIMEType(_ mimeType: UnsafeRawPointer?, _ roles: UInt32,
                                         _ applicationURL: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    applicationURL?.pointee = nil
    return mimeType == nil ? parameterError : applicationNotFound
}

/// LSFindApplicationForInfo: no application is found by creator, bundle
/// identifier or name. One of the three has to be given.
@c(LSFindApplicationForInfo)
public func lsFindApplicationForInfo(_ creator: UInt32, _ bundleIdentifier: UnsafeRawPointer?, _ name: UnsafeRawPointer?,
                                     _ application: UnsafeMutableRawPointer?,
                                     _ applicationURL: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    clear(application, applicationURL)
    return creator == 0 && bundleIdentifier == nil && name == nil ? parameterError : applicationNotFound
}

/// LSCopyApplicationURLsForURL: the applications that can open a URL, of
/// which none is known: no array.
@c(LSCopyApplicationURLsForURL)
public func lsCopyApplicationURLsForURL(_ url: UnsafeRawPointer?, _ roles: UInt32) -> UnsafeRawPointer? { nil }

/// LSCanRefAcceptItem: the target isn't known to accept the item.
@c(LSCanRefAcceptItem)
public func lsCanRefAcceptItem(_ item: UnsafeRawPointer?, _ target: UnsafeRawPointer?, _ roles: UInt32, _ flags: UInt32,
                               _ accepts: UnsafeMutablePointer<UInt8>?) -> Int32 {
    accepts?.pointee = 0
    return item == nil || target == nil || accepts == nil ? parameterError : 0
}

/// LSCanURLAcceptURL: the target isn't known to accept the item.
@c(LSCanURLAcceptURL)
public func lsCanURLAcceptURL(_ item: UnsafeRawPointer?, _ target: UnsafeRawPointer?, _ roles: UInt32, _ flags: UInt32,
                              _ accepts: UnsafeMutablePointer<UInt8>?) -> Int32 {
    accepts?.pointee = 0
    return item == nil || target == nil || accepts == nil ? parameterError : 0
}
#endif
