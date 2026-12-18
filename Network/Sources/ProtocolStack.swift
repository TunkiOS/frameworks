// The protocol stacks of macOS and iOS 26's NetworkConnection API: the
// protocol values (TLS, TCP, UDP, IP, QUIC, DTLS, WebSocket, Framer, TLV,
// Coder), their result builders, and NWParametersBuilder, which turns a
// stack into NWParameters.
//
// Each protocol value keeps its settings as closures run on fresh C API
// options when parameters are made, so values stay values. TLV and Coder
// frame messages in Swift over the protocol below them.

import Dispatch
import Foundation
import Security

// MARK: - Stack descriptions

/// The kind of a layer of a stack, which says how a channel sends and
/// receives on it.
enum StackLayerKind {
    case stream
    case datagram
    case quic
    case webSocket
    case framer
    case tlv
    case coder
}

/// How a TLV or Coder protocol frames its messages.
enum StackFraming {
    /// A TLV: the type's and length's sizes in bytes, big-endian.
    case tlv(typeSize: Int, lengthSize: Int)
    /// Coded values: a 4-byte big-endian length before each on a stream.
    case coder(encode: @Sendable (Any) throws -> Data, decode: @Sendable (Data) throws -> Any)
}

/// What a stack of protocols makes: the C API's protocols and the framing
/// done in Swift above them.
struct StackDescription {
    /// The application protocols, top first.
    var application: [() -> NWProtocolOptions] = []
    var transport: (() -> NWProtocolOptions)?
    var ipSettings: [(NWProtocolIP.Options) -> Void] = []
    /// The layers, top first.
    var layers: [StackLayerKind] = []
    var framing: StackFraming?

    /// The kind of the stack's top layer.
    var top: StackLayerKind { layers.first ?? .stream }

    /// Whether the first layer below Swift's framing keeps message
    /// boundaries (so each message is one TLV or one coded value).
    var framingOverMessages: Bool {
        guard let below = layers.dropFirst().first else { return false }
        switch below {
        case .datagram, .webSocket, .framer: return true
        default: return false
        }
    }

    /// Parameters of the stack: a copy of those given with its protocols.
    func makeParameters(from initial: NWParameters? = nil) -> NWParameters {
        let parameters = initial?.copy() ?? NWParameters()
        let stack = parameters.defaultProtocolStack
        let transport = self.transport?() ?? (layers.contains(.datagram) ? NWProtocolUDP.Options() : NWProtocolTCP.Options())
        stack.transportProtocol = transport
        stack.applicationProtocols = application.map { $0() }
        if let ip = stack.internetProtocol as? NWProtocolIP.Options {
            for setting in ipSettings {
                setting(ip)
            }
        }
        return parameters
    }
}

/// A protocol value that can be part of a stack.
protocol StackLayer {
    func describe(into stack: inout StackDescription)
}

/// The description of a stack given as protocol values, top first.
func describeStack(_ protocols: [Any]) -> StackDescription {
    var stack = StackDescription()
    for item in protocols {
        (item as? any StackLayer)?.describe(into: &stack)
    }
    return stack
}

/// A queue for TLS verification blocks.
private let verifyQueue = DispatchQueue(label: "com.apple.network.verify", attributes: .concurrent)

/// Sets whether TLS asks the peer for a certificate: required, optional
/// (only visionOS has an optional request: elsewhere it isn't required) or
/// neither.
private func setPeerAuthentication(_ options: sec_protocol_options_t, required: Bool, optional: Bool) {
    #if os(visionOS)
    if optional {
        sec_protocol_options_set_peer_authentication_optional(options, true)
    } else {
        sec_protocol_options_set_peer_authentication_required(options, required)
    }
    #else
    sec_protocol_options_set_peer_authentication_required(options, required)
    #endif
}

/// Has TLS options call an async validator for each peer's trust.
private func setValidator(_ options: sec_protocol_options_t, _ handler: @escaping @isolated(any) @Sendable (sec_protocol_metadata_t, sec_trust_t) async -> Bool) {
    sec_protocol_options_set_verify_block(options, { metadata, trust, complete in
        nonisolated(unsafe) let complete = complete
        nonisolated(unsafe) let metadata = metadata
        nonisolated(unsafe) let trust = trust
        Task {
            complete(await handler(metadata, trust))
        }
    }, verifyQueue)
}

// MARK: - Protocols

/// The `Connectable` protocol.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public protocol Connectable {}

/// The error of an endpoint a connection can't use.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public struct UnexpectedEndpointType: Error {
    /// The endpoint (`NWEndpoint`).
    public let endpoint: NWEndpoint

    /// Creates an instance from the given `endpoint`.
    public init(endpoint: NWEndpoint) {
        self.endpoint = endpoint
    }
}

/// The `NetworkFixedWidthInteger` protocol.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public protocol NetworkFixedWidthInteger: FixedWidthInteger {
    /// Creates an instance from the given `bigEndian`.
    init(bigEndian: Self)
    /// The big endian (`Self`).
    var bigEndian: Self { get }
}

@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension UInt8: NetworkFixedWidthInteger {}
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension UInt16: NetworkFixedWidthInteger {}
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension UInt32: NetworkFixedWidthInteger {}
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension UInt64: NetworkFixedWidthInteger {}
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension Int8: NetworkFixedWidthInteger {}
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension Int16: NetworkFixedWidthInteger {}
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension Int32: NetworkFixedWidthInteger {}
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension Int64: NetworkFixedWidthInteger {}

/// The `NetworkMetadataProtocol` protocol.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public protocol NetworkMetadataProtocol {}

/// The `NetworkProtocolOptions` protocol.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public protocol NetworkProtocolOptions {
    /// The associated type `BelowProtocol`.
    associatedtype BelowProtocol
    /// The associated type `ProtocolStorage`.
    associatedtype ProtocolStorage: ConnectionStorage = DefaultProtocolStorage
    /// The associated type `Metadata`.
    associatedtype Metadata: NetworkMetadataProtocol
    /// An alias for `(content: T, metadata: Self.Metadata)`.
    typealias Message<T> = (content: T, metadata: Self.Metadata)
}

/// The `ConnectionStorage` protocol.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public protocol ConnectionStorage {
    /// Creates an instance.
    init()
}

/// The `DefaultProtocolStorage` structure.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public struct DefaultProtocolStorage: ConnectionStorage, Sendable {
    /// Creates an instance.
    public init() {}
}

/// The `OneToOneProtocol` protocol.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public protocol OneToOneProtocol: NetworkProtocolOptions {}

/// The `MultiplexProtocol` protocol.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public protocol MultiplexProtocol: NetworkProtocolOptions {}

/// The `StreamProtocol` protocol.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public protocol StreamProtocol: OneToOneProtocol {}

/// The `MessageProtocol` protocol.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public protocol MessageProtocol: OneToOneProtocol {
    /// The associated type `ContentType`.
    associatedtype ContentType
    /// The associated type `LegacyMessage`.
    associatedtype LegacyMessage
}

/// The `DatagramProtocol` protocol.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public protocol DatagramProtocol: MessageProtocol {}

