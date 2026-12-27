// The Notification Manager for 32-bit programs, off Apple platforms. There
// is nowhere to show a notification, so each ends at once: the program's
// response procedure is called from the main event loop.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int16 = 0
/// nmTypErr: a record whose queue type isn't nmType.
private let wrongType: Int16 = -299
/// qErr: a record that isn't in the queue.
private let notQueued: Int16 = -1
/// nmType.
private let notificationType: Int16 = 8

private typealias Response = @convention(c) (UnsafeMutableRawPointer?) -> Void

/// The requests installed and not yet removed.
nonisolated(unsafe) private var requests: [UnsafeMutablePointer<NMRec>] = []

/// NMInstall: a response of -1 stands for one that removes the request.
@c(NMInstall)
public func installNotification(_ request: UnsafeMutablePointer<NMRec>?) -> Int16 {
    guard let request, request.pointee.qType == notificationType else { return wrongType }
    guard !requests.contains(request) else { return noError }
    requests.append(request)
    let respond: @convention(c) (OpaquePointer?, UnsafeMutableRawPointer?) -> Void = { _, data in
        guard let request = data?.assumingMemoryBound(to: NMRec.self), requests.contains(request) else { return }
        let response = UInt(bitPattern: unsafeBitCast(request.pointee.nmResp, to: UnsafeRawPointer?.self))
        if response == UInt.max {
            requests.removeAll { $0 == request }
        } else if let procedure = UnsafeRawPointer(bitPattern: response) {
            unsafeBitCast(procedure, to: Response.self)(data)
        }
    }
    _ = installEventLoopTimer(mainEventLoop(), 0, 0, unsafeBitCast(respond, to: UnsafeRawPointer.self), request, nil)
    return noError
}

@c(NMRemove)
public func removeNotification(_ request: UnsafeMutablePointer<NMRec>?) -> Int16 {
    guard let request, request.pointee.qType == notificationType else { return wrongType }
    guard let index = requests.firstIndex(of: request) else { return notQueued }
    requests.remove(at: index)
    return noError
}
#endif
