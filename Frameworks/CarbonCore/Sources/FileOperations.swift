// The File Manager's copies, moves and replacements of whole files and folders: at once, or while the program goes on
// and hears of the progress.
import CarbonCorePrivate
import CoreFoundation
import Darwin
import Foundation

enum FileOperations {

    enum Action: Sendable { case copy, move, trash }

    struct Options: OptionSet {
        var rawValue: UInt32
        static let overwrite = Options(rawValue: 1), skipPermissionErrors = Options(rawValue: 2), sameVolumeOnly = Options(rawValue: 4)
    }

    private static func exists(_ path: String) -> Bool {
        var status = stat()
        return lstat(path, &status) == 0
    }

    /// Deletes a file, or a folder with all in it.
    static func removeAll(_ path: String) -> Int16 {
        guard exists(path) else { return 0 }
        return removefile(path, nil, removefile_flags_t(REMOVEFILE_RECURSIVE)) == 0 ? 0 : FileCode.current
    }

    /// Copies a file, or a folder with all in it, with everything that belongs to it.
    ///
    /// The copy is made under a name of its own first, so that nothing is there under the real name until it is whole, and so that a folder
    /// can be copied into itself.
    private static func copy(_ source: String, to target: String, _ options: Options) -> Int16 {
        let (folder, _) = split(target)
        var place = join(folder, ".copy-" + UUID().uuidString)
        if (folder + "/").hasPrefix(source + "/") {
            // Outside of what is copied, next to it.
            place = join(split(source).folder, ".copy-" + UUID().uuidString)
        }
        let flags = copyfile_flags_t(COPYFILE_ALL | COPYFILE_RECURSIVE | COPYFILE_NOFOLLOW_SRC | COPYFILE_EXCL)
        guard copyfile(source, place, nil, flags) == 0 else {
            let status = FileCode.current
            _ = removeAll(place)
            return status
        }
        let status = put(place, at: target, options)
        if status != 0 { _ = removeAll(place) }
        return status
    }

    /// Gives a file its path, where nothing may be unless it is to be overwritten.
    private static func put(_ path: String, at target: String, _ options: Options) -> Int16 {
        if exists(target) {
            guard options.contains(.overwrite) else { return FileCode.duplicate }
            let status = removeAll(target)
            guard status == 0 else { return status }
        }
        return rename(path, target) == 0 ? 0 : FileCode.current
    }

    static func split(_ path: String) -> (folder: String, name: String) {
        let parts = path.split(separator: "/")
        return ("/" + parts.dropLast().joined(separator: "/"), String(parts.last ?? ""))
    }

    /// Where a file goes in the trash: under its name, or its name with a number where that is taken.
    private static func trashPath(for path: String) -> String? {
        guard let volume = Volumes.containing(path), let trash = FolderFinder.path(0x7472_7368, volume.number == Volumes.startup ? FolderFinder.userDomain : volume.number, creates: true) else { return nil }
        let name = split(path).name, target = join(trash, name)
        guard exists(target) else { return target }
        let parts = name.split(separator: ".", omittingEmptySubsequences: false)
        let (stem, suffix) = parts.count > 1 && !parts[0].isEmpty ? (parts.dropLast().joined(separator: "."), "." + parts[parts.count - 1]) : (name, "")
        return (2...).lazy.map { join(trash, "\(stem) \($0)\(suffix)") }.first { !exists($0) }
    }

    /// Copies or moves a file or a folder to a folder, or moves it to the trash, and gives where it is then.
    static func perform(_ action: Action, _ source: String, to folder: String?, name: String?, _ optionBits: UInt32) -> (status: Int16, path: String?) {
        let options = Options(rawValue: optionBits)
        guard exists(source) else { return (FileCode.current, nil) }
        let target: String
        if action == .trash {
            guard let path = trashPath(for: source) else { return (FileCode.notFound, nil) }
            target = path
        } else {
            guard let folder else { return (FileCode.parameter, nil) }
            guard exists(folder) else { return (FileCode.notFound, nil) }
            guard isDirectory(folder) else { return (FileCode.notAFolder, nil) }
            target = join(folder, name ?? split(source).name)
        }
        if action == .copy {
            // A copy that can't be made isn't started.
            if exists(target), !options.contains(.overwrite) { return (FileCode.duplicate, nil) }
            guard target != source else { return (FileCode.duplicate, nil) }
            let status = copy(source, to: target, options)
            return (status, status == 0 ? target : nil)
        }
        if target == source { return (0, target) }
        guard !(target + "/").hasPrefix(source + "/") else { return (FileCode.badMove, nil) }
        var status: Int16
        if Volumes.containing(source)?.number == Volumes.containing(split(target).folder)?.number {
            status = put(source, at: target, options)
        } else if options.contains(.sameVolumeOnly) {
            status = FileCode.otherVolume
        } else {
            status = exists(target) && !options.contains(.overwrite) ? FileCode.duplicate : copy(source, to: target, options)
            if status == 0 { status = removeAll(source) }
        }
        return (status, status == 0 ? target : nil)
    }

