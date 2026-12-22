/// A computer's Bluetooth controller.
public struct Controller: Equatable, Sendable {
    public var address: DeviceAddress
    public var name: String
    public var classOfDevice: ClassOfDevice
    public var isPowered: Bool

    public init(address: DeviceAddress, name: String, classOfDevice: ClassOfDevice, isPowered: Bool) {
        (self.address, self.name, self.classOfDevice, self.isPowered) = (address, name, classOfDevice, isPowered)
    }
}

/// What the controller knows of another device.
public struct RemoteDevice: Equatable, Sendable {
    public var address: DeviceAddress
    public var name: String?
    public var classOfDevice = ClassOfDevice(rawValue: 0)
    public var isPaired = false
    public var isConnected = false
    public var isFavorite = false
    /// The strength of its signal in dBm, while it is in reach.
    public var signalStrength: Int8?
    public var services: [ServiceUUID] = []

    public init(address: DeviceAddress, name: String? = nil) { (self.address, self.name) = (address, name) }
}

/// The part of the system that has the controller: classic Bluetooth, not Low Energy. Its calls may wait.
public protocol ClassicRadio: AnyObject, Sendable {
    /// nil without a controller.
    func controller() -> Controller?
    func devices() -> [RemoteDevice]
    /// Whether the controller did what it was asked.
    func setPowered(_ isPowered: Bool) -> Bool
    func connect(_ address: DeviceAddress) -> Bool
    func disconnect(_ address: DeviceAddress) -> Bool
    func startDiscovery() -> Bool
    func stopDiscovery()
}

/// A computer with no controller.
public final class NoRadio: ClassicRadio {
    public init() {}
    public func controller() -> Controller? { nil }
    public func devices() -> [RemoteDevice] { [] }
    public func setPowered(_ isPowered: Bool) -> Bool { false }
    public func connect(_ address: DeviceAddress) -> Bool { false }
    public func disconnect(_ address: DeviceAddress) -> Bool { false }
    public func startDiscovery() -> Bool { false }
    public func stopDiscovery() {}
}

/// The results of IOKit's functions.
public enum Result: Int32, Sendable {
    case success = 0
    case error = -536_870_212  // 0xE00002BC
    case noDevice = -536_870_208  // 0xE00002C0
    case badArgument = -536_870_206  // 0xE00002C2
    case unsupported = -536_870_201  // 0xE00002C7
    case notReady = -536_870_184  // 0xE00002D8
    case notFound = -536_870_160  // 0xE00002F0
}

extension ClassicRadio {
    public func device(_ address: DeviceAddress) -> RemoteDevice? { devices().first { $0.address == address } }

    /// Connects to a device, or ends its connection.
    public func setConnected(_ isConnected: Bool, _ address: DeviceAddress) -> Result {
        guard device(address) != nil else { return .noDevice }
        return (isConnected ? connect(address) : disconnect(address)) ? .success : .error
    }
}
