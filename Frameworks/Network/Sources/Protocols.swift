import Foundation
import NetworkPrivate

/// What is behind nw_protocol_definition_t.
final class Definition: NSObject, OS_nw_protocol_definition, @unchecked Sendable {
    enum Kind { case ip, tcp, udp, tls, quic, webSocket, framer, customIP }
    typealias Starter = @convention(block) (AnyObject) -> Int32

    let kind: Kind
    let name: String
    /// A framer's.
    let start: Starter?
    init(_ kind: Kind, _ name: String, start: Starter? = nil) { (self.kind, self.name, self.start) = (kind, name, start) }

    static let ip = Definition(.ip, "ip"), tcp = Definition(.tcp, "tcp"), udp = Definition(.udp, "udp"), tls = Definition(.tls, "tls")
    static let quic = Definition(.quic, "quic"), webSocket = Definition(.webSocket, "WebSocket"), customIP = Definition(.customIP, "custom-ip")

    /// There is one object for each protocol, and each framer's is one of its own.
    func isSame(as other: Definition) -> Bool { self === other }
    override var description: String { name }
}

/// A block of the program's, and where it is called.
struct Callback<Block> {
    let queue: DispatchQueue
    let block: Block
}

/// What is behind nw_protocol_options_t.
final class Options: NSObject, OS_nw_protocol_options {
    struct IP {
        var version: UInt32 = 0
        var hopLimit: UInt8 = 0
        var usesMinimumMTU = false, disablesFragmentation = false, wantsReceiveTime = false, disablesMulticastLoopback = false
        var addressPreference: UInt32 = 0
    }
    struct TCP {
        var hasNoDelay = false, hasNoPush = false, hasNoOptions = false, keepsAlive = false, dropsAfterFinish = false
        var disablesStretching = false, disablesECN = false, opensFast = false
        /// In seconds, but for the count and the size. 0 leaves it to the system.
        var keepAliveCount: UInt32 = 0, keepAliveIdle: UInt32 = 0, keepAliveInterval: UInt32 = 0
        var segmentSize: UInt32 = 0, connectionTimeout: UInt32 = 0, persistTimeout: UInt32 = 0, dropTime: UInt32 = 0
        var multipathVersion: Int32 = -1
    }
    /// QUIRK: these are the numbers before anyone sets them. Observed on macOS 27.0; Tests/main.m, "QUIC".
    struct QUIC {
        var idleTimeout: UInt32 = 30000
        var data = UInt64.max, localStream = UInt64.max, remoteStream = UInt64.max, oneWayStream = UInt64.max
        var streams = UInt64.max, oneWayStreams = UInt64.max
        var datagramSize: UInt16 = 0, payloadSize: UInt16 = 65535
        var isOneWay = false, isDatagram = false
        var protocols: [String] = []
    }
    struct WebSocket {
        typealias Answer = @convention(block) (AnyObject) -> AnyObject?
        var fields: [HeaderField] = []
        var subprotocols: [String] = []
        var repliesToPings = false, skipsHandshake = false
        var maximumSize = 0
        var answer: Callback<Answer>?
    }
    struct Settings {
        var ip = IP(), tcp = TCP(), quic = QUIC(), webSocket = WebSocket()
        var hasNoChecksum = false
        /// What a framer finds with its options.
        var objects: [String: AnyObject] = [:]
    }

    let definition: Definition
    let settings: Guarded<Settings>
    /// The sec_protocol_options_t of TLS and QUIC.
    let security: AnyObject?

    init(_ definition: Definition, _ settings: Settings = Settings(), security: AnyObject? = nil) {
        self.definition = definition
        self.settings = Guarded(settings)
        self.security = security ?? ([.tls, .quic].contains(definition.kind) ? SecurityObjects.makeOptions() : nil)
    }
    func duplicate() -> Options { Options(definition, settings.value, security: SecurityObjects.duplicate(security)) }

    override var description: String { "<nw_protocol_options \(definition.name)>" }
}

/// The objects of Security that stand for how TLS is to be done and for what came out. Its functions read and write them, but none makes one.
enum SecurityObjects {
    /// Stands in where Security has other objects, as the system's does.
    private final class Unknown: NSObject {}

    private static func make(_ name: String) -> AnyObject { (NSClassFromString(name) as? NSObject.Type)?.init() ?? Unknown() }
    static func makeOptions() -> AnyObject { make("Security.ProtocolOptions") }
    static func makeMetadata() -> AnyObject { make("Security.ProtocolMetadata") }
    static func duplicate(_ object: AnyObject?) -> AnyObject? { ((object as? NSCopying)?.copy(with: nil) as AnyObject?) ?? object }
}

