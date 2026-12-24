import Foundation
import DiskArbitrationPrivate

// The sessions and disks that the functions give out are Objective-C objects of the classes here, which Core
// Foundation asks for their type.

@_silgen_name("_CFRuntimeRegisterClass")
private func registerRuntimeClass(_ record: UnsafeRawPointer) -> CFTypeID

/// A Core Foundation type with a name.
///
/// Apple's SDK has no header for the registration. The record is as the portable Core Foundation lays it out: a
/// version, a name, and functions, none of which is called for an Objective-C object. The runtime keeps it for good.
private func makeType(_ name: StaticString) -> CFTypeID {
    let record = UnsafeMutableRawPointer.allocate(byteCount: 12 * 8, alignment: 8)
    record.initializeMemory(as: UInt.self, repeating: 0, count: 12)
    record.storeBytes(of: UnsafeRawPointer(name.utf8Start), toByteOffset: 8, as: UnsafeRawPointer.self)
    return registerRuntimeClass(record)
}

enum ObjectType {
    static let session = makeType("DASession"), disk = makeType("DADisk")
}

/// What a DASessionRef points to: where callbacks are delivered, and which are registered.
final class Session: NSObject, @unchecked Sendable {
    private let lock = NSRecursiveLock()
    private var queue: DispatchQueue?
    private var runLoops: [(loop: CFRunLoop, mode: CFRunLoopMode)] = []
    private var waiting: [() -> Void] = []
    private var registry = Registry()

    @objc(_cfTypeID) func coreFoundationType() -> CFTypeID { ObjectType.session }

    private func locked<Result>(_ body: () -> Result) -> Result {
        lock.lock()
        defer { lock.unlock() }
        return body()
    }

    // MARK: Delivery

    /// Calls something where the session is scheduled, or keeps it until the session is scheduled somewhere.
    func deliver(_ work: @escaping () -> Void) {
        locked {
            waiting.append(work)
            flush()
        }
    }

    private func flush() {
        guard !waiting.isEmpty else { return }
        let work = waiting
        if let queue {
            waiting = []
            queue.async { work.forEach { $0() } }
        } else if let place = runLoops.first {
            waiting = []
            CFRunLoopPerformBlock(place.loop, place.mode.rawValue) { work.forEach { $0() } }
            CFRunLoopWakeUp(place.loop)
        }
    }

    func schedule(_ loop: CFRunLoop, _ mode: CFRunLoopMode) {
        locked {
            if !runLoops.contains(where: { $0.loop === loop && $0.mode == mode }) { runLoops.append((loop, mode)) }
            flush()
        }
    }

    func unschedule(_ loop: CFRunLoop, _ mode: CFRunLoopMode) {
        locked { runLoops.removeAll { $0.loop === loop && $0.mode == mode } }
    }

    func setQueue(_ newQueue: DispatchQueue?) {
        locked {
            queue = newQueue
            flush()
        }
    }

    // MARK: Callbacks

    private typealias DiskCallback = @convention(c) (Unmanaged<Disk>, UnsafeMutableRawPointer?) -> Void

    /// Registers a callback. One for disks that appear, or a peek, is told of every disk there is that fits.
    func register(_ registration: Registration) {
        let disks: [Disk] = locked {
            guard registry.register(registration), registration.kind == .appeared || registration.kind == .peek else { return [] }
            let table = currentMounts()
            return table.disks.filter { matches(table.description(of: .named($0)), registration.pattern) }
                .map { Disk(session: self, identity: .named($0)) }
        }
        for disk in disks {
            deliver { [weak self] in
                // A callback that was taken out meanwhile is not called.
                guard let self, self.locked({ self.registry.registrations.contains(registration) }) else { return }
                let function = unsafeBitCast(UnsafeRawPointer(bitPattern: registration.function), to: DiskCallback.self)
                function(Unmanaged.passUnretained(disk), UnsafeMutableRawPointer(bitPattern: registration.context))
            }
        }
    }

    func unregister(function: UnsafeRawPointer, context: UnsafeMutableRawPointer?, approvals: Bool) {
        locked { registry.unregister(function: UInt(bitPattern: function), context: UInt(bitPattern: context), approvals: approvals) }
    }
}

/// What a DADiskRef points to: which disk it means, for a session.
final class Disk: NSObject, @unchecked Sendable {
    let session: Session
    let identity: DiskIdentity
    /// The BSD name as C text, which the disk keeps for as long as it lives.
    private(set) lazy var nameText: UnsafeMutablePointer<CChar>? = {
        guard case .named(let name) = identity else { return nil }
        return strdup(name.text)
    }()

    init(session: Session, identity: DiskIdentity) {
        self.session = session
        self.identity = identity
    }

    deinit { free(nameText) }

    @objc(_cfTypeID) func coreFoundationType() -> CFTypeID { ObjectType.disk }

    // Two references to one disk are equal, whichever way they were made.
    override func isEqual(_ object: Any?) -> Bool { (object as? Disk)?.identity == identity }
    override var hash: Int { identity.hashValue }

    override var description: String {
        let address = String(UInt(bitPattern: Unmanaged.passUnretained(self).toOpaque()), radix: 16)
        switch identity {
        case .named(let name): return "<DADisk 0x\(address)>{id = \(name.devicePath)}"
        case .mounted(let path): return "<DADisk 0x\(address)>{id = \(path)}"
        }
    }
}

/// What every reference to a disk shares in this process: who has claimed it, and its options.
final class DiskStates: @unchecked Sendable {
    static let shared = DiskStates()

    struct Claim {
        var release: UnsafeRawPointer?
        var context: UnsafeMutableRawPointer?
    }

    private let lock = NSLock()
    private var claims: [DiskIdentity: Claim] = [:]
    private var options: [DiskIdentity: UInt32] = [:]

    func claim(of identity: DiskIdentity) -> Claim? { lock.withLock { claims[identity] } }
    func setClaim(_ claim: Claim?, of identity: DiskIdentity) { lock.withLock { claims[identity] = claim } }
    func options(of identity: DiskIdentity) -> UInt32 { lock.withLock { options[identity] ?? 0 } }

    func setOptions(_ bits: UInt32, _ value: Bool, of identity: DiskIdentity) {
        lock.withLock { options[identity] = value ? (options[identity] ?? 0) | bits : (options[identity] ?? 0) & ~bits }
    }
}
