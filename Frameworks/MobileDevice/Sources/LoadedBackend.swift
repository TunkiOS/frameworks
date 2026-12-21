import Foundation

/// Opens libimobiledevice and libplist when first needed, so that a machine
/// without them only loses its devices. Each function is typed here from the
/// libraries' public headers. Used when the framework was built without them.
final class LoadedBackend: Backend {
    private typealias Handle = OpaquePointer
    private typealias Status = Int32

    /// The variables that name the libraries to open, in place of the usual names.
    static let libraryVariable = "MOBILEDEVICE_IMOBILEDEVICE_LIBRARY"
    static let plistVariable = "MOBILEDEVICE_PLIST_LIBRARY"

    private let core: UnsafeMutableRawPointer
    private let plist: UnsafeMutableRawPointer

    private static func open(_ names: [String], variable: String) -> UnsafeMutableRawPointer? {
        let environment = ProcessInfo.processInfo.environment
        if let path = environment[variable] { return dlopen(path, RTLD_NOW | RTLD_GLOBAL) }
        let folders = ["", "/opt/homebrew/lib/", "/usr/local/lib/", "/usr/lib/"]
        for folder in folders { for name in names { if let handle = dlopen(folder + name, RTLD_NOW | RTLD_GLOBAL) { return handle } } }
        return nil
    }

    private typealias EventCallback = @convention(c) (UnsafeRawPointer?, UnsafeMutableRawPointer?) -> Void
    private let eventSubscribe: @convention(c) (EventCallback?, UnsafeMutableRawPointer?) -> Status
    private let eventUnsubscribe: @convention(c) () -> Status
    private let newDevice: @convention(c) (UnsafeMutablePointer<Handle?>?, UnsafePointer<CChar>?, Int32) -> Status
    private let freeDevice: @convention(c) (Handle?) -> Status
    private let newClient: @convention(c) (Handle?, UnsafeMutablePointer<Handle?>?, UnsafePointer<CChar>?) -> Status
    private let newClientHandshake: @convention(c) (Handle?, UnsafeMutablePointer<Handle?>?, UnsafePointer<CChar>?) -> Status
    private let freeClient: @convention(c) (Handle?) -> Status
    private let valueGet: @convention(c) (Handle?, UnsafePointer<CChar>?, UnsafePointer<CChar>?, UnsafeMutablePointer<Handle?>?) -> Status
    private let valueSet: @convention(c) (Handle?, UnsafePointer<CChar>?, UnsafePointer<CChar>?, Handle?) -> Status
    private let valueRemove: @convention(c) (Handle?, UnsafePointer<CChar>?, UnsafePointer<CChar>?) -> Status
    private let pairValidate: @convention(c) (Handle?, Handle?) -> Status
    private let pairMake: @convention(c) (Handle?, Handle?) -> Status
    private let pairRemove: @convention(c) (Handle?, Handle?) -> Status
    private let serviceStart: @convention(c) (Handle?, UnsafePointer<CChar>?, UnsafeMutablePointer<Handle?>?) -> Status
    private let descriptorRelease: @convention(c) (Handle?) -> Status
    private let clientNew: @convention(c) (Handle?, Handle?, UnsafeMutablePointer<Handle?>?) -> Status
    private let clientFree: @convention(c) (Handle?) -> Status
    private let clientSend: @convention(c) (Handle?, UnsafeRawPointer?, UInt32, UnsafeMutablePointer<UInt32>?) -> Status
    private let clientReceive: @convention(c) (Handle?, UnsafeMutableRawPointer?, UInt32, UnsafeMutablePointer<UInt32>?, UInt32) -> Status
    private let clientSSL: @convention(c) (Handle?) -> Status
    private let toXML: @convention(c) (Handle?, UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?, UnsafeMutablePointer<UInt32>?) -> Int32
    private let fromXML: @convention(c) (UnsafePointer<CChar>?, UInt32, UnsafeMutablePointer<Handle?>?) -> Int32
    private let nodeFree: @convention(c) (Handle?) -> Void
    private let memoryFree: @convention(c) (UnsafeMutableRawPointer?) -> Void
    private let proxyStart: (@convention(c) (Handle?, UnsafeMutablePointer<Handle?>?, UnsafePointer<CChar>?) -> Status)?
    private let proxyBrowse: (@convention(c) (Handle?, Handle?, UnsafeMutablePointer<Handle?>?) -> Status)?
    private let proxyFree: (@convention(c) (Handle?) -> Status)?

