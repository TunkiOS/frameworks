// The Alias Manager: records that find a file again by where it was, and alias files, which stand in for another file.
import CarbonCorePrivate
import CoreFoundation
import Darwin
import Foundation

/// Seconds since 1904 in the local time zone, as records have dates.
private func seconds(_ time: timespec) -> UInt32 {
    let zone = CFTimeZoneCopyDefault(), offset = CFTimeZoneGetSecondsFromGMT(zone, Double(time.tv_sec) - kCFAbsoluteTimeIntervalSince1970)
    return UTCSeconds(seconds: Int64(time.tv_sec) + Int64(offset), nanoseconds: 0).low
}

/// The record for a file that is there, or for a name in a folder that is.
private func makeRecord(_ target: String, from file: String?, isMinimal: Bool) -> AliasContents? {
    let (folder, name) = FileOperations.split(target)
    var status = stat()
    let isThere = lstat(target, &status) == 0
    guard let volume = Volumes.containing(isThere ? target : folder) else { return nil }
    let prefix = volume.mountPoint == "/" ? "" : volume.mountPoint
    let below = target == volume.mountPoint ? "" : target.hasPrefix(prefix + "/") ? String(target.dropFirst(prefix.utf8.count + 1)) : String(target.dropFirst())
    let sharesVolume = file.map { Volumes.containing($0)?.number == volume.number } ?? false
    return AliasContents(isDirectory: isThere && status.st_mode & S_IFMT == S_IFDIR, volumeName: String(decoding: displayName(volume.mountPoint), as: UTF16.self),
                       volumeDate: Volumes.attributes(of: volume.mountPoint).map { seconds($0.created) } ?? 0, targetDate: isThere ? seconds(status.st_birthtimespec) : 0,
                       targetName: String(decoding: isThere ? displayName(target) : Array(name.utf16), as: UTF16.self), path: volume.mountPoint == "/" ? below : "/" + below,
                       mountPoint: volume.mountPoint, levels: sharesVolume ? file.map { AliasContents.levels(from: $0, to: target) } : nil, isMinimal: isMinimal)
}

private func make(_ target: String, from file: String?, isMinimal: Bool, _ inAlias: UnsafeMutablePointer<Handle?>?) -> Int16 {
    guard let inAlias else { return FileCode.parameter }
    guard let record = makeRecord(target, from: file, isMinimal: isMinimal) else { return FileCode.notFound }
    guard let handle = makeHandle(record.bytes) else { return -108 }
    inAlias.pointee = handle
    return 0
}

/// The record in a handle, which may have a program's own bytes after it.
private func record(_ alias: Handle?) -> AliasContents? { handleBytes(alias).flatMap(AliasContents.init) }

/// The target of an alias: where it was, or else as far from another file as it was.
///
/// QUIRK: a target that was moved or renamed isn't found, and one that has its path instead is taken for it. Observed on macOS 27.0; pinned by
/// TestAliases.
private func find(_ record: AliasContents, from file: String?) -> String? {
    var candidates = [record.fullPath]
    if let relative = file.flatMap(record.path(from:)) { candidates.append(relative) }
    return candidates.first { path in
        var status = stat()
        return lstat(path, &status) == 0
    }
}

// MARK: - Making records

/// Makes a record for a file, and for how far it is from another one if there is one.
@_cdecl("FSNewAlias")
public func FSNewAlias(_ fromFile: UnsafeRawPointer?, _ target: UnsafeRawPointer?, _ inAlias: UnsafeMutablePointer<UnsafeMutablePointer<UnsafeMutableRawPointer?>?>?) -> Int16 {
    withPath(target) { make($0, from: path(of: fromFile), isMinimal: false, inAlias) }
}

/// Makes a record for a file with no more than what finds it.
@_cdecl("FSNewAliasMinimal")
public func FSNewAliasMinimal(_ target: UnsafeRawPointer?, _ inAlias: UnsafeMutablePointer<UnsafeMutablePointer<UnsafeMutableRawPointer?>?>?) -> Int16 {
    withPath(target) { make($0, from: nil, isMinimal: true, inAlias) }
}

private func make(_ parentRef: UnsafeRawPointer?, _ length: UInt, _ name: UnsafePointer<UInt16>?, from file: UnsafeRawPointer?, isMinimal: Bool, _ inAlias: UnsafeMutablePointer<Handle?>?,
                  _ isFolder: UnsafeMutablePointer<UInt8>?) -> Int16 {
    withPath(parentRef) { folder in
        guard let name = fileName(length, name), !name.isEmpty else { return FileCode.badName }
        let target = join(folder, name), status = make(target, from: path(of: file), isMinimal: isMinimal, inAlias)
        guard status == 0 else { return status }
        // QUIRK: a target that isn't there gives fnfErr, and the record all the same. Observed on macOS 27.0; pinned by TestAliases.
        guard access(target, F_OK) == 0 else { return FileCode.notFound }
        isFolder?.pointee = isDirectory(target) ? 1 : 0
        return 0
    }
}

