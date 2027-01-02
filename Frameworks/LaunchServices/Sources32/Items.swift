// What Launch Services tells of an item in the 32-bit LaunchServices on
// Linux: the name to show for it, and the record of LSCopyItemInfo. Graphite's
// LaunchItem has the rules, which go by the item's name and whether it is a
// file, a folder or a symbolic link. No file type or creator is read, no
// display name is localized, and no preference hides an extension.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CoreFoundation
import Foundation
import GraphiteFiles

private let parameterError: Int32 = -50
private let fileNotFound: Int32 = -43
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
    return name.map { LaunchItem(name: $0, kind: kind) } ?? LaunchItem(name: "/", kind: kind)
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
#endif
