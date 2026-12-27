// The Alias Manager's calls in the 32-bit CarbonCore off Apple platforms:
// thin exports over CarbonCorePrivate's AliasManager. A record is in a
// handle, with its numbers' high bytes first on every machine.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import GraphiteCore
import GraphiteFiles

private var aliases: AliasManager { AliasManager.shared }
private var referenced: ReferencedFiles { ReferencedFiles.shared }
private var memory: MemoryManager { ResourceManager.shared.memory }

private func result(_ body: () throws(MacError) -> Void) -> Int16 {
    do {
        try body()
        return 0
    } catch {
        return Int16(truncatingIfNeeded: error.code)
    }
}

/// The place for a result that a call must have.
private func needed<T>(_ pointer: T?) throws(MacError) -> T {
    guard let pointer else { throw .parameter }
    return pointer
}

private func check(_ status: Int16) throws(MacError) {
    if status != 0 { throw MacError(Int32(status)) }
}

// MARK: Items

/// The path an FSRef names.
private func path(_ ref: UnsafeRawPointer?) throws(MacError) -> String {
    guard let found = FileReference(try needed(ref)) else { throw .badReference }
    return try referenced.path(of: found)
}

/// The path a spec names, there or not.
private func path(ofSpec spec: UnsafeRawPointer?) throws(MacError) -> String {
    guard let path = aliases.files.path(of: FileSpec(record: try needed(spec))) else { throw .directoryNotFound }
    return path
}

private func storeRef(_ path: String, _ ref: UnsafeMutableRawPointer) throws(MacError) { try referenced.reference(to: path).store(in: ref) }
private func storeSpec(_ path: String, _ spec: UnsafeMutableRawPointer) { aliases.files.spec(forPath: path).store(in: spec) }

private func isThere(_ path: String) -> Bool { (try? Alias(target: path)) != nil }
private func isFolder(_ path: String) -> Bool { (try? Alias(target: path))?.isDirectory ?? false }

/// The path of a name in a folder, there or not.
private func path(_ parent: UnsafeRawPointer?, _ length: UInt, _ name: UnsafePointer<UInt16>?) throws(MacError) -> String {
    let folder = try path(parent)
    guard length > 0, let name else { throw .missingName }
    guard length <= 255 else { throw .nameTooLong }
    let text = String(decoding: UnsafeBufferPointer(start: name, count: Int(length)), as: UTF16.self)
    let path = (folder == "/" ? "" : folder) + "/" + FileNames.posix(text)
    return aliases.files.lookUp(path) ?? path
}

// MARK: Records

/// The record in a handle, which may have a program's own bytes after it.
private func record(_ handle: UnsafeMutableRawPointer?) throws(MacError) -> AliasContents {
    let handle = UInt(bitPattern: handle)
    guard handle != 0, memory.isHandle(handle), let record = AliasContents(memory.bytes(of: handle)) else { throw .parameter }
    return record
}

/// Puts a record in a handle, and leaves a program's own bytes alone.
private func put(_ record: AliasContents, in handle: UnsafeMutableRawPointer?) throws(MacError) {
    let handle = UInt(bitPattern: handle)
    try check(memory.setBytes(AliasManager.bytes(of: record, replacing: memory.bytes(of: handle)), of: handle))
}

private typealias NewHandle = UnsafeMutablePointer<UnsafeMutableRawPointer?>

private func make(_ alias: NewHandle?, _ record: () throws(MacError) -> AliasContents) throws(MacError) {
    let alias = try needed(alias)
    alias.pointee = nil
    let bytes = try record().bytes, handle = memory.newHandle(bytes.count)
    guard handle != 0 else { throw .memoryFull }
    try check(memory.setBytes(bytes, of: handle))
    alias.pointee = UnsafeMutableRawPointer(bitPattern: handle)
}

