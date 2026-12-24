import Foundation
import DiskArbitrationPrivate

// The C functions. References are the objects of Objects.swift; callbacks arrive as addresses and are called as
// the header declares them.

private typealias AnswerCallback = @convention(c) (Unmanaged<Disk>, Unmanaged<NSDictionary>?, UnsafeMutableRawPointer?) -> Void
private typealias ReleaseCallback = @convention(c) (Unmanaged<Disk>, UnsafeMutableRawPointer?) -> Unmanaged<NSDictionary>?

private func dissenter(_ status: Status, _ string: String? = nil) -> NSDictionary {
    let made = NSMutableDictionary()
    made[DissenterKey.status] = NSNumber(value: status.rawValue)
    made[DissenterKey.processID] = NSNumber(value: getpid())
    if let string { made[DissenterKey.statusString] = string }
    return made
}

/// Tells a request's callback how it ended, where the disk's session is scheduled.
private func answer(_ disk: Disk, _ callback: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?, _ refusal: NSDictionary?) {
    guard let callback else { return }
    disk.session.deliver {
        unsafeBitCast(callback, to: AnswerCallback.self)(Unmanaged.passUnretained(disk), refusal.map(Unmanaged.passUnretained), context)
    }
}

/// A pattern or description as the private module reads it. Values of other kinds than text, numbers and flags
/// are left out, and so are never matched.
private func pattern(_ dictionary: NSDictionary?) -> [String: DescriptionValue]? {
    guard let dictionary else { return nil }
    var result: [String: DescriptionValue] = [:]
    for (key, value) in dictionary {
        guard let key = key as? String else { continue }
        if let number = value as? NSNumber {
            result[key] = CFGetTypeID(number) == CFBooleanGetTypeID() ? .flag(number.boolValue) : .number(number.int64Value)
        } else if let string = value as? String {
            result[key] = .string(string)
        } else if let url = value as? URL {
            result[key] = .directory(url.path)
        }
    }
    return result
}

// MARK: Sessions

/// The Core Foundation type of sessions.
@_cdecl("DASessionGetTypeID") public func sessionType() -> CFTypeID { ObjectType.session }

/// A new session, scheduled nowhere.
@_cdecl("DASessionCreate")
public func createSession(_ allocator: CFAllocator?) -> Unmanaged<AnyObject>? { Unmanaged.passRetained(Session()) }

/// Has a session call back on a run loop in a mode.
@_cdecl("DASessionScheduleWithRunLoop")
public func scheduleSession(_ session: AnyObject, _ runLoop: CFRunLoop, _ runLoopMode: NSString) {
    (session as? Session)?.schedule(runLoop, CFRunLoopMode(runLoopMode as CFString))
}

/// Takes a session off a run loop in a mode.
@_cdecl("DASessionUnscheduleFromRunLoop")
public func unscheduleSession(_ session: AnyObject, _ runLoop: CFRunLoop, _ runLoopMode: NSString) {
    (session as? Session)?.unschedule(runLoop, CFRunLoopMode(runLoopMode as CFString))
}

/// Has a session call back on a queue; nil takes it off its queue.
@_cdecl("DASessionSetDispatchQueue")
public func setSessionQueue(_ session: AnyObject, _ queue: DispatchQueue?) {
    (session as? Session)?.setQueue(queue)
}

/// The type of approval sessions, which are sessions.
@_cdecl("DAApprovalSessionGetTypeID") public func approvalSessionType() -> CFTypeID { ObjectType.session }

/// A new session for approval callbacks.
@_cdecl("DAApprovalSessionCreate")
public func createApprovalSession(_ allocator: CFAllocator?) -> Unmanaged<AnyObject>? { Unmanaged.passRetained(Session()) }

/// Has an approval session call back on a run loop in a mode.
@_cdecl("DAApprovalSessionScheduleWithRunLoop")
public func scheduleApprovalSession(_ session: AnyObject, _ runLoop: CFRunLoop, _ runLoopMode: NSString) {
    (session as? Session)?.schedule(runLoop, CFRunLoopMode(runLoopMode as CFString))
}

/// Takes an approval session off a run loop in a mode.
@_cdecl("DAApprovalSessionUnscheduleFromRunLoop")
public func unscheduleApprovalSession(_ session: AnyObject, _ runLoop: CFRunLoop, _ runLoopMode: NSString) {
    (session as? Session)?.unschedule(runLoop, CFRunLoopMode(runLoopMode as CFString))
}

