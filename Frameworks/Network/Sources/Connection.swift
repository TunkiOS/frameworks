import Dispatch
import Foundation
import NetworkPrivate

/// What is behind nw_connection_t.
///
/// Everything happens on a queue of its own, and the program hears of it on the queue it gave.
final class Connection: NSObject, OS_nw_connection {
    /// The numbers of the C interface.
    enum Status: UInt32 { case invalid, waiting, preparing, ready, failed, cancelled }

    typealias StateHandler = @convention(block) (UInt32, AnyObject?) -> Void
    typealias Receiver = @convention(block) (AnyObject?, AnyObject?, Bool, AnyObject?) -> Void
    typealias Sent = @convention(block) (AnyObject?) -> Void
    struct Handlers {
        var queue: DispatchQueue?
        var state: StateHandler?
        var viability, better: (@convention(block) (Bool) -> Void)?
        var path: (@convention(block) (AnyObject) -> Void)?
    }
    private struct Item {
        let bytes: [UInt8]
        let context: ContentContext
        let isEnd: Bool
        let completion: Sent
    }
    /// How long the parts of getting ready took, in milliseconds.
    struct Times { var begin = DispatchTime.now(), resolved: UInt64?, ready: UInt64 = 0, answers = 0 }

    private static let counter = Counter()
    private static let onQueue = DispatchSpecificKey<ObjectIdentifier>()

    let endpoint: EndpointObject
    let parameters: Parameters
    let isIncoming: Bool
    let work = DispatchQueue(label: "Network.connection")
    private let number = Connection.counter.next()
    private let handlers = Guarded(Handlers())

    // Only used on the queue.
    private(set) var status = Status.invalid
    private(set) var transport: SocketTransport?
    private(set) var path: Path?
    private(set) var times = Times()
    private var top: Layer?
    private var error: NetworkError?
    private var inbox = Inbox<ContentContext, NetworkError>(), receivers: [Receiver] = []
    private var order = SendOrder<ContentContext, Item>(), hasFinished = false
    private var attempt = 0
    private(set) var sentBytes: UInt64 = 0, receivedBytes: UInt64 = 0
    /// A started connection lives until it is cancelled, even if the program lets it go.
    private var itself: Connection?
    private var atEnd: [() -> Void] = []

    init(to endpoint: EndpointObject, _ parameters: Parameters) {
        (self.endpoint, self.parameters, isIncoming) = (endpoint, parameters.duplicate(), false)
        super.init()
        work.setSpecific(key: Self.onQueue, value: ObjectIdentifier(self))
    }
    /// One from a listener.
    init(from address: SocketAddress, _ parameters: Parameters, _ makeTransport: (Connection) -> SocketTransport) {
        (endpoint, self.parameters, isIncoming) = (EndpointObject(address), parameters.duplicate(), true)
        super.init()
        work.setSpecific(key: Self.onQueue, value: ObjectIdentifier(self))
        transport = makeTransport(self)
    }

    /// Does something on the queue and waits for it.
    func onWork<Result>(_ body: () -> Result) -> Result {
        DispatchQueue.getSpecific(key: Self.onQueue) == ObjectIdentifier(self) ? body() : work.sync(execute: body)
    }

    func setHandlers(_ body: (inout Handlers) -> Void) { handlers.access(body) }
    private func tell(_ body: @escaping (Handlers) -> Void) { (handlers.value.queue ?? .global()).async { [handlers] in body(handlers.value) } }

    // MARK: States

    private func become(_ status: Status, _ error: NetworkError? = nil) {
        self.status = status
        self.error = error ?? self.error
        if status == .preparing || status == .ready { self.error = nil }
        let error = self.error
        tell { $0.state?(status.rawValue, error) }
    }

    func start() {
        work.async { [self] in
            guard status == .invalid else { return }
            itself = self
            times.begin = .now()
            connect()
        }
    }

    /// Tries again. That only makes sense for a connection that waits.
    func restart() {
        work.async { [self] in
            guard status == .waiting else { return }
            connect()
        }
    }

