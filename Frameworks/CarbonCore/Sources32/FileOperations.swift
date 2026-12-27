// Files.h's operations on whole items in the 32-bit CarbonCore off Apple
// platforms: copies, moves, the trash and replacement, at once or while the
// program goes on, over CarbonCorePrivate's ItemOperations.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import CoreFoundation
import Foundation
import GraphiteCore
import GraphiteFiles

private var operations: ItemOperations { ItemOperations.shared }

private func result(_ body: () throws(MacError) -> Void) -> Int32 {
    do {
        try body()
        return 0
    } catch {
        return error.code
    }
}

private func needed<T>(_ pointer: T?) throws(MacError) -> T {
    guard let pointer else { throw .parameter }
    return pointer
}

/// The path of what an FSRef names.
private func path(_ ref: UnsafeRawPointer?) throws(MacError) -> String {
    guard let ref, let found = FileReference(ref) else { throw .badReference }
    return try operations.files.path(of: found)
}

/// The whole path of a program's own.
private func path(_ path: UnsafePointer<CChar>?) throws(MacError) -> String { try operations.path(String(cString: try needed(path))) }

/// The characters of a name, or nothing where the program gives none.
private func name(_ string: UnsafeRawPointer?) throws(MacError) -> [UInt16]? {
    guard string != nil else { return nil }
    return try needed(characters(ofString: string))
}

private func store(_ path: String, in ref: UnsafeMutableRawPointer?) throws(MacError) {
    if let ref { try operations.files.reference(to: path).store(in: ref) }
}

// MARK: At once

/// Copies a file, or a folder with all in it, to a folder.
@c(FSCopyObjectSync)
public func fsCopyObjectSync(_ source: UnsafeRawPointer?, _ folder: UnsafeRawPointer?, _ newName: UnsafeRawPointer?, _ target: UnsafeMutableRawPointer?, _ options: UInt32) -> Int32 {
    result { () throws(MacError) in
        try store(try operations.perform(.copy, try path(source), into: try path(folder), named: try name(newName), options: TransferOptions(rawValue: options)), in: target)
    }
}

/// Moves a file or a folder to a folder, on another disk too.
@c(FSMoveObjectSync)
public func fsMoveObjectSync(_ source: UnsafeRawPointer?, _ folder: UnsafeRawPointer?, _ newName: UnsafeRawPointer?, _ target: UnsafeMutableRawPointer?, _ options: UInt32) -> Int32 {
    result { () throws(MacError) in
        try store(try operations.perform(.move, try path(source), into: try path(folder), named: try name(newName), options: TransferOptions(rawValue: options)), in: target)
    }
}

/// Moves a file or a folder to the user's trash.
@c(FSMoveObjectToTrashSync)
public func fsMoveObjectToTrashSync(_ source: UnsafeRawPointer?, _ target: UnsafeMutableRawPointer?, _ options: UInt32) -> Int32 {
    result { () throws(MacError) in try store(try operations.perform(.trash, try path(source), options: TransferOptions(rawValue: options)), in: target) }
}

/// Copies what is at a path to a folder. The new path is for the caller to free.
@c(FSPathCopyObjectSync)
public func fsPathCopyObjectSync(_ source: UnsafePointer<CChar>?, _ folder: UnsafePointer<CChar>?, _ newName: UnsafeRawPointer?,
                                 _ target: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?, _ options: UInt32) -> Int32 {
    result { () throws(MacError) in
        let made = try operations.perform(.copy, try path(source), into: try path(folder), named: try name(newName), options: TransferOptions(rawValue: options))
        target?.pointee = strdup(made)
    }
}

/// Moves what is at a path to a folder. The new path is for the caller to free.
@c(FSPathMoveObjectSync)
public func fsPathMoveObjectSync(_ source: UnsafePointer<CChar>?, _ folder: UnsafePointer<CChar>?, _ newName: UnsafeRawPointer?,
                                 _ target: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?, _ options: UInt32) -> Int32 {
    result { () throws(MacError) in
        let moved = try operations.perform(.move, try path(source), into: try path(folder), named: try name(newName), options: TransferOptions(rawValue: options))
        target?.pointee = strdup(moved)
    }
}

