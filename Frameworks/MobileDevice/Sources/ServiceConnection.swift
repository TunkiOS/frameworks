import Foundation
import MobileDevicePrivate

/// A connection to a service on a device: the object behind an `AMDServiceConnectionRef`.
final class ServiceConnectionObject: NSObject, @unchecked Sendable {
    private let lock = NSLock()
    /// The library's connection; a call holds it while it runs, so it is freed once the last call returns.
    private var service: ServiceClient?
    /// The service's name, so that it can be started again.
    let name: String
    /// The device the service runs on.
    let device: DeviceObject
    /// The program's end of a socket pair, and ours, which two threads join to the service.
    private var programSocket: Int32 = -1
    private var bridgeSocket: Int32 = -1
    private var bridging = false

    init(service: ServiceClient, name: String, device: DeviceObject) {
        (self.service, self.name, self.device) = (service, name, device)
        super.init()
        References.register(self)
    }

    deinit {
        References.unregister(self)
        invalidate()
    }

    private var current: ServiceClient? { lock.withLock { service } }

    /// Sends all the bytes; how many went, or -1.
    func send(_ bytes: UnsafeRawPointer, count: Int) -> Int {
        guard let service = current else { return -1 }
        var done = 0
        while done < count {
            guard let sent = service.send(bytes + done, count: count - done), sent > 0 else { return done > 0 ? done : -1 }
            done += sent
        }
        return done
    }

    /// Waits up to `timeout` milliseconds for bytes: how many came, 0 on a timeout, or -1.
    func receive(into buffer: UnsafeMutableRawPointer, count: Int, timeout: UInt32) -> Int {
        current?.receive(into: buffer, count: count, timeout: timeout) ?? -1
    }

    /// A descriptor on which the program reads and writes the service's bytes.
    func socket() -> Int32 {
        lock.lock()
        defer { lock.unlock() }
        if programSocket >= 0 { return programSocket }
        var pair: [Int32] = [-1, -1]
        guard service != nil, socketpair(AF_UNIX, SOCK_STREAM, 0, &pair) == 0 else { return -1 }
        (programSocket, bridgeSocket, bridging) = (pair[0], pair[1], true)
        Self.tableLock.withLock { Self.bySocket[pair[0]] = Weak(self) }
        for towardDevice in [true, false] {
            Thread.detachNewThread { [self] in pump(towardDevice: towardDevice) }
        }
        return programSocket
    }

    private final class Weak {
        weak var connection: ServiceConnectionObject?
        init(_ connection: ServiceConnectionObject) { self.connection = connection }
    }

    /// The connections by the descriptor `socket()` gave the program.
    nonisolated(unsafe) private static var bySocket: [Int32: Weak] = [:]
    private static let tableLock = NSLock()

    /// The connection whose descriptor for the program is this one.
    static func find(socket: Int32) -> ServiceConnectionObject? {
        tableLock.withLock { bySocket[socket]?.connection }
    }

    /// Starts the same service again, with a session if the device has none,
    /// for a program whose connection the device closed (it does when a sync
    /// ends, while the program still holds the connection).
    func restart() -> ServiceConnectionObject? {
        if !device.hasSession { _ = device.startSession() }
        guard let fresh = device.startService(name).connection, fresh.socket() >= 0 else { return nil }
        return fresh
    }

    private var isBridging: Bool { lock.withLock { bridging } }

    /// Moves bytes between the socket and the service until either closes.
    private func pump(towardDevice: Bool) {
        var buffer = [UInt8](repeating: 0, count: 64 * 1024)
        let bridge = lock.withLock { bridgeSocket }
        while isBridging {
            if towardDevice {
                var poller = pollfd(fd: bridge, events: Int16(POLLIN), revents: 0)
                guard poll(&poller, 1, 500) >= 0 else { break }
                guard poller.revents & Int16(POLLIN) != 0 else {
                    if poller.revents & Int16(POLLHUP | POLLERR) != 0 { break }
                    continue
                }
                let count = read(bridge, &buffer, buffer.count)
                guard count > 0, send(buffer, count: count) == count else { break }
            } else {
                let count = receive(into: &buffer, count: buffer.count, timeout: 500)
                if count < 0 { break }
                var done = 0
                while done < count {
                    let written = buffer.withUnsafeBytes { write(bridge, $0.baseAddress! + done, count - done) }
                    if written <= 0 { return endBridge() }
                    done += written
                }
            }
        }
        endBridge()
    }

    private func endBridge() {
        lock.withLock {
            guard bridging else { return }
            bridging = false
            if bridgeSocket >= 0 { close(bridgeSocket) }
            bridgeSocket = -1
        }
    }

    /// Closes the connection; the library's is freed once the calls using it have returned.
    func invalidate() {
        endBridge()
        let socket = lock.withLock { () -> Int32 in
            service = nil
            return programSocket
        }
        if socket >= 0 {
            Self.tableLock.withLock { if Self.bySocket[socket].map({ $0.connection == nil || $0.connection === self }) == true { Self.bySocket[socket] = nil } }
        }
    }
}

@c(AMDeviceSecureStartService)
public func startDeviceService(_ device: UnsafeRawPointer?, _ service: UnsafeRawPointer?, _ options: UnsafeRawPointer?,
                               _ connection: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let device = Devices.device(device), let name = text(service), let connection else { return AMDError.invalidArgument }
    let started = device.startService(name)
    guard let made = started.connection else { return started.error }
    connection.pointee = References.retained(made)
    return AMDError.success
}

private func serviceConnection(_ reference: UnsafeRawPointer?) -> ServiceConnectionObject? {
    References.resolve(reference, as: ServiceConnectionObject.self)
}

@c(AMDServiceConnectionSend)
public func sendToService(_ connection: UnsafeRawPointer?, _ bytes: UnsafeRawPointer?, _ count: Int) -> Int {
    guard let connection = serviceConnection(connection), let bytes else { return -1 }
    return connection.send(bytes, count: count)
}

@c(AMDServiceConnectionReceive)
public func receiveFromService(_ connection: UnsafeRawPointer?, _ buffer: UnsafeMutableRawPointer?, _ count: Int) -> Int {
    guard let connection = serviceConnection(connection), let buffer else { return -1 }
    return connection.receive(into: buffer, count: count, timeout: 30_000)
}

@c(AMDServiceConnectionInvalidate)
public func invalidateServiceConnection(_ connection: UnsafeRawPointer?) { serviceConnection(connection)?.invalidate() }

@c(AMDServiceConnectionGetSocket)
public func serviceConnectionSocket(_ connection: UnsafeRawPointer?) -> Int32 { serviceConnection(connection)?.socket() ?? -1 }

@c(AMDServiceConnectionGetSecureIOContext)
public func serviceConnectionSecureContext(_ connection: UnsafeRawPointer?) -> UnsafeRawPointer? { nil }