// MARK: Disks

/// The Core Foundation type of disks.
@_cdecl("DADiskGetTypeID") public func diskType() -> CFTypeID { ObjectType.disk }

/// A disk by its BSD name, with or without "/dev/". Any name gives a disk; one that names none has no description.
@_cdecl("DADiskCreateFromBSDName")
public func createDisk(_ allocator: CFAllocator?, _ session: AnyObject, fromBSDName name: UnsafePointer<CChar>) -> Unmanaged<AnyObject>? {
    // QUIRK: the system makes a disk for a name no disk has, such as "hello", and that disk has a BSD name and no
    // description. Observed on macOS 27.0; pinned by `TestDisks` in `Tests/main.m`.
    guard let session = session as? Session else { return nil }
    return Unmanaged.passRetained(Disk(session: session, identity: .named(DiskName(String(cString: name)))))
}

/// A disk by its object in the I/O registry. There is no registry of media here, so there is none.
@_cdecl("DADiskCreateFromIOMedia")
public func createDisk(_ allocator: CFAllocator?, _ session: AnyObject, fromIOMedia media: UInt32) -> Unmanaged<AnyObject>? { nil }

/// The disk mounted at a path, or nil if the path isn't where something is mounted.
@_cdecl("DADiskCreateFromVolumePath")
public func createDisk(_ allocator: CFAllocator?, _ session: AnyObject, fromVolumePath path: NSURL) -> Unmanaged<AnyObject>? {
    guard let session = session as? Session, let path = path.path, let identity = currentMounts().identity(at: resolved(path)) else { return nil }
    return Unmanaged.passRetained(Disk(session: session, identity: identity))
}

/// The disk's BSD name, which stays valid while the disk does; nil for a file system with no disk.
@_cdecl("DADiskGetBSDName")
public func bsdName(_ disk: AnyObject) -> UnsafePointer<CChar>? {
    (disk as? Disk)?.nameText.map { UnsafePointer($0) }
}

/// The disk's object in the I/O registry: none.
@_cdecl("DADiskCopyIOMedia") public func copyIOMedia(_ disk: AnyObject) -> UInt32 { 0 }

/// What is known of a disk, or nil for one that isn't there.
@_cdecl("DADiskCopyDescription")
public func copyDescription(_ disk: AnyObject) -> Unmanaged<NSDictionary>? {
    guard let disk = disk as? Disk else { return nil }
    var numbers: DeviceNumbers?
    if case .named(let name) = disk.identity { numbers = deviceNumbers(of: name) }
    guard let entries = currentMounts().description(of: disk.identity, numbers: numbers) else { return nil }
    let made = NSMutableDictionary()
    for (key, value) in entries {
        switch value {
        case .string(let text): made[key] = text
        case .flag(let flag): made[key] = flag ? kCFBooleanTrue : kCFBooleanFalse
        case .number(let number): made[key] = NSNumber(value: number)
        case .directory(let path): made[key] = NSURL(fileURLWithPath: path, isDirectory: true)
        }
    }
    return Unmanaged.passRetained(made)
}

/// The whole disk a slice is on, or the disk itself if it is whole; nil for a disk that isn't there.
@_cdecl("DADiskCopyWholeDisk")
public func copyWholeDisk(_ disk: AnyObject) -> Unmanaged<AnyObject>? {
    guard let disk = disk as? Disk, case .named(let name) = disk.identity, let whole = name.whole, currentMounts().exists(name) else { return nil }
    return Unmanaged.passRetained(Disk(session: disk.session, identity: .named(whole)))
}

/// The disk's options, which every reference to it in this process shares.
@_cdecl("DADiskGetOptions")
public func options(_ disk: AnyObject) -> UInt32 {
    (disk as? Disk).map { DiskStates.shared.options(of: $0.identity) } ?? 0
}

/// Sets or clears options of a disk.
@_cdecl("DADiskSetOptions")
public func setOptions(_ disk: AnyObject, _ options: UInt32, _ value: Bool) -> Int32 {
    guard let disk = disk as? Disk else { return Status.badArgument.rawValue }
    DiskStates.shared.setOptions(options, value, of: disk.identity)
    return Status.success.rawValue
}

// MARK: Requests

