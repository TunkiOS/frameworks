import Foundation
import SystemConfigurationPrivate

/// A program's session with the dynamic store: the object behind an `SCDynamicStoreRef`.
final class DynamicStore: ConfigurationObject, NetworkObserver {
    typealias Callback = @convention(c) (UnsafeRawPointer, UnsafeRawPointer, UnsafeMutableRawPointer?) -> Void
    override class var type: CFTypeID { ObjectType.store }

    private let name: String, callback: Callback?, context: ProgramContext
    private let lock = NSRecursiveLock()
    private var watch = KeyWatch(), queue: DispatchQueue?, runLoops: [CFRunLoop] = []
    // The source keeps this object, and not the other way around.
    private weak var source: CFRunLoopSource?
    private var hadSource = false

    init(name: String, callback: Callback?, context: UnsafeRawPointer?) {
        (self.name, self.callback, self.context) = (name, callback, ProgramContext(context))
    }
    deinit { NetworkWatcher.shared.remove(self) }

    func watch(_ keys: [String], patterns: [String]) throws {
        try lock.withLock { try watch.watch(keys, patterns: patterns) }
        NetworkWatcher.shared.add(self)
    }
    func takeChanges() -> [String] { lock.withLock { watch.take() } }

    func networkChanged(_ network: NetworkState, keys: [String]) {
        lock.withLock {
            guard watch.note(keys) else { return }
            // The session stays for as long as the queue has something to do for it.
            if let queue { return queue.async { self.tell() } }
            guard let source else { return }
            CFRunLoopSourceSignal(source)
            for loop in runLoops { CFRunLoopWakeUp(loop) }
        }
    }

    private func tell() {
        let changes = takeChanges()
        guard !changes.isEmpty, let callback else { return }
        withExtendedLifetime(changes as NSArray) { callback(Unmanaged.passUnretained(self).toOpaque(), Unmanaged.passUnretained($0).toOpaque(), context.info) }
    }

    private static func from(_ info: UnsafeMutableRawPointer?) -> DynamicStore { Unmanaged<DynamicStore>.fromOpaque(info!).takeUnretainedValue() }

    /// The session's one source, which is made with the order that is asked for first.
    func makeSource(order: CFIndex) throws -> CFRunLoopSource {
        try lock.withLock {
            guard queue == nil else { throw Failure(.notifierActive) }
            if let source, CFRunLoopSourceIsValid(source) { return source }
            var context = CFRunLoopSourceContext()
            context.info = Unmanaged.passUnretained(self).toOpaque()
            context.retain = { UnsafeRawPointer(Unmanaged<DynamicStore>.fromOpaque($0!).retain().toOpaque()) }
            context.release = { Unmanaged<DynamicStore>.fromOpaque($0!).release() }
            context.schedule = { info, loop, _ in
                let session = DynamicStore.from(info)
                session.lock.withLock { session.runLoops.append(loop!) }
            }
            context.cancel = { info, loop, _ in
                let session = DynamicStore.from(info)
                session.lock.withLock { if let index = session.runLoops.firstIndex(where: { $0 === loop }) { session.runLoops.remove(at: index) } }
            }
            context.perform = { DynamicStore.from($0).tell() }
            let made = CFRunLoopSourceCreate(nil, order, &context)!
            (source, hadSource) = (made, true)
            return made
        }
    }

    /// Calls the program on a queue from now on, or no more.
    func use(_ queue: DispatchQueue?) throws {
        try lock.withLock {
            guard queue != nil else {
                guard self.queue != nil else { throw Failure(.invalidArgument) }
                return self.queue = nil
            }
            // QUIRK: a session that has had a source never takes a queue, even when the source is invalid, as on macOS 27.0; Tests/main.m, "source".
            guard !hadSource, self.queue == nil else { throw Failure(.notifierActive) }
            self.queue = queue
        }
    }

    override var description: String { "<SCDynamicStore \(Unmanaged.passUnretained(self).toOpaque())> {name = \(name)}" }
}

/// What the store has now. A program can read it without a session, but not with something that isn't one.
private func contents(_ store: AnyObject?) throws -> StoreDictionary {
    guard store == nil || store is DynamicStore else { throw Failure(.noStoreSession) }
    return NetworkReader.contents(NetworkReader.current())
}
private func value(_ store: AnyObject?, _ key: String) throws -> StoreValue {
    guard let value = try contents(store)[key] else { throw Failure(.noKey) }
    return value
}
private func session(_ store: AnyObject?) throws -> DynamicStore {
    guard let store = store as? DynamicStore else { throw Failure(.noStoreSession) }
    return store
}

