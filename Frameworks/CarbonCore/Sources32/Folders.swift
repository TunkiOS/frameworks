// The Folder Manager's calls in the 32-bit CarbonCore off Apple platforms:
// thin exports over CarbonCorePrivate's FolderManager.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import GraphiteCore
import GraphiteFiles

private var folders: FolderManager { FolderManager.shared }
private var referenced: ReferencedFiles { ReferencedFiles.shared }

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

private func pascal(_ string: UnsafePointer<UInt8>?) -> PascalString {
    guard let string else { return PascalString() }
    return PascalString(bytes: Array(UnsafeBufferPointer(start: string + 1, count: Int(string.pointee))))
}

private func copy(_ bytes: [UInt8], to memory: UnsafeMutableRawPointer) {
    bytes.withUnsafeBytes { if let base = $0.baseAddress { memory.copyMemory(from: base, byteCount: $0.count) } }
}

// MARK: Finding folders

@c(FindFolder)
public func findFolder(_ volume: Int16, _ type: UInt32, _ creates: UInt8, _ foundVolume: UnsafeMutablePointer<Int16>?, _ foundFolder: UnsafeMutablePointer<Int>?) -> Int16 {
    result { () throws(MacError) in
        let found = try folders.folderID(type, in: volume, creating: creates != 0)
        foundVolume?.pointee = found.volume
        foundFolder?.pointee = Int(found.folder)
    }
}

/// The flags and the data are for kinds of folders that there are none of.
@c(FindFolderExtended)
public func findFolderExtended(_ volume: Int16, _ type: UInt32, _ creates: UInt8, _ flags: UInt32, _ data: UnsafeMutableRawPointer?,
                               _ foundVolume: UnsafeMutablePointer<Int16>?, _ foundFolder: UnsafeMutablePointer<Int>?) -> Int16 {
    findFolder(volume, type, creates, foundVolume, foundFolder)
}

@c(FSFindFolder)
public func fsFindFolder(_ volume: Int16, _ type: UInt32, _ creates: UInt8, _ ref: UnsafeMutableRawPointer?) -> Int16 {
    result { () throws(MacError) in
        try referenced.reference(to: try folders.folder(type, in: volume, creating: creates != 0)).store(in: try needed(ref))
    }
}

@c(FSFindFolderExtended)
public func fsFindFolderExtended(_ volume: Int16, _ type: UInt32, _ creates: UInt8, _ flags: UInt32, _ data: UnsafeMutableRawPointer?, _ ref: UnsafeMutableRawPointer?) -> Int16 {
    fsFindFolder(volume, type, creates, ref)
}

/// Nothing is held of a folder that was found.
@c(ReleaseFolder)
public func releaseFolder(_ volume: Int16, _ type: UInt32) -> Int16 { 0 }

/// Folders are looked for each time.
@c(InvalidateFolderDescriptorCache)
public func invalidateFolderDescriptorCache(_ volume: Int16, _ folder: Int) -> Int16 { 0 }

@c(GetFolderName)
public func getFolderName(_ volume: Int16, _ type: UInt32, _ foundVolume: UnsafeMutablePointer<Int16>?, _ string: UnsafeMutablePointer<UInt8>?) -> Int16 {
    result { () throws(MacError) in
        let bytes = PascalString(try folders.name(of: type, in: volume))?.bytes.prefix(FileNames.specLength) ?? []
        foundVolume?.pointee = folders.files.volume.reference
        if let string { copy([UInt8(bytes.count)] + bytes, to: string) }
    }
}

@c(GetFolderNameUnicode)
public func getFolderNameUnicode(_ volume: Int16, _ type: UInt32, _ foundVolume: UnsafeMutablePointer<Int16>?, _ string: UnsafeMutableRawPointer?) -> Int32 {
    Int32(result { () throws(MacError) in
        let units = Array(try folders.name(of: type, in: volume).utf16.prefix(255))
        foundVolume?.pointee = folders.files.volume.reference
        guard let string else { return }
        string.storeBytes(of: UInt16(units.count), as: UInt16.self)
        for (index, unit) in units.enumerated() { string.storeBytes(of: unit, toByteOffset: 2 + 2 * index, as: UInt16.self) }
    })
}

// MARK: Which folder it is

@c(IdentifyFolder)
public func identifyFolder(_ volume: Int16, _ folder: Int, _ type: UnsafeMutablePointer<UInt32>?) -> Int16 {
    result { () throws(MacError) in try needed(type).pointee = try folders.type(ofFolder: Int32(truncatingIfNeeded: folder), in: volume) }
}

private func enclosed(_ volume: Int16, _ type: UInt32, _ answer: UnsafeMutablePointer<UInt8>?, _ path: () throws(MacError) -> String) -> Int16 {
    answer?.pointee = 0
    return result { () throws(MacError) in try needed(answer).pointee = try folders.isEnclosed(try path(), in: type, volume) ? 1 : 0 }
}

@c(DetermineIfPathIsEnclosedByFolder)
public func determineIfPathIsEnclosedByFolder(_ volume: Int16, _ type: UInt32, _ path: UnsafePointer<CChar>?, _ isReal: UInt8, _ answer: UnsafeMutablePointer<UInt8>?) -> Int16 {
    enclosed(volume, type, answer) { () throws(MacError) in String(cString: try needed(path)) }
}

