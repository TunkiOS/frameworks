import Foundation
import IOKitPrivate

/// A run loop source that does what it was given, on the run loops it is in or on a queue instead.
final class EventSource {
    private(set) var source: CFRunLoopSource!
    private let lock = NSLock()
    private var pending: [() -> Void] = [], runLoops: [CFRunLoop] = [], queue: DispatchQueue?

    init() {
        // The source doesn't keep this object: whoever gives the source out does.
        var context = CFRunLoopSourceContext()
        context.info = Unmanaged.passUnretained(self).toOpaque()
        context.schedule = { info, runLoop, _ in Unmanaged<EventSource>.fromOpaque(info!).takeUnretainedValue().join(runLoop!) }
        context.cancel = { info, runLoop, _ in Unmanaged<EventSource>.fromOpaque(info!).takeUnretainedValue().leave(runLoop!) }
        context.perform = { Unmanaged<EventSource>.fromOpaque($0!).takeUnretainedValue().drain() }
        source = CFRunLoopSourceCreate(nil, 0, &context)
    }

    private func join(_ runLoop: CFRunLoop) { lock.withLock { runLoops.append(runLoop) } }
    private func leave(_ runLoop: CFRunLoop) { lock.withLock { if let index = runLoops.firstIndex(where: { $0 === runLoop }) { runLoops.remove(at: index) } } }

    /// Does things on a queue from now on, beginning with what has waited.
    func use(_ queue: DispatchQueue?) {
        lock.withLock { self.queue = queue }
        queue?.async { self.drain() }
    }

    func post(_ body: @escaping () -> Void) {
        let (queue, runLoops) = lock.withLock {
            pending.append(body)
            return (self.queue, self.runLoops)
        }
        if let queue { return queue.async { self.drain() } }
        CFRunLoopSourceSignal(source)
        for runLoop in runLoops { CFRunLoopWakeUp(runLoop) }
    }

    private func drain() {
        while let body = lock.withLock({ pending.isEmpty ? nil : pending.removeFirst() }) { body() }
    }

    /// Ends the source, and forgets what has waited.
    func end() {
        lock.withLock { pending = [] }
        CFRunLoopSourceInvalidate(source)
    }
}

/// What notifications come through.
final class NotificationPort {
    let events = EventSource()
    /// Nothing is sent to it: it is there for programs that ask for one.
    lazy var port: mach_port_t = {
        var port = mach_port_t()
        return mach_port_allocate(mach_task_self_, MACH_PORT_RIGHT_RECEIVE, &port) == kernSuccess ? port : 0
    }()
    private var hasPort = false

    static func object(_ reference: IONotificationPortRef?) -> NotificationPort? { reference.map { Unmanaged<NotificationPort>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() } }
    var reference: IONotificationPortRef { OpaquePointer(Unmanaged.passRetained(self).toOpaque()) }

    func givePort() -> mach_port_t {
        hasPort = true
        return port
    }
    deinit { if hasPort, port != 0 { mach_port_mod_refs(mach_task_self_, port, MACH_PORT_RIGHT_RECEIVE, -1) } }
}

@_cdecl("IONotificationPortCreate") @implementation
public func IONotificationPortCreate(_ mainPort: mach_port_t) -> IONotificationPortRef! { NotificationPort().reference }

@_cdecl("IONotificationPortDestroy") @implementation
public func IONotificationPortDestroy(_ notify: IONotificationPortRef!) {
    guard let notify else { return }
    let port = Unmanaged<NotificationPort>.fromOpaque(UnsafeRawPointer(notify)).takeRetainedValue()
    port.events.end()
}

@_cdecl("IONotificationPortGetRunLoopSource") @implementation
public func IONotificationPortGetRunLoopSource(_ notify: IONotificationPortRef!) -> Unmanaged<CFRunLoopSource>! {
    NotificationPort.object(notify).map { .passUnretained($0.events.source) }
}

@_cdecl("IONotificationPortGetMachPort") @implementation
public func IONotificationPortGetMachPort(_ notify: IONotificationPortRef!) -> mach_port_t { NotificationPort.object(notify)?.givePort() ?? 0 }

@_cdecl("IONotificationPortSetDispatchQueue") @implementation
public func IONotificationPortSetDispatchQueue(_ notify: IONotificationPortRef!, _ queue: dispatch_queue_t!) { NotificationPort.object(notify)?.events.use(queue) }

@_cdecl("IONotificationPortSetImportanceReceiver") @implementation
public func IONotificationPortSetImportanceReceiver(_ notify: IONotificationPortRef!) -> kern_return_t { kernSuccess }

@_cdecl("IODispatchCalloutFromMessage") @implementation
public func IODispatchCalloutFromMessage(_ unused: UnsafeMutableRawPointer!, _ msg: UnsafeMutablePointer<mach_msg_header_t>!, _ reference: UnsafeMutableRawPointer!) {
    // No notification comes as a message.
}

