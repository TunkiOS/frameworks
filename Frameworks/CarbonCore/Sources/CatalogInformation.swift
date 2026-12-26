// The File Manager's catalog information: what a file system knows of a file, in the FSCatalogInfo that programs
// read and set.
import CarbonCorePrivate
import CoreFoundation
import Darwin

/// Which of a catalog information's fields a call is for.
private enum Field {
    static let textEncoding: UInt32 = 0x1, nodeFlags: UInt32 = 0x2, volume: UInt32 = 0x4, parent: UInt32 = 0x8, node: UInt32 = 0x10
    static let created: UInt32 = 0x20, modified: UInt32 = 0x40, attributesModified: UInt32 = 0x80, accessed: UInt32 = 0x100, backedUp: UInt32 = 0x200
    static let permissions: UInt32 = 0x400, finderInfo: UInt32 = 0x800, extendedFinderInfo: UInt32 = 0x1000, valence: UInt32 = 0x2000
    static let dataSizes: UInt32 = 0x4000, resourceSizes: UInt32 = 0x8000, sharing: UInt32 = 0x1_0000, privileges: UInt32 = 0x2_0000, bothFinderInfo: UInt32 = 0x4_0000
    static let userAccess: UInt32 = 0x8_0000, ownership: UInt32 = 0x10_0000, security: UInt32 = 0x40_0000
    static let settable: UInt32 = 0x1FE3 | ownership | security
}

/// Where the fields are.
private enum Offset {
    static let nodeFlags = 0, volume = 2, parent = 4, node = 8, sharing = 12, privileges = 13, created = 16, modified = 24, attributesModified = 32, accessed = 40, backedUp = 48
    static let user = 56, group = 60, userAccess = 65, mode = 66, security = 68, finderInfo = 76, extendedFinderInfo = 92, dataSize = 108, resourceSize = 124
    static let valence = 140, textEncoding = 144
}

/// The size of an FSCatalogInfo.
let catalogInformationSize = 148

/// The fork sizes of a file, of its bytes and on disk.
struct ForkSizes {
    var data: (logical: UInt64, physical: UInt64) = (0, 0)
    var resource: (logical: UInt64, physical: UInt64) = (0, 0)
}

func forkSizes(_ path: String) -> ForkSizes {
    var wanted = attrlist()
    wanted.bitmapcount = UInt16(ATTR_BIT_MAP_COUNT)
    wanted.fileattr = attrgroup_t(ATTR_FILE_DATALENGTH | ATTR_FILE_DATAALLOCSIZE | ATTR_FILE_RSRCLENGTH | ATTR_FILE_RSRCALLOCSIZE)
    var bytes = [UInt8](repeating: 0, count: 64), result = ForkSizes()
    guard getattrlist(path, &wanted, &bytes, bytes.count, UInt32(FSOPT_NOFOLLOW)) == 0 else { return result }
    let values = bytes.withUnsafeBytes { raw in (0..<4).map { raw.loadUnaligned(fromByteOffset: 4 + 8 * $0, as: UInt64.self) } }
    result.data = (values[0], values[1])
    result.resource = (values[2], values[3])
    return result
}

private let finderInfoName = "com.apple.FinderInfo"

private func finderInformation(_ path: String) -> [UInt8] {
    var bytes = [UInt8](repeating: 0, count: 32)
    let count = getxattr(path, finderInfoName, &bytes, 32, 0, XATTR_NOFOLLOW)
    return count == 32 ? bytes : [UInt8](repeating: 0, count: 32)
}

private func store(_ time: timespec, in place: UnsafeMutableRawPointer) {
    let value = UTCSeconds(seconds: Int64(time.tv_sec), nanoseconds: Int64(time.tv_nsec))
    place.storeBytes(of: value.high, as: UInt16.self)
    place.storeBytes(of: value.low, toByteOffset: 2, as: UInt32.self)
    place.storeBytes(of: value.fraction, toByteOffset: 6, as: UInt16.self)
}

private func time(at place: UnsafeRawPointer) -> timespec {
    let value = UTCSeconds(high: place.loadUnaligned(as: UInt16.self), low: place.loadUnaligned(fromByteOffset: 2, as: UInt32.self), fraction: place.loadUnaligned(fromByteOffset: 6, as: UInt16.self)).sinceEpoch
    return timespec(tv_sec: Int(value.seconds), tv_nsec: Int(value.nanoseconds))
}

/// How many items a folder has.
private func itemCount(_ path: String) -> UInt32 {
    guard let folder = opendir(path) else { return 0 }
    defer { closedir(folder) }
    var count: UInt32 = 0
    while readdir(folder) != nil { count += 1 }
    return count - min(count, 2)
}

