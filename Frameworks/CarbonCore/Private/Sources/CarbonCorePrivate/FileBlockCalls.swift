// What the File Manager's calls with parameter blocks do, each with the
// block that has what it is asked and gets what it answers. Graphite has the
// rules for reading, writing, catalog information and volumes.
import Foundation
import GraphiteCore
import GraphiteFiles
import Synchronization

public final class FileBlockCalls: Sendable {

    public static let shared = FileBlockCalls(ClassicFiles.shared)

    private let classic: ClassicFiles
    private var files: FileSystem { classic.files }

    /// The files that have a file ID, by it.
    private let identified = Mutex<[Int32: Alias]>([:])

    public init(_ classic: ClassicFiles) { self.classic = classic }

    private func result(_ body: () throws(MacError) -> Void) -> Int16 {
        do {
            try body()
            return 0
        } catch {
            return Int16(truncatingIfNeeded: error.code)
        }
    }

    /// Does something with the item a block names.
    private func named(_ block: FileBlock, _ body: (FileSpec) -> Int16) -> Int16 {
        classic.named(volume: block[.volume], folder: block[.folder], name: block.string(.name), body)
    }

    /// And with the other item that some blocks name.
    private func named(_ block: FileBlock, _ body: (FileSpec, FileSpec) -> Int16) -> Int16 {
        named(block) { one in
            classic.named(volume: block[.volume], folder: block[.newFolder], name: block.string(.newName)) { body(one, $0) }
        }
    }

    /// Does something with an item that is there.
    func item(_ block: FileBlock, _ body: (_ path: String, _ info: CatalogInfo) -> Int16) -> Int16 {
        named(block) { spec in
            do throws(MacError) {
                let found = try classic.information(spec)
                return body(found.path, found.info)
            } catch {
                return Int16(truncatingIfNeeded: error.code)
            }
        }
    }

    // MARK: Open files

    private func request(_ block: FileBlock) -> IOParam {
        IOParam(reference: block[.reference], requestCount: block[.requestCount], positionMode: block[.positionMode], positionOffset: block[.positionOffset])
    }

    private func answer(_ outcome: FileManagerIO.Outcome, _ block: FileBlock) -> Int16 {
        block[.actualCount] = outcome.param.actualCount
        block[.positionOffset] = outcome.param.positionOffset
        return outcome.param.result
    }

    public func read(_ block: FileBlock) -> Int16 {
        switch FileManagerIO.read(request(block), in: files) {
        case .finished(let outcome): return answer(outcome, block)
        case .copy(let pending):
            if !pending.bytes.isEmpty {
                guard let buffer = block.pointer(.buffer) else { return answer(FileManagerIO.abandon(pending, error: .parameter), block) }
                pending.bytes.withUnsafeBytes { buffer.copyMemory(from: $0.baseAddress!, byteCount: $0.count) }
            }
            return answer(FileManagerIO.commit(pending), block)
        }
    }

    public func write(_ block: FileBlock) -> Int16 {
        let count = max(0, Int(block[.requestCount]))
        guard count > 0 else { return answer(FileManagerIO.write(request(block), bytes: [], in: files), block) }
        guard let buffer = block.pointer(.buffer) else {
            block[.actualCount] = 0
            return -50
        }
        return answer(FileManagerIO.write(request(block), bytes: Array(UnsafeRawBufferPointer(start: buffer, count: count)), in: files), block)
    }

    public func size(_ block: FileBlock) -> Int16 {
        let size = classic.size(block[.reference])
        if size.result == 0 { block[.miscellaneous] = UInt32(bitPattern: size.value) }
        return size.result
    }

    public func setSize(_ block: FileBlock) -> Int16 { classic.setSize(block[.reference], Int32(bitPattern: block[.miscellaneous])) }

    public func position(_ block: FileBlock) -> Int16 {
        let position = classic.position(block[.reference])
        guard position.result == 0 else { return position.result }
        block[.requestCount] = 0
        block[.actualCount] = 0
        block[.positionMode] = 0
        block[.positionOffset] = position.value
        return 0
    }

