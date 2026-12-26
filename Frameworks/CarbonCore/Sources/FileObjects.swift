// The File Manager's files and folders: making, naming, moving and deleting them, and going through a folder.
import CarbonCorePrivate
import CoreFoundation
import Darwin

private func exists(_ path: String) -> Bool {
    var status = stat()
    return lstat(path, &status) == 0
}

private func isLocked(_ path: String) -> Bool {
    var status = stat()
    return lstat(path, &status) == 0 && status.st_flags & UInt32(UF_IMMUTABLE | SF_IMMUTABLE) != 0
}

// MARK: - Making

/// Makes something new in a folder, sets what it is to have, and stores its FSRef.
private func make(_ parentRef: UnsafeRawPointer?, _ nameLength: UInt, _ name: UnsafePointer<UInt16>?, _ which: UInt32, _ info: UnsafeRawPointer?, _ newRef: UnsafeMutableRawPointer?,
                  _ create: (String) -> Bool) -> Int16 {
    guard canSet(which) else { return FileCode.badInfo }
    return withPath(parentRef) { folder in
        guard isDirectory(folder) else { return FileCode.notAFolder }
        guard nameLength > 0 else { return FileCode.missingName }
        guard let name = fileName(nameLength, name), name != "." else { return FileCode.badName }
        let path = join(folder, name)
        guard create(path) else { return FileCode.current }
        let status = setInformation(path, which, info)
        guard status == 0 else { remove(path); return status }
        return store(path, in: newRef)
    }
}

/// Makes a file without bytes in a folder.
@_cdecl("FSCreateFileUnicode")
public func FSCreateFileUnicode(_ parentRef: UnsafeRawPointer?, _ nameLength: UInt, _ name: UnsafePointer<UInt16>?, _ whichInfo: UInt32, _ catalogInfo: UnsafeRawPointer?,
                                _ newRef: UnsafeMutableRawPointer?, _ newSpec: UnsafeMutableRawPointer?) -> Int16 {
    make(parentRef, nameLength, name, whichInfo, catalogInfo, newRef) { path in
        let file = open(path, O_CREAT | O_EXCL | O_WRONLY, 0o666)
        if file >= 0 { close(file) }
        return file >= 0
    }
}

/// Makes a folder in a folder, and gives its number.
@_cdecl("FSCreateDirectoryUnicode")
public func FSCreateDirectoryUnicode(_ parentRef: UnsafeRawPointer?, _ nameLength: UInt, _ name: UnsafePointer<UInt16>?, _ whichInfo: UInt32, _ catalogInfo: UnsafeRawPointer?,
                                     _ newRef: UnsafeMutableRawPointer?, _ newSpec: UnsafeMutableRawPointer?, _ newDirID: UnsafeMutablePointer<UInt32>?) -> Int16 {
    make(parentRef, nameLength, name, whichInfo, catalogInfo, newRef) { path in
        guard mkdir(path, 0o777) == 0 else { return false }
        if let newDirID, let made = reference(to: path) { newDirID.pointee = nodeID(made.node, on: made.volume) }
        return true
    }
}

// MARK: - Deleting

private func delete(_ ref: UnsafeRawPointer?, evenIfOpen: Bool) -> Int16 {
    withPath(ref) { path in
        guard !isLocked(path) else { return FileCode.locked }
        // A file that any program has open stays, unless the caller doesn't mind.
        let flags = (isDirectory(path) ? AT_REMOVEDIR : 0) | (evenIfOpen ? 0 : AT_NODELETEBUSY)
        return unlinkat(AT_FDCWD, path, flags) == 0 ? 0 : FileCode.current
    }
}

/// Deletes a file that isn't open, or an empty folder.
@_cdecl("FSDeleteObject")
public func FSDeleteObject(_ ref: UnsafeRawPointer?) -> Int16 { delete(ref, evenIfOpen: false) }

/// Deletes a file, which goes on for those who have it open, or an empty folder.
@_cdecl("FSUnlinkObject")
public func FSUnlinkObject(_ ref: UnsafeRawPointer?) -> Int16 { delete(ref, evenIfOpen: true) }

// MARK: - Moving and naming

/// Gives a file another path on its volume, where there is nothing yet.
private func rename(_ path: String, to target: String) -> Int16 {
    if exists(target) {
        // A name that differs only in its case is the same file's.
        guard let a = fileNumbers(path), let b = fileNumbers(target), a.link == b.link else { return FileCode.duplicate }
        return Darwin.rename(path, target) == 0 ? 0 : FileCode.current
    }
    return Darwin.rename(path, target) == 0 ? 0 : FileCode.current
}

/// Moves a file or a folder into a folder on the same volume. The FSRef is still good after.
@_cdecl("FSMoveObject")
public func FSMoveObject(_ ref: UnsafeRawPointer?, _ destDirectory: UnsafeRawPointer?, _ newRef: UnsafeMutableRawPointer?) -> Int16 {
    withPath(ref) { path in
        withPath(destDirectory) { folder in
            guard isDirectory(folder) else { return FileCode.notAFolder }
            guard Volumes.containing(path)?.number == Volumes.containing(folder)?.number else { return FileCode.otherVolume }
            guard folder != path, !folder.hasPrefix(path + "/") else { return FileCode.badMove }
            let target = join(folder, String(path.split(separator: "/").last ?? ""))
            let status = target == path ? 0 : rename(path, to: target)
            return status == 0 ? store(target, in: newRef) : status
        }
    }
}