/// Fills in the fields a program asks for.
///
/// QUIRK: files on macOS 27.0 have no sharing flags and no user privileges, an open file's flags don't say that it is, and every name's
/// encoding is Unicode's number for Mac text. Observed on macOS 27.0; pinned by TestCatalogInformation.
func getInformation(_ path: String, _ which: UInt32, _ info: UnsafeMutableRawPointer?) -> Int16 {
    var status = stat()
    guard lstat(path, &status) == 0 else { return FileCode.current }
    guard let info else { return which == 0 ? 0 : FileCode.parameter }
    func set<T>(_ bit: UInt32, _ offset: Int, _ value: @autoclosure () -> T) { if which & bit != 0 { info.storeBytes(of: value(), toByteOffset: offset, as: T.self) } }
    let kind = status.st_mode & S_IFMT, isFolder = kind == S_IFDIR
    if which & Field.nodeFlags != 0 {
        var flags: UInt16 = isFolder ? 0x10 : 0
        if status.st_flags & UInt32(UF_IMMUTABLE | SF_IMMUTABLE) != 0 { flags |= 1 }
        if !isFolder, status.st_nlink > 1 { flags |= 0x100 }
        set(Field.nodeFlags, Offset.nodeFlags, flags)
    }
    set(Field.volume, Offset.volume, Volumes.number(ofDevice: status.st_dev) ?? 0)
    if which & (Field.parent | Field.node) != 0 {
        // The top folder of a volume has the numbers that HFS gave it.
        let isTop = Volumes.name(mountedAt: path) != nil
        set(Field.parent, Offset.parent, isTop ? 1 : nodeID(fileNumbers(path)?.parent ?? 0, on: Volumes.number(ofDevice: status.st_dev) ?? 0))
        set(Field.node, Offset.node, isTop ? 2 : nodeID(status.st_ino, on: Volumes.number(ofDevice: status.st_dev) ?? 0))
    }
    set(Field.sharing, Offset.sharing, UInt8(0))
    set(Field.privileges, Offset.privileges, UInt8(0))
    if which & Field.created != 0 { store(status.st_birthtimespec, in: info + Offset.created) }
    if which & Field.modified != 0 { store(status.st_mtimespec, in: info + Offset.modified) }
    if which & Field.attributesModified != 0 { store(status.st_ctimespec, in: info + Offset.attributesModified) }
    if which & Field.accessed != 0 { store(status.st_atimespec, in: info + Offset.accessed) }
    set(Field.backedUp, Offset.backedUp, UInt64(0))
    set(Field.permissions, Offset.user, status.st_uid)
    set(Field.permissions, Offset.group, status.st_gid)
    set(Field.permissions, 64, UInt8(0))
    set(Field.permissions | Field.userAccess, Offset.userAccess, UInt8(0))
    set(Field.permissions, Offset.mode, status.st_mode)
    if which & Field.security != 0 {
        info.storeBytes(of: UInt(bitPattern: Unmanaged.passRetained(FileSecurity(path, status)).toOpaque()), toByteOffset: Offset.security, as: UInt.self)
    } else { set(Field.permissions, Offset.security, UInt(0)) }
    if which & (Field.finderInfo | Field.extendedFinderInfo | Field.bothFinderInfo) != 0 {
        var bytes = FinderInformation.swapped(finderInformation(path), isDirectory: isFolder)
        // A symbolic link has a type and creator of its own.
        if kind == S_IFLNK { withUnsafeBytes(of: (0x736C_6E6B as UInt32, 0x7268_6170 as UInt32)) { bytes.replaceSubrange(0..<8, with: $0) } }
        if which & (Field.finderInfo | Field.bothFinderInfo) != 0 { bytes.withUnsafeBytes { (info + Offset.finderInfo).copyMemory(from: $0.baseAddress!, byteCount: 16) } }
        if which & (Field.extendedFinderInfo | Field.bothFinderInfo) != 0 { bytes.withUnsafeBytes { (info + Offset.extendedFinderInfo).copyMemory(from: $0.baseAddress! + 16, byteCount: 16) } }
    }
    if which & (Field.dataSizes | Field.resourceSizes) != 0 {
        var sizes = isFolder ? ForkSizes() : forkSizes(path)
        if kind == S_IFLNK { sizes.data.logical = UInt64(status.st_size) }
        set(Field.dataSizes, Offset.dataSize, sizes.data.logical)
        set(Field.dataSizes, Offset.dataSize + 8, sizes.data.physical)
        set(Field.resourceSizes, Offset.resourceSize, sizes.resource.logical)
        set(Field.resourceSizes, Offset.resourceSize + 8, sizes.resource.physical)
    }
    set(Field.valence, Offset.valence, isFolder ? itemCount(path) : 0)
    set(Field.textEncoding, Offset.textEncoding, UInt32(0x7E))
    return 0
}

/// Whether every field asked for can be set.
func canSet(_ which: UInt32) -> Bool { which & ~Field.settable == 0 }

