// The Translation Manager of 32-bit programs, and the strings Services name
// types by. There are no translation extensions here, so no document can be
// translated: an application opens a document as it is or not at all, and
// every translation path a program hands back is one this system never gave.
// The types an application opens by itself and the kind strings of its
// documents come from the 'open' and 'kind' resources in the files this
// program has open, which GraphiteResources reads. The two calls for
// translation extensions answer that they aren't supported.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CoreFoundation
import GraphiteCore
import GraphiteResources
import HIToolboxHeaders
import HIToolboxPrivate

private let parameterError: Int16 = -50
/// unimpErr: what the calls for translation extensions answer.
private let unimplemented: Int16 = -4
/// afpItemNotFound: no resource tells what was asked about an application.
private let itemNotFound: Int16 = -5012
/// noTranslationPathErr: the application can't open the document.
private let noTranslationPath: Int16 = -3030
/// badTranslationSpecErr: not a translation path of this system's.
private let badTranslationSpec: Int16 = -3031

// The File Manager's, for a document's type: the first four bytes of its Finder information.
@_silgen_name("FSpGetFInfo")
private func finderInformation(_ spec: UnsafeRawPointer, _ information: UnsafeMutableRawPointer) -> Int16

// MARK: An application's resources

/// The resources of a type in the files this program has open, in the Resource Manager's search order, each read
/// as `make` reads it. One that can't be read is passed over.
private func resources<Resource>(ofType type: GraphiteCore.FourCharCode, _ make: ([UInt8]) -> Resource?) -> [Resource] {
    let count = Int(HIToolboxHeaders.CountResources(type.rawValue))
    guard count > 0 else { return [] }
    return (1 ... count).compactMap { index in
        guard let handle = HIToolboxHeaders.GetIndResource(type.rawValue, Int16(truncatingIfNeeded: index)),
              let block = handle.pointee else { return nil }
        let size = max(Int(HIToolboxHeaders.GetHandleSize(handle)), 0)
        return make(Array(UnsafeRawBufferPointer(start: UnsafeRawPointer(block), count: size)))
    }
}

/// The types an application opens by itself: those of the first 'open' resource with its signature, ended by a
/// zero when there are fewer than 64. Nil when no open file has one.
private func nativeTypes(ofApplication signature: UInt32) -> [UInt32]? {
    resources(ofType: OpenResource.resourceType) { try? OpenResource(bytes: $0) }
        .first { $0.signature.rawValue == signature }?.reportedTypes.map { $0.rawValue }
}

/// GetFileTypesThatAppCanNativelyOpen: the file types an application opens without translation, from its 'open'
/// resource: up to 64 of them, with a zero after them when there are fewer. The resource is looked for in the
/// files this program has open, the first found with the signature being taken; there is no desktop database
/// to find another application's by, so the volume isn't used. afpItemNotFound, with an empty list, when there
/// is none. paramErr with nowhere to put the list.
@c(GetFileTypesThatAppCanNativelyOpen)
public func getFileTypesThatAppCanNativelyOpen(_ appVRefNumHint: Int16, _ appSignature: UInt32,
                                               _ nativeTypes: UnsafeMutablePointer<UInt32>?) -> Int16 {
    guard let nativeTypes else { return parameterError }
    guard let types = HIToolbox.nativeTypes(ofApplication: appSignature) else {
        nativeTypes.pointee = 0
        return itemNotFound
    }
    for (index, type) in types.enumerated() { nativeTypes[index] = type }
    return 0
}

/// GetDocumentKindString: the kind string of a document of a type and creator, from the creator's 'kind'
/// resource: the string listed for the type, else the application's name there with " document" after it, in at
/// most 63 bytes. The resource is looked for in the files this program has open, and only one of region 0, the
/// United States, is used, that being the system's here. afpItemNotFound, with an empty string, when none
/// names the kind. paramErr with nowhere to put the string.
@c(GetDocumentKindString)
public func getDocumentKindString(_ docVRefNum: Int16, _ docType: UInt32, _ docCreator: UInt32,
                                  _ kindString: UnsafeMutablePointer<UInt8>?) -> Int16 {
    guard let kindString else { return parameterError }
    kindString.pointee = 0
    let kinds = resources(ofType: KindResource.resourceType) { try? KindResource(bytes: $0) }
        .filter { $0.signature.rawValue == docCreator && $0.region == 0 }
    guard let string = kinds.lazy.compactMap({ $0.kindString(fileType: GraphiteCore.FourCharCode(rawValue: docType)) }).first else {
        return itemNotFound
    }
    for (index, byte) in string.lengthPrefixed.enumerated() { kindString[index] = byte }
    return 0
}

// MARK: Opening a document

/// CanDocBeOpened: whether an application that opens some types of file as they are can open a document. noErr
/// with domNative for a document of one of those types, or domWildcard where the list has '****'; else
/// noTranslationPathErr with domCannot, there being nothing to translate it, whether or not translation was
/// asked for. The list ends at its first zero. With no list the application's own is used, as
/// GetFileTypesThatAppCanNativelyOpen gives it, and afpItemNotFound answered when it has none. paramErr with no document or nowhere to put the method, and the
/// File Manager's error for a document that can't be read.
@c(CanDocBeOpened)
public func canDocBeOpened(_ targetDocument: UnsafePointer<FSSpec>?, _ appVRefNumHint: Int16, _ appSignature: UInt32,
                           _ nativeTypes: UnsafePointer<UInt32>?, _ onlyNative: UInt8, _ howToOpen: UnsafeMutablePointer<Int16>?,
                           _ howToTranslate: UnsafeMutablePointer<FileTranslationSpec>?) -> Int16 {
    guard let targetDocument, let howToOpen else { return parameterError }
    howToOpen.pointee = DocumentOpenMethod.cannot.rawValue
    let given: [UInt32]
    if let nativeTypes {
        given = Array(UnsafeBufferPointer(start: nativeTypes, count: 64))
    } else if let own = HIToolbox.nativeTypes(ofApplication: appSignature) {
        given = own
    } else {
        return itemNotFound
    }
    var information = [UInt32](repeating: 0, count: 4)
    let status = finderInformation(targetDocument, &information)
    guard status == 0 else { return status }
    // The type is the four characters in the order they are written, which is the value's own on either byte order.
    let type = information.withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) }
    let listed = DocumentOpenMethod.types(upToZero: given)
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
