import Dispatch
import Foundation
import NetworkPrivate

/// What is behind nw_ws_request_t: what a client wants of a server.
final class WebSocketRequest: NSObject, OS_nw_ws_request {
    let offer: WebSocketHandshake.Offer
    init(_ offer: WebSocketHandshake.Offer) { self.offer = offer }
}

/// What is behind nw_ws_response_t: what a server says to that.
final class WebSocketResponse: NSObject, OS_nw_ws_response {
    /// The numbers of the C interface.
    let status: UInt32
    let subprotocol: Text?
    let fields: Guarded<[HeaderField]>
    init(_ status: UInt32, _ subprotocol: String?, _ fields: [HeaderField] = []) {
        (self.status, self.subprotocol, self.fields) = (status, subprotocol.map { Text($0) }, Guarded(fields))
    }
    static let accept: UInt32 = 1
}

/// WebSocket (RFC 6455) over a stream.
final class WebSocketLayer: Layer {
    private let options: Options.WebSocket
    private let isServer: Bool
    private var input = ByteQueue()
    private var reader: WebSocketReader
    private var key = "", isOpen = false, isAnswering = false, isStopped = false
    private var isInsideMessage = false, hasSentClose = false
    private var response: WebSocketResponse?
    private var pongs: [Callback<Metadata.WebSocket.Pong>] = []

    init(_ options: Options, over lower: Layer, of connection: Connection, isServer: Bool) {
        self.options = options.settings.value.webSocket
        self.isServer = isServer
        reader = WebSocketReader(expectsMask: isServer, limit: self.options.maximumSize)
        super.init(.webSocket, over: lower, of: connection)
    }

    override var hasMessages: Bool { true }
    override func makeMetadata() -> Metadata? { .webSocket(-1, response: response) }

    // MARK: The handshake

    override func lowerIsReady() {
        if options.skipsHandshake { return open() }
        guard !isServer else { return }
        // Only a URL says what to ask for.
        guard let address = connection?.endpoint.resource else { return fail(.aborted) }
        key = base64((0..<16).map { _ in .random(in: 0...255) })
        write(WebSocketHandshake.request(for: address, key: key, subprotocols: options.subprotocols, fields: options.fields))
    }

    private func write(_ bytes: [UInt8], _ completion: @escaping SendCompletion = { _ in }) { lower?.send(bytes, .defaultMessage, isEnd: true, completion) }

    private func open() {
        isOpen = true
        user?.lowerIsReady()
        reader.add(input.takeAll())
        readMessages()
    }

    private func shakeHands() {
        guard !isAnswering else { return }
        do {
            guard let head = try MessageHead.take(from: &input) else { return }
            if isServer { try answer(WebSocketHandshake.Offer(head)) } else {
                let agreement = try WebSocketHandshake.Agreement(head, key: key, offered: options.subprotocols)
                response = WebSocketResponse(WebSocketResponse.accept, agreement.subprotocol, agreement.fields)
                open()
            }
        } catch {
            fail(.aborted)
        }
    }

    /// Asks the program, if it wants to be asked.
    ///
    /// QUIRK: without a handler, and if the handler gives nothing, the client is accepted and none of its subprotocols chosen. Observed on
    /// macOS 27.0; Tests/main.m, "WebSocket".
    private func answer(_ offer: WebSocketHandshake.Offer) {
        guard let handler = options.answer, let connection else { return accept(offer, nil) }
        isAnswering = true
        handler.queue.async { [weak self] in
            let response = handler.block(WebSocketRequest(offer)) as? WebSocketResponse
            connection.work.async {
                guard let self, !self.isStopped else { return }
                self.isAnswering = false
                if response?.status ?? WebSocketResponse.accept == WebSocketResponse.accept { return self.accept(offer, response) }
                self.write(WebSocketHandshake.refusal)
                self.fail(.aborted)
            }
        }
    }

    private func accept(_ offer: WebSocketHandshake.Offer, _ response: WebSocketResponse?) {
        self.response = response ?? WebSocketResponse(WebSocketResponse.accept, nil)
        write(WebSocketHandshake.acceptance(of: offer, subprotocol: response?.subprotocol?.string, fields: options.fields + (response?.fields.value ?? [])))
        open()
    }

    // MARK: Messages

    override func lowerReceived(_ bytes: [UInt8], _ message: ContentContext?, isEnd: Bool) {
        guard !isStopped else { return }
        if isOpen {
            reader.add(bytes)
            readMessages()
        } else {
            input.append(bytes)
            shakeHands()
        }
    }
    override func lowerEnded() { if isOpen { user?.lowerEnded() } else { fail(.aborted) } }

