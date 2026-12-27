// The File Manager's calls with FSRefs, for file systems that don't tell a
// file's path from its number. Each file that a program is given an FSRef of
// is remembered, with its path, its device and its inode, and Graphite's
// aliases find it again when it was moved.
import Foundation
import GraphiteCore
import GraphiteFiles
import Synchronization

public extension MacError {
    /// errFSBadFSRef: the bytes of an FSRef are no file's.
    static var badReference: MacError { MacError(-1401) }
    /// errFSBadForkName: a file has no fork of the name.
    static var badForkName: MacError { MacError(-1402) }
    /// errFSBadInfoBitmap: information that can't be set.
    static var badInformation: MacError { MacError(-1405) }
    /// errFSNotAFolder: a file where a folder was meant.
    static var notAFolder: MacError { MacError(-1407) }
    /// errFSMissingCatInfo: no record of what is to be set.
    static var missingInformation: MacError { MacError(-1406) }
    /// errFSForkNotFound: a folder, which has no forks.
    static var noFork: MacError { MacError(-1409) }
    /// errFSNameTooLong: a name of more than 255 characters.
    static var nameTooLong: MacError { MacError(-1410) }
    /// errFSMissingName: a name with no characters.
    static var missingName: MacError { MacError(-1411) }
    /// errFSBadItemCount: no items asked for.
    static var badItemCount: MacError { MacError(-1418) }
    /// errFSRefsDifferent: two FSRefs of two files.
    static var referencesDiffer: MacError { MacError(-1420) }
    /// errFSBadIteratorFlags: a way through a folder that there isn't.
    static var badIteratorFlags: MacError { MacError(-1422) }
}

/// The items in a folder when a program began to go through it.
public final class FolderItems {
    let folder: String
    fileprivate let names: [String]
    fileprivate var next = 0

    fileprivate init(folder: String, names: [String]) {
        self.folder = folder
        self.names = names
    }
}

public final class ReferencedFiles: Sendable {

    /// The program's, in the same file system as its FSSpecs.
    public static let shared = ReferencedFiles(files: ClassicFiles.shared.files)

    public let files: FileSystem

    private struct Known {
        /// The files, by the numbers their FSRefs have; nothing for one that
        /// was deleted.
        var aliases: [Alias?] = []
        var numbers: [Alias: Int] = [:]
    }

    private let known = Mutex(Known())

    public init(files: FileSystem) { self.files = files }

    // MARK: Paths

    static func join(_ folder: String, _ name: String) -> String { folder == "/" ? "/" + name : folder + "/" + name }

    public static func parent(of path: String) -> String {
        guard let slash = path.lastIndex(of: "/"), slash != path.startIndex else { return "/" }
        return String(path[..<slash])
    }

    static func name(of path: String) -> String { path.lastIndex(of: "/").map { String(path[path.index(after: $0)...]) } ?? path }

    private static func realPath(_ path: String) -> String? {
        guard let real = realpath(path, nil) else { return nil }
        defer { free(real) }
        return String(cString: real)
    }

    /// The FSRef of the item at a whole path.
    public func reference(to path: String) throws(MacError) -> FileReference {
        let alias = try Alias(target: path)
        let number = known.withLock { known in
            if let number = known.numbers[alias] { return number }
            known.aliases.append(alias)
            known.numbers[alias] = known.aliases.count
            return known.aliases.count
        }
        return FileReference(volume: files.volume.reference, isDirectory: alias.isDirectory, node: alias.inode ?? 0, parent: UInt64(number), link: alias.device ?? 0)
    }

    /// The FSRef of the item at a path that a program gives, which may start
    /// from its working folder. A symbolic link at the path's end is followed
    /// unless the program asks for the link.
    public func reference(toPath path: String, followingLinks: Bool = true) throws(MacError) -> FileReference {
        guard !path.isEmpty else { throw .fileNotFound }
        let trimmed = path.count > 1 && path.hasSuffix("/") ? String(path.dropLast()) : path
        let name = Self.name(of: trimmed)
        guard !followingLinks, trimmed != "/", name != ".", name != "..", trimmed == path else {
            guard let real = Self.realPath(path) else { throw .fileNotFound }
            return try reference(to: real)
        }
        guard let folder = Self.realPath(trimmed.contains("/") ? Self.parent(of: trimmed) : ".") else { throw .fileNotFound }
        return try reference(to: Self.join(folder, name))
    }

