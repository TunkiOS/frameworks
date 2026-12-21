import Foundation
import MobileDevicePrivate

public typealias AFCCallback = @convention(c) (UnsafeRawPointer?, Int32, UnsafeRawPointer?) -> Void

/// A connection to a device's file service over a descriptor: the object behind an `AFCConnectionRef`.
final class AFCConnectionObject: NSObject, @unchecked Sendable {
    /// The descriptor the operations run on; a new one once the device has closed the first.
    private var socket: Int32
    /// The service connection started again for the new descriptor, kept open while this connection is.
    private var restarted: ServiceConnectionObject?
    private let callback: AFCCallback?
    private let lock = NSLock()
    private var valid = true
    private var source: RunLoopSource?
    private var completed: [AFCOperationObject] = []
    /// Operations go out one at a time, in the order they were submitted.
    private let ioLock = NSLock()
    private var packet: UInt64 = 0

    init(socket: Int32, callback: AFCCallback?) {
        (self.socket, self.callback) = (socket, callback)
        super.init()
        References.register(self)
    }

    deinit { References.unregister(self) }

    var isValid: Bool { lock.withLock { valid } }

    func invalidate() {
        lock.withLock { valid = false }
        unschedule()
    }

    /// Reports finished operations to the callback on a run loop.
    func schedule(loop: CFRunLoop, mode: CFString) {
        let made = RunLoopSource(loop: loop, modes: [mode]) { [unowned self] in self.reportCompleted() }
        let old = lock.withLock { () -> RunLoopSource? in
            defer { source = made }
            return source
        }
        old?.cancel()
    }

    func unschedule() {
        let old = lock.withLock { () -> RunLoopSource? in
            defer { source = nil }
            return source
        }
        old?.cancel()
    }

    private func reportCompleted() {
        let done = lock.withLock { () -> [AFCOperationObject] in
            defer { completed.removeAll() }
            return completed
        }
        guard let callback else { return }
        for operation in done { callback(References.address(self), 1, References.address(operation)) }
    }

    /// Carries the operation out on the calling thread and waits. If the
    /// device had closed the service (it does when a sync ends, while the
    /// program still holds the connection), the service is started again on
    /// a new descriptor and the operation tried once more.
    func performSynchronously(_ operation: AFCOperationObject) {
        ioLock.withLock {
            packet += 1
            operation.run(on: socket, packet: packet)
            guard operation.connectionFailed, let service = ServiceConnectionObject.find(socket: socket),
                  let fresh = service.restart() else { return }
            (socket, restarted) = (fresh.socket(), fresh)
            operation.resetForRetry()
            packet += 1
            operation.run(on: socket, packet: packet)
        }
    }

    /// Carries the operation out, then tells the program it is done.
    func perform(_ operation: AFCOperationObject) {
        performSynchronously(operation)
        let loop = lock.withLock { () -> RunLoopSource? in
            completed.append(operation)
            return source
        }
        if let loop { loop.signal() } else { reportCompleted() }
    }
}

/// A file open on the device, by the handle the device gave: the object behind an `AFCFileDescriptorRef`.
final class AFCFileObject: NSObject, @unchecked Sendable {
    let handle: UInt64

    init(handle: UInt64) {
        self.handle = handle
        super.init()
        References.register(self)
    }

    deinit { References.unregister(self) }
}

/// A request and, once carried out, its result: the object behind an `AFCOperationRef`.
final class AFCOperationObject: NSObject, @unchecked Sendable {
    enum Kind { case deviceInfo, fileInfo, readDirectory, openFile, readData, plain }

    let operation: UInt64
    let kind: Kind
    let payload: [UInt8]
    /// Bytes sent after the payload: what a write carries.
    var extra: [UInt8] = []
    /// Where a read's bytes are also copied, when the program gave a buffer.
    var buffer: UnsafeMutableRawPointer?
    var context: UnsafeMutableRawPointer?
    private let lock = NSLock()
    private var finished = false
    private var status: UInt32 = 0
    private var result: AnyObject?

    init(operation: UInt64, kind: Kind, payload: [UInt8], context: UnsafeMutableRawPointer?) {
        (self.operation, self.kind, self.payload, self.context) = (operation, kind, payload, context)
        super.init()
        References.register(self)
    }

    deinit { References.unregister(self) }

    var resultStatus: UInt32 { lock.withLock { finished ? status : AMDError.afcPending } }
    var resultObject: AnyObject? { lock.withLock { result } }

    /// Whether the operation failed because the request could not be sent or its reply read.
    var connectionFailed: Bool { lock.withLock { finished && status == AMDError.afcTransport } }

