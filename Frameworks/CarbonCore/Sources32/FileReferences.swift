// The File Manager's calls with FSRefs, and with the forks they open, in the
// 32-bit CarbonCore off Apple platforms: thin exports over
// CarbonCorePrivate's ReferencedFiles. An FSRef is 80 bytes, a name an
// HFSUniStr255 of 512, and a fork's reference number 16 bits.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import GraphiteCore
import GraphiteFiles

private var referenced: ReferencedFiles { ReferencedFiles.shared }

private func result(_ body: () throws(MacError) -> Void) -> Int16 {
    do {
        try body()
        return 0
    } catch {
        return Int16(truncatingIfNeeded: error.code)
    }
}

/// What an FSRef in memory names.
private func item(_ ref: UnsafeRawPointer?) throws(MacError) -> FileReference {
    guard let ref, let found = FileReference(ref) else { throw .badReference }
    return found
}

/// The place for a result that a call must have.
private func needed<T>(_ pointer: T?) throws(MacError) -> T {
    guard let pointer else { throw .parameter }
    return pointer
}

private func units(_ count: UInt, _ characters: UnsafePointer<UInt16>?) throws(MacError) -> [UInt16] {
    guard count > 0 else { return [] }
    guard count <= 255 else { throw .nameTooLong }
    return Array(UnsafeBufferPointer(start: try needed(characters), count: Int(count)))
}

/// Fills in an HFSUniStr255.
private func store(_ name: [UInt16], in record: UnsafeMutableRawPointer) {
    let units = name.prefix(255)
    record.storeBytes(of: UInt16(units.count), as: UInt16.self)
    for (index, unit) in units.enumerated() { record.storeBytes(of: unit, toByteOffset: 2 + 2 * index, as: UInt16.self) }
}

private func storeSpec(_ path: String, in spec: UnsafeMutableRawPointer?) {
    if let spec { referenced.files.spec(forPath: path).store(in: spec) }
}

// MARK: FSRefs

@c(FSpMakeFSRef)
public func fspMakeFSRef(_ spec: UnsafeRawPointer?, _ newRef: UnsafeMutableRawPointer?) -> Int16 {
    result { () throws(MacError) in
        let spec = FileSpec(record: try needed(spec))
        guard let path = referenced.files.path(of: spec), let found = referenced.files.lookUp(path) else { throw .fileNotFound }
        try referenced.reference(to: found).store(in: try needed(newRef))
    }
}

@c(FSMakeFSRefUnicode)
public func fsMakeFSRefUnicode(_ parent: UnsafeRawPointer?, _ length: UInt, _ name: UnsafePointer<UInt16>?, _ encoding: UInt32, _ newRef: UnsafeMutableRawPointer?) -> Int16 {
    result { () throws(MacError) in try referenced.item(of: try item(parent), named: try units(length, name)).store(in: try needed(newRef)) }
}

@c(FSPathMakeRef)
public func fsPathMakeRef(_ path: UnsafePointer<CChar>?, _ ref: UnsafeMutableRawPointer?, _ isDirectory: UnsafeMutablePointer<UInt8>?) -> Int32 {
    fsPathMakeRefWithOptions(path, 0, ref, isDirectory)
}

@c(FSPathMakeRefWithOptions)
public func fsPathMakeRefWithOptions(_ path: UnsafePointer<CChar>?, _ options: UInt32, _ ref: UnsafeMutableRawPointer?, _ isDirectory: UnsafeMutablePointer<UInt8>?) -> Int32 {
    Int32(result { () throws(MacError) in
        let ref = try needed(ref)
        // Bit 0 asks for a link itself, not what it is to.
        let found = try referenced.reference(toPath: String(cString: try needed(path)), followingLinks: options & 1 == 0)
        found.store(in: ref)
        isDirectory?.pointee = found.isDirectory ? 1 : 0
    })
}

@c(FSRefMakePath)
public func fsRefMakePath(_ ref: UnsafeRawPointer?, _ path: UnsafeMutablePointer<UInt8>?, _ size: UInt32) -> Int32 {
    Int32(result { () throws(MacError) in
        let bytes = Array(try referenced.path(of: try item(ref)).utf8) + [0], path = try needed(path)
        guard bytes.count <= Int(clamping: size) else { throw .fileNotFound }
        path.update(from: bytes, count: bytes.count)
    })
}

@c(FSCompareFSRefs)
public func fsCompareFSRefs(_ one: UnsafeRawPointer?, _ other: UnsafeRawPointer?) -> Int16 {
    result { () throws(MacError) in try referenced.compare(try item(one), try item(other)) }
}