/// Asks to mount a disk. Nothing here can mount one, and the callback is told so.
@_cdecl("DADiskMount")
public func mount(_ disk: AnyObject, _ path: NSURL?, _ options: UInt32, _ callback: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?) {
    guard let disk = disk as? Disk else { return }
    answer(disk, callback, context, dissenter(.unsupported))
}

/// Asks to mount a disk with arguments for the mount. The callback is told that nothing here can.
@_cdecl("DADiskMountWithArguments")
public func mount(_ disk: AnyObject, _ path: NSURL?, _ options: UInt32, _ callback: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?,
                  arguments: UnsafeRawPointer?) {
    guard let disk = disk as? Disk else { return }
    answer(disk, callback, context, dissenter(.unsupported))
}

/// Asks to rename a volume. The callback is told that nothing here can.
@_cdecl("DADiskRename")
public func rename(_ disk: AnyObject, _ name: NSString, _ options: UInt32, _ callback: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?) {
    guard let disk = disk as? Disk else { return }
    answer(disk, callback, context, dissenter(.unsupported))
}

/// Asks to unmount a volume. The callback is told that nothing here can.
@_cdecl("DADiskUnmount")
public func unmount(_ disk: AnyObject, _ options: UInt32, _ callback: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?) {
    guard let disk = disk as? Disk else { return }
    answer(disk, callback, context, dissenter(.unsupported))
}

/// Asks to eject a disk. The callback is told that nothing here can.
@_cdecl("DADiskEject")
public func eject(_ disk: AnyObject, _ options: UInt32, _ callback: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?) {
    guard let disk = disk as? Disk else { return }
    answer(disk, callback, context, dissenter(.unsupported))
}

/// Claims a disk for the caller's own use. If it is claimed already, whoever holds it is asked to let go, and
/// may refuse; with no function to ask, the claim is refused.
@_cdecl("DADiskClaim")
public func claim(_ disk: AnyObject, _ options: UInt32, _ release: UnsafeRawPointer?, _ releaseContext: UnsafeMutableRawPointer?,
                  _ callback: UnsafeRawPointer?, _ callbackContext: UnsafeMutableRawPointer?) {
    guard let disk = disk as? Disk else { return }
    disk.session.deliver {
        var refusal: NSDictionary?
        if let held = DiskStates.shared.claim(of: disk.identity) {
            if let ask = held.release {
                refusal = unsafeBitCast(ask, to: ReleaseCallback.self)(Unmanaged.passUnretained(disk), held.context)?.takeUnretainedValue()
            } else {
                refusal = dissenter(.notPermitted)
            }
        }
        if refusal == nil { DiskStates.shared.setClaim(.init(release: release, context: releaseContext), of: disk.identity) }
        guard let callback else { return }
        unsafeBitCast(callback, to: AnswerCallback.self)(Unmanaged.passUnretained(disk), refusal.map(Unmanaged.passUnretained), callbackContext)
    }
}

/// Whether the disk is claimed.
@_cdecl("DADiskIsClaimed")
public func isClaimed(_ disk: AnyObject) -> Bool {
    (disk as? Disk).map { DiskStates.shared.claim(of: $0.identity) != nil } ?? false
}

/// Gives up the claim of a disk.
@_cdecl("DADiskUnclaim")
public func unclaim(_ disk: AnyObject) {
    guard let disk = disk as? Disk else { return }
    DiskStates.shared.setClaim(nil, of: disk.identity)
}

// MARK: Callbacks

private func register(_ session: AnyObject, _ kind: CallbackKind, _ match: NSDictionary?, _ callback: UnsafeRawPointer,
                      _ context: UnsafeMutableRawPointer?, watched: NSArray? = nil, order: Int = 0) {
    (session as? Session)?.register(Registration(kind: kind, function: UInt(bitPattern: callback), context: UInt(bitPattern: context),
                                                 pattern: pattern(match), watched: watched as? [String], order: order))
}

/// Has a function called for every disk that fits a pattern: those there are now, once the session is scheduled.
@_cdecl("DARegisterDiskAppearedCallback")
public func registerAppeared(_ session: AnyObject, _ match: NSDictionary?, _ callback: UnsafeRawPointer, _ context: UnsafeMutableRawPointer?) {
    register(session, .appeared, match, callback, context)
}

