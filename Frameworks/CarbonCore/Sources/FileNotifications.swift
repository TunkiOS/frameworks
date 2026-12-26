// The File Manager's notifications: a program that changes a folder says so, and those that subscribed to the folder
// hear of it in their run loop. Only subscriptions of the same program do here.
import CarbonCorePrivate
import CoreFoundation
import Darwin

/// What an FNSubscriptionRef points to.
private final class Subscription: @unchecked Sendable {
    let folder: FileReference
    let callback: UnsafeRawPointer?
    let context: UnsafeMutableRawPointer?
    let options: UInt32

    static let all = Locked<[UInt: Subscription]>([:])

    init(_ folder: FileReference, _ callback: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?, _ options: UInt32) {
        (self.folder, self.callback, self.context, self.options) = (folder, callback, context, options)
    }

    var address: UInt { UInt(bitPattern: Unmanaged.passUnretained(self).toOpaque()) }
}

private let directoryModified: UInt32 = 1

private func send(_ message: UInt32, _ flags: UInt32, _ isWanted: (Subscription) -> Bool) -> Int32 {
    // QUIRK: there is no message but that a folder changed. Observed on macOS 27.0; pinned by TestFileNotifications.
    guard message == directoryModified else { return Int32(FileCode.parameter) }
    for address in Subscription.all.with({ $0.values.filter(isWanted).map(\.address) }) {
        CFRunLoopPerformBlock(CFRunLoopGetMain(), CFRunLoopMode.commonModes.rawValue) {
            // It may have ended in the meantime.
            guard let subscription = Subscription.all.with({ $0[address] }), let callback = subscription.callback else { return }
            unsafeBitCast(callback, to: (@convention(c) (UInt32, UInt32, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void).self)(
                message, flags, subscription.context, UnsafeMutableRawPointer(bitPattern: address))
        }
    }
    CFRunLoopWakeUp(CFRunLoopGetMain())
    return 0
}

/// Has a procedure called when a program says that a folder changed.
@_cdecl("FNSubscribe")
public func FNSubscribe(_ directoryRef: UnsafeRawPointer?, _ callback: UnsafeRawPointer?, _ refcon: UnsafeMutableRawPointer?, _ flags: UInt32,
                        _ subscription: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let subscription else { return Int32(FileCode.parameter) }
    return Int32(withPath(directoryRef) { path in
        guard let folder = reference(to: path), folder.isDirectory else { return FileCode.notAFolder }
        let made = Subscription(folder, callback, refcon, flags)
        Subscription.all.with { $0[made.address] = made }
        subscription.pointee = UnsafeMutableRawPointer(bitPattern: made.address)
        return 0
    })
}

/// Has a procedure called when a program says that the folder at a path changed.
@_cdecl("FNSubscribeByPath")
public func FNSubscribeByPath(_ directoryPath: UnsafePointer<UInt8>?, _ callback: UnsafeRawPointer?, _ refcon: UnsafeMutableRawPointer?, _ flags: UInt32,
                              _ subscription: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    withReference(directoryPath) { FNSubscribe($0, callback, refcon, flags, subscription) }
}

/// Ends a subscription.
@_cdecl("FNUnsubscribe")
public func FNUnsubscribe(_ subscription: UnsafeMutableRawPointer?) -> Int32 {
    Subscription.all.with { $0.removeValue(forKey: UInt(bitPattern: subscription)) } == nil ? Int32(FileCode.parameter) : 0
}

/// The folder a subscription is for.
@_cdecl("FNGetDirectoryForSubscription")
public func FNGetDirectoryForSubscription(_ subscription: UnsafeMutableRawPointer?, _ ref: UnsafeMutableRawPointer?) -> Int32 {
    guard let folder = Subscription.all.with({ $0[UInt(bitPattern: subscription)] })?.folder, let ref else { return Int32(FileCode.parameter) }
    folder.store(in: ref)
    return 0
}

/// Says that a folder changed.
@_cdecl("FNNotify")
public func FNNotify(_ ref: UnsafeRawPointer?, _ message: UInt32, _ flags: UInt32) -> Int32 {
    Int32(withPath(ref) { path in
        guard let folder = reference(to: path) else { return FileCode.notFound }
        return Int16(clamping: send(message, flags) { $0.folder.volume == folder.volume && $0.folder.node == folder.node })
    })
}

/// Says that the folder at a path changed.
@_cdecl("FNNotifyByPath")
public func FNNotifyByPath(_ path: UnsafePointer<UInt8>?, _ message: UInt32, _ flags: UInt32) -> Int32 { withReference(path) { FNNotify($0, message, flags) } }

/// Says that any folder may have changed, to every subscription that didn't opt out of it.
@_cdecl("FNNotifyAll")
public func FNNotifyAll(_ message: UInt32, _ flags: UInt32) -> Int32 { send(message, flags) { $0.options & 1 == 0 } }

private func withReference(_ path: UnsafePointer<UInt8>?, _ body: (UnsafeRawPointer?) -> Int32) -> Int32 {
    withUnsafeTemporaryAllocation(byteCount: FileReference.size, alignment: 8) { ref in
        let status = FSPathMakeRef(path, ref.baseAddress, nil)
        return status == 0 ? body(UnsafeRawPointer(ref.baseAddress)) : status
    }
}