    public func setPosition(_ block: FileBlock) -> Int16 {
        let outcome = FileManagerIO.setPosition(request(block), in: files)
        block[.positionOffset] = outcome.param.positionOffset
        return outcome.param.result
    }

    public func allocate(_ block: FileBlock) -> Int16 { allocate(block, contiguous: false) }

    public func allocateContiguously(_ block: FileBlock) -> Int16 { allocate(block, contiguous: true) }

    private func allocate(_ block: FileBlock, contiguous: Bool) -> Int16 {
        var count = block[.requestCount]
        let code = classic.allocate(block[.reference], count: &count, contiguous: contiguous)
        block[.actualCount] = count
        return code
    }

    public func close(_ block: FileBlock) -> Int16 { classic.close(block[.reference]) }

    public func flushFile(_ block: FileBlock) -> Int16 {
        result { () throws(MacError) in
            guard let fork = files.fork(block[.reference]) else { throw .referenceNumber }
            if fork.canWrite { try fork.flush() }
        }
    }

    // MARK: The catalog

    public func create(_ block: FileBlock) -> Int16 { named(block) { classic.create($0, creator: 0, type: 0) } }

    public func createFolder(_ block: FileBlock) -> Int16 {
        named(block) {
            let made = classic.createFolder($0)
            if let id = made.id { block[.folder] = id }
            return made.result
        }
    }

    public func delete(_ block: FileBlock) -> Int16 { named(block, classic.delete) }

    /// The new name is where a block for reading has its miscellany.
    public func rename(_ block: FileBlock) -> Int16 { named(block) { classic.rename($0, to: block.string(.miscellaneous)) } }

    public func move(_ block: FileBlock) -> Int16 { named(block) { classic.move($0, into: $1) } }

    public func exchange(_ block: FileBlock) -> Int16 { named(block) { classic.exchange($0, $1) } }

    public func lock(_ block: FileBlock) -> Int16 { named(block) { classic.setLocked(true, $0) } }

    public func unlock(_ block: FileBlock) -> Int16 { named(block) { classic.setLocked(false, $0) } }

    /// Finds an item with the parent folder's ID, as an FSRef.
    public func makeReference(_ block: FileBlock) -> Int16 {
        guard let place = block.pointer(FileBlock.Field<UInt32>(60)) else { return -50 }
        return named(block) { spec in
            result { () throws(MacError) in try ReferencedFiles.shared.reference(to: try classic.information(spec).path).store(in: place) }
        }
    }

    /// Locks or unlocks part of an open file, which is only checked: no other
    /// program is kept from it.
    public func checkRange(_ block: FileBlock) -> Int16 {
        guard files.fork(block[.reference]) != nil else { return -51 }
        // -1 is all of the file after the mark.
        return block[.requestCount] < -1 ? -50 : 0
    }

    /// The same with 64-bit numbers. Answers where the range starts.
    public func checkLargeRange(_ block: FileBlock) -> Int16 {
        let checked = checkRange(block[LargeRangeField.reference], mode: block[LargeRangeField.mode], offset: block[LargeRangeField.offset])
        if let start = checked.start { block[LargeRangeField.start] = start }
        return checked.result
    }

    /// Where a range of an open file starts.
    public func checkRange(_ reference: Int16, mode: UInt16, offset: Int64) -> (start: UInt64?, result: Int16) {
        guard let fork = files.fork(reference) else { return (nil, -51) }
        guard let place = ForkPositioning.place(mode: mode, offset: offset, mark: fork.position, end: fork.size) else { return (nil, -40) }
        return (UInt64(place), 0)
    }

    /// The volume can't be unmounted: files of it are always open.
    public func unmount(_ block: FileBlock) -> Int16 { unmount(volume: block[.volume], name: block.string(.name)) }

    public func unmount(volume: Int16, name: PascalString) -> Int16 { classic.isVolume(volume, or: name) ? -47 : -35 }

