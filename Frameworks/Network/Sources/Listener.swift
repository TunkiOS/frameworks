import Darwin
import Dispatch
import Foundation
import NetworkPrivate

/// A socket of UDP that a listener shares with the connections of its peers.
final class DatagramSocket {
    let descriptor: Int32
    let local: SocketAddress?
    private struct Peer { weak var connection: Connection? }
    private let peers = Guarded<[SocketAddress: Peer]>([:])
    init(_ descriptor: Int32) { (self.descriptor, local) = (descriptor, SocketAddress.local(descriptor)) }

    func peer(_ address: SocketAddress) -> Connection? { peers.value[address]?.connection }
    func remember(_ address: SocketAddress, _ connection: Connection) { peers.access { $0[address] = Peer(connection: connection) } }
    func forget(_ address: SocketAddress) { peers.access { _ = $0.removeValue(forKey: address) } }
}

/// What is behind nw_listener_t.
final class Listener: NSObject, OS_nw_listener {
    /// The numbers of the C interface.
    enum Status: UInt32 { case invalid, waiting, ready, failed, cancelled }
    struct Handlers {
        var queue: DispatchQueue?
        var state: (@convention(block) (UInt32, AnyObject?) -> Void)?
        var connection, group: (@convention(block) (AnyObject) -> Void)?
        var advertised: (@convention(block) (AnyObject, Bool) -> Void)?
        var advertisement: Advertisement?
        /// How many more connections the program wants. The greatest number stands for any.
        var limit = UInt32.max
        var port: UInt16 = 0
    }

    private static let counter = Counter()
    let parameters: Parameters
    let handlers = Guarded(Handlers())
    private let number = Listener.counter.next()
    private let requestedPort: UInt16
    /// Whether launchd should have the socket.
    private let isLaunched: Bool
    private let work = DispatchQueue(label: "Network.listener")
    // Only used on the queue.
    private var status = Status.invalid, error: NetworkError?
    private var channel: Channel?, datagrams: DatagramSocket?
    private var itself: Listener?

    init(_ parameters: Parameters, port: UInt16, isLaunched: Bool = false) {
        (self.parameters, requestedPort, self.isLaunched) = (parameters.duplicate(), port, isLaunched)
    }

    private func become(_ status: Status, _ error: NetworkError? = nil) {
        (self.status, self.error) = (status, error)
        (handlers.value.queue ?? .global()).async { [handlers] in
            handlers.value.state?(status.rawValue, error)
            if status == .cancelled { handlers.access { $0 = Handlers(queue: $0.queue, limit: $0.limit, port: $0.port) } }
        }
    }

    /// It keeps itself until it is cancelled.
    func start() {
        work.async { [self] in
            guard status == .invalid else { return }
            itself = self
            if let error = open() { become(.failed, error) } else { become(.ready) }
        }
    }

    /// Binds the socket.
    ///
    /// QUIRK: a listener needs a handler for what comes, or fails with EINVAL. Without a port to bind to, launchd is asked, which has none
    /// for a program that it didn't start: that is ESRCH. Observed on macOS 27.0; Tests/main.m, "listeners".
    private func open() -> NetworkError? {
        guard handlers.value.connection != nil || handlers.value.group != nil else { return .invalid }
        guard !isLaunched else { return NetworkError(ESRCH) }
        let protocols = parameters.stack.protocols.value
        // TCP is what a listener has without a transport.
        let kind = protocols.transport?.definition.kind ?? .tcp
        guard kind == .tcp || kind == .udp, !parameters.stack.has(.quic), kind == .tcp || !parameters.stack.has(.tls) else { return .unsupported }
        let isStream = kind == .tcp, version = protocols.internet?.settings.value.ip.version ?? 0
        var addresses: [SocketAddress] = []
        if var local = parameters.settings.value.local?.address {
            if requestedPort != 0 { local.port = requestedPort }
            addresses = [local]
        } else {
            // A socket of IPv6 is one for IPv4 too.
            if version != 4 { addresses.append(.any(isVersion4: false, port: requestedPort)) }
            if version != 6 { addresses.append(.any(isVersion4: true, port: requestedPort)) }
        }
        var error = NetworkError(EADDRNOTAVAIL)
        for address in addresses {
            let descriptor = Sockets.make(address.family, isStream: isStream)
            guard descriptor >= 0 else {
                error = .last
                continue
            }
            if isStream { Sockets.set(descriptor, SOL_SOCKET, SO_REUSEADDR, 1) }
            if !address.isVersion4 { Sockets.set(descriptor, IPPROTO_IPV6, IPV6_V6ONLY, version == 6 ? 1 : 0) }
            Sockets.apply(parameters, to: descriptor, isVersion4: address.isVersion4)
            if let interface = parameters.settings.value.requiredInterface { _ = Sockets.bind(descriptor, to: interface, isVersion4: address.isVersion4) }
            guard Sockets.bind(descriptor, to: address), !isStream || Darwin.listen(descriptor, 128) == 0 else {
                error = .last
                close(descriptor)
                continue
            }
            let port = SocketAddress.local(descriptor)?.port ?? requestedPort
            handlers.access { $0.port = port }
            channel = Channel(descriptor, on: work, read: { [weak self] in if isStream { self?.accept() } else { self?.receive() } })
            if !isStream { datagrams = DatagramSocket(descriptor) }
            listenOn()
            return nil
        }
        return error
    }

    /// Reads as long as the program wants more connections. Datagrams are always read, for the ones that are there.
    private func listenOn() { channel?.setReading(datagrams != nil || handlers.value.limit > 0) }

