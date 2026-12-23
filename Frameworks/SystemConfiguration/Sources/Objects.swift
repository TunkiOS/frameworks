import Foundation
import SystemConfigurationPrivate

// The references that the functions give out are Objective-C objects of the classes here, which Core Foundation asks for their type.
//
// Most of the functions are not available on every platform the framework is built for, so that they can't be written as implementations
// of the headers' declarations. The tests call them through the headers.

@_silgen_name("_CFRuntimeRegisterClass")
private func registerRuntimeClass(_ record: UnsafeRawPointer) -> CFTypeID

/// A Core Foundation type with a name.
///
/// Apple's SDK has no header for the registration. The record is as the portable Core Foundation lays it out: a version, a name, and
/// functions, none of which is called for an Objective-C object. The runtime keeps it for good.
private func makeType(_ name: StaticString) -> CFTypeID {
    let record = UnsafeMutableRawPointer.allocate(byteCount: 12 * 8, alignment: 8)
    record.initializeMemory(as: UInt.self, repeating: 0, count: 12)
    record.storeBytes(of: UnsafeRawPointer(name.utf8Start), toByteOffset: 8, as: UnsafeRawPointer.self)
    return registerRuntimeClass(record)
}

enum ObjectType {
    static let store = makeType("SCDynamicStore"), preferences = makeType("SCPreferences"), reachability = makeType("SCNetworkReachability")
    static let interface = makeType("SCNetworkInterface"), set = makeType("SCNetworkSet"), service = makeType("SCNetworkService")
    static let networkProtocol = makeType("SCNetworkProtocol"), connection = makeType("SCNetworkConnection")
}

/// An object behind one of the references.
class ConfigurationObject: NSObject {
    class var type: CFTypeID { fatalError("A class of its own names its type.") }
    @objc(_cfTypeID) final func coreFoundationType() -> CFTypeID { Self.type }
}

@_cdecl("SCDynamicStoreGetTypeID") public func storeType() -> CFTypeID { ObjectType.store }
@_cdecl("SCPreferencesGetTypeID") public func preferencesType() -> CFTypeID { ObjectType.preferences }
@_cdecl("SCNetworkReachabilityGetTypeID") public func reachabilityType() -> CFTypeID { ObjectType.reachability }
@_cdecl("SCNetworkInterfaceGetTypeID") public func interfaceType() -> CFTypeID { ObjectType.interface }
@_cdecl("SCNetworkSetGetTypeID") public func setType() -> CFTypeID { ObjectType.set }
@_cdecl("SCNetworkServiceGetTypeID") public func serviceType() -> CFTypeID { ObjectType.service }
@_cdecl("SCNetworkProtocolGetTypeID") public func protocolType() -> CFTypeID { ObjectType.networkProtocol }
@_cdecl("SCNetworkConnectionGetTypeID") public func connectionType() -> CFTypeID { ObjectType.connection }

/// An object that the caller releases.
func owned(_ object: AnyObject?) -> Unmanaged<AnyObject>? { object.map(Unmanaged.passRetained) }
/// An object that the caller doesn't release: something else has to keep it.
func borrowed(_ object: AnyObject?) -> Unmanaged<AnyObject>? { object.map(Unmanaged.passUnretained) }

/// What a program wants its callbacks to be given, which it can count references to. The structures that say so are all laid out alike.
final class ProgramContext {
    private typealias Retain = @convention(c) (UnsafeRawPointer) -> UnsafeRawPointer
    private typealias Release = @convention(c) (UnsafeRawPointer) -> Void
    let info: UnsafeMutableRawPointer?
    private let release: Release?

    init(_ structure: UnsafeRawPointer?) {
        let info = structure?.load(fromByteOffset: 8, as: UnsafeMutableRawPointer?.self)
        if let info, let retain = structure?.load(fromByteOffset: 16, as: Retain?.self) {
            self.info = UnsafeMutableRawPointer(mutating: retain(info))
        } else {
            self.info = info
        }
        release = structure?.load(fromByteOffset: 24, as: Release?.self)
    }
    deinit { if let info { release?(info) } }
}

/// Where an object calls the program: on run loops, or on a queue, but not both.
final class Schedule {
    private var runLoops: [(loop: CFRunLoop, mode: CFString)] = []
    private(set) var queue: DispatchQueue?
    var isActive: Bool { queue != nil || !runLoops.isEmpty }

    func add(_ loop: CFRunLoop, _ mode: CFString) throws {
        guard queue == nil else { throw Failure(.invalidArgument) }
        runLoops.append((loop, mode))
    }
    // QUIRK: something that is on a run loop can be taken off another one, or another mode, and nothing happens then. The answer is only no
    // for something that is on none, as macOS 27.0 does; Tests/main.m, "unscheduling".
    func remove(_ loop: CFRunLoop, _ mode: CFString) throws {
        guard !runLoops.isEmpty else { throw Failure(.invalidArgument) }
        if let index = runLoops.firstIndex(where: { $0.loop === loop && CFEqual($0.mode, mode) }) { runLoops.remove(at: index) }
    }
    /// Uses a queue from now on, which needs something that is nowhere yet, or no queue any more.
    func use(_ queue: DispatchQueue?) throws {
        guard isActive == (queue == nil) else { throw Failure(.invalidArgument) }
        self.queue = queue
    }

    func perform(_ body: @escaping () -> Void) {
        if let queue { return queue.async(execute: body) }
        guard let (loop, mode) = runLoops.first else { return }
        CFRunLoopPerformBlock(loop, mode, body)
        CFRunLoopWakeUp(loop)
    }
}
