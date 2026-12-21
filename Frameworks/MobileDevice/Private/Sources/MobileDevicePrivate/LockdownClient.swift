import Foundation
internal import CLibimobiledevice

/// A client of a device's lockdownd: a `lockdownd_client_t` that this object
/// owns and frees (which ends its session). It keeps its device open.
public final class LockdownClient: @unchecked Sendable {
    let handle: lockdownd_client_t
    /// The device the client was made for.
    public let device: IDevice

    /// The label the clients give lockdownd.
    static let label = "iTunes"

    /// A client of the device's lockdownd. With `handshake`, libimobiledevice
    /// checks the pairing and starts a session, which services need.
    public init(device: IDevice, handshake: Bool) throws(MobileDeviceError) {
        var client: lockdownd_client_t?
        let status = Self.label.withCString { label in
            handshake ? lockdownd_client_new_with_handshake(device.handle, &client, label) : lockdownd_client_new(device.handle, &client, label)
        }
        guard status == LOCKDOWN_E_SUCCESS, let client else { throw MobileDeviceError.lockdown(status.rawValue) }
        (handle, self.device) = (client, device)
    }

    deinit { _ = lockdownd_client_free(handle) }

    private func check(_ status: lockdownd_error_t) throws(MobileDeviceError) {
        guard status == LOCKDOWN_E_SUCCESS else { throw MobileDeviceError.lockdown(status.rawValue) }
    }

    // MARK: Values

    /// A value of the device, by domain and key (nil for all of them), as Foundation objects.
    public func value(domain: String?, key: String?) throws(MobileDeviceError) -> Any {
        var node: plist_t?
        let status = withOptionalCString(domain) { domain in withOptionalCString(key) { key in lockdownd_get_value(handle, domain, key, &node) } }
        try check(status)
        guard let node else { throw MobileDeviceError(AMDError.invalidResponse) }
        defer { plist_free(node) }
        guard let value = PropertyListNode.value(of: node) else { throw MobileDeviceError(AMDError.invalidResponse) }
        return value
    }

    /// Sets a value of the device. Fails with `AMDError.invalidArgument` for a value that is not a property list.
    public func setValue(_ value: Any, domain: String?, key: String?) throws(MobileDeviceError) {
        guard let xml = try? PropertyListSerialization.data(fromPropertyList: value, format: .xml, options: 0),
              let node = PropertyListNode.node(fromXML: Array(xml)) else { throw MobileDeviceError(AMDError.invalidArgument) }
        // The node is not freed here: the request libimobiledevice builds takes it and frees it with itself.
        let status = withOptionalCString(domain) { domain in withOptionalCString(key) { key in lockdownd_set_value(handle, domain, key, node) } }
        try check(status)
    }

    /// Removes a value of the device.
    public func removeValue(domain: String?, key: String?) throws(MobileDeviceError) {
        try check(withOptionalCString(domain) { domain in withOptionalCString(key) { key in lockdownd_remove_value(handle, domain, key) } })
    }

    // MARK: Pairing

    /// Checks this host's pairing record with the device.
    public func validatePairing() throws(MobileDeviceError) { try check(lockdownd_validate_pair(handle, nil)) }

    /// Pairs this host with the device.
    public func pair() throws(MobileDeviceError) { try check(lockdownd_pair(handle, nil)) }

    /// Removes this host's pairing with the device.
    public func unpair() throws(MobileDeviceError) { try check(lockdownd_unpair(handle, nil)) }

    // MARK: Services

    /// Starts a service on the device, which needs a session, and connects to
    /// it, over SSL when the device asks for it. With `escrowBag`, the escrow
    /// bag of the pair record goes with the request, which a service that
    /// writes protected files while the device is locked needs. Fails with
    /// `AMDError.mux` when the connection cannot be made.
    public func startService(_ name: String, escrowBag: Bool = false) throws(MobileDeviceError) -> ServiceClient {
        var descriptor: lockdownd_service_descriptor_t?
        let status = name.withCString {
            escrowBag ? lockdownd_start_service_with_escrow_bag(handle, $0, &descriptor) : lockdownd_start_service(handle, $0, &descriptor)
        }
        try check(status)
        guard let descriptor else { throw MobileDeviceError(AMDError.startService) }
        defer { _ = lockdownd_service_descriptor_free(descriptor) }
        return try ServiceClient(device: device, descriptor: descriptor)
    }
}