/// Moves what is at a path to the user's trash. The new path is for the caller to free.
@c(FSPathMoveObjectToTrashSync)
public func fsPathMoveObjectToTrashSync(_ source: UnsafePointer<CChar>?, _ target: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?, _ options: UInt32) -> Int32 {
    result { () throws(MacError) in target?.pointee = strdup(try operations.perform(.trash, try path(source), options: TransferOptions(rawValue: options))) }
}

// MARK: Replacing

/// Puts a file or a folder where another is. The folder for a temporary item isn't needed: a rename does it.
@c(FSReplaceObject)
public func fsReplaceObject(_ original: UnsafeRawPointer?, _ replacement: UnsafeRawPointer?, _ newName: UnsafeRawPointer?, _ backupName: UnsafeRawPointer?,
                            _ temporaryFolder: UnsafeRawPointer?, _ options: UInt32, _ target: UnsafeMutableRawPointer?) -> Int32 {
    result { () throws(MacError) in
        try store(try operations.replace(try path(original), with: try path(replacement), named: try name(newName), backup: try name(backupName),
                                         options: ReplacementOptions(rawValue: options)), in: target)
    }
}

/// Puts what is at a path where something else is.
@c(FSPathReplaceObject)
public func fsPathReplaceObject(_ original: UnsafePointer<CChar>?, _ replacement: UnsafePointer<CChar>?, _ newName: UnsafeRawPointer?, _ backupName: UnsafeRawPointer?,
                                _ temporaryFolder: UnsafePointer<CChar>?, _ options: UInt32) -> Int32 {
    result { () throws(MacError) in
        _ = try operations.replace(try path(original), with: try path(replacement), named: try name(newName), backup: try name(backupName), options: ReplacementOptions(rawValue: options))
    }
}

/// The folder to make what is to replace an item in.
@c(FSGetTemporaryDirectoryForReplaceObject)
public func fsGetTemporaryDirectoryForReplaceObject(_ original: UnsafeRawPointer?, _ folder: UnsafeMutableRawPointer?, _ options: UInt32) -> Int32 {
    result { () throws(MacError) in
        _ = try path(original)
        try store(try operations.temporaryFolder(), in: try needed(folder))
    }
}

/// The path of the folder to make what is to replace an item in.
@c(FSPathGetTemporaryDirectoryForReplaceObject)
public func fsPathGetTemporaryDirectoryForReplaceObject(_ original: UnsafePointer<CChar>?, _ folder: UnsafeMutablePointer<CChar>?, _ size: UInt32, _ options: UInt32) -> Int32 {
    result { () throws(MacError) in
        _ = try path(original)
        let folder = try needed(folder), bytes = Array(try operations.temporaryFolder().utf8CString)
        guard bytes.count <= Int(clamping: size) else { throw .parameter }
        folder.update(from: bytes, count: bytes.count)
    }
}

// MARK: While the program goes on

@_silgen_name("CarbonCoreCreateFileOperation")
private func createObject(_ allocator: UnsafeRawPointer?) -> UnsafeRawPointer?

private typealias RetainInfo = @convention(c) (UnsafeRawPointer?) -> UnsafeRawPointer?
private typealias ReleaseInfo = @convention(c) (UnsafeRawPointer?) -> Void
private typealias RefStatus = @convention(c) (UnsafeRawPointer?, UnsafeRawPointer?, UInt32, Int32, UnsafeRawPointer?, UnsafeRawPointer?) -> Void
private typealias PathStatus = @convention(c) (UnsafeRawPointer?, UnsafePointer<CChar>?, UInt32, Int32, UnsafeRawPointer?, UnsafeRawPointer?) -> Void

/// What an FSFileOperationRef stands for.
private final class Operation: @unchecked Sendable {

