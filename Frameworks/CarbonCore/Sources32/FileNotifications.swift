// Files.h's notifications in the 32-bit CarbonCore off Apple platforms: a
// program that changes a folder says so, and its subscriptions to the folder
// hear of it in the main run loop.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import CarbonCorePrivate
import CoreFoundation
import Foundation
import GraphiteCore

private let lock = NSLock()
nonisolated(unsafe) private var subscriptions = FolderSubscriptions()
private let work = RunLoopWork()

private func result(_ body: () throws(MacError) -> Void) -> Int32 {
    do {
        try body()
        return 0
    } catch {
        return error.code
    }
}

private func withSubscriptions<Value>(_ body: (inout FolderSubscriptions) throws(MacError) -> Value) throws(MacError) -> Value {
    lock.lock()
    defer { lock.unlock() }
    return try body(&subscriptions)
}

private func needed<T>(_ pointer: T?) throws(MacError) -> T {
    guard let pointer else { throw .parameter }
    return pointer
}

private func folder(_ ref: UnsafeRawPointer?) throws(MacError) -> FileReference {
    guard let ref, let found = FileReference(ref) else { throw .badReference }
    // As it is now, wherever it moved.
    return try ReferencedFiles.shared.reference(to: try ReferencedFiles.shared.path(of: found))
}

private func folder(_ path: UnsafePointer<CChar>?) throws(MacError) -> FileReference { try ReferencedFiles.shared.reference(toPath: String(cString: try needed(path))) }

private func subscribe(_ folder: FileReference, _ function: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?, _ options: UInt32,
                       _ subscription: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) throws(MacError) {
    let subscription = try needed(subscription), function = UInt(bitPattern: try needed(function))
    let made = try withSubscriptions { (all) throws(MacError) in
        let isFirst = all.isEmpty, made = try all.add(folder, function: function, context: UInt(bitPattern: context), options: options)
        if isFirst { work.add(CFRunLoopGetMain(), kCFRunLoopCommonModes) }
        return made
    }
    subscription.pointee = UnsafeMutableRawPointer(bitPattern: made)
}

private func send(_ message: UInt32, _ flags: UInt32, to folder: FileReference?) throws(MacError) {
    for number in try withSubscriptions({ (all) throws(MacError) in try all.listeners(message, of: folder) }) {
        work.post {
            // It may have ended in the meantime.
            guard let subscription = lock.withLock({ subscriptions[number] }), let function = UnsafeRawPointer(bitPattern: subscription.function) else { return }
            unsafeBitCast(function, to: (@convention(c) (UInt32, UInt32, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Void).self)(
                message, flags, UnsafeMutableRawPointer(bitPattern: subscription.context), UnsafeMutableRawPointer(bitPattern: number))
        }
    }
}

/// Has a function called when the program says that a folder changed.
@c(FNSubscribe)
public func fnSubscribe(_ ref: UnsafeRawPointer?, _ function: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?, _ options: UInt32,
                        _ subscription: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    result { () throws(MacError) in try subscribe(try folder(ref), function, context, options, subscription) }
}

/// Has a function called when the program says that the folder at a path changed.
@c(FNSubscribeByPath)
public func fnSubscribeByPath(_ path: UnsafePointer<CChar>?, _ function: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?, _ options: UInt32,
                              _ subscription: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    result { () throws(MacError) in try subscribe(try folder(path), function, context, options, subscription) }
}

/// Ends a subscription.
@c(FNUnsubscribe)
public func fnUnsubscribe(_ subscription: UnsafeMutableRawPointer?) -> Int32 {
    result { () throws(MacError) in
        let isLast = try withSubscriptions { (all) throws(MacError) in
            try all.remove(UInt(bitPattern: subscription))
            return all.isEmpty
        }
        // A source keeps a run loop from ending.
        if isLast { work.remove() }
    }
}

/// The folder a subscription is for.
@c(FNGetDirectoryForSubscription)
public func fnGetDirectoryForSubscription(_ subscription: UnsafeMutableRawPointer?, _ ref: UnsafeMutableRawPointer?) -> Int32 {
    result { () throws(MacError) in try needed(lock.withLock { subscriptions[UInt(bitPattern: subscription)] }).folder.store(in: try needed(ref)) }
}

/// Says that a folder changed.
@c(FNNotify)
public func fnNotify(_ ref: UnsafeRawPointer?, _ message: UInt32, _ flags: UInt32) -> Int32 { result { () throws(MacError) in try send(message, flags, to: try folder(ref)) } }

/// Says that the folder at a path changed.
@c(FNNotifyByPath)
public func fnNotifyByPath(_ path: UnsafePointer<CChar>?, _ message: UInt32, _ flags: UInt32) -> Int32 {
    result { () throws(MacError) in try send(message, flags, to: try folder(path)) }
}

/// Says that any folder may have changed, to every subscription that didn't opt out of it.
@c(FNNotifyAll)
public func fnNotifyAll(_ message: UInt32, _ flags: UInt32) -> Int32 { result { () throws(MacError) in try send(message, flags, to: nil) } }
#endif
