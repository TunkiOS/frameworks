import CoreFoundation
import Darwin
import Foundation

/// The socket descriptor comes from the PAL. NSStream scheduling is adapted
/// using Core Foundation's descriptor source, without requiring CFNetwork's
/// private socket-stream implementation on PureDarwin.
private final class StreamReadiness {
    weak var owner: L2CAPStreamState?
    init(_ owner: L2CAPStreamState) { self.owner = owner }
}

private final class L2CAPStreamState {
    enum Direction { case read, write }

    private struct Schedule {
        let loop: CFRunLoop
        let mode: CFRunLoopMode
    }

    private let lock = NSRecursiveLock()
    private let direction: Direction
    private var fd: Int32
    private var descriptor: CFFileDescriptor?
    private var source: CFRunLoopSource?
    private var schedules: [Schedule] = []
    private var currentStatus = Stream.Status.notOpen
    private var currentError: Error?
    private var lifetime: AnyObject?
    var deliver: ((Stream.Event) -> Void)?

    init(fd: Int32, direction: Direction, lifetime: AnyObject? = nil) {
        self.fd = fd
        self.direction = direction
        self.lifetime = lifetime
    }

    deinit { close() }

    var status: Stream.Status {
        lock.lock(); defer { lock.unlock() }
        return currentStatus
    }

    var error: Error? {
        lock.lock(); defer { lock.unlock() }
        return currentError
    }

    private var callbackType: CFOptionFlags {
        direction == .read ? CFOptionFlags(kCFFileDescriptorReadCallBack) : CFOptionFlags(kCFFileDescriptorWriteCallBack)
    }

    private func makeSource() -> CFRunLoopSource? {
        if let source { return source }
        guard fd >= 0 else { return nil }
        let box = StreamReadiness(self)
        var context = CFFileDescriptorContext(version: 0, info: Unmanaged.passUnretained(box).toOpaque(), retain: { info in
            guard let info else { return nil }
            return Unmanaged<StreamReadiness>.fromOpaque(info).retain().toOpaque()
        }, release: { info in
            if let info { Unmanaged<StreamReadiness>.fromOpaque(info).release() }
        }, copyDescription: nil)
        guard let descriptor = CFFileDescriptorCreate(kCFAllocatorDefault, fd, true, { _, _, info in
            guard let info else { return }
            Unmanaged<StreamReadiness>.fromOpaque(info).takeUnretainedValue().owner?.ready()
        }, &context) else { return nil }
        self.descriptor = descriptor
        let source = CFFileDescriptorCreateRunLoopSource(kCFAllocatorDefault, descriptor, 0)
        self.source = source
        return source
    }

    private func arm() {
        if currentStatus == .open, !schedules.isEmpty, let descriptor { CFFileDescriptorEnableCallBacks(descriptor, callbackType) }
    }

    func schedule(_ runLoop: RunLoop, mode: RunLoop.Mode) {
        lock.lock(); defer { lock.unlock() }
        guard currentStatus != .closed, let source = makeSource() else { return }
        let loop = runLoop.getCFRunLoop()
        let mode = CFRunLoopMode(rawValue: mode.rawValue as CFString)
        guard !schedules.contains(where: { $0.loop === loop && CFEqual($0.mode.rawValue, mode.rawValue) }) else { return }
        schedules.append(Schedule(loop: loop, mode: mode))
        CFRunLoopAddSource(loop, source, mode)
        arm()
    }

    func remove(_ runLoop: RunLoop, mode: RunLoop.Mode) {
        lock.lock(); defer { lock.unlock() }
        let loop = runLoop.getCFRunLoop()
        let mode = CFRunLoopMode(rawValue: mode.rawValue as CFString)
        if let source { CFRunLoopRemoveSource(loop, source, mode) }
        schedules.removeAll { $0.loop === loop && CFEqual($0.mode.rawValue, mode.rawValue) }
        if schedules.isEmpty, let descriptor { CFFileDescriptorDisableCallBacks(descriptor, callbackType) }
    }