/// Gives a file or a folder another name.
@_cdecl("FSRenameUnicode")
public func FSRenameUnicode(_ ref: UnsafeRawPointer?, _ nameLength: UInt, _ name: UnsafePointer<UInt16>?, _ textEncodingHint: UInt32, _ newRef: UnsafeMutableRawPointer?) -> Int16 {
    withPath(ref) { path in
        guard nameLength > 0 else { return FileCode.missingName }
        guard let name = fileName(nameLength, name), name != "." else { return FileCode.badName }
        guard !isLocked(path) else { return FileCode.locked }
        let target = "/" + (path.split(separator: "/").dropLast().map(String.init) + [name]).joined(separator: "/")
        let status = rename(path, to: target)
        return status == 0 ? store(target, in: newRef) : status
    }
}

/// Exchanges the bytes of two files.
///
/// QUIRK: a volume that can't, as today's can't, gives paramErr. Observed on macOS 27.0; pinned by TestFileObjects.
@_cdecl("FSExchangeObjects")
public func FSExchangeObjects(_ ref: UnsafeRawPointer?, _ destRef: UnsafeRawPointer?) -> Int16 {
    withPath(ref) { path in
        withPath(destRef) { other in
            exchangedata(path, other, 0) == 0 ? 0 : errno == ENOTSUP ? FileCode.parameter : FileCode.current
        }
    }
}

// MARK: - Going through a folder

/// What an FSIterator points to: a folder that is open.
private final class FolderIterator {
    let folder: String
    let stream: UnsafeMutablePointer<DIR>

    init?(_ folder: String) {
        guard let stream = opendir(folder) else { return nil }
        self.folder = folder
        self.stream = stream
    }

    deinit { closedir(stream) }

    static func at(_ pointer: UnsafeRawPointer?) -> FolderIterator? { pointer.map { Unmanaged<FolderIterator>.fromOpaque($0).takeUnretainedValue() } }

    func next() -> String? {
        while let entry = readdir(stream) {
            let name = Volumes.text(entry.pointee.d_name)
            if name != ".", name != ".." { return join(folder, name) }
        }
        return nil
    }
}

/// Starts to go through a folder's items.
///
/// To go through all folders below one takes the top folder of the startup volume; others give errFSBadIteratorFlags.
@_cdecl("FSOpenIterator")
public func FSOpenIterator(_ container: UnsafeRawPointer?, _ iteratorFlags: UInt32, _ iterator: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    withPath(container) { path in
        guard isDirectory(path) else { return FileCode.notAFolder }
        guard iteratorFlags == 0 || iteratorFlags == 2 || (iteratorFlags == 1 && path == "/") else { return FileCode.badIteratorFlags }
        guard let iterator else { return FileCode.parameter }
        guard let made = FolderIterator(path) else { return FileCode.current }
        iterator.pointee = Unmanaged.passRetained(made).toOpaque()
        return 0
    }
}

/// Ends going through a folder.
@_cdecl("FSCloseIterator")
public func FSCloseIterator(_ iterator: UnsafeMutableRawPointer?) -> Int16 {
    guard let iterator else { return FileCode.parameter }
    Unmanaged<FolderIterator>.fromOpaque(iterator).release()
    return 0
}

/// The next items of a folder, in no order, and what the file system knows of each. With the last come errFSNoMoreItems.
///
/// QUIRK: that a folder changed meanwhile isn't told. Observed on macOS 27.0; pinned by TestIterators.
@_cdecl("FSGetCatalogInfoBulk")
public func FSGetCatalogInfoBulk(_ iterator: UnsafeMutableRawPointer?, _ maximumObjects: UInt, _ actualObjects: UnsafeMutablePointer<UInt>?, _ containerChanged: UnsafeMutablePointer<UInt8>?,
                                 _ whichInfo: UInt32, _ catalogInfos: UnsafeMutableRawPointer?, _ refs: UnsafeMutableRawPointer?, _ specs: UnsafeMutableRawPointer?,
                                 _ names: UnsafeMutableRawPointer?) -> Int16 {
    guard let iterator = FolderIterator.at(iterator) else { return FileCode.parameter }
    containerChanged?.pointee = 0
    var count = 0
    defer { actualObjects?.pointee = UInt(count) }
    while count < Int(clamping: maximumObjects) {
        guard let path = iterator.next() else { return FileCode.noMoreItems }
        // An item can go away before its turn.
        guard getInformation(path, whichInfo, catalogInfos.map { $0 + count * catalogInformationSize }) == 0 else { continue }
        if let refs, store(path, in: refs + count * FileReference.size) != 0 { continue }
        if let names { store(displayName(path), in: names + count * 512) }
        count += 1
    }
    return count == 0 ? FileCode.noMoreItems : 0
}

/// Would look for files on a volume by its catalog, which today's volumes don't have.
///
/// QUIRK: every volume gives errFSOperationNotSupported. Observed on macOS 27.0; pinned by TestIterators.
@_cdecl("FSCatalogSearch")
public func FSCatalogSearch(_ iterator: UnsafeMutableRawPointer?, _ searchCriteria: UnsafeRawPointer?, _ maximumObjects: UInt, _ actualObjects: UnsafeMutablePointer<UInt>?,
                            _ containerChanged: UnsafeMutablePointer<UInt8>?, _ whichInfo: UInt32, _ catalogInfos: UnsafeMutableRawPointer?, _ refs: UnsafeMutableRawPointer?,
                            _ specs: UnsafeMutableRawPointer?, _ names: UnsafeMutableRawPointer?) -> Int16 {
    containerChanged?.pointee = 0
    return FileCode.notSupported
}
