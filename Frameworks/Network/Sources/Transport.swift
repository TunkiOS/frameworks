import Darwin
import Dispatch
import Foundation
import NetworkPrivate

/// Something that a layer tells what comes from below. All of it happens on the queue of the connection.
protocol LayerUser: AnyObject {
    func lowerIsReady()
    /// Bytes of a stream, or a message with its context, of which more follows unless it is the end.
    func lowerReceived(_ bytes: [UInt8], _ message: ContentContext?, isEnd: Bool)
    /// The peer sends nothing more.
    func lowerEnded()
    func lowerFailed(_ error: NetworkError)
}

typealias SendCompletion = (NetworkError?) -> Void

/// A protocol of a connection, with the next one below it. Whatever a layer doesn't care for passes through.
class Layer: LayerUser {
    let definition: Definition
    let lower: Layer?
    weak var connection: Connection?
    /// The layer above, or the connection.
    weak var user: (any LayerUser)?

    init(_ definition: Definition, over lower: Layer?, of connection: Connection) {
        (self.definition, self.lower, self.connection) = (definition, lower, connection)
        lower?.user = self
    }

    func start() { lower?.start() }
    func send(_ bytes: [UInt8], _ context: ContentContext, isEnd: Bool, _ completion: @escaping SendCompletion) { lower?.send(bytes, context, isEnd: isEnd, completion) }
    /// Nothing more is sent.
    func finish(_ completion: @escaping SendCompletion) { lower?.finish(completion) }
    /// The connection is over. An abrupt end leaves out what the protocol would say to the peer.
    func stop(isAbrupt: Bool) { lower?.stop(isAbrupt: isAbrupt) }
    /// Whether there are messages, and not just a stream of bytes.
    var hasMessages: Bool { lower?.hasMessages ?? false }
    /// How the contexts of a stream are called.
    var streamName: String { lower?.streamName ?? "socket" }
    /// What the layer knows of itself. Not all do.
    func makeMetadata() -> Metadata? { nil }

    func lowerIsReady() { user?.lowerIsReady() }
    func lowerReceived(_ bytes: [UInt8], _ message: ContentContext?, isEnd: Bool) { user?.lowerReceived(bytes, message, isEnd: isEnd) }
    func lowerEnded() { user?.lowerEnded() }
    func lowerFailed(_ error: NetworkError) { user?.lowerFailed(error) }
}

/// TCP or UDP, over a socket.
final class SocketTransport: Layer {
    struct Counters { var sentBytes: UInt64 = 0, receivedBytes: UInt64 = 0, sentPackets: UInt64 = 0, receivedPackets: UInt64 = 0 }
    struct Timing { var smoothed: UInt64 = 0, latest: UInt64 = 0, variance: UInt64 = 0, retransmitted: UInt64 = 0, disordered: UInt64 = 0 }
    private struct Item {
        let bytes: [UInt8]
        var offset = 0
        let completion: SendCompletion
    }

    let isStream: Bool
    private let queue: DispatchQueue
    private var channel: Channel?
    /// The socket of a listener, which its peers of UDP share.
    private let shared: DatagramSocket?
    private(set) var local, remote: SocketAddress?
    private(set) var counters = Counters()
    private(set) var attempts = 0
    private var candidates: [SocketAddress] = []
    private var attempt = 0, isConnected = false, isStopped = false, hasEnded = false
    private var items: [Item] = []
    private var finishing: SendCompletion?

    /// - Parameter candidates: The addresses to try, one after the other.
    init(to candidates: [SocketAddress], isStream: Bool, of connection: Connection) {
        (self.candidates, self.isStream, queue, shared) = (candidates, isStream, connection.work, nil)
        super.init(isStream ? .tcp : .udp, over: nil, of: connection)
    }
    /// For a peer that came to a listener.
    init(accepted descriptor: Int32, from address: SocketAddress, of connection: Connection) {
        (isStream, queue, shared) = (true, connection.work, nil)
        super.init(.tcp, over: nil, of: connection)
        (remote, local) = (address, SocketAddress.local(descriptor))
        open(descriptor)
    }
    init(sharing socket: DatagramSocket, with address: SocketAddress, of connection: Connection) {
        (isStream, queue, shared) = (false, connection.work, socket)
        super.init(.udp, over: nil, of: connection)
        (remote, local) = (address, socket.local)
    }
    deinit { if let remote { shared?.forget(remote) } }

    override var hasMessages: Bool { !isStream }
    override func makeMetadata() -> Metadata? { isStream ? Metadata(.tcp, transport: self) : nil }

    /// What came from a peer before the program started its connection.
    private var early: [[UInt8]] = []

    private func open(_ descriptor: Int32) {
        channel = Channel(descriptor, on: queue, read: { [weak self] in self?.receive() }, write: { [weak self] in self?.canWrite() })
    }