/// Makes the record of an item, or of one that isn't there, which is an
/// error too.
private func make(_ alias: NewHandle?, of target: String, from file: String?, isMinimal: Bool, isDirectory: UnsafeMutablePointer<UInt8>? = nil) throws(MacError) {
    let hint = isDirectory.map { $0.pointee != 0 }
    try make(alias) { () throws(MacError) in try aliases.record(of: target, from: file, isMinimal: isMinimal, isDirectory: hint) }
    guard isThere(target) else { throw .fileNotFound }
    isDirectory?.pointee = isFolder(target) ? 1 : 0
}

// MARK: Making records

@c(NewAlias)
public func newAlias(_ from: UnsafeRawPointer?, _ target: UnsafeRawPointer?, _ alias: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    result { () throws(MacError) in try make(alias, of: try path(ofSpec: target), from: from == nil ? nil : try path(ofSpec: from), isMinimal: false) }
}

@c(NewAliasMinimal)
public func newAliasMinimal(_ target: UnsafeRawPointer?, _ alias: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    result { () throws(MacError) in try make(alias, of: try path(ofSpec: target), from: nil, isMinimal: true) }
}

/// There are no zones and no servers.
@c(NewAliasMinimalFromFullPath)
public func newAliasMinimalFromFullPath(_ length: Int16, _ text: UnsafeRawPointer?, _ zone: UnsafePointer<UInt8>?, _ server: UnsafePointer<UInt8>?,
                                        _ alias: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    result { () throws(MacError) in
        guard length > 0 else { throw .parameter }
        let bytes = Array(UnsafeRawBufferPointer(start: try needed(text), count: Int(length)))
        try make(alias) { () throws(MacError) in try aliases.record(ofColonPath: PascalString(bytes: bytes)) }
    }
}

@c(FSNewAlias)
public func fsNewAlias(_ from: UnsafeRawPointer?, _ target: UnsafeRawPointer?, _ alias: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    result { () throws(MacError) in try make(alias, of: try path(target), from: from == nil ? nil : try path(from), isMinimal: false) }
}

@c(FSNewAliasMinimal)
public func fsNewAliasMinimal(_ target: UnsafeRawPointer?, _ alias: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    result { () throws(MacError) in try make(alias, of: try path(target), from: nil, isMinimal: true) }
}

@c(FSNewAliasUnicode)
public func fsNewAliasUnicode(_ from: UnsafeRawPointer?, _ parent: UnsafeRawPointer?, _ length: UInt, _ name: UnsafePointer<UInt16>?,
                              _ alias: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ isDirectory: UnsafeMutablePointer<UInt8>?) -> Int16 {
    result { () throws(MacError) in
        try make(alias, of: try path(parent, length, name), from: from == nil ? nil : try path(from), isMinimal: false, isDirectory: isDirectory)
    }
}

@c(FSNewAliasMinimalUnicode)
public func fsNewAliasMinimalUnicode(_ parent: UnsafeRawPointer?, _ length: UInt, _ name: UnsafePointer<UInt16>?, _ alias: UnsafeMutablePointer<UnsafeMutableRawPointer?>?,
                                     _ isDirectory: UnsafeMutablePointer<UInt8>?) -> Int16 {
    result { () throws(MacError) in try make(alias, of: try path(parent, length, name), from: nil, isMinimal: true, isDirectory: isDirectory) }
}

@c(FSNewAliasFromPath)
public func fsNewAliasFromPath(_ from: UnsafePointer<CChar>?, _ target: UnsafePointer<CChar>?, _ flags: UInt32, _ alias: UnsafeMutablePointer<UnsafeMutableRawPointer?>?,
                               _ isDirectory: UnsafeMutablePointer<UInt8>?) -> Int32 {
    Int32(result { () throws(MacError) in
        let target = String(cString: try needed(target))
        guard target.hasPrefix("/") else { throw .parameter }
        try make(alias, of: target, from: from.map { String(cString: $0) }, isMinimal: false, isDirectory: isDirectory)
    })
}

// MARK: Updating records

private func update(_ handle: UnsafeMutableRawPointer?, _ target: String, from file: String?, _ changed: UnsafeMutablePointer<UInt8>?) throws(MacError) {
    let old = try record(handle), new = try aliases.record(of: target, from: file)
    guard isThere(target) else { throw .fileNotFound }
    changed?.pointee = old == new ? 0 : 1
    if old != new { try put(new, in: handle) }
}

