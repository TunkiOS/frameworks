// The File Manager's references to files: an FSRef names a file by its number on its volume, which the file system
// turns into a path. Beside them, the result codes and names that all calls on files share.
import CarbonCorePrivate
import CoreFoundation
import Darwin
import Foundation

/// Result codes of the File Manager.
enum FileCode {
    static let diskFull: Int16 = -34, noVolume: Int16 = -35, io: Int16 = -36, badName: Int16 = -37, notOpen: Int16 = -38, endOfFile: Int16 = -39, position: Int16 = -40
    static let tooManyOpen: Int16 = -42, notFound: Int16 = -43, volumeLocked: Int16 = -44, locked: Int16 = -45, busy: Int16 = -47, duplicate: Int16 = -48, alreadyWriting: Int16 = -49
    static let parameter: Int16 = -50, badReference: Int16 = -51, permission: Int16 = -54, writePermission: Int16 = -61, folderNotFound: Int16 = -120, badMove: Int16 = -122
    static let otherVolume: Int16 = -1303
    static let badRef: Int16 = -1401, badForkName: Int16 = -1402, badInfo: Int16 = -1405, notAFolder: Int16 = -1407, notAFile: Int16 = -1409, nameTooLong: Int16 = -1410
    static let missingName: Int16 = -1411, noMoreItems: Int16 = -1417, differentRefs: Int16 = -1420, forkExists: Int16 = -1421, badIteratorFlags: Int16 = -1422
    static let notSupported: Int16 = -1426, noProperty: Int16 = -1428, badPath: Int16 = -2111, accessDenied: Int16 = -5000

    /// The code for what a system call failed with.
    static func code(_ error: Int32) -> Int16 {
        switch error {
        case 0: 0
        case ENOENT, ELOOP, ENOTDIR: notFound
        case EACCES, EPERM: accessDenied
        case EEXIST: duplicate
        case ENOTEMPTY, EBUSY, ETXTBSY: busy
        case EROFS: volumeLocked
        case ENOSPC, EDQUOT: diskFull
        case ENAMETOOLONG: badName
        case EISDIR: notAFile
        case EXDEV: otherVolume
        case EMFILE, ENFILE: tooManyOpen
        case ENOTSUP, EOPNOTSUPP: notSupported
        case EINVAL: parameter
        default: io
        }
    }

    static var current: Int16 { code(errno) }
}

// MARK: - Between references and paths

/// The paths of files on volumes that can't tell the path of a file's number.
private let rememberedPaths = Locked<[FileReferenceKey: String]>([:])

private struct FileReferenceKey: Hashable {
    var volume: Int16
    var node: UInt64
}

/// The files whose numbers don't fit in the 32 bits of a node ID, by the bits that do.
private let longNumbers = Locked<[FileReferenceKey: UInt64]>([:])

/// The node ID of a file, from its number.
func nodeID(_ number: UInt64, on volume: Int16) -> UInt32 {
    let short = UInt32(truncatingIfNeeded: number)
    if number > UInt64(UInt32.max) { longNumbers.with { $0[FileReferenceKey(volume: volume, node: UInt64(short))] = number } }
    return short
}

/// The number of a file, from the node ID that a program was given. A volume's top folder is 2 on every one.
func fileNumber(_ nodeID: UInt32, on volume: Int16) -> UInt64 { longNumbers.with { $0[FileReferenceKey(volume: volume, node: UInt64(nodeID))] } ?? UInt64(nodeID) }

/// The numbers of a file: its own, its folder's, and that of the hard link.
func fileNumbers(_ path: String) -> (node: UInt64, parent: UInt64, link: UInt64)? {
    var status = stat()
    guard lstat(path, &status) == 0 else { return nil }
    var wanted = attrlist()
    wanted.bitmapcount = UInt16(ATTR_BIT_MAP_COUNT)
    wanted.commonattr = attrgroup_t(ATTR_CMN_PARENTID)
    wanted.forkattr = attrgroup_t(ATTR_CMNEXT_LINKID)
    var bytes = [UInt8](repeating: 0, count: 64)
    // The length, then each number.
    guard getattrlist(path, &wanted, &bytes, bytes.count, UInt32(FSOPT_NOFOLLOW | FSOPT_ATTR_CMN_EXTENDED)) == 0 else { return (status.st_ino, 0, status.st_ino) }
    return bytes.withUnsafeBytes { (status.st_ino, $0.loadUnaligned(fromByteOffset: 4, as: UInt64.self), $0.loadUnaligned(fromByteOffset: 12, as: UInt64.self)) }
}

/// The reference for the file at a path, which isn't followed if it is a symbolic link.
func reference(to path: String) -> FileReference? {
    var status = stat()
    guard lstat(path, &status) == 0, let volume = Volumes.number(ofDevice: status.st_dev), let numbers = fileNumbers(path) else { return nil }
    if Volumes.path(ofFile: numbers.link, on: volume) == nil {
        rememberedPaths.with { $0[FileReferenceKey(volume: volume, node: numbers.node)] = realPath(path) ?? path }
    }
    return FileReference(volume: volume, isDirectory: status.st_mode & S_IFMT == S_IFDIR, node: numbers.node, parent: numbers.parent, link: numbers.link)
}