    private func connect() {
        attempt += 1
        let number = attempt, general = Path(parameters.settings.value.rules)
        path = isIncoming ? Path(local: transport?.local, remote: transport?.remote) : Path(Path.Facts(status: .satisfied, interfaces: general.facts.interfaces))
        if let path { tell { $0.path?(path) } }
        become(.preparing)
        guard let kind = parameters.stack.protocols.value.transport?.definition.kind else {
            become(.waiting)
            return
        }
        guard kind == .tcp || kind == .udp, !parameters.stack.has(.quic), kind == .tcp || !parameters.stack.has(.tls) else { return wait(.unsupported) }
        if isIncoming {
            build()
            return
        }
        switch endpoint.place {
        case .address(let address): begin([address])
        case .host(let name, let port): resolve(name, port, number)
        case .url(let address, _):
            if let numeric = SocketAddress(numeric: address.host, port: address.port) { begin([numeric]) } else { resolve(address.host, address.port, number) }
        // Nobody asks the network for services here.
        case .service: wait(.noSuchName)
        }
    }

    private func resolve(_ name: String, _ port: UInt16, _ number: Int) {
        let begin = DispatchTime.now(), version = parameters.stack.protocols.value.internet?.settings.value.ip.version ?? 0
        DispatchQueue.global().async { [weak self] in
            let found = SocketAddress.look(up: name).addresses.map { address in
                var address = address
                address.port = port
                return address
            }
            self?.work.async {
                guard let self, number == self.attempt, self.status == .preparing else { return }
                let addresses = inTurns(version == 4 ? [] : found.filter { !$0.isVersion4 }, version == 6 ? [] : found.filter(\.isVersion4))
                (self.times.resolved, self.times.answers) = (begin.milliseconds, addresses.count)
                if addresses.isEmpty { self.wait(.noSuchName) } else { self.begin(addresses) }
            }
        }
    }

    private func begin(_ addresses: [SocketAddress]) {
        transport = SocketTransport(to: addresses, isStream: parameters.stack.protocols.value.transport?.definition.kind == .tcp, of: self)
        build()
    }

    /// Puts the protocols on top of each other and begins with the lowest.
    private func build() {
        guard let transport else { return }
        var layer: Layer = transport
        for options in parameters.stack.protocols.value.application.reversed() {
            switch options.definition.kind {
            case .tls: layer = TLSLayer(over: layer, of: self, isServer: isIncoming)
            case .webSocket: layer = WebSocketLayer(options, over: layer, of: self, isServer: isIncoming)
            case .framer: layer = FramerLayer(options, over: layer, of: self)
            default: break
            }
        }
        layer.user = self
        top = layer
        layer.start()
    }

    private func wait(_ error: NetworkError) {
        dropLayers()
        path = nil
        become(.waiting, error)
    }

    private func dropLayers(isAbrupt: Bool = false) {
        let top = top
        (self.top, transport) = (nil, nil)
        top?.stop(isAbrupt: isAbrupt)
    }

    private func fail(_ error: NetworkError) {
        guard status == .ready else { return }
        inbox.close(error)
        become(.failed, error)
        dropLayers()
        order.takeAll().forEach { finish($0, .notConnected) }
        serve()
        runAtEnd()
    }

    /// QUIRK: the first of the requests that wait hears of an end without an error, if the connection was ready, and the others that they
    /// are cancelled. (There, a request from just before the cancellation can still count as one of the others.) Observed on macOS 27.0; Tests/main.m, "streams".
    func cancel(isAbrupt: Bool) {
        work.async { [self] in
            guard status != .cancelled else { return }
            let wasReady = status == .ready
            attempt += 1
            order.takeAll().forEach { finish($0, .cancelled) }
            dropLayers(isAbrupt: isAbrupt)
            if !wasReady, status != .failed { receivers.forEach { receiver in reply(receiver, nil, nil, false, .cancelled) }; receivers = []; inbox = Inbox() }
            inbox.empty()
            inbox.close()
            status = .cancelled
            serve()
            let error = error
            tell { [handlers] old in
                old.state?(Status.cancelled.rawValue, error)
                // The program isn't called again, so that what its blocks hold on to can go.
                handlers.value = Handlers(queue: old.queue)
            }
            runAtEnd()
            itself = nil
        }
    }