/// Builds a stack: the application protocol, then any below it.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
@resultBuilder
public struct ProtocolStackBuilder<ApplicationProtocol, each P> where ApplicationProtocol: NetworkProtocolOptions, repeat each P: NetworkProtocolOptions {
    /// The `buildBlock` operation, returning `(ApplicationProtocol, repeat each P)`.
    public static func buildBlock(_ applicationProtocol: ApplicationProtocol, _ belowProtocols: repeat each P) -> (ApplicationProtocol, repeat each P) {
        (applicationProtocol, repeat each belowProtocols)
    }
}

/// Builds the protocol metadata to send with content.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
@resultBuilder
public struct ProtocolMetadataBuilder {
    /// The `buildBlock` operation, returning `[NWProtocolMetadata]`.
    public static func buildBlock(_ metadata: NWProtocolMetadata...) -> [NWProtocolMetadata] {
        metadata
    }
}

// MARK: - Parameters providers

/// The `NWParametersProvider` protocol.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public protocol NWParametersProvider {
    /// The parameters (`NWParameters`).
    var parameters: NWParameters { get }
    /// The `requiredInterface` operation, returning `Self`.
    func requiredInterface(_ interface: NWInterface) -> Self
    /// The `requiredInterfaceType` operation, returning `Self`.
    func requiredInterfaceType(_ type: NWInterface.InterfaceType) -> Self
    /// The `prohibitedInterfaces` operation, returning `Self`.
    func prohibitedInterfaces(_ interfaces: [NWInterface]) -> Self
    /// The `prohibitedInterfaceTypes` operation, returning `Self`.
    func prohibitedInterfaceTypes(_ types: [NWInterface.InterfaceType]) -> Self
    /// The `expensivePathsProhibited` operation, returning `Self`.
    func expensivePathsProhibited(_ prohibited: Bool) -> Self
    /// The `constrainedPathsProhibited` operation, returning `Self`.
    func constrainedPathsProhibited(_ prohibited: Bool) -> Self
    /// The `noProxiesPreferred` operation, returning `Self`.
    func noProxiesPreferred(_ preferred: Bool) -> Self
    /// The `localEndpoint` operation, returning `Self`.
    func localEndpoint(_ endpoint: NWEndpoint?) -> Self
    /// The `localPort` operation, returning `Self`.
    func localPort(_ port: NWEndpoint.Port) -> Self
    /// The `localEndpointReuseAllowed` operation, returning `Self`.
    func localEndpointReuseAllowed(_ allowed: Bool) -> Self
    /// The `localOnly` operation, returning `Self`.
    func localOnly(_ local: Bool) -> Self
    /// The `peerToPeerIncluded` operation, returning `Self`.
    func peerToPeerIncluded(_ included: Bool) -> Self
    /// The `dnssecValidationRequired` operation, returning `Self`.
    func dnssecValidationRequired(_ required: Bool) -> Self
    /// The `serviceClass` operation, returning `Self`.
    func serviceClass(_ serviceClass: NWParameters.ServiceClass) -> Self
    /// The `multipathServiceType` operation, returning `Self`.
    func multipathServiceType(_ type: NWParameters.MultipathServiceType) -> Self
    /// The `fastOpenAllowed` operation, returning `Self`.
    func fastOpenAllowed(_ allowed: Bool) -> Self
    /// The `expiredDNSBehavior` operation, returning `Self`.
    func expiredDNSBehavior(_ behavior: NWParameters.ExpiredDNSBehavior) -> Self
    /// The `ultraConstrainedPathsAllowed` operation, returning `Self`.
    func ultraConstrainedPathsAllowed(_ allowed: Bool) -> Self
}

/// Each setter changes the provider's parameters and answers the provider.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension NWParametersProvider {
    private func with(_ change: (NWParameters) -> Void) -> Self {
        change(parameters)
        return self
    }

    /// The `requiredInterface` operation, returning `Self`.
    public func requiredInterface(_ interface: NWInterface) -> Self {
        with { $0.requiredInterface = interface }
    }

    /// The `requiredInterfaceType` operation, returning `Self`.
    public func requiredInterfaceType(_ type: NWInterface.InterfaceType) -> Self {
        with { $0.requiredInterfaceType = type }
    }

    /// The `prohibitedInterfaces` operation, returning `Self`.
    public func prohibitedInterfaces(_ interfaces: [NWInterface]) -> Self {
        with { $0.prohibitedInterfaces = interfaces }
    }

    /// The `prohibitedInterfaceTypes` operation, returning `Self`.
    public func prohibitedInterfaceTypes(_ types: [NWInterface.InterfaceType]) -> Self {
        with { $0.prohibitedInterfaceTypes = types }
    }

    /// The `expensivePathsProhibited` operation, returning `Self`.
    public func expensivePathsProhibited(_ prohibited: Bool) -> Self {
        with { $0.prohibitExpensivePaths = prohibited }
    }

    /// The `constrainedPathsProhibited` operation, returning `Self`.
    public func constrainedPathsProhibited(_ prohibited: Bool) -> Self {
        with { $0.prohibitConstrainedPaths = prohibited }
    }

    /// The `noProxiesPreferred` operation, returning `Self`.
    public func noProxiesPreferred(_ noProxies: Bool) -> Self {
        with { $0.preferNoProxies = noProxies }
    }

    /// The `localEndpoint` operation, returning `Self`.
    public func localEndpoint(_ endpoint: NWEndpoint?) -> Self {
        with { $0.requiredLocalEndpoint = endpoint }
    }

    /// The `localPort` operation, returning `Self`.
    public func localPort(_ port: NWEndpoint.Port) -> Self {
        with { $0.requiredLocalEndpoint = .hostPort(host: .ipv6(.any), port: port) }
    }

    /// The `localEndpointReuseAllowed` operation, returning `Self`.
    public func localEndpointReuseAllowed(_ allowed: Bool) -> Self {
        with { $0.allowLocalEndpointReuse = allowed }
    }

    /// The `localOnly` operation, returning `Self`.
    public func localOnly(_ local: Bool) -> Self {
        with { $0.acceptLocalOnly = local }
    }

    /// The `peerToPeerIncluded` operation, returning `Self`.
    public func peerToPeerIncluded(_ included: Bool) -> Self {
        with { $0.includePeerToPeer = included }
    }

    /// The `dnssecValidationRequired` operation, returning `Self`.
    public func dnssecValidationRequired(_ required: Bool) -> Self {
        with { $0.requiresDNSSECValidation = required }
    }

    /// The `serviceClass` operation, returning `Self`.
    public func serviceClass(_ serviceClass: NWParameters.ServiceClass) -> Self {
        with { $0.serviceClass = serviceClass }
    }

    /// The `multipathServiceType` operation, returning `Self`.
    public func multipathServiceType(_ type: NWParameters.MultipathServiceType) -> Self {
        with { $0.multipathServiceType = type }
    }

    /// The `fastOpenAllowed` operation, returning `Self`.
    public func fastOpenAllowed(_ allowed: Bool) -> Self {
        with { $0.allowFastOpen = allowed }
    }

    /// The `expiredDNSBehavior` operation, returning `Self`.
    public func expiredDNSBehavior(_ behavior: NWParameters.ExpiredDNSBehavior) -> Self {
        with { $0.expiredDNSBehavior = behavior }
    }

    /// The `ultraConstrainedPathsAllowed` operation, returning `Self`.
    public func ultraConstrainedPathsAllowed(_ val: Bool) -> Self {
        with { $0.allowUltraConstrainedPaths = val }
    }
}

