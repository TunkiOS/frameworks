internal import CLibimobiledevice

/// The device's installation_proxy service, which lists installed applications.
public enum InstallationProxy {
    /// The installed applications, as the service lists them, for a query
    /// (passed to the service as its options). Fails with
    /// `AMDError.startService` when the service does not start, and
    /// `AMDError.invalidResponse` when the list cannot be read.
    public static func browse(device: IDevice, query: Any?) throws(MobileDeviceError) -> [Any] {
        var client: instproxy_client_t?
        guard instproxy_client_start_service(device.handle, &client, LockdownClient.label) == INSTPROXY_E_SUCCESS, let client else {
            throw MobileDeviceError(AMDError.startService)
        }
        defer { _ = instproxy_client_free(client) }
        let options = query.flatMap { PropertyListNode($0) }
        var list: plist_t?
        let status = withExtendedLifetime(options) { instproxy_browse(client, options?.node, &list) }
        guard status == INSTPROXY_E_SUCCESS, let list else { throw MobileDeviceError(AMDError.invalidResponse) }
        defer { plist_free(list) }
        guard let applications = PropertyListNode.value(of: list) as? [Any] else { throw MobileDeviceError(AMDError.invalidResponse) }
        return applications
    }
}
