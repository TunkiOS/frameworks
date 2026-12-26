// The File Manager's volumes: the file systems that are mounted, each with a number for as long as the program runs.
import CarbonCorePrivate
import CoreFoundation
import Darwin
import DiskArbitration
import Foundation

enum Volumes {

    struct Volume {
        var number: Int16
        var identifiers: [fsid_t]
        var mountPoint: String
        var device: String
        var kind: String
        var flags: UInt32
    }

    private struct Numbers {
        var assigned: [UInt64: Int16] = [:]
        var next: Int16 = -101
    }

    private static let numbers = Locked(Numbers())

    /// The number of the volume the system started from.
    ///
    /// QUIRK: the volumes for the system and for data are one, number -100. Observed on macOS 27.0; pinned by TestVolumes.
    static let startup: Int16 = -100

    private static func key(_ id: fsid_t) -> UInt64 { UInt64(UInt32(bitPattern: id.val.0)) << 32 | UInt64(UInt32(bitPattern: id.val.1)) }

    static func text<T>(_ field: T) -> String { withUnsafeBytes(of: field) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) } }

    private static func number(_ id: fsid_t, _ startupDevice: Int32, _ isRoot: Bool) -> Int16 {
        if isRoot || id.val.0 == startupDevice { return startup }
        return numbers.with { numbers in
            if let number = numbers.assigned[key(id)] { return number }
            defer { numbers.next -= 1 }
            numbers.assigned[key(id)] = numbers.next
            return numbers.next
        }
    }

    /// The volumes there are, that the system started from first. The file system of devices isn't one.
    static func all() -> [Volume] {
        var list: UnsafeMutablePointer<statfs>?
        let count = getmntinfo_r_np(&list, MNT_NOWAIT)
        guard count > 0, let list else { return [] }
        defer { free(list) }
        var status = stat()
        stat("/", &status)
        var result: [Volume] = []
        for entry in UnsafeBufferPointer(start: list, count: Int(count)) {
            let kind = text(entry.f_fstypename), mountPoint = text(entry.f_mntonname)
            guard kind != "devfs" else { continue }
            let number = number(entry.f_fsid, status.st_dev, mountPoint == "/")
            if let index = result.firstIndex(where: { $0.number == number }) {
                // The data of the system's volume has the files a program can change, so its numbers go first.
                result[index].identifiers.insert(entry.f_fsid, at: 0)
            } else {
                result.append(Volume(number: number, identifiers: [entry.f_fsid], mountPoint: number == startup ? "/" : mountPoint, device: text(entry.f_mntfromname), kind: kind, flags: entry.f_flags))
            }
        }
        return result.filter { $0.number == startup } + result.filter { $0.number != startup }
    }

    static func volume(_ number: Int16) -> Volume? { all().first { $0.number == number } }

    static func isKnown(_ number: Int16) -> Bool { number == startup || volume(number) != nil }

    static func number(ofDevice device: Int32) -> Int16? { all().first { $0.identifiers.contains { $0.val.0 == device } }?.number }

    /// The volume a path is on.
    static func containing(_ path: String) -> Volume? {
        var status = stat()
        guard lstat(path, &status) == 0 else { return nil }
        return all().first { $0.identifiers.contains { $0.val.0 == status.st_dev } }
    }

    /// Where a file is, by its number.
    static func path(ofFile node: UInt64, on number: Int16) -> String? {
        guard let volume = volume(number) else { return nil }
        for identifier in volume.identifiers {
            var identifier = identifier
            var buffer = [CChar](repeating: 0, count: Int(MAXPATHLEN))
            if fsgetpath(&buffer, buffer.count, &identifier, node) > 0 { return String(cString: buffer) }
        }
        return nil
    }

    /// The name of the volume whose top folder is at a path.
    static func name(mountedAt path: String) -> String? {
        guard let volume = all().first(where: { $0.mountPoint == path }) else { return nil }
        return attributes(of: volume.mountPoint)?.name ?? path.split(separator: "/").last.map(String.init) ?? "/"
    }

    struct Attributes {
        var created = timespec(), modified = timespec()
        var fileCount: UInt32 = 0, folderCount: UInt32 = 0
        var capabilities: [UInt32] = [0, 0, 0, 0]
        var name: String?
    }

    /// What a volume's file system says of it.
    static func attributes(of mountPoint: String) -> Attributes? {
        func read(_ common: Int32, _ volume: Int64) -> [UInt8]? {
            var wanted = attrlist()
            wanted.bitmapcount = UInt16(ATTR_BIT_MAP_COUNT)
            wanted.commonattr = attrgroup_t(common)
            wanted.volattr = attrgroup_t(truncatingIfNeeded: volume | Int64(UInt32(bitPattern: Int32(bitPattern: 0x8000_0000))))
            var bytes = [UInt8](repeating: 0, count: 1400)
            return getattrlist(mountPoint, &wanted, &bytes, bytes.count, 0) == 0 ? bytes : nil
        }
        var result = Attributes()
        if let bytes = read(ATTR_CMN_CRTIME | ATTR_CMN_MODTIME, 0) {
            bytes.withUnsafeBytes {
                result.created = $0.loadUnaligned(fromByteOffset: 4, as: timespec.self)
                result.modified = $0.loadUnaligned(fromByteOffset: 20, as: timespec.self)
            }
        }
        if let bytes = read(0, Int64(ATTR_VOL_FILECOUNT)) { result.fileCount = bytes.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 4, as: UInt32.self) } }
        if let bytes = read(0, Int64(ATTR_VOL_DIRCOUNT)) { result.folderCount = bytes.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 4, as: UInt32.self) } }
        if let bytes = read(0, Int64(ATTR_VOL_CAPABILITIES)) {
            // Four words that say what the volume can do, then four that say which of those are known.
            result.capabilities = bytes.withUnsafeBytes { raw in (0..<4).map { raw.loadUnaligned(fromByteOffset: 4 + 4 * $0, as: UInt32.self) & raw.loadUnaligned(fromByteOffset: 20 + 4 * $0, as: UInt32.self) } }
        }
        if let bytes = read(0, Int64(ATTR_VOL_NAME)) {
            result.name = bytes.withUnsafeBytes { raw in
                let offset = 4 + Int(raw.loadUnaligned(fromByteOffset: 4, as: Int32.self)), length = Int(raw.loadUnaligned(fromByteOffset: 8, as: UInt32.self))
                return length > 1 && offset + length <= raw.count ? String(decoding: raw[offset..<offset + length - 1], as: UTF8.self) : nil
            }
        }
        return result
    }
}