@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension NWParameters: NWParametersProvider {
    /// The parameters (`NWParameters`).
    @available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
    final public var parameters: NWParameters { self }
}

/// Parameters of a protocol stack, with the stack's description for the
/// connections made with them.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public struct NWParametersBuilder<Top, each P>: NWParametersProvider where Top: NetworkProtocolOptions, repeat each P: NetworkProtocolOptions {
    /// The parameters (`NWParameters`).
    public var parameters: NWParameters
    let stack: StackDescription

    private init(stack: StackDescription, initial: NWParameters?) {
        self.stack = stack
        parameters = stack.makeParameters(from: initial)
    }

    /// The stack of the builder's tuple (the top protocol and those below),
    /// taken as Any: its elements are read with a mirror.
    private static func describe(_ protocols: Any) -> StackDescription {
        describeStack(Mirror(reflecting: protocols).children.map(\.value))
    }

    /// The `parameters` operation, returning `(Top, repeat each P)) -> NWParametersBuilder<Top, repeat each P>`.
    public static func parameters(@ProtocolStackBuilder<Top, repeat each P> _ builder: () -> (Top, repeat each P)) -> NWParametersBuilder<Top, repeat each P> {
        NWParametersBuilder(stack: describe(builder()), initial: nil)
    }

    /// The `parameters` operation, returning `(Top, repeat each P)) -> NWParametersBuilder<Top, repeat each P>`.
    public static func parameters(initialParameters: NWParameters, @ProtocolStackBuilder<Top, repeat each P> _ builder: () -> (Top, repeat each P)) -> NWParametersBuilder<Top, repeat each P> {
        NWParametersBuilder(stack: describe(builder()), initial: initialParameters)
    }

    /// Creates an instance from the given `auto`.
    public init(auto: () -> (Top, repeat each P)) {
        self.init(stack: Self.describe(auto()), initial: nil)
    }

    /// Creates an instance.
    public init(@ProtocolStackBuilder<Top, repeat each P> _ builder: () -> (Top, repeat each P)) {
        self.init(stack: Self.describe(builder()), initial: nil)
    }
}

// MARK: - Metadata of the stacks' protocols

/// Metadata made from what a receive gave.
protocol ReceivedMetadata {
    static func make(endOfStream: Bool, isComplete: Bool, context: NWConnection.ContentContext?) -> Self
}

private func otherMetadata(_ context: NWConnection.ContentContext?) -> [NWProtocolMetadata] {
    context?.protocolMetadata ?? []
}

// MARK: - IP

/// The `IP` structure.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public struct IP: NetworkProtocolOptions, StackLayer {
    /// The `Metadata` structure.
    public struct Metadata: NetworkMetadataProtocol, ReceivedMetadata {
        /// The other (`[NWProtocolMetadata]`).
        public let other: [NWProtocolMetadata]

        static func make(endOfStream: Bool, isComplete: Bool, context: NWConnection.ContentContext?) -> Metadata {
            Metadata(other: otherMetadata(context))
        }
    }

    private var settings: [(NWProtocolIP.Options) -> Void] = []

    /// Creates an instance.
    public init() {}

    private func with(_ setting: @escaping (NWProtocolIP.Options) -> Void) -> IP {
        var copy = self
        copy.settings.append(setting)
        return copy
    }

    /// The `version` operation, returning `IP`.
    public func version(_ version: NWProtocolIP.Options.Version) -> IP { with { $0.version = version } }
    /// The `hopLimit` operation, returning `IP`.
    public func hopLimit(_ limit: UInt8) -> IP { with { $0.hopLimit = limit } }
    /// The `minimumMTU` operation, returning `IP`.
    public func minimumMTU(_ useMinimumMTU: Bool) -> IP { with { $0.useMinimumMTU = useMinimumMTU } }
    /// The `fragmentationDisabled` operation, returning `IP`.
    public func fragmentationDisabled(_ dontFragment: Bool) -> IP { with { $0.disableFragmentation = dontFragment } }
    /// The `receiveTimeCalculated` operation, returning `IP`.
    public func receiveTimeCalculated(_ calculateReceiveTime: Bool) -> IP { with { $0.shouldCalculateReceiveTime = calculateReceiveTime } }
    /// The `localAddressPreference` operation, returning `IP`.
    public func localAddressPreference(_ preference: NWProtocolIP.Options.AddressPreference) -> IP { with { $0.localAddressPreference = preference } }
    /// The `multicastLoopbackDisabled` operation, returning `IP`.
    public func multicastLoopbackDisabled(_ disableMulticastLoopback: Bool) -> IP { with { $0.disableMulticastLoopback = disableMulticastLoopback } }

    /// An alias for `Void`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias BelowProtocol = Void
    /// An alias for `DefaultProtocolStorage`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias ProtocolStorage = DefaultProtocolStorage

    func describe(into stack: inout StackDescription) {
        stack.ipSettings.append(contentsOf: settings)
    }
}

// MARK: - TCP

/// The `TCP` structure.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public struct TCP: StreamProtocol, StackLayer {
    /// The `Metadata` structure.
    public struct Metadata: NetworkMetadataProtocol, ReceivedMetadata {
        /// The end of stream (`Bool`).
        public let endOfStream: Bool
        /// The other (`[NWProtocolMetadata]`).
        public let other: [NWProtocolMetadata]

        static func make(endOfStream: Bool, isComplete: Bool, context: NWConnection.ContentContext?) -> Metadata {
            Metadata(endOfStream: endOfStream, other: otherMetadata(context))
        }
    }

    private var settings: [(NWProtocolTCP.Options) -> Void] = []
    private var below = IP()

    /// Creates an instance.
    public init() {}

    /// Creates an instance.
    public init(@ProtocolStackBuilder<IP> _ builder: () -> IP) {
        below = builder()
    }

    private func with(_ setting: @escaping (NWProtocolTCP.Options) -> Void) -> TCP {
        var copy = self
        copy.settings.append(setting)
        return copy
    }

    /// The `noDelay` operation, returning `TCP`.
    public func noDelay(_ noDelay: Bool) -> TCP { with { $0.noDelay = noDelay } }
    /// The `noPush` operation, returning `TCP`.
    public func noPush(_ noPush: Bool) -> TCP { with { $0.noPush = noPush } }
    /// The `noOptions` operation, returning `TCP`.
    public func noOptions(_ noOptions: Bool) -> TCP { with { $0.noOptions = noOptions } }

    /// The `keepalive` operation, returning `TCP`.
    public func keepalive(idleTimeInSeconds: UInt32, count: UInt32, intervalInSeconds: UInt32) -> TCP {
        with {
            $0.enableKeepalive = true
            $0.keepaliveIdle = Int(idleTimeInSeconds)
            $0.keepaliveCount = Int(count)
            $0.keepaliveInterval = Int(intervalInSeconds)
        }
    }

    /// The `maximumSegmentSize` operation, returning `TCP`.
    public func maximumSegmentSize(_ bytes: UInt32) -> TCP { with { $0.maximumSegmentSize = Int(bytes) } }
    /// The `connectionTimeout` operation, returning `TCP`.
    public func connectionTimeout(_ timeout: UInt32) -> TCP { with { $0.connectionTimeout = Int(timeout) } }
    /// The `persistTimeout` operation, returning `TCP`.
    public func persistTimeout(_ timeout: UInt32) -> TCP { with { $0.persistTimeout = Int(timeout) } }
    /// The `retransmitConnectionDropTime` operation, returning `TCP`.
    public func retransmitConnectionDropTime(_ timeout: UInt32) -> TCP { with { $0.connectionDropTime = Int(timeout) } }
    /// The `retransmitFinDrop` operation, returning `TCP`.
    public func retransmitFinDrop(_ drop: Bool) -> TCP { with { $0.retransmitFinDrop = drop } }
    /// The `ackStretchingDisabled` operation, returning `TCP`.
    public func ackStretchingDisabled(_ disableAckStretching: Bool) -> TCP { with { $0.disableAckStretching = disableAckStretching } }
    /// The `ecnDisabled` operation, returning `TCP`.
    public func ecnDisabled(_ disableECN: Bool) -> TCP { with { $0.disableECN = disableECN } }
    /// The `fastOpenAllowed` operation, returning `TCP`.
    public func fastOpenAllowed(_ allowed: Bool) -> TCP { with { $0.enableFastOpen = allowed } }

    /// An alias for `IP`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias BelowProtocol = IP
    /// An alias for `DefaultProtocolStorage`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias ProtocolStorage = DefaultProtocolStorage

    func describe(into stack: inout StackDescription) {
        let settings = self.settings
        stack.layers.append(.stream)
        stack.transport = {
            let options = NWProtocolTCP.Options()
            settings.forEach { $0(options) }
            return options
        }
        below.describe(into: &stack)
    }
}

