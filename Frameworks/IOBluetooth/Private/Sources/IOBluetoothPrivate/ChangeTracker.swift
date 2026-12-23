/// Finds what changed in what the system tells, which is only how things are now.
public struct ChangeTracker: Sendable {
    private var connected: Set<DeviceAddress> = [], isPowered: Bool

    /// Begins with how things are, which is no change.
    public init(isPowered: Bool, devices: [RemoteDevice]) {
        self.isPowered = isPowered
        connected = Set(devices.filter(\.isConnected).map(\.address))
    }

    public mutating func update(_ device: RemoteDevice) -> RadioEvent? {
        if device.isConnected { return connected.insert(device.address).inserted ? .connected(device.address) : nil }
        return remove(device.address)
    }

    /// The system forgot a device.
    public mutating func remove(_ address: DeviceAddress) -> RadioEvent? { connected.remove(address).map(RadioEvent.disconnected) }

    public mutating func update(isPowered: Bool) -> RadioEvent? {
        guard isPowered != self.isPowered else { return nil }
        self.isPowered = isPowered
        return .power(isPowered)
    }
}