    let work = ItemOperation()
    let places = RunLoopWork()
    /// What the program's function is called with, set once before the work starts.
    var info: UnsafeRawPointer?
    var releaseInfo: UnsafeRawPointer?

    private static let lock = NSLock()
    nonisolated(unsafe) private static var all: [UInt: Operation] = [:]

    static func at(_ pointer: UnsafeRawPointer?) throws(MacError) -> Operation {
        let found = lock.withLock { all[UInt(bitPattern: pointer)] }
        guard let found else { throw .parameter }
        return found
    }

    static func add(_ pointer: UnsafeRawPointer) { lock.withLock { all[UInt(bitPattern: pointer)] = Operation() } }
    static func remove(_ pointer: UnsafeRawPointer?) -> Operation? { lock.withLock { all.removeValue(forKey: UInt(bitPattern: pointer)) } }

    /// Takes the program's FSFileOperationClientContext: a version, which is 0, a pointer, and what retains and releases it.
    func take(_ context: UnsafeRawPointer?) {
        guard let context else { return }
        info = context.load(fromByteOffset: 4, as: UnsafeRawPointer?.self)
        releaseInfo = context.load(fromByteOffset: 12, as: UnsafeRawPointer?.self)
        if let retain = context.load(fromByteOffset: 8, as: UnsafeRawPointer?.self) { info = unsafeBitCast(retain, to: RetainInfo.self)(info) }
    }
}

/// Called as the last reference to an operation's object goes.
@c(CarbonCoreFileOperationEnded)
public func fileOperationEnded(_ pointer: UnsafeRawPointer?) {
    guard let operation = Operation.remove(pointer) else { return }
    operation.places.remove()
    if let release = operation.releaseInfo { unsafeBitCast(release, to: ReleaseInfo.self)(operation.info) }
}

/// Tells a program's function of an operation. Without a function there is nobody to tell.
private func tell(_ function: UnsafeRawPointer?, _ object: UnsafeRawPointer, _ report: ItemOperationReport, info: UnsafeRawPointer?, asPath: Bool) {
    guard let function else { return }
    let status = ownedDictionary(report.numbers)
    defer { releaseObject(status) }
    if asPath {
        let function = unsafeBitCast(function, to: PathStatus.self)
        guard let item = report.item else { return function(object, nil, report.stage.rawValue, report.error, status, info) }
        item.withCString { function(object, $0, report.stage.rawValue, report.error, status, info) }
    } else {
        let reference = report.item.flatMap { try? operations.files.reference(to: $0) }
        withUnsafeTemporaryAllocation(byteCount: FileReference.size, alignment: 8) { ref in
            reference?.store(in: ref.baseAddress!)
            unsafeBitCast(function, to: RefStatus.self)(object, reference == nil ? nil : UnsafeRawPointer(ref.baseAddress!), report.stage.rawValue, report.error, status, info)
        }
    }
}

private func start(_ action: ItemAction, _ object: UnsafeRawPointer?, _ source: String, _ folder: String?, _ newName: [UInt16]?, _ options: UInt32,
                   _ function: UnsafeRawPointer?, _ interval: Double, _ context: UnsafeRawPointer?, asPath: Bool) throws(MacError) {
    let operation = try Operation.at(object), object = UInt(bitPattern: object), function = UInt(bitPattern: function)
    guard operation.places.hasPlaces, operation.work.claim() else { throw .parameter }
    operation.take(context)
    // The object stays until the program heard the last of it.
    let pointer = UnsafeRawPointer(bitPattern: object)!
    retainObject(pointer)
    let hasStarted = operation.work.start(action, source, into: folder, named: newName, options: TransferOptions(rawValue: options), interval: interval) { report in
        operation.places.post {
            let pointer = UnsafeRawPointer(bitPattern: object)!
            tell(UnsafeRawPointer(bitPattern: function), pointer, report, info: operation.info, asPath: asPath)
            guard report.stage == .complete else { return }
            operation.places.remove()
            releaseObject(pointer)
        }
    }
    guard hasStarted else {
        releaseObject(pointer)
        throw .memoryFull
    }
}

