// The calls that mount, unmount and eject volumes, and those on a volume's disk, in the 32-bit CarbonCore off Apple platforms.
// The one volume is always there: it can't be mounted again, unmounted or ejected, and no other can be mounted.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import CoreFoundation
import Foundation
import GraphiteCore

private let parameterError: Int32 = -50, noVolume: Int32 = -35, ioError: Int32 = -36, isBusy: Int32 = -47, isMounted: Int32 = -55, notSupported: Int32 = -1426, cancelled: Int32 = -128

private func isVolume(_ number: Int16) -> Bool { (try? ReferencedFiles.shared.volume(number, index: 0)) != nil }
private var startupVolume: Int16 { ReferencedFiles.shared.files.volume.reference }

private func text(_ string: UnsafeRawPointer?) -> String? { characters(ofString: string).map { String(decoding: $0, as: UTF16.self) } }

// MARK: Disks

/// The URL of a volume's top folder, for the caller to release.
@c(FSCopyURLForVolume)
public func fsCopyURLForVolume(_ volume: Int16, _ url: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard isVolume(volume) else { return noVolume }
    let path = ownedString("/")
    defer { releaseObject(path) }
    let made = CFURLCreateWithFileSystemPath(nil, unsafeBitCast(foundationObject(path)!, to: CFString.self), CFURLPathStyle(rawValue: 0)!, true)
    url?.pointee = made.map { UnsafeRawPointer(Unmanaged.passRetained($0).toOpaque()) }
    return 0
}

/// The name of the disk a volume is on, such as "sda1", for the caller to release; nsvErr for one that isn't on a disk of its own.
@c(FSCopyDiskIDForVolume)
public func fsCopyDiskIDForVolume(_ volume: Int16, _ disk: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard isVolume(volume), let name = MountedDisks.startupDisk else { return noVolume }
    disk?.pointee = ownedString(name)
    return 0
}

/// The volume on a disk, by the disk's name.
@c(FSGetVolumeForDiskID)
public func fsGetVolumeForDiskID(_ disk: UnsafeRawPointer?, _ volume: UnsafeMutablePointer<Int16>?) -> Int32 {
    guard let name = text(disk), name == MountedDisks.startupDisk else { return noVolume }
    volume?.pointee = startupVolume
    return 0
}

/// The size of what mounts a server's volume again, which this one isn't.
@c(FSGetVolumeMountInfoSize)
public func fsGetVolumeMountInfoSize(_ volume: Int16, _ size: UnsafeMutablePointer<UInt>?) -> Int32 { isVolume(volume) ? ioError : noVolume }

@c(FSGetVolumeMountInfo)
public func fsGetVolumeMountInfo(_ volume: Int16, _ buffer: UnsafeMutableRawPointer?, _ size: UInt, _ actual: UnsafeMutablePointer<UInt>?) -> Int32 { isVolume(volume) ? ioError : noVolume }

/// Would mount a volume from what FSGetVolumeMountInfo gave.
@c(FSVolumeMount)
public func fsVolumeMount(_ buffer: UnsafeRawPointer?, _ volume: UnsafeMutablePointer<Int16>?) -> Int32 { parameterError }

// MARK: At once

/// Why the volume on a disk isn't mounted: it is already, or there is no such disk to be found.
private func mountResult(_ disk: UnsafeRawPointer?) -> Int32 {
    guard let name = text(disk) else { return parameterError }
    return name == MountedDisks.startupDisk ? isMounted : ioError
}

@c(FSMountLocalVolumeSync)
public func fsMountLocalVolumeSync(_ disk: UnsafeRawPointer?, _ folder: UnsafeRawPointer?, _ volume: UnsafeMutablePointer<Int16>?, _ flags: UInt32) -> Int32 { mountResult(disk) }

@c(FSMountServerVolumeSync)
public func fsMountServerVolumeSync(_ url: UnsafeRawPointer?, _ folder: UnsafeRawPointer?, _ user: UnsafeRawPointer?, _ password: UnsafeRawPointer?, _ volume: UnsafeMutablePointer<Int16>?,
                                    _ flags: UInt32) -> Int32 { url == nil ? parameterError : notSupported }

