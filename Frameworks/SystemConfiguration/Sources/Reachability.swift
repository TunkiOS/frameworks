import Foundation
import SystemConfigurationPrivate

/// The object behind an `SCNetworkReachabilityRef`.
final class ReachabilityObject: ConfigurationObject, NetworkObserver {
    typealias Callback = @convention(c) (UnsafeRawPointer, UInt32, UnsafeMutableRawPointer?) -> Void
    override class var type: CFTypeID { ObjectType.reachability }

    private let target: ReachabilityTarget
    private let lock = NSRecursiveLock(), schedule = Schedule()
    private var callback: Callback?, context: ProgramContext?, last: Reachability?
    /// The object itself while it is scheduled, so that a program needn't keep it.
    private var kept: ReachabilityObject?

    init(_ target: ReachabilityTarget) { self.target = target }
    deinit { NetworkWatcher.shared.remove(self) }

    func flags() -> Reachability { NetworkReader.current().reachability(of: target) }
    func setCallback(_ callback: Callback?, _ context: UnsafeRawPointer?) {
        lock.withLock {
            self.context = nil
            (self.callback, self.context) = (callback, callback == nil ? nil : ProgramContext(context))
        }
    }

    func change(_ body: (Schedule) throws -> Void) -> Bool {
        let was = lock.withLock { schedule.isActive }
        guard succeeds({ try lock.withLock { try body(schedule) } }) else { return false }
        let `is` = lock.withLock { schedule.isActive }
        if `is`, !was {
            lock.withLock { (last, kept) = (flags(), self) }
            NetworkWatcher.shared.add(self)
            // QUIRK: a program that waits for a name is told once the name has been found, but one that waits for an address only hears of
            // changes, as macOS 27.0 does; Tests/main.m, "first callback".
            if target.needsResolving { tell() }
        } else if was, !`is` {
            NetworkWatcher.shared.remove(self)
            lock.withLock { kept = nil }
        }
        return true
    }

    func networkChanged(_ network: NetworkState, keys: [String]) {
        let flags = network.reachability(of: target)
        let isNew = lock.withLock {
            defer { last = flags }
            return last != flags
        }
        if isNew { tell() }
    }

    private func tell() {
        lock.withLock {
            schedule.perform { [weak self] in
                guard let self, let (callback, context, flags) = lock.withLock({ () -> (Callback, ProgramContext?, Reachability)? in
                    guard self.schedule.isActive, let callback = self.callback, let last = self.last else { return nil }
                    return (callback, self.context, last)
                }) else { return }
                withExtendedLifetime(context) { callback(Unmanaged.passUnretained(self).toOpaque(), flags.rawValue, context?.info) }
            }
        }
    }

    override var description: String { "<SCNetworkReachability \(Unmanaged.passUnretained(self).toOpaque())> {\(target)}" }
}

/// The address in a structure whose length is in its first byte.
private func address(_ pointer: UnsafeRawPointer?) throws -> IPAddress {
    guard let pointer, let found = SocketAddress(Array(UnsafeRawBufferPointer(start: pointer, count: max(Int(pointer.load(as: UInt8.self)), 2)))) else {
        throw Failure(.invalidArgument)
    }
    return found.address
}

private func target(_ name: UnsafePointer<CChar>?) throws -> ReachabilityTarget {
    guard let target = name.flatMap({ ReachabilityTarget(name: String(cString: $0)) }) else { throw Failure(.invalidArgument) }
    return target
}

@_cdecl("SCNetworkReachabilityCreateWithAddress")
public func reachability(allocator: CFAllocator?, address pointer: UnsafeRawPointer?) -> Unmanaged<AnyObject>? {
    owned(attempt { ReachabilityObject(.address(try address(pointer))) })
}

@_cdecl("SCNetworkReachabilityCreateWithAddressPair")
public func reachability(allocator: CFAllocator?, local: UnsafeRawPointer?, remote: UnsafeRawPointer?) -> Unmanaged<AnyObject>? {
    owned(attempt {
        guard let target = ReachabilityTarget(local: try local.map(address), remote: try remote.map(address)) else { throw Failure(.invalidArgument) }
        return ReachabilityObject(target)
    })
}

@_cdecl("SCNetworkReachabilityCreateWithName")
public func reachability(allocator: CFAllocator?, name: UnsafePointer<CChar>?) -> Unmanaged<AnyObject>? {
    owned(attempt { ReachabilityObject(try target(name)) })
}

@_cdecl("SCNetworkReachabilityGetFlags")
public func reachabilityFlags(_ target: AnyObject?, _ flags: UnsafeMutablePointer<UInt32>?) -> Bool {
    succeeds {
        guard let target = target as? ReachabilityObject else { throw Failure(.invalidArgument) }
        flags?.pointee = target.flags().rawValue
    }
}

@_cdecl("SCNetworkReachabilitySetCallback")
public func reachabilitySetCallback(_ target: AnyObject?, _ callback: (@convention(c) (UnsafeRawPointer, UInt32, UnsafeMutableRawPointer?) -> Void)?, _ context: UnsafeRawPointer?) -> Bool {
    succeeds {
        guard let target = target as? ReachabilityObject else { throw Failure(.invalidArgument) }
        target.setCallback(callback, context)
    }
}

private func change(_ target: AnyObject?, _ body: (Schedule) throws -> Void) -> Bool {
    guard let target = target as? ReachabilityObject else { return succeeds { throw Failure(.invalidArgument) } }
    return target.change(body)
}

@_cdecl("SCNetworkReachabilityScheduleWithRunLoop")
public func reachabilitySchedule(_ target: AnyObject?, _ loop: CFRunLoop, _ mode: CFString) -> Bool { change(target) { try $0.add(loop, mode) } }

@_cdecl("SCNetworkReachabilityUnscheduleFromRunLoop")
public func reachabilityUnschedule(_ target: AnyObject?, _ loop: CFRunLoop, _ mode: CFString) -> Bool { change(target) { try $0.remove(loop, mode) } }

@_cdecl("SCNetworkReachabilitySetDispatchQueue")
public func reachabilitySetQueue(_ target: AnyObject?, _ queue: DispatchQueue?) -> Bool { change(target) { try $0.use(queue) } }

@_cdecl("SCNetworkCheckReachabilityByAddress")
public func checkReachability(address pointer: UnsafeRawPointer?, length: socklen_t, _ flags: UnsafeMutablePointer<UInt32>?) -> Bool {
    succeeds { flags?.pointee = NetworkReader.current().reachability(of: .address(try address(length < 2 ? nil : pointer))).rawValue }
}

@_cdecl("SCNetworkCheckReachabilityByName")
public func checkReachability(name: UnsafePointer<CChar>?, _ flags: UnsafeMutablePointer<UInt32>?) -> Bool {
    succeeds { flags?.pointee = NetworkReader.current().reachability(of: try target(name)).rawValue }
}