@c(FSIsFSRefValid)
public func fsIsFSRefValid(_ ref: UnsafeRawPointer?) -> UInt8 {
    result { () throws(MacError) in _ = try referenced.path(of: try item(ref)) } == 0 ? 1 : 0
}

@c(FSResolveNodeID)
public func fsResolveNodeID(_ volume: Int16, _ node: UInt32, _ newRef: UnsafeMutableRawPointer?) -> Int32 {
    Int32(result { () throws(MacError) in try referenced.item(node: node, volume: volume).store(in: try needed(newRef)) })
}

// MARK: Making, moving and deleting

private func create(_ parent: UnsafeRawPointer?, _ name: [UInt16], isDirectory: Bool, _ which: UInt32, _ info: UnsafeRawPointer?,
                    _ newRef: UnsafeMutableRawPointer?, _ newSpec: UnsafeMutableRawPointer?) throws(MacError) -> String {
    let made = try referenced.create(in: try item(parent), named: name, isDirectory: isDirectory, CatalogFields(rawValue: which), info)
    let path = try referenced.path(of: made)
    if let newRef { made.store(in: newRef) }
    storeSpec(path, in: newSpec)
    return path
}

@c(FSCreateFileUnicode)
public func fsCreateFileUnicode(_ parent: UnsafeRawPointer?, _ length: UInt, _ name: UnsafePointer<UInt16>?, _ which: UInt32, _ info: UnsafeRawPointer?,
                                _ newRef: UnsafeMutableRawPointer?, _ newSpec: UnsafeMutableRawPointer?) -> Int16 {
    result { () throws(MacError) in _ = try create(parent, try units(length, name), isDirectory: false, which, info, newRef, newSpec) }
}

@c(FSCreateDirectoryUnicode)
public func fsCreateDirectoryUnicode(_ parent: UnsafeRawPointer?, _ length: UInt, _ name: UnsafePointer<UInt16>?, _ which: UInt32, _ info: UnsafeRawPointer?,
                                     _ newRef: UnsafeMutableRawPointer?, _ newSpec: UnsafeMutableRawPointer?, _ newID: UnsafeMutablePointer<UInt32>?) -> Int16 {
    result { () throws(MacError) in
        let path = try create(parent, try units(length, name), isDirectory: true, which, info, newRef, newSpec)
        if let newID, let id = referenced.files.directoryID(ofFolder: path) { newID.pointee = id.rawValue }
    }
}

@c(FSDeleteObject)
public func fsDeleteObject(_ ref: UnsafeRawPointer?) -> Int16 {
    result { () throws(MacError) in try referenced.delete(try item(ref)) }
}

@c(FSUnlinkObject)
public func fsUnlinkObject(_ ref: UnsafeRawPointer?) -> Int16 {
    result { () throws(MacError) in try referenced.delete(try item(ref), evenIfOpen: true) }
}

@c(FSMoveObject)
public func fsMoveObject(_ ref: UnsafeRawPointer?, _ folder: UnsafeRawPointer?, _ newRef: UnsafeMutableRawPointer?) -> Int16 {
    result { () throws(MacError) in
        let moved = try referenced.move(try item(ref), into: try item(folder))
        if let newRef { moved.store(in: newRef) }
    }
}

@c(FSRenameUnicode)
public func fsRenameUnicode(_ ref: UnsafeRawPointer?, _ length: UInt, _ name: UnsafePointer<UInt16>?, _ encoding: UInt32, _ newRef: UnsafeMutableRawPointer?) -> Int16 {
    result { () throws(MacError) in
        let renamed = try referenced.rename(try item(ref), to: try units(length, name))
        if let newRef { renamed.store(in: newRef) }
    }
}

@c(FSExchangeObjects)
public func fsExchangeObjects(_ ref: UnsafeRawPointer?, _ other: UnsafeRawPointer?) -> Int16 {
    result { () throws(MacError) in try referenced.exchange(try item(ref), try item(other)) }
}

// MARK: Catalog information

@c(FSGetCatalogInfo)
public func fsGetCatalogInfo(_ ref: UnsafeRawPointer?, _ which: UInt32, _ info: UnsafeMutableRawPointer?, _ name: UnsafeMutableRawPointer?, _ spec: UnsafeMutableRawPointer?,
                             _ parent: UnsafeMutableRawPointer?) -> Int16 {
    result { () throws(MacError) in
        let path = try referenced.path(of: try item(ref))
        if let info { try referenced.information(path, CatalogFields(rawValue: which), in: info) }
        if let name { store(referenced.displayName(path), in: name) }
        storeSpec(path, in: spec)
        guard let parent else { return }
        if path == "/" {
            // Nothing is above the top folder, so these bytes are no FSRef.
            parent.initializeMemory(as: UInt8.self, repeating: 0, count: FileReference.size)
        } else {
            try referenced.reference(to: ReferencedFiles.parent(of: path)).store(in: parent)
        }
    }
}