@c(FSDetermineIfRefIsEnclosedByFolder)
public func fsDetermineIfRefIsEnclosedByFolder(_ volume: Int16, _ type: UInt32, _ ref: UnsafeRawPointer?, _ answer: UnsafeMutablePointer<UInt8>?) -> Int16 {
    enclosed(volume, type, answer) { () throws(MacError) in
        guard let found = FileReference(try needed(ref)) else { throw .parameter }
        return try referenced.path(of: found)
    }
}

@c(FSpDetermineIfSpecIsEnclosedByFolder)
public func fspDetermineIfSpecIsEnclosedByFolder(_ volume: Int16, _ type: UInt32, _ spec: UnsafeRawPointer?, _ answer: UnsafeMutablePointer<UInt8>?) -> Int16 {
    enclosed(volume, type, answer) { () throws(MacError) in
        guard let path = folders.files.path(of: FileSpec(record: try needed(spec))) else { throw .fileNotFound }
        return path
    }
}

// MARK: Descriptors

@c(AddFolderDescriptor)
public func addFolderDescriptor(_ type: UInt32, _ flags: UInt32, _ kind: UInt32, _ location: UInt32, _ badgeSignature: UInt32, _ badgeType: UInt32,
                                _ name: UnsafePointer<UInt8>?, _ replaces: UInt8) -> Int16 {
    result { () throws(MacError) in
        try folders.add(type, FolderDescriptor(flags: flags, kind: kind, location: location, badge: (badgeSignature, badgeType), name: pascal(name)), replacing: replaces != 0)
    }
}

/// As much of the FolderDesc as there is room for.
@c(GetFolderDescriptor)
public func getFolderDescriptor(_ type: UInt32, _ size: Int, _ record: UnsafeMutableRawPointer?) -> Int16 {
    result { () throws(MacError) in
        guard size >= 0 else { throw .parameter }
        copy(Array(try folders.descriptor(of: type).record(of: type).prefix(size)), to: try needed(record))
    }
}

@c(GetFolderTypes)
public func getFolderTypes(_ room: UInt32, _ total: UnsafeMutablePointer<UInt32>?, _ types: UnsafeMutablePointer<UInt32>?) -> Int16 {
    let all = folders.types
    total?.pointee = UInt32(all.count)
    if let types { for (index, type) in all.prefix(Int(clamping: room)).enumerated() { types[index] = type } }
    return 0
}

@c(RemoveFolderDescriptor)
public func removeFolderDescriptor(_ type: UInt32) -> Int16 {
    folders.remove(type)
    return 0
}

// MARK: Routings

@c(AddFolderRouting)
public func addFolderRouting(_ fileType: UInt32, _ from: UInt32, _ to: UInt32, _ flags: UInt32, _ replaces: UInt8) -> Int16 {
    result { () throws(MacError) in try folders.add(FolderRouting(fileType: fileType, from: from, to: to, flags: flags), replacing: replaces != 0) }
}

@c(RemoveFolderRouting)
public func removeFolderRouting(_ fileType: UInt32, _ from: UInt32) -> Int16 {
    result { () throws(MacError) in try folders.removeRouting(of: fileType, from: from) }
}

@c(FindFolderRouting)
public func findFolderRouting(_ fileType: UInt32, _ from: UInt32, _ to: UnsafeMutablePointer<UInt32>?, _ flags: UnsafeMutablePointer<UInt32>?) -> Int16 {
    result { () throws(MacError) in
        let found = try folders.routing(of: fileType, from: from)
        to?.pointee = found.to
        flags?.pointee = found.flags
    }
}

@c(GetFolderRoutings)
public func getFolderRoutings(_ room: UInt32, _ total: UnsafeMutablePointer<UInt32>?, _ size: Int, _ records: UnsafeMutableRawPointer?) -> Int16 {
    result { () throws(MacError) in
        let all = folders.routings
        total?.pointee = UInt32(all.count)
        guard let records else { return }
        guard size >= FolderRouting.recordSize else { throw .badRoutingSize }
        for (index, routing) in all.prefix(Int(clamping: room)).enumerated() { copy(routing.record, to: records + index * size) }
    }
}

// MARK: Listeners

@c(FolderManagerRegisterNotificationProc)
public func folderManagerRegisterNotificationProc(_ function: UnsafeRawPointer?, _ data: UnsafeMutableRawPointer?, _ options: UInt32) -> Int16 {
    result { () throws(MacError) in folders.add(FolderManager.Listener(function: UInt(bitPattern: try needed(function)), data: UInt(bitPattern: data))) }
}

@c(FolderManagerUnregisterNotificationProc)
public func folderManagerUnregisterNotificationProc(_ function: UnsafeRawPointer?, _ data: UnsafeMutableRawPointer?) -> Int16 {
    result { () throws(MacError) in try folders.remove(FolderManager.Listener(function: UInt(bitPattern: function), data: UInt(bitPattern: data))) }
}

/// Tells each function that was registered; the first error is the answer.
@c(FolderManagerRegisterCallNotificationProcs)
public func folderManagerRegisterCallNotificationProcs(_ message: UInt32, _ argument: UnsafeMutableRawPointer?, _ options: UInt32) -> Int32 {
    var first: Int32 = 0
    for listener in folders.listeners {
        guard let function = UnsafeRawPointer(bitPattern: listener.function) else { continue }
        let answer = unsafeBitCast(function, to: (@convention(c) (UInt32, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int32).self)(message, argument, UnsafeMutableRawPointer(bitPattern: listener.data))
        if first == 0 { first = answer }
    }
    return first
}
#endif
