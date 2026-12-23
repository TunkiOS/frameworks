import Dispatch
import Foundation
import Security

/// TLS over a stream, by the Secure Transport functions of Security.
///
/// The peer is checked against the name in the endpoint. What the program set in sec_protocol_options_t can't be read from outside
/// Security, so that a connection with TLS is as strict as it is by itself.
final class TLSLayer: Layer {
    private let context: SSLContext?
    private var input: [UInt8] = [], position = 0
    private var isOpen = false, isStopped = false, lowerHasEnded = false, isHandling = false
    private var waiting: [(bytes: [UInt8], completion: SendCompletion)] = []
    private let isServer: Bool

    init(over lower: Layer, of connection: Connection, isServer: Bool) {
        self.isServer = isServer
        context = SSLCreateContext(nil, isServer ? .serverSide : .clientSide, .streamType)
        super.init(.tls, over: lower, of: connection)
    }

    override var hasMessages: Bool { false }
    override var streamName: String { "tls" }
    override func makeMetadata() -> Metadata? { Metadata(.tls) }

    override func lowerIsReady() {
        guard let context else { return fail(errSecParam) }
        // Both functions get this object, which lives as long as the context is used.
        SSLSetConnection(context, Unmanaged.passUnretained(self).toOpaque())
        SSLSetIOFuncs(context, { connection, buffer, count in
            Unmanaged<TLSLayer>.fromOpaque(connection).takeUnretainedValue().read(buffer, count)
        }, { connection, buffer, count in
            Unmanaged<TLSLayer>.fromOpaque(connection).takeUnretainedValue().write(buffer, count)
        })
        if !isServer, let name = connection?.endpoint.hostName { SSLSetPeerDomainName(context, name, name.utf8.count) }
        proceed()
    }

    private func read(_ buffer: UnsafeMutableRawPointer, _ count: UnsafeMutablePointer<Int>) -> OSStatus {
        let wanted = count.pointee, given = min(wanted, input.count - position)
        input.withUnsafeBytes { if given > 0 { buffer.copyMemory(from: $0.baseAddress! + position, byteCount: given) } }
        position += given
        if position == input.count { (input, position) = ([], 0) }
        count.pointee = given
        return given == wanted ? noErr : lowerHasEnded ? errSSLClosedGraceful : errSSLWouldBlock
    }

    /// The layer below keeps what it can't send at once.
    private func write(_ buffer: UnsafeRawPointer, _ count: UnsafeMutablePointer<Int>) -> OSStatus {
        lower?.send(Array(UnsafeRawBufferPointer(start: buffer, count: count.pointee)), .defaultMessage, isEnd: true) { _ in }
        return noErr
    }

    override func lowerReceived(_ bytes: [UInt8], _ message: ContentContext?, isEnd: Bool) {
        input += bytes
        proceed()
    }
    override func lowerEnded() {
        lowerHasEnded = true
        proceed()
    }

    private func fail(_ status: OSStatus) {
        guard !isStopped else { return }
        isStopped = true
        user?.lowerFailed(NetworkError(.tls, status))
    }

    /// Goes on with the handshake, or with what came.
    private func proceed() {
        guard let context, !isStopped, !isHandling else { return }
        isHandling = true
        defer { isHandling = false }
        if !isOpen {
            let status = SSLHandshake(context)
            if status == errSSLWouldBlock { return lowerHasEnded ? fail(errSSLClosedAbort) : () }
            guard status == noErr else { return fail(status) }
            isOpen = true
            user?.lowerIsReady()
            let waiting = waiting
            self.waiting = []
            waiting.forEach { encrypt($0.bytes, $0.completion) }
        }
        var buffer = [UInt8](repeating: 0, count: 16384)
        while !isStopped {
            var count = 0
            let status = SSLRead(context, &buffer, buffer.count, &count)
            if count > 0 { user?.lowerReceived(Array(buffer.prefix(count)), nil, isEnd: false) }
            switch status {
            case noErr where count > 0: continue
            case noErr, errSSLWouldBlock: return
            case errSSLClosedGraceful, errSSLClosedNoNotify:
                user?.lowerEnded()
                return
            default: return fail(status)
            }
        }
    }

    private func encrypt(_ bytes: [UInt8], _ completion: SendCompletion) {
        guard let context, !bytes.isEmpty else { return completion(nil) }
        var start = 0
        while start < bytes.count {
            var count = 0
            let status = bytes.withUnsafeBytes { SSLWrite(context, $0.baseAddress! + start, $0.count - start, &count) }
            guard status == noErr else { return completion(NetworkError(.tls, status)) }
            start += count
        }
        completion(nil)
    }

    override func send(_ bytes: [UInt8], _ context: ContentContext, isEnd: Bool, _ completion: @escaping SendCompletion) {
        guard !isStopped else { return completion(.notConnected) }
        if isOpen { encrypt(bytes, completion) } else { waiting.append((bytes, completion)) }
    }

    override func finish(_ completion: @escaping SendCompletion) {
        if let context, isOpen, !isStopped { SSLClose(context) }
        lower?.finish(completion)
    }

    override func stop(isAbrupt: Bool) {
        if let context, isOpen, !isStopped, !isAbrupt { SSLClose(context) }
        isStopped = true
        waiting.forEach { $0.completion(.cancelled) }
        waiting = []
        lower?.stop(isAbrupt: isAbrupt)
    }
}
