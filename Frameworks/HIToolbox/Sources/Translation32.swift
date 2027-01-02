// The Translation Manager of 32-bit programs, and the strings Services name
// types by. There are no translation extensions here, so no document can be
// translated: an application opens a document as it is or not at all, and
// every translation path a program hands back is one this system never gave.
// The two calls that need an application's own resources, to list the types
// it opens and to name a document's kind, are not written. The two calls for
// translation extensions answer that they aren't supported.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CoreFoundation
import GraphiteCore
import HIToolboxHeaders
import HIToolboxPrivate

private let parameterError: Int16 = -50
/// unimpErr: what GetFileTypesThatAppCanNativelyOpen, which would give the default list, answers, and the calls
/// for translation extensions.
private let unimplemented: Int16 = -4
/// noTranslationPathErr: the application can't open the document.
private let noTranslationPath: Int16 = -3030
/// badTranslationSpecErr: not a translation path of this system's.
private let badTranslationSpec: Int16 = -3031

// The File Manager's, for a document's type: the first four bytes of its Finder information.
@_silgen_name("FSpGetFInfo")
private func finderInformation(_ spec: UnsafeRawPointer, _ information: UnsafeMutableRawPointer) -> Int16

/// CanDocBeOpened: whether an application that opens some types of file as they are can open a document. noErr
/// with domNative for a document of one of those types, or domWildcard where the list has '****'; else
/// noTranslationPathErr with domCannot, there being nothing to translate it, whether or not translation was
/// asked for. The list ends at its first zero. With no list the default one is the application's own, which
/// isn't read here, so that answers unimpErr. paramErr with no document or nowhere to put the method, and the
/// File Manager's error for a document that can't be read.
@c(CanDocBeOpened)
public func canDocBeOpened(_ targetDocument: UnsafePointer<FSSpec>?, _ appVRefNumHint: Int16, _ appSignature: UInt32,
                           _ nativeTypes: UnsafePointer<UInt32>?, _ onlyNative: UInt8, _ howToOpen: UnsafeMutablePointer<Int16>?,
                           _ howToTranslate: UnsafeMutablePointer<FileTranslationSpec>?) -> Int16 {
    guard let targetDocument, let howToOpen else { return parameterError }
    howToOpen.pointee = DocumentOpenMethod.cannot.rawValue
    guard let nativeTypes else { return unimplemented }
    var information = [UInt32](repeating: 0, count: 4)
    let status = finderInformation(targetDocument, &information)
    guard status == 0 else { return status }
    // The type is the four characters in the order they are written, which is the value's own on either byte order.
    let type = information.withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) }
    let listed = DocumentOpenMethod.types(upToZero: UnsafeBufferPointer(start: nativeTypes, count: 64))
    let method = DocumentOpenMethod.method(forType: type, nativeTypes: listed)
    howToOpen.pointee = method.rawValue
    return method == .cannot ? noTranslationPath : 0
}

/// ExtendFileTypeList: the types that can be translated into one of a list's, of which there are none: the count
/// comes back as 0 and the buffer is left alone. paramErr with nowhere to put the count.
@c(ExtendFileTypeList)
public func extendFileTypeList(_ originalTypeList: UnsafePointer<UInt32>?, _ numberOriginalTypes: Int16,
                               _ extendedTypeList: UnsafeMutablePointer<UInt32>?, _ numberExtendedTypes: UnsafeMutablePointer<Int16>?) -> Int16 {
    guard let numberExtendedTypes else { return parameterError }
    numberExtendedTypes.pointee = 0
    return 0
}

