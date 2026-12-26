// The File Manager's forks: the bytes of a file and its resources, open under reference numbers.
import CarbonCorePrivate
import CoreFoundation
import Darwin

/// A fork of a file by its name: no name is the data fork's.
enum ForkName {
    case data, resource

    static let resourceName = Array("RESOURCE_FORK".utf16)

    init?(_ length: UInt, _ characters: UnsafePointer<UInt16>?) {
        guard length > 0, let characters else { self = .data; return }
        guard Array(UnsafeBufferPointer(start: characters, count: Int(clamping: length))) == Self.resourceName else { return nil }
        self = .resource
    }

    var characters: [UInt16] { self == .data ? [] : Self.resourceName }
    func path(in file: String) -> String { self == .data ? file : file + "/..namedfork/rsrc" }
}

/// The open forks.
enum Forks {

    struct OpenFork {
        var file: Int32
        var name: ForkName
        var reference: FileReference
        var permission: Int8
        var canWrite: Bool
        /// Whether it is open so that others may write too.
        var isShared: Bool
        var mark: Int64 = 0
        var isModified = false

        var end: Int64 {
            var status = stat()
            return fstat(file, &status) == 0 ? Int64(status.st_size) : 0
        }

        var physicalEnd: Int64 {
            var status = stat()
            return fstat(file, &status) == 0 ? Int64(status.st_blocks) * 512 : 0
        }
    }

    private static let open = Locked<[Int32: OpenFork]>([:])

    static func fork(_ number: Int32) -> OpenFork? { open.with { $0[number] } }

    static func change(_ number: Int32, _ body: (inout OpenFork) -> Void) { open.with { if var fork = $0[number] { body(&fork); $0[number] = fork } } }

    /// The open forks after a number, in the order of their numbers.
    static func next(after number: Int32, on volume: Int16) -> (number: Int32, fork: OpenFork)? {
        open.with { forks in
            forks.keys.sorted().first { $0 > number && (volume == 0 || forks[$0]?.reference.volume == volume) }.map { ($0, forks[$0]!) }
        }
    }

    /// Opens a fork, or gives what is wrong.
    ///
    /// QUIRK: one writer at a time, unless all ask to share, and any number of readers. fsCurPerm asks to write, and reads where it may not.
    /// Observed on macOS 27.0; pinned by TestForks.
    static func open(_ path: String, _ name: ForkName, _ permission: Int8, _ number: UnsafeMutablePointer<Int32>?) -> Int16 {
        guard let reference = reference(to: path) else { return FileCode.current }
        guard !reference.isDirectory else { return FileCode.notAFile }
        let isShared = permission == 4, wantsWriting = permission != 1
        var status = stat()
        let isLocked = lstat(path, &status) == 0 && status.st_flags & UInt32(UF_IMMUTABLE | SF_IMMUTABLE) != 0
        let fork = name.path(in: path)
        return open.with { forks in
            let others = forks.values.filter { $0.reference == reference && $0.name == name && $0.canWrite }
            var canWrite = wantsWriting, result = FileCode.alreadyWriting
            if wantsWriting, others.contains(where: { !$0.isShared || !isShared }) {
                canWrite = false
            } else if wantsWriting, isLocked {
                (canWrite, result) = (false, FileCode.permission)
            }
            var file: Int32 = -1
            if canWrite {
                file = Darwin.open(fork, O_RDWR | (name == .resource ? O_CREAT : 0), 0o644)
                if file < 0 { (canWrite, result) = (false, FileCode.current) }
            }
            if file < 0 {
                guard !wantsWriting || permission == 0 else { return result }
                file = Darwin.open(fork, O_RDONLY)
                guard file >= 0 else {
                    // A file without resources has nothing to read.
                    return name == .resource && errno == ENOENT ? FileCode.endOfFile : FileCode.current
                }
                if name == .resource, lseek(file, 0, SEEK_END) == 0 { close(file); return FileCode.endOfFile }
            }
            fcntl(file, F_SETFD, FD_CLOEXEC)
            var next: Int32 = 2
            while forks[next] != nil { next += 1 }
            forks[next] = OpenFork(file: file, name: name, reference: reference, permission: canWrite ? 3 : 1, canWrite: canWrite, isShared: isShared)
            number?.pointee = next
            return 0
        }
    }