@c(FSSetCatalogInfo)
public func fsSetCatalogInfo(_ ref: UnsafeRawPointer?, _ which: UInt32, _ info: UnsafeRawPointer?) -> Int16 {
    result { () throws(MacError) in try referenced.setInformation(try item(ref), CatalogFields(rawValue: which), info) }
}

@c(FSOpenIterator)
public func fsOpenIterator(_ folder: UnsafeRawPointer?, _ flags: UInt32, _ iterator: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    result { () throws(MacError) in
        let place = try needed(iterator)
        place.pointee = Unmanaged.passRetained(try referenced.items(of: try item(folder), flags: flags)).toOpaque()
    }
}

@c(FSCloseIterator)
public func fsCloseIterator(_ iterator: UnsafeMutableRawPointer?) -> Int16 {
    result { () throws(MacError) in Unmanaged<FolderItems>.fromOpaque(try needed(iterator)).release() }
}

/// Where a program wants what is known of several items, each place for an array or nothing.
private struct Answers {
    var actual: UnsafeMutablePointer<UInt>?
    var which: UInt32
    var infos: UnsafeMutableRawPointer?, refs: UnsafeMutableRawPointer?, specs: UnsafeMutableRawPointer?, names: UnsafeMutableRawPointer?
    var count = 0

    /// Answers the next item. One that goes away meanwhile isn't told of.
    mutating func add(_ path: String) {
        guard let found = try? referenced.reference(to: path) else { return }
        if let infos, (try? referenced.information(path, CatalogFields(rawValue: which), in: infos + count * CatalogRecord.size)) == nil { return }
        if let refs { found.store(in: refs + count * FileReference.size) }
        if let specs { storeSpec(path, in: specs + count * FileSpec.recordSize) }
        if let names { store(referenced.displayName(path), in: names + count * 512) }
        count += 1
        actual?.pointee = UInt(count)
    }
}

private func folderItems(_ iterator: UnsafeMutableRawPointer?) throws(MacError) -> FolderItems { Unmanaged<FolderItems>.fromOpaque(try needed(iterator)).takeUnretainedValue() }

@c(FSGetCatalogInfoBulk)
public func fsGetCatalogInfoBulk(_ iterator: UnsafeMutableRawPointer?, _ maximum: UInt, _ actual: UnsafeMutablePointer<UInt>?, _ changed: UnsafeMutablePointer<UInt8>?, _ which: UInt32,
                                 _ infos: UnsafeMutableRawPointer?, _ refs: UnsafeMutableRawPointer?, _ specs: UnsafeMutableRawPointer?, _ names: UnsafeMutableRawPointer?) -> Int16 {
    changed?.pointee = 0
    actual?.pointee = 0
    return result { () throws(MacError) in
        guard maximum > 0 else { throw .badItemCount }
        let items = try folderItems(iterator)
        var answers = Answers(actual: actual, which: which, infos: infos, refs: refs, specs: specs, names: names)
        while answers.count < Int(clamping: maximum) {
            guard let path = referenced.next(items) else { throw .noMoreItems }
            answers.add(path)
        }
    }
}

/// Goes on through a folder's items to those that an FSSearchParams describes.
@c(FSCatalogSearch)
public func fsCatalogSearch(_ iterator: UnsafeMutableRawPointer?, _ search: UnsafeRawPointer?, _ maximum: UInt, _ actual: UnsafeMutablePointer<UInt>?, _ changed: UnsafeMutablePointer<UInt8>?,
                            _ which: UInt32, _ infos: UnsafeMutableRawPointer?, _ refs: UnsafeMutableRawPointer?, _ specs: UnsafeMutableRawPointer?, _ names: UnsafeMutableRawPointer?) -> Int16 {
    changed?.pointee = 0
    actual?.pointee = 0
    return result { () throws(MacError) in
        guard maximum > 0 else { throw .badItemCount }
        let items = try folderItems(iterator), search = try needed(search)
        // The time, the bits, the name's length, the name, and the two records.
        func pointer(_ offset: Int) -> UnsafeRawPointer? { UnsafeRawPointer(bitPattern: search.loadUnaligned(fromByteOffset: offset, as: UInt.self)) }
        let bits = search.loadUnaligned(fromByteOffset: 4, as: UInt32.self)
        let name = bits & 3 == 0 ? [] : try units(search.loadUnaligned(fromByteOffset: 8, as: UInt.self), pointer(12)?.assumingMemoryBound(to: UInt16.self))
        let criteria = try CatalogCriteria(bits: bits, name: name, lower: pointer(16), upper: pointer(20))
        var answers = Answers(actual: actual, which: which, infos: infos, refs: refs, specs: specs, names: names)
        try referenced.search(items, for: criteria, atMost: Int(clamping: maximum), time: search.loadUnaligned(as: Int32.self)) { answers.add($0) }
    }
}

