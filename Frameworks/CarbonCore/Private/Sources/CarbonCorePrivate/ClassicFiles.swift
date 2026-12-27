// The File Manager's first calls: items named by an FSSpec, or by a volume,
// a folder's ID and a name, and open files read and written through a
// reference number. Graphite's file system does the work; this adds what
// the calls' own arguments and results need.
import Foundation
import GraphiteCore
import GraphiteFiles

extension FileSpec {

    /// The bytes of an FSSpec: the volume, the folder's ID and a Str63, with
    /// no room between them.
    public static let recordSize = 70

    /// From an FSSpec in memory, whose numbers are in the machine's order.
    public init(record: UnsafeRawPointer) {
        self.init(volume: record.loadUnaligned(as: Int16.self),
                  parent: DirectoryID(record.loadUnaligned(fromByteOffset: 2, as: UInt32.self)),
                  name: PascalString(lengthPrefixed: UnsafeRawBufferPointer(start: record + 6, count: 64)))
    }

    /// Fills in an FSSpec; what is after the name is 0.
    public func store(in record: UnsafeMutableRawPointer) {
        record.initializeMemory(as: UInt8.self, repeating: 0, count: Self.recordSize)
        record.storeBytes(of: volume, as: Int16.self)
        record.storeBytes(of: parent.rawValue, toByteOffset: 2, as: UInt32.self)
        let bytes = name.bytes.prefix(63)
        record.storeBytes(of: UInt8(bytes.count), toByteOffset: 6, as: UInt8.self)
        for (index, byte) in bytes.enumerated() { record.storeBytes(of: byte, toByteOffset: 7 + index, as: UInt8.self) }
    }
}

/// The calls, each giving a result code.
public final class ClassicFiles: Sendable {

    /// The program's. Names with no folder are looked for beside a bundle's
    /// executable, or in the working folder of a program that has none.
    public static let shared = ClassicFiles(files: programFiles())

    public let files: FileSystem

    public init(files: FileSystem) { self.files = files }

    private static func programFiles() -> FileSystem {
        let bundle = Bundle.main.bundlePath
        guard let executable = Bundle.main.executablePath, executable.hasPrefix(bundle + "/Contents/MacOS/"),
              let slash = executable.lastIndex(of: "/") else { return FileSystem() }
        return FileSystem(defaultFolder: String(executable[..<slash]), knownFolders: [bundle])
    }

    // MARK: Results

    private func status(_ error: MacError) -> Int16 { Int16(truncatingIfNeeded: error.code) }

    private func result(_ body: () throws(MacError) -> Void) -> Int16 {
        do {
            try body()
            return 0
        } catch {
            return status(error)
        }
    }

    /// fileBoundsErr: a size or a mark that a signed 32-bit number can't hold.
    private static let tooLarge: Int16 = -1309

    // MARK: Naming items

    /// The spec of a name in a folder, and fnfErr with it for an item that
    /// isn't there in a folder that is.
    public func makeSpec(volume: Int16, folder: Int32, name: PascalString) -> (spec: FileSpec?, result: Int16) {
        do {
            let made = try files.makeSpec(volume: volume, directory: folder, name: name)
            return (made.spec, made.exists ? 0 : status(.fileNotFound))
        } catch {
            return (nil, status(error))
        }
    }

    /// Does something with the spec of a name, whether or not it is there.
    public func named(volume: Int16, folder: Int32, name: PascalString, _ body: (FileSpec) -> Int16) -> Int16 {
        let made = makeSpec(volume: volume, folder: folder, name: name)
        return made.spec.map(body) ?? made.result
    }

    /// The path of an item that is there.
    private func path(_ spec: FileSpec) throws(MacError) -> String {
        // A spec that a program filled in itself may name a volume or a
        // folder that isn't there.
        let made = try files.makeSpec(volume: spec.volume, directory: Int32(bitPattern: spec.parent.rawValue), name: spec.name)
        guard made.exists, let path = files.path(of: made.spec) else { throw .fileNotFound }
        return path
    }

    /// An item that is there, and what the file system knows of it.
    func information(_ spec: FileSpec) throws(MacError) -> (path: String, info: CatalogInfo) {
        let path = try path(spec)
        return (path, try files.catalogInfo(at: path))
    }

    // MARK: The catalog

    public func create(_ spec: FileSpec, creator: UInt32, type: UInt32) -> Int16 {
        result { () throws(MacError) in try files.createFile(spec, creator: FourCharCode(creator), type: FourCharCode(type)) }
    }

