#if canImport(CLibimobiledevice)
import Foundation
internal import CLibimobiledevice

/// Calls libimobiledevice and libplist directly, as linked at build time.
final class LinkedBackend: Backend {
    nonisolated(unsafe) private static var eventHandler: (@Sendable (BackendEvent) -> Void)?

    private static let heard: idevice_event_cb_t = { event, _ in
        guard let event = event?.pointee, let udid = event.udid else { return }
        LinkedBackend.eventHandler?(BackendEvent(event: Int32(event.event.rawValue), udid: String(cString: udid), connection: Int32(event.conn_type.rawValue)))
    }

    func subscribe(_ handler: @escaping @Sendable (BackendEvent) -> Void) -> Int32 {
        Self.eventHandler = handler
        return Int32(idevice_event_subscribe(Self.heard, nil).rawValue)
    }

    func unsubscribe() -> Int32 { Int32(idevice_event_unsubscribe().rawValue) }

    func deviceNew(udid: String, network: Bool) -> (OpaquePointer?, Int32) {
        var device: idevice_t?
        let status = udid.withCString { idevice_new_with_options(&device, $0, network ? IDEVICE_LOOKUP_NETWORK : IDEVICE_LOOKUP_USBMUX) }
        return (device, Int32(status.rawValue))
    }

    func deviceFree(_ device: OpaquePointer) { _ = idevice_free(device) }

    func lockdownNew(device: OpaquePointer, handshake: Bool) -> (OpaquePointer?, Int32) {
        var client: lockdownd_client_t?
        let status = "iTunes".withCString { label in
            handshake ? lockdownd_client_new_with_handshake(device, &client, label) : lockdownd_client_new(device, &client, label)
        }
        return (client, Int32(status.rawValue))
    }

    func lockdownFree(_ client: OpaquePointer) { _ = lockdownd_client_free(client) }

    func getValue(client: OpaquePointer, domain: String?, key: String?) -> ([UInt8]?, Int32) {
        var node: plist_t?
        let status = withOptionalCString(domain) { domain in withOptionalCString(key) { key in lockdownd_get_value(client, domain, key, &node) } }
        guard status == LOCKDOWN_E_SUCCESS, let node else { return (nil, Int32(status.rawValue)) }
        defer { plist_free(node) }
        return (LinkedBackend.xml(of: node), 0)
    }

    func setValue(client: OpaquePointer, domain: String?, key: String?, xml: [UInt8]) -> Int32 {
        guard let node = LinkedBackend.node(fromXML: xml) else { return -1 }
        // The node is not freed here: the request that libimobiledevice builds takes it and frees it with itself.
        let status = withOptionalCString(domain) { domain in withOptionalCString(key) { key in lockdownd_set_value(client, domain, key, node) } }
        return Int32(status.rawValue)
    }

    func removeValue(client: OpaquePointer, domain: String?, key: String?) -> Int32 {
        Int32(withOptionalCString(domain) { domain in withOptionalCString(key) { key in lockdownd_remove_value(client, domain, key) } }.rawValue)
    }

    func validatePair(client: OpaquePointer) -> Int32 { Int32(lockdownd_validate_pair(client, nil).rawValue) }
    func pair(client: OpaquePointer) -> Int32 { Int32(lockdownd_pair(client, nil).rawValue) }
    func unpair(client: OpaquePointer) -> Int32 { Int32(lockdownd_unpair(client, nil).rawValue) }

    func startService(client: OpaquePointer, name: String) -> (OpaquePointer?, Int32) {
        var descriptor: lockdownd_service_descriptor_t?
        let status = name.withCString { lockdownd_start_service(client, $0, &descriptor) }
        return (descriptor.map { OpaquePointer($0) }, Int32(status.rawValue))
    }

    func descriptorWantsSSL(_ descriptor: OpaquePointer) -> Bool { lockdownd_service_descriptor_t(descriptor).pointee.ssl_enabled != 0 }
    func descriptorFree(_ descriptor: OpaquePointer) { _ = lockdownd_service_descriptor_free(lockdownd_service_descriptor_t(descriptor)) }

    func serviceNew(device: OpaquePointer, descriptor: OpaquePointer) -> (OpaquePointer?, Int32) {
        var service: service_client_t?
        let status = service_client_new(device, lockdownd_service_descriptor_t(descriptor), &service)
        return (service, Int32(status.rawValue))
    }

    func serviceFree(_ service: OpaquePointer) { _ = service_client_free(service) }

    func serviceSend(_ service: OpaquePointer, bytes: UnsafeRawPointer, count: UInt32) -> (Int32, UInt32) {
        var sent: UInt32 = 0
        let status = service_send(service, bytes.assumingMemoryBound(to: CChar.self), count, &sent)
        return (Int32(status.rawValue), sent)
    }

    func serviceReceive(_ service: OpaquePointer, into buffer: UnsafeMutableRawPointer, count: UInt32, timeout: UInt32) -> (Int32, UInt32) {
        var received: UInt32 = 0
        let status = service_receive_with_timeout(service, buffer.assumingMemoryBound(to: CChar.self), count, &received, timeout)
        return (Int32(status.rawValue), received)
    }

    func serviceEnableSSL(_ service: OpaquePointer) { _ = service_enable_ssl(service) }

    func browseApplications(device: OpaquePointer, queryXML: [UInt8]?) -> ([UInt8]?, Int32) {
        var client: instproxy_client_t?
        guard instproxy_client_start_service(device, &client, "MobileDevice") == INSTPROXY_E_SUCCESS, let client else { return (nil, -1) }
        defer { _ = instproxy_client_free(client) }
        let query = queryXML.flatMap { LinkedBackend.node(fromXML: $0) }
        defer { if let query { plist_free(query) } }
        var list: plist_t?
        guard instproxy_browse(client, query, &list) == INSTPROXY_E_SUCCESS, let list else { return (nil, -1) }
        defer { plist_free(list) }
        return (LinkedBackend.xml(of: list), 0)
    }

    private static func xml(of node: plist_t) -> [UInt8]? {
        var text: UnsafeMutablePointer<CChar>?
        var length: UInt32 = 0
        plist_to_xml(node, &text, &length)
        guard let text else { return nil }
        defer { plist_mem_free(text) }
        return Array(UnsafeRawBufferPointer(start: text, count: Int(length)))
    }

    private static func node(fromXML xml: [UInt8]) -> plist_t? {
        var node: plist_t?
        let status = xml.withUnsafeBufferPointer { buffer in
            buffer.baseAddress!.withMemoryRebound(to: CChar.self, capacity: buffer.count) { plist_from_xml($0, UInt32(buffer.count), &node) }
        }
        return status == PLIST_ERR_SUCCESS ? node : nil
    }
}
#endif