    static func close(_ number: Int32) -> Int16 {
        guard let fork = open.with({ $0.removeValue(forKey: number) }) else { return FileCode.notOpen }
        return Darwin.close(fork.file) == 0 ? 0 : FileCode.current
    }
}

// MARK: - A file's forks

/// The name of a file's data fork, which has no characters.
@_cdecl("FSGetDataForkName")
public func FSGetDataForkName(_ dataForkName: UnsafeMutableRawPointer?) -> Int16 {
    guard let dataForkName else { return FileCode.parameter }
    store([], in: dataForkName)
    return 0
}

/// The name of a file's resource fork.
@_cdecl("FSGetResourceForkName")
public func FSGetResourceForkName(_ resourceForkName: UnsafeMutableRawPointer?) -> Int16 {
    guard let resourceForkName else { return FileCode.parameter }
    store(ForkName.resourceName, in: resourceForkName)
    return 0
}

/// Would make a fork in a file. Every file has the two there are; one with bytes in it gives errFSForkExists.
@_cdecl("FSCreateFork")
public func FSCreateFork(_ ref: UnsafeRawPointer?, _ forkNameLength: UInt, _ forkName: UnsafePointer<UInt16>?) -> Int16 {
    withPath(ref) { path in
        guard let name = ForkName(forkNameLength, forkName), !isDirectory(path) else { return FileCode.badForkName }
        var status = stat()
        guard lstat(path, &status) == 0 else { return FileCode.current }
        let size = name == .data ? Int(status.st_size) : getxattr(path, XATTR_RESOURCEFORK_NAME, nil, 0, 0, XATTR_NOFOLLOW)
        return size > 0 ? FileCode.forkExists : 0
    }
}

/// Takes the bytes out of a fork of a file.
@_cdecl("FSDeleteFork")
public func FSDeleteFork(_ ref: UnsafeRawPointer?, _ forkNameLength: UInt, _ forkName: UnsafePointer<UInt16>?) -> Int16 {
    guard let name = ForkName(forkNameLength, forkName) else { return FileCode.badForkName }
    return withPath(ref) { path in
        guard !isDirectory(path) else { return FileCode.notAFile }
        switch name {
        case .data: return truncate(path, 0) == 0 ? 0 : FileCode.current
        case .resource: return removexattr(path, XATTR_RESOURCEFORK_NAME, XATTR_NOFOLLOW) == 0 || errno == ENOATTR ? 0 : FileCode.current
        }
    }
}

/// The next fork of a file: its data, then its resources. A folder has none.
@_cdecl("FSIterateForks")
public func FSIterateForks(_ ref: UnsafeRawPointer?, _ forkIterator: UnsafeMutableRawPointer?, _ forkName: UnsafeMutableRawPointer?, _ forkSize: UnsafeMutablePointer<Int64>?,
                           _ forkPhysicalSize: UnsafeMutablePointer<UInt64>?) -> Int16 {
    guard let forkIterator else { return FileCode.parameter }
    return withPath(ref) { path in
        let place = forkIterator.loadUnaligned(as: Int32.self)
        guard place == 0 || place == 1, !isDirectory(path) else { return FileCode.noMoreItems }
        forkIterator.storeBytes(of: place + 1, as: Int32.self)
        let sizes = forkSizes(path), size = place == 0 ? sizes.data : sizes.resource
        store(place == 0 ? [] : ForkName.resourceName, in: forkName)
        forkSize?.pointee = Int64(clamping: size.logical)
        forkPhysicalSize?.pointee = size.physical
        return 0
    }
}

// MARK: - Opening and closing

/// Opens a fork of a file.
@_cdecl("FSOpenFork")
public func FSOpenFork(_ ref: UnsafeRawPointer?, _ forkNameLength: UInt, _ forkName: UnsafePointer<UInt16>?, _ permissions: Int8, _ forkRefNum: UnsafeMutablePointer<Int32>?) -> Int16 {
    guard let name = ForkName(forkNameLength, forkName) else { return FileCode.badForkName }
    return withPath(ref) { Forks.open($0, name, permissions, forkRefNum) }
}