    public func createFolder(_ spec: FileSpec) -> (id: Int32?, result: Int16) {
        var id: Int32?
        let code = result { () throws(MacError) in id = Int32(bitPattern: try files.createDirectory(spec).rawValue) }
        return (id, code)
    }

    public func delete(_ spec: FileSpec) -> Int16 { result { () throws(MacError) in try files.delete(spec) } }

    public func rename(_ spec: FileSpec, to name: PascalString) -> Int16 { result { () throws(MacError) in try files.rename(spec, to: name) } }

    public func move(_ spec: FileSpec, into folder: FileSpec) -> Int16 { result { () throws(MacError) in try files.catMove(spec, into: folder) } }

    public func exchange(_ spec: FileSpec, _ other: FileSpec) -> Int16 { result { () throws(MacError) in try files.exchange(spec, with: other) } }

    public func setLocked(_ locked: Bool, _ spec: FileSpec) -> Int16 {
        result { () throws(MacError) in
            if locked { try files.lock(spec) } else { try files.unlock(spec) }
        }
    }

    /// The bytes of a file's Finder information that an FInfo has. The rest
    /// are the extended information, which these calls leave alone.
    public static let finderInfoSize = 16

    /// A file's type, creator, flags, place and folder, as a disk has them,
    /// high bytes first; fnfErr for a folder.
    public func finderInfo(_ spec: FileSpec) -> (bytes: [UInt8], result: Int16) {
        var bytes: [UInt8] = []
        let code = result { () throws(MacError) in
            let path = try path(spec)
            guard !(try files.catalogInfo(at: path)).isDirectory else { throw .fileNotFound }
            bytes = Array(try files.finderInfo(at: path).bytes.prefix(Self.finderInfoSize))
        }
        return (bytes, code)
    }

    public func setFinderInfo(_ bytes: [UInt8], _ spec: FileSpec) -> Int16 {
        result { () throws(MacError) in
            let path = try path(spec)
            guard bytes.count == Self.finderInfoSize else { throw .parameter }
            guard !(try files.catalogInfo(at: path)).isDirectory else { throw .fileNotFound }
            let extended = try files.finderInfo(at: path).bytes.dropFirst(Self.finderInfoSize)
            try files.setFinderInfo(FinderInfo(bytes: bytes + extended), at: path)
        }
    }

    // MARK: Open files

    public func open(_ spec: FileSpec, _ kind: ForkKind, permission: Int8) -> (reference: Int16, result: Int16) {
        var reference: Int16 = 0
        let code = result { () throws(MacError) in
            reference = try files.open(try path(spec), fork: kind, permission: ForkPermission(permission)).reference
        }
        return (reference, code)
    }

    /// QUIRK: a file that was closed gives fnOpnErr, not the rfNumErr that
    /// other calls give for its number. Observed on Mac OS 9.2.2, recorded in
    /// Graphite's ReferenceTests/Retro68/FileManagerBlocks, and for forks on
    /// macOS 27.0; pinned by ClassicFilesTests.
    public func close(_ reference: Int16) -> Int16 {
        result { () throws(MacError) in
            guard files.fork(reference) != nil else { throw .fileNotOpen }
            try files.close(reference)
        }
    }

    /// Reads from the mark: eofErr, with what there was, when the end came first.
    public func read(_ reference: Int16, into buffer: UnsafeMutableRawPointer?, count: inout Int32) -> Int16 {
        let wanted = count
        count = 0
        return result { () throws(MacError) in
            guard let fork = files.fork(reference) else { throw .referenceNumber }
            guard wanted >= 0, buffer != nil || wanted == 0 else { throw .parameter }
            count = Int32(try fork.read(into: UnsafeMutableRawBufferPointer(start: buffer, count: Int(wanted))))
            if count < wanted { throw .endOfFile }
        }
    }

    /// Writes at the mark, moving the end of the file when it is passed.
    /// Writing nothing is paramErr, as the reference says.
    public func write(_ reference: Int16, from buffer: UnsafeRawPointer?, count: inout Int32) -> Int16 {
        let wanted = count
        count = 0
        return result { () throws(MacError) in
            guard let fork = files.fork(reference) else { throw .referenceNumber }
            guard wanted > 0, let buffer else { throw .parameter }
            count = Int32(try fork.write(UnsafeRawBufferPointer(start: buffer, count: Int(wanted))))
        }
    }

    private func small(_ value: Int64?) -> (value: Int32, result: Int16) {
        guard let value else { return (0, status(.referenceNumber)) }
        return (Int32(clamping: value), value > Int64(Int32.max) ? Self.tooLarge : 0)
    }