// MARK: - UDP

/// The `UDP` structure.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public struct UDP: DatagramProtocol, StackLayer {
    /// The `Metadata` structure.
    public struct Metadata: NetworkMetadataProtocol, ReceivedMetadata {
        /// The other (`[NWProtocolMetadata]`).
        public let other: [NWProtocolMetadata]

        static func make(endOfStream: Bool, isComplete: Bool, context: NWConnection.ContentContext?) -> Metadata {
            Metadata(other: otherMetadata(context))
        }
    }

    /// An alias for `Data`.
    public typealias ContentType = Data

    private var settings: [(NWProtocolUDP.Options) -> Void] = []
    private var below = IP()

    /// Creates an instance.
    public init() {}

    /// Creates an instance.
    public init(@ProtocolStackBuilder<IP> _ builder: () -> IP) {
        below = builder()
    }

    /// The `noChecksumPreferred` operation, returning `UDP`.
    public func noChecksumPreferred(_ noChecksum: Bool) -> UDP {
        var copy = self
        copy.settings.append { $0.preferNoChecksum = noChecksum }
        return copy
    }

    /// An alias for `IP`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias BelowProtocol = IP
    /// An alias for `(content: Data, metadata: [NWProtocolMetadata]?)`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias LegacyMessage = (content: Data, metadata: [NWProtocolMetadata]?)
    /// An alias for `DefaultProtocolStorage`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias ProtocolStorage = DefaultProtocolStorage

    func describe(into stack: inout StackDescription) {
        let settings = self.settings
        stack.layers.append(.datagram)
        stack.transport = {
            let options = NWProtocolUDP.Options()
            settings.forEach { $0(options) }
            return options
        }
        below.describe(into: &stack)
    }
}

// MARK: - TLS

/// The `TLS` structure.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public struct TLS: StreamProtocol, StackLayer {
    /// The `Metadata` structure.
    public struct Metadata: NetworkMetadataProtocol, ReceivedMetadata {
        /// The end of stream (`Bool`).
        public let endOfStream: Bool
        /// The other (`[NWProtocolMetadata]`).
        public let other: [NWProtocolMetadata]

        static func make(endOfStream: Bool, isComplete: Bool, context: NWConnection.ContentContext?) -> Metadata {
            Metadata(endOfStream: endOfStream, other: otherMetadata(context))
        }
    }

    private var settings: [(sec_protocol_options_t) -> Void] = []
    private var below = TCP()

    /// Creates an instance.
    public init() {}

    /// Creates an instance.
    public init(@ProtocolStackBuilder<TCP> _ builder: () -> TCP) {
        below = builder()
    }

    private func with(_ setting: @escaping (sec_protocol_options_t) -> Void) -> TLS {
        var copy = self
        copy.settings.append(setting)
        return copy
    }

    /// The `localIdentity` operation, returning `TLS`.
    public func localIdentity(_ identity: sec_identity_t) -> TLS {
        with { sec_protocol_options_set_local_identity($0, identity) }
    }

    /// The `certificateValidator` operation, returning `Bool) -> TLS`.
    public func certificateValidator(@_inheritActorContext _ handler: @escaping @isolated(any) @Sendable (sec_protocol_metadata_t, sec_trust_t) async -> Bool) -> TLS {
        with { setValidator($0, handler) }
    }

    /// The `PeerAuthentication` enumeration.
    public enum PeerAuthentication {
        /// The none case.
        case none
        /// The optional case.
        case optional
        /// The required case.
        case required
    }

    /// The `peerAuthentication` operation, returning `TLS`.
    public func peerAuthentication(_ preference: PeerAuthentication) -> TLS {
        with { setPeerAuthentication($0, required: preference == .required, optional: preference == .optional) }
    }

    /// The `applicationProtocols` operation, returning `TLS`.
    public func applicationProtocols(_ protocols: [String]) -> TLS {
        with { options in protocols.forEach { sec_protocol_options_add_tls_application_protocol(options, $0) } }
    }

    /// The `cipherSuites` operation, returning `TLS`.
    public func cipherSuites(_ suites: [tls_ciphersuite_t]) -> TLS {
        with { options in suites.forEach { sec_protocol_options_append_tls_ciphersuite(options, $0) } }
    }

    /// The `cipherSuiteGroups` operation, returning `TLS`.
    public func cipherSuiteGroups(_ groups: [tls_ciphersuite_group_t]) -> TLS {
        with { options in groups.forEach { sec_protocol_options_append_tls_ciphersuite_group(options, $0) } }
    }

    /// TLS 1.3 early data; the C API has no switch for it, so this asks
    /// for it with the session tickets it needs.
    public func earlyDataEnabled(_ enabled: Bool) -> TLS {
        with { sec_protocol_options_set_tls_tickets_enabled($0, enabled) }
    }

    /// The `ticketsEnabled` operation, returning `TLS`.
    public func ticketsEnabled(_ enabled: Bool) -> TLS {
        with { sec_protocol_options_set_tls_tickets_enabled($0, enabled) }
    }

    /// The `version` operation, returning `TLS`.
    public func version(min: tls_protocol_version_t? = nil, max: tls_protocol_version_t? = nil) -> TLS {
        with { options in
            if let min { sec_protocol_options_set_min_tls_protocol_version(options, min) }
            if let max { sec_protocol_options_set_max_tls_protocol_version(options, max) }
        }
    }

    /// The `version` operation, returning `TLS`.
    @available(*, unavailable, message: "Pass a minimum or maximum version")
    public func version() -> TLS { self }

    /// An alias for `TCP`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias BelowProtocol = TCP
    /// An alias for `DefaultProtocolStorage`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias ProtocolStorage = DefaultProtocolStorage

    func describe(into stack: inout StackDescription) {
        let settings = self.settings
        stack.layers.append(.stream)
        stack.application.append {
            let options = NWProtocolTLS.Options()
            settings.forEach { $0(options.securityProtocolOptions) }
            return options
        }
        below.describe(into: &stack)
    }
}

