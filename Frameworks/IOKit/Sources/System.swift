import Darwin
import Foundation
import IOKitPrivate

// The codes of functions that fail, which the headers have as macros that Swift can't read.
let kernSuccess: kern_return_t = 0, kernInvalidName: kern_return_t = 15
/// What a function answers for an object there is none of.
let noSuchObject = kern_return_t(bitPattern: 0x1000_0003)
let generalError = kern_return_t(bitPattern: 0xE000_02BC), noResources = kern_return_t(bitPattern: 0xE000_02BE)
let noDevice = kern_return_t(bitPattern: 0xE000_02C0), badArgument = kern_return_t(bitPattern: 0xE000_02C2)
let notPrivileged = kern_return_t(bitPattern: 0xE000_02C1), unsupported = kern_return_t(bitPattern: 0xE000_02C7)
let notOpen = kern_return_t(bitPattern: 0xE000_02CD), notFound = kern_return_t(bitPattern: 0xE000_02F0)

// IOKit exists in the SDK for these, but not for every platform the framework is built for.
@_silgen_name("gethostuuid") private func hostIdentifier(_ identifier: UnsafeMutablePointer<UInt8>, _ wait: UnsafePointer<timespec>) -> Int32

private func systemText(_ name: String) -> String {
    var size = 0
    guard sysctlbyname(name, nil, &size, nil, 0) == 0, size > 0 else { return "" }
    var bytes = [CChar](repeating: 0, count: size + 1)
    guard sysctlbyname(name, &bytes, &size, nil, 0) == 0 else { return "" }
    return String(cString: bytes)
}

extension Machine {
    /// The one the program runs on.
    static func current() -> Machine {
        var bytes = [UInt8](repeating: 0, count: 16), wait = timespec()
        let identifier = hostIdentifier(&bytes, &wait) == 0 ? bytes.withUnsafeBytes { NSUUID(uuidBytes: $0.baseAddress!.assumingMemoryBound(to: UInt8.self)).uuidString } : ""
        var interfaces: [NetworkInterface] = [], first: UnsafeMutablePointer<ifaddrs>?
        if getifaddrs(&first) == 0 {
            for item in sequence(first: first, next: { $0?.pointee.ifa_next }) {
                guard let entry = item?.pointee, let address = entry.ifa_addr, address.pointee.sa_family == UInt8(AF_LINK) else { continue }
                let link = UnsafeRawPointer(address)
                let header = link.loadUnaligned(as: sockaddr_dl.self)
                // The address stands behind the name.
                let start = MemoryLayout<sockaddr_dl>.offset(of: \.sdl_data)! + Int(header.sdl_nlen)
                let hardware = (0..<Int(header.sdl_alen)).map { link.load(fromByteOffset: start + $0, as: UInt8.self) }
                let mtu = entry.ifa_data.map { Int($0.loadUnaligned(as: if_data.self).ifi_mtu) } ?? 0
                interfaces.append(NetworkInterface(name: String(cString: entry.ifa_name), address: hardware, flags: entry.ifa_flags, mtu: mtu))
            }
            freeifaddrs(first)
        }
        return Machine(model: systemText("hw.model"), identifier: identifier, kernel: systemText("kern.version"), build: systemText("kern.osversion"),
                       interfaces: interfaces)
    }
}

/// The registry, and what the program holds of it. Everything here is used with the lock held; callbacks of the program run without it.
final class System {
    static let shared = System()
    private let lock = NSRecursiveLock()

    let registry = Registry()
    let names = ObjectNames<AnyObject>()
    private struct Weak { weak var watcher: (any ServiceWatcher)? }
    private var watchers: [Weak] = []

    private init() { Machine.current().fill(registry) }

    /// Does something while nobody else uses the system.
    static func use<Result>(_ body: (System) -> Result) -> Result {
        shared.lock.lock()
        defer { shared.lock.unlock() }
        return body(shared)
    }

    func entry(_ name: UInt32) -> RegistryEntry? { names.object(name) as? RegistryEntry }
    /// A name for something found, or none for nothing.
    func name(_ object: AnyObject?) -> UInt32 { object.map(names.name(for:)) ?? 0 }

    func watch(_ watcher: any ServiceWatcher) {
        watchers.removeAll { $0.watcher == nil }
        watchers.append(Weak(watcher: watcher))
    }

    func add(_ entry: RegistryEntry) {
        guard let platform = registry.platform else { return }
        registry.add(entry, to: platform)
        for watcher in watchers { watcher.watcher?.serviceCame(entry, in: self) }
    }

    func remove(_ entry: RegistryEntry) {
        guard entry.isRegistered else { return }
        for watcher in watchers { watcher.watcher?.serviceGoes(entry, in: self) }
        registry.remove(entry)
    }
}

/// Something that is told of services that come and go.
protocol ServiceWatcher: AnyObject {
    func serviceCame(_ entry: RegistryEntry, in system: System)
    func serviceGoes(_ entry: RegistryEntry, in system: System)
}

/// Finds an entry and does something with it.
func withEntry(_ name: UInt32, _ body: (RegistryEntry, System) -> kern_return_t) -> kern_return_t {
    System.use { system in system.entry(name).map { body($0, system) } ?? noSuchObject }
}

// MARK: Property lists

extension RegistryValue {
    /// A property list object, if it is one of those the registry has.
    init?(_ object: AnyObject) {
        switch object {
        case let string as NSString: self = .string(string as String)
        case let data as NSData: self = .data(Array(data as Data))
        case let number as NSNumber:
            self = CFGetTypeID(number) == CFBooleanGetTypeID() ? .boolean(number.boolValue) : .integer(number.int64Value)
        case let array as NSArray: self = .array(array.compactMap { RegistryValue($0 as AnyObject) })
        case let dictionary as NSDictionary: self = .dictionary([String: RegistryValue](dictionary))
        default: return nil
        }
    }

    var object: NSObject {
        switch self {
        case .string(let value): value as NSString
        case .data(let value): Data(value) as NSData
        case .integer(let value): value as NSNumber
        case .boolean(let value): value as NSNumber
        case .array(let value): value.map(\.object) as NSArray
        case .dictionary(let value): value.mapValues(\.object) as NSDictionary
        }
    }
}

extension [String: RegistryValue] {
    /// What a dictionary has under strings, as far as the registry has such values.
    init(_ dictionary: NSDictionary) {
        self = [:]
        for (key, value) in dictionary { if let key = key as? String, let value = RegistryValue(value as AnyObject) { self[key] = value } }
    }
    var object: NSMutableDictionary { NSMutableDictionary(dictionary: mapValues(\.object)) }
}

/// An object that the caller releases.
func owned<Reference: AnyObject>(_ object: AnyObject) -> Unmanaged<Reference> { .passRetained(unsafeBitCast(object, to: Reference.self)) }
/// An object that the caller doesn't release.
func borrowed<Reference: AnyObject>(_ object: AnyObject) -> Unmanaged<Reference> { .passUnretained(unsafeBitCast(object, to: Reference.self)) }

func text(_ pointer: UnsafePointer<CChar>?) -> String { pointer.map { String(cString: $0) } ?? "" }

/// Writes a string with its terminator, cut to the size of the buffer.
func write(_ string: String, to buffer: UnsafeMutablePointer<CChar>, size: Int) { strlcpy(buffer, string, size) }
let nameSize = 128, pathSize = 512