    func cancelCurrentEndpoint() {
        // There is only one endpoint, so that nothing is left to connect to.
        cancel(isAbrupt: false)
    }

    /// Runs something once the program has heard that the connection is over.
    func afterEnd(_ body: @escaping () -> Void) { atEnd.append(body) }
    private func runAtEnd() {
        let bodies = atEnd
        atEnd = []
        if !bodies.isEmpty { (handlers.value.queue ?? .global()).async { bodies.forEach { $0() } } }
    }

    // MARK: Receiving

    /// Whether the program's messages are datagrams, without a protocol that puts them together.
    private var isDatagram: Bool {
        let protocols = parameters.stack.protocols.value
        return protocols.transport?.definition.kind == .udp && protocols.application.isEmpty
    }

    /// Whether so much waits for the program that nothing more is read.
    var isFull: Bool { inbox.count > 1 << 20 }

    func receive(minimum: Int, maximum: Int, _ receiver: @escaping Receiver) { ask(.init(minimum: minimum, maximum: maximum), receiver) }
    func receiveMessage(_ receiver: @escaping Receiver) { ask(.wholeMessage, receiver) }
    private func ask(_ request: Inbox<ContentContext, NetworkError>.Request, _ receiver: @escaping Receiver) {
        work.async { [self] in
            inbox.ask(request)
            receivers.append(receiver)
            serve()
        }
    }

    private func serve() {
        let wasFull = isFull
        while !receivers.isEmpty, let delivery = inbox.next() {
            let receiver = receivers.removeFirst()
            switch delivery {
            case .stream(let bytes, let isEnd):
                hasStreamed = true
                reply(receiver, bytes, streamContext, isEnd, nil)
            case .message(let bytes, let context, let isEnd): reply(receiver, bytes, context, isEnd, nil)
            // A stream that brought something ends in its own context.
            case .end(let error): reply(receiver, nil, error == nil && hasStreamed ? streamContext : .finalMessage, true, error)
            case .tooLate(let error): reply(receiver, nil, nil, false, error ?? (status == .cancelled ? .cancelled : .noMoreData))
            case .invalid: reply(receiver, nil, nil, false, .invalid)
            }
        }
        if wasFull, !isFull { transport?.readOn() }
    }
    private func reply(_ receiver: @escaping Receiver, _ bytes: [UInt8]?, _ context: ContentContext?, _ isEnd: Bool, _ error: NetworkError?) {
        (handlers.value.queue ?? .global()).async { receiver(bytes.flatMap { $0.isEmpty ? nil : $0.dispatchData }, context, isEnd, error) }
    }

    private var hasStreamed = false
    /// The one context of everything that a stream brings.
    private lazy var streamContext = ContentContext(top?.streamName ?? "socket", isFinal: true, metadata: metadata())
    private func metadata() -> [Metadata] { sequence(first: top, next: { $0?.lower }).compactMap { $0?.makeMetadata() } }

    // MARK: Sending

    func send(_ bytes: [UInt8], _ context: ContentContext, isEnd: Bool, _ completion: @escaping Sent) {
        work.async { [self] in
            let item = Item(bytes: bytes, context: context, isEnd: isEnd, completion: completion)
            switch status {
            case .cancelled: finish(item, .cancelled)
            case .failed: finish(item, .notConnected)
            default:
                guard !hasFinished else { return finish(item, .finished) }
                // A datagram is one piece, so that nothing has to wait for more of it.
                order.add(item, context, isEnd: isEnd || isDatagram)
                sendWaiting()
            }
        }
    }

