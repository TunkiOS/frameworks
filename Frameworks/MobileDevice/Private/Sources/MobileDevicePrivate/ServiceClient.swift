internal import CLibimobiledevice

/// A connection to a service on a device: a `service_client_t` that this
/// object owns and frees. It keeps its device open.
public final class ServiceClient: @unchecked Sendable {
    let handle: service_client_t
    /// The device the service runs on.
    public let device: IDevice

    init(device: IDevice, descriptor: lockdownd_service_descriptor_t) throws(MobileDeviceError) {
        var client: service_client_t?
        guard service_client_new(device.handle, descriptor, &client) == SERVICE_E_SUCCESS, let client else {
            throw MobileDeviceError(AMDError.mux)
        }
        if descriptor.pointee.ssl_enabled != 0 { _ = service_enable_ssl(client) }
        (handle, self.device) = (client, device)
    }

    deinit { _ = service_client_free(handle) }

    /// The most bytes one call sends or receives.
    public static let largestTransfer = 1 << 20

    /// Sends some of the bytes, at most `largestTransfer`: how many went, or nil for an error.
    public func send(_ bytes: UnsafeRawPointer, count: Int) -> Int? {
        var sent: UInt32 = 0
        let status = service_send(handle, bytes.assumingMemoryBound(to: CChar.self), UInt32(min(count, Self.largestTransfer)), &sent)
        return status == SERVICE_E_SUCCESS ? Int(sent) : nil
    }

    /// Waits up to `timeout` milliseconds for bytes: how many came (at most
    /// `largestTransfer`), 0 when the time ran out, or nil for an error.
    public func receive(into buffer: UnsafeMutableRawPointer, count: Int, timeout: UInt32) -> Int? {
        var received: UInt32 = 0
        let status = service_receive_with_timeout(handle, buffer.assumingMemoryBound(to: CChar.self), UInt32(min(count, Self.largestTransfer)), &received, timeout)
        if status == SERVICE_E_TIMEOUT { return 0 }
        return status == SERVICE_E_SUCCESS ? Int(received) : nil
    }
}