    public func size(_ reference: Int16) -> (value: Int32, result: Int16) { small(files.fork(reference)?.size) }

    public func position(_ reference: Int16) -> (value: Int32, result: Int16) { small(files.fork(reference)?.position) }

    /// Moves the end of a file, and the mark with it when it was further on.
    public func setSize(_ reference: Int16, _ size: Int32) -> Int16 {
        result { () throws(MacError) in
            guard let fork = files.fork(reference) else { throw .referenceNumber }
            try fork.setSize(Int64(size))
            if fork.position > Int64(size) { try fork.seek(.start(Int64(size))) }
        }
    }

    /// Moves the mark. Past the end it stops there, with eofErr; before the
    /// start it stays where it was, with posErr. Mode 0 stays at the mark,
    /// whatever the offset.
    public func setPosition(_ reference: Int16, mode: Int16, offset: Int32) -> Int16 {
        result { () throws(MacError) in
            guard let fork = files.fork(reference) else { throw .referenceNumber }
            guard try fork.seek(ForkPosition(mode: UInt16(bitPattern: mode), offset: Int64(offset))) > fork.size else { return }
            try fork.seek(.end(0))
            throw .endOfFile
        }
    }

    /// Takes room for a file to grow into, in whole blocks. The file systems
    /// under this one give room as it is written, so this only answers
    /// whether there is as much.
    public func allocate(_ reference: Int16, count: inout Int32, contiguous: Bool) -> Int16 {
        let wanted = count
        count = 0
        return result { () throws(MacError) in
            guard let fork = files.fork(reference) else { throw .referenceNumber }
            guard wanted >= 0 else { throw .parameter }
            _ = try fork.allocate(UInt64(wanted))
            let blocks = Volume.Space(path: fork.path)?.blocks
            let block = Int64(max(blocks?.blockSize ?? 4096, 1))
            let rounded = (Int64(wanted) + block - 1) / block * block
            let free = blocks.map { Int64($0.freeBlocks) * block } ?? rounded
            guard rounded <= free else {
                if !contiguous { count = Int32(clamping: free) }
                throw .diskFull
            }
            count = Int32(clamping: rounded)
        }
    }

    /// The volume an open file is on.
    public func volume(of reference: Int16) -> Int16? { files.fork(reference).map { _ in files.volume.reference } }

    // MARK: Volumes

    /// The default volume, its name and the default folder's ID.
    public var defaultFolder: (volume: Int16, name: PascalString, folder: Int32) {
        (files.volume.reference, PascalString(files.volume.name) ?? PascalString(), Int32(bitPattern: files.defaultDirectory.id.rawValue))
    }

    /// Makes a folder the one that names with no folder are in. The name may
    /// be a path to it from the folder that the ID is of.
    public func setDefaultFolder(volume: Int16, folder: Int32, name: PascalString) -> Int16 {
        result { () throws(MacError) in
            guard volume == 0 || volume == files.volume.reference else { throw .noSuchVolume }
            var path = files.folder(volume: volume, directory: folder)
            if !name.isEmpty, !isVolume(name) {
                let made = try files.makeSpec(volume: volume, directory: folder, name: name)
                path = made.exists ? files.path(of: made.spec) : nil
            } else if folder == 0, volume != 0 || !name.isEmpty {
                // A volume alone is its top folder.
                path = "/"
            }
            guard let path, try files.catalogInfo(at: path).isDirectory, let id = files.directoryID(ofFolder: path) else { throw .directoryNotFound }
            try files.setDefaultDirectory(volume: volume, directory: id)
        }
    }

    /// Whether a name is the volume's, with or without the colon after it.
    func isVolume(_ name: PascalString) -> Bool {
        let text = name.string.hasSuffix(":") ? String(name.string.dropLast()) : name.string
        return text.lowercased() == files.volume.name.lowercased()
    }

    /// Whether the volume is meant, by its name if there is one, or by its number.
    func isVolume(_ volume: Int16, or name: PascalString) -> Bool { name.isEmpty ? volume == 0 || volume == files.volume.reference : isVolume(name) }

    /// Writes out what is waiting to be written of a volume's files.
    public func flush(volume: Int16, name: PascalString) -> Int16 {
        result { () throws(MacError) in
            guard isVolume(volume, or: name) else { throw .noSuchVolume }
            for fork in files.openForks.values where fork.canWrite { try fork.flush() }
        }
    }
}