    private func fail(_ error: NetworkError) {
        guard !isStopped else { return }
        isStopped = true
        dropPongs(isOpen ? .cancelled : .aborted)
        user?.lowerFailed(error)
    }
    private func dropPongs(_ error: NetworkError) {
        let pongs = pongs
        self.pongs = []
        for pong in pongs { pong.queue.async { pong.block(error) } }
    }

    private func readMessages() {
        do {
            while !isStopped, let message = try reader.next() { handle(message) }
        } catch {
            sendClose(error == .tooBig ? WebSocketCloseCode.tooBig : WebSocketCloseCode.protocolError)
            fail(error == .tooBig ? NetworkError(EMSGSIZE) : .violation)
        }
    }

    /// QUIRK: pings, pongs and closing are messages for the program too, whether or not something is done about them here. Observed on
    /// macOS 27.0; Tests/main.m, "WebSocket".
    private func handle(_ message: WebSocketReader.Message) {
        switch message.opcode {
        case WebSocketOpcode.ping where options.repliesToPings: write(frame(WebSocketOpcode.pong, message.payload))
        case WebSocketOpcode.pong where !pongs.isEmpty:
            let pong = pongs.removeFirst()
            pong.queue.async { pong.block(nil) }
        default: break
        }
        let metadata = Metadata.webSocket(Int32(message.opcode), closeCode: message.closeCode)
        user?.lowerReceived(message.payload, ContentContext("WebSocket", metadata: [metadata]), isEnd: true)
        guard message.opcode == WebSocketOpcode.close else { return }
        // The peer wants to hear the same back, and then nothing more is said.
        sendClose(message.closeCode)
        lower?.finish { _ in }
        fail(.notConnected)
    }

    private func frame(_ opcode: UInt8, _ payload: [UInt8], isFinal: Bool = true) -> [UInt8] {
        webSocketFrame(opcode, payload, isFinal: isFinal, mask: isServer ? nil : (0..<4).map { _ in .random(in: 0...255) })
    }
    private func sendClose(_ code: UInt16) {
        guard !hasSentClose else { return }
        hasSentClose = true
        write(frame(WebSocketOpcode.close, webSocketClosing(code)))
    }

    /// QUIRK: content without the metadata of a message fails with EIO, and so does the connection. A reason for closing that is a single
    /// byte, and an opcode that isn't one, fail with EPROTO. Observed on macOS 27.0; Tests/main.m, "WebSocket".
    override func send(_ bytes: [UInt8], _ context: ContentContext, isEnd: Bool, _ completion: @escaping SendCompletion) {
        guard !isStopped, !hasSentClose else { return completion(.notConnected) }
        guard let metadata = context.metadata(.webSocket)?.settings.value.webSocket else {
            let error = NetworkError(EIO)
            completion(error)
            return fail(error)
        }
        switch UInt8(truncatingIfNeeded: metadata.opcode) {
        case WebSocketOpcode.text, WebSocketOpcode.binary:
            let opcode = isInsideMessage ? WebSocketOpcode.continuation : UInt8(metadata.opcode)
            isInsideMessage = !isEnd
            write(frame(opcode, bytes, isFinal: isEnd), completion)
        case WebSocketOpcode.ping where bytes.count <= 125:
            if let pong = metadata.pong { pongs.append(pong) }
            write(frame(WebSocketOpcode.ping, bytes), completion)
        case WebSocketOpcode.pong where bytes.count <= 125:
            write(frame(WebSocketOpcode.pong, bytes), completion)
        case WebSocketOpcode.close where bytes.count <= 123 && bytes.count != 1:
            hasSentClose = true
            let code = metadata.closeCode == 0 ? WebSocketCloseCode.none : UInt16(truncatingIfNeeded: metadata.closeCode)
            write(frame(WebSocketOpcode.close, webSocketClosing(code, reason: bytes)), completion)
        default:
            completion(.violation)
            fail(.violation)
        }
    }

    override func stop(isAbrupt: Bool) {
        if !isStopped { dropPongs(isOpen ? .cancelled : .aborted) }
        isStopped = true
        lower?.stop(isAbrupt: isAbrupt)
    }
}

// MARK: Options

private func change(_ object: AnyObject?, _ body: (inout Options.WebSocket) -> Void) { change(object, .webSocket) { body(&$0.webSocket) } }