    func setLimit(_ limit: UInt32) {
        handlers.access { $0.limit = limit }
        work.async { [self] in listenOn() }
    }

    private func admits() -> Bool {
        handlers.access { handlers in
            guard handlers.limit > 0 else { return false }
            if handlers.limit != .max { handlers.limit -= 1 }
            return true
        }
    }

    private func accept() {
        while let channel, status == .ready || status == .invalid {
            guard admits() else { return listenOn() }
            let (address, descriptor) = SocketAddress.from { Darwin.accept(channel.descriptor, $0, $1) }
            guard descriptor >= 0 else {
                // It was nobody.
                return handlers.access { if $0.limit != .max { $0.limit += 1 } }
            }
            Sockets.prepare(descriptor)
            guard let address = address ?? SocketAddress.remote(descriptor) else {
                close(descriptor)
                continue
            }
            handOver(Connection(from: address, parameters) { SocketTransport(accepted: descriptor, from: address, of: $0) })
        }
    }

    private func receive() {
        guard let datagrams else { return }
        for _ in 0..<64 {
            var buffer = [UInt8](repeating: 0, count: 65536)
            let (address, count) = SocketAddress.from { Int32(clamping: recvfrom(datagrams.descriptor, &buffer, buffer.count, 0, $0, $1)) }
            guard count >= 0, let address else { return }
            let bytes = Array(buffer.prefix(Int(count)))
            var peer = datagrams.peer(address)
            if peer == nil, admits() {
                let connection = Connection(from: address, parameters) { SocketTransport(sharing: datagrams, with: address, of: $0) }
                datagrams.remember(address, connection)
                handOver(connection)
                peer = connection
            }
            peer?.work.async { peer?.transport?.take(bytes) }
        }
    }

    private func handOver(_ connection: Connection) { (handlers.value.queue ?? .global()).async { [handlers] in handlers.value.connection?(connection) } }

    func cancel() {
        work.async { [self] in
            guard status != .cancelled else { return }
            channel?.close()
            (channel, datagrams) = (nil, nil)
            become(.cancelled)
            itself = nil
        }
    }

    override var description: String {
        let (status, handlers) = work.sync { (status, handlers.value) }
        return "[L\(number) \(status), parameters: \(parameters), port: \(handlers.port)]"
    }
}

private func listener(_ object: AnyObject?) -> Listener? { object as? Listener }

@_cdecl("nw_listener_create") public func createListener(_ parameters: AnyObject?) -> Unmanaged<AnyObject>? { owned((parameters as? Parameters).map { Listener($0, port: 0) }) }
@_cdecl("nw_listener_create_with_port") public func createListener(_ port: CText?, _ parameters: AnyObject?) -> Unmanaged<AnyObject>? {
    guard let port, let number = portNumber(String(cString: port)), let parameters = parameters as? Parameters else { return nil }
    return owned(Listener(parameters, port: number))
}
@_cdecl("nw_listener_create_with_launchd_key") public func createLaunchedListener(_ parameters: AnyObject?, _ key: CText?) -> Unmanaged<AnyObject>? {
    owned((parameters as? Parameters).map { Listener($0, port: 0, isLaunched: true) })
}
/// Only a protocol with several streams over one connection has something to listen for, and none is here.
@_cdecl("nw_listener_create_with_connection") public func createListener(on connection: AnyObject?, _ parameters: AnyObject?) -> Unmanaged<AnyObject>? { nil }
@_cdecl("nw_listener_set_queue") public func setListenerQueue(_ object: AnyObject?, _ queue: DispatchQueue?) { listener(object)?.handlers.access { $0.queue = queue } }
@_cdecl("nw_listener_set_state_changed_handler") public func setListenerState(_ object: AnyObject?, _ block: (@convention(block) (UInt32, AnyObject?) -> Void)?) {
    listener(object)?.handlers.access { $0.state = block }
}
@_cdecl("nw_listener_set_new_connection_handler") public func setNewConnection(_ object: AnyObject?, _ block: (@convention(block) (AnyObject) -> Void)?) {
    listener(object)?.handlers.access { $0.connection = block }
}
@_cdecl("nw_listener_set_new_connection_group_handler") public func setNewGroup(_ object: AnyObject?, _ block: (@convention(block) (AnyObject) -> Void)?) {
    listener(object)?.handlers.access { $0.group = block }
}
/// What is advertised is kept, and nobody told.
@_cdecl("nw_listener_set_advertise_descriptor") public func setAdvertisement(_ object: AnyObject?, _ advertisement: AnyObject?) {
    listener(object)?.handlers.access { $0.advertisement = advertisement as? Advertisement }
}
@_cdecl("nw_listener_set_advertised_endpoint_changed_handler") public func setAdvertised(_ object: AnyObject?, _ block: (@convention(block) (AnyObject, Bool) -> Void)?) {
    listener(object)?.handlers.access { $0.advertised = block }
}
@_cdecl("nw_listener_get_new_connection_limit") public func connectionLimit(_ object: AnyObject?) -> UInt32 { listener(object)?.handlers.value.limit ?? 0 }
@_cdecl("nw_listener_set_new_connection_limit") public func setConnectionLimit(_ object: AnyObject?, _ limit: UInt32) { listener(object)?.setLimit(limit) }
@_cdecl("nw_listener_get_port") public func listenerPort(_ object: AnyObject?) -> UInt16 { listener(object)?.handlers.value.port ?? 0 }
@_cdecl("nw_listener_start") public func startListener(_ object: AnyObject?) { listener(object)?.start() }
@_cdecl("nw_listener_cancel") public func cancelListener(_ object: AnyObject?) { listener(object)?.cancel() }