/// Makes a record for a name in a folder, there or not.
@_cdecl("FSNewAliasUnicode")
public func FSNewAliasUnicode(_ fromFile: UnsafeRawPointer?, _ targetParentRef: UnsafeRawPointer?, _ targetNameLength: UInt, _ targetName: UnsafePointer<UInt16>?,
                              _ inAlias: UnsafeMutablePointer<UnsafeMutablePointer<UnsafeMutableRawPointer?>?>?, _ isDirectory: UnsafeMutablePointer<UInt8>?) -> Int16 {
    make(targetParentRef, targetNameLength, targetName, from: fromFile, isMinimal: false, inAlias, isDirectory)
}

/// Makes a record for a name in a folder with no more than what finds it.
@_cdecl("FSNewAliasMinimalUnicode")
public func FSNewAliasMinimalUnicode(_ targetParentRef: UnsafeRawPointer?, _ targetNameLength: UInt, _ targetName: UnsafePointer<UInt16>?,
                                     _ inAlias: UnsafeMutablePointer<UnsafeMutablePointer<UnsafeMutableRawPointer?>?>?, _ isDirectory: UnsafeMutablePointer<UInt8>?) -> Int16 {
    make(targetParentRef, targetNameLength, targetName, from: nil, isMinimal: true, inAlias, isDirectory)
}

/// Makes a record for what is at a full path.
@_cdecl("FSNewAliasFromPath")
public func FSNewAliasFromPath(_ fromFilePath: UnsafePointer<CChar>?, _ targetPath: UnsafePointer<CChar>?, _ flags: UInt32,
                               _ inAlias: UnsafeMutablePointer<UnsafeMutablePointer<UnsafeMutableRawPointer?>?>?, _ isDirectory: UnsafeMutablePointer<UInt8>?) -> Int32 {
    guard let targetPath else { return Int32(FileCode.parameter) }
    guard targetPath.pointee == 0x2F else { return Int32(FileCode.badPath) }
    guard let target = realPath(String(cString: targetPath)), access(target, F_OK) == 0 else { return Int32(FileCode.notFound) }
    let status = make(target, from: fromFilePath.flatMap { realPath(String(cString: $0)) }, isMinimal: false, inAlias)
    if status == 0 { isDirectory?.pointee = CarbonCore.isDirectory(target) ? 1 : 0 }
    return Int32(status)
}

/// Changes a record to be for another file.
///
/// QUIRK: it says that the record changed even where it is the same. Observed on macOS 27.0; pinned by TestAliases.
@_cdecl("FSUpdateAlias")
public func FSUpdateAlias(_ fromFile: UnsafeRawPointer?, _ target: UnsafeRawPointer?, _ alias: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ wasChanged: UnsafeMutablePointer<UInt8>?) -> Int16 {
    guard let alias, let old = record(alias) else { return FileCode.parameter }
    return withPath(target) { path in
        guard let made = makeRecord(path, from: CarbonCore.path(of: fromFile), isMinimal: old.isMinimal) else { return FileCode.notFound }
        let userType = GetAliasUserType(alias), status = setHandleBytes(alias, made.bytes)
        guard status == 0 else { return status }
        SetAliasUserType(alias, userType)
        wasChanged?.pointee = 1
        return 0
    }
}

// MARK: - Resolving records

/// The file that a record is for.
@_cdecl("FSResolveAlias")
public func FSResolveAlias(_ fromFile: UnsafeRawPointer?, _ alias: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ target: UnsafeMutableRawPointer?, _ wasChanged: UnsafeMutablePointer<UInt8>?) -> Int16 {
    guard let record = record(alias) else { return FileCode.parameter }
    // QUIRK: the record always counts as one that needs a change. Observed on macOS 27.0; pinned by TestAliases.
    wasChanged?.pointee = 1
    let file = path(of: fromFile)
    guard let found = find(record, from: file) else { return FileCode.notFound }
    // A target that only its place beside the other file found is found without that file from now on.
    if found != record.fullPath, let made = makeRecord(found, from: file, isMinimal: record.isMinimal) {
        let userType = GetAliasUserType(alias)
        if setHandleBytes(alias, made.bytes) == 0 { SetAliasUserType(alias, userType) }
    }
    return store(found, in: target)
}

