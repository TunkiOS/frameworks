// What Launch Services tells of an item in the 32-bit LaunchServices on
// Linux: the name to show for it, its kind, and the record of LSCopyItemInfo. Graphite's
// LaunchItem has the rules, which go by the item's name and whether it is a
// file, a folder or a symbolic link, and by the Finder flag that hides an
// extension, which CarbonCore keeps. No file type or creator is read, and no
// display name is localized.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CoreFoundation
import Foundation
import GraphiteFiles

private let parameterError: Int32 = -50
private let fileNotFound: Int32 = -43
/// kLSNotAnApplicationErr.
private let notAnApplication: Int32 = -10811
/// kLSRequestExtension.
private let requestExtension: UInt32 = 0x1
/// kLSItemInfoIsVolume.
private let volumeFlag: UInt32 = 0x1000
/// The size of an LSItemInfoRecord: flags, file type, creator, extension,
/// icon file name and kind, four bytes each.
private let recordSize = 24

// CarbonCore's.
@_silgen_name("FSRefMakePath")
private func makePath(_ ref: UnsafeRawPointer?, _ path: UnsafeMutablePointer<UInt8>?, _ size: UInt32) -> Int32
@_silgen_name("FSPathMakeRef")
private func makeReference(_ path: UnsafePointer<CChar>?, _ ref: UnsafeMutableRawPointer?, _ isDirectory: UnsafeMutablePointer<UInt8>?) -> Int32
@_silgen_name("FSGetCatalogInfo")
private func getCatalogInfo(_ ref: UnsafeRawPointer?, _ which: UInt32, _ info: UnsafeMutableRawPointer?, _ name: UnsafeMutableRawPointer?,
                            _ spec: UnsafeMutableRawPointer?, _ parent: UnsafeMutableRawPointer?) -> Int16
@_silgen_name("FSSetCatalogInfo")
private func setCatalogInfo(_ ref: UnsafeRawPointer?, _ which: UInt32, _ info: UnsafeRawPointer?) -> Int16

/// kFSCatInfoFinderInfo.
private let finderInfoField: UInt32 = 0x800
/// The sizes of an FSRef and an FSCatalogInfo, and where the Finder flags
/// of a file or a folder are in the second.
private let referenceSize = 80, catalogInfoSize = 144, finderFlagsOffset = 80

/// Reads an item's Finder flags, and writes back what `change` makes of
/// them if that differs. A link is followed, as CarbonCore follows it.
@discardableResult
private func finderFlags(at path: String, change: ((UInt16) -> UInt16)? = nil) throws(Failure) -> UInt16 {
    var reference = [UInt8](repeating: 0, count: referenceSize), info = [UInt8](repeating: 0, count: catalogInfoSize)
    var status = makeReference(path, &reference, nil)
    guard status == 0 else { throw .status(status) }
    status = Int32(getCatalogInfo(reference, finderInfoField, &info, nil, nil, nil))
    guard status == 0 else { throw .status(status) }
    let flags = info.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: finderFlagsOffset, as: UInt16.self) }
    guard let changed = change?(flags), changed != flags else { return flags }
    info.withUnsafeMutableBytes { $0.storeBytes(of: changed, toByteOffset: finderFlagsOffset, as: UInt16.self) }
    status = Int32(setCatalogInfo(reference, finderInfoField, info))
    guard status == 0 else { throw .status(status) }
    return changed
}

private enum Failure: Error {
    case status(Int32)
}

/// The path of a file URL, or nil for NULL, another object, or a URL with no path.
private func path(ofURL pointer: UnsafeRawPointer?) -> String? {
    guard let pointer else { return nil }
    let object = Unmanaged<AnyObject>.fromOpaque(pointer).takeUnretainedValue()
    guard CFGetTypeID(object) == CFURLGetTypeID() else { return nil }
    var bytes = [UInt8](repeating: 0, count: 4096)
    guard CFURLGetFileSystemRepresentation(unsafeBitCast(object, to: CFURL.self), true, &bytes, bytes.count) else { return nil }
    return String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self)
}

/// The path of an FSRef.
private func path(ofReference reference: UnsafeRawPointer?) throws(Failure) -> String {
    guard let reference else { throw .status(parameterError) }
    var bytes = [UInt8](repeating: 0, count: 4096)
    let status = makePath(reference, &bytes, UInt32(bytes.count))
    guard status == 0 else { throw .status(status) }
    return String(decoding: bytes.prefix { $0 != 0 }, as: UTF8.self)
}

