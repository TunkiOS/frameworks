import Foundation
import DiskArbitrationPrivate

// What the system says is mounted, read through the C library.

/// The text of a fixed-size field of C characters.
private func text<Field>(_ field: Field) -> String {
    withUnsafeBytes(of: field) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
}

/// The name of the volume mounted at a path, or nil if the system gives none.
private func volumeName(at path: String) -> String? {
    var request = attrlist()
    request.bitmapcount = UInt16(ATTR_BIT_MAP_COUNT)
    request.volattr = attrgroup_t(ATTR_VOL_INFO) | attrgroup_t(ATTR_VOL_NAME)
    // The answer is its own length, then where the name is from there on, and how long with its end.
    var buffer = [UInt8](repeating: 0, count: 4 + 8 + Int(NAME_MAX) * 3 + 1)
    guard getattrlist(path, &request, &buffer, buffer.count, 0) == 0 else { return nil }
    return buffer.withUnsafeBytes { bytes -> String? in
        let offset = Int(bytes.loadUnaligned(fromByteOffset: 4, as: Int32.self)), length = Int(bytes.loadUnaligned(fromByteOffset: 8, as: UInt32.self))
        guard offset >= 0, length > 0, 4 + offset + length <= bytes.count else { return nil }
        return String(decoding: bytes[(4 + offset)..<(4 + offset + length)].prefix { $0 != 0 }, as: UTF8.self)
    }
}

/// The file systems that are mounted now.
func currentMounts() -> MountTable {
    var list: UnsafeMutablePointer<statfs>?
    let count = getmntinfo(&list, MNT_NOWAIT)
    guard count > 0, let list else { return MountTable([]) }
    return MountTable((0..<Int(count)).map { index in
        let entry = list[index]
        let path = text(entry.f_mntonname)
        return Mount(path: path, kind: text(entry.f_fstypename), source: text(entry.f_mntfromname),
                     isReadOnly: entry.f_flags & UInt32(MNT_RDONLY) != 0, isLocal: entry.f_flags & UInt32(MNT_LOCAL) != 0,
                     size: Int64(entry.f_blocks) * Int64(entry.f_bsize), blockSize: Int64(entry.f_bsize), name: volumeName(at: path))
    })
}

/// The numbers of a disk's device file, or nil if it has none.
func deviceNumbers(of name: DiskName) -> DeviceNumbers? {
    var info = stat()
    guard stat(name.devicePath, &info) == 0 else { return nil }
    return DeviceNumbers(major: Int64((info.st_rdev >> 24) & 0xff), minor: Int64(info.st_rdev & 0xff_ffff))
}

/// A path with its links followed, or as it is where nothing is there.
func resolved(_ path: String) -> String {
    guard let real = realpath(path, nil) else { return path }
    defer { free(real) }
    return String(cString: real)
}