    // MARK: Connecting

    override func start() {
        guard shared == nil, channel == nil else {
            becomeReady()
            return
        }
        tryNext(NetworkError(EHOSTUNREACH))
    }

    private func becomeReady() {
        isConnected = true
        channel?.setReading(true)
        user?.lowerIsReady()
        let early = early
        self.early = []
        early.forEach(take)
    }

    private func tryNext(_ reason: NetworkError) {
        channel?.close()
        channel = nil
        attempt += 1
        guard let connection, !candidates.isEmpty else {
            user?.lowerFailed(reason)
            return
        }
        let address = candidates.removeFirst(), number = attempt, descriptor = Sockets.make(address.family, isStream: isStream)
        attempts += 1
        guard descriptor >= 0 else { return tryNext(.last) }
        if let error = prepare(descriptor, for: address, connection.parameters) {
            Darwin.close(descriptor)
            return tryNext(error)
        }
        open(descriptor)
        remote = address
        if address.access({ connect(descriptor, $0, $1) }) == 0 { return connected() }
        guard errno == EINPROGRESS else { return tryNext(.last) }
        channel?.setWriting(true)
        // With other addresses left, one that doesn't answer isn't given the minute that the system would.
        if !candidates.isEmpty {
            queue.asyncAfter(deadline: .now() + 5) { [weak self] in
                if let self, attempt == number, !isConnected, !isStopped { tryNext(.timedOut) }
            }
        }
    }

    /// Does what the parameters say before the socket is connected.
    private func prepare(_ descriptor: Int32, for address: SocketAddress, _ parameters: Parameters) -> NetworkError? {
        let settings = parameters.settings.value
        Sockets.apply(parameters, to: descriptor, isVersion4: address.isVersion4)
        if !isStream { Sockets.set(descriptor, SOL_SOCKET, SO_SNDBUF, 65535) }
        if !settings.rules.isEmpty, !address.isLoopback || settings.rules.requiredKind != .other || settings.rules.requiredName != nil {
            let links = NetworkSnapshot().linksInOrder.filter { $0.isUp && $0.addresses.contains { $0.isVersion4 == address.isVersion4 } }
            let reachable = links.filter { $0.interface.kind != .loopback || address.isLoopback || settings.rules.requiredKind == .loopback }
            guard let link = reachable.first(where: { settings.rules.allow($0.interface.name.string, $0.interface.kind) }) else { return .interfaceIsDown }
            guard Sockets.bind(descriptor, to: link.interface, isVersion4: address.isVersion4) else { return .last }
        }
        if let local = settings.local?.address, local.family == address.family, !Sockets.bind(descriptor, to: local) { return .last }
        return nil
    }

    private func connected() {
        guard let descriptor = channel?.descriptor else { return }
        local = SocketAddress.local(descriptor)
        becomeReady()
        flush()
    }

    private func canWrite() {
        guard let descriptor = channel?.descriptor else { return }
        guard !isConnected else { return flush() }
        channel?.setWriting(false)
        let code = Sockets.get(descriptor, SOL_SOCKET, SO_ERROR)
        if code == 0 { connected() } else { tryNext(NetworkError(code)) }
    }

    // MARK: Receiving

    private func receive() {
        guard let descriptor = channel?.descriptor else { return }
        // Not without end, so that the queue gets to other things.
        for _ in 0..<16 {
            guard !isStopped, !hasEnded, connection?.isFull != true else { break }
            var buffer = [UInt8](repeating: 0, count: 65536)
            let count = recv(descriptor, &buffer, buffer.count, 0)
            guard count >= 0 else {
                if errno == EAGAIN || errno == EINTR { return }
                return broke(.last)
            }
            if isStream, count == 0 {
                hasEnded = true
                channel?.setReading(false)
                user?.lowerEnded()
                return
            }
            take(Array(buffer.prefix(count)))
        }
        if connection?.isFull == true { channel?.setReading(false) }
    }

    /// Bytes that came for this peer, on the queue of the connection.
    func take(_ bytes: [UInt8]) {
        guard !isStopped else { return }
        guard isConnected else { return early.append(bytes) }
        counters.receivedBytes += UInt64(bytes.count)
        counters.receivedPackets += 1
        user?.lowerReceived(bytes, isStream ? nil : ContentContext(streamName, metadata: [Metadata(.udp)]), isEnd: !isStream)
    }

    /// The program took something, so that there is room.
    func readOn() { if isConnected, !isStopped, !hasEnded { channel?.setReading(true) } }

    private func broke(_ error: NetworkError) {
        guard !isStopped else { return }
        // For a socket of UDP it is news of one datagram, and the next one can arrive.
        if !isStream, error.code == ECONNREFUSED {
            hasEnded = true
            channel?.setReading(false)
            connection?.peerRefused(error)
            return
        }
        isStopped = true
        let items = items
        self.items = []
        items.forEach { $0.completion(error) }
        finishing?(error)
        finishing = nil
        close(isAbrupt: false)
        user?.lowerFailed(error)
    }