    /// Makes the operation pending again, to be run once more.
    func resetForRetry() { lock.withLock { (finished, status, result) = (false, 0, nil) } }

    private func finish(status: UInt32, result: AnyObject?) {
        lock.withLock { (finished, self.status, self.result) = (true, status, result) }
    }

    /// Sends the request and reads its reply.
    func run(on socket: Int32, packet: UInt64) {
        let request = AFCWire.request(operation: operation, packet: packet, payload: payload, data: extra)
        guard AFCSocket.writeAll(socket, request),
              let headerBytes = AFCSocket.readAll(socket, count: AFCWire.headerSize),
              let header = AFCWire.replyHeader(headerBytes) else { return finish(status: AMDError.afcTransport, result: nil) }
        let body = header.bodyLength > 0 ? AFCSocket.readAll(socket, count: header.bodyLength) : []
        guard let body else { return finish(status: AMDError.afcTransport, result: nil) }
        switch header.code {
        case AFCWire.Reply.status:
            let device = AFCWire.word(in: body, at: 0) ?? 0
            // A status reply that succeeded has the null object as its result.
            finish(status: AMDError.error(forAFCStatus: device), result: device == 0 ? NSNull() : nil)
        case AFCWire.Reply.fileHandle where kind == .openFile:
            guard let handle = AFCWire.word(in: body, at: 0) else { return finish(status: AMDError.afcTransport, result: nil) }
            finish(status: 0, result: AFCFileObject(handle: handle))
        case AFCWire.Reply.data:
            let strings = AFCWire.strings(in: body)
            switch kind {
            case .readData:
                if let buffer, !body.isEmpty { body.withUnsafeBytes { buffer.copyMemory(from: $0.baseAddress!, byteCount: body.count) } }
                finish(status: 0, result: Data(body) as NSData)
            case .readDirectory:
                finish(status: 0, result: strings as NSArray)
            case .deviceInfo, .fileInfo:
                finish(status: 0, result: Dictionary(AFCWire.pairs(strings), uniquingKeysWith: { _, last in last }) as NSDictionary)
            case .plain, .openFile:
                finish(status: 0, result: nil)
            }
        default:
            finish(status: AMDError.afcTransport, result: nil)
        }
    }
}

enum AFCSocket {
    static func writeAll(_ descriptor: Int32, _ bytes: [UInt8]) -> Bool {
        var done = 0
        while done < bytes.count {
            let written = bytes.withUnsafeBytes { write(descriptor, $0.baseAddress! + done, bytes.count - done) }
            if written <= 0 { return false }
            done += written
        }
        return true
    }

    /// Reads exactly `count` bytes, giving up after 30 seconds of silence.
    static func readAll(_ descriptor: Int32, count: Int) -> [UInt8]? {
        var bytes = [UInt8](repeating: 0, count: count)
        var done = 0
        while done < count {
            var poller = pollfd(fd: descriptor, events: Int16(POLLIN), revents: 0)
            guard poll(&poller, 1, 30_000) > 0 else { return nil }
            let got = bytes.withUnsafeMutableBytes { read(descriptor, $0.baseAddress! + done, count - done) }
            if got <= 0 { return nil }
            done += got
        }
        return bytes
    }
}

// MARK: - Calls

private func connection(_ reference: UnsafeRawPointer?) -> AFCConnectionObject? { References.resolve(reference, as: AFCConnectionObject.self) }
private func operation(_ reference: UnsafeRawPointer?) -> AFCOperationObject? { References.resolve(reference, as: AFCOperationObject.self) }
private func file(_ reference: UnsafeRawPointer?) -> AFCFileObject? { References.resolve(reference, as: AFCFileObject.self) }

@c(AFCConnectionCreate)
public func createAFCConnection(_ allocator: UnsafeRawPointer?, _ socket: Int32, _ flags: Int32, _ callback: AFCCallback?, _ context: UnsafeMutableRawPointer?) -> UnsafeRawPointer? {
    References.retained(AFCConnectionObject(socket: socket, callback: callback))
}

@c(AFCConnectionIsValid)
public func afcConnectionIsValid(_ reference: UnsafeRawPointer?) -> Int32 { connection(reference)?.isValid == true ? 1 : 0 }

@c(AFCConnectionInvalidate)
public func invalidateAFCConnection(_ reference: UnsafeRawPointer?) { connection(reference)?.invalidate() }

@c(AFCConnectionGetIOTimeout)
public func afcIOTimeout(_ reference: UnsafeRawPointer?) -> Int { 0 }