@c(UpdateAlias)
public func updateAlias(_ from: UnsafeRawPointer?, _ target: UnsafeRawPointer?, _ alias: UnsafeMutableRawPointer?, _ changed: UnsafeMutablePointer<UInt8>?) -> Int16 {
    result { () throws(MacError) in try update(alias, try path(ofSpec: target), from: from == nil ? nil : try path(ofSpec: from), changed) }
}

@c(FSUpdateAlias)
public func fsUpdateAlias(_ from: UnsafeRawPointer?, _ target: UnsafeRawPointer?, _ alias: UnsafeMutableRawPointer?, _ changed: UnsafeMutablePointer<UInt8>?) -> Int16 {
    result { () throws(MacError) in try update(alias, try path(target), from: from == nil ? nil : try path(from), changed) }
}

// MARK: Resolving records

private func resolve(_ handle: UnsafeMutableRawPointer?, from file: String?, _ changed: UnsafeMutablePointer<UInt8>?) throws(MacError) -> String {
    changed?.pointee = 0
    let found = try aliases.resolve(try record(handle), from: file)
    if let updated = found.updated {
        try put(updated, in: handle)
        changed?.pointee = 1
    }
    return found.path
}

@c(ResolveAlias)
public func resolveAlias(_ from: UnsafeRawPointer?, _ alias: UnsafeMutableRawPointer?, _ target: UnsafeMutableRawPointer?, _ changed: UnsafeMutablePointer<UInt8>?) -> Int16 {
    result { () throws(MacError) in
        let target = try needed(target), old = try record(alias)
        do throws(MacError) {
            storeSpec(try resolve(alias, from: from == nil ? nil : try path(ofSpec: from), changed), target)
        } catch {
            // Where it was, for a program that is to make it again.
            if error == .fileNotFound { storeSpec(old.fullPath, target) }
            throw error
        }
    }
}

/// No volume is mounted, whatever the flags.
@c(ResolveAliasWithMountFlags)
public func resolveAliasWithMountFlags(_ from: UnsafeRawPointer?, _ alias: UnsafeMutableRawPointer?, _ target: UnsafeMutableRawPointer?, _ changed: UnsafeMutablePointer<UInt8>?,
                                       _ flags: UInt) -> Int16 { resolveAlias(from, alias, target, changed) }

@c(FollowFinderAlias)
public func followFinderAlias(_ from: UnsafeRawPointer?, _ alias: UnsafeMutableRawPointer?, _ logon: UInt8, _ target: UnsafeMutableRawPointer?,
                              _ changed: UnsafeMutablePointer<UInt8>?) -> Int16 { resolveAlias(from, alias, target, changed) }

@c(FSResolveAlias)
public func fsResolveAlias(_ from: UnsafeRawPointer?, _ alias: UnsafeMutableRawPointer?, _ target: UnsafeMutableRawPointer?, _ changed: UnsafeMutablePointer<UInt8>?) -> Int16 {
    result { () throws(MacError) in
        let target = try needed(target)
        try storeRef(try resolve(alias, from: from == nil ? nil : try path(from), changed), target)
    }
}

/// No volume is mounted, whatever the flags.
@c(FSResolveAliasWithMountFlags)
public func fsResolveAliasWithMountFlags(_ from: UnsafeRawPointer?, _ alias: UnsafeMutableRawPointer?, _ target: UnsafeMutableRawPointer?, _ changed: UnsafeMutablePointer<UInt8>?,
                                         _ flags: UInt) -> Int16 { fsResolveAlias(from, alias, target, changed) }

@c(FSFollowFinderAlias)
public func fsFollowFinderAlias(_ from: UnsafeMutableRawPointer?, _ alias: UnsafeMutableRawPointer?, _ logon: UInt8, _ target: UnsafeMutableRawPointer?,
                                _ changed: UnsafeMutablePointer<UInt8>?) -> Int16 { fsResolveAlias(from, alias, target, changed) }