    /// Accepts what can be set of a volume, which nothing here keeps.
    public func setVolume(_ block: FileBlock) -> Int16 { classic.isVolume(block[.volume], or: PascalString()) ? 0 : -35 }

    /// Calls of file servers and of Macs before Mac OS X, that no volume here
    /// has.
    public func notThere(_ block: FileBlock) -> Int16 { -50 }

    public func openData(_ block: FileBlock) -> Int16 { open(block, .data, block[.permission]) }

    public func openResources(_ block: FileBlock) -> Int16 { open(block, .resource, block[.permission]) }

    /// What others may not do meanwhile isn't kept from them.
    public func openDataDenying(_ block: FileBlock) -> Int16 { open(block, .data, Int8(block[.denyModes] & 3)) }

    public func openResourcesDenying(_ block: FileBlock) -> Int16 { open(block, .resource, Int8(block[.denyModes] & 3)) }

    private func open(_ block: FileBlock, _ kind: ForkKind, _ permission: Int8) -> Int16 {
        named(block) {
            let opened = classic.open($0, kind, permission: permission)
            if opened.result == 0 { block[.reference] = opened.reference }
            return opened.result
        }
    }

    public func makeSpec(_ block: FileBlock) -> Int16 {
        guard let spec = block.pointer(.miscellaneous) else { return -50 }
        let made = classic.makeSpec(volume: block[.volume], folder: block[.folder], name: block.string(.name))
        if let found = made.spec {
            found.store(in: spec)
        } else {
            spec.initializeMemory(as: UInt8.self, repeating: 0, count: FileSpec.recordSize)
        }
        return made.result
    }

    // MARK: Catalog information

    /// Finder information between a disk's order and the machine's.
    private func machineOrder(_ bytes: [UInt8], isDirectory: Bool) -> [UInt8] {
        #if _endian(big)
        return bytes
        #else
        return FinderInformation.swapped(bytes, isDirectory: isDirectory)
        #endif
    }

    /// The first open fork of a file, and which of its forks are open.
    private func openForks(_ path: String) -> (first: Int16, attributes: UInt8) {
        let open = files.openForks.filter { $0.value.path == path }
        guard let first = open.keys.min() else { return (0, 0) }
        return (first, open.values.reduce(0x80) { $0 | ($1.kind == .resource ? 0x04 : 0x08) })
    }

    /// Answers what both blocks for files have.
    private func store(_ info: CatalogInfo, path: String, in block: FileBlock) {
        let open = info.isDirectory ? (first: 0, attributes: 0) : openForks(path)
        block[.reference] = open.first
        block[.attributes] = open.attributes | (info.isDirectory ? 0x10 : 0) | (info.isLocked ? 0x01 : 0)
        block.setBytes(machineOrder(info.finderInfo.bytes, isDirectory: info.isDirectory).prefix(16), at: FileBlock.finderInfo)
        block[.folder] = Int32(bitPattern: info.nodeID)
        block[.dataBlock] = 0
        block[.dataSize] = info.isDirectory ? 0 : Int32(clamping: info.dataLogicalSize)
        block[.dataPhysicalSize] = info.isDirectory ? 0 : Int32(clamping: info.dataPhysicalSize)
        block[.resourceBlock] = 0
        block[.resourceSize] = Int32(clamping: info.resourceLogicalSize)
        block[.resourcePhysicalSize] = Int32(clamping: info.resourcePhysicalSize)
        if info.isDirectory { block[.itemCount] = UInt16(clamping: info.valence) }
        block[.created] = info.created.classicSeconds
        block[.modified] = info.contentModified.classicSeconds
    }