    private func emit(_ event: Stream.Event) {
        lock.lock()
        let schedule = schedules.first
        lock.unlock()
        if let schedule {
            CFRunLoopPerformBlock(schedule.loop, schedule.mode.rawValue) { [weak self] in self?.deliver?(event) }
            CFRunLoopWakeUp(schedule.loop)
        } else { deliver?(event) }
    }

    func open() {
        lock.lock()
        guard currentStatus == .notOpen else { lock.unlock(); return }
        if fd < 0 {
            currentStatus = .error
            currentError = NSError(domain: NSPOSIXErrorDomain, code: Int(EBADF))
            lock.unlock()
            emit(.errorOccurred)
            return
        }
        currentStatus = .open
        arm()
        lock.unlock()
        emit(.openCompleted)
    }

    func close() {
        lock.lock(); defer { lock.unlock() }
        guard currentStatus != .closed else { return }
        currentStatus = .closed
        if fd >= 0 {
            _ = shutdown(fd, direction == .read ? SHUT_RD : SHUT_WR)
            if let descriptor { CFFileDescriptorInvalidate(descriptor) }
            else { Darwin.close(fd) }
        }
        fd = -1
        if let source { CFRunLoopSourceInvalidate(source) }
        descriptor = nil
        source = nil
        schedules.removeAll()
        lifetime = nil
    }

    private func ready() {
        lock.lock()
        guard currentStatus == .open else { lock.unlock(); return }
        var event: Stream.Event = direction == .read ? .hasBytesAvailable : .hasSpaceAvailable
        if direction == .read {
            var byte: UInt8 = 0
            let result = recv(fd, &byte, 1, MSG_PEEK | MSG_DONTWAIT)
            if result == 0 {
                currentStatus = .atEnd
                event = .endEncountered
            } else if result < 0 {
                if errno == EAGAIN || errno == EWOULDBLOCK || errno == EINTR {
                    arm()
                    lock.unlock()
                    return
                }
                currentStatus = .error
                currentError = NSError(domain: NSPOSIXErrorDomain, code: Int(errno))
                event = .errorOccurred
            }
        }
        lock.unlock()
        deliver?(event)
    }

    var available: Bool {
        lock.lock(); defer { lock.unlock() }
        guard currentStatus == .open, fd >= 0 else { return false }
        let events = Int16(direction == .read ? POLLIN : POLLOUT)
        var descriptor = pollfd(fd: fd, events: events, revents: 0)
        return poll(&descriptor, 1, 0) > 0 && descriptor.revents & events != 0
    }

    private func duplicate() -> Int32? {
        lock.lock(); defer { lock.unlock() }
        guard currentStatus == .open, fd >= 0 else { return nil }
        let copy = dup(fd)
        return copy >= 0 ? copy : nil
    }

    private func complete(_ count: Int, failure: Int32, reading: Bool) -> Int {
        lock.lock()
        var event: Stream.Event?
        if currentStatus == .open {
            if count < 0 {
                currentStatus = .error
                currentError = NSError(domain: NSPOSIXErrorDomain, code: Int(failure))
                event = .errorOccurred
            } else if reading && count == 0 {
                currentStatus = .atEnd
                event = .endEncountered
            } else {
                arm()
            }
        }
        lock.unlock()
        if let event { emit(event) }
        return count
    }

    func read(_ buffer: UnsafeMutablePointer<UInt8>, length: Int) -> Int {
        guard length > 0 else { return 0 }
        guard let socket = duplicate() else { return status == .atEnd ? 0 : -1 }
        defer { Darwin.close(socket) }
        var count: Int
        repeat { count = recv(socket, buffer, length, 0) } while count < 0 && errno == EINTR
        return complete(count, failure: errno, reading: true)
    }

    func write(_ buffer: UnsafePointer<UInt8>, length: Int) -> Int {
        guard length > 0 else { return 0 }
        guard let socket = duplicate() else { return -1 }
        defer { Darwin.close(socket) }
        var count: Int
        repeat { count = send(socket, buffer, length, 0) } while count < 0 && errno == EINTR
        return complete(count, failure: errno, reading: false)
    }
}