    init?() {
        guard let core = Self.open(["libimobiledevice-1.0.6.dylib", "libimobiledevice-1.0.dylib", "libimobiledevice-1.0.so.6", "libimobiledevice-1.0.so"], variable: Self.libraryVariable),
              let plist = Self.open(["libplist-2.0.4.dylib", "libplist-2.0.dylib", "libplist-2.0.so.4", "libplist-2.0.so"], variable: Self.plistVariable) else { return nil }
        func find<T>(_ library: UnsafeMutableRawPointer, _ name: String, as type: T.Type) -> T? {
            dlsym(library, name).map { unsafeBitCast($0, to: T.self) }
        }
        guard let a = find(core, "idevice_event_subscribe", as: (@convention(c) (EventCallback?, UnsafeMutableRawPointer?) -> Status).self),
              let b = find(core, "idevice_event_unsubscribe", as: (@convention(c) () -> Status).self),
              let c = find(core, "idevice_new_with_options", as: (@convention(c) (UnsafeMutablePointer<Handle?>?, UnsafePointer<CChar>?, Int32) -> Status).self),
              let d = find(core, "idevice_free", as: (@convention(c) (Handle?) -> Status).self),
              let e = find(core, "lockdownd_client_new", as: (@convention(c) (Handle?, UnsafeMutablePointer<Handle?>?, UnsafePointer<CChar>?) -> Status).self),
              let f = find(core, "lockdownd_client_new_with_handshake", as: (@convention(c) (Handle?, UnsafeMutablePointer<Handle?>?, UnsafePointer<CChar>?) -> Status).self),
              let g = find(core, "lockdownd_client_free", as: (@convention(c) (Handle?) -> Status).self),
              let h = find(core, "lockdownd_get_value", as: (@convention(c) (Handle?, UnsafePointer<CChar>?, UnsafePointer<CChar>?, UnsafeMutablePointer<Handle?>?) -> Status).self),
              let i = find(core, "lockdownd_set_value", as: (@convention(c) (Handle?, UnsafePointer<CChar>?, UnsafePointer<CChar>?, Handle?) -> Status).self),
              let j = find(core, "lockdownd_remove_value", as: (@convention(c) (Handle?, UnsafePointer<CChar>?, UnsafePointer<CChar>?) -> Status).self),
              let k = find(core, "lockdownd_validate_pair", as: (@convention(c) (Handle?, Handle?) -> Status).self),
              let l = find(core, "lockdownd_pair", as: (@convention(c) (Handle?, Handle?) -> Status).self),
              let m = find(core, "lockdownd_unpair", as: (@convention(c) (Handle?, Handle?) -> Status).self),
              let n = find(core, "lockdownd_start_service", as: (@convention(c) (Handle?, UnsafePointer<CChar>?, UnsafeMutablePointer<Handle?>?) -> Status).self),
              let o = find(core, "lockdownd_service_descriptor_free", as: (@convention(c) (Handle?) -> Status).self),
              let p = find(core, "service_client_new", as: (@convention(c) (Handle?, Handle?, UnsafeMutablePointer<Handle?>?) -> Status).self),
              let q = find(core, "service_client_free", as: (@convention(c) (Handle?) -> Status).self),
              let r = find(core, "service_send", as: (@convention(c) (Handle?, UnsafeRawPointer?, UInt32, UnsafeMutablePointer<UInt32>?) -> Status).self),
              let s = find(core, "service_receive_with_timeout", as: (@convention(c) (Handle?, UnsafeMutableRawPointer?, UInt32, UnsafeMutablePointer<UInt32>?, UInt32) -> Status).self),
              let t = find(core, "service_enable_ssl", as: (@convention(c) (Handle?) -> Status).self),
              let u = find(plist, "plist_to_xml", as: (@convention(c) (Handle?, UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?, UnsafeMutablePointer<UInt32>?) -> Int32).self),
              let v = find(plist, "plist_from_xml", as: (@convention(c) (UnsafePointer<CChar>?, UInt32, UnsafeMutablePointer<Handle?>?) -> Int32).self),
              let w = find(plist, "plist_free", as: (@convention(c) (Handle?) -> Void).self),
              let x = find(plist, "plist_mem_free", as: (@convention(c) (UnsafeMutableRawPointer?) -> Void).self) else { return nil }
        (self.core, self.plist) = (core, plist)
        (eventSubscribe, eventUnsubscribe, newDevice, freeDevice, newClient, newClientHandshake, freeClient) = (a, b, c, d, e, f, g)
        (valueGet, valueSet, valueRemove, pairValidate, pairMake, pairRemove, serviceStart, descriptorRelease) = (h, i, j, k, l, m, n, o)
        (clientNew, clientFree, clientSend, clientReceive, clientSSL) = (p, q, r, s, t)
        (toXML, fromXML, nodeFree, memoryFree) = (u, v, w, x)
        proxyStart = find(core, "instproxy_client_start_service", as: (@convention(c) (Handle?, UnsafeMutablePointer<Handle?>?, UnsafePointer<CChar>?) -> Status).self)
        proxyBrowse = find(core, "instproxy_browse", as: (@convention(c) (Handle?, Handle?, UnsafeMutablePointer<Handle?>?) -> Status).self)
        proxyFree = find(core, "instproxy_client_free", as: (@convention(c) (Handle?) -> Status).self)
    }