// MARK: Forks

@c(FSGetDataForkName)
public func fsGetDataForkName(_ name: UnsafeMutableRawPointer?) -> Int16 {
    result { () throws(MacError) in store([], in: try needed(name)) }
}

@c(FSGetResourceForkName)
public func fsGetResourceForkName(_ name: UnsafeMutableRawPointer?) -> Int16 {
    result { () throws(MacError) in store(ReferencedFiles.resourceForkName, in: try needed(name)) }
}

@c(FSCreateFork)
public func fsCreateFork(_ ref: UnsafeRawPointer?, _ length: UInt, _ name: UnsafePointer<UInt16>?) -> Int16 {
    result { () throws(MacError) in try referenced.createFork(try item(ref), named: try units(length, name)) }
}

@c(FSDeleteFork)
public func fsDeleteFork(_ ref: UnsafeRawPointer?, _ length: UInt, _ name: UnsafePointer<UInt16>?) -> Int16 {
    result { () throws(MacError) in try referenced.deleteFork(try item(ref), named: try units(length, name)) }
}

/// A CatPositionRec's first number is which fork comes next.
@c(FSIterateForks)
public func fsIterateForks(_ ref: UnsafeRawPointer?, _ position: UnsafeMutablePointer<Int32>?, _ name: UnsafeMutableRawPointer?, _ size: UnsafeMutablePointer<Int64>?,
                           _ physicalSize: UnsafeMutablePointer<UInt64>?) -> Int16 {
    result { () throws(MacError) in
        let position = try needed(position)
        let fork = try referenced.fork(try item(ref), at: Int(position.pointee))
        position.pointee += 1
        if let name { store(fork.name, in: name) }
        size?.pointee = fork.size
        physicalSize?.pointee = UInt64(clamping: fork.physicalSize)
    }
}

@c(FSOpenFork)
public func fsOpenFork(_ ref: UnsafeRawPointer?, _ length: UInt, _ name: UnsafePointer<UInt16>?, _ permission: Int8, _ reference: UnsafeMutablePointer<Int16>?) -> Int16 {
    result { () throws(MacError) in
        let place = try needed(reference)
        place.pointee = try referenced.openFork(try item(ref), named: try units(length, name), permission: permission)
    }
}

@c(FSCreateFileAndOpenForkUnicode)
public func fsCreateFileAndOpenForkUnicode(_ parent: UnsafeRawPointer?, _ length: UInt, _ name: UnsafePointer<UInt16>?, _ which: UInt32, _ info: UnsafeRawPointer?,
                                           _ forkLength: UInt, _ forkName: UnsafePointer<UInt16>?, _ permission: Int8, _ reference: UnsafeMutablePointer<Int16>?,
                                           _ newRef: UnsafeMutableRawPointer?) -> Int32 {
    Int32(result { () throws(MacError) in
        let place = try needed(reference), fork = try units(forkLength, forkName)
        let made = try referenced.create(in: try item(parent), named: try units(length, name), isDirectory: false, CatalogFields(rawValue: which), info)
        do throws(MacError) {
            place.pointee = try referenced.openFork(made, named: fork, permission: permission)
        } catch {
            // No file is left without its open fork.
            try? referenced.delete(made)
            throw error
        }
        if let newRef { made.store(in: newRef) }
    })
}

@c(FSReadFork)
public func fsReadFork(_ reference: Int16, _ mode: UInt16, _ offset: Int64, _ count: UInt, _ buffer: UnsafeMutableRawPointer?, _ actual: UnsafeMutablePointer<UInt>?) -> Int16 {
    actual?.pointee = 0
    return result { () throws(MacError) in
        let bytes = UnsafeMutableRawBufferPointer(start: count == 0 ? nil : try needed(buffer), count: Int(clamping: count))
        let read = try referenced.read(reference, mode: mode, offset: offset, into: bytes)
        actual?.pointee = UInt(read.count)
        if read.isEnd { throw .endOfFile }
    }
}