@_cdecl("IOCreateReceivePort") @implementation
public func IOCreateReceivePort(_ msgType: UInt32, _ recvPort: UnsafeMutablePointer<mach_port_t>!) -> kern_return_t {
    // The two kinds of messages there are: of a service, and of a call that has completed.
    guard msgType == 53 || msgType == 57 else { return badArgument }
    return mach_port_allocate(mach_task_self_, MACH_PORT_RIGHT_RECEIVE, recvPort)
}

// MARK: Services that come and go

extension ServiceNotification: ServiceWatcher {
    func serviceCame(_ entry: RegistryEntry, in system: System) { note(entry, terminated: false, in: system.registry) }
    func serviceGoes(_ entry: RegistryEntry, in system: System) { note(entry, terminated: true, in: system.registry) }
}

@_cdecl("IOServiceAddMatchingNotification")
public func addMatchingNotification(_ notifyPort: IONotificationPortRef?, _ notificationType: UnsafePointer<CChar>?, _ matching: Unmanaged<CFDictionary>?,
                                    _ callback: IOServiceMatchingCallback?, _ refCon: UnsafeMutableRawPointer?,
                                    _ notification: UnsafeMutablePointer<io_iterator_t>) -> kern_return_t {
    // The function takes the dictionary over, also when it fails.
    guard let matching = matching?.takeRetainedValue() else { return badArgument }
    guard let event = ServiceEvent(rawValue: text(notificationType)) else { return unsupported }
    guard let events = NotificationPort.object(notifyPort)?.events else { return badArgument }
    Platform.start()
    System.use { system in
        var name: io_iterator_t = 0
        let watcher = ServiceNotification(registry: system.registry, event: event, query: [String: RegistryValue](matching as NSDictionary)) {
            let iterator = name
            events.post {
                // The program may have let go of the iterator in the meantime.
                if System.use({ $0.names.object(iterator) }) != nil { callback?(refCon, iterator) }
            }
        }
        name = system.name(watcher)
        system.watch(watcher)
        notification.pointee = name
    }
    return kernSuccess
}

@_cdecl("IOServiceAddNotification")
public func addNotification(_ mainPort: mach_port_t, _ notificationType: UnsafePointer<CChar>?, _ matching: CFDictionary?, _ wakePort: mach_port_t, _ reference: UInt,
                            _ notification: UnsafeMutablePointer<io_iterator_t>?) -> kern_return_t { unsupported }

/// A program's interest in what happens to one service.
final class InterestNotification: ServiceWatcher, NamedObject {
    private static let isTerminated: UInt32 = 0xE000_0010
    var className: String { "IOServiceMessageUserNotification" }
    private weak var service: RegistryEntry?
    private let events: EventSource, tell: (UInt32, UInt32, Int) -> Void
    /// - Parameter tell: Is given the service, the message and what comes with it.
    init(service: RegistryEntry, events: EventSource, tell: @escaping (UInt32, UInt32, Int) -> Void) { (self.service, self.events, self.tell) = (service, events, tell) }

    /// Sends a message about the service, on the port's side.
    func send(_ message: UInt32, argument: Int = 0) {
        guard let service else { return }
        events.post { [weak self] in
            guard let self else { return }
            let name = System.use { $0.name(service) }
            tell(name, message, argument)
            IOObjectRelease(name)
        }
    }

    func serviceCame(_ entry: RegistryEntry, in system: System) {}
    func serviceGoes(_ entry: RegistryEntry, in system: System) { if entry === service { send(Self.isTerminated) } }
}

private let interests: Set<String> = ["IOGeneralInterest", "IOBusyInterest", "IOAppPowerStateInterest", "IOPriorityPowerStateInterest", "IOConsoleSecurityInterest"]

@_cdecl("IOServiceAddInterestNotification") @implementation
public func IOServiceAddInterestNotification(_ notifyPort: IONotificationPortRef!, _ service: io_service_t, _ interestType: UnsafePointer<CChar>!,
                                             _ callback: IOServiceInterestCallback!, _ refCon: UnsafeMutableRawPointer!,
                                             _ notification: UnsafeMutablePointer<io_object_t>!) -> kern_return_t {
    withEntry(service) { entry, system in
        guard interests.contains(text(interestType)) else { return unsupported }
        guard let events = NotificationPort.object(notifyPort)?.events, entry.isService else { return badArgument }
        let watcher = InterestNotification(service: entry, events: events) { callback(refCon, $0, $1, UnsafeMutableRawPointer(bitPattern: $2)) }
        system.watch(watcher)
        notification.pointee = system.name(watcher)
        return kernSuccess
    }
}

@_cdecl("OSGetNotificationFromMessage") @implementation
public func OSGetNotificationFromMessage(_ msg: UnsafeMutablePointer<mach_msg_header_t>!, _ index: UInt32, _ type: UnsafeMutablePointer<UInt32>!,
                                         _ reference: UnsafeMutablePointer<UInt>!, _ content: UnsafeMutablePointer<UnsafeMutableRawPointer?>!,
                                         _ size: UnsafeMutablePointer<vm_size_t>!) -> kern_return_t { badArgument }