    private func alias(_ reference: FileReference) throws(MacError) -> (alias: Alias, number: Int) {
        guard reference.volume == files.volume.reference, let number = Int(exactly: reference.parent), number > 0 else { throw .badReference }
        let found: Alias?? = known.withLock { number <= $0.aliases.count ? .some($0.aliases[number - 1]) : .none }
        guard let found, let alias = found else { throw .fileNotFound }
        return (alias, number)
    }

    /// Where the item of an FSRef is now.
    public func path(of reference: FileReference) throws(MacError) -> String {
        let (alias, number) = try alias(reference)
        let place = try alias.resolve(in: files)
        guard place.changed else { return place.path }
        // Another item that took the old one's place isn't it.
        let now = try Alias(target: place.path)
        guard now.device == alias.device, now.inode == alias.inode, now.isDirectory == alias.isDirectory else { throw .fileNotFound }
        remember(now, as: number)
        return place.path
    }

    private func remember(_ alias: Alias?, as number: Int) {
        known.withLock { known in
            if let old = known.aliases[number - 1], known.numbers[old] == number { known.numbers[old] = nil }
            known.aliases[number - 1] = alias
            if let alias, known.numbers[alias] == nil { known.numbers[alias] = number }
        }
    }

    /// The numbers of the FSRefs of an item, and of what is in it.
    private func numbers(at path: String) -> [(number: Int, path: String)] {
        known.withLock { known in
            known.aliases.enumerated().compactMap { index, alias in
                alias.flatMap { $0.path == path || $0.path.hasPrefix(path + "/") ? (index + 1, $0.path) : nil }
            }
        }
    }

    /// Has the FSRefs of an item, and of what is in it, name it at its new
    /// path.
    private func moved(_ path: String, to target: String) {
        for (number, old) in numbers(at: path) {
            if let alias = try? Alias(target: target + old.dropFirst(path.count)) { remember(alias, as: number) }
        }
    }

    /// Whether two FSRefs are of one item: errFSRefsDifferent if not.
    public func compare(_ one: FileReference, _ other: FileReference) throws(MacError) {
        guard one.volume == other.volume else { throw .differentVolume }
        if one.parent == other.parent { return }
        let first = try alias(one).alias, second = try alias(other).alias
        guard first.device == second.device, first.inode == second.inode else { throw .referencesDiffer }
    }

    // MARK: Names

    /// A name on disk from a program's characters, which a slash may be one
    /// of and a colon may not.
    private func diskName(_ units: [UInt16]) throws(MacError) -> String {
        guard !units.isEmpty else { throw .missingName }
        guard units.count <= 255 else { throw .nameTooLong }
        guard !units.contains(0x3A), !units.contains(0) else { throw .badName }
        let name = FileNames.posix(String(decoding: units, as: UTF16.self))
        guard name != ".", name != ".." else { throw .badName }
        return name
    }

    /// An item's name as programs see it: the volume's for its top folder.
    public func displayName(_ path: String) -> [UInt16] {
        path == "/" ? Array(files.volume.name.utf16) : Array(FileNames.hfs(Self.name(of: path)).utf16)
    }

    private func folder(_ reference: FileReference) throws(MacError) -> String {
        let path = try path(of: reference)
        guard (try files.catalogInfo(at: path)).isDirectory else { throw .notAFolder }
        return path
    }

    private func newPath(in parent: FileReference, _ name: [UInt16]) throws(MacError) -> String { Self.join(try folder(parent), try diskName(name)) }

    /// The FSRef of an item of a folder, by its name in any case; the
    /// folder's own for no name.
    public func item(of parent: FileReference, named name: [UInt16]) throws(MacError) -> FileReference {
        let folder = try folder(parent)
        guard !name.isEmpty else { return try reference(to: folder) }
        guard let found = files.lookUp(Self.join(folder, try diskName(name))) else { throw .fileNotFound }
        return try reference(to: found)
    }