/// GetPathFromTranslationDialog: the dialog that picks a translation would have nothing to list, so none is
/// shown: noTranslationPathErr, with domCannot as the method.
@c(GetPathFromTranslationDialog)
public func getPathFromTranslationDialog(_ theDocument: UnsafePointer<FSSpec>?, _ theApplication: UnsafePointer<FSSpec>?,
                                         _ typeList: UnsafeMutablePointer<UInt32>?, _ howToOpen: UnsafeMutablePointer<Int16>?,
                                         _ howToTranslate: UnsafeMutablePointer<FileTranslationSpec>?) -> Int16 {
    howToOpen?.pointee = DocumentOpenMethod.cannot.rawValue
    return noTranslationPath
}

/// TranslateFile: translates a document along a path CanDocBeOpened or GetFileTranslationPaths gave. Neither
/// gives one here, so every path is answered badTranslationSpecErr and no file is made. paramErr with a
/// document, a destination or a path missing.
@c(TranslateFile)
public func translateFile(_ sourceDocument: UnsafePointer<FSSpec>?, _ destinationDocument: UnsafePointer<FSSpec>?,
                          _ howToTranslate: UnsafePointer<FileTranslationSpec>?) -> Int16 {
    guard sourceDocument != nil, destinationDocument != nil, howToTranslate != nil else { return parameterError }
    return badTranslationSpec
}

/// TranslateScrap: translates data a function supplies into another format. Nothing translates to any format
/// here: noTranslationPathErr, with the function not called and the handle as it was.
@c(TranslateScrap)
public func translateScrap(_ sourceDataGetter: UnsafeMutableRawPointer?, _ sourceDataGetterRefCon: UnsafeMutableRawPointer?,
                           _ destinationFormat: UInt32, _ destinationData: UnsafeMutableRawPointer?, _ progressDialogID: Int16) -> Int16 {
    noTranslationPath
}

/// GetTranslationExtensionName: the name of the extension behind a translation path. No path is this system's:
/// badTranslationSpecErr, with an empty name. paramErr with no path.
@c(GetTranslationExtensionName)
public func getTranslationExtensionName(_ translationMethod: UnsafePointer<FileTranslationSpec>?,
                                        _ extensionName: UnsafeMutablePointer<UInt8>?) -> Int16 {
    guard translationMethod != nil else { return parameterError }
    extensionName?.pointee = 0
    return badTranslationSpec
}

/// GetFileTranslationPaths: there are none.
@c(GetFileTranslationPaths)
public func getFileTranslationPaths(_ document: UnsafePointer<FSSpec>?, _ type: UInt32, _ limit: UInt16,
                                    _ results: FileTranslationSpecArrayPtr?) -> Int16 { 0 }

// MARK: For translation extensions

// The reference says of TranslationExtensions.h's two calls that Carbon is for applications, not extensions, and
// doesn't support them. A translation reference number is one the Translation Manager passes to an extension it
// calls, and it calls none here.

/// SetTranslationAdvertisement: a picture for the top of the progress dialog box. Not supported: unimpErr, with
/// the picture left the caller's.
@c(SetTranslationAdvertisement)
public func setTranslationAdvertisement(_ refNum: Int, _ advertisement: UnsafeMutableRawPointer?) -> Int16 { unimplemented }

/// UpdateTranslationProgress: how far a translation has got, for the progress dialog box. Not supported:
/// unimpErr, and nobody cancelled.
@c(UpdateTranslationProgress)
public func updateTranslationProgress(_ refNum: Int, _ percentDone: Int16, _ canceled: UnsafeMutablePointer<UInt8>?) -> Int16 {
    canceled?.pointee = 0
    return unimplemented
}

/// CreateTypeStringWithOSType: the type's characters, in Mac Roman.
@c(CreateTypeStringWithOSType)
public func createTypeStringWithOSType(_ type: UInt32) -> UnsafeRawPointer? {
    let bytes = withUnsafeBytes(of: type.bigEndian) { Array($0) }
    guard let made = CFStringCreateWithBytes(nil, bytes, 4, 0, false) else { return nil }   // kCFStringEncodingMacRoman
    return UnsafeRawPointer(Unmanaged.passRetained(made).toOpaque())
}
#endif