private func set(_ path: String, _ common: Int32, _ time: timespec) -> Int16 {
    var wanted = attrlist(), time = time
    wanted.bitmapcount = UInt16(ATTR_BIT_MAP_COUNT)
    wanted.commonattr = attrgroup_t(common)
    return setattrlist(path, &wanted, &time, MemoryLayout<timespec>.size, UInt32(FSOPT_NOFOLLOW)) == 0 ? 0 : FileCode.current
}

/// Sets the fields a program gives.
///
/// QUIRK: the times of the last use, of the last change of attributes and of the last backup stay as they are, without an error. Observed on
/// macOS 27.0; pinned by TestCatalogInformation.
func setInformation(_ path: String, _ which: UInt32, _ info: UnsafeRawPointer?) -> Int16 {
    guard which & ~Field.settable == 0 else { return FileCode.badInfo }
    guard which != 0 else { return 0 }
    guard let info else { return FileCode.parameter }
    var status = stat()
    guard lstat(path, &status) == 0 else { return FileCode.current }
    var result: Int16 = 0
    func note(_ code: Int16) { if result == 0 { result = code } }
    let isFolder = status.st_mode & S_IFMT == S_IFDIR
    let locks = which & Field.nodeFlags != 0 ? info.loadUnaligned(as: UInt16.self) & 1 != 0 : nil
    // A lock comes off before everything else is set, and goes on after it.
    if locks == false, status.st_flags & UInt32(UF_IMMUTABLE) != 0 { note(lchflags(path, status.st_flags & ~UInt32(UF_IMMUTABLE)) == 0 ? 0 : FileCode.current) }
    if which & (Field.finderInfo | Field.extendedFinderInfo) != 0 {
        var bytes = FinderInformation.swapped(finderInformation(path), isDirectory: isFolder)
        if which & Field.finderInfo != 0 { bytes.replaceSubrange(0..<16, with: UnsafeRawBufferPointer(start: info + Offset.finderInfo, count: 16)) }
        if which & Field.extendedFinderInfo != 0 { bytes.replaceSubrange(16..<32, with: UnsafeRawBufferPointer(start: info + Offset.extendedFinderInfo, count: 16)) }
        bytes = FinderInformation.swapped(bytes, isDirectory: isFolder)
        if bytes.contains(where: { $0 != 0 }) {
            note(setxattr(path, finderInfoName, bytes, 32, 0, XATTR_NOFOLLOW) == 0 ? 0 : FileCode.current)
        } else if removexattr(path, finderInfoName, XATTR_NOFOLLOW) != 0, errno != ENOATTR { note(FileCode.current) }
    }
    if which & Field.ownership != 0 { note(lchown(path, info.loadUnaligned(fromByteOffset: Offset.user, as: UInt32.self), info.loadUnaligned(fromByteOffset: Offset.group, as: UInt32.self)) == 0 ? 0 : FileCode.current) }
    if which & Field.permissions != 0 { note(lchmod(path, info.loadUnaligned(fromByteOffset: Offset.mode, as: UInt16.self) & 0o7777) == 0 ? 0 : FileCode.current) }
    if which & Field.security != 0, let security = FileSecurity.at(info.loadUnaligned(fromByteOffset: Offset.security, as: UnsafeRawPointer?.self)) { note(security.apply(to: path)) }
    if which & Field.modified != 0 { note(set(path, ATTR_CMN_MODTIME, time(at: info + Offset.modified))) }
    if which & Field.created != 0 { note(set(path, ATTR_CMN_CRTIME, time(at: info + Offset.created))) }
    if locks == true { note(lchflags(path, status.st_flags | UInt32(UF_IMMUTABLE)) == 0 ? 0 : FileCode.current) }
    return result
}

/// The name, and the folder, of a file and what the file system knows of it.
@_cdecl("FSGetCatalogInfo")
public func FSGetCatalogInfo(_ ref: UnsafeRawPointer?, _ whichInfo: UInt32, _ catalogInfo: UnsafeMutableRawPointer?, _ outName: UnsafeMutableRawPointer?, _ fsSpec: UnsafeMutableRawPointer?,
                             _ parentRef: UnsafeMutableRawPointer?) -> Int16 {
    // QUIRK: an FSSpec isn't filled in, without an error: programs with 64 bits can't use one. Observed on macOS 27.0; pinned by
    // TestCatalogInformation.
    withPath(ref) { path in
        let status = getInformation(path, whichInfo, catalogInfo)
        guard status == 0 else { return status }
        if let outName { store(displayName(path), in: outName) }
        guard let parentRef else { return 0 }
        let folder = path.split(separator: "/").dropLast().joined(separator: "/")
        return store("/" + folder, in: parentRef)
    }
}

/// Sets what the file system keeps of a file.
@_cdecl("FSSetCatalogInfo")
public func FSSetCatalogInfo(_ ref: UnsafeRawPointer?, _ whichInfo: UInt32, _ catalogInfo: UnsafeRawPointer?) -> Int16 { withPath(ref) { setInformation($0, whichInfo, catalogInfo) } }