    /// The FSRef of a folder by its ID, or of a file that the program had an
    /// FSRef of by its number.
    public func item(node: UInt32, volume: Int16) throws(MacError) -> FileReference {
        guard volume == files.volume.reference else { throw .noSuchVolume }
        if let folder = files.path(ofDirectory: DirectoryID(node)) { return try reference(to: folder) }
        let file = known.withLock { known in
            known.aliases.lazy.compactMap { $0 }.first { !$0.isDirectory && $0.inode.map { UInt32(truncatingIfNeeded: $0) } == node }
        }
        guard let file, let number = known.withLock({ $0.numbers[file] }) else { throw .fileNotFound }
        let found = FileReference(volume: volume, isDirectory: false, node: file.inode ?? 0, parent: UInt64(number), link: file.device ?? 0)
        return try reference(to: try path(of: found))
    }

    // MARK: Making, moving and deleting

    /// A new file or folder, with the information given for it.
    public func create(in parent: FileReference, named name: [UInt16], isDirectory: Bool, _ which: CatalogFields, _ info: UnsafeRawPointer?) throws(MacError) -> FileReference {
        guard which.subtracting(.settable).isEmpty else { throw .badInformation }
        let path = try newPath(in: parent, name)
        if isDirectory { _ = try files.createDirectory(at: path) } else { try files.createFile(at: path) }
        do {
            try setInformation(at: path, which, info)
            return try reference(to: path)
        } catch {
            try? files.delete(at: path)
            throw error
        }
    }

    private func isOpen(_ path: String) -> Bool { files.openForks.values.contains { $0.path == path } }

    /// Deletes a file or an empty folder. A file that is open stays, unless
    /// the caller doesn't mind.
    public func delete(_ reference: FileReference, evenIfOpen: Bool = false) throws(MacError) {
        let path = try path(of: reference), info = try files.catalogInfo(at: path)
        guard path != "/", evenIfOpen || !isOpen(path) else { throw .fileBusy }
        guard info.isDirectory || !info.isLocked else { throw .fileLocked }
        if info.isDirectory, info.valence > 0 { throw .fileBusy }
        try files.delete(at: path)
        for (number, _) in numbers(at: path) { remember(nil, as: number) }
    }

    /// Moves an item into another folder.
    public func move(_ reference: FileReference, into parent: FileReference) throws(MacError) -> FileReference {
        let path = try path(of: reference), folder = try folder(parent)
        guard folder != path, !folder.hasPrefix(path + "/"), path != "/" else { throw .badMove }
        guard Self.parent(of: path) != folder else { return try self.reference(to: path) }
        let target = try files.move(at: path, into: folder)
        moved(path, to: target)
        return try self.reference(to: target)
    }

    public func rename(_ reference: FileReference, to name: [UInt16]) throws(MacError) -> FileReference {
        let path = try path(of: reference), name = try diskName(name), info = try files.catalogInfo(at: path)
        guard info.isDirectory || !info.isLocked else { throw .fileLocked }
        let target = try files.rename(at: path, to: name)
        moved(path, to: target)
        return try self.reference(to: target)
    }

    /// Exchanges the bytes of two files. An FSRef stays with the name, and so
    /// has the other's bytes after it.
    public func exchange(_ one: FileReference, _ other: FileReference) throws(MacError) {
        let first = try path(of: one), second = try path(of: other)
        try files.exchange(files.spec(forPath: first), with: files.spec(forPath: second))
        // Both at once: each has the inode the other had.
        let changed = numbers(at: first) + numbers(at: second)
        for (number, path) in changed { if let alias = try? Alias(target: path) { remember(alias, as: number) } }
    }

    // MARK: Information

    /// Stores what the file system knows of the item of an FSRef.
    public func information(_ path: String, _ which: CatalogFields, in record: UnsafeMutableRawPointer) throws(MacError) {
        let info = try files.catalogInfo(at: path)
        CatalogRecord.store(info, access: files.catalogAccess(at: path, ownerID: info.ownerID), volume: files.volume.reference, which, in: record)
    }

    public func setInformation(_ reference: FileReference, _ which: CatalogFields, _ record: UnsafeRawPointer?) throws(MacError) {
        try setInformation(at: try path(of: reference), which, record)
    }