    static func perform(_ action: Action, _ source: UnsafeRawPointer?, _ folder: UnsafeRawPointer?, _ name: String?, _ target: UnsafeMutableRawPointer?, _ options: UInt32) -> Int16 {
        withPath(source) { source in
            func finish(_ folder: String?) -> Int16 {
                let result = perform(action, source, to: folder, name: name, options)
                if let path = result.path { store(path, in: target) }
                return result.status
            }
            return action == .trash ? finish(nil) : withPath(folder) { finish($0) }
        }
    }
}

/// A path as programs give one, made whole.
private func fullPath(_ path: UnsafePointer<CChar>?) -> String? { path.flatMap { realPath(String(cString: $0)) } }

/// The name in a string, or nothing for no string; a string that is no name is an error.
private func name(_ string: CFString?, _ body: (String?) -> Int32) -> Int32 {
    guard let string else { return body(nil) }
    guard let name = fileName(string) else { return Int32(FileCode.badName) }
    return body(name)
}

// MARK: - At once

/// Copies a file, or a folder with all in it, to a folder.
@_cdecl("FSCopyObjectSync")
public func FSCopyObjectSync(_ source: UnsafeRawPointer?, _ destDir: UnsafeRawPointer?, _ destName: CFString?, _ target: UnsafeMutableRawPointer?, _ options: UInt32) -> Int32 {
    name(destName) { Int32(FileOperations.perform(.copy, source, destDir, $0, target, options)) }
}

/// Moves a file or a folder to a folder, of another volume too.
@_cdecl("FSMoveObjectSync")
public func FSMoveObjectSync(_ source: UnsafeRawPointer?, _ destDir: UnsafeRawPointer?, _ destName: CFString?, _ target: UnsafeMutableRawPointer?, _ options: UInt32) -> Int32 {
    name(destName) { Int32(FileOperations.perform(.move, source, destDir, $0, target, options)) }
}

/// Moves a file or a folder to the trash of its volume.
@_cdecl("FSMoveObjectToTrashSync")
public func FSMoveObjectToTrashSync(_ source: UnsafeRawPointer?, _ target: UnsafeMutableRawPointer?, _ options: UInt32) -> Int32 {
    Int32(FileOperations.perform(.trash, source, nil, nil, target, options))
}

private func perform(_ action: FileOperations.Action, _ source: UnsafePointer<CChar>?, _ folder: UnsafePointer<CChar>?, _ destName: CFString?,
                     _ target: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?, _ options: UInt32) -> Int32 {
    guard source != nil, folder != nil || action == .trash else { return Int32(FileCode.parameter) }
    guard let source = fullPath(source) else { return Int32(FileCode.notFound) }
    return name(destName) { name in
        let result = FileOperations.perform(action, source, to: folder.map { realPath(String(cString: $0)) ?? String(cString: $0) }, name: name, options)
        if let path = result.path { target?.pointee = strdup(path) }
        return Int32(result.status)
    }
}

/// Copies what is at a path to a folder. The new path is for the caller to free.
@_cdecl("FSPathCopyObjectSync")
public func FSPathCopyObjectSync(_ sourcePath: UnsafePointer<CChar>?, _ destDirPath: UnsafePointer<CChar>?, _ destName: CFString?, _ targetPath: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?,
                                 _ options: UInt32) -> Int32 { perform(.copy, sourcePath, destDirPath, destName, targetPath, options) }

/// Moves what is at a path to a folder. The new path is for the caller to free.
@_cdecl("FSPathMoveObjectSync")
public func FSPathMoveObjectSync(_ sourcePath: UnsafePointer<CChar>?, _ destDirPath: UnsafePointer<CChar>?, _ destName: CFString?, _ targetPath: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?,
                                 _ options: UInt32) -> Int32 { perform(.move, sourcePath, destDirPath, destName, targetPath, options) }