    /// The item with a place in its folder, counted from 1, or with a name.
    private func item(_ block: FileBlock, index: Int16) throws(MacError) -> (name: PascalString, info: CatalogInfo, path: String) {
        let found = try files.catalogInfo(volume: block[.volume], directory: block[.folder], name: index == 0 ? block.string(.name) : "", index: index)
        let spec = FileSpec(volume: files.volume.reference, parent: found.info.parentID, name: found.name)
        return (found.name, found.info, found.info.parentID == .rootParent ? "/" : files.path(of: spec) ?? "")
    }

    /// A file by its name, or by its place among the files of a folder.
    public func fileInformation(_ block: FileBlock) -> Int16 {
        result { () throws(MacError) in
            let index = max(block[.directoryIndex], 0)
            var found = try item(block, index: min(index, 1))
            if index == 0 {
                guard !found.info.isDirectory else { throw .fileNotFound }
            } else {
                // Folders don't count; the last place gives fnfErr.
                var place: Int16 = 1, left = index
                while true {
                    if !found.info.isDirectory { left -= 1 }
                    if left == 0 { break }
                    guard place < .max else { throw .fileNotFound }
                    place += 1
                    found = try item(block, index: place)
                }
                block.store(found.name, atMost: FileNames.specLength)
            }
            store(found.info, path: found.path, in: block)
        }
    }

    public func setFileInformation(_ block: FileBlock) -> Int16 {
        named(block) { spec in
            result { () throws(MacError) in
                let info = try classic.information(spec)
                guard !info.info.isDirectory else { throw .fileNotFound }
                try set(info, block.bytes(at: FileBlock.finderInfo), modified: block[.modified])
            }
        }
    }

    /// A file or a folder by its name or its place in a folder, or for a
    /// place before the first, the folder itself.
    public func catalogInformation(_ block: FileBlock) -> Int16 {
        result { () throws(MacError) in
            let index = block[.directoryIndex], found = try item(block, index: index)
            if index != 0 { block.store(found.name, atMost: FileNames.specLength) }
            store(found.info, path: found.path, in: block)
            block[.access] = 0
            block[.backedUp] = 0
            block.setBytes(machineOrder(found.info.finderInfo.bytes, isDirectory: found.info.isDirectory).dropFirst(16), at: FileBlock.extendedFinderInfo)
            block[.parent] = Int32(bitPattern: found.info.parentID.rawValue)
            // A folder's block ends before this.
            if !found.info.isDirectory { block[.clumpSize] = 0 }
        }
    }

    public func setCatalogInformation(_ block: FileBlock) -> Int16 {
        named(block) { spec in
            result { () throws(MacError) in
                try set(try classic.information(spec), block.bytes(at: FileBlock.finderInfo) + block.bytes(at: FileBlock.extendedFinderInfo), modified: block[.modified])
            }
        }
    }

    /// Sets an item's Finder information, the first bytes of it that there
    /// are, and when it was last changed. File systems here keep no other
    /// dates that can be set.
    private func set(_ item: (path: String, info: CatalogInfo), _ bytes: [UInt8], modified: UInt32) throws(MacError) {
        let now = machineOrder(item.info.finderInfo.bytes, isDirectory: item.info.isDirectory)
        let new = machineOrder(bytes + now.dropFirst(bytes.count), isDirectory: item.info.isDirectory)
        if new != item.info.finderInfo.bytes { try files.setFinderInfo(FinderInfo(bytes: new), at: item.path) }
        guard modified != 0, modified != item.info.contentModified.classicSeconds else { return }
        try ItemDates.setModified(MacDate(classicSeconds: modified), at: item.path)
    }

    // MARK: File IDs

    /// Gives a file an ID, which finds it after it is moved: its number.
    public func createFileID(_ block: FileBlock) -> Int16 {
        named(block) { spec in
            result { () throws(MacError) in
                let item = try classic.information(spec)
                guard !item.info.isDirectory else { throw .notAFile }
                let id = Int32(bitPattern: item.info.nodeID), alias = try Alias(target: item.path)
                let isNew = identified.withLock { $0.updateValue(alias, forKey: id) == nil }
                block[.fileID] = id
                // fidExists: it has one, which is answered too.
                guard isNew else { throw MacError(-1301) }
            }
        }
    }