/// What is behind nw_protocol_metadata_t.
final class Metadata: NSObject, OS_nw_protocol_metadata {
    /// A value of the program's that it gets back when nobody needs it any more.
    final class Value {
        typealias Disposal = @convention(block) (UnsafeMutableRawPointer?) -> Void
        let pointer: UnsafeMutableRawPointer
        private let dispose: Disposal?
        init(_ pointer: UnsafeMutableRawPointer, _ dispose: Disposal?) { (self.pointer, self.dispose) = (pointer, dispose) }
        deinit { dispose?(pointer) }
    }
    struct WebSocket {
        typealias Pong = @convention(block) (AnyObject?) -> Void
        var opcode: Int32 = -1
        var closeCode = Int32(WebSocketCloseCode.none)
        var pong: Callback<Pong>?
        var response: WebSocketResponse?
    }
    struct QUIC {
        var keepAlive: UInt16 = 0
        var streams: UInt64 = 0, oneWayStreams: UInt64 = 0
        var error = UInt64.max, streamError = UInt64.max
        var reason: Text?
    }
    struct Settings {
        var congestion: UInt32 = 0, serviceClass: UInt32 = 0
        var receiveTime: UInt64 = 0
        var webSocket = WebSocket(), quic = QUIC()
        var values: [String: Value] = [:]
        var objects: [String: AnyObject] = [:]
    }

    let definition: Definition
    let settings: Guarded<Settings>
    let security: AnyObject?
    /// That of a connection's TCP.
    weak var transport: SocketTransport?

    init(_ definition: Definition, transport: SocketTransport? = nil) {
        self.definition = definition
        self.transport = transport
        settings = Guarded(Settings())
        security = [.tls, .quic].contains(definition.kind) ? SecurityObjects.makeMetadata() : nil
    }
    static func webSocket(_ opcode: Int32, closeCode: UInt16 = WebSocketCloseCode.none, response: WebSocketResponse? = nil) -> Metadata {
        let metadata = Metadata(.webSocket)
        metadata.settings.access { $0.webSocket = WebSocket(opcode: opcode, closeCode: Int32(closeCode), response: response) }
        return metadata
    }

    override var description: String { "<nw_protocol_metadata \(definition.name)>" }
}

// MARK: Definitions, and what options and metadata are for

@_cdecl("nw_protocol_copy_ip_definition") public func copyIP() -> Unmanaged<AnyObject>? { owned(Definition.ip) }
@_cdecl("nw_protocol_copy_tcp_definition") public func copyTCP() -> Unmanaged<AnyObject>? { owned(Definition.tcp) }
@_cdecl("nw_protocol_copy_udp_definition") public func copyUDP() -> Unmanaged<AnyObject>? { owned(Definition.udp) }
@_cdecl("nw_protocol_copy_tls_definition") public func copyTLS() -> Unmanaged<AnyObject>? { owned(Definition.tls) }
@_cdecl("nw_protocol_copy_quic_definition") public func copyQUIC() -> Unmanaged<AnyObject>? { owned(Definition.quic) }
@_cdecl("nw_protocol_copy_ws_definition") public func copyWebSocket() -> Unmanaged<AnyObject>? { owned(Definition.webSocket) }
@_cdecl("nw_protocol_definition_is_equal") public func definitionsAreEqual(_ a: AnyObject?, _ b: AnyObject?) -> Bool {
    guard let a = a as? Definition, let b = b as? Definition else { return false }
    return a.isSame(as: b)
}
@_cdecl("nw_protocol_options_copy_definition") public func optionsDefinition(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned((object as? Options)?.definition) }
@_cdecl("nw_protocol_metadata_copy_definition") public func metadataDefinition(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned((object as? Metadata)?.definition) }

private func isFor(_ kind: Definition.Kind, _ object: AnyObject?) -> Bool { ((object as? Metadata)?.definition ?? (object as? Options)?.definition)?.kind == kind }
@_cdecl("nw_protocol_options_is_quic") public func optionsAreQUIC(_ object: AnyObject?) -> Bool { isFor(.quic, object) }
@_cdecl("nw_protocol_metadata_is_ip") public func metadataIsIP(_ object: AnyObject?) -> Bool { isFor(.ip, object) }
@_cdecl("nw_protocol_metadata_is_tcp") public func metadataIsTCP(_ object: AnyObject?) -> Bool { isFor(.tcp, object) }
@_cdecl("nw_protocol_metadata_is_udp") public func metadataIsUDP(_ object: AnyObject?) -> Bool { isFor(.udp, object) }
@_cdecl("nw_protocol_metadata_is_tls") public func metadataIsTLS(_ object: AnyObject?) -> Bool { isFor(.tls, object) }
@_cdecl("nw_protocol_metadata_is_quic") public func metadataIsQUIC(_ object: AnyObject?) -> Bool { isFor(.quic, object) }
@_cdecl("nw_protocol_metadata_is_ws") public func metadataIsWebSocket(_ object: AnyObject?) -> Bool { isFor(.webSocket, object) }
@_cdecl("nw_protocol_metadata_is_framer_message") public func metadataIsMessage(_ object: AnyObject?) -> Bool { isFor(.framer, object) }