@c(AFCConnectionGetFSBlockSize)
public func afcBlockSize(_ reference: UnsafeRawPointer?) -> Int { 4096 }

@c(AFCConnectionSetCallBack)
public func setAFCCallback(_ reference: UnsafeRawPointer?, _ callback: AFCCallback?, _ context: UnsafeMutableRawPointer?) {}

@c(AFCConnectionSetSecureContext)
public func setAFCSecureContext(_ reference: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?) {}

@c(AFCConnectionSetDisposeSecureContextOnInvalidate)
public func setAFCDisposeSecureContext(_ reference: UnsafeRawPointer?, _ dispose: Int32) {}

@c(AFCConnectionScheduleWithRunLoop)
public func scheduleAFCConnection(_ reference: UnsafeRawPointer?, _ runLoop: UnsafeRawPointer?, _ mode: UnsafeRawPointer?) {
    guard let connection = connection(reference), let runLoop, let mode = foundationObject(mode) as? String else { return }
    connection.schedule(loop: Unmanaged<CFRunLoop>.fromOpaque(runLoop).takeUnretainedValue(), mode: mode as CFString)
}

@c(AFCConnectionUnscheduleFromRunLoop)
public func unscheduleAFCConnection(_ reference: UnsafeRawPointer?, _ runLoop: UnsafeRawPointer?, _ mode: UnsafeRawPointer?) {
    connection(reference)?.unschedule()
}

@c(AFCConnectionSubmitOperation)
public func submitAFCOperation(_ reference: UnsafeRawPointer?, _ operationReference: UnsafeRawPointer?) -> Int32 {
    guard let connection = connection(reference), connection.isValid, let operation = operation(operationReference) else {
        return Int32(bitPattern: AMDError.afcTransport)
    }
    Thread.detachNewThread { connection.perform(operation) }
    return 0
}

@c(AFCConnectionProcessOperation)
public func processAFCOperation(_ reference: UnsafeRawPointer?, _ operationReference: UnsafeRawPointer?, _ timeout: Double) -> Int32 {
    guard let connection = connection(reference), connection.isValid, let operation = operation(operationReference) else {
        return Int32(bitPattern: AMDError.afcTransport)
    }
    connection.performSynchronously(operation)
    return 0
}

@c(AFCOperationGetContext)
public func afcOperationContext(_ reference: UnsafeRawPointer?) -> UnsafeMutableRawPointer? { operation(reference)?.context }

@c(AFCOperationSetContext)
public func setAFCOperationContext(_ reference: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?) { operation(reference)?.context = context }

@c(AFCOperationGetResultStatus)
public func afcOperationStatus(_ reference: UnsafeRawPointer?) -> UInt32 { operation(reference)?.resultStatus ?? AMDError.afcPending }

@c(AFCOperationGetResultObject)
public func afcOperationResult(_ reference: UnsafeRawPointer?) -> UnsafeRawPointer? {
    operation(reference)?.resultObject.map { References.address($0) }
}

@c(AFCFileDescriptorGetTypeID)
public func afcFileDescriptorTypeID() -> Int { Int(CFGetTypeID(AFCFileObject(handle: 0))) }

private func make(_ code: UInt64, _ kind: AFCOperationObject.Kind, path: UnsafeRawPointer?, context: UnsafeMutableRawPointer?) -> UnsafeRawPointer? {
    guard let path = text(path) else { return nil }
    return References.retained(AFCOperationObject(operation: code, kind: kind, payload: AFCWire.path(path), context: context))
}

private func make(_ code: UInt64, file: AFCFileObject, payload: [UInt8] = [], context: UnsafeMutableRawPointer?, configure: (AFCOperationObject) -> Void = { _ in }) -> UnsafeRawPointer {
    let made = AFCOperationObject(operation: code, kind: code == AFCWire.Operation.read ? .readData : .plain, payload: AFCWire.word(file.handle) + payload, context: context)
    configure(made)
    return References.retained(made)
}

@c(AFCOperationCreateGetDeviceInfo)
public func createAFCDeviceInfo(_ allocator: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?) -> UnsafeRawPointer? {
    References.retained(AFCOperationObject(operation: AFCWire.Operation.getDeviceInfo, kind: .deviceInfo, payload: [], context: context))
}

@c(AFCOperationCreateGetFileInfo)
public func createAFCFileInfo(_ allocator: UnsafeRawPointer?, _ path: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?) -> UnsafeRawPointer? {
    make(AFCWire.Operation.getFileInfo, .fileInfo, path: path, context: context)
}