/// The path with the links in its folders followed, but not the last name.
func realPath(_ path: String) -> String? {
    let parts = path.split(separator: "/", omittingEmptySubsequences: true)
    guard let name = parts.last, name != ".", name != ".." else { return realpath(path, nil).map { let result = String(cString: $0); free($0); return result } }
    let folder = path.hasPrefix("/") ? "/" + parts.dropLast().joined(separator: "/") : parts.count == 1 ? "." : parts.dropLast().joined(separator: "/")
    guard let real = realpath(folder, nil) else { return nil }
    defer { free(real) }
    return join(String(cString: real), String(name))
}

func join(_ folder: String, _ name: String) -> String { folder == "/" ? "/" + name : folder + "/" + name }

/// What an FSRef names.
enum Resolved {
    case path(String)
    case failure(Int16)
}

func resolve(_ ref: UnsafeRawPointer?) -> Resolved {
    guard let ref, let reference = FileReference(ref), Volumes.isKnown(reference.volume) else { return .failure(FileCode.badRef) }
    if let path = Volumes.path(ofFile: reference.link, on: reference.volume)
        ?? (reference.link == reference.node ? nil : Volumes.path(ofFile: reference.node, on: reference.volume)) { return .path(path) }
    if let path = rememberedPaths.with({ $0[FileReferenceKey(volume: reference.volume, node: reference.node)] }), access(path, F_OK) == 0 { return .path(path) }
    return .failure(FileCode.notFound)
}

/// The path of the file an FSRef names, if it is there.
func path(of ref: UnsafeRawPointer?) -> String? {
    if case .path(let path) = resolve(ref) { return path }
    return nil
}

/// Does something with the path of an FSRef, or gives what is wrong with the FSRef.
func withPath(_ ref: UnsafeRawPointer?, _ body: (String) -> Int16) -> Int16 {
    switch resolve(ref) {
    case .path(let path): return body(path)
    case .failure(let code): return code
    }
}

/// Stores the reference for the file at a path.
@discardableResult
func store(_ path: String, in ref: UnsafeMutableRawPointer?) -> Int16 {
    guard let ref else { return 0 }
    guard let reference = reference(to: path) else { return FileCode.code(errno == 0 ? EIO : errno) }
    reference.store(in: ref)
    return 0
}

func isDirectory(_ path: String) -> Bool {
    var status = stat()
    return lstat(path, &status) == 0 && status.st_mode & S_IFMT == S_IFDIR
}

// MARK: - Names

/// A file's name for the file system, from the characters a program gave. A slash in a name is a colon on disk.
func fileName(_ length: UInt, _ characters: UnsafePointer<UInt16>?) -> String? {
    guard let characters, length <= 255 else { return nil }
    let units = UnsafeBufferPointer(start: characters, count: Int(length))
    guard !units.contains(0x3A), !units.contains(0) else { return nil }
    let name = String(decoding: units.map { $0 == 0x2F ? 0x3A : $0 }, as: UTF16.self)
    return name == ".." ? nil : name
}

/// A name for the file system, from a string.
func fileName(_ string: CFString) -> String? {
    let units = Array((string as String).utf16)
    return units.isEmpty ? nil : fileName(UInt(units.count), units)
}

/// The name of the file at a path, as programs see it; that of its volume for a volume's top folder.
func displayName(_ path: String) -> [UInt16] {
    if let volume = Volumes.name(mountedAt: path) { return Array(volume.utf16) }
    return (path.split(separator: "/").last ?? "/").utf16.map { $0 == 0x3A ? 0x2F : $0 }
}

/// Stores characters as an HFSUniStr255, a length and at most 255 of them.
func store(_ name: [UInt16], in string: UnsafeMutableRawPointer?) {
    guard let string else { return }
    string.storeBytes(of: UInt16(min(name.count, 255)), as: UInt16.self)
    for (index, unit) in name.prefix(255).enumerated() { string.storeBytes(of: unit, toByteOffset: 2 + 2 * index, as: UInt16.self) }
}

// MARK: - The calls

/// The FSRef of the file at a path, after following symbolic links, and whether it is a folder.
@_cdecl("FSPathMakeRef")
public func FSPathMakeRef(_ path: UnsafePointer<UInt8>?, _ ref: UnsafeMutableRawPointer?, _ isDirectory: UnsafeMutablePointer<UInt8>?) -> Int32 {
    FSPathMakeRefWithOptions(path, 0, ref, isDirectory)
}