/// Changes options of a protocol. Those of another one stay as they are.
func change(_ object: AnyObject?, _ kind: Definition.Kind, _ body: (inout Options.Settings) -> Void) {
    if let options = object as? Options, options.definition.kind == kind { options.settings.access(body) }
}
func changeMetadata(_ object: AnyObject?, _ kind: Definition.Kind, _ body: (inout Metadata.Settings) -> Void) {
    if let metadata = object as? Metadata, metadata.definition.kind == kind { metadata.settings.access(body) }
}
func metadataSettings(_ object: AnyObject?, _ kind: Definition.Kind) -> Metadata.Settings? {
    (object as? Metadata).flatMap { $0.definition.kind == kind ? $0.settings.value : nil }
}

// MARK: IP

@_cdecl("nw_ip_options_set_version") public func setVersion(_ object: AnyObject?, _ version: UInt32) { change(object, .ip) { $0.ip.version = version } }
@_cdecl("nw_ip_options_set_hop_limit") public func setHopLimit(_ object: AnyObject?, _ limit: UInt8) { change(object, .ip) { $0.ip.hopLimit = limit } }
@_cdecl("nw_ip_options_set_use_minimum_mtu") public func setMinimumMTU(_ object: AnyObject?, _ isOn: Bool) { change(object, .ip) { $0.ip.usesMinimumMTU = isOn } }
@_cdecl("nw_ip_options_set_disable_fragmentation") public func setNoFragments(_ object: AnyObject?, _ isOn: Bool) { change(object, .ip) { $0.ip.disablesFragmentation = isOn } }
@_cdecl("nw_ip_options_set_calculate_receive_time") public func setReceiveTime(_ object: AnyObject?, _ isOn: Bool) { change(object, .ip) { $0.ip.wantsReceiveTime = isOn } }
@_cdecl("nw_ip_options_set_disable_multicast_loopback") public func setNoLoopback(_ object: AnyObject?, _ isOn: Bool) { change(object, .ip) { $0.ip.disablesMulticastLoopback = isOn } }
@_cdecl("nw_ip_options_set_local_address_preference") public func setAddressPreference(_ object: AnyObject?, _ preference: UInt32) {
    change(object, .ip) { $0.ip.addressPreference = preference }
}

@_cdecl("nw_ip_create_metadata") public func createIPMetadata() -> Unmanaged<AnyObject>? { owned(Metadata(.ip)) }
@_cdecl("nw_ip_metadata_set_ecn_flag") public func setCongestion(_ object: AnyObject?, _ flag: UInt32) { changeMetadata(object, .ip) { $0.congestion = flag } }
@_cdecl("nw_ip_metadata_get_ecn_flag") public func congestion(_ object: AnyObject?) -> UInt32 { metadataSettings(object, .ip)?.congestion ?? 0 }
@_cdecl("nw_ip_metadata_set_service_class") public func setMessageServiceClass(_ object: AnyObject?, _ value: UInt32) { changeMetadata(object, .ip) { $0.serviceClass = value } }
@_cdecl("nw_ip_metadata_get_service_class") public func messageServiceClass(_ object: AnyObject?) -> UInt32 { metadataSettings(object, .ip)?.serviceClass ?? 0 }
@_cdecl("nw_ip_metadata_get_receive_time") public func receiveTime(_ object: AnyObject?) -> UInt64 { metadataSettings(object, .ip)?.receiveTime ?? 0 }

// MARK: TCP

