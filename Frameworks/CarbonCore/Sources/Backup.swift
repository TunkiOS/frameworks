// BackupCore: whether backups are to leave a file out, which an extended attribute of the file says. And
// DiskSpaceRecovery: how much of a volume's space the system can free.
import CoreFoundation
import Darwin
import Foundation

private let exclusionName = "com.apple.metadata:com_apple_backup_excludeItem"

private func hasExclusion(_ path: String) -> Bool { getxattr(path, exclusionName, nil, 0, 0, XATTR_NOFOLLOW) >= 0 }

private func filePath(_ item: CFURL?) -> String? {
    guard let url = item as URL?, url.isFileURL else { return nil }
    return url.path
}

/// Whether backups leave a file out, because of itself or of a folder it is in. Files that are left out by their path aren't known here.
@_cdecl("CSBackupIsItemExcluded")
public func CSBackupIsItemExcluded(_ item: CFURL?, _ excludeByPath: UnsafeMutablePointer<UInt8>?) -> UInt8 {
    excludeByPath?.pointee = 0
    guard var path = filePath(item) else { return 0 }
    while path != "/", !path.isEmpty {
        if hasExclusion(path) { return 1 }
        path = FileOperations.split(path).folder
    }
    return 0
}

/// Has backups leave a file out, or not any more. To leave one out by its path takes an administrator, and isn't done here.
///
/// QUIRK: an error of the file system is its errno and 100000, and a URL that isn't a file's gives writErr. Observed on macOS 27.0; pinned by
/// TestBackup.
@_cdecl("CSBackupSetItemExcluded")
public func CSBackupSetItemExcluded(_ item: CFURL?, _ exclude: UInt8, _ excludeByPath: UInt8) -> Int32 {
    guard let path = filePath(item) else { return -20 }
    guard excludeByPath == 0 else { return 100_000 + EPERM }
    if exclude == 0 { return removexattr(path, exclusionName, XATTR_NOFOLLOW) == 0 || errno == ENOATTR ? 0 : 100_000 + errno }
    guard let value = try? PropertyListSerialization.data(fromPropertyList: "com.apple.backupd", format: .binary, options: 0) else { return Int32(FileCode.io) }
    return value.withUnsafeBytes { setxattr(path, exclusionName, $0.baseAddress, $0.count, 0, XATTR_NOFOLLOW) } == 0 ? 0 : 100_000 + errno
}

private func space(_ volume: CFURL?) -> (free: UInt64, withRecovery: UInt64)? {
    guard let url = volume as URL?, let values = try? url.resourceValues(forKeys: [.volumeAvailableCapacityKey, .volumeAvailableCapacityForImportantUsageKey]),
          let free = values.volumeAvailableCapacity else { return nil }
    return (UInt64(max(free, 0)), UInt64(max(values.volumeAvailableCapacityForImportantUsage ?? 0, Int64(free), 0)))
}

/// How many bytes of a volume the system could free of what it can do without.
@_cdecl("CSDiskSpaceGetRecoveryEstimate")
public func CSDiskSpaceGetRecoveryEstimate(_ volumeURL: CFURL?) -> UInt64 { space(volumeURL).map { $0.withRecovery - $0.free } ?? 0 }

/// Tells, on a queue, whether a volume has as much free space as is needed. The system frees space by itself; none is freed here.
@_cdecl("CSDiskSpaceStartRecovery")
public func CSDiskSpaceStartRecovery(_ volumeURL: CFURL?, _ bytesNeeded: UInt64, _ options: Int32, _ outOperationUUID: UnsafeMutablePointer<Unmanaged<CFUUID>?>?, _ callbackQueue: DispatchQueue?,
                                     _ callback: (@convention(block) (UInt8, UInt64, CFError?) -> Void)?) {
    outOperationUUID?.pointee = CFUUIDCreate(nil).map(Unmanaged.passRetained)
    let free = space(volumeURL)?.free
    guard let callback else { return }
    nonisolated(unsafe) let done = callback
    (callbackQueue ?? .main).async {
        let hasEnough = free.map { $0 >= bytesNeeded } ?? false
        done(hasEnough ? 1 : 0, free ?? 0, hasEnough ? nil : CFErrorCreate(nil, kCFErrorDomainPOSIX, CFIndex(free == nil ? EINVAL : ENOSPC), nil))
    }
}

/// Would stop freeing space. By the time a program can ask, there is nothing left to stop.
@_cdecl("CSDiskSpaceCancelRecovery")
public func CSDiskSpaceCancelRecovery(_ operationUUID: CFUUID?) {}