@_cdecl("SCDynamicStoreCreate")
public func storeCreate(_ allocator: CFAllocator?, _ name: CFString?, _ callback: (@convention(c) (UnsafeRawPointer, UnsafeRawPointer, UnsafeMutableRawPointer?) -> Void)?, _ context: UnsafeRawPointer?) -> Unmanaged<AnyObject>? {
    owned(DynamicStore(name: name as String? ?? "", callback: callback, context: context))
}

@_cdecl("SCDynamicStoreCreateWithOptions")
public func storeCreate(_ allocator: CFAllocator?, _ name: CFString?, _ options: CFDictionary?, _ callback: (@convention(c) (UnsafeRawPointer, UnsafeRawPointer, UnsafeMutableRawPointer?) -> Void)?, _ context: UnsafeRawPointer?) -> Unmanaged<AnyObject>? {
    storeCreate(allocator, name, callback, context)
}

@_cdecl("SCDynamicStoreCreateRunLoopSource")
public func storeCreateSource(_ allocator: CFAllocator?, _ store: AnyObject?, _ order: CFIndex) -> Unmanaged<AnyObject>? { owned(attempt { try session(store).makeSource(order: order) }) }

@_cdecl("SCDynamicStoreSetDispatchQueue")
public func storeSetQueue(_ store: AnyObject?, _ queue: DispatchQueue?) -> Bool { succeeds { try session(store).use(queue) } }

// MARK: Reading

@_cdecl("SCDynamicStoreCopyValue")
public func storeCopyValue(_ store: AnyObject?, _ key: AnyObject?) -> Unmanaged<AnyObject>? {
    owned(attempt {
        guard let key = key as? String else { throw Failure(.failed) }
        return try value(store, key).object
    })
}

@_cdecl("SCDynamicStoreCopyKeyList")
public func storeCopyKeys(_ store: AnyObject?, _ pattern: AnyObject?) -> Unmanaged<AnyObject>? {
    owned(attempt {
        guard let pattern = (pattern as? String).flatMap(KeyPattern.init) else { throw Failure(.failed) }
        return try contents(store).keys.filter(pattern.matches).sorted() as NSArray
    })
}

@_cdecl("SCDynamicStoreCopyMultiple")
public func storeCopyValues(_ store: AnyObject?, _ keys: CFArray?, _ patterns: CFArray?) -> Unmanaged<AnyObject>? {
    owned(attempt {
        // What isn't a key or a pattern finds nothing.
        let wanted = Set((keys as NSArray? ?? []).compactMap { $0 as? String }), patterns = (patterns as NSArray? ?? []).compactMap { ($0 as? String).flatMap(KeyPattern.init) }
        return try contents(store).filter { key, _ in wanted.contains(key) || patterns.contains { $0.matches(key) } }.object
    })
}

@_cdecl("SCDynamicStoreSetNotificationKeys")
public func storeSetNotificationKeys(_ store: AnyObject?, _ keys: CFArray?, _ patterns: CFArray?) -> Bool {
    succeeds {
        let store = try session(store)
        func strings(_ array: CFArray?) throws -> [String] {
            guard let array else { return [] }
            guard let strings = array as NSArray as? [String] else { throw Failure(.invalidArgument) }
            return strings
        }
        try store.watch(strings(keys), patterns: strings(patterns))
    }
}

@_cdecl("SCDynamicStoreCopyNotifiedKeys")
public func storeCopyNotifiedKeys(_ store: AnyObject?) -> Unmanaged<AnyObject>? { owned(attempt { try session(store).takeChanges() as NSArray }) }

// MARK: Writing, which is for the system only

private func refuse(_ store: AnyObject?, _ key: AnyObject?, _ value: AnyObject? = NSString()) -> Bool {
    succeeds {
        _ = try session(store)
        guard key is NSString, let value, isPropertyList(value) else { throw Failure(.failed) }
        throw Failure(.accessError)
    }
}
@_cdecl("SCDynamicStoreAddValue") public func storeAdd(_ store: AnyObject?, _ key: AnyObject?, _ value: AnyObject?) -> Bool { refuse(store, key, value) }
@_cdecl("SCDynamicStoreAddTemporaryValue") public func storeAddTemporary(_ store: AnyObject?, _ key: AnyObject?, _ value: AnyObject?) -> Bool { refuse(store, key, value) }
@_cdecl("SCDynamicStoreSetValue") public func storeSet(_ store: AnyObject?, _ key: AnyObject?, _ value: AnyObject?) -> Bool { refuse(store, key, value) }
@_cdecl("SCDynamicStoreRemoveValue") public func storeRemove(_ store: AnyObject?, _ key: AnyObject?) -> Bool { refuse(store, key) }
@_cdecl("SCDynamicStoreNotifyValue") public func storeNotify(_ store: AnyObject?, _ key: AnyObject?) -> Bool { refuse(store, key) }

