// The File Manager's calls that mount, unmount and eject volumes, which Disk Arbitration does. A server's volume can't
// be mounted here.
import CarbonCorePrivate
import CoreFoundation
import Darwin
import DiskArbitration

/// What is done to a disk.
private enum VolumeAction {
    case mount(folder: String?), unmount(isForced: Bool), eject(isForced: Bool)
}

/// How it went, and which volume it was.
private struct VolumeResult: Sendable {
    var status: Int32
    var volume: Int16 = 0
}

/// What an FSVolumeOperation points to.
private final class VolumeOperation: @unchecked Sendable {
    struct State {
        var hasStarted = false
        var isDone = false
        var isCancelled = false
        var result = VolumeResult(status: 0)
        var context: UInt = 0
    }

    let state = Locked(State())

    static func at(_ pointer: UnsafeRawPointer?) -> VolumeOperation? { pointer.map { Unmanaged<VolumeOperation>.fromOpaque($0).takeUnretainedValue() } }
}

private func code(_ dissenter: DADissenter?) -> Int32 {
    guard let dissenter else { return 0 }
    switch Int(DADissenterGetStatus(dissenter)) {
    case kDAReturnBusy: return Int32(FileCode.busy)
    case kDAReturnNotPermitted, kDAReturnNotPrivileged, kDAReturnExclusiveAccess: return Int32(FileCode.accessDenied)
    case kDAReturnBadArgument: return Int32(FileCode.parameter)
    case kDAReturnNotFound: return Int32(FileCode.noVolume)
    default: return Int32(FileCode.io)
    }
}

/// One step that Disk Arbitration does, waited for.
private final class Step {
    let done = DispatchSemaphore(value: 0)
    var status: Int32 = 0

    private static let finish: @convention(c) (DADisk, DADissenter?, UnsafeMutableRawPointer?) -> Void = { _, dissenter, context in
        let step = Unmanaged<Step>.fromOpaque(context!).takeRetainedValue()
        step.status = code(dissenter)
        step.done.signal()
    }

    static func run(_ body: (@escaping @convention(c) (DADisk, DADissenter?, UnsafeMutableRawPointer?) -> Void, UnsafeMutableRawPointer) -> Void) -> Int32 {
        let step = Step()
        body(finish, Unmanaged.passRetained(step).toOpaque())
        step.done.wait()
        return step.status
    }
}

private func perform(_ action: VolumeAction, _ device: String, _ volume: Int16) -> VolumeResult {
    guard let session = DASessionCreate(nil), let disk = DADiskCreateFromBSDName(nil, session, device), DADiskCopyDescription(disk) != nil else { return VolumeResult(status: Int32(FileCode.io)) }
    DASessionSetDispatchQueue(session, DispatchQueue(label: "CarbonCore.Volumes"))
    defer { DASessionSetDispatchQueue(session, nil) }
    switch action {
    case .mount(let folder):
        let url = folder.flatMap { CFURLCreateWithFileSystemPath(nil, $0 as CFString, .cfurlposixPathStyle, true) }
        let status = Step.run { DADiskMount(disk, url, DADiskMountOptions(kDADiskMountOptionDefault), $0, $1) }
        return VolumeResult(status: status, volume: Volumes.all().first { $0.device == "/dev/" + device }?.number ?? 0)
    case .unmount(let isForced):
        return VolumeResult(status: Step.run { DADiskUnmount(disk, DADiskUnmountOptions(isForced ? kDADiskUnmountOptionForce : kDADiskUnmountOptionDefault), $0, $1) }, volume: volume)
    case .eject(let isForced):
        // The volumes of the whole disk go first.
        let whole = DADiskCopyWholeDisk(disk) ?? disk
        let options = DADiskUnmountOptions(kDADiskUnmountOptionWhole | (isForced ? kDADiskUnmountOptionForce : 0))
        let status = Step.run { DADiskUnmount(whole, options, $0, $1) }
        return VolumeResult(status: status == 0 ? Step.run { DADiskEject(whole, DADiskEjectOptions(kDADiskEjectOptionDefault), $0, $1) } : status, volume: volume)
    }
}

/// The disk of a volume, such as "disk1s2".
private func device(_ number: Int16) -> String? {
    guard let volume = Volumes.volume(number), volume.device.hasPrefix("/dev/") else { return nil }
    return String(volume.device.dropFirst(5))
}

private func folder(_ url: CFURL?) -> String? { url.flatMap { CFURLCopyFileSystemPath($0, .cfurlposixPathStyle) as String? } }

// MARK: - At once

/// Mounts the volume on a disk.
@_cdecl("FSMountLocalVolumeSync")
public func FSMountLocalVolumeSync(_ diskID: CFString?, _ mountDir: CFURL?, _ mountedVolumeRefNum: UnsafeMutablePointer<Int16>?, _ flags: UInt32) -> Int32 {
    guard let diskID else { return Int32(FileCode.parameter) }
    let result = perform(.mount(folder: folder(mountDir)), diskID as String, 0)
    if result.status == 0 { mountedVolumeRefNum?.pointee = result.volume }
    return result.status
}