private func store(_ time: timespec, in place: UnsafeMutableRawPointer) {
    // A file system without the time has 0.
    let value = time.tv_sec == 0 ? UTCSeconds(high: 0, low: 0, fraction: 0) : UTCSeconds(seconds: Int64(time.tv_sec), nanoseconds: Int64(time.tv_nsec))
    place.storeBytes(of: value.high, as: UInt16.self)
    place.storeBytes(of: value.low, toByteOffset: 2, as: UInt32.self)
    place.storeBytes(of: value.fraction, toByteOffset: 6, as: UInt16.self)
}

/// What there is to know of a volume, by its number, or by its place from 1 where that isn't 0.
@_cdecl("FSGetVolumeInfo")
public func FSGetVolumeInfo(_ volume: Int16, _ volumeIndex: UInt, _ actualVolume: UnsafeMutablePointer<Int16>?, _ whichInfo: UInt32, _ info: UnsafeMutableRawPointer?,
                            _ volumeName: UnsafeMutableRawPointer?, _ rootDirectory: UnsafeMutableRawPointer?) -> Int16 {
    let volumes = Volumes.all()
    let found = volumeIndex == 0 ? volumes.first { $0.number == volume } : volumeIndex <= volumes.count ? volumes[Int(volumeIndex) - 1] : nil
    guard let found else { return FileCode.noVolume }
    actualVolume?.pointee = found.number
    if let volumeName { store(displayName(found.mountPoint), in: volumeName) }
    if let rootDirectory { store(found.mountPoint, in: rootDirectory) }
    guard let info, whichInfo != 0 else { return 0 }
    var status = statfs()
    guard statfs(found.mountPoint, &status) == 0, let attributes = Volumes.attributes(of: found.mountPoint) else { return FileCode.current }
    let capabilities = attributes.capabilities[0]
    func set<T>(_ bit: UInt32, _ offset: Int, _ value: T) { if whichInfo & bit != 0 { info.storeBytes(of: value, toByteOffset: offset, as: T.self) } }
    if whichInfo & 0x1 != 0 { store(attributes.created, in: info) }
    if whichInfo & 0x2 != 0 { store(attributes.modified, in: info + 8) }
    set(0x4, 16, UInt64(0))
    set(0x8, 24, UInt64(0))
    set(0x10, 32, attributes.fileCount)
    set(0x20, 36, attributes.folderCount)
    set(0x40, 40, status.f_blocks * UInt64(status.f_bsize))
    set(0x40, 48, status.f_bavail * UInt64(status.f_bsize))
    set(0x80, 56, status.f_bsize)
    set(0x80, 60, UInt32(clamping: status.f_blocks))
    set(0x80, 64, UInt32(clamping: status.f_bavail))
    set(0x100, 68, UInt32(0))
    set(0x200, 72, status.f_bsize)
    set(0x400, 76, status.f_bsize)
    set(0x800, 80, UInt32(capabilities & UInt32(VOL_CAP_FMT_PERSISTENTOBJECTIDS) != 0 && capabilities & UInt32(VOL_CAP_FMT_64BIT_OBJECT_IDS) != 0 ? 0 : 2))
    if whichInfo & 0x1000 != 0 { (info + 84).initializeMemory(as: UInt8.self, repeating: 0, count: 32) }
    // The system's volume can't be written, but the data that is part of it can.
    let isLocked = found.kind == "autofs" || found.flags & UInt32(MNT_RDONLY) != 0 && found.number != Volumes.startup
    let isDefault = Volumes.containing(".")?.number == found.number
    set(0x2000, 116, UInt16(capabilities & UInt32(VOL_CAP_FMT_JOURNAL) != 0 ? 0x4000 : 0) | (isLocked ? 0x8000 : 0) | (isDefault ? 0x20 : 0))
    set(0x4000, 118, Volumes.formatNumber(found.kind))
    set(0x4000, 120, UInt16(0x4244))
    set(0x8000, 122, UInt16(1))
    set(0x8000, 124, Int32(0))
    return 0
}