/// Makes a file and opens one of its forks.
@_cdecl("FSCreateFileAndOpenForkUnicode")
public func FSCreateFileAndOpenForkUnicode(_ parentRef: UnsafeRawPointer?, _ nameLength: UInt, _ name: UnsafePointer<UInt16>?, _ whichInfo: UInt32, _ catalogInfo: UnsafeRawPointer?,
                                           _ forkNameLength: UInt, _ forkName: UnsafePointer<UInt16>?, _ permissions: Int8, _ forkRefNum: UnsafeMutablePointer<Int32>?,
                                           _ newRef: UnsafeMutableRawPointer?) -> Int32 {
    guard let fork = ForkName(forkNameLength, forkName) else { return Int32(FileCode.badForkName) }
    return withUnsafeTemporaryAllocation(byteCount: FileReference.size, alignment: 8) { made in
        let status = FSCreateFileUnicode(parentRef, nameLength, name, whichInfo, catalogInfo, made.baseAddress, nil)
        guard status == 0 else { return Int32(status) }
        newRef?.copyMemory(from: made.baseAddress!, byteCount: FileReference.size)
        return Int32(withPath(made.baseAddress) { Forks.open($0, fork, permissions, forkRefNum) })
    }
}

/// Closes a fork.
@_cdecl("FSCloseFork")
public func FSCloseFork(_ forkRefNum: Int32) -> Int16 { Forks.close(forkRefNum) }

// MARK: - Reading and writing

/// Reads from a fork. Less than was asked for, at the end, comes with eofErr.
///
/// QUIRK: a place before the start gives posErr and leaves the mark at the start; one past the end leaves it at the end. Observed on macOS 27.0;
/// pinned by TestForks.
@_cdecl("FSReadFork")
public func FSReadFork(_ forkRefNum: Int32, _ positionMode: UInt16, _ positionOffset: Int64, _ requestCount: UInt, _ buffer: UnsafeMutableRawPointer?, _ actualCount: UnsafeMutablePointer<UInt>?) -> Int16 {
    guard let fork = Forks.fork(forkRefNum) else { return FileCode.notOpen }
    actualCount?.pointee = 0
    let end = fork.end
    guard let place = ForkPositioning.place(mode: positionMode, offset: positionOffset, mark: fork.mark, end: end) else {
        Forks.change(forkRefNum) { $0.mark = 0 }
        return FileCode.position
    }
    guard place <= end else { Forks.change(forkRefNum) { $0.mark = end }; return FileCode.endOfFile }
    guard requestCount > 0, let buffer else { Forks.change(forkRefNum) { $0.mark = place }; return requestCount == 0 ? 0 : FileCode.parameter }
    let wanted = min(Int(clamping: requestCount), Int(end - place)), newLine = ForkPositioning.newLine(mode: positionMode)
    // What is after the line stays out of the program's memory.
    let line = newLine.map { _ in UnsafeMutableRawPointer.allocate(byteCount: max(wanted, 1), alignment: 1) }
    defer { line?.deallocate() }
    let into = line ?? buffer
    var count = 0
    while count < wanted {
        let read = pread(fork.file, into + count, min(wanted - count, 1 << 30), off_t(place) + off_t(count))
        if read < 0, errno == EINTR { continue }
        guard read > 0 else { if read < 0 { Forks.change(forkRefNum) { $0.mark = place + Int64(count) }; return FileCode.current }; break }
        count += read
    }
    var isEnd = count < Int(clamping: requestCount)
    if let newLine, let line {
        if let index = UnsafeRawBufferPointer(start: line, count: count).firstIndex(of: newLine) { (count, isEnd) = (index + 1, false) }
        buffer.copyMemory(from: line, byteCount: count)
    }
    Forks.change(forkRefNum) { $0.mark = place + Int64(count) }
    actualCount?.pointee = UInt(count)
    return isEnd ? FileCode.endOfFile : 0
}