private final class L2CAPInputStream: InputStream {
    private let channel: L2CAPStreamState
    private weak var channelDelegate: (any StreamDelegate)?

    override var delegate: (any StreamDelegate)? {
        get { channelDelegate }
        set { channelDelegate = newValue }
    }

    init(fd: Int32, lifetime: AnyObject?) {
        channel = L2CAPStreamState(fd: fd, direction: .read, lifetime: lifetime)
        super.init(data: Data())
        channel.deliver = { [weak self] event in
            guard let self else { return }
            self.delegate?.stream?(self, handle: event)
        }
    }

    override func open() { channel.open() }
    override func close() { channel.close() }
    override var streamStatus: Stream.Status { channel.status }
    override var streamError: Error? { channel.error }
    override func property(forKey key: Stream.PropertyKey) -> Any? { nil }
    override func setProperty(_ property: Any?, forKey key: Stream.PropertyKey) -> Bool { false }
    override var hasBytesAvailable: Bool { channel.available }
    override func read(_ buffer: UnsafeMutablePointer<UInt8>, maxLength len: Int) -> Int { channel.read(buffer, length: len) }
    override func getBuffer(_ buffer: UnsafeMutablePointer<UnsafeMutablePointer<UInt8>?>, length len: UnsafeMutablePointer<Int>) -> Bool { false }
    override func schedule(in aRunLoop: RunLoop, forMode mode: RunLoop.Mode) { channel.schedule(aRunLoop, mode: mode) }
    override func remove(from aRunLoop: RunLoop, forMode mode: RunLoop.Mode) { channel.remove(aRunLoop, mode: mode) }
}

private final class L2CAPOutputStream: OutputStream {
    private let channel: L2CAPStreamState
    private weak var channelDelegate: (any StreamDelegate)?

    override var delegate: (any StreamDelegate)? {
        get { channelDelegate }
        set { channelDelegate = newValue }
    }

    init(fd: Int32, lifetime: AnyObject?) {
        channel = L2CAPStreamState(fd: fd, direction: .write, lifetime: lifetime)
        super.init(toMemory: ())
        channel.deliver = { [weak self] event in
            guard let self else { return }
            self.delegate?.stream?(self, handle: event)
        }
    }

    override func open() { channel.open() }
    override func close() { channel.close() }
    override var streamStatus: Stream.Status { channel.status }
    override var streamError: Error? { channel.error }
    override func property(forKey key: Stream.PropertyKey) -> Any? { nil }
    override func setProperty(_ property: Any?, forKey key: Stream.PropertyKey) -> Bool { false }
    override var hasSpaceAvailable: Bool { channel.available }
    override func write(_ buffer: UnsafePointer<UInt8>, maxLength len: Int) -> Int { channel.write(buffer, length: len) }
    override func schedule(in aRunLoop: RunLoop, forMode mode: RunLoop.Mode) { channel.schedule(aRunLoop, mode: mode) }
    override func remove(from aRunLoop: RunLoop, forMode mode: RunLoop.Mode) { channel.remove(aRunLoop, mode: mode) }
}

func makeL2CAPStreams(fd: Int32, lifetime: AnyObject? = nil) -> (InputStream, OutputStream)? {
    let output = dup(fd)
    guard output >= 0 else { Darwin.close(fd); return nil }
    var one: Int32 = 1
    guard fcntl(output, F_SETFD, FD_CLOEXEC) == 0,
          setsockopt(output, SOL_SOCKET, SO_NOSIGPIPE, &one, socklen_t(MemoryLayout<Int32>.size)) == 0 else {
        Darwin.close(fd)
        Darwin.close(output)
        return nil
    }
    return (L2CAPInputStream(fd: fd, lifetime: lifetime), L2CAPOutputStream(fd: output, lifetime: lifetime))
}