extension Volumes {
    /// The number a kind of file system has had since the older systems.
    static func formatNumber(_ kind: String) -> UInt16 {
        switch kind {
        case "hfs": 0
        case "exfat": 0x7846
        default: 0x6375
        }
    }
}

/// Would set a volume's Finder information or flags, which today's file systems don't keep.
@_cdecl("FSSetVolumeInfo")
public func FSSetVolumeInfo(_ volume: Int16, _ whichInfo: UInt32, _ info: UnsafeRawPointer?) -> Int16 {
    guard Volumes.isKnown(volume) else { return FileCode.noVolume }
    return whichInfo & ~0x3004 == 0 ? 0 : FileCode.badInfo
}

/// What a volume can do, as much as there is room for.
@_cdecl("FSGetVolumeParms")
public func FSGetVolumeParms(_ volume: Int16, _ buffer: UnsafeMutableRawPointer?, _ bufferSize: UInt) -> Int32 {
    guard let found = Volumes.volume(volume), let attributes = Volumes.attributes(of: found.mountPoint) else { return Int32(FileCode.noVolume) }
    guard let buffer else { return Int32(FileCode.parameter) }
    let format = attributes.capabilities[0], calls = attributes.capabilities[1]
    func has(_ capability: Int32, _ words: UInt32, _ bit: Int) -> UInt32 { words & UInt32(bitPattern: capability) != 0 ? 1 << UInt32(bit) : 0 }
    // The newer calls work on every volume, as do long names, links and dates of folders that change.
    let shows = found.kind == "autofs" || found.kind == "nullfs"
    var extended: UInt32 = 1 << 1 | 1 << 5 | 1 << 10 | 1 << 13 | (shows ? 0 : 1 << 18)
    extended |= has(VOL_CAP_FMT_2TB_FILESIZE, format, 4) | has(VOL_CAP_FMT_JOURNAL, format, 19) | has(VOL_CAP_FMT_CASE_SENSITIVE, format, 22) | has(VOL_CAP_FMT_CASE_PRESERVING, format, 23)
    extended |= has(VOL_CAP_FMT_NO_ROOT_TIMES, format, 26) | has(VOL_CAP_INT_EXTENDED_SECURITY, calls, 28) | (found.flags & UInt32(MNT_AUTOMOUNTED) != 0 ? 1 << 14 : 0)
    extended |= found.flags & UInt32(MNT_DONTBROWSE) != 0 && found.number != Volumes.startup ? 1 << 24 : 0
    if let disk = diskDescription(found.device) {
        func says(_ key: CFString) -> Bool? { (disk as NSDictionary)[key] as? Bool }
        extended |= (says(kDADiskDescriptionMediaEjectableKey) == true ? 1 : 0) | (says(kDADiskDescriptionMediaRemovableKey) == true ? 1 << 25 : 0)
        extended |= says(kDADiskDescriptionDeviceInternalKey).map { $0 ? 1 << 21 : 1 << 27 } ?? 0
    }
    var bytes = [UInt8](repeating: 0, count: 44)
    bytes.withUnsafeMutableBytes {
        $0.storeBytes(of: 5, as: Int16.self)
        // A volume that can't find a file by its number for good says more, and one that only shows others' files more still.
        let hasNumbers = found.kind == "apfs" || found.kind == "hfs"
        $0.storeBytes(of: 0x408 | (hasNumbers ? 0 : 0x2808_0000) | (shows ? 0x1000_0000 : 0), toByteOffset: 2, as: Int32.self)
        $0.storeBytes(of: extended, toByteOffset: 24, as: UInt32.self)
        // Characters of a name take three bytes at most.
        $0.storeBytes(of: shows ? 255 : 85, toByteOffset: 36, as: UInt.self)
    }
    let count = min(Int(clamping: bufferSize), 44)
    bytes.withUnsafeBytes { buffer.copyMemory(from: $0.baseAddress!, byteCount: count) }
    if count >= 36 { buffer.storeBytes(of: deviceName(found.device).map { UInt(bitPattern: $0) } ?? 0, toByteOffset: 28, as: UInt.self) }
    return 0
}