private func start(_ action: ItemAction, _ object: UnsafeRawPointer?, _ source: UnsafeRawPointer?, _ folder: UnsafeRawPointer?, _ newName: UnsafeRawPointer?, _ options: UInt32,
                   _ function: UnsafeRawPointer?, _ interval: Double, _ context: UnsafeRawPointer?) -> Int32 {
    result { () throws(MacError) in
        let folder = action == .trash ? nil : try path(folder)
        try start(action, object, try path(source), folder, try name(newName), options, function, interval, context, asPath: false)
    }
}

private func start(_ action: ItemAction, _ object: UnsafeRawPointer?, path source: UnsafePointer<CChar>?, _ folder: UnsafePointer<CChar>?, _ newName: UnsafeRawPointer?, _ options: UInt32,
                   _ function: UnsafeRawPointer?, _ interval: Double, _ context: UnsafeRawPointer?) -> Int32 {
    result { () throws(MacError) in
        let folder = action == .trash ? nil : try path(folder)
        try start(action, object, try path(source), folder, try name(newName), options, function, interval, context, asPath: true)
    }
}

/// A file operation, for one copy or move, that the caller owns.
@c(FSFileOperationCreate)
public func fsFileOperationCreate(_ allocator: UnsafeRawPointer?) -> UnsafeRawPointer? {
    guard let made = createObject(allocator) else { return nil }
    Operation.add(made)
    return made
}

private func place(_ loop: UnsafeRawPointer?, _ mode: UnsafeRawPointer?) throws(MacError) -> (CFRunLoop, CFRunLoopMode) {
    (unsafeBitCast(try needed(foundationObject(loop)), to: CFRunLoop.self), unsafeBitCast(try needed(foundationObject(mode)), to: CFRunLoopMode.self))
}

/// Sets where an operation's progress is told.
@c(FSFileOperationScheduleWithRunLoop)
public func fsFileOperationScheduleWithRunLoop(_ object: UnsafeRawPointer?, _ loop: UnsafeRawPointer?, _ mode: UnsafeRawPointer?) -> Int32 {
    result { () throws(MacError) in
        let place = try place(loop, mode)
        try Operation.at(object).places.add(place.0, place.1)
    }
}

/// Ends telling an operation's progress somewhere.
@c(FSFileOperationUnscheduleFromRunLoop)
public func fsFileOperationUnscheduleFromRunLoop(_ object: UnsafeRawPointer?, _ loop: UnsafeRawPointer?, _ mode: UnsafeRawPointer?) -> Int32 {
    result { () throws(MacError) in
        let place = try place(loop, mode)
        try Operation.at(object).places.remove(place.0, place.1)
    }
}

/// Stops an operation at the next piece it would copy.
@c(FSFileOperationCancel)
public func fsFileOperationCancel(_ object: UnsafeRawPointer?) -> Int32 { result { () throws(MacError) in try Operation.at(object).work.cancel() } }

private func status(_ object: UnsafeRawPointer?, _ stage: UnsafeMutablePointer<UInt32>?, _ error: UnsafeMutablePointer<Int32>?,
                    _ dictionary: UnsafeMutablePointer<UnsafeRawPointer?>?, _ info: UnsafeMutablePointer<UnsafeRawPointer?>?) throws(MacError) -> String? {
    let operation = try Operation.at(object), report = operation.work.report
    stage?.pointee = report.stage.rawValue
    error?.pointee = report.error
    dictionary?.pointee = report.stage == .undefined ? nil : ownedDictionary(report.numbers)
    info?.pointee = operation.info
    return report.item
}