@c(FSWriteFork)
public func fsWriteFork(_ reference: Int16, _ mode: UInt16, _ offset: Int64, _ count: UInt, _ buffer: UnsafeRawPointer?, _ actual: UnsafeMutablePointer<UInt>?) -> Int16 {
    actual?.pointee = 0
    return result { () throws(MacError) in
        let bytes = UnsafeRawBufferPointer(start: count == 0 ? nil : try needed(buffer), count: Int(clamping: count))
        actual?.pointee = UInt(try referenced.write(reference, mode: mode, offset: offset, bytes))
    }
}

@c(FSGetForkPosition)
public func fsGetForkPosition(_ reference: Int16, _ position: UnsafeMutablePointer<Int64>?) -> Int16 {
    result { () throws(MacError) in try needed(position).pointee = try referenced.position(reference) }
}

@c(FSSetForkPosition)
public func fsSetForkPosition(_ reference: Int16, _ mode: UInt16, _ offset: Int64) -> Int16 {
    result { () throws(MacError) in try referenced.setPosition(reference, mode: mode, offset: offset) }
}

@c(FSGetForkSize)
public func fsGetForkSize(_ reference: Int16, _ size: UnsafeMutablePointer<Int64>?) -> Int16 {
    result { () throws(MacError) in try needed(size).pointee = try referenced.size(reference) }
}

@c(FSSetForkSize)
public func fsSetForkSize(_ reference: Int16, _ mode: UInt16, _ offset: Int64) -> Int16 {
    result { () throws(MacError) in try referenced.setSize(reference, mode: mode, offset: offset) }
}

@c(FSAllocateFork)
public func fsAllocateFork(_ reference: Int16, _ flags: UInt16, _ mode: UInt16, _ offset: Int64, _ count: UInt64, _ actual: UnsafeMutablePointer<UInt64>?) -> Int16 {
    actual?.pointee = 0
    return result { () throws(MacError) in
        let taken = try referenced.allocate(reference, mode: mode, offset: offset, count: count)
        actual?.pointee = taken
    }
}

@c(FSFlushFork)
public func fsFlushFork(_ reference: Int16) -> Int16 { result { () throws(MacError) in try referenced.flush(reference) } }

@c(FSCloseFork)
public func fsCloseFork(_ reference: Int16) -> Int16 { ClassicFiles.shared.close(reference) }

@c(FSGetForkCBInfo)
public func fsGetForkCBInfo(_ desired: Int16, _ volume: Int16, _ iterator: UnsafeMutablePointer<Int16>?, _ actual: UnsafeMutablePointer<Int16>?, _ info: UnsafeMutableRawPointer?,
                            _ ref: UnsafeMutableRawPointer?, _ name: UnsafeMutableRawPointer?) -> Int16 {
    result { () throws(MacError) in
        let previous = desired == 0 ? try needed(iterator).pointee : 0
        let open = try referenced.openFork(desired, after: previous, volume: volume)
        if desired == 0 { iterator?.pointee = open.number }
        actual?.pointee = open.number
        if let info {
            let node = try referenced.files.catalogInfo(at: open.fork.path).nodeID
            ForkRecord.store(open.fork, node: node, volume: referenced.files.volume.reference, in: info)
        }
        if let ref { try referenced.reference(to: open.fork.path).store(in: ref) }
        if let name { store(open.fork.kind == .resource ? ReferencedFiles.resourceForkName : [], in: name) }
    }
}
/// A string with the characters of an HFSUniStr255, for the caller to release.
@c(FSCreateStringFromHFSUniStr)
public func fsCreateStringFromHFSUniStr(_ allocator: UnsafeRawPointer?, _ name: UnsafeRawPointer?) -> UnsafeRawPointer? {
    name.map { name in
        let count = Int(min(name.loadUnaligned(as: UInt16.self), 255))
        return ownedString(String(decoding: (0 ..< count).map { name.loadUnaligned(fromByteOffset: 2 + 2 * $0, as: UInt16.self) }, as: UTF16.self))
    }
}

/// Stores a string of at most 255 characters as an HFSUniStr255.
@c(FSGetHFSUniStrFromString)
public func fsGetHFSUniStrFromString(_ string: UnsafeRawPointer?, _ name: UnsafeMutableRawPointer?) -> Int32 {
    guard let units = characters(ofString: string), let name else { return -50 }
    guard units.count <= 255 else { return -1410 }
    name.storeBytes(of: UInt16(units.count), as: UInt16.self)
    for (index, unit) in units.enumerated() { name.storeBytes(of: unit, toByteOffset: 2 + 2 * index, as: UInt16.self) }
    return 0
}
#endif