/// What Disk Arbitration knows of a device.
private func diskDescription(_ device: String) -> CFDictionary? {
    guard device.hasPrefix("/dev/"), let session = DASessionCreate(nil) else { return nil }
    return DADiskCreateFromBSDName(nil, session, device).flatMap(DADiskCopyDescription)
}

private let deviceNames = Locked<[String: UInt]>([:])

/// A device's name without its folder, in memory that stays.
private func deviceName(_ device: String) -> UnsafePointer<CChar>? {
    guard device.hasPrefix("/dev/") else { return nil }
    let name = String(device.dropFirst(5))
    let address = deviceNames.with { names in
        if let known = names[name] { return known }
        let made = UInt(bitPattern: strdup(name))
        names[name] = made
        return made
    }
    return UnsafePointer(bitPattern: address)
}

/// The URL of a volume's top folder.
@_cdecl("FSCopyURLForVolume")
public func FSCopyURLForVolume(_ vRefNum: Int16, _ url: UnsafeMutablePointer<Unmanaged<CFURL>?>?) -> Int32 {
    guard let volume = Volumes.volume(vRefNum) else { return Int32(FileCode.noVolume) }
    url?.pointee = CFURLCreateWithFileSystemPath(nil, volume.mountPoint as CFString, .cfurlposixPathStyle, true).map(Unmanaged.passRetained)
    return 0
}