// MARK: Matching records

/// Says true for an item to leave out, and may end the search.
private typealias Filter = (_ path: String, _ quits: UnsafeMutablePointer<UInt8>) -> Bool

/// A filter that is given what PBGetCatInfo tells of an item.
private func filter(_ function: UnsafeRawPointer?, _ data: UnsafeMutableRawPointer?) -> Filter? {
    guard let function else { return nil }
    return { path, quits in
        let spec = aliases.files.spec(forPath: path)
        return withUnsafeTemporaryAllocation(byteCount: 108 + 256, alignment: 4) { memory in
            memory.initializeMemory(as: UInt8.self, repeating: 0)
            let base = memory.baseAddress!, name = base + 108
            name.storeBytes(of: UInt8(spec.name.count), as: UInt8.self)
            for (index, byte) in spec.name.bytes.enumerated() { name.storeBytes(of: byte, toByteOffset: 1 + index, as: UInt8.self) }
            base.storeBytes(of: name, toByteOffset: 18, as: UnsafeMutableRawPointer.self)
            base.storeBytes(of: spec.volume, toByteOffset: 22, as: Int16.self)
            base.storeBytes(of: spec.parent.rawValue, toByteOffset: 48, as: UInt32.self)
            guard FileBlockCalls.shared.catalogInformation(FileBlock(base)) == 0 else { return true }
            return unsafeBitCast(function, to: (@convention(c) (UnsafeMutableRawPointer, UnsafeMutablePointer<UInt8>, UnsafeMutableRawPointer?) -> UInt8).self)(base, quits, data) != 0
        }
    }
}

/// Lists the items a record may be for, as many as there is room for.
private func match(_ handle: UnsafeMutableRawPointer?, from file: String?, _ rules: UInt, _ count: UnsafeMutablePointer<Int16>?, _ needsUpdate: UnsafeMutablePointer<UInt8>?, _ filter: Filter?,
                   _ store: (_ path: String, _ index: Int) throws(MacError) -> Void) throws(MacError) {
    let count = try needed(count), room = Int(count.pointee), record = try record(handle)
    count.pointee = 0
    needsUpdate?.pointee = 0
    guard room > 0 else { throw .parameter }
    var found = 0, quits: UInt8 = 0
    // kARMSearchRelFirst.
    for path in aliases.candidates(record, from: file, relativeFirst: rules & 0x400 != 0) where found < room && quits == 0 {
        if let filter, filter(path, &quits) { continue }
        try store(path, found)
        if found == 0, aliases.isOutOfDate(record, for: path) { needsUpdate?.pointee = 1 }
        found += 1
    }
    count.pointee = Int16(found)
    if found == 0 { throw .fileNotFound }
}

@c(MatchAlias)
public func matchAlias(_ from: UnsafeRawPointer?, _ rules: UInt, _ alias: UnsafeMutableRawPointer?, _ count: UnsafeMutablePointer<Int16>?, _ list: UnsafeMutableRawPointer?,
                       _ needsUpdate: UnsafeMutablePointer<UInt8>?, _ function: UnsafeRawPointer?, _ data: UnsafeMutableRawPointer?) -> Int16 {
    result { () throws(MacError) in
        let list = try needed(list), file = from == nil ? nil : try path(ofSpec: from)
        try match(alias, from: file, rules, count, needsUpdate, filter(function, data)) { path, index in storeSpec(path, list + index * FileSpec.recordSize) }
    }
}

@c(MatchAliasNoUI)
public func matchAliasNoUI(_ from: UnsafeRawPointer?, _ rules: UInt, _ alias: UnsafeMutableRawPointer?, _ count: UnsafeMutablePointer<Int16>?, _ list: UnsafeMutableRawPointer?,
                           _ needsUpdate: UnsafeMutablePointer<UInt8>?, _ function: UnsafeRawPointer?, _ data: UnsafeMutableRawPointer?) -> Int16 {
    matchAlias(from, rules, alias, count, list, needsUpdate, function, data)
}