    /// The name and the folder of a file with an ID.
    public func resolveFileID(_ block: FileBlock) -> Int16 {
        result { () throws(MacError) in
            let id = block[.fileID]
            guard let alias = identified.withLock({ $0[id] }), let place = try? alias.resolve(in: files), let now = try? Alias(target: place.path),
                  now.inode == alias.inode, now.device == alias.device else { throw MacError(-1300) }
            if place.changed { identified.withLock { $0[id] = now } }
            let spec = files.spec(forPath: place.path)
            block.store(spec.name, atMost: FileNames.specLength)
            block[.folder] = Int32(bitPattern: spec.parent.rawValue)
        }
    }

    /// QUIRK: an ID still finds its file after this, and can be deleted
    /// again. Observed on Mac OS 9.2.2, recorded in Graphite's
    /// ReferenceTests/Retro68/FileManagerBlocks; pinned by FileBlockTests.
    public func deleteFileID(_ block: FileBlock) -> Int16 { identified.withLock { $0[block[.fileID]] } == nil ? -1300 : 0 }

    // MARK: Control blocks

    /// An open file, by its number or by its place among those that are open.
    public func openFile(_ block: FileBlock) -> Int16 {
        result { () throws(MacError) in
            let index = Int(block[OpenFileField.index]), volume = files.volume.reference
            var reference = block[.reference]
            if index > 0 {
                let open = files.openForks.keys.sorted()
                guard index <= open.count, block[.volume] == 0 || block[.volume] == volume else { throw .fileNotOpen }
                reference = open[index - 1]
            }
            guard let fork = files.fork(reference) else { throw .referenceNumber }
            let info = try files.catalogInfo(at: fork.path)
            block.store(files.spec(forPath: fork.path).name, atMost: 31)
            block[.reference] = reference
            block[OpenFileField.node] = info.nodeID
            block[OpenFileField.flags] = (fork.canWrite ? 0x0100 : 0) | (fork.kind == .resource ? 0x0200 : 0) | (info.isLocked ? 0x2000 : 0)
            block[OpenFileField.block] = 0
            block[OpenFileField.size] = Int32(clamping: fork.size)
            block[OpenFileField.physicalSize] = Int32(clamping: fork.kind == .resource ? info.resourcePhysicalSize : info.dataPhysicalSize)
            block[OpenFileField.position] = Int32(clamping: fork.position)
            block[OpenFileField.volume] = volume
            block[OpenFileField.clumpSize] = 0
            block[OpenFileField.parent] = Int32(bitPattern: info.parentID.rawValue)
        }
    }

    // MARK: Volumes

    public func defaultFolder(_ block: FileBlock) -> Int16 {
        let found = classic.defaultFolder
        // A volume's name is a Str27.
        block.store(found.name, atMost: 27)
        block[.volume] = found.volume
        block[WorkingFolderField.process] = 0
        block[WorkingFolderField.volume] = found.volume
        block[.folder] = found.folder
        return 0
    }

    public func setDefaultFolder(_ block: FileBlock) -> Int16 {
        classic.setDefaultFolder(volume: block[.volume], folder: block[.folder], name: block.string(.name))
    }

    public func flushVolume(_ block: FileBlock) -> Int16 { classic.flush(volume: block[.volume], name: block.string(.name)) }

