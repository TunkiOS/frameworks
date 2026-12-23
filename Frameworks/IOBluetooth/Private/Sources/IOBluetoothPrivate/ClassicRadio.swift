/// A computer's Bluetooth controller.
public struct Controller: Equatable, Sendable {
    /// nil if the system doesn't tell it.
    public var address: DeviceAddress?
    public var name: String
    public var classOfDevice: ClassOfDevice
    public var isPowered: Bool

    public init(address: DeviceAddress?, name: String, classOfDevice: ClassOfDevice, isPowered: Bool) {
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

/// A protocol that has channels.
@frozen public enum ChannelProtocol: Hashable, Sendable {
    /// A stream of bytes, numbered by server channel.
    case rfcomm
    /// Packets, numbered by the multiplexer's port.
    case l2cap

    /// The identifier that a service's list of protocols has for it.
    public var uuid: UInt16 { self == .rfcomm ? 3 : 0x100 }
    /// The largest packet when the system doesn't tell, which is the protocol's own default.
    public var usualMTU: UInt16 { self == .rfcomm ? 127 : 672 }
}

/// A channel that is open: a socket of the system, which belongs to whoever is given this.
public struct ChannelLink: Equatable, Sendable {
    public var address: DeviceAddress
    public var proto: ChannelProtocol
    public var number: UInt16
    /// The largest packets, or 0 if the system doesn't tell.
    public var incomingMTU: UInt16, outgoingMTU: UInt16
    public var descriptor: Int32

    public init(address: DeviceAddress, proto: ChannelProtocol, number: UInt16, incomingMTU: UInt16, outgoingMTU: UInt16, descriptor: Int32) {
        (self.address, self.proto, self.number) = (address, proto, number)
        (self.incomingMTU, self.outgoingMTU, self.descriptor) = (incomingMTU, outgoingMTU, descriptor)
    }
}

/// What a device needs of the user to be paired.
public struct PairingRequest: Equatable, Sendable {
    @frozen public enum Need: Equatable, Sendable {
        /// The device's code.
        case pin
        /// The number that the device shows.
        case passkey
        /// Whether the device shows this number too.
        case confirmation(UInt32)
        /// Whether it may pair, with nothing to compare.
        case authorization
        /// That this number is typed on the device. There is no answer.
        case typing(UInt32)
    }
    public var identifier: UInt64
    public var address: DeviceAddress
    public var need: Need

    public init(identifier: UInt64, address: DeviceAddress, need: Need) { (self.identifier, self.address, self.need) = (identifier, address, need) }
}

/// The answer to a request.
@frozen public enum PairingAnswer: Equatable, Sendable {
    case refused, accepted
    case pin(String)
    case passkey(UInt32)
}

/// What the system tells without being asked.
@frozen public enum RadioEvent: Equatable, Sendable {
    case power(Bool)
    case connected(DeviceAddress)
    case disconnected(DeviceAddress)
    case pairingRequested(PairingRequest)
    case pairingEnded(UInt64)
    /// A device opened a channel that is listened for.
    case channelOpened(ChannelLink)
}

/// The part of the system that has the controller: classic Bluetooth, not Low Energy. What takes time calls back when it is
/// done, once and on any thread, if the call itself gave success; the others may wait.
public protocol ClassicRadio: AnyObject, Sendable {
    /// nil without a controller.
    func controller() -> Controller?
    func devices() -> [RemoteDevice]
    /// The devices that answered the search that goes on.
    func found() -> [RemoteDevice]
    /// Whether the controller did what it was asked.
    func setPowered(_ isPowered: Bool) -> Bool
    func startDiscovery() -> Bool
    func stopDiscovery()

    func connect(_ address: DeviceAddress, _ done: @escaping @Sendable (Result) -> Void)
    func disconnect(_ address: DeviceAddress) -> Result

    func pair(_ address: DeviceAddress, _ done: @escaping @Sendable (Result) -> Void)
    func cancelPairing(_ address: DeviceAddress)
    func reply(to request: UInt64, _ answer: PairingAnswer)

    /// Asks a device for its records of a service, or for all of them.
    func findRecords(_ address: DeviceAddress, service: ServiceUUID?, _ done: @escaping @Sendable (Result, [ServiceRecord]) -> Void)
    /// Announces a service, and gives what `unpublish` takes.
    func publish(_ record: [UInt8], _ done: @escaping @Sendable (Result, UInt64) -> Void)
    func unpublish(_ record: UInt64) -> Result

    func openChannel(_ address: DeviceAddress, _ proto: ChannelProtocol, _ number: UInt16, _ done: @escaping @Sendable (Result, ChannelLink?) -> Void)
    /// Accepts channels that devices open, and gives their number, which the system chooses if it is 0.
    func listen(_ proto: ChannelProtocol, _ number: UInt16, _ done: @escaping @Sendable (Result, UInt16) -> Void)
    func stopListening(_ proto: ChannelProtocol, _ number: UInt16)
}

/// What a part of the system can't do.
extension ClassicRadio {
    public func found() -> [RemoteDevice] { devices().filter { $0.signalStrength != nil } }
    public func connect(_ address: DeviceAddress, _ done: @escaping @Sendable (Result) -> Void) { done(.unsupported) }
    public func disconnect(_ address: DeviceAddress) -> Result { .unsupported }
    public func pair(_ address: DeviceAddress, _ done: @escaping @Sendable (Result) -> Void) { done(.unsupported) }
    public func cancelPairing(_ address: DeviceAddress) {}
    public func reply(to request: UInt64, _ answer: PairingAnswer) {}
    public func findRecords(_ address: DeviceAddress, service: ServiceUUID?, _ done: @escaping @Sendable (Result, [ServiceRecord]) -> Void) { done(.unsupported, []) }
    public func publish(_ record: [UInt8], _ done: @escaping @Sendable (Result, UInt64) -> Void) { done(.unsupported, 0) }
    public func unpublish(_ record: UInt64) -> Result { .unsupported }
    public func openChannel(_ address: DeviceAddress, _ proto: ChannelProtocol, _ number: UInt16, _ done: @escaping @Sendable (Result, ChannelLink?) -> Void) { done(.unsupported, nil) }
    public func listen(_ proto: ChannelProtocol, _ number: UInt16, _ done: @escaping @Sendable (Result, UInt16) -> Void) { done(.unsupported, 0) }
    public func stopListening(_ proto: ChannelProtocol, _ number: UInt16) {}
}

/// A computer with no controller.
public final class NoRadio: ClassicRadio {
    public init() {}
    public func controller() -> Controller? { nil }
    public func devices() -> [RemoteDevice] { [] }
    public func setPowered(_ isPowered: Bool) -> Bool { false }
    public func startDiscovery() -> Bool { false }
    public func stopDiscovery() {}
}

/// The results of IOKit's functions, and of the controller's.
public enum Result: Int32, Sendable {
    case success = 0
    /// The controller's own number for a connection that is there already.
    case alreadyConnected = 11
    case error = -536_870_212  // 0xE00002BC
    case noMemory = -536_870_211  // 0xE00002BD
    case noDevice = -536_870_208  // 0xE00002C0
    case badArgument = -536_870_206  // 0xE00002C2
    case unsupported = -536_870_201  // 0xE00002C7
    case inputOutput = -536_870_198  // 0xE00002CA
    case notOpen = -536_870_195  // 0xE00002CD
    case timeout = -536_870_186  // 0xE00002D6
    case notReady = -536_870_184  // 0xE00002D8
    case notPermitted = -536_870_174  // 0xE00002E2
    case aborted = -536_870_165  // 0xE00002EB
    case notFound = -536_870_160  // 0xE00002F0
}

extension ClassicRadio {
    public func device(_ address: DeviceAddress) -> RemoteDevice? { devices().first { $0.address == address } }

    /// Connects to a device, or ends its connection, and waits. A device need not have been seen before.
    ///
    /// Connecting to one that is connected gives `alreadyConnected`: Apple documents that this isn't turned into success.
    public func setConnected(_ isConnected: Bool, _ address: DeviceAddress) -> Result {
        guard controller() != nil else { return .noDevice }
        guard isConnected else { return disconnect(address) }
        guard device(address)?.isConnected != true else { return .alreadyConnected }
        return waiting { connect(address, $0) }
    }

    /// Asks a device for its records of each of the services, or for all of them, and gives each record once.
    public func findRecords(_ address: DeviceAddress, services: [ServiceUUID]?, _ done: @escaping @Sendable (Result, [ServiceRecord]) -> Void) {
        guard controller() != nil else { return done(.noDevice, []) }
        guard let services else { return findRecords(address, service: nil, done) }
        next(services[...], [])
        @Sendable func next(_ rest: ArraySlice<ServiceUUID>, _ records: [ServiceRecord]) {
            guard let service = rest.first else { return done(.success, records) }
            findRecords(address, service: service) { result, more in
                guard result == .success else { return done(result, []) }
                let new = more.filter { record in !records.contains { $0.isSame(as: record) } }
                next(rest.dropFirst(), records + new)
            }
        }
    }
}