/// Writes to a fork, which grows for what goes past its end.
@_cdecl("FSWriteFork")
public func FSWriteFork(_ forkRefNum: Int32, _ positionMode: UInt16, _ positionOffset: Int64, _ requestCount: UInt, _ buffer: UnsafeRawPointer?, _ actualCount: UnsafeMutablePointer<UInt>?) -> Int16 {
    guard let fork = Forks.fork(forkRefNum) else { return FileCode.notOpen }
    actualCount?.pointee = 0
    guard fork.canWrite else { return FileCode.writePermission }
    guard let place = ForkPositioning.place(mode: positionMode, offset: positionOffset, mark: fork.mark, end: fork.end) else { return FileCode.position }
    guard requestCount > 0, let buffer else { return requestCount == 0 ? 0 : FileCode.parameter }
    let wanted = Int(clamping: requestCount)
    var count = 0, status: Int16 = 0
    while count < wanted {
        let written = pwrite(fork.file, buffer + count, min(wanted - count, 1 << 30), off_t(place) + off_t(count))
        if written < 0, errno == EINTR { continue }
        guard written > 0 else { status = written < 0 ? FileCode.current : FileCode.io; break }
        count += written
    }
    Forks.change(forkRefNum) { $0.mark = place + Int64(count); $0.isModified = true }
    actualCount?.pointee = UInt(count)
    return status
}

/// Where a fork's mark is.
@_cdecl("FSGetForkPosition")
public func FSGetForkPosition(_ forkRefNum: Int32, _ position: UnsafeMutablePointer<Int64>?) -> Int16 {
    guard let fork = Forks.fork(forkRefNum) else { return FileCode.notOpen }
    position?.pointee = fork.mark
    return 0
}

/// Moves a fork's mark. Past the end it stops there, with eofErr.
///
/// QUIRK: so it does for a place before the start that is counted from the mark or the end, but one counted from the start gives posErr and
/// moves the mark to it. Observed on macOS 27.0; pinned by TestForks.
@_cdecl("FSSetForkPosition")
public func FSSetForkPosition(_ forkRefNum: Int32, _ positionMode: UInt16, _ positionOffset: Int64) -> Int16 {
    guard let fork = Forks.fork(forkRefNum) else { return FileCode.notOpen }
    let end = fork.end, place = ForkPositioning.place(mode: positionMode, offset: positionOffset, mark: fork.mark, end: end)
    guard let place, place <= end else {
        let isBeforeStart = place == nil && positionMode & 3 == 1
        Forks.change(forkRefNum) { $0.mark = isBeforeStart ? 0 : end }
        return isBeforeStart ? FileCode.position : FileCode.endOfFile
    }
    Forks.change(forkRefNum) { $0.mark = place }
    return 0
}

/// How many bytes a fork has.
@_cdecl("FSGetForkSize")
public func FSGetForkSize(_ forkRefNum: Int32, _ forkSize: UnsafeMutablePointer<Int64>?) -> Int16 {
    guard let fork = Forks.fork(forkRefNum) else { return FileCode.badReference }
    forkSize?.pointee = fork.end
    return 0
}

/// Makes a fork end somewhere. The mark goes there if it was past it.
@_cdecl("FSSetForkSize")
public func FSSetForkSize(_ forkRefNum: Int32, _ positionMode: UInt16, _ positionOffset: Int64) -> Int16 {
    guard let fork = Forks.fork(forkRefNum) else { return FileCode.badReference }
    guard fork.canWrite else { return FileCode.writePermission }
    guard let place = ForkPositioning.place(mode: positionMode, offset: positionOffset, mark: fork.mark, end: fork.end) else { return FileCode.position }
    guard ftruncate(fork.file, off_t(place)) == 0 else { return FileCode.current }
    Forks.change(forkRefNum) { $0.mark = min($0.mark, place); $0.isModified = true }
    return 0
}

/// Sets disk space aside for a fork, whose size stays, and gives how much was.
@_cdecl("FSAllocateFork")
public func FSAllocateFork(_ forkRefNum: Int32, _ flags: UInt16, _ positionMode: UInt16, _ positionOffset: Int64, _ requestCount: UInt64, _ actualCount: UnsafeMutablePointer<UInt64>?) -> Int16 {
    guard let fork = Forks.fork(forkRefNum) else { return FileCode.notOpen }
    guard fork.canWrite else { return FileCode.writePermission }
    guard let place = ForkPositioning.place(mode: positionMode, offset: positionOffset, mark: fork.mark, end: fork.end) else { return FileCode.position }
    // QUIRK: space that the fork has already doesn't count. Observed on macOS 27.0; pinned by TestForks.
    let needed = max(0, place + Int64(clamping: requestCount) - fork.physicalEnd)
    actualCount?.pointee = UInt64(needed)
    guard needed > 0 else { return 0 }
    var request = fstore_t(fst_flags: UInt32(F_ALLOCATEALL), fst_posmode: F_PEOFPOSMODE, fst_offset: 0, fst_length: off_t(needed), fst_bytesalloc: 0)
    // A file system that can't set space aside gives it when the bytes come.
    return fcntl(fork.file, F_PREALLOCATE, &request) == 0 || errno != ENOSPC ? 0 : FileCode.diskFull
}