    // MARK: Events

    nonisolated(unsafe) private static var eventHandler: (@Sendable (BackendEvent) -> Void)?

    /// Reads libimobiledevice's event structure where its fields lie: an int, the udid pointer, an int.
    private static let heard: EventCallback = { event, _ in
        guard let event else { return }
        let pointerSize = MemoryLayout<UnsafePointer<CChar>>.stride
        let kind = event.load(as: Int32.self)
        guard let udid = event.load(fromByteOffset: pointerSize, as: UnsafePointer<CChar>?.self) else { return }
        let connection = event.load(fromByteOffset: 2 * pointerSize, as: Int32.self)
        LoadedBackend.eventHandler?(BackendEvent(event: kind, udid: String(cString: udid), connection: connection))
    }

    func subscribe(_ handler: @escaping @Sendable (BackendEvent) -> Void) -> Int32 {
        Self.eventHandler = handler
        return eventSubscribe(Self.heard, nil)
    }

    func unsubscribe() -> Int32 { eventUnsubscribe() }

    // MARK: Devices and lockdown

    func deviceNew(udid: String, network: Bool) -> (OpaquePointer?, Int32) {
        var device: Handle?
        // IDEVICE_LOOKUP_USBMUX is 2 and IDEVICE_LOOKUP_NETWORK 4 (bit flags).
        let status = udid.withCString { newDevice(&device, $0, network ? 4 : 2) }
        return (device, status)
    }

    func deviceFree(_ device: OpaquePointer) { _ = freeDevice(device) }

    func lockdownNew(device: OpaquePointer, handshake: Bool) -> (OpaquePointer?, Int32) {
        var client: Handle?
        let status = "iTunes".withCString { (handshake ? newClientHandshake : newClient)(device, &client, $0) }
        return (client, status)
    }

    func lockdownFree(_ client: OpaquePointer) { _ = freeClient(client) }

    func getValue(client: OpaquePointer, domain: String?, key: String?) -> ([UInt8]?, Int32) {
        var node: Handle?
        let status = withOptionalCString(domain) { domain in withOptionalCString(key) { key in valueGet(client, domain, key, &node) } }
        guard status == 0, let node else { return (nil, status) }
        defer { nodeFree(node) }
        return (xml(of: node), 0)
    }