// MARK: - DTLS

/// The `DTLS` structure.
@available(macOS 27.0, iOS 27.0, watchOS 27.0, tvOS 27.0, visionOS 27.0, *)
public struct DTLS: DatagramProtocol, StackLayer {
    /// The `Metadata` structure.
    public struct Metadata: NetworkMetadataProtocol, ReceivedMetadata {
        /// The other (`[NWProtocolMetadata]`).
        public let other: [NWProtocolMetadata]

        static func make(endOfStream: Bool, isComplete: Bool, context: NWConnection.ContentContext?) -> Metadata {
            Metadata(other: otherMetadata(context))
        }
    }

    private var settings: [(sec_protocol_options_t) -> Void] = []
    private var below = UDP()

    /// Creates an instance.
    public init() {}

    /// Creates an instance.
    public init(@ProtocolStackBuilder<UDP> _ builder: () -> UDP) {
        below = builder()
    }

    private func with(_ setting: @escaping (sec_protocol_options_t) -> Void) -> DTLS {
        var copy = self
        copy.settings.append(setting)
        return copy
    }

    /// The `localIdentity` operation, returning `DTLS`.
    public func localIdentity(_ identity: sec_identity_t) -> DTLS {
        with { sec_protocol_options_set_local_identity($0, identity) }
    }

    /// The `certificateValidator` operation, returning `Bool) -> DTLS`.
    public func certificateValidator(@_inheritActorContext _ handler: @escaping @isolated(any) @Sendable (sec_protocol_metadata_t, sec_trust_t) async -> Bool) -> DTLS {
        with { setValidator($0, handler) }
    }

    /// The `PeerAuthentication` enumeration.
    public enum PeerAuthentication {
        /// The none case.
        case none
        /// The optional case.
        case optional
        /// The required case.
        case required
    }

    /// The `peerAuthentication` operation, returning `DTLS`.
    public func peerAuthentication(_ preference: PeerAuthentication) -> DTLS {
        with { setPeerAuthentication($0, required: preference == .required, optional: preference == .optional) }
    }

    /// The `applicationProtocols` operation, returning `DTLS`.
    public func applicationProtocols(_ protocols: [String]) -> DTLS {
        with { options in protocols.forEach { sec_protocol_options_add_tls_application_protocol(options, $0) } }
    }

    /// The `cipherSuites` operation, returning `DTLS`.
    public func cipherSuites(_ suites: [tls_ciphersuite_t]) -> DTLS {
        with { options in suites.forEach { sec_protocol_options_append_tls_ciphersuite(options, $0) } }
    }

    /// The `cipherSuiteGroups` operation, returning `DTLS`.
    public func cipherSuiteGroups(_ groups: [tls_ciphersuite_group_t]) -> DTLS {
        with { options in groups.forEach { sec_protocol_options_append_tls_ciphersuite_group(options, $0) } }
    }

    /// The `earlyDataEnabled` operation, returning `DTLS`.
    public func earlyDataEnabled(_ enabled: Bool) -> DTLS {
        with { sec_protocol_options_set_tls_tickets_enabled($0, enabled) }
    }

    /// The `ticketsEnabled` operation, returning `DTLS`.
    public func ticketsEnabled(_ enabled: Bool) -> DTLS {
        with { sec_protocol_options_set_tls_tickets_enabled($0, enabled) }
    }

    /// The `version` operation, returning `DTLS`.
    public func version(min: tls_protocol_version_t? = nil, max: tls_protocol_version_t? = nil) -> DTLS {
        with { options in
            if let min { sec_protocol_options_set_min_tls_protocol_version(options, min) }
            if let max { sec_protocol_options_set_max_tls_protocol_version(options, max) }
        }
    }

    /// The `version` operation, returning `DTLS`.
    @available(*, unavailable, message: "Pass a minimum or maximum version")
    public func version() -> DTLS { self }

    /// An alias for `UDP`.
    @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
    public typealias BelowProtocol = UDP
    /// An alias for `Data`.
    @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
    public typealias ContentType = Data
    /// An alias for `(content: Data, metadata: [NWProtocolMetadata]?)`.
    @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
    public typealias LegacyMessage = (content: Data, metadata: [NWProtocolMetadata]?)
    /// An alias for `DefaultProtocolStorage`.
    @available(macOS 27.0, iOS 27.0, tvOS 27.0, watchOS 27.0, visionOS 27.0, *)
    public typealias ProtocolStorage = DefaultProtocolStorage

    func describe(into stack: inout StackDescription) {
        let settings = self.settings
        stack.layers.append(.datagram)
        stack.application.append {
            let options = NWProtocolTLS.Options()
            settings.forEach { $0(options.securityProtocolOptions) }
            return options
        }
        below.describe(into: &stack)
    }
}

// MARK: - QUIC