/// How far an operation is, and with which item. The dictionary is for the caller to release.
@c(FSFileOperationCopyStatus)
public func fsFileOperationCopyStatus(_ object: UnsafeRawPointer?, _ item: UnsafeMutableRawPointer?, _ stage: UnsafeMutablePointer<UInt32>?, _ error: UnsafeMutablePointer<Int32>?,
                                      _ dictionary: UnsafeMutablePointer<UnsafeRawPointer?>?, _ info: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    result { () throws(MacError) in if let path = try status(object, stage, error, dictionary, info), let item { try? operations.files.reference(to: path).store(in: item) } }
}

/// How far an operation is, and with which item, whose path is for the caller to free.
@c(FSPathFileOperationCopyStatus)
public func fsPathFileOperationCopyStatus(_ object: UnsafeRawPointer?, _ item: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?, _ stage: UnsafeMutablePointer<UInt32>?,
                                          _ error: UnsafeMutablePointer<Int32>?, _ dictionary: UnsafeMutablePointer<UnsafeRawPointer?>?,
                                          _ info: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    result { () throws(MacError) in
        let path = try status(object, stage, error, dictionary, info)
        item?.pointee = path.flatMap { strdup($0) }
    }
}

/// Starts to copy a file or a folder to a folder.
@c(FSCopyObjectAsync)
public func fsCopyObjectAsync(_ object: UnsafeRawPointer?, _ source: UnsafeRawPointer?, _ folder: UnsafeRawPointer?, _ newName: UnsafeRawPointer?, _ options: UInt32,
                              _ function: UnsafeRawPointer?, _ interval: Double, _ context: UnsafeRawPointer?) -> Int32 {
    start(.copy, object, source, folder, newName, options, function, interval, context)
}

/// Starts to move a file or a folder to a folder.
@c(FSMoveObjectAsync)
public func fsMoveObjectAsync(_ object: UnsafeRawPointer?, _ source: UnsafeRawPointer?, _ folder: UnsafeRawPointer?, _ newName: UnsafeRawPointer?, _ options: UInt32,
                              _ function: UnsafeRawPointer?, _ interval: Double, _ context: UnsafeRawPointer?) -> Int32 {
    start(.move, object, source, folder, newName, options, function, interval, context)
}

/// Starts to move a file or a folder to the user's trash.
@c(FSMoveObjectToTrashAsync)
public func fsMoveObjectToTrashAsync(_ object: UnsafeRawPointer?, _ source: UnsafeRawPointer?, _ options: UInt32, _ function: UnsafeRawPointer?, _ interval: Double,
                                     _ context: UnsafeRawPointer?) -> Int32 {
    start(.trash, object, source, nil, nil, options, function, interval, context)
}

/// Starts to copy what is at a path to a folder.
@c(FSPathCopyObjectAsync)
public func fsPathCopyObjectAsync(_ object: UnsafeRawPointer?, _ source: UnsafePointer<CChar>?, _ folder: UnsafePointer<CChar>?, _ newName: UnsafeRawPointer?, _ options: UInt32,
                                  _ function: UnsafeRawPointer?, _ interval: Double, _ context: UnsafeRawPointer?) -> Int32 {
    start(.copy, object, path: source, folder, newName, options, function, interval, context)
}

/// Starts to move what is at a path to a folder.
@c(FSPathMoveObjectAsync)
public func fsPathMoveObjectAsync(_ object: UnsafeRawPointer?, _ source: UnsafePointer<CChar>?, _ folder: UnsafePointer<CChar>?, _ newName: UnsafeRawPointer?, _ options: UInt32,
                                  _ function: UnsafeRawPointer?, _ interval: Double, _ context: UnsafeRawPointer?) -> Int32 {
    start(.move, object, path: source, folder, newName, options, function, interval, context)
}

/// Starts to move what is at a path to the user's trash.
@c(FSPathMoveObjectToTrashAsync)
public func fsPathMoveObjectToTrashAsync(_ object: UnsafeRawPointer?, _ source: UnsafePointer<CChar>?, _ options: UInt32, _ function: UnsafeRawPointer?, _ interval: Double,
                                         _ context: UnsafeRawPointer?) -> Int32 {
    start(.trash, object, path: source, nil, nil, options, function, interval, context)
}
#endif