/// The item at a path, which isn't followed if it is a link; fnfErr if nothing is there.
private func item(at path: String) throws(Failure) -> LaunchItem {
    guard let type = (try? FileManager.default.attributesOfItem(atPath: path))?[.type] as? FileAttributeType else {
        throw .status(fileNotFound)
    }
    let kind: LaunchItem.Kind = type == .typeSymbolicLink ? .symbolicLink : type == .typeDirectory ? .directory : .file
    // The root has no name of its own in its path; it is shown as "/".
    let name = path.split(separator: "/").last.map(String.init)
    // A link's own Finder flags aren't reached: CarbonCore follows it.
    let hides = kind != .symbolicLink && ((try? finderFlags(at: path)) ?? 0) & LaunchItem.hidesExtensionFinderFlag != 0
    return LaunchItem(name: name ?? "/", kind: kind, hidesExtension: hides)
}

private func string(_ text: String) -> UnsafeRawPointer? {
    let units = Array(text.utf16)
    guard let string = CFStringCreateWithCharacters(nil, units, units.count) else { return nil }
    return UnsafeRawPointer(Unmanaged.passRetained(string).toOpaque())
}

private func displayName(_ path: () throws(Failure) -> String, _ name: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let name else { return parameterError }
    do throws(Failure) {
        let item = try item(at: try path())
        name.pointee = string(item.displayName)
        return 0
    } catch {
        // QUIRK: a failure leaves the caller's name as it was. Seen for an
        // item that isn't there on macOS 27.0.1; Tests/Load32.c (items)
        // holds us to it.
        guard case .status(let status) = error else { return parameterError }
        return status
    }
}

private func information(_ path: () throws(Failure) -> String, _ which: UInt32, _ record: UnsafeMutableRawPointer?) -> Int32 {
    guard let record else { return parameterError }
    // QUIRK: the record is cleared when the call fails, and the flags are
    // given whatever is asked for; the extension only when it is asked for.
    // Seen on macOS 27.0.1; Tests/Load32.c (items) holds us to it.
    record.initializeMemory(as: UInt8.self, repeating: 0, count: recordSize)
    do throws(Failure) {
        let item = try item(at: try path())
        // The root is a volume too, as it is on macOS 27.0.1.
        record.storeBytes(of: item.flags.rawValue | (item.name == "/" ? volumeFlag : 0), as: UInt32.self)
        if which & requestExtension != 0, let pathExtension = item.pathExtension {
            record.storeBytes(of: string(pathExtension), toByteOffset: 12, as: UnsafeRawPointer?.self)
        }
        return 0
    } catch {
        guard case .status(let status) = error else { return parameterError }
        return status
    }
}

private func kindString(_ path: () throws(Failure) -> String, _ kind: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let kind else { return parameterError }
    do throws(Failure) {
        let item = try item(at: try path())
        // The root is a volume, as it is on macOS 27.0.1.
        kind.pointee = string(item.name == "/" ? "Volume" : item.kindString)
        return 0
    } catch {
        // QUIRK: a failure leaves the caller's string as it was. Seen for an
        // item that isn't there on macOS 27.0.1; Tests/Load32.c (kinds)
        // holds us to it.
        guard case .status(let status) = error else { return parameterError }
        return status
    }
}

/// The text of a CFStringRef, or nil for NULL or another type.
private func text(_ pointer: UnsafeRawPointer?) -> String? {
    guard let pointer else { return nil }
    let object = Unmanaged<AnyObject>.fromOpaque(pointer).takeUnretainedValue()
    guard CFGetTypeID(object) == CFStringGetTypeID() else { return nil }
    let string = unsafeBitCast(object, to: CFString.self), count = CFStringGetLength(string)
    var characters = [UInt16](repeating: 0, count: count)
    if count > 0 { CFStringGetCharacters(string, CFRange(location: 0, length: count), &characters) }
    return String(decoding: characters, as: UTF16.self)
}

private func urlPath(_ url: UnsafeRawPointer?) -> () throws(Failure) -> String {
    { () throws(Failure) -> String in
        guard let path = path(ofURL: url) else { throw .status(parameterError) }
        return path
    }
}

/// LSCopyDisplayNameForURL: the name to show for the item of a file URL, as
/// a string the caller releases. An application's has no extension.
@c(LSCopyDisplayNameForURL)
public func lsCopyDisplayNameForURL(_ url: UnsafeRawPointer?, _ name: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    displayName(urlPath(url), name)
}

/// LSCopyDisplayNameForRef: the name to show for the item of an FSRef.
@c(LSCopyDisplayNameForRef)
public func lsCopyDisplayNameForRef(_ reference: UnsafeRawPointer?, _ name: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    displayName({ () throws(Failure) -> String in try path(ofReference: reference) }, name)
}