@c(AFCOperationCreateReadDirectory)
public func createAFCReadDirectory(_ allocator: UnsafeRawPointer?, _ path: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?) -> UnsafeRawPointer? {
    make(AFCWire.Operation.readDirectory, .readDirectory, path: path, context: context)
}

@c(AFCOperationCreateMakeDirectory)
public func createAFCMakeDirectory(_ allocator: UnsafeRawPointer?, _ path: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?) -> UnsafeRawPointer? {
    make(AFCWire.Operation.makeDirectory, .plain, path: path, context: context)
}

@c(AFCOperationCreateRemovePath)
public func createAFCRemovePath(_ allocator: UnsafeRawPointer?, _ path: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?) -> UnsafeRawPointer? {
    make(AFCWire.Operation.removePath, .plain, path: path, context: context)
}

@c(AFCOperationCreateRemovePathAndContents)
public func createAFCRemoveTree(_ allocator: UnsafeRawPointer?, _ path: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?) -> UnsafeRawPointer? {
    make(AFCWire.Operation.removePathAndContents, .plain, path: path, context: context)
}

@c(AFCOperationCreateRenamePath)
public func createAFCRename(_ allocator: UnsafeRawPointer?, _ from: UnsafeRawPointer?, _ to: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?) -> UnsafeRawPointer? {
    guard let from = text(from), let to = text(to) else { return nil }
    return References.retained(AFCOperationObject(operation: AFCWire.Operation.rename, kind: .plain, payload: AFCWire.path(from) + AFCWire.path(to), context: context))
}

@c(AFCOperationCreateOpenFile)
public func createAFCOpenFile(_ allocator: UnsafeRawPointer?, _ path: UnsafeRawPointer?, _ mode: Int, _ context: UnsafeMutableRawPointer?) -> UnsafeRawPointer? {
    guard let path = text(path) else { return nil }
    return References.retained(AFCOperationObject(operation: AFCWire.Operation.openFile, kind: .openFile, payload: AFCWire.word(UInt64(bitPattern: Int64(mode))) + AFCWire.path(path), context: context))
}

@c(AFCFileDescriptorCreateLockOperation)
public func createAFCLock(_ reference: UnsafeRawPointer?, _ lock: Int, _ context: UnsafeMutableRawPointer?) -> UnsafeRawPointer? {
    // The request's lock kind (6 to lock, 5 to unlock) is not documented anywhere; see the README.
    file(reference).map { make(AFCWire.Operation.lock, file: $0, payload: AFCWire.word((lock & 0xFF) != 0 ? 6 : 5), context: context) }
}

@c(AFCFileDescriptorCreateCloseOperation)
public func createAFCClose(_ reference: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?) -> UnsafeRawPointer? {
    file(reference).map { make(AFCWire.Operation.close, file: $0, context: context) }
}

@c(AFCFileDescriptorCreateReadOperation)
public func createAFCRead(_ reference: UnsafeRawPointer?, _ buffer: UnsafeMutableRawPointer?, _ deallocator: UnsafeRawPointer?, _ length: Int, _ context: UnsafeMutableRawPointer?) -> UnsafeRawPointer? {
    file(reference).map { make(AFCWire.Operation.read, file: $0, payload: AFCWire.word(UInt64(bitPattern: Int64(length))), context: context) { $0.buffer = buffer } }
}

@c(AFCFileDescriptorCreateWriteOperation)
public func createAFCWrite(_ reference: UnsafeRawPointer?, _ data: UnsafeRawPointer?, _ context: UnsafeMutableRawPointer?) -> UnsafeRawPointer? {
    let bytes = (foundationObject(data) as? Data).map { Array($0) } ?? []
    return file(reference).map { make(AFCWire.Operation.write, file: $0, context: context) { $0.extra = bytes } }
}

@c(AFCFileDescriptorCreateSetPositionOperation)
public func createAFCSeek(_ reference: UnsafeRawPointer?, _ whence: Int, _ offset: Int, _ context: UnsafeMutableRawPointer?) -> UnsafeRawPointer? {
    file(reference).map {
        make(AFCWire.Operation.seek, file: $0, payload: AFCWire.word(UInt64(bitPattern: Int64(whence))) + AFCWire.word(UInt64(bitPattern: Int64(offset))), context: context)
    }
}

@c(AFCFileDescriptorCreateSetSizeOperation)
public func createAFCTruncate(_ reference: UnsafeRawPointer?, _ size: Int, _ context: UnsafeMutableRawPointer?) -> UnsafeRawPointer? {
    file(reference).map { make(AFCWire.Operation.truncate, file: $0, payload: AFCWire.word(UInt64(bitPattern: Int64(size))), context: context) }
}