private func end(_ volume: Int16, _ dissenter: UnsafeMutablePointer<Int32>?) -> Int32 {
    dissenter?.pointee = 0
    return isVolume(volume) ? isBusy : noVolume
}

@c(FSUnmountVolumeSync)
public func fsUnmountVolumeSync(_ volume: Int16, _ flags: UInt32, _ dissenter: UnsafeMutablePointer<Int32>?) -> Int32 { end(volume, dissenter) }

@c(FSEjectVolumeSync)
public func fsEjectVolumeSync(_ volume: Int16, _ flags: UInt32, _ dissenter: UnsafeMutablePointer<Int32>?) -> Int32 { end(volume, dissenter) }

/// Would eject the disk of a volume, which has a name or a number.
@c(Eject)
public func eject(_ name: UnsafePointer<UInt8>?, _ volume: Int16) -> Int16 { unmountVol(name, volume) }

// MARK: While the program goes on

/// What an FSVolumeOperation points to.
private final class VolumeOperation: @unchecked Sendable {

    struct State {
        var hasStarted = false, isDone = false, isCancelled = false
        var result: Int32 = 0, volume: Int16 = 0
        var context: UnsafeMutableRawPointer?
    }

    let state = Locked(State())
    let places = RunLoopWork()

    static let all = Locked<[UInt: VolumeOperation]>([:])
    static func at(_ pointer: UnsafeRawPointer?) -> VolumeOperation? { all.with { $0[UInt(bitPattern: pointer)] } }
}

/// What to follow one mount, unmount or ejection with.
@c(FSCreateVolumeOperation)
public func fsCreateVolumeOperation(_ operation: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let operation else { return parameterError }
    let made = VolumeOperation(), pointer = Unmanaged.passUnretained(made).toOpaque()
    VolumeOperation.all.with { $0[UInt(bitPattern: pointer)] = made }
    operation.pointee = pointer
    return 0
}

/// Lets go of an operation.
@c(FSDisposeVolumeOperation)
public func fsDisposeVolumeOperation(_ operation: UnsafeMutableRawPointer?) -> Int32 {
    VolumeOperation.all.with { $0.removeValue(forKey: UInt(bitPattern: operation)) } == nil ? parameterError : 0
}

/// Has an operation that is under way end with userCanceledErr.
@c(FSCancelVolumeOperation)
public func fsCancelVolumeOperation(_ operation: UnsafeMutableRawPointer?) -> Int32 {
    guard let operation = VolumeOperation.at(operation) else { return parameterError }
    return operation.state.with { state in
        guard state.hasStarted, !state.isDone else { return parameterError }
        state.isCancelled = true
        return 0
    }
}

private typealias MountDone = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, Int32, Int16) -> Void
private typealias EndDone = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, Int32, Int16, Int32) -> Void

/// Starts an operation that is known to fail. Its end is told in the run loop that the program gives, or can only be asked for.
private func start(_ pointer: UnsafeMutableRawPointer?, _ context: UnsafeMutableRawPointer?, _ callback: UnsafeRawPointer?, _ loop: UnsafeRawPointer?, _ mode: UnsafeRawPointer?,
                   isMount: Bool, volume: Int16, result: Int32) -> Int32 {
    guard let operation = VolumeOperation.at(pointer) else { return parameterError }
    let isFree = operation.state.with { state in
        guard !state.hasStarted || state.isDone else { return false }
        state = VolumeOperation.State(hasStarted: true, volume: volume, context: context)
        return true
    }
    guard isFree else { return parameterError }
    let finish = {
        operation.state.with { state in
            state.isDone = true
            state.result = state.isCancelled ? cancelled : result
            return state.result
        }
    }
    guard let callback, let loop = foundationObject(loop), let mode = foundationObject(mode) else {
        _ = finish()
        return 0
    }
    operation.places.add(unsafeBitCast(loop, to: CFRunLoop.self), unsafeBitCast(mode, to: CFRunLoopMode.self))
    operation.places.post {
        let result = finish()
        operation.places.remove()
        if isMount { unsafeBitCast(callback, to: MountDone.self)(pointer, context, result, volume) } else { unsafeBitCast(callback, to: EndDone.self)(pointer, context, result, volume, 0) }
    }
    return 0
}