/// Has a function called when a disk's description changes. Changes are not watched for here, so it isn't called.
@_cdecl("DARegisterDiskDescriptionChangedCallback")
public func registerDescriptionChanged(_ session: AnyObject, _ match: NSDictionary?, _ watch: NSArray?, _ callback: UnsafeRawPointer,
                                       _ context: UnsafeMutableRawPointer?) {
    register(session, .descriptionChanged, match, callback, context, watched: watch)
}

/// Has a function called when a disk goes away. Disks are not watched here, so it isn't called.
@_cdecl("DARegisterDiskDisappearedCallback")
public func registerDisappeared(_ session: AnyObject, _ match: NSDictionary?, _ callback: UnsafeRawPointer, _ context: UnsafeMutableRawPointer?) {
    register(session, .disappeared, match, callback, context)
}

/// Has a function called for every disk before it would be mounted, lower orders first, and before the
/// functions for disks that appear.
@_cdecl("DARegisterDiskPeekCallback")
public func registerPeek(_ session: AnyObject, _ match: NSDictionary?, _ order: Int, _ callback: UnsafeRawPointer, _ context: UnsafeMutableRawPointer?) {
    register(session, .peek, match, callback, context, order: order)
}

/// Has a function asked before a volume is mounted. Nothing is mounted here, so it isn't asked.
@_cdecl("DARegisterDiskMountApprovalCallback")
public func registerMountApproval(_ session: AnyObject, _ match: NSDictionary?, _ callback: UnsafeRawPointer, _ context: UnsafeMutableRawPointer?) {
    register(session, .mountApproval, match, callback, context)
}

/// Has a function asked before a volume is unmounted. Nothing is unmounted here, so it isn't asked.
@_cdecl("DARegisterDiskUnmountApprovalCallback")
public func registerUnmountApproval(_ session: AnyObject, _ match: NSDictionary?, _ callback: UnsafeRawPointer, _ context: UnsafeMutableRawPointer?) {
    register(session, .unmountApproval, match, callback, context)
}

/// Has a function asked before a disk is ejected. Nothing is ejected here, so it isn't asked.
@_cdecl("DARegisterDiskEjectApprovalCallback")
public func registerEjectApproval(_ session: AnyObject, _ match: NSDictionary?, _ callback: UnsafeRawPointer, _ context: UnsafeMutableRawPointer?) {
    register(session, .ejectApproval, match, callback, context)
}

/// Takes a function with its context out of a session, whatever it was registered for but approvals.
@_cdecl("DAUnregisterCallback")
public func unregister(_ session: AnyObject, _ callback: UnsafeRawPointer, _ context: UnsafeMutableRawPointer?) {
    (session as? Session)?.unregister(function: callback, context: context, approvals: false)
}

/// Takes an approval function with its context out of a session.
@_cdecl("DAUnregisterApprovalCallback")
public func unregisterApproval(_ session: AnyObject, _ callback: UnsafeRawPointer, _ context: UnsafeMutableRawPointer?) {
    (session as? Session)?.unregister(function: callback, context: context, approvals: true)
}

// MARK: Dissenters

/// A dissenter: a dictionary with a status, the process that made it, and words if any were given.
@_cdecl("DADissenterCreate")
public func createDissenter(_ allocator: CFAllocator?, _ status: Int32, _ string: NSString?) -> Unmanaged<NSDictionary> {
    // QUIRK: the system's dissenter is a CFDictionary with the keys DAStatus, DAProcessID and, with words,
    // DAStatusString. Observed through CFGetTypeID and the dictionary's keys on macOS 27.0; pinned by `TestDissenters`.
    let made = NSMutableDictionary()
    made[DissenterKey.status] = NSNumber(value: status)
    made[DissenterKey.processID] = NSNumber(value: getpid())
    if let string { made[DissenterKey.statusString] = string }
    return Unmanaged.passRetained(made)
}

/// A dissenter's status.
@_cdecl("DADissenterGetStatus")
public func status(_ dissenter: NSDictionary) -> Int32 {
    (dissenter[DissenterKey.status] as? NSNumber)?.int32Value ?? Status.error.rawValue
}

/// A dissenter's words, or nil if it was given none.
@_cdecl("DADissenterGetStatusString")
public func statusString(_ dissenter: NSDictionary) -> Unmanaged<NSString>? {
    (dissenter[DissenterKey.statusString] as? NSString).map(Unmanaged.passUnretained)
}