/// The `QUIC` structure.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public struct QUIC: MultiplexProtocol, StackLayer {
    /// The `Metadata` structure.
    public struct Metadata: NetworkMetadataProtocol {}

    private let alpn: [String]
    fileprivate var settings: [(NWProtocolQUIC.Options) -> Void] = []

    /// Creates an instance from the given `alpn`.
    public init(alpn: [String]) {
        self.alpn = alpn
    }

    /// QUIC on the UDP given; its options are QUIC's own here.
    public init(alpn: [String], @ProtocolStackBuilder<UDP> _ builder: () -> UDP) {
        self.alpn = alpn
        _ = builder()
    }

    /// The `ProtocolStorage` structure.
    public struct ProtocolStorage: ConnectionStorage {
        /// Creates an instance.
        public init() {}
    }

    fileprivate func with(_ setting: @escaping (NWProtocolQUIC.Options) -> Void) -> QUIC {
        var copy = self
        copy.settings.append(setting)
        return copy
    }

    /// The `idleTimeout` operation, returning `QUIC`.
    public func idleTimeout(_ timeout: Int) -> QUIC { with { $0.idleTimeout = timeout } }
    /// The `maxUDPPayloadSize` operation, returning `QUIC`.
    public func maxUDPPayloadSize(_ size: Int) -> QUIC { with { $0.maxUDPPayloadSize = size } }
    /// The `initialMaxData` operation, returning `QUIC`.
    public func initialMaxData(_ initialMaxData: Int) -> QUIC { with { $0.initialMaxData = initialMaxData } }
    /// The `initialMaxStreamDataBidirectionalRemote` operation, returning `QUIC`.
    public func initialMaxStreamDataBidirectionalRemote(_ initialMaxStreamDataBidiRemote: Int) -> QUIC { with { $0.initialMaxStreamDataBidirectionalRemote = initialMaxStreamDataBidiRemote } }
    /// The `initialMaxStreamDataBidirectionalLocal` operation, returning `QUIC`.
    public func initialMaxStreamDataBidirectionalLocal(_ initialMaxStreamDataBidiLocal: Int) -> QUIC { with { $0.initialMaxStreamDataBidirectionalLocal = initialMaxStreamDataBidiLocal } }
    /// The `initialMaxStreamDataUnidirectional` operation, returning `QUIC`.
    public func initialMaxStreamDataUnidirectional(_ initialMaxStreamDataUni: Int) -> QUIC { with { $0.initialMaxStreamDataUnidirectional = initialMaxStreamDataUni } }
    /// The `initialMaxBidirectionalStreams` operation, returning `QUIC`.
    public func initialMaxBidirectionalStreams(_ initialMaxStreamsBidi: Int) -> QUIC { with { $0.initialMaxStreamsBidirectional = initialMaxStreamsBidi } }
    /// The `initialMaxUnidirectionalStreams` operation, returning `QUIC`.
    public func initialMaxUnidirectionalStreams(_ initialMaxStreamDataUni: Int) -> QUIC { with { $0.initialMaxStreamsUnidirectional = initialMaxStreamDataUni } }
    /// The `maxDatagramFrameSize` operation, returning `QUIC`.
    public func maxDatagramFrameSize(_ size: Int) -> QUIC { with { $0.maxDatagramFrameSize = size } }

    /// The tls (`TLS`).
    public var tls: TLS { TLS(quic: self) }

    /// QUIC's TLS settings.
    public struct TLS {
        fileprivate let quic: QUIC

        private func with(_ setting: @escaping (sec_protocol_options_t) -> Void) -> QUIC {
            quic.with { setting($0.securityProtocolOptions) }
        }

        /// The `localIdentity` operation, returning `QUIC`.
        public func localIdentity(_ identity: sec_identity_t) -> QUIC {
            with { sec_protocol_options_set_local_identity($0, identity) }
        }

        /// The `certificateValidator` operation, returning `Bool) -> QUIC`.
        public func certificateValidator(@_inheritActorContext _ handler: @escaping @isolated(any) @Sendable (sec_protocol_metadata_t, sec_trust_t) async -> Bool) -> QUIC {
            with { setValidator($0, handler) }
        }

        /// The `peerAuthentication` operation, returning `QUIC`.
        public func peerAuthentication(_ preference: Network.TLS.PeerAuthentication) -> QUIC {
            with { setPeerAuthentication($0, required: preference == .required, optional: preference == .optional) }
        }

        /// The `cipherSuites` operation, returning `QUIC`.
        public func cipherSuites(_ suites: [tls_ciphersuite_t]) -> QUIC {
            with { options in suites.forEach { sec_protocol_options_append_tls_ciphersuite(options, $0) } }
        }

        /// The `ciphersuiteGroups` operation, returning `QUIC`.
        public func ciphersuiteGroups(_ groups: [tls_ciphersuite_group_t]) -> QUIC {
            with { options in groups.forEach { sec_protocol_options_append_tls_ciphersuite_group(options, $0) } }
        }
    }

    /// An alias for `UDP`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias BelowProtocol = UDP

    /// The QUIC options of the connection.
    func makeOptions() -> NWProtocolQUIC.Options {
        let options = NWProtocolQUIC.Options(alpn: alpn)
        settings.forEach { $0(options) }
        return options
    }

    func describe(into stack: inout StackDescription) {
        stack.layers.append(.quic)
        stack.transport = { self.makeOptions() }
    }
}

/// A stream of a QUIC connection.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public struct QUICStream: StreamProtocol, StackLayer {
    /// The `Metadata` structure.
    public struct Metadata: NetworkMetadataProtocol, ReceivedMetadata {
        /// The end of stream (`Bool`).
        public let endOfStream: Bool
        /// The other (`[NWProtocolMetadata]`).
        public let other: [NWProtocolMetadata]

        static func make(endOfStream: Bool, isComplete: Bool, context: NWConnection.ContentContext?) -> Metadata {
            Metadata(endOfStream: endOfStream, other: otherMetadata(context))
        }
    }

    /// The `Directionality` enumeration.
    public enum Directionality: Equatable {
        /// The unidirectional case.
        case unidirectional
        /// The bidirectional case.
        case bidirectional
    }

    /// The `Initiator` enumeration.
    public enum Initiator: Equatable {
        /// The client case.
        case client
        /// The server case.
        case server
    }

    let directionality: Directionality

    init(directionality: Directionality = .bidirectional) {
        self.directionality = directionality
    }

    /// An alias for `Void`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias BelowProtocol = Void
    /// An alias for `DefaultProtocolStorage`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias ProtocolStorage = DefaultProtocolStorage

    func describe(into stack: inout StackDescription) {
        stack.layers.append(.stream)
    }
}

/// The datagrams of a QUIC connection.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public struct QUICDatagram: DatagramProtocol, StackLayer {
    /// The `Metadata` structure.
    public struct Metadata: NetworkMetadataProtocol, ReceivedMetadata {
        /// The other (`[NWProtocolMetadata]`).
        public let other: [NWProtocolMetadata]

        static func make(endOfStream: Bool, isComplete: Bool, context: NWConnection.ContentContext?) -> Metadata {
            Metadata(other: otherMetadata(context))
        }
    }

    /// An alias for `Data`.
    public typealias ContentType = Data

    init() {}

    /// An alias for `Void`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias BelowProtocol = Void
    /// An alias for `(content: Data, metadata: [NWProtocolMetadata]?)`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias LegacyMessage = (content: Data, metadata: [NWProtocolMetadata]?)
    /// An alias for `DefaultProtocolStorage`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias ProtocolStorage = DefaultProtocolStorage

    func describe(into stack: inout StackDescription) {
        stack.layers.append(.datagram)
    }
}

// MARK: - TLV

/// Messages of a type and a length before their value, framed in Swift.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public struct TLV: MessageProtocol, StackLayer {
    /// The `Metadata` structure.
    public struct Metadata: NetworkMetadataProtocol {
        /// The type (`Int`).
        public let type: Int
        /// The length (`Int`).
        public let length: Int
        /// Whether the value is complete.
        public let isComplete: Bool
        /// The last message (`Bool`).
        public let lastMessage: Bool
        /// The other (`[NWProtocolMetadata]`).
        public let other: [NWProtocolMetadata]
    }

    private let typeSize: Int
    private let lengthSize: Int
    private let below: Any

    /// Creates an instance.
    public init<BelowProtocol>(@ProtocolStackBuilder<BelowProtocol> _ builder: () -> BelowProtocol) where BelowProtocol: StreamProtocol {
        self.init(typeSize: 4, lengthSize: 4, below: builder())
    }

    /// Creates an instance.
    public init<BelowProtocol>(@ProtocolStackBuilder<BelowProtocol> _ builder: () -> BelowProtocol) where BelowProtocol: MessageProtocol {
        self.init(typeSize: 4, lengthSize: 4, below: builder())
    }

    /// Creates an instance from the given `type`, `length`.
    public init<T, L, BelowProtocol>(type: T.Type, length: L.Type, @ProtocolStackBuilder<BelowProtocol> _ builder: () -> BelowProtocol) where T: Sendable, T: UnsignedInteger, L: Sendable, L: UnsignedInteger, BelowProtocol: StreamProtocol {
        self.init(typeSize: MemoryLayout<T>.size, lengthSize: MemoryLayout<L>.size, below: builder())
    }

    /// Creates an instance from the given `type`, `length`.
    public init<T, L, BelowProtocol>(type: T.Type, length: L.Type, @ProtocolStackBuilder<BelowProtocol> _ builder: () -> BelowProtocol) where T: Sendable, T: UnsignedInteger, L: Sendable, L: UnsignedInteger, BelowProtocol: MessageProtocol {
        self.init(typeSize: MemoryLayout<T>.size, lengthSize: MemoryLayout<L>.size, below: builder())
    }

    private init(typeSize: Int, lengthSize: Int, below: Any) {
        self.typeSize = Swift.min(Swift.max(typeSize, 1), 8)
        self.lengthSize = Swift.min(Swift.max(lengthSize, 1), 8)
        self.below = below
    }

    /// An alias for `any NetworkProtocolOptions`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias BelowProtocol = any NetworkProtocolOptions
    /// An alias for `Data`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias ContentType = Data
    /// An alias for `(type: Int, content: Data, metadata: [NWProtocolMetadata]?, isFinal: Bool)`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias LegacyMessage = (type: Int, content: Data, metadata: [NWProtocolMetadata]?, isFinal: Bool)
    /// An alias for `DefaultProtocolStorage`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias ProtocolStorage = DefaultProtocolStorage

    func describe(into stack: inout StackDescription) {
        stack.layers.append(.tlv)
        stack.framing = .tlv(typeSize: typeSize, lengthSize: lengthSize)
        (below as? any StackLayer)?.describe(into: &stack)
    }
}

