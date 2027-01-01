// BackupCore's calls in the 32-bit CarbonCore off Apple platforms: whether backups are to leave a file out, which an extended
// attribute of the file says. Its name is the Mac's in the namespace that programs may use on Linux.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CoreFoundation
import Foundation
#if canImport(Glibc)
import Glibc
#elseif canImport(Android)
import Android
#endif

#if canImport(Glibc)
// The Swift module of the C library doesn't have sys/xattr.h.
@_silgen_name("lgetxattr")
private func lgetxattr(_ path: UnsafePointer<CChar>, _ name: UnsafePointer<CChar>, _ value: UnsafeMutableRawPointer?, _ size: Int) -> Int
@_silgen_name("lsetxattr")
private func lsetxattr(_ path: UnsafePointer<CChar>, _ name: UnsafePointer<CChar>, _ value: UnsafeRawPointer?, _ size: Int, _ flags: Int32) -> Int32
@_silgen_name("lremovexattr")
private func lremovexattr(_ path: UnsafePointer<CChar>, _ name: UnsafePointer<CChar>) -> Int32
#endif

private let attribute = "user.com.apple.metadata:com_apple_backup_excludeItem"
/// An error of the file system is its number and this.
private let systemError: Int32 = 100_000
private let writeError: Int32 = -20

private func path(_ url: UnsafeRawPointer?) -> String? {
    guard let object = foundationObject(url), CFGetTypeID(object) == CFURLGetTypeID() else { return nil }
    let url = unsafeBitCast(object, to: CFURL.self)
    guard let scheme = CFURLCopyScheme(url), CFStringGetLength(scheme) == 4, let path = CFURLCopyFileSystemPath(url, CFURLPathStyle(rawValue: 0)!) else { return nil }
    return characters(ofString: UnsafeRawPointer(Unmanaged.passUnretained(path).toOpaque())).map { String(decoding: $0, as: UTF16.self) }
}

/// Whether backups leave a file out, because of itself or of a folder it is in.
@c(CSBackupIsItemExcluded)
public func csBackupIsItemExcluded(_ item: UnsafeRawPointer?, _ byPath: UnsafeMutablePointer<UInt8>?) -> UInt8 {
    byPath?.pointee = 0
    guard var path = path(item) else { return 0 }
    while path != "/", !path.isEmpty {
        if lgetxattr(path, attribute, nil, 0) >= 0 { return 1 }
        path = URL(fileURLWithPath: path).deletingLastPathComponent().path
    }
    return 0
}

/// Has backups leave a file out, or not any more. To leave one out by its path isn't done here.
@c(CSBackupSetItemExcluded)
public func csBackupSetItemExcluded(_ item: UnsafeRawPointer?, _ exclude: UInt8, _ byPath: UInt8) -> Int32 {
    guard let path = path(item) else { return writeError }
    guard byPath == 0 else { return systemError + EPERM }
    if exclude == 0 { return lremovexattr(path, attribute) == 0 || errno == ENODATA ? 0 : systemError + errno }
    guard let value = try? PropertyListSerialization.data(fromPropertyList: "com.apple.backupd", format: .binary, options: 0) else { return writeError }
    return value.withUnsafeBytes { lsetxattr(path, attribute, $0.baseAddress, $0.count, 0) } == 0 ? 0 : systemError + errno
}
#endif