    private func setInformation(at path: String, _ which: CatalogFields, _ record: UnsafeRawPointer?) throws(MacError) {
        guard which.subtracting(.settable).isEmpty else { throw .badInformation }
        guard !which.isEmpty else { return }
        guard let record else { throw .missingInformation }
        let now = try files.catalogInfo(at: path), spec = files.spec(forPath: path)
        let locks = which.contains(.nodeFlags) && !now.isDirectory ? CatalogRecord.isLocked(record) : nil
        // A lock comes off before everything else is set, and goes on after.
        if locks == false, now.isLocked { try files.unlock(spec) }
        if !which.isDisjoint(with: [.finderInfo, .extendedFinderInfo]) {
            try files.setFinderInfo(CatalogRecord.finderInfo(record, which, over: now.finderInfo, isDirectory: now.isDirectory), at: path)
        }
        var attributes: [FileAttributeKey: Any] = [:]
        if which.contains(.permissions) { attributes[.posixPermissions] = NSNumber(value: CatalogRecord.mode(record) & 0o7777) }
        if which.contains(.modified) {
            attributes[.modificationDate] = Date(timeIntervalSince1970: TimeInterval(MacDate(utcSeconds: CatalogRecord.modified(record)).unixTime))
        }
        if !attributes.isEmpty {
            do { try FileManager.default.setAttributes(attributes, ofItemAtPath: path) } catch { throw .permission }
        }
        if locks == true, !now.isLocked { try files.lock(spec) }
    }

    /// Goes through a folder's items as they are now.
    public func items(of reference: FileReference, flags: UInt32) throws(MacError) -> FolderItems {
        let folder = try folder(reference)
        // Only a folder's own items: bit 0 asks for what is in them too.
        guard flags & 1 == 0 else { throw .badIteratorFlags }
        return FolderItems(folder: folder, names: try files.contents(ofFolder: folder))
    }

    /// The path of the next item that is still there.
    public func next(_ items: FolderItems) -> String? {
        while items.next < items.names.count {
            let path = Self.join(items.folder, items.names[items.next])
            items.next += 1
            if (try? Alias(target: path)) != nil { return path }
        }
        return nil
    }

    // MARK: Forks

    public static let resourceForkName = Array("RESOURCE_FORK".utf16)

    /// The fork of a name: none is the data fork's.
    public static func fork(named name: [UInt16]) throws(MacError) -> ForkKind {
        if name.isEmpty { return .data }
        guard name == resourceForkName else { throw .badForkName }
        return .resource
    }

    private func filePath(_ reference: FileReference) throws(MacError) -> String {
        let path = try path(of: reference)
        guard !(try files.catalogInfo(at: path)).isDirectory else { throw .noFork }
        return path
    }

    /// Would make a fork. Every file has the two there are, so only one with
    /// bytes in it is errFSForkExists.
    public func createFork(_ reference: FileReference, named name: [UInt16]) throws(MacError) {
        let kind = try Self.fork(named: name), info = try files.catalogInfo(at: try filePath(reference))
        guard (kind == .data ? info.dataLogicalSize : info.resourceLogicalSize) == 0 else { throw .forkExists }
    }

    /// Takes the bytes out of a fork.
    public func deleteFork(_ reference: FileReference, named name: [UInt16]) throws(MacError) {
        let kind = try Self.fork(named: name), path = try filePath(reference), info = try files.catalogInfo(at: path)
        guard (kind == .data ? info.dataLogicalSize : info.resourceLogicalSize) > 0 else { return }
        let opened = try files.open(path, fork: kind, permission: .readWrite)
        defer { try? files.close(opened.reference) }
        try opened.fork.setSize(0)
    }

    /// A file's data fork, then its resource fork; a folder has none.
    public func fork(_ reference: FileReference, at index: Int) throws(MacError) -> (name: [UInt16], size: Int64, physicalSize: Int64) {
        let info = try files.catalogInfo(at: try path(of: reference))
        switch index {
        case 0 where !info.isDirectory: return ([], info.dataLogicalSize, info.dataPhysicalSize)
        case 1 where !info.isDirectory: return (Self.resourceForkName, info.resourceLogicalSize, info.resourcePhysicalSize)
        default: throw .noMoreItems
        }
    }