    /// The volume by its place, its name or its number. Its size is in as
    /// many blocks as 16 bits can count.
    public func volume(_ block: FileBlock) -> Int16 {
        var param = HVolumeParam()
        param.volume = block[.volume]
        param.volumeIndex = block[VolumeField.index]
        let found = files.volumeInformation(param, name: param.volumeIndex < 0 ? block.string(.name) : nil)
        guard let name = found.name else { return found.param.result }
        param = found.param
        block.store(name, atMost: 27)
        block[.volume] = param.volume
        block[VolumeField.created] = param.creationDate
        block[VolumeField.modified] = param.modificationDate
        block[VolumeField.attributes] = param.attributes
        block[VolumeField.files] = param.rootFileCount
        block[VolumeField.bitmap] = param.bitmapBlock
        block[VolumeField.allocation] = param.allocationPointer
        block[VolumeField.blocks] = param.allocationBlocks
        block[VolumeField.blockSize] = param.allocationBlockSize
        block[VolumeField.clumpSize] = param.clumpSize
        block[VolumeField.firstBlock] = param.firstAllocationBlock
        block[VolumeField.nextNode] = param.nextCatalogID
        block[VolumeField.freeBlocks] = param.freeBlocks
        block[VolumeField.signature] = param.signature
        block[VolumeField.drive] = param.driveNumber
        block[VolumeField.driver] = param.driverReference
        block[VolumeField.system] = param.fileSystemID
        block[VolumeField.backedUp] = param.backupDate
        block[VolumeField.sequence] = param.sequenceNumber
        block[VolumeField.writes] = param.writeCount
        block[VolumeField.allFiles] = param.fileCount
        block[VolumeField.allFolders] = param.folderCount
        block.setBytes(param.finderInfo, at: VolumeField.finderInfo)
        return 0
    }

    /// The same, and the volume's size in bytes.
    public func largeVolume(_ block: FileBlock) -> Int16 {
        let code = volume(block)
        guard code == 0 else { return code }
        let space = files.volume.space
        block[VolumeField.totalBytes] = space?.total ?? 0
        block[VolumeField.freeBytes] = space?.free ?? 0
        return 0
    }

    /// What the volume can do, in as much of a GetVolParmsInfoBuffer as the
    /// program has room for.
    public func volumeParameters(_ block: FileBlock) -> Int16 {
        result { () throws(MacError) in
            let name = block.string(.name)
            guard name.isEmpty ? block[.volume] == 0 || block[.volume] == files.volume.reference : classic.isVolume(name) else { throw .noSuchVolume }
            guard let buffer = block.pointer(.buffer), block[.requestCount] >= 0 else { throw .parameter }
            let record = Self.volumeParameters.prefix(Int(block[.requestCount]))
            for (index, byte) in record.enumerated() { buffer.storeBytes(of: byte, toByteOffset: index, as: UInt8.self) }
            block[.actualCount] = Int32(record.count)
        }
    }

    /// Version 4 of it. The disk is no server's, keeps no Desktop file and
    /// has no System Folder; it has file IDs,
    /// a desktop database, and a catalog that can be searched.
    public static let volumeParameters: [UInt8] = {
        var record = [UInt8](repeating: 0, count: 32)
        let attributes: UInt32 = 1 << 31 | 1 << 20 | 1 << 19 | 1 << 17 | 1 << 12 | 1 << 7 | 1 << 6
        // The calls with FSRefs, exchanging files, long names in any script,
        // folders' dates that change with what is in them, symbolic links,
        // names that keep their case, and searching and going through what
        // is in folders.
        let extended: UInt32 = 1 << 1 | 1 << 2 | 1 << 8 | 1 << 3 | 1 << 5 | 1 << 6 | 1 << 10 | 1 << 13 | 1 << 23
        record.withUnsafeMutableBytes {
            $0.storeBytes(of: 4, as: Int16.self)
            $0.storeBytes(of: attributes, toByteOffset: 2, as: UInt32.self)
            $0.storeBytes(of: extended, toByteOffset: 20, as: UInt32.self)
            $0.storeBytes(of: 255, toByteOffset: 28, as: UInt32.self)
        }
        return record
    }()
}

/// The dates of files that can be set.
enum ItemDates {

    /// Sets when an item was last changed.
    static func setModified(_ date: MacDate, at path: String) throws(MacError) {
        do {
            try FileManager.default.setAttributes([.modificationDate: Date(timeIntervalSince1970: TimeInterval(date.unixTime))], ofItemAtPath: path)
        } catch {
            throw .permission
        }
    }
}