/// Moves what is at a path to the trash of its volume. The new path is for the caller to free.
@_cdecl("FSPathMoveObjectToTrashSync")
public func FSPathMoveObjectToTrashSync(_ sourcePath: UnsafePointer<CChar>?, _ targetPath: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?, _ options: UInt32) -> Int32 {
    perform(.trash, sourcePath, nil, nil, targetPath, options)
}

// MARK: - While the program goes on

/// What an FSFileOperationRef points to: one copy or move, and where its progress is told.
private final class Operation: NSObject, @unchecked Sendable {

    static let type = makeCoreFoundationType("FSFileOperation")

    /// The start of an FSFileOperationClientContext.
    typealias Retain = @convention(c) (UnsafeRawPointer?) -> UnsafeRawPointer?
    typealias Release = @convention(c) (UnsafeRawPointer?) -> Void
    typealias Callback = @convention(c) (UnsafeRawPointer?, UnsafeRawPointer?, UInt32, Int32, UnsafeRawPointer?, UnsafeMutableRawPointer?) -> Void

    struct State {
        var stage: UInt32 = 0
        var error: Int32 = 0
        var item: String?
        var progress: [String: Any]?
        var info: UnsafeRawPointer?
        var releaseInfo: Release?
        var places: [(loop: CFRunLoop, mode: CFString)] = []
        var isCancelled = false
        var hasStarted = false
    }

    let state = Locked(State())

    @objc(_cfTypeID) func coreFoundationType() -> CFTypeID { Self.type }

    deinit { state.with { $0.releaseInfo?($0.info) } }

    static func at(_ pointer: UnsafeRawPointer?) -> Operation? { pointer.flatMap { Unmanaged<AnyObject>.fromOpaque($0).takeUnretainedValue() as? Operation } }

    /// Sets how far the operation is, and tells it where the operation is scheduled.
    private func report(_ stage: UInt32, _ error: Int32, _ item: String?, _ progress: [String: Any], _ callback: UnsafeRawPointer?, asPath: Bool) {
        let (places, info) = state.with { state in
            state.stage = stage
            state.error = error
            state.item = item
            state.progress = progress
            return (state.places, state.info)
        }
        guard let callback, let place = places.first else { return }
        let code = UInt(bitPattern: callback), context = UInt(bitPattern: info), dictionary = progress as NSDictionary
        CFRunLoopPerformBlock(place.loop, place.mode) { [self] in
            let callback = unsafeBitCast(UnsafeRawPointer(bitPattern: code)!, to: Callback.self), info = UnsafeMutableRawPointer(bitPattern: context)
            let this = UnsafeRawPointer(Unmanaged.passUnretained(self).toOpaque()), status = UnsafeRawPointer(Unmanaged.passUnretained(dictionary).toOpaque())
            withExtendedLifetime(dictionary) {
                if asPath {
                    if let item { item.withCString { callback(this, $0, stage, error, status, info) } } else { callback(this, nil, stage, error, status, info) }
                } else {
                    withUnsafeTemporaryAllocation(byteCount: FileReference.size, alignment: 8) { ref in
                        let isThere = item.map { store($0, in: ref.baseAddress) == 0 } ?? false
                        callback(this, isThere ? UnsafeRawPointer(ref.baseAddress) : nil, stage, error, status, info)
                    }
                }
            }
        }
        CFRunLoopWakeUp(place.loop)
    }

    /// How many files there are, and how many bytes in them.
    private static func measure(_ path: String) -> (objects: Int, bytes: Int64) {
        var total = (objects: 1, bytes: Int64(0))
        func add(_ path: String) { let sizes = forkSizes(path); total.bytes += Int64(clamping: sizes.data.logical) + Int64(clamping: sizes.resource.logical) }
        guard isDirectory(path) else { add(path); return total }
        FileManager.default.enumerator(atPath: path)?.forEach { item in
            guard let item = item as? String else { return }
            total.objects += 1
            if !isDirectory(join(path, item)) { add(join(path, item)) }
        }
        return total
    }