    func setValue(client: OpaquePointer, domain: String?, key: String?, xml: [UInt8]) -> Int32 {
        guard let node = node(fromXML: xml) else { return -1 }
        // The node is not freed here: the request that libimobiledevice builds takes it and frees it with itself.
        return withOptionalCString(domain) { domain in withOptionalCString(key) { key in valueSet(client, domain, key, node) } }
    }

    func removeValue(client: OpaquePointer, domain: String?, key: String?) -> Int32 {
        withOptionalCString(domain) { domain in withOptionalCString(key) { key in valueRemove(client, domain, key) } }
    }

    func validatePair(client: OpaquePointer) -> Int32 { pairValidate(client, nil) }
    func pair(client: OpaquePointer) -> Int32 { pairMake(client, nil) }
    func unpair(client: OpaquePointer) -> Int32 { pairRemove(client, nil) }

    func startService(client: OpaquePointer, name: String) -> (OpaquePointer?, Int32) {
        var descriptor: Handle?
        let status = name.withCString { serviceStart(client, $0, &descriptor) }
        return (descriptor, status)
    }

    /// A lockdownd_service_descriptor is a 16 bit port, then a byte that says whether SSL is wanted.
    func descriptorWantsSSL(_ descriptor: OpaquePointer) -> Bool {
        UnsafeRawPointer(descriptor).load(fromByteOffset: 2, as: UInt8.self) != 0
    }

    func descriptorFree(_ descriptor: OpaquePointer) { _ = descriptorRelease(descriptor) }

    // MARK: Services

    func serviceNew(device: OpaquePointer, descriptor: OpaquePointer) -> (OpaquePointer?, Int32) {
        var service: Handle?
        let status = clientNew(device, descriptor, &service)
        return (service, status)
    }

    func serviceFree(_ service: OpaquePointer) { _ = clientFree(service) }

    func serviceSend(_ service: OpaquePointer, bytes: UnsafeRawPointer, count: UInt32) -> (Int32, UInt32) {
        var sent: UInt32 = 0
        let status = clientSend(service, bytes, count, &sent)
        return (status, sent)
    }

    func serviceReceive(_ service: OpaquePointer, into buffer: UnsafeMutableRawPointer, count: UInt32, timeout: UInt32) -> (Int32, UInt32) {
        var received: UInt32 = 0
        let status = clientReceive(service, buffer, count, &received, timeout)
        return (status, received)
    }

    func serviceEnableSSL(_ service: OpaquePointer) { _ = clientSSL(service) }

    func browseApplications(device: OpaquePointer, queryXML: [UInt8]?) -> ([UInt8]?, Int32) {
        guard let proxyStart, let proxyBrowse, let proxyFree else { return (nil, -1) }
        var client: Handle?
        guard "MobileDevice".withCString({ proxyStart(device, &client, $0) }) == 0, let client else { return (nil, -1) }
        defer { _ = proxyFree(client) }
        let query = queryXML.flatMap { node(fromXML: $0) }
        defer { if let query { nodeFree(query) } }
        var list: Handle?
        guard proxyBrowse(client, query, &list) == 0, let list else { return (nil, -1) }
        defer { nodeFree(list) }
        return (xml(of: list), 0)
    }

    // MARK: Property lists

    private func xml(of node: Handle) -> [UInt8]? {
        var text: UnsafeMutablePointer<CChar>?
        var length: UInt32 = 0
        _ = toXML(node, &text, &length)
        guard let text else { return nil }
        defer { memoryFree(text) }
        return Array(UnsafeRawBufferPointer(start: text, count: Int(length)))
    }

    private func node(fromXML xml: [UInt8]) -> Handle? {
        var node: Handle?
        let status = xml.withUnsafeBufferPointer { buffer in
            buffer.baseAddress!.withMemoryRebound(to: CChar.self, capacity: buffer.count) { fromXML($0, UInt32(buffer.count), &node) }
        }
        return status == 0 ? node : nil
    }
}