@c(FSMountLocalVolumeAsync)
public func fsMountLocalVolumeAsync(_ disk: UnsafeRawPointer?, _ folder: UnsafeRawPointer?, _ operation: UnsafeMutableRawPointer?, _ context: UnsafeMutableRawPointer?, _ flags: UInt32,
                                    _ callback: UnsafeRawPointer?, _ loop: UnsafeRawPointer?, _ mode: UnsafeRawPointer?) -> Int32 {
    guard disk != nil else { return parameterError }
    return start(operation, context, callback, loop, mode, isMount: true, volume: 0, result: mountResult(disk))
}

@c(FSMountServerVolumeAsync)
public func fsMountServerVolumeAsync(_ url: UnsafeRawPointer?, _ folder: UnsafeRawPointer?, _ user: UnsafeRawPointer?, _ password: UnsafeRawPointer?, _ operation: UnsafeMutableRawPointer?,
                                     _ context: UnsafeMutableRawPointer?, _ flags: UInt32, _ callback: UnsafeRawPointer?, _ loop: UnsafeRawPointer?, _ mode: UnsafeRawPointer?) -> Int32 {
    url == nil || operation == nil ? parameterError : notSupported
}

@c(FSUnmountVolumeAsync)
public func fsUnmountVolumeAsync(_ volume: Int16, _ flags: UInt32, _ operation: UnsafeMutableRawPointer?, _ context: UnsafeMutableRawPointer?, _ callback: UnsafeRawPointer?,
                                 _ loop: UnsafeRawPointer?, _ mode: UnsafeRawPointer?) -> Int32 {
    isVolume(volume) ? start(operation, context, callback, loop, mode, isMount: false, volume: volume, result: isBusy) : noVolume
}

@c(FSEjectVolumeAsync)
public func fsEjectVolumeAsync(_ volume: Int16, _ flags: UInt32, _ operation: UnsafeMutableRawPointer?, _ context: UnsafeMutableRawPointer?, _ callback: UnsafeRawPointer?,
                               _ loop: UnsafeRawPointer?, _ mode: UnsafeRawPointer?) -> Int32 {
    isVolume(volume) ? start(operation, context, callback, loop, mode, isMount: false, volume: volume, result: isBusy) : noVolume
}

/// Whether a mount is over (1) or not (0), and how it went. One that hasn't begun has nothing to tell.
@c(FSGetAsyncMountStatus)
public func fsGetAsyncMountStatus(_ operation: UnsafeMutableRawPointer?, _ status: UnsafeMutablePointer<UInt32>?, _ result: UnsafeMutablePointer<Int32>?, _ volume: UnsafeMutablePointer<Int16>?,
                                  _ context: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let state = VolumeOperation.at(operation)?.state.with({ $0 }), state.hasStarted else { return parameterError }
    status?.pointee = state.isDone ? 1 : 0
    result?.pointee = state.result
    volume?.pointee = state.volume
    context?.pointee = state.context
    return 0
}

@c(FSGetAsyncUnmountStatus)
public func fsGetAsyncUnmountStatus(_ operation: UnsafeMutableRawPointer?, _ status: UnsafeMutablePointer<UInt32>?, _ result: UnsafeMutablePointer<Int32>?, _ volume: UnsafeMutablePointer<Int16>?,
                                    _ dissenter: UnsafeMutablePointer<Int32>?, _ context: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    let found = fsGetAsyncMountStatus(operation, status, result, volume, context)
    if found == 0 { dissenter?.pointee = 0 }
    return found
}

@c(FSGetAsyncEjectStatus)
public func fsGetAsyncEjectStatus(_ operation: UnsafeMutableRawPointer?, _ status: UnsafeMutablePointer<UInt32>?, _ result: UnsafeMutablePointer<Int32>?, _ volume: UnsafeMutablePointer<Int16>?,
                                  _ dissenter: UnsafeMutablePointer<Int32>?, _ context: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    fsGetAsyncUnmountStatus(operation, status, result, volume, dissenter, context)
}
#endif