    /// Starts the operation; it is told of where it is scheduled, or not at all.
    func start(_ action: FileOperations.Action, _ source: String, _ folder: String?, _ name: String?, _ options: UInt32, _ callback: UnsafeRawPointer?, _ interval: Double,
               _ context: UnsafeRawPointer?, asPath: Bool) -> Int32 {
        let isReady = state.with { state in
            guard !state.hasStarted, !state.places.isEmpty else { return false }
            state.hasStarted = true
            if let context {
                let info = context.loadUnaligned(fromByteOffset: 8, as: UnsafeRawPointer?.self), retain = context.loadUnaligned(fromByteOffset: 16, as: UnsafeRawPointer?.self)
                state.info = retain.map { unsafeBitCast($0, to: Retain.self)(info) } ?? info
                state.releaseInfo = context.loadUnaligned(fromByteOffset: 24, as: UnsafeRawPointer?.self).map { unsafeBitCast($0, to: Release.self) }
            }
            return true
        }
        guard isReady else { return Int32(FileCode.parameter) }
        let code = UInt(bitPattern: callback)
        DispatchQueue.global().async { [self] in
            let callback = UnsafeRawPointer(bitPattern: code), total = Self.measure(source)
            func progress(done: Bool, all: Bool) -> [String: Any] {
                var result: [String: Any] = ["kFSOperationTotalBytesKey": total.bytes, "kFSOperationTotalObjectsKey": total.objects, "kFSOperationUserVisibleObjectsDoneKey": done ? 1 : 0]
                guard all else { return result }
                result["kFSOperationBytesDoneKey"] = done ? total.bytes : 0
                result["kFSOperationBytesRemainingKey"] = done ? 0 : total.bytes
                result["kFSOperationObjectsDoneKey"] = done ? total.objects : 0
                result["kFSOperationObjectsRemainingKey"] = done ? 0 : total.objects
                result["kFSOperationThroughput"] = 0
                return result
            }
            report(1, 0, source, progress(done: false, all: false), callback, asPath: asPath)
            guard !state.with({ $0.isCancelled }) else { return report(3, -128, source, progress(done: false, all: true), callback, asPath: asPath) }
            report(2, 0, source, progress(done: false, all: true), callback, asPath: asPath)
            let result = FileOperations.perform(action, source, to: folder, name: name, options)
            var final = progress(done: result.status == 0, all: true)
            if result.status != 0 { final["kFSOperationThroughput"] = nil }
            report(3, Int32(result.status), result.path ?? folder ?? source, final, callback, asPath: asPath)
        }
        return 0
    }
}

/// The type of file operations.
@_cdecl("FSFileOperationGetTypeID")
public func FSFileOperationGetTypeID() -> CFTypeID { Operation.type }

/// A file operation, for one copy or move.
@_cdecl("FSFileOperationCreate")
public func FSFileOperationCreate(_ alloc: CFAllocator?) -> UnsafeMutableRawPointer? { Unmanaged.passRetained(Operation()).toOpaque() }

/// Sets where an operation's progress is told.
@_cdecl("FSFileOperationScheduleWithRunLoop")
public func FSFileOperationScheduleWithRunLoop(_ fileOp: UnsafeRawPointer?, _ runLoop: CFRunLoop?, _ runLoopMode: CFString?) -> Int32 {
    guard let operation = Operation.at(fileOp), let runLoop, let runLoopMode else { return Int32(FileCode.parameter) }
    operation.state.with { $0.places.append((runLoop, runLoopMode)) }
    return 0
}

/// Ends telling an operation's progress somewhere.
@_cdecl("FSFileOperationUnscheduleFromRunLoop")
public func FSFileOperationUnscheduleFromRunLoop(_ fileOp: UnsafeRawPointer?, _ runLoop: CFRunLoop?, _ runLoopMode: CFString?) -> Int32 {
    guard let operation = Operation.at(fileOp), let runLoop, let runLoopMode else { return Int32(FileCode.parameter) }
    operation.state.with { $0.places.removeAll { $0.loop === runLoop && CFEqual($0.mode, runLoopMode) } }
    return 0
}

/// Stops an operation that has not begun to copy or move.
@_cdecl("FSFileOperationCancel")
public func FSFileOperationCancel(_ fileOp: UnsafeRawPointer?) -> Int32 {
    guard let operation = Operation.at(fileOp) else { return Int32(FileCode.parameter) }
    operation.state.with { $0.isCancelled = true }
    return 0
}