/// LSCopyItemInfoForURL: the flags of the item of a file URL and, when
/// asked for, its extension as a string the caller releases. The file type,
/// creator, icon file name and kind are zero.
@c(LSCopyItemInfoForURL)
public func lsCopyItemInfoForURL(_ url: UnsafeRawPointer?, _ which: UInt32, _ record: UnsafeMutableRawPointer?) -> Int32 {
    information(urlPath(url), which, record)
}

/// LSCopyItemInfoForRef: the same for the item of an FSRef.
@c(LSCopyItemInfoForRef)
public func lsCopyItemInfoForRef(_ reference: UnsafeRawPointer?, _ which: UInt32, _ record: UnsafeMutableRawPointer?) -> Int32 {
    information({ () throws(Failure) -> String in try path(ofReference: reference) }, which, record)
}

/// LSCopyKindStringForURL: the kind of thing the item of a file URL is, as
/// a string the caller releases. With no application to name a kind of
/// document, it is one of the general kinds, in English.
@c(LSCopyKindStringForURL)
public func lsCopyKindStringForURL(_ url: UnsafeRawPointer?, _ kind: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    kindString(urlPath(url), kind)
}

/// LSCopyKindStringForRef: the same for the item of an FSRef.
@c(LSCopyKindStringForRef)
public func lsCopyKindStringForRef(_ reference: UnsafeRawPointer?, _ kind: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    kindString({ () throws(Failure) -> String in try path(ofReference: reference) }, kind)
}

/// LSCopyKindStringForTypeInfo: the kind of an item that has a file type, a
/// creator or an extension, one of which has to be given: an application
/// for the extension "app", a document for anything else.
@c(LSCopyKindStringForTypeInfo)
public func lsCopyKindStringForTypeInfo(_ type: UInt32, _ creator: UInt32, _ pathExtension: UnsafeRawPointer?,
                                        _ kind: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let kind, type != 0 || creator != 0 || pathExtension != nil else { return parameterError }
    let name = text(pathExtension).map { "item." + $0 } ?? "item"
    kind.pointee = string(LaunchItem(name: name, kind: .file).kindString)
    return 0
}

/// LSCopyKindStringForMIMEType: the kind of an item of a MIME type, for
/// which no application is known: a document.
@c(LSCopyKindStringForMIMEType)
public func lsCopyKindStringForMIMEType(_ mimeType: UnsafeRawPointer?, _ kind: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let kind, mimeType != nil else { return parameterError }
    kind.pointee = string(LaunchItem(name: "item", kind: .file).kindString)
    return 0
}

private func setExtensionHidden(_ path: () throws(Failure) -> String, _ hide: UInt8) -> Int32 {
    do throws(Failure) {
        let path = try path()
        _ = try item(at: path)
        let bit = LaunchItem.hidesExtensionFinderFlag
        try finderFlags(at: path) { hide != 0 ? $0 | bit : $0 & ~bit }
        return 0
    } catch {
        guard case .status(let status) = error else { return parameterError }
        return status
    }
}

/// LSSetExtensionHiddenForURL: sets or clears the Finder flag that hides
/// the extension of the item of a file URL, whatever its name.
@c(LSSetExtensionHiddenForURL)
public func lsSetExtensionHiddenForURL(_ url: UnsafeRawPointer?, _ hide: UInt8) -> Int32 {
    setExtensionHidden(urlPath(url), hide)
}

/// LSSetExtensionHiddenForRef: the same for the item of an FSRef.
@c(LSSetExtensionHiddenForRef)
public func lsSetExtensionHiddenForRef(_ reference: UnsafeRawPointer?, _ hide: UInt8) -> Int32 {
    setExtensionHidden({ () throws(Failure) -> String in try path(ofReference: reference) }, hide)
}

private func register(_ path: () throws(Failure) -> String) -> Int32 {
    do throws(Failure) {
        return try item(at: try path()).isApplication ? 0 : notAnApplication
    } catch {
        guard case .status(let status) = error else { return parameterError }
        return status
    }
}

/// LSRegisterURL: kLSNotAnApplicationErr for an item that isn't an
/// application. An application is taken without being kept: there is no
/// database to add it to, and the searches still find none.
@c(LSRegisterURL)
public func lsRegisterURL(_ url: UnsafeRawPointer?, _ update: UInt8) -> Int32 {
    register(urlPath(url))
}

/// LSRegisterFSRef: the same for the item of an FSRef.
@c(LSRegisterFSRef)
public func lsRegisterFSRef(_ reference: UnsafeRawPointer?, _ update: UInt8) -> Int32 {
    register({ () throws(Failure) -> String in try path(ofReference: reference) })
}
#endif