// MARK: - Coder

/// Codable values sent as messages, encoded and decoded with a coder.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public struct Coder<Sending, Receiving, CoderType>: MessageProtocol, StackLayer where Sending: Encodable, Receiving: Decodable, CoderType: NetworkCoder {
    /// The `Metadata` structure.
    public struct Metadata: NetworkMetadataProtocol {
        /// Whether the value is complete.
        public let isComplete: Bool
        /// The last message (`Bool`).
        public let lastMessage: Bool
        /// The other (`[NWProtocolMetadata]`).
        public let other: [NWProtocolMetadata]
    }

    /// An alias for `Receiving`.
    public typealias ContentType = Receiving

    private let coder: CoderType
    private let below: Any

    private init(coder: CoderType, below: Any) {
        self.coder = coder
        self.below = below
    }

    /// Creates an instance from the given `sending`, `receiving`, `using`.
    public init<BelowProtocol>(sending: Sending.Type, receiving: Receiving.Type, using: CoderType, @ProtocolStackBuilder<BelowProtocol> _ builder: () -> BelowProtocol) where BelowProtocol: StreamProtocol {
        self.init(coder: using, below: builder())
    }

    /// Creates an instance from the given `sending`, `receiving`, `using`.
    public init<BelowProtocol>(sending: Sending.Type, receiving: Receiving.Type, using: CoderType, @ProtocolStackBuilder<BelowProtocol> _ builder: () -> BelowProtocol) where BelowProtocol: DatagramProtocol {
        self.init(coder: using, below: builder())
    }

    /// Creates an instance from the given `receiving`, `sending`, `using`.
    public init<BelowProtocol>(receiving: Receiving.Type, sending: Sending.Type, using: CoderType, @ProtocolStackBuilder<BelowProtocol> _ builder: () -> BelowProtocol) where BelowProtocol: StreamProtocol {
        self.init(coder: using, below: builder())
    }

    /// Creates an instance from the given `receiving`, `sending`, `using`.
    public init<BelowProtocol>(receiving: Receiving.Type, sending: Sending.Type, using: CoderType, @ProtocolStackBuilder<BelowProtocol> _ builder: () -> BelowProtocol) where BelowProtocol: DatagramProtocol {
        self.init(coder: using, below: builder())
    }

    /// An alias for `any NetworkProtocolOptions`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias BelowProtocol = any NetworkProtocolOptions
    /// An alias for `(content: ContentType, metadata: [NWProtocolMetadata]?, isFinal: Bool)`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias LegacyMessage = (content: ContentType, metadata: [NWProtocolMetadata]?, isFinal: Bool)
    /// An alias for `DefaultProtocolStorage`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias ProtocolStorage = DefaultProtocolStorage

    func describe(into stack: inout StackDescription) {
        let coder = self.coder
        stack.layers.append(.coder)
        stack.framing = .coder(
            encode: { value in
                guard let value = value as? Sending else { throw NWError.posix(.EINVAL) }
                return try coder.makeEncoder().encode(value)
            },
            decode: { data in try coder.makeDecoder().decode(Receiving.self, from: data) }
        )
        (below as? any StackLayer)?.describe(into: &stack)
    }
}

@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension Coder where Sending: Decodable, Sending == Receiving {
    /// Creates an instance from the given `using`.
    public init<BelowProtocol>(_ type: Sending.Type, using: CoderType, @ProtocolStackBuilder<BelowProtocol> _ builder: () -> BelowProtocol) where BelowProtocol: StreamProtocol {
        self.init(sending: type, receiving: type, using: using, builder)
    }

    /// Creates an instance from the given `using`.
    public init<BelowProtocol>(_ type: Sending.Type, using: CoderType, @ProtocolStackBuilder<BelowProtocol> _ builder: () -> BelowProtocol) where BelowProtocol: DatagramProtocol {
        self.init(sending: type, receiving: type, using: using, builder)
    }
}

// MARK: - WebSocket

/// The `WebSocket` structure.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public struct WebSocket: MessageProtocol, StackLayer {
    /// The `Metadata` structure.
    public struct Metadata: NetworkMetadataProtocol {
        /// The opcode (`NWProtocolWebSocket.Opcode`).
        public let opcode: NWProtocolWebSocket.Opcode
        /// The close code (`NWProtocolWebSocket.CloseCode?`).
        public let closeCode: NWProtocolWebSocket.CloseCode?
        /// Whether the value is complete.
        public let isComplete: Bool
        /// The last message (`Bool`).
        public let lastMessage: Bool
        /// The other (`[NWProtocolMetadata]`).
        public let other: [NWProtocolMetadata]
    }

    private var settings: [(NWProtocolWebSocket.Options) -> Void] = []
    private let below: Any

    /// Creates an instance.
    public init<BelowProtocol>(@ProtocolStackBuilder<BelowProtocol> _ builder: () -> BelowProtocol) where BelowProtocol: StreamProtocol {
        below = builder()
    }

    /// Creates an instance.
    public init<BelowProtocol>(@ProtocolStackBuilder<BelowProtocol> _ builder: () -> BelowProtocol) where BelowProtocol: MessageProtocol {
        below = builder()
    }

    private func with(_ setting: @escaping (NWProtocolWebSocket.Options) -> Void) -> WebSocket {
        var copy = self
        copy.settings.append(setting)
        return copy
    }

    /// The `additionalHeaders` operation, returning `WebSocket`.
    public func additionalHeaders(_ headers: [(name: String, value: String)]) -> WebSocket { with { $0.setAdditionalHeaders(headers) } }
    /// The `subprotocols` operation, returning `WebSocket`.
    public func subprotocols(_ subprotocols: [String]) -> WebSocket { with { $0.setSubprotocols(subprotocols) } }
    /// The `autoReplyPing` operation, returning `WebSocket`.
    public func autoReplyPing(_ reply: Bool) -> WebSocket { with { $0.autoReplyPing = reply } }
    /// The `skipHandshake` operation, returning `WebSocket`.
    public func skipHandshake(_ skip: Bool) -> WebSocket { with { $0.skipHandshake = skip } }
    /// The `maximumMessageSize` operation, returning `WebSocket`.
    public func maximumMessageSize(_ size: Int) -> WebSocket { with { $0.maximumMessageSize = size } }

    /// An alias for `any NetworkProtocolOptions`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias BelowProtocol = any NetworkProtocolOptions
    /// An alias for `Data`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias ContentType = Data
    /// An alias for `(type: NWProtocolWebSocket.Opcode, content: Data, metadata: [NWProtocolMetadata]?, isFinal: Bool)`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias LegacyMessage = (type: NWProtocolWebSocket.Opcode, content: Data, metadata: [NWProtocolMetadata]?, isFinal: Bool)
    /// An alias for `DefaultProtocolStorage`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias ProtocolStorage = DefaultProtocolStorage

    func describe(into stack: inout StackDescription) {
        let settings = self.settings
        stack.layers.append(.webSocket)
        stack.application.append {
            let options = NWProtocolWebSocket.Options()
            settings.forEach { $0(options) }
            return options
        }
        (below as? any StackLayer)?.describe(into: &stack)
    }
}