private func end(_ number: Int16, _ action: VolumeAction, _ dissenter: UnsafeMutablePointer<pid_t>?) -> Int32 {
    guard let device = device(number) else { return Int32(FileCode.noVolume) }
    // Disk Arbitration doesn't tell which program objected.
    dissenter?.pointee = 0
    return perform(action, device, number).status
}

/// Unmounts a volume.
@_cdecl("FSUnmountVolumeSync")
public func FSUnmountVolumeSync(_ vRefNum: Int16, _ flags: UInt32, _ dissenter: UnsafeMutablePointer<pid_t>?) -> Int32 { end(vRefNum, .unmount(isForced: flags & 1 != 0), dissenter) }

/// Unmounts all volumes of a volume's disk and ejects the disk.
@_cdecl("FSEjectVolumeSync")
public func FSEjectVolumeSync(_ vRefNum: Int16, _ flags: UInt32, _ dissenter: UnsafeMutablePointer<pid_t>?) -> Int32 { end(vRefNum, .eject(isForced: flags & 1 != 0), dissenter) }

/// Would mount a server's volume, which isn't implemented: it gives errFSOperationNotSupported.
@_cdecl("FSMountServerVolumeSync")
public func FSMountServerVolumeSync(_ url: CFURL?, _ mountDir: CFURL?, _ user: CFString?, _ password: CFString?, _ mountedVolumeRefNum: UnsafeMutablePointer<Int16>?, _ flags: UInt32) -> Int32 {
    Int32(url == nil ? FileCode.parameter : FileCode.notSupported)
}

// MARK: - While the program goes on

/// What to follow one mount, unmount or ejection with.
@_cdecl("FSCreateVolumeOperation")
public func FSCreateVolumeOperation(_ volumeOp: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let volumeOp else { return Int32(FileCode.parameter) }
    volumeOp.pointee = Unmanaged.passRetained(VolumeOperation()).toOpaque()
    return 0
}

/// Lets go of an operation.
@_cdecl("FSDisposeVolumeOperation")
public func FSDisposeVolumeOperation(_ volumeOp: UnsafeMutableRawPointer?) -> Int32 {
    guard let volumeOp else { return Int32(FileCode.parameter) }
    Unmanaged<VolumeOperation>.fromOpaque(volumeOp).release()
    return 0
}

/// Has an operation that is under way end with userCanceledErr. What Disk Arbitration began goes on.
@_cdecl("FSCancelVolumeOperation")
public func FSCancelVolumeOperation(_ volumeOp: UnsafeMutableRawPointer?) -> Int32 {
    guard let operation = VolumeOperation.at(volumeOp) else { return Int32(FileCode.parameter) }
    return operation.state.with { state in
        guard state.hasStarted, !state.isDone else { return Int32(FileCode.parameter) }
        state.isCancelled = true
        return 0
    }
}

private func start(_ volumeOp: UnsafeMutableRawPointer?, _ clientData: UnsafeMutableRawPointer?, _ callback: UnsafeRawPointer?, _ runLoop: CFRunLoop?, _ mode: CFString?, isMount: Bool,
                   _ work: @escaping @Sendable () -> VolumeResult) -> Int32 {
    guard let volumeOp, let operation = VolumeOperation.at(volumeOp) else { return Int32(FileCode.parameter) }
    let context = UInt(bitPattern: clientData), code = UInt(bitPattern: callback), address = UInt(bitPattern: volumeOp)
    let isFree = operation.state.with { state in
        guard !state.hasStarted || state.isDone else { return false }
        state = VolumeOperation.State(hasStarted: true, context: context)
        return true
    }
    guard isFree else { return Int32(FileCode.parameter) }
    nonisolated(unsafe) let runLoop = runLoop, mode = mode
    DispatchQueue.global().async {
        var result = work()
        operation.state.with { state in
            // userCanceledErr
            if state.isCancelled { result.status = -128 }
            state.isDone = true
            state.result = result
        }
        guard let callback = UnsafeRawPointer(bitPattern: code), let runLoop, let mode else { return }
        CFRunLoopPerformBlock(runLoop, mode) {
            let operation = UnsafeMutableRawPointer(bitPattern: address), context = UnsafeMutableRawPointer(bitPattern: context)
            if isMount {
                unsafeBitCast(callback, to: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, Int32, Int16) -> Void).self)(operation, context, result.status, result.volume)
            } else {
                unsafeBitCast(callback, to: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, Int32, Int16, pid_t) -> Void).self)(operation, context, result.status, result.volume, 0)
            }
        }
        CFRunLoopWakeUp(runLoop)
    }
    return 0
}

/// Starts to mount the volume on a disk.
@_cdecl("FSMountLocalVolumeAsync")
public func FSMountLocalVolumeAsync(_ diskID: CFString?, _ mountDir: CFURL?, _ volumeOp: UnsafeMutableRawPointer?, _ clientData: UnsafeMutableRawPointer?, _ flags: UInt32, _ callback: UnsafeRawPointer?,
                                    _ runloop: CFRunLoop?, _ runloopMode: CFString?) -> Int32 {
    guard let device = diskID as String? else { return Int32(FileCode.parameter) }
    let folder = folder(mountDir)
    return start(volumeOp, clientData, callback, runloop, runloopMode, isMount: true) { perform(.mount(folder: folder), device, 0) }
}