private func copyStatus(_ fileOp: UnsafeRawPointer?, _ stage: UnsafeMutablePointer<UInt32>?, _ error: UnsafeMutablePointer<Int32>?, _ statusDictionary: UnsafeMutablePointer<Unmanaged<CFDictionary>?>?,
                        _ info: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ item: (String?) -> Void) -> Int32 {
    guard let state = Operation.at(fileOp)?.state.with({ $0 }) else { return Int32(FileCode.parameter) }
    stage?.pointee = state.stage
    error?.pointee = state.error
    statusDictionary?.pointee = state.progress.map { Unmanaged.passRetained($0 as CFDictionary) }
    info?.pointee = UnsafeMutableRawPointer(mutating: state.info)
    item(state.item)
    return 0
}

/// How far an operation is, and with which item.
@_cdecl("FSFileOperationCopyStatus")
public func FSFileOperationCopyStatus(_ fileOp: UnsafeRawPointer?, _ currentItem: UnsafeMutableRawPointer?, _ stage: UnsafeMutablePointer<UInt32>?, _ error: UnsafeMutablePointer<Int32>?,
                                      _ statusDictionary: UnsafeMutablePointer<Unmanaged<CFDictionary>?>?, _ info: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    copyStatus(fileOp, stage, error, statusDictionary, info) { if let item = $0 { store(item, in: currentItem) } }
}

/// How far an operation is, and with which item, whose path is for the caller to free.
@_cdecl("FSPathFileOperationCopyStatus")
public func FSPathFileOperationCopyStatus(_ fileOp: UnsafeRawPointer?, _ currentItem: UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?, _ stage: UnsafeMutablePointer<UInt32>?,
                                          _ error: UnsafeMutablePointer<Int32>?, _ statusDictionary: UnsafeMutablePointer<Unmanaged<CFDictionary>?>?,
                                          _ info: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    copyStatus(fileOp, stage, error, statusDictionary, info) { currentItem?.pointee = $0.flatMap { strdup($0) } }
}

private func start(_ action: FileOperations.Action, _ fileOp: UnsafeRawPointer?, _ source: UnsafeRawPointer?, _ destDir: UnsafeRawPointer?, _ destName: CFString?, _ flags: UInt32,
                   _ callback: UnsafeRawPointer?, _ interval: Double, _ context: UnsafeRawPointer?) -> Int32 {
    guard let operation = Operation.at(fileOp) else { return Int32(FileCode.parameter) }
    return name(destName) { name in
        Int32(withPath(source) { source in
            func begin(_ folder: String?) -> Int16 { Int16(clamping: operation.start(action, source, folder, name, flags, callback, interval, context, asPath: false)) }
            return action == .trash ? begin(nil) : withPath(destDir) { begin($0) }
        })
    }
}

private func start(_ action: FileOperations.Action, _ fileOp: UnsafeRawPointer?, path source: UnsafePointer<CChar>?, _ folder: UnsafePointer<CChar>?, _ destName: CFString?, _ flags: UInt32,
                   _ callback: UnsafeRawPointer?, _ interval: Double, _ context: UnsafeRawPointer?) -> Int32 {
    guard let operation = Operation.at(fileOp), source != nil, folder != nil || action == .trash else { return Int32(FileCode.parameter) }
    guard let source = fullPath(source) else { return Int32(FileCode.notFound) }
    let place = folder.map { realPath(String(cString: $0)) ?? String(cString: $0) }
    return name(destName) { operation.start(action, source, place, $0, flags, callback, interval, context, asPath: true) }
}

/// Starts to copy a file or a folder to a folder.
@_cdecl("FSCopyObjectAsync")
public func FSCopyObjectAsync(_ fileOp: UnsafeRawPointer?, _ source: UnsafeRawPointer?, _ destDir: UnsafeRawPointer?, _ destName: CFString?, _ flags: UInt32, _ callback: UnsafeRawPointer?,
                              _ statusChangeInterval: Double, _ clientContext: UnsafeRawPointer?) -> Int32 {
    start(.copy, fileOp, source, destDir, destName, flags, callback, statusChangeInterval, clientContext)
}

/// Starts to move a file or a folder to a folder.
@_cdecl("FSMoveObjectAsync")
public func FSMoveObjectAsync(_ fileOp: UnsafeRawPointer?, _ source: UnsafeRawPointer?, _ destDir: UnsafeRawPointer?, _ destName: CFString?, _ flags: UInt32, _ callback: UnsafeRawPointer?,
                              _ statusChangeInterval: Double, _ clientContext: UnsafeRawPointer?) -> Int32 {
    start(.move, fileOp, source, destDir, destName, flags, callback, statusChangeInterval, clientContext)
}