@_cdecl("nw_tcp_create_options") public func createTCPOptions() -> Unmanaged<AnyObject>? { owned(Options(.tcp)) }
@_cdecl("nw_tcp_options_set_no_delay") public func setNoDelay(_ object: AnyObject?, _ isOn: Bool) { change(object, .tcp) { $0.tcp.hasNoDelay = isOn } }
@_cdecl("nw_tcp_options_set_no_push") public func setNoPush(_ object: AnyObject?, _ isOn: Bool) { change(object, .tcp) { $0.tcp.hasNoPush = isOn } }
@_cdecl("nw_tcp_options_set_no_options") public func setNoOptions(_ object: AnyObject?, _ isOn: Bool) { change(object, .tcp) { $0.tcp.hasNoOptions = isOn } }
@_cdecl("nw_tcp_options_set_enable_keepalive") public func setKeepAlive(_ object: AnyObject?, _ isOn: Bool) { change(object, .tcp) { $0.tcp.keepsAlive = isOn } }
@_cdecl("nw_tcp_options_set_keepalive_count") public func setKeepAliveCount(_ object: AnyObject?, _ count: UInt32) { change(object, .tcp) { $0.tcp.keepAliveCount = count } }
@_cdecl("nw_tcp_options_set_keepalive_idle_time") public func setKeepAliveIdle(_ object: AnyObject?, _ seconds: UInt32) { change(object, .tcp) { $0.tcp.keepAliveIdle = seconds } }
@_cdecl("nw_tcp_options_set_keepalive_interval") public func setKeepAliveInterval(_ object: AnyObject?, _ seconds: UInt32) {
    change(object, .tcp) { $0.tcp.keepAliveInterval = seconds }
}
@_cdecl("nw_tcp_options_set_maximum_segment_size") public func setSegmentSize(_ object: AnyObject?, _ size: UInt32) { change(object, .tcp) { $0.tcp.segmentSize = size } }
@_cdecl("nw_tcp_options_set_connection_timeout") public func setConnectionTimeout(_ object: AnyObject?, _ seconds: UInt32) {
    change(object, .tcp) { $0.tcp.connectionTimeout = seconds }
}
@_cdecl("nw_tcp_options_set_persist_timeout") public func setPersistTimeout(_ object: AnyObject?, _ seconds: UInt32) { change(object, .tcp) { $0.tcp.persistTimeout = seconds } }
@_cdecl("nw_tcp_options_set_retransmit_connection_drop_time") public func setDropTime(_ object: AnyObject?, _ seconds: UInt32) {
    change(object, .tcp) { $0.tcp.dropTime = seconds }
}
@_cdecl("nw_tcp_options_set_retransmit_fin_drop") public func setDropAfterFinish(_ object: AnyObject?, _ isOn: Bool) { change(object, .tcp) { $0.tcp.dropsAfterFinish = isOn } }
@_cdecl("nw_tcp_options_set_disable_ack_stretching") public func setNoStretching(_ object: AnyObject?, _ isOn: Bool) {
    change(object, .tcp) { $0.tcp.disablesStretching = isOn }
}
@_cdecl("nw_tcp_options_set_disable_ecn") public func setNoECN(_ object: AnyObject?, _ isOn: Bool) { change(object, .tcp) { $0.tcp.disablesECN = isOn } }
@_cdecl("nw_tcp_options_set_enable_fast_open") public func setFastOpen(_ object: AnyObject?, _ isOn: Bool) { change(object, .tcp) { $0.tcp.opensFast = isOn } }
@_cdecl("nw_tcp_options_set_multipath_force_version") public func setMultipathVersion(_ object: AnyObject?, _ version: Int32) {
    change(object, .tcp) { $0.tcp.multipathVersion = version }
}

@_cdecl("nw_tcp_get_available_receive_buffer") public func receiveBuffer(_ object: AnyObject?) -> UInt32 { (object as? Metadata)?.transport?.waitingToBeRead ?? 0 }
@_cdecl("nw_tcp_get_available_send_buffer") public func sendBuffer(_ object: AnyObject?) -> UInt32 { (object as? Metadata)?.transport?.waitingToBeSent ?? 0 }
@_cdecl("nw_tcp_set_max_pacing_rate") public func setPacingRate(_ object: AnyObject?, _ rate: UInt64) -> Int32 {
    (object as? Metadata)?.transport?.setPacingRate(rate) ?? EINVAL
}

// MARK: UDP and TLS

@_cdecl("nw_udp_create_options") public func createUDPOptions() -> Unmanaged<AnyObject>? { owned(Options(.udp)) }
@_cdecl("nw_udp_options_set_prefer_no_checksum") public func setNoChecksum(_ object: AnyObject?, _ isOn: Bool) { change(object, .udp) { $0.hasNoChecksum = isOn } }
@_cdecl("nw_udp_create_metadata") public func createUDPMetadata() -> Unmanaged<AnyObject>? { owned(Metadata(.udp)) }

@_cdecl("nw_tls_create_options") public func createTLSOptions() -> Unmanaged<AnyObject>? { owned(Options(.tls)) }
@_cdecl("nw_tls_copy_sec_protocol_options") public func copySecurityOptions(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned((object as? Options)?.security) }
@_cdecl("nw_tls_copy_sec_protocol_metadata") public func copySecurityMetadata(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned((object as? Metadata)?.security) }
