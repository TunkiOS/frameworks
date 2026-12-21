import Foundation
import MobileDevicePrivate

/// A connection to a service on a device: the object behind an `AMDServiceConnectionRef`.
final class ServiceConnectionObject: NSObject, @unchecked Sendable {
    private let state = NSCondition()
    private var service: OpaquePointer?
    /// How many calls are using the service handle right now.
    private var active = 0
    /// Keeps the device, and so its multiplexer connection, open.
    private let device: DeviceObject
    /// The program's end of a socket pair, and ours, which two threads join to the service.
    private var programSocket: Int32 = -1
    private var bridgeSocket: Int32 = -1
    private var bridging = false

    init(service: OpaquePointer, device: DeviceObject) {
        (self.service, self.device) = (service, device)
        super.init()
        References.register(self)
    }

    deinit {
        References.unregister(self)
        invalidate()
    }

    /// Takes the service handle for a call; nil once the connection is closed.
    private func begin() -> OpaquePointer? {
        state.lock()
        defer { state.unlock() }
        guard let service else { return nil }
        active += 1
        return service
    }

    private func end() {
        state.lock()
        active -= 1
        state.broadcast()
        state.unlock()
    }

    /// Sends all the bytes; how many went, or -1.
    func send(_ bytes: UnsafeRawPointer, count: Int) -> Int {
        guard let backend = Libraries.backend, let service = begin() else { return -1 }
        defer { end() }
        var done = 0
        while done < count {
            let (status, sent) = backend.serviceSend(service, bytes: bytes + done, count: UInt32(min(count - done, 1 << 20)))
            guard status == 0, sent > 0 else { return done > 0 ? done : -1 }
            done += Int(sent)
        }
        return done
    }

    /// Waits up to `timeout` milliseconds for bytes: how many came, 0 on a timeout, or -1.
    func receive(into buffer: UnsafeMutableRawPointer, count: Int, timeout: UInt32) -> Int {
        guard let backend = Libraries.backend, let service = begin() else { return -1 }
        defer { end() }
        let (status, received) = backend.serviceReceive(service, into: buffer, count: UInt32(min(count, 1 << 20)), timeout: timeout)
        if status == serviceTimeoutStatus { return 0 }
        return status == 0 ? Int(received) : -1
    }

    /// A descriptor on which the program reads and writes the service's bytes.
    func socket() -> Int32 {
        state.lock()
        defer { state.unlock() }
        if programSocket >= 0 { return programSocket }
        var pair: [Int32] = [-1, -1]
        guard service != nil, socketpair(AF_UNIX, SOCK_STREAM, 0, &pair) == 0 else { return -1 }
        (programSocket, bridgeSocket, bridging) = (pair[0], pair[1], true)
        for towardDevice in [true, false] {
            Thread.detachNewThread { [self] in pump(towardDevice: towardDevice) }
        }
        return programSocket
    }

    private var isBridging: Bool {
        state.lock()
        defer { state.unlock() }
        return bridging
    }

    /// Moves bytes between the socket and the service until either closes.
    private func pump(towardDevice: Bool) {
        var buffer = [UInt8](repeating: 0, count: 64 * 1024)
        let bridge = bridgeSocket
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
        state.lock()
        defer { state.unlock() }
        guard bridging else { return }
        bridging = false
        if bridgeSocket >= 0 { close(bridgeSocket) }
        bridgeSocket = -1
    }

    /// Closes the connection once the calls using it have returned.
    func invalidate() {
        endBridge()
        state.lock()
        let closing = service
        service = nil
        while active > 0 { state.wait() }
        state.unlock()
        if let closing { Libraries.backend?.serviceFree(closing) }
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