/// Starts to move a file or a folder to the trash.
@_cdecl("FSMoveObjectToTrashAsync")
public func FSMoveObjectToTrashAsync(_ fileOp: UnsafeRawPointer?, _ source: UnsafeRawPointer?, _ flags: UInt32, _ callback: UnsafeRawPointer?, _ statusChangeInterval: Double,
                                     _ clientContext: UnsafeRawPointer?) -> Int32 {
    start(.trash, fileOp, source, nil, nil, flags, callback, statusChangeInterval, clientContext)
}

/// Starts to copy what is at a path to a folder.
@_cdecl("FSPathCopyObjectAsync")
public func FSPathCopyObjectAsync(_ fileOp: UnsafeRawPointer?, _ sourcePath: UnsafePointer<CChar>?, _ destDirPath: UnsafePointer<CChar>?, _ destName: CFString?, _ flags: UInt32,
                                  _ callback: UnsafeRawPointer?, _ statusChangeInterval: Double, _ clientContext: UnsafeRawPointer?) -> Int32 {
    start(.copy, fileOp, path: sourcePath, destDirPath, destName, flags, callback, statusChangeInterval, clientContext)
}

/// Starts to move what is at a path to a folder.
@_cdecl("FSPathMoveObjectAsync")
public func FSPathMoveObjectAsync(_ fileOp: UnsafeRawPointer?, _ sourcePath: UnsafePointer<CChar>?, _ destDirPath: UnsafePointer<CChar>?, _ destName: CFString?, _ flags: UInt32,
                                  _ callback: UnsafeRawPointer?, _ statusChangeInterval: Double, _ clientContext: UnsafeRawPointer?) -> Int32 {
    start(.move, fileOp, path: sourcePath, destDirPath, destName, flags, callback, statusChangeInterval, clientContext)
}

/// Starts to move what is at a path to the trash.
@_cdecl("FSPathMoveObjectToTrashAsync")
public func FSPathMoveObjectToTrashAsync(_ fileOp: UnsafeRawPointer?, _ sourcePath: UnsafePointer<CChar>?, _ flags: UInt32, _ callback: UnsafeRawPointer?, _ statusChangeInterval: Double,
                                         _ clientContext: UnsafeRawPointer?) -> Int32 {
    start(.trash, fileOp, path: sourcePath, nil, nil, flags, callback, statusChangeInterval, clientContext)
}

// MARK: - Replacing

private enum Replacement {
    static let metadata: UInt32 = 1, backup: UInt32 = 2, replacePermissions: UInt32 = 4, preservePermissions: UInt32 = 8

    /// Puts a file where another is, with a new name if there is one, and gives its path.
    ///
    /// QUIRK: the new file gets the old one's extended attributes and permissions beside its own, unless the options say that the new one's
    /// are to stay. Observed on macOS 27.0; pinned by TestReplacing.
    static func perform(_ original: String, _ replacement: String, name: String?, backupName: String?, _ options: UInt32) -> (status: Int16, path: String?) {
        guard !isDirectory(original) || isDirectory(replacement) else { return (FileCode.notAFile, nil) }
        let (folder, oldName) = FileOperations.split(original), target = join(folder, name ?? oldName)
        guard Volumes.containing(original)?.number == Volumes.containing(replacement)?.number else { return (FileCode.otherVolume, nil) }
        if target != original, access(target, F_OK) == 0 { return (FileCode.duplicate, nil) }
        var status = stat()
        guard lstat(original, &status) == 0 else { return (FileCode.current, nil) }
        if options & metadata == 0 { copyAttributes(from: original, to: replacement) }
        if options & replacePermissions == 0, lchmod(replacement, status.st_mode & 0o7777) != 0 { return (FileCode.current, nil) }
        if options & backup != 0 {
            if let backupName {
                let place = join(folder, backupName)
                _ = FileOperations.removeAll(place)
                guard rename(original, place) == 0 else { return (FileCode.current, nil) }
            } else if name == nil { return (FileCode.parameter, nil) }
        } else if isDirectory(original) {
            let removed = FileOperations.removeAll(original)
            guard removed == 0 else { return (removed, nil) }
        }
        guard rename(replacement, target) == 0 else { return (FileCode.current, nil) }
        if target != original, access(original, F_OK) == 0 { unlink(original) }
        return (0, target)
    }