/// The FSRef of the file at a path. With kFSPathMakeRefDoNotFollowLeafSymlink a link is what the FSRef is for.
@_cdecl("FSPathMakeRefWithOptions")
public func FSPathMakeRefWithOptions(_ path: UnsafePointer<UInt8>?, _ options: UInt32, _ ref: UnsafeMutableRawPointer?, _ isDirectory: UnsafeMutablePointer<UInt8>?) -> Int32 {
    guard let path else { return Int32(FileCode.badPath) }
    guard let ref else { return Int32(FileCode.parameter) }
    var text = String(cString: path)
    if options & 1 == 0 {
        guard let real = realpath(text, nil) else { return Int32(FileCode.current) }
        text = String(cString: real)
        free(real)
    }
    var status = stat()
    guard !text.isEmpty, lstat(text, &status) == 0 else { return Int32(text.isEmpty ? FileCode.notFound : FileCode.current) }
    if String(cString: path).hasSuffix("/") {
        var target = stat()
        guard stat(text, &target) == 0, target.st_mode & S_IFMT == S_IFDIR else { return Int32(FileCode.notFound) }
    }
    // A path that ends in a slash is for the folder a link names.
    if text.hasSuffix("/"), status.st_mode & S_IFMT == S_IFLNK, let real = realpath(text, nil) {
        text = String(cString: real)
        free(real)
    }
    guard let made = reference(to: text) else { return Int32(FileCode.io) }
    made.store(in: ref)
    isDirectory?.pointee = made.isDirectory ? 1 : 0
    return 0
}

/// The path of the file an FSRef names, in UTF-8 with a zero at its end.
///
/// QUIRK: too little room gives fnfErr. Observed on macOS 27.0; pinned by TestFileReferences.
@_cdecl("FSRefMakePath")
public func FSRefMakePath(_ ref: UnsafeRawPointer?, _ path: UnsafeMutablePointer<UInt8>?, _ pathBufferSize: UInt32) -> Int32 {
    Int32(withPath(ref) { found in
        guard let path else { return FileCode.parameter }
        let bytes = Array(found.utf8) + [0]
        guard bytes.count <= Int(pathBufferSize) else { return FileCode.notFound }
        for (index, byte) in bytes.enumerated() { path[index] = byte }
        return 0
    })
}

/// Whether an FSRef names a file that is there.
@_cdecl("FSIsFSRefValid")
public func FSIsFSRefValid(_ ref: UnsafeRawPointer?) -> UInt8 { path(of: ref) == nil ? 0 : 1 }

/// Compares what two FSRefs name: 0 for the same file, else an error that says how they differ.
@_cdecl("FSCompareFSRefs")
public func FSCompareFSRefs(_ ref1: UnsafeRawPointer?, _ ref2: UnsafeRawPointer?) -> Int16 {
    guard let ref1, let ref2, let a = FileReference(ref1), let b = FileReference(ref2) else { return FileCode.badRef }
    return a.volume != b.volume ? FileCode.otherVolume : a.node == b.node ? 0 : FileCode.differentRefs
}

/// The FSRef of a file by its name in a folder.
///
/// QUIRK: an empty name is the folder itself. Observed on macOS 27.0; pinned by TestFileReferences.
@_cdecl("FSMakeFSRefUnicode")
public func FSMakeFSRefUnicode(_ parentRef: UnsafeRawPointer?, _ nameLength: UInt, _ name: UnsafePointer<UInt16>?, _ textEncodingHint: UInt32, _ newRef: UnsafeMutableRawPointer?) -> Int16 {
    withPath(parentRef) { folder in
        guard isDirectory(folder) else { return FileCode.folderNotFound }
        guard newRef != nil else { return FileCode.badRef }
        guard let name = fileName(nameLength, name) else { return FileCode.badName }
        let path = name.isEmpty || name == "." ? folder : join(folder, name)
        var status = stat()
        guard lstat(path, &status) == 0 else { return errno == ENAMETOOLONG ? FileCode.notFound : FileCode.current }
        return store(path, in: newRef)
    }
}

/// The FSRef of a file by its number on a volume.
@_cdecl("FSResolveNodeID")
public func FSResolveNodeID(_ volume: Int16, _ nodeID: UInt32, _ newRef: UnsafeMutableRawPointer?) -> Int32 {
    guard Volumes.isKnown(volume) else { return Int32(FileCode.noVolume) }
    guard let path = Volumes.path(ofFile: fileNumber(nodeID, on: volume), on: volume) else { return Int32(FileCode.notFound) }
    return Int32(store(path, in: newRef))
}

/// A string with the characters of an HFSUniStr255.
@_cdecl("FSCreateStringFromHFSUniStr")
public func FSCreateStringFromHFSUniStr(_ alloc: CFAllocator?, _ uniStr: UnsafeRawPointer?) -> Unmanaged<CFString>? {
    guard let uniStr else { return nil }
    let units = (0..<Int(min(uniStr.loadUnaligned(as: UInt16.self), 255))).map { uniStr.loadUnaligned(fromByteOffset: 2 + 2 * $0, as: UInt16.self) }
    return CFStringCreateWithCharacters(alloc, units, units.count).map(Unmanaged.passRetained)
}

/// Stores a string of at most 255 characters as an HFSUniStr255.
@_cdecl("FSGetHFSUniStrFromString")
public func FSGetHFSUniStrFromString(_ theString: CFString?, _ uniStr: UnsafeMutableRawPointer?) -> Int32 {
    guard let theString, let uniStr else { return Int32(FileCode.parameter) }
    let units = Array((theString as String).utf16)
    guard units.count <= 255 else { return Int32(FileCode.nameTooLong) }
    store(units, in: uniStr)
    return 0
}