/// There is only one version.
@_cdecl("nw_ws_create_options") public func createWebSocketOptions(_ version: UInt32) -> Unmanaged<AnyObject>? { owned(Options(.webSocket)) }
@_cdecl("nw_ws_options_add_additional_header") public func addField(_ object: AnyObject?, _ name: CText?, _ value: CText?) {
    if let name, let value { change(object) { $0.fields.append(HeaderField(String(cString: name), String(cString: value))) } }
}
@_cdecl("nw_ws_options_add_subprotocol") public func addSubprotocol(_ object: AnyObject?, _ name: CText?) {
    if let name { change(object) { $0.subprotocols.append(String(cString: name)) } }
}
@_cdecl("nw_ws_options_set_auto_reply_ping") public func setRepliesToPings(_ object: AnyObject?, _ isOn: Bool) { change(object) { $0.repliesToPings = isOn } }
@_cdecl("nw_ws_options_set_skip_handshake") public func setSkipsHandshake(_ object: AnyObject?, _ isOn: Bool) { change(object) { $0.skipsHandshake = isOn } }
@_cdecl("nw_ws_options_set_maximum_message_size") public func setMaximumSize(_ object: AnyObject?, _ size: Int) { change(object) { $0.maximumSize = max(size, 0) } }
@_cdecl("nw_ws_options_set_client_request_handler")
public func setRequestHandler(_ object: AnyObject?, _ queue: DispatchQueue?, _ handler: (@convention(block) (AnyObject) -> AnyObject?)?) {
    change(object) { $0.answer = handler.map { Callback(queue: queue ?? .global(), block: $0) } }
}

// MARK: Metadata

@_cdecl("nw_ws_create_metadata") public func createWebSocketMetadata(_ opcode: Int32) -> Unmanaged<AnyObject>? { owned(Metadata.webSocket(opcode)) }
@_cdecl("nw_ws_metadata_get_opcode") public func opcode(_ object: AnyObject?) -> Int32 { metadataSettings(object, .webSocket)?.webSocket.opcode ?? -1 }
@_cdecl("nw_ws_metadata_get_close_code") public func closeCode(_ object: AnyObject?) -> Int32 { metadataSettings(object, .webSocket)?.webSocket.closeCode ?? Int32(WebSocketCloseCode.none) }
@_cdecl("nw_ws_metadata_set_close_code") public func setCloseCode(_ object: AnyObject?, _ code: Int32) { changeMetadata(object, .webSocket) { $0.webSocket.closeCode = code } }
@_cdecl("nw_ws_metadata_set_pong_handler")
public func setPongHandler(_ object: AnyObject?, _ queue: DispatchQueue?, _ handler: (@convention(block) (AnyObject?) -> Void)?) {
    changeMetadata(object, .webSocket) { $0.webSocket.pong = handler.map { Callback(queue: queue ?? .global(), block: $0) } }
}
@_cdecl("nw_ws_metadata_copy_server_response") public func copyServerResponse(_ object: AnyObject?) -> Unmanaged<AnyObject>? {
    owned(metadataSettings(object, .webSocket)?.webSocket.response)
}

// MARK: Requests and responses

public typealias FieldReader = @convention(block) (CText, CText) -> Bool

@_cdecl("nw_ws_request_enumerate_subprotocols") public func eachSubprotocol(_ object: AnyObject?, _ body: @convention(block) (CText) -> Bool) -> Bool {
    (object as? WebSocketRequest)?.offer.subprotocols.allSatisfy { body($0) } ?? false
}
@_cdecl("nw_ws_request_enumerate_additional_headers") public func eachRequestField(_ object: AnyObject?, _ body: FieldReader) -> Bool {
    (object as? WebSocketRequest)?.offer.fields.allSatisfy { body($0.name, $0.value) } ?? false
}
@_cdecl("nw_ws_response_create") public func createResponse(_ status: UInt32, _ subprotocol: CText?) -> Unmanaged<AnyObject>? {
    owned(WebSocketResponse(status, subprotocol.map { String(cString: $0) }))
}
@_cdecl("nw_ws_response_get_status") public func responseStatus(_ object: AnyObject?) -> UInt32 { (object as? WebSocketResponse)?.status ?? 0 }
@_cdecl("nw_ws_response_get_selected_subprotocol") public func responseSubprotocol(_ object: AnyObject?) -> CText? { (object as? WebSocketResponse)?.subprotocol?.pointer }
@_cdecl("nw_ws_response_add_additional_header") public func addResponseField(_ object: AnyObject?, _ name: CText?, _ value: CText?) {
    if let name, let value { (object as? WebSocketResponse)?.fields.access { $0.append(HeaderField(String(cString: name), String(cString: value))) } }
}
@_cdecl("nw_ws_response_enumerate_additional_headers") public func eachResponseField(_ object: AnyObject?, _ body: FieldReader) -> Bool {
    (object as? WebSocketResponse)?.fields.value.allSatisfy { body($0.name, $0.value) } ?? false
}