/// The name of the disk a volume is on, such as "disk1s2"; nothing for one that isn't on a disk here.
@_cdecl("FSCopyDiskIDForVolume")
public func FSCopyDiskIDForVolume(_ vRefNum: Int16, _ diskID: UnsafeMutablePointer<Unmanaged<CFString>?>?) -> Int32 {
    guard let volume = Volumes.volume(vRefNum), let name = deviceName(volume.device) else { return Int32(FileCode.noVolume) }
    diskID?.pointee = Unmanaged.passRetained(String(cString: name) as CFString)
    return 0
}

/// The volume on a disk, by the disk's name.
@_cdecl("FSGetVolumeForDiskID")
public func FSGetVolumeForDiskID(_ diskID: CFString?, _ vRefNum: UnsafeMutablePointer<Int16>?) -> Int32 {
    guard let diskID, let volume = Volumes.all().first(where: { $0.device == "/dev/" + (diskID as String) }) else { return Int32(FileCode.noVolume) }
    vRefNum?.pointee = volume.number
    return 0
}

/// Writes what a volume's files have in memory to its disk.
@_cdecl("FSFlushVolume")
public func FSFlushVolume(_ vRefNum: Int16) -> Int32 {
    guard let volume = Volumes.volume(vRefNum) else { return Int32(FileCode.noVolume) }
    let folder = open(volume.mountPoint, O_RDONLY)
    guard folder >= 0 else { return 0 }
    defer { close(folder) }
    fsync(folder)
    return 0
}

/// The size of what mounts a server's volume again. QUIRK: that isn't kept for any volume. Observed on macOS 27.0; pinned by TestVolumes.
@_cdecl("FSGetVolumeMountInfoSize")
public func FSGetVolumeMountInfoSize(_ volume: Int16, _ size: UnsafeMutablePointer<UInt>?) -> Int32 { Int32(Volumes.isKnown(volume) ? FileCode.io : FileCode.noVolume) }

/// What mounts a server's volume again, which isn't kept.
@_cdecl("FSGetVolumeMountInfo")
public func FSGetVolumeMountInfo(_ volume: Int16, _ buffer: UnsafeMutablePointer<Int8>?, _ bufferSize: UInt, _ actualSize: UnsafeMutablePointer<UInt>?) -> Int32 {
    FSGetVolumeMountInfoSize(volume, nil)
}

/// Would mount a volume from what FSGetVolumeMountInfo gave.
@_cdecl("FSVolumeMount")
public func FSVolumeMount(_ buffer: UnsafeMutablePointer<Int8>?, _ mountedVolume: UnsafeMutablePointer<Int16>?) -> Int32 { Int32(FileCode.parameter) }

// MARK: - Disk Arbitration's disks

/// The Disk Arbitration disk a volume is on.
@_cdecl("FSCopyDADiskForVolume")
public func FSCopyDADiskForVolume(_ vRefNum: Int16, _ disk: UnsafeMutablePointer<Unmanaged<DADisk>?>?) -> Int32 {
    guard let volume = Volumes.volume(vRefNum), let name = deviceName(volume.device) else { return Int32(FileCode.noVolume) }
    guard let session = DASessionCreate(nil), let made = DADiskCreateFromBSDName(nil, session, name) else { return Int32(FileCode.io) }
    disk?.pointee = Unmanaged.passRetained(made)
    return 0
}

/// The volume on a Disk Arbitration disk.
@_cdecl("FSGetVolumeForDADisk")
public func FSGetVolumeForDADisk(_ disk: DADisk?, _ vRefNum: UnsafeMutablePointer<Int16>?) -> Int32 {
    guard let disk, let name = DADiskGetBSDName(disk) else { return Int32(FileCode.parameter) }
    return FSGetVolumeForDiskID(String(cString: name) as CFString, vRefNum)
}