/// The file that a record is for. No volume is mounted for it, whatever the flags.
@_cdecl("FSResolveAliasWithMountFlags")
public func FSResolveAliasWithMountFlags(_ fromFile: UnsafeRawPointer?, _ inAlias: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ target: UnsafeMutableRawPointer?,
                                         _ wasChanged: UnsafeMutablePointer<UInt8>?, _ mountFlags: UInt) -> Int16 { FSResolveAlias(fromFile, inAlias, target, wasChanged) }

/// The file that a record from an alias file is for.
@_cdecl("FSFollowFinderAlias")
public func FSFollowFinderAlias(_ fromFile: UnsafeMutableRawPointer?, _ alias: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ logon: UInt8, _ target: UnsafeMutableRawPointer?,
                                _ wasChanged: UnsafeMutablePointer<UInt8>?) -> Int16 { FSResolveAlias(fromFile, alias, target, wasChanged) }

/// The files that a record may be for, at most as many as there is room for and as a filter lets through.
@_cdecl("FSMatchAliasBulk")
public func FSMatchAliasBulk(_ fromFile: UnsafeRawPointer?, _ rulesMask: UInt, _ inAlias: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ aliasCount: UnsafeMutablePointer<Int16>?,
                             _ aliasList: UnsafeMutableRawPointer?, _ needsUpdate: UnsafeMutablePointer<UInt8>?, _ aliasFilter: UnsafeRawPointer?, _ yourDataPtr: UnsafeMutableRawPointer?) -> Int32 {
    guard let aliasCount, let aliasList, let record = record(inAlias) else { return Int32(FileCode.parameter) }
    let room = aliasCount.pointee
    aliasCount.pointee = 0
    needsUpdate?.pointee = 1
    guard room > 0, let found = find(record, from: path(of: fromFile)) else { return Int32(FileCode.notFound) }
    let status = store(found, in: aliasList)
    guard status == 0 else { return Int32(status) }
    if let aliasFilter {
        // It says true for a file to leave out.
        var quits: UInt8 = 0
        let filter = unsafeBitCast(aliasFilter, to: (@convention(c) (UnsafeRawPointer, UnsafeMutablePointer<UInt8>, UnsafeMutableRawPointer?) -> UInt8).self)
        if filter(aliasList, &quits, yourDataPtr) != 0 { return Int32(FileCode.notFound) }
    }
    aliasCount.pointee = 1
    return 0
}

/// What a record says of its target, and which of it is there: names, dates, whether it is a folder, and what its volume was like.
@_cdecl("FSCopyAliasInfo")
public func FSCopyAliasInfo(_ inAlias: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ targetName: UnsafeMutableRawPointer?, _ volumeName: UnsafeMutableRawPointer?,
                            _ pathString: UnsafeMutablePointer<Unmanaged<CFString>?>?, _ whichInfo: UnsafeMutablePointer<UInt32>?, _ info: UnsafeMutableRawPointer?) -> Int32 {
    guard let record = record(inAlias) else { return Int32(FileCode.parameter) }
    store(Array(record.targetName.utf16), in: targetName)
    store(Array(record.volumeName.utf16), in: volumeName)
    pathString?.pointee = Unmanaged.passRetained(record.fullPath as CFString)
    // The dates, whether it is a folder, the file system, and the volume's flags.
    whichInfo?.pointee = 0x6B
    guard let info else { return 0 }
    info.initializeMemory(as: UInt8.self, repeating: 0, count: 42)
    info.storeBytes(of: record.volumeDate, toByteOffset: 2, as: UInt32.self)
    info.storeBytes(of: record.targetDate, toByteOffset: 10, as: UInt32.self)
    info.storeBytes(of: 0x6375, toByteOffset: 32, as: UInt16.self)
    info.storeBytes(of: 0x4244, toByteOffset: 34, as: UInt16.self)
    info.storeBytes(of: record.mountPoint == "/" ? 1 : 0, toByteOffset: 36, as: UInt8.self)
    info.storeBytes(of: record.isDirectory ? 1 : 0, toByteOffset: 40, as: UInt8.self)
    return 0
}

// MARK: - A record's bytes