/// Writes what a fork has in memory to its disk.
@_cdecl("FSFlushFork")
public func FSFlushFork(_ forkRefNum: Int32) -> Int16 {
    guard let fork = Forks.fork(forkRefNum) else { return FileCode.badReference }
    guard fsync(fork.file) == 0 || errno == ENOTSUP || errno == EINVAL else { return FileCode.current }
    Forks.change(forkRefNum) { $0.isModified = false }
    return 0
}

/// What there is to know of an open fork: of a reference number, or of the next of a volume's after an iterator that starts at 0.
@_cdecl("FSGetForkCBInfo")
public func FSGetForkCBInfo(_ desiredRefNum: Int32, _ volume: Int16, _ iterator: UnsafeMutablePointer<Int16>?, _ actualRefNum: UnsafeMutablePointer<Int32>?, _ forkInfo: UnsafeMutableRawPointer?,
                            _ ref: UnsafeMutableRawPointer?, _ outForkName: UnsafeMutableRawPointer?) -> Int16 {
    let number: Int32, fork: Forks.OpenFork
    if desiredRefNum != 0 {
        guard let found = Forks.fork(desiredRefNum) else { return FileCode.notOpen }
        (number, fork) = (desiredRefNum, found)
    } else {
        guard let iterator else { return FileCode.parameter }
        guard let found = Forks.next(after: Int32(iterator.pointee), on: volume) else { return FileCode.noMoreItems }
        (number, fork) = found
        iterator.pointee = Int16(clamping: number)
    }
    actualRefNum?.pointee = number
    if let ref { fork.reference.store(in: ref) }
    if let outForkName { store(fork.name.characters, in: outForkName) }
    guard let forkInfo else { return 0 }
    var flags: UInt8 = 0x48
    if fork.canWrite { flags |= 0x01 }
    if fork.name == .resource { flags |= 0x02 }
    if fork.isShared { flags |= 0x10 }
    if fork.isModified { flags |= 0x80 }
    forkInfo.storeBytes(of: flags, as: UInt8.self)
    forkInfo.storeBytes(of: fork.permission, toByteOffset: 1, as: Int8.self)
    forkInfo.storeBytes(of: fork.reference.volume, toByteOffset: 2, as: Int16.self)
    forkInfo.storeBytes(of: nodeID(fork.reference.node, on: fork.reference.volume), toByteOffset: 8, as: UInt32.self)
    forkInfo.storeBytes(of: 0, toByteOffset: 12, as: UInt32.self)
    forkInfo.storeBytes(of: fork.mark, toByteOffset: 16, as: Int64.self)
    forkInfo.storeBytes(of: fork.end, toByteOffset: 24, as: Int64.self)
    forkInfo.storeBytes(of: fork.physicalEnd, toByteOffset: 32, as: Int64.self)
    forkInfo.storeBytes(of: 0, toByteOffset: 40, as: UInt64.self)
    return 0
}

// MARK: - Locking a range

/// Would keep others from a part of a fork.
///
/// QUIRK: volumes of this computer give errFSOperationNotSupported. Observed on macOS 27.0; pinned by TestForks.
@_cdecl("FSLockRange")
public func FSLockRange(_ forkRefNum: Int32, _ positionMode: UInt16, _ positionOffset: Int64, _ requestCount: UInt64, _ rangeStart: UnsafeMutablePointer<UInt64>?) -> Int32 {
    Int32(Forks.fork(forkRefNum) == nil ? FileCode.notOpen : FileCode.notSupported)
}

/// Would let others at a part of a fork that FSLockRange kept them from.
@_cdecl("FSUnlockRange")
public func FSUnlockRange(_ forkRefNum: Int32, _ positionMode: UInt16, _ positionOffset: Int64, _ requestCount: UInt64, _ rangeStart: UnsafeMutablePointer<UInt64>?) -> Int32 {
    Int32(Forks.fork(forkRefNum) == nil ? FileCode.notOpen : FileCode.notSupported)
}