    private func finish(_ item: Item, _ error: NetworkError?) { (handlers.value.queue ?? .global()).async { item.completion(error) } }

    private func sendWaiting() {
        while status == .ready, let top, let item = order.next() {
            guard !hasFinished else {
                finish(item, .finished)
                continue
            }
            let isLast = item.isEnd && item.context.settings.value.isFinal
            let done: SendCompletion = { [self] error in
                if error == nil { sentBytes += UInt64(item.bytes.count) }
                finish(item, error)
            }
            // The last content of a stream is also the news that nothing follows.
            guard isLast, transport?.isStream == true else {
                top.send(item.bytes, item.context, isEnd: item.isEnd, done)
                continue
            }
            hasFinished = true
            if !item.bytes.isEmpty || top.hasMessages && item.context.settings.value.metadata.contains(where: { $0.definition.isSame(as: top.definition) }) {
                top.send(item.bytes, item.context, isEnd: true) { error in
                    if let error { done(error) } else { top.finish(done) }
                }
            } else {
                top.finish(done)
            }
        }
    }

    // MARK: What the program asks for

    /// The largest message, by what the interface takes at once.
    var largestDatagram: UInt32 {
        onWork {
            guard status == .ready, let transport, let mtu = NetworkSnapshot().link(with: transport.local)?.mtu, mtu > 0 else { return 1500 }
            return UInt32(max(mtu - (transport.local?.isVersion4 == true ? 20 : 40) - (transport.isStream ? 20 : 8), 0))
        }
    }

    func metadata(_ definition: Definition) -> Metadata? { onWork { status == .ready ? metadata().first { $0.definition.isSame(as: definition) } : nil } }
    var currentPath: Path? { onWork { path } }

    override var description: String {
        onWork {
            let names = [parameters.description] + (status == .ready && path != nil ? ["path \(path!)"] : [])
            return "[C\(number) \(status == .ready ? "connected " : "")\(endpoint) \(names.joined(separator: ", "))]"
        }
    }
}

extension DispatchTime {
    /// How long ago this was.
    var milliseconds: UInt64 { (DispatchTime.now().uptimeNanoseconds - uptimeNanoseconds) / 1_000_000 }
}

extension Connection: LayerUser {
    func lowerIsReady() {
        guard status == .preparing else { return }
        times.ready = times.begin.milliseconds
        path = Path(local: transport?.local, remote: transport?.remote)
        become(.ready)
        tell { $0.viability?(true) }
        sendWaiting()
        serve()
    }
    func lowerReceived(_ bytes: [UInt8], _ message: ContentContext?, isEnd: Bool) {
        receivedBytes += UInt64(bytes.count)
        if let message { inbox.add(bytes, message, isEnd: isEnd) } else { inbox.add(bytes) }
        serve()
    }
    func lowerEnded() {
        inbox.close()
        serve()
    }
    func lowerFailed(_ error: NetworkError) {
        // What went wrong before a connection was there can be better another time.
        if status == .preparing { wait(error) } else { fail(error) }
    }
    /// QUIRK: that nobody listens at the other end of UDP ends what is received, but the connection stays ready. Observed on macOS 27.0;
    /// Tests/main.m, "datagrams".
    func peerRefused(_ error: NetworkError) {
        inbox.close(error)
        serve()
    }
}

// MARK: Functions

private func connection(_ object: AnyObject?) -> Connection? { object as? Connection }

