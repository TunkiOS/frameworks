import Dispatch
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#elseif canImport(Bionic)
import Bionic
#endif

/// Reads and writes an open channel's socket, on queues of its own.
final class ChannelStream: @unchecked Sendable {
    enum Event: Sendable {
        case data([UInt8])
        /// It is closed, from here or from the other side. Nothing follows.
        case closed
    }
    /// The bytes that are read before somebody takes them. The other side then has to wait.
    static let mostWaiting = 0x4_0000

    private struct State {
        var isClosed = false, isPaused = false, waiting = 0
        var source: (any DispatchSourceRead)?
    }
    private let descriptor: Int32, readSize: Int
    private let state = Guarded(State())
    private let reader = DispatchQueue(label: "org.tunki.IOBluetooth.read"), writer = DispatchQueue(label: "org.tunki.IOBluetooth.write")
    private let tell: @Sendable (Event) -> Void

    init(descriptor: Int32, readSize: Int, tell: @escaping @Sendable (Event) -> Void) {
        (self.descriptor, self.readSize, self.tell) = (descriptor, readSize, tell)
        _ = fcntl(descriptor, F_SETFL, fcntl(descriptor, F_GETFL) | O_NONBLOCK)
        #if canImport(Darwin)
        var isOn: Int32 = 1
        setsockopt(descriptor, SOL_SOCKET, SO_NOSIGPIPE, &isOn, socklen_t(MemoryLayout<Int32>.size))
        #endif
    }

    /// Begins to read. It keeps itself until it is closed.
    func start() {
        let source = DispatchSource.makeReadSource(fileDescriptor: descriptor, queue: reader)
        source.setEventHandler { self.read() }
        source.setCancelHandler { [writer, descriptor] in
            source.setEventHandler(handler: nil)
            writer.async { _ = closeDescriptor(descriptor) }
        }
        let isClosed = state { state in
            if !state.isClosed { state.source = source }
            return state.isClosed
        }
        source.resume()
        if isClosed { source.cancel() }
    }

    private func read() {
        var bytes = [UInt8](repeating: 0, count: readSize)
        let count = recv(descriptor, &bytes, readSize, 0)
        if count < 0, [EAGAIN, EWOULDBLOCK, EINTR].contains(errno) { return }
        guard count > 0 else { return close() }
        bytes.removeLast(readSize - count)
        let isOpen = state { state in
            guard !state.isClosed else { return false }
            state.waiting += count
            if state.waiting > ChannelStream.mostWaiting, !state.isPaused {
                state.isPaused = true
                state.source?.suspend()
            }
            return true
        }
        if isOpen { tell(.data(bytes)) }
    }

    /// Says that somebody took bytes that were read.
    func take(_ count: Int) {
        state { state in
            state.waiting -= count
            guard state.isPaused, state.waiting <= ChannelStream.mostWaiting else { return }
            state.isPaused = false
            state.source?.resume()
        }
    }

    /// Writes after what was given before, and calls back when the system has it all.
    func write(_ bytes: [UInt8], _ done: @escaping @Sendable (Result) -> Void) {
        writer.async { done(self.send(bytes)) }
    }

    private func send(_ bytes: [UInt8]) -> Result {
        #if canImport(Darwin)
        let flags: Int32 = 0
        #else
        let flags = Int32(MSG_NOSIGNAL)
        #endif
        var sent = 0
        while sent < bytes.count {
            guard !state({ $0.isClosed }) else { return .aborted }
            let count = bytes.withUnsafeBytes { sendBytes(descriptor, $0.baseAddress! + sent, bytes.count - sent, flags) }
            if count >= 0 {
                sent += count
            } else if errno == EAGAIN || errno == EWOULDBLOCK {
                // Looks at whether it was closed now and then.
                var waiter = pollfd(fd: descriptor, events: Int16(POLLOUT), revents: 0)
                _ = poll(&waiter, 1, 200)
            } else if errno == ENOBUFS {
                usleep(2000)
            } else if errno != EINTR {
                return [EPIPE, ECONNRESET, ENOTCONN].contains(errno) ? .notOpen : .inputOutput
            }
        }
        return .success
    }

    func close() {
        let (wasOpen, source, wasPaused) = state { state in
            defer { (state.isClosed, state.source, state.isPaused) = (true, nil, false) }
            return (!state.isClosed, state.source, state.isPaused)
        }
        guard wasOpen else { return }
        shutdown(descriptor, Int32(SHUT_RDWR))
        if let source {
            source.cancel()
            // A paused source doesn't tell that it was canceled.
            if wasPaused { source.resume() }
        } else {
            writer.async { [descriptor] in _ = closeDescriptor(descriptor) }
        }
        tell(.closed)
    }
}

// The system's functions, whose names the class has too.
private func closeDescriptor(_ descriptor: Int32) -> Int32 { close(descriptor) }
private func sendBytes(_ descriptor: Int32, _ bytes: UnsafeRawPointer, _ count: Int, _ flags: Int32) -> Int { send(descriptor, bytes, count, flags) }

/// Closes a channel that nobody takes.
public func discard(_ link: ChannelLink) { _ = closeDescriptor(link.descriptor) }