    public func openFork(_ reference: FileReference, named name: [UInt16], permission: Int8) throws(MacError) -> Int16 {
        let kind = try Self.fork(named: name)
        return try files.open(try filePath(reference), fork: kind, permission: ForkPermission(permission)).reference
    }

    private func fork(_ reference: Int16) throws(MacError) -> Fork {
        guard let fork = files.fork(reference) else { throw .referenceNumber }
        return fork
    }

    private func place(_ fork: Fork, _ mode: UInt16, _ offset: Int64) throws(MacError) -> Int64 {
        guard let place = ForkPositioning.place(mode: mode, offset: offset, mark: fork.position, end: fork.size) else { throw .position }
        return place
    }

    /// Reads from a place, up to a character if the mode has one. `isEnd` is
    /// whether the fork's end came first.
    public func read(_ reference: Int16, mode: UInt16, offset: Int64, into buffer: UnsafeMutableRawBufferPointer) throws(MacError) -> (count: Int, isEnd: Bool) {
        let fork = try fork(reference), start = try place(fork, mode, offset)
        guard start <= fork.size else {
            try fork.seek(.end(0))
            return (0, true)
        }
        guard !buffer.isEmpty else {
            try fork.seek(.start(start))
            return (0, false)
        }
        guard let newLine = ForkPositioning.newLine(mode: mode) else {
            let count = try fork.read(into: buffer, from: .start(start))
            return (count, count < buffer.count)
        }
        // What is after the line stays out of the program's memory.
        let line = UnsafeMutableRawBufferPointer.allocate(byteCount: Int(min(Int64(buffer.count), fork.size - start)), alignment: 1)
        defer { line.deallocate() }
        var count = line.isEmpty ? 0 : try fork.read(into: line, from: .start(start))
        let end = line.prefix(count).firstIndex(of: newLine)
        if let end { count = end + 1 }
        buffer.copyBytes(from: line.prefix(count))
        try fork.seek(.start(start + Int64(count)))
        return (count, end == nil && count < buffer.count)
    }

    public func write(_ reference: Int16, mode: UInt16, offset: Int64, _ bytes: UnsafeRawBufferPointer) throws(MacError) -> Int {
        let fork = try fork(reference)
        guard fork.canWrite else { throw .writePermission }
        let start = try place(fork, mode, offset)
        return bytes.isEmpty ? 0 : try fork.write(bytes, at: .start(start))
    }

    public func position(_ reference: Int16) throws(MacError) -> Int64 { try fork(reference).position }

    public func size(_ reference: Int16) throws(MacError) -> Int64 { try fork(reference).size }

    /// Moves the mark; past the end it stops there, with eofErr.
    public func setPosition(_ reference: Int16, mode: UInt16, offset: Int64) throws(MacError) {
        let fork = try fork(reference), start = try place(fork, mode, offset), size = fork.size
        try fork.seek(.start(min(start, size)))
        if start > size { throw .endOfFile }
    }

    /// Makes a fork end at a place, and the mark with it if it was past it.
    public func setSize(_ reference: Int16, mode: UInt16, offset: Int64) throws(MacError) {
        let fork = try fork(reference), size = try place(fork, mode, offset)
        try fork.setSize(size)
        if fork.position > size { try fork.seek(.start(size)) }
    }

    /// Takes room for a fork to grow into, which file systems here give as it
    /// is written.
    public func allocate(_ reference: Int16, mode: UInt16, offset: Int64, count: UInt64) throws(MacError) -> UInt64 {
        let fork = try fork(reference)
        _ = try place(fork, mode, offset)
        let taken = try fork.allocate(count)
        if let space = Volume.Space(path: fork.path), taken > space.free { throw .diskFull }
        return taken
    }

    public func flush(_ reference: Int16) throws(MacError) { try fork(reference).flush() }

    /// An open fork, by its number or the next after one.
    public func openFork(_ desired: Int16, after previous: Int16, volume: Int16) throws(MacError) -> (number: Int16, fork: Fork) {
        if desired != 0 { return (desired, try fork(desired)) }
        guard volume == 0 || volume == files.volume.reference,
              let next = files.openForks.filter({ $0.key > previous }).min(by: { $0.key < $1.key }) else { throw .noMoreItems }
        return (next.key, next.value)
    }
}