    // MARK: Sending

    override func send(_ bytes: [UInt8], _ context: ContentContext, isEnd: Bool, _ completion: @escaping SendCompletion) {
        guard !isStopped else { return completion(.notConnected) }
        guard isStream else { return completion(sendDatagram(bytes, isEnd: isEnd)) }
        if bytes.isEmpty, items.isEmpty { return completion(nil) }
        items.append(Item(bytes: bytes, completion: completion))
        if isConnected, items.count == 1 { flush() }
    }

    /// QUIRK: a datagram can't be sent in parts, which gives the error ENOTSUP. Observed on macOS 27.0; Tests/main.m, "datagrams".
    private func sendDatagram(_ bytes: [UInt8], isEnd: Bool) -> NetworkError? {
        guard isEnd else { return NetworkError(ENOTSUP) }
        var count = -1
        if let shared, let remote {
            count = remote.access { sendto(shared.descriptor, bytes, bytes.count, 0, $0, $1) }
        } else if let descriptor = channel?.descriptor {
            count = Darwin.send(descriptor, bytes, bytes.count, 0)
            // This is about the datagram before.
            if count < 0, errno == ECONNREFUSED {
                broke(.last)
                count = Darwin.send(descriptor, bytes, bytes.count, 0)
            }
        }
        guard count >= 0 else { return .last }
        counters.sentBytes += UInt64(count)
        counters.sentPackets += 1
        return nil
    }

    private func flush() {
        guard let descriptor = channel?.descriptor, isStream else { return }
        while let item = items.first {
            let count = item.bytes.withUnsafeBytes { Darwin.send(descriptor, $0.baseAddress.map { $0 + item.offset }, $0.count - item.offset, 0) }
            if count < 0 {
                if errno == EINTR { continue }
                guard errno == EAGAIN else { return broke(.last) }
                channel?.setWriting(true)
                return
            }
            counters.sentBytes += UInt64(count)
            counters.sentPackets += 1
            items[0].offset += count
            guard items[0].offset == item.bytes.count else { continue }
            items.removeFirst()
            item.completion(nil)
        }
        channel?.setWriting(false)
        if let finishing {
            shutdown(descriptor, SHUT_WR)
            self.finishing = nil
            finishing(nil)
        }
    }

    override func finish(_ completion: @escaping SendCompletion) {
        guard isStream, !isStopped else { return completion(nil) }
        finishing = completion
        flush()
    }

    // MARK: The end

    override func stop(isAbrupt: Bool) {
        guard !isStopped else { return }
        isStopped = true
        items.forEach { $0.completion(.cancelled) }
        items = []
        finishing?(.cancelled)
        finishing = nil
        close(isAbrupt: isAbrupt)
    }

    private func close(isAbrupt: Bool) {
        if let descriptor = channel?.descriptor {
            if isAbrupt, isStream {
                var linger = linger(l_onoff: 1, l_linger: 0)
                setsockopt(descriptor, SOL_SOCKET, SO_LINGER, &linger, socklen_t(MemoryLayout<Darwin.linger>.size))
            }
            channel?.close()
        }
        channel = nil
        if let remote { shared?.forget(remote) }
    }

    // MARK: What the kernel knows

    var waitingToBeRead: UInt32 { number(SO_NREAD) }
    var waitingToBeSent: UInt32 { number(SO_NWRITE) }
    private func number(_ option: Int32) -> UInt32 {
        connection?.onWork { channel.map { UInt32(clamping: Sockets.get($0.descriptor, SOL_SOCKET, option)) } ?? 0 } ?? 0
    }
    func setPacingRate(_ rate: UInt64) -> Int32 {
        connection?.onWork {
            guard let channel else { return ENOTCONN }
            var rate = rate
            // SO_MAX_PACING_RATE, which not every SDK has.
            return setsockopt(channel.descriptor, SOL_SOCKET, 0x1136, &rate, socklen_t(MemoryLayout<UInt64>.size)) == 0 ? 0 : errno
        } ?? ENOTCONN
    }

    var timing: Timing {
        guard isStream, let descriptor = channel?.descriptor else { return Timing() }
        var info = tcp_connection_info(), size = socklen_t(MemoryLayout<tcp_connection_info>.size)
        guard getsockopt(descriptor, IPPROTO_TCP, TCP_CONNECTION_INFO, &info, &size) == 0 else { return Timing() }
        return Timing(smoothed: UInt64(info.tcpi_srtt), latest: UInt64(info.tcpi_rttcur), variance: UInt64(info.tcpi_rttvar),
                      retransmitted: info.tcpi_txretransmitbytes, disordered: info.tcpi_rxoutoforderbytes)
    }
}