@_cdecl("SCDynamicStoreSetMultiple")
public func storeSetMultiple(_ store: AnyObject?, _ values: CFDictionary?, _ removed: CFArray?, _ notified: CFArray?) -> Bool {
    succeeds {
        _ = try session(store)
        let count = (values as NSDictionary?)?.count ?? 0, others = ((removed as NSArray?)?.count ?? 0) + ((notified as NSArray?)?.count ?? 0)
        if count + others > 0 { throw Failure(.accessError) }
    }
}

// MARK: Particular values

private func copyString(_ store: AnyObject?, _ key: String, _ name: String) -> Unmanaged<AnyObject>? {
    owned(attempt {
        guard let value = try value(store, key).dictionary?[name]?.string else { throw Failure(.noKey) }
        return value as NSString
    })
}

@_cdecl("SCDynamicStoreCopyComputerName")
public func storeCopyComputerName(_ store: AnyObject?, _ encoding: UnsafeMutablePointer<UInt32>?) -> Unmanaged<AnyObject>? {
    encoding?.pointee = (attempt { try value(store, StoreKey.computerName) }?.dictionary?["ComputerNameEncoding"]?.integer).map(UInt32.init(truncatingIfNeeded:)) ?? 0
    return copyString(store, StoreKey.computerName, "ComputerName")
}

@_cdecl("SCDynamicStoreCopyLocalHostName")
public func storeCopyLocalHostName(_ store: AnyObject?) -> Unmanaged<AnyObject>? { copyString(store, StoreKey.hostNames, "LocalHostName") }

@_cdecl("SCDynamicStoreCopyLocation")
public func storeCopyLocation(_ store: AnyObject?) -> Unmanaged<AnyObject>? { copyString(store, StoreKey.setup, "CurrentSet") }

@_cdecl("SCDynamicStoreCopyConsoleUser")
public func storeCopyConsoleUser(_ store: AnyObject?, _ user: UnsafeMutablePointer<uid_t>?, _ group: UnsafeMutablePointer<gid_t>?) -> Unmanaged<AnyObject>? {
    if let entry = attempt({ try value(store, StoreKey.consoleUser) })?.dictionary {
        user?.pointee = uid_t(truncatingIfNeeded: entry["UID"]?.integer ?? 0)
        group?.pointee = gid_t(truncatingIfNeeded: entry["GID"]?.integer ?? 0)
    }
    return copyString(store, StoreKey.consoleUser, "Name")
}

@_cdecl("SCDynamicStoreCopyProxies")
public func storeCopyProxies(_ store: AnyObject?) -> Unmanaged<AnyObject>? { owned(attempt { try value(store, StoreKey.proxies).object }) }

// MARK: Leases

@_cdecl("SCDynamicStoreCopyDHCPInfo")
public func storeCopyLease(_ store: AnyObject?, _ service: CFString?) -> Unmanaged<AnyObject>? {
    owned(attempt {
        let contents = try contents(store)
        let primary = contents[StoreKey.global(StoreKey.state, "IPv4")]?.dictionary?["PrimaryService"]?.string
        guard let service = service as String? ?? primary, let lease = contents[StoreKey.service(StoreKey.state, service, "DHCP")] else { throw Failure(.noKey) }
        return lease.object
    })
}

@_cdecl("DHCPInfoGetOptionData")
public func leaseOption(_ lease: NSDictionary, _ code: UInt8) -> Unmanaged<AnyObject>? { borrowed(lease["Option_\(code)"] as AnyObject?) }
@_cdecl("DHCPInfoGetLeaseStartTime")
public func leaseStart(_ lease: NSDictionary) -> Unmanaged<AnyObject>? { borrowed(lease["LeaseStartTime"] as AnyObject?) }
@_cdecl("DHCPInfoGetLeaseExpirationTime")
public func leaseEnd(_ lease: NSDictionary) -> Unmanaged<AnyObject>? { borrowed(lease["LeaseExpirationTime"] as AnyObject?) }