@_cdecl("nw_connection_create") public func createConnection(_ endpoint: AnyObject?, _ parameters: AnyObject?) -> Unmanaged<AnyObject>? {
    guard let endpoint = endpoint as? EndpointObject, let parameters = parameters as? Parameters else { return nil }
    return owned(Connection(to: endpoint, parameters))
}
@_cdecl("nw_connection_copy_endpoint") public func connectionEndpoint(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned(connection(object)?.endpoint) }
@_cdecl("nw_connection_copy_parameters") public func connectionParameters(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned(connection(object)?.parameters.duplicate()) }
@_cdecl("nw_connection_set_queue") public func setConnectionQueue(_ object: AnyObject?, _ queue: DispatchQueue?) { connection(object)?.setHandlers { $0.queue = queue } }
@_cdecl("nw_connection_set_state_changed_handler")
public func setConnectionState(_ object: AnyObject?, _ block: (@convention(block) (UInt32, AnyObject?) -> Void)?) { connection(object)?.setHandlers { $0.state = block } }
@_cdecl("nw_connection_set_viability_changed_handler")
public func setConnectionViability(_ object: AnyObject?, _ block: (@convention(block) (Bool) -> Void)?) { connection(object)?.setHandlers { $0.viability = block } }
/// A connection keeps to its path, so that nobody hears of a better one.
@_cdecl("nw_connection_set_better_path_available_handler")
public func setConnectionBetterPath(_ object: AnyObject?, _ block: (@convention(block) (Bool) -> Void)?) { connection(object)?.setHandlers { $0.better = block } }
@_cdecl("nw_connection_set_path_changed_handler")
public func setConnectionPath(_ object: AnyObject?, _ block: (@convention(block) (AnyObject) -> Void)?) { connection(object)?.setHandlers { $0.path = block } }
@_cdecl("nw_connection_start") public func startConnection(_ object: AnyObject?) { connection(object)?.start() }
@_cdecl("nw_connection_restart") public func restartConnection(_ object: AnyObject?) { connection(object)?.restart() }
@_cdecl("nw_connection_cancel") public func cancelConnection(_ object: AnyObject?) { connection(object)?.cancel(isAbrupt: false) }
@_cdecl("nw_connection_force_cancel") public func forceCancelConnection(_ object: AnyObject?) { connection(object)?.cancel(isAbrupt: true) }
@_cdecl("nw_connection_cancel_current_endpoint") public func cancelConnectionEndpoint(_ object: AnyObject?) { connection(object)?.cancelCurrentEndpoint() }
@_cdecl("nw_connection_receive")
public func receive(_ object: AnyObject?, _ minimum: UInt32, _ maximum: UInt32, _ block: @escaping @convention(block) (AnyObject?, AnyObject?, Bool, AnyObject?) -> Void) {
    connection(object)?.receive(minimum: Int(minimum), maximum: Int(maximum), block)
}
@_cdecl("nw_connection_receive_message")
public func receiveMessage(_ object: AnyObject?, _ block: @escaping @convention(block) (AnyObject?, AnyObject?, Bool, AnyObject?) -> Void) { connection(object)?.receiveMessage(block) }
@_cdecl("nw_connection_send")
public func send(_ object: AnyObject?, _ data: AnyObject?, _ context: AnyObject?, _ isEnd: Bool, _ block: @escaping @convention(block) (AnyObject?) -> Void) {
    connection(object)?.send(Array(data: data), context as? ContentContext ?? .defaultMessage, isEnd: isEnd, block)
}
@_cdecl("nw_connection_batch") public func batch(_ object: AnyObject?, _ block: @convention(block) () -> Void) { block() }
@_cdecl("nw_connection_copy_description") public func connectionDescription(_ object: AnyObject?) -> UnsafeMutablePointer<CChar>? { connection(object).flatMap { allocated($0.description) } }
@_cdecl("nw_connection_copy_current_path") public func connectionPath(_ object: AnyObject?) -> Unmanaged<AnyObject>? { owned(connection(object)?.currentPath) }
@_cdecl("nw_connection_copy_protocol_metadata") public func connectionMetadata(_ object: AnyObject?, _ definition: AnyObject?) -> Unmanaged<AnyObject>? {
    owned((definition as? Definition).flatMap { connection(object)?.metadata($0) })
}
@_cdecl("nw_connection_get_maximum_datagram_size") public func largestDatagram(_ object: AnyObject?) -> UInt32 { connection(object)?.largestDatagram ?? 0 }