/// The size of a record, without what a program put after it.
@_cdecl("GetAliasSize")
public func GetAliasSize(_ alias: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int { alias?.pointee.map { GetAliasSizeFromPtr($0) } ?? 0 }

/// The size of a record.
@_cdecl("GetAliasSizeFromPtr")
public func GetAliasSizeFromPtr(_ alias: UnsafeRawPointer?) -> Int { alias.map { Int(UInt16(bigEndian: $0.loadUnaligned(fromByteOffset: 4, as: UInt16.self))) } ?? 0 }

/// The number a program put at the start of a record.
@_cdecl("GetAliasUserType")
public func GetAliasUserType(_ alias: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> UInt32 { GetAliasUserTypeFromPtr(alias?.pointee) }

/// The number a program put at the start of a record.
@_cdecl("GetAliasUserTypeFromPtr")
public func GetAliasUserTypeFromPtr(_ alias: UnsafeRawPointer?) -> UInt32 { alias.map { UInt32(bigEndian: $0.loadUnaligned(as: UInt32.self)) } ?? 0 }

/// Puts a program's own number at the start of a record.
@_cdecl("SetAliasUserType")
public func SetAliasUserType(_ alias: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ userType: UInt32) { SetAliasUserTypeWithPtr(alias?.pointee, userType) }

/// Puts a program's own number at the start of a record.
@_cdecl("SetAliasUserTypeWithPtr")
public func SetAliasUserTypeWithPtr(_ alias: UnsafeMutableRawPointer?, _ userType: UInt32) { alias?.storeBytes(of: userType.bigEndian, as: UInt32.self) }

// MARK: - Alias files

private enum AliasFile {
    case link, bookmark

    /// What kind of alias a file is: a symbolic link, or a file with the Finder's flag for one.
    init?(_ path: String) {
        var status = stat()
        guard lstat(path, &status) == 0 else { return nil }
        if status.st_mode & S_IFMT == S_IFLNK { self = .link; return }
        guard status.st_mode & S_IFMT == S_IFREG else { return nil }
        var info = [UInt8](repeating: 0, count: 32)
        guard getxattr(path, "com.apple.FinderInfo", &info, 32, 0, XATTR_NOFOLLOW) == 32, info[8] & 0x80 != 0 else { return nil }
        self = .bookmark
    }

    /// Where it leads, by one step.
    func target(of path: String) -> String? {
        switch self {
        case .link:
            var buffer = [CChar](repeating: 0, count: Int(MAXPATHLEN) + 1)
            guard readlink(path, &buffer, Int(MAXPATHLEN)) > 0 else { return nil }
            let text = String(cString: buffer), full = realPath(text.hasPrefix("/") ? text : join(FileOperations.split(path).folder, text))
            var status = stat()
            return full.flatMap { lstat($0, &status) == 0 ? $0 : nil }
        case .bookmark:
            guard let data = try? URL.bookmarkData(withContentsOf: URL(fileURLWithPath: path)) else { return nil }
            var isStale = false
            guard let url = try? URL(resolvingBookmarkData: data, options: [.withoutUI, .withoutMounting], relativeTo: nil, bookmarkDataIsStale: &isStale) else { return nil }
            return realPath(url.path)
        }
    }
}

/// Whether a file is an alias of another, and whether it is a folder.
@_cdecl("FSIsAliasFile")
public func FSIsAliasFile(_ fileRef: UnsafeRawPointer?, _ aliasFileFlag: UnsafeMutablePointer<UInt8>?, _ folderFlag: UnsafeMutablePointer<UInt8>?) -> Int16 {
    withPath(fileRef) { path in
        aliasFileFlag?.pointee = AliasFile(path) == nil ? 0 : 1
        folderFlag?.pointee = isDirectory(path) ? 1 : 0
        return 0
    }
}

/// Changes the FSRef of an alias file to that of what it leads to; that of another file stays.
@_cdecl("FSResolveAliasFile")
public func FSResolveAliasFile(_ theRef: UnsafeMutableRawPointer?, _ resolveAliasChains: UInt8, _ targetIsFolder: UnsafeMutablePointer<UInt8>?, _ wasAliased: UnsafeMutablePointer<UInt8>?) -> Int16 {
    withPath(theRef) { path in
        var path = path, steps = 0
        targetIsFolder?.pointee = 0
        wasAliased?.pointee = 0
        while let kind = AliasFile(path), steps == 0 || resolveAliasChains != 0 {
            wasAliased?.pointee = 1
            steps += 1
            // Aliases can lead to each other.
            guard steps <= 32, let next = kind.target(of: path) else { return FileCode.notFound }
            path = next
        }
        targetIsFolder?.pointee = isDirectory(path) ? 1 : 0
        return steps == 0 ? 0 : store(path, in: theRef)
    }
}

/// Changes the FSRef of an alias file to that of what it leads to. No volume is mounted for it, whatever the flags.
@_cdecl("FSResolveAliasFileWithMountFlags")
public func FSResolveAliasFileWithMountFlags(_ theRef: UnsafeMutableRawPointer?, _ resolveAliasChains: UInt8, _ targetIsFolder: UnsafeMutablePointer<UInt8>?, _ wasAliased: UnsafeMutablePointer<UInt8>?,
                                             _ mountFlags: UInt) -> Int16 { FSResolveAliasFile(theRef, resolveAliasChains, targetIsFolder, wasAliased) }