private func matchRefs(_ from: UnsafeRawPointer?, _ rules: UInt, _ alias: UnsafeMutableRawPointer?, _ count: UnsafeMutablePointer<Int16>?, _ list: UnsafeMutableRawPointer?,
                       _ needsUpdate: UnsafeMutablePointer<UInt8>?, _ filter: Filter?) -> Int16 {
    result { () throws(MacError) in
        let list = try needed(list), file = from == nil ? nil : try path(from)
        try match(alias, from: file, rules, count, needsUpdate, filter) { (path, index) throws(MacError) in try storeRef(path, list + index * FileReference.size) }
    }
}

@c(FSMatchAlias)
public func fsMatchAlias(_ from: UnsafeRawPointer?, _ rules: UInt, _ alias: UnsafeMutableRawPointer?, _ count: UnsafeMutablePointer<Int16>?, _ list: UnsafeMutableRawPointer?,
                         _ needsUpdate: UnsafeMutablePointer<UInt8>?, _ function: UnsafeRawPointer?, _ data: UnsafeMutableRawPointer?) -> Int16 {
    matchRefs(from, rules, alias, count, list, needsUpdate, filter(function, data))
}

@c(FSMatchAliasNoUI)
public func fsMatchAliasNoUI(_ from: UnsafeRawPointer?, _ rules: UInt, _ alias: UnsafeMutableRawPointer?, _ count: UnsafeMutablePointer<Int16>?, _ list: UnsafeMutableRawPointer?,
                             _ needsUpdate: UnsafeMutablePointer<UInt8>?, _ function: UnsafeRawPointer?, _ data: UnsafeMutableRawPointer?) -> Int16 {
    fsMatchAlias(from, rules, alias, count, list, needsUpdate, function, data)
}

/// Its filter is given an FSRef.
@c(FSMatchAliasBulk)
public func fsMatchAliasBulk(_ from: UnsafeRawPointer?, _ rules: UInt, _ alias: UnsafeMutableRawPointer?, _ count: UnsafeMutablePointer<Int16>?, _ list: UnsafeMutableRawPointer?,
                             _ needsUpdate: UnsafeMutablePointer<UInt8>?, _ function: UnsafeRawPointer?, _ data: UnsafeMutableRawPointer?) -> Int32 {
    let filter: Filter? = function.map { function in
        { path, quits in
            withUnsafeTemporaryAllocation(byteCount: FileReference.size, alignment: 4) { ref in
                guard result({ () throws(MacError) in try storeRef(path, ref.baseAddress!) }) == 0 else { return true }
                return unsafeBitCast(function, to: (@convention(c) (UnsafeRawPointer, UnsafeMutablePointer<UInt8>, UnsafeMutableRawPointer?) -> UInt8).self)(ref.baseAddress!, quits, data) != 0
            }
        }
    }
    return Int32(matchRefs(from, rules, alias, count, list, needsUpdate, filter))
}

/// The pointer for a function that filters matches: the function itself.
@c(NewAliasFilterUPP)
public func newAliasFilterUPP(_ function: UnsafeRawPointer?) -> UnsafeRawPointer? { function }

@c(DisposeAliasFilterUPP)
public func disposeAliasFilterUPP(_ pointer: UnsafeRawPointer?) {}

@c(InvokeAliasFilterUPP)
public func invokeAliasFilterUPP(_ block: UnsafeMutableRawPointer?, _ quits: UnsafeMutablePointer<UInt8>?, _ data: UnsafeMutableRawPointer?, _ pointer: UnsafeRawPointer?) -> UInt8 {
    guard let pointer else { return 0 }
    return unsafeBitCast(pointer, to: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<UInt8>?, UnsafeMutableRawPointer?) -> UInt8).self)(block, quits, data)
}

// MARK: What a record says

@c(GetAliasInfo)
public func getAliasInfo(_ alias: UnsafeMutableRawPointer?, _ index: Int16, _ string: UnsafeMutablePointer<UInt8>?) -> Int16 {
    result { () throws(MacError) in
        let bytes = PascalString(try aliases.name(Int(index), in: try record(alias)))?.bytes.prefix(FileNames.specLength) ?? []
        let string = try needed(string)
        string[0] = UInt8(bytes.count)
        for (index, byte) in bytes.enumerated() { string[1 + index] = byte }
    }
}