// MARK: - Framer

/// The `FramerProtocol` protocol.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public protocol FramerProtocol {
    /// The definition (`NWProtocolFramer.Definition`).
    static var definition: NWProtocolFramer.Definition { get }
}

/// The `Framer` structure.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public struct Framer<T>: MessageProtocol, StackLayer where T: FramerProtocol {
    /// The `Metadata` structure.
    public struct Metadata: NetworkMetadataProtocol {
        /// The framer (`NWProtocolFramer.Message`).
        public let framer: NWProtocolFramer.Message
        /// Whether the value is complete.
        public let isComplete: Bool
        /// The last message (`Bool`).
        public let lastMessage: Bool
        /// The other (`[NWProtocolMetadata]`).
        public let other: [NWProtocolMetadata]

        /// Creates an instance from the given `framer`, `isComplete`, `lastMessage`, `other`.
        public init(framer: NWProtocolFramer.Message, isComplete: Bool, lastMessage: Bool, other: [NWProtocolMetadata]?) {
            self.framer = framer
            self.isComplete = isComplete
            self.lastMessage = lastMessage
            self.other = other ?? []
        }
    }

    /// An alias for `Data`.
    public typealias ContentType = Data

    /// The options (`NWProtocolFramer.Options`).
    public var options: NWProtocolFramer.Options
    private let below: Any

    /// Creates an instance.
    public init<BelowProtocol>(@ProtocolStackBuilder<BelowProtocol> _ builder: () -> BelowProtocol) where BelowProtocol: StreamProtocol {
        options = NWProtocolFramer.Options(definition: T.definition)
        below = builder()
    }

    /// Creates an instance.
    public init<BelowProtocol>(@ProtocolStackBuilder<BelowProtocol> _ builder: () -> BelowProtocol) where BelowProtocol: MessageProtocol {
        options = NWProtocolFramer.Options(definition: T.definition)
        below = builder()
    }

    /// Creates an instance from the given `using`.
    public init<BelowProtocol>(using framer: T.Type, @ProtocolStackBuilder<BelowProtocol> _ builder: () -> BelowProtocol) where BelowProtocol: StreamProtocol {
        options = NWProtocolFramer.Options(definition: framer.definition)
        below = builder()
    }

    /// Creates an instance from the given `using`.
    public init<BelowProtocol>(using framer: T.Type, @ProtocolStackBuilder<BelowProtocol> _ builder: () -> BelowProtocol) where BelowProtocol: MessageProtocol {
        options = NWProtocolFramer.Options(definition: framer.definition)
        below = builder()
    }

    /// An alias for `any NetworkProtocolOptions`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias BelowProtocol = any NetworkProtocolOptions
    /// An alias for `(Data, Framer<T>.Metadata)`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias LegacyMessage = (Data, Framer<T>.Metadata)
    /// An alias for `DefaultProtocolStorage`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias ProtocolStorage = DefaultProtocolStorage

    func describe(into stack: inout StackDescription) {
        let options = self.options
        stack.layers.append(.framer)
        stack.application.append { options }
        (below as? any StackLayer)?.describe(into: &stack)
    }
}

// MARK: - Coders

/// The `NetworkEncoder` protocol.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public protocol NetworkEncoder {
    /// The `encode` operation, returning `Data`.
    func encode<T>(_ value: T) throws -> Data where T: Encodable
}

@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension JSONEncoder: NetworkEncoder {}

@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension PropertyListEncoder: NetworkEncoder {}

/// The `NetworkDecoder` protocol.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public protocol NetworkDecoder {
    /// The `decode` operation, returning `T`.
    func decode<T>(_ type: T.Type, from data: Data) throws -> T where T: Decodable
}

@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension JSONDecoder: NetworkDecoder {}

@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension PropertyListDecoder: NetworkDecoder {}

/// The `NetworkCoder` protocol.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public protocol NetworkCoder: Sendable {
    /// The associated type `Encoder`.
    associatedtype Encoder: NetworkEncoder
    /// The associated type `Decoder`.
    associatedtype Decoder: NetworkDecoder
    /// Creates an instance.
    init()
    /// The `makeEncoder` operation, returning `Encoder`.
    func makeEncoder() -> Encoder
    /// The `makeDecoder` operation, returning `Decoder`.
    func makeDecoder() -> Decoder
}

@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension NetworkCoder where Self == NetworkJSONCoder {
    /// The json (`NetworkJSONCoder`).
    public static var json: NetworkJSONCoder { NetworkJSONCoder() }
}

@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
extension NetworkCoder where Self == NetworkPropertyListCoder {
    /// The property list (`NetworkPropertyListCoder`).
    public static var propertyList: NetworkPropertyListCoder { NetworkPropertyListCoder() }
}

/// The `NetworkJSONCoder` structure.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public struct NetworkJSONCoder: NetworkCoder {
    /// Creates an instance.
    public init() {}
    /// The `makeEncoder` operation, returning `JSONEncoder`.
    public func makeEncoder() -> JSONEncoder { JSONEncoder() }
    /// The `makeDecoder` operation, returning `JSONDecoder`.
    public func makeDecoder() -> JSONDecoder { JSONDecoder() }

    /// An alias for `JSONDecoder`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias Decoder = JSONDecoder
    /// An alias for `JSONEncoder`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias Encoder = JSONEncoder
}

/// The `NetworkPropertyListCoder` structure.
@available(macOS 26.0, iOS 26.0, watchOS 26.0, tvOS 26.0, visionOS 26.0, *)
public struct NetworkPropertyListCoder: NetworkCoder {
    /// Creates an instance.
    public init() {}

    /// The `makeEncoder` operation, returning `PropertyListEncoder`.
    public func makeEncoder() -> PropertyListEncoder {
        let encoder = PropertyListEncoder()
        encoder.outputFormat = .binary
        return encoder
    }

    /// The `makeDecoder` operation, returning `PropertyListDecoder`.
    public func makeDecoder() -> PropertyListDecoder { PropertyListDecoder() }

    /// An alias for `PropertyListDecoder`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias Decoder = PropertyListDecoder
    /// An alias for `PropertyListEncoder`.
    @available(macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    public typealias Encoder = PropertyListEncoder
}