    /// Gives a file the extended attributes that another has and it doesn't.
    private static func copyAttributes(from source: String, to target: String) {
        let size = listxattr(source, nil, 0, XATTR_NOFOLLOW)
        guard size > 0 else { return }
        var names = [CChar](repeating: 0, count: size)
        guard listxattr(source, &names, size, XATTR_NOFOLLOW) == size else { return }
        for name in names.split(separator: 0).map({ $0 + [0] }).map(Array.init) where name.withUnsafeBufferPointer({ String(cString: $0.baseAddress!) }) != XATTR_RESOURCEFORK_NAME {
            let count = getxattr(source, name, nil, 0, 0, XATTR_NOFOLLOW)
            guard count >= 0 else { continue }
            var value = [UInt8](repeating: 0, count: max(count, 1))
            guard getxattr(source, name, &value, count, 0, XATTR_NOFOLLOW) == count else { continue }
            setxattr(target, name, value, count, 0, XATTR_NOFOLLOW | XATTR_CREATE)
        }
    }
}

/// Puts a file or a folder where another is.
@_cdecl("FSReplaceObject")
public func FSReplaceObject(_ originalObject: UnsafeRawPointer?, _ replacementObject: UnsafeRawPointer?, _ newName: CFString?, _ temporaryName: CFString?, _ temporaryDirectory: UnsafeRawPointer?,
                            _ flags: UInt32, _ resultObject: UnsafeMutableRawPointer?) -> Int32 {
    name(newName) { new in
        name(temporaryName) { backup in
            Int32(withPath(originalObject) { original in
                withPath(replacementObject) { replacement in
                    let result = Replacement.perform(original, replacement, name: new, backupName: backup, flags)
                    if let path = result.path { store(path, in: resultObject) }
                    return result.status
                }
            })
        }
    }
}

/// Puts what is at a path where something else is.
@_cdecl("FSPathReplaceObject")
public func FSPathReplaceObject(_ originalObjectPath: UnsafePointer<CChar>?, _ replacementObjectPath: UnsafePointer<CChar>?, _ newName: CFString?, _ temporaryName: CFString?,
                                _ temporaryDirectoryPath: UnsafePointer<CChar>?, _ flags: UInt32) -> Int32 {
    guard originalObjectPath != nil, replacementObjectPath != nil else { return Int32(FileCode.parameter) }
    guard let original = fullPath(originalObjectPath), let replacement = fullPath(replacementObjectPath) else { return Int32(FileCode.notFound) }
    return name(newName) { new in name(temporaryName) { Int32(Replacement.perform(original, replacement, name: new, backupName: $0, flags).status) } }
}

/// A folder on the same volume as a file, to make what replaces the file in.
private func temporaryFolder(for path: String) -> String? {
    guard let volume = Volumes.containing(path) else { return nil }
    return FolderFinder.path(0x7465_6D70, volume.number, creates: true)
}

/// The folder to make what is to replace a file in.
@_cdecl("FSGetTemporaryDirectoryForReplaceObject")
public func FSGetTemporaryDirectoryForReplaceObject(_ originalObject: UnsafeRawPointer?, _ temporaryDirectory: UnsafeMutableRawPointer?, _ flags: UInt32) -> Int32 {
    Int32(withPath(originalObject) { path in temporaryFolder(for: path).map { store($0, in: temporaryDirectory) } ?? FileCode.notFound })
}

/// The path of the folder to make what is to replace a file in.
@_cdecl("FSPathGetTemporaryDirectoryForReplaceObject")
public func FSPathGetTemporaryDirectoryForReplaceObject(_ originalObjectPath: UnsafePointer<CChar>?, _ temporaryDirectoryPath: UnsafeMutablePointer<CChar>?, _ maxPathSize: UInt32, _ flags: UInt32) -> Int32 {
    guard let path = fullPath(originalObjectPath), let folder = temporaryFolder(for: path) else { return Int32(FileCode.notFound) }
    guard let temporaryDirectoryPath, folder.utf8.count < Int(maxPathSize) else { return Int32(FileCode.parameter) }
    strlcpy(temporaryDirectoryPath, folder, Int(maxPathSize))
    return 0
}