private func contents(_ handle: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { handle?.load(as: UnsafeMutableRawPointer?.self) }

@c(GetAliasSizeFromPtr)
public func getAliasSizeFromPtr(_ record: UnsafeRawPointer?) -> Int { record.map { Int(UInt16(bigEndian: $0.loadUnaligned(fromByteOffset: 4, as: UInt16.self))) } ?? 0 }

@c(GetAliasSize)
public func getAliasSize(_ alias: UnsafeMutableRawPointer?) -> Int { getAliasSizeFromPtr(contents(alias)) }

@c(GetAliasUserTypeFromPtr)
public func getAliasUserTypeFromPtr(_ record: UnsafeRawPointer?) -> UInt32 { record.map { UInt32(bigEndian: $0.loadUnaligned(as: UInt32.self)) } ?? 0 }

@c(GetAliasUserType)
public func getAliasUserType(_ alias: UnsafeMutableRawPointer?) -> UInt32 { getAliasUserTypeFromPtr(contents(alias)) }

@c(SetAliasUserTypeWithPtr)
public func setAliasUserTypeWithPtr(_ record: UnsafeMutableRawPointer?, _ type: UInt32) { record?.storeBytes(of: type.bigEndian, as: UInt32.self) }

@c(SetAliasUserType)
public func setAliasUserType(_ alias: UnsafeMutableRawPointer?, _ type: UInt32) { setAliasUserTypeWithPtr(contents(alias), type) }

// MARK: Alias files

private func isAlias(_ path: String, _ isAlias: UnsafeMutablePointer<UInt8>?, _ isDirectory: UnsafeMutablePointer<UInt8>?) throws(MacError) {
    let found = aliases.isAlias(path)
    guard found || isThere(path) else { throw .fileNotFound }
    isAlias?.pointee = found ? 1 : 0
    isDirectory?.pointee = !found && isFolder(path) ? 1 : 0
}

@c(IsAliasFile)
public func isAliasFile(_ spec: UnsafeRawPointer?, _ aliasFlag: UnsafeMutablePointer<UInt8>?, _ folderFlag: UnsafeMutablePointer<UInt8>?) -> Int16 {
    result { () throws(MacError) in try isAlias(try path(ofSpec: spec), aliasFlag, folderFlag) }
}

@c(FSIsAliasFile)
public func fsIsAliasFile(_ ref: UnsafeRawPointer?, _ aliasFlag: UnsafeMutablePointer<UInt8>?, _ folderFlag: UnsafeMutablePointer<UInt8>?) -> Int16 {
    result { () throws(MacError) in try isAlias(try path(ref), aliasFlag, folderFlag) }
}

/// Finds what an item stands for: its path, or nothing for no alias.
private func resolveFile(_ path: String, _ chains: UInt8, _ isDirectory: UnsafeMutablePointer<UInt8>?, _ wasAlias: UnsafeMutablePointer<UInt8>?) throws(MacError) -> String? {
    isDirectory?.pointee = 0
    wasAlias?.pointee = aliases.isAlias(path) ? 1 : 0
    let found = try aliases.resolveFile(path, followingChains: chains != 0)
    guard found.wasAlias || isThere(path) else { throw .fileNotFound }
    isDirectory?.pointee = isFolder(found.path) ? 1 : 0
    return found.wasAlias ? found.path : nil
}

@c(ResolveAliasFile)
public func resolveAliasFile(_ spec: UnsafeMutableRawPointer?, _ chains: UInt8, _ isDirectory: UnsafeMutablePointer<UInt8>?, _ wasAlias: UnsafeMutablePointer<UInt8>?) -> Int16 {
    result { () throws(MacError) in
        let spec = try needed(spec)
        if let found = try resolveFile(try path(ofSpec: spec), chains, isDirectory, wasAlias) { storeSpec(found, spec) }
    }
}

/// No volume is mounted, whatever the flags.
@c(ResolveAliasFileWithMountFlags)
public func resolveAliasFileWithMountFlags(_ spec: UnsafeMutableRawPointer?, _ chains: UInt8, _ isDirectory: UnsafeMutablePointer<UInt8>?, _ wasAlias: UnsafeMutablePointer<UInt8>?,
                                           _ flags: UInt) -> Int16 { resolveAliasFile(spec, chains, isDirectory, wasAlias) }

@c(ResolveAliasFileWithMountFlagsNoUI)
public func resolveAliasFileWithMountFlagsNoUI(_ spec: UnsafeMutableRawPointer?, _ chains: UInt8, _ isDirectory: UnsafeMutablePointer<UInt8>?, _ wasAlias: UnsafeMutablePointer<UInt8>?,
                                               _ flags: UInt) -> Int16 { resolveAliasFile(spec, chains, isDirectory, wasAlias) }

@c(FSResolveAliasFile)
public func fsResolveAliasFile(_ ref: UnsafeMutableRawPointer?, _ chains: UInt8, _ isDirectory: UnsafeMutablePointer<UInt8>?, _ wasAlias: UnsafeMutablePointer<UInt8>?) -> Int16 {
    result { () throws(MacError) in
        let ref = try needed(ref)
        if let found = try resolveFile(try path(ref), chains, isDirectory, wasAlias) { try storeRef(found, ref) }
    }
}

/// No volume is mounted, whatever the flags.
@c(FSResolveAliasFileWithMountFlags)
public func fsResolveAliasFileWithMountFlags(_ ref: UnsafeMutableRawPointer?, _ chains: UInt8, _ isDirectory: UnsafeMutablePointer<UInt8>?, _ wasAlias: UnsafeMutablePointer<UInt8>?,
                                             _ flags: UInt) -> Int16 { fsResolveAliasFile(ref, chains, isDirectory, wasAlias) }

/// Fills in an HFSUniStr255.
private func store(_ text: String, in record: UnsafeMutableRawPointer?) {
    guard let record else { return }
    let units = Array(text.utf16.prefix(255))
    record.storeBytes(of: UInt16(units.count), as: UInt16.self)
    for (index, unit) in units.enumerated() { record.storeBytes(of: unit, toByteOffset: 2 + 2 * index, as: UInt16.self) }
}

/// What a record says of its item: its name, the volume's, its path, and in an FSAliasInfo the dates and what kind of item it is.
@c(FSCopyAliasInfo)
public func fsCopyAliasInfo(_ alias: UnsafeMutableRawPointer?, _ targetName: UnsafeMutableRawPointer?, _ volumeName: UnsafeMutableRawPointer?,
                            _ path: UnsafeMutablePointer<UnsafeRawPointer?>?, _ fields: UnsafeMutablePointer<UInt32>?, _ info: UnsafeMutableRawPointer?) -> Int32 {
    Int32(result { () throws(MacError) in
        let record = try record(alias)
        store(record.targetName, in: targetName)
        store(record.volumeName, in: volumeName)
        path?.pointee = ownedString(record.fullPath)
        // The dates, whether it is a folder, the file system, and the volume's flags.
        fields?.pointee = 0x6B
        guard let info else { return }
        info.initializeMemory(as: UInt8.self, repeating: 0, count: 42)
        // Two UTCDateTimes, whose seconds are after 16 more bits.
        info.storeBytes(of: record.volumeDate, toByteOffset: 2, as: UInt32.self)
        info.storeBytes(of: record.targetDate, toByteOffset: 10, as: UInt32.self)
        // The file system's ID and signature, those of an HFS Plus disk.
        info.storeBytes(of: 0x6375, toByteOffset: 32, as: UInt16.self)
        info.storeBytes(of: 0x4244, toByteOffset: 34, as: UInt16.self)
        info.storeBytes(of: record.mountPoint == "/" ? 1 : 0, toByteOffset: 36, as: UInt8.self)
        info.storeBytes(of: record.isDirectory ? 1 : 0, toByteOffset: 40, as: UInt8.self)
    })
}
#endif