/// Would start to mount a server's volume, which isn't implemented: it gives errFSOperationNotSupported.
@_cdecl("FSMountServerVolumeAsync")
public func FSMountServerVolumeAsync(_ url: CFURL?, _ mountDir: CFURL?, _ user: CFString?, _ password: CFString?, _ volumeOp: UnsafeMutableRawPointer?, _ clientData: UnsafeMutableRawPointer?,
                                     _ flags: UInt32, _ callback: UnsafeRawPointer?, _ runloop: CFRunLoop?, _ runloopMode: CFString?) -> Int32 {
    Int32(url == nil || volumeOp == nil ? FileCode.parameter : FileCode.notSupported)
}

/// Starts to unmount a volume.
@_cdecl("FSUnmountVolumeAsync")
public func FSUnmountVolumeAsync(_ vRefNum: Int16, _ flags: UInt32, _ volumeOp: UnsafeMutableRawPointer?, _ clientData: UnsafeMutableRawPointer?, _ callback: UnsafeRawPointer?,
                                 _ runloop: CFRunLoop?, _ runloopMode: CFString?) -> Int32 {
    guard let device = device(vRefNum) else { return Int32(FileCode.noVolume) }
    return start(volumeOp, clientData, callback, runloop, runloopMode, isMount: false) { perform(.unmount(isForced: flags & 1 != 0), device, vRefNum) }
}

/// Starts to unmount all volumes of a volume's disk and eject the disk.
@_cdecl("FSEjectVolumeAsync")
public func FSEjectVolumeAsync(_ vRefNum: Int16, _ flags: UInt32, _ volumeOp: UnsafeMutableRawPointer?, _ clientData: UnsafeMutableRawPointer?, _ callback: UnsafeRawPointer?,
                               _ runloop: CFRunLoop?, _ runloopMode: CFString?) -> Int32 {
    guard let device = device(vRefNum) else { return Int32(FileCode.noVolume) }
    return start(volumeOp, clientData, callback, runloop, runloopMode, isMount: false) { perform(.eject(isForced: flags & 1 != 0), device, vRefNum) }
}

private func status(_ volumeOp: UnsafeMutableRawPointer?, _ status: UnsafeMutablePointer<UInt32>?, _ volumeOpStatus: UnsafeMutablePointer<Int32>?, _ volume: UnsafeMutablePointer<Int16>?,
                    _ clientData: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    // One that hasn't begun has nothing to tell.
    guard let state = VolumeOperation.at(volumeOp)?.state.with({ $0 }), state.hasStarted else { return Int32(FileCode.parameter) }
    status?.pointee = state.isDone ? 1 : 0
    volumeOpStatus?.pointee = state.result.status
    volume?.pointee = state.result.volume
    clientData?.pointee = UnsafeMutableRawPointer(bitPattern: state.context)
    return 0
}

/// Whether a mount is over (1) or not (0), and how it went.
@_cdecl("FSGetAsyncMountStatus")
public func FSGetAsyncMountStatus(_ volumeOp: UnsafeMutableRawPointer?, _ status: UnsafeMutablePointer<UInt32>?, _ volumeOpStatus: UnsafeMutablePointer<Int32>?,
                                  _ mountedVolumeRefNum: UnsafeMutablePointer<Int16>?, _ clientData: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    CarbonCore.status(volumeOp, status, volumeOpStatus, mountedVolumeRefNum, clientData)
}

/// Whether unmounting is over (1) or not (0), and how it went.
@_cdecl("FSGetAsyncUnmountStatus")
public func FSGetAsyncUnmountStatus(_ volumeOp: UnsafeMutableRawPointer?, _ status: UnsafeMutablePointer<UInt32>?, _ volumeOpStatus: UnsafeMutablePointer<Int32>?,
                                    _ volumeRefNum: UnsafeMutablePointer<Int16>?, _ dissenter: UnsafeMutablePointer<pid_t>?, _ clientData: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    let result = CarbonCore.status(volumeOp, status, volumeOpStatus, volumeRefNum, clientData)
    if result == 0 { dissenter?.pointee = 0 }
    return result
}

/// Whether ejecting is over (1) or not (0), and how it went.
@_cdecl("FSGetAsyncEjectStatus")
public func FSGetAsyncEjectStatus(_ volumeOp: UnsafeMutableRawPointer?, _ status: UnsafeMutablePointer<UInt32>?, _ volumeOpStatus: UnsafeMutablePointer<Int32>?,
                                  _ volumeRefNum: UnsafeMutablePointer<Int16>?, _ dissenter: UnsafeMutablePointer<pid_t>?, _ clientData: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    FSGetAsyncUnmountStatus(volumeOp, status, volumeOpStatus, volumeRefNum, dissenter, clientData)
}
