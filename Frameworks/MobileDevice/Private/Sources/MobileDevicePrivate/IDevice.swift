import Foundation
internal import CLibimobiledevice

/// A device event as the multiplexer reports it through libimobiledevice.
public struct DeviceEvent: Equatable, Sendable {
    /// libimobiledevice's event: 1 added, 2 removed, 3 paired.
    public var event: Int32
    /// The device's unique identifier.
    public var udid: String
    /// libimobiledevice's connection type: 1 USB, 2 the network.
    public var connection: Int32

    /// An event with the given parts.
    public init(event: Int32, udid: String, connection: Int32) {
        (self.event, self.udid, self.connection) = (event, udid, connection)
    }
}

/// A device opened through the multiplexer, by its udid: an `idevice_t` that
/// this object owns and frees.
public final class IDevice: @unchecked Sendable {
    let handle: idevice_t

    /// Opens the device with the udid, over USB or, for `network`, the network. Fails with `AMDError.notConnected`.
    public init(udid: String, network: Bool) throws(MobileDeviceError) {
        var device: idevice_t?
        let status = udid.withCString { idevice_new_with_options(&device, $0, network ? IDEVICE_LOOKUP_NETWORK : IDEVICE_LOOKUP_USBMUX) }
        guard status == IDEVICE_E_SUCCESS, let device else { throw MobileDeviceError(AMDError.notConnected) }
        handle = device
    }

    deinit { _ = idevice_free(handle) }

    // MARK: Events

    nonisolated(unsafe) private static var eventHandler: (@Sendable (DeviceEvent) -> Void)?

    private static let heard: idevice_event_cb_t = { event, _ in
        guard let event = event?.pointee, let udid = event.udid else { return }
        IDevice.eventHandler?(DeviceEvent(event: Int32(event.event.rawValue), udid: String(cString: udid), connection: Int32(event.conn_type.rawValue)))
    }

    /// Starts hearing the multiplexer's events, on a thread of libimobiledevice's;
    /// the devices already attached are reported first. One handler at a time.
    /// Fails with `AMDError.mux` when the multiplexer cannot be reached.
    public static func subscribe(_ handler: @escaping @Sendable (DeviceEvent) -> Void) throws(MobileDeviceError) {
        eventHandler = handler
        guard idevice_event_subscribe(heard, nil) == IDEVICE_E_SUCCESS else {
            eventHandler = nil
            throw MobileDeviceError(AMDError.mux)
        }
    }

    /// Stops the events.
    public static func unsubscribe() {
        _ = idevice_event_unsubscribe()
        eventHandler = nil
    }
}
