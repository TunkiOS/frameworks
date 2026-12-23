import CoreMedia
import CoreMediaPrivate
import Foundation

/// The object behind CMBufferQueueRef.
final class BufferQueueObject: MediaObject, @unchecked Sendable {
    let model: MediaBufferQueue<AnyObject>
    private var observer: (any NSObjectProtocol)?

    init(capacity: Int, questions: MediaBufferQueue<AnyObject>.Questions, notification: CFString?) {
        model = MediaBufferQueue(capacity: capacity, questions: questions)
        super.init()
        guard let notification else { return }
        observer = NotificationCenter.default.addObserver(forName: Notification.Name(notification as String), object: nil, queue: nil) { [weak model] in
            let sender = $0.object as AnyObject?
            model?.dataBecameReady { $0 === sender }
        }
    }

    deinit { if let observer { NotificationCenter.default.removeObserver(observer) } }
    override class var type: CFTypeID { MediaType.bufferQueue }
}

private typealias Questions = MediaBufferQueue<AnyObject>.Questions
private let missing = MediaBufferQueue<AnyObject>.missing, badCallbacks = MediaError(kCMBufferQueueError_InvalidCMBufferCallbacksStruct)

private func model(_ queue: AnyObject?) -> MediaBufferQueue<AnyObject>? { object(queue, as: BufferQueueObject.self)?.model }

private func change(_ queue: AnyObject?, _ body: (MediaBufferQueue<AnyObject>) throws(MediaError) -> Void) -> OSStatus {
    guard let model = model(queue) else { return missing.code }
    return status { () throws(MediaError) in try body(model) }
}

private func time(_ queue: AnyObject?, _ path: KeyPath<MediaBufferQueue<AnyObject>, MediaTime>) -> CMTime {
    (model(queue)?[keyPath: path] ?? .invalid).native
}

// MARK: - What a queue asks

/// The callbacks for sample buffers, which stay where they are for good.
private struct SampleBufferCallbacks: @unchecked Sendable {
    let callbacks: UnsafePointer<CMBufferCallbacks>

    init(isSorted: Bool) {
        let callbacks = UnsafeMutablePointer<CMBufferCallbacks>.allocate(capacity: 1)
        callbacks.initialize(to: CMBufferCallbacks(
            version: 1, refcon: nil,
            getDecodeTimeStamp: { buffer, _ in CMSampleBufferGetOutputDecodeTimeStamp(unsafeBitCast(buffer, to: CMSampleBuffer.self)) },
            getPresentationTimeStamp: { buffer, _ in CMSampleBufferGetOutputPresentationTimeStamp(unsafeBitCast(buffer, to: CMSampleBuffer.self)) },
            getDuration: { buffer, _ in CMSampleBufferGetOutputDuration(unsafeBitCast(buffer, to: CMSampleBuffer.self)) },
            isDataReady: { buffer, _ in DarwinBoolean(CMSampleBufferDataIsReady(unsafeBitCast(buffer, to: CMSampleBuffer.self))) },
            compare: isSorted ? { one, other, _ in
                let order = CMTimeCompare(CMSampleBufferGetOutputPresentationTimeStamp(unsafeBitCast(one, to: CMSampleBuffer.self)),
                                          CMSampleBufferGetOutputPresentationTimeStamp(unsafeBitCast(other, to: CMSampleBuffer.self)))
                return order < 0 ? .compareLessThan : order > 0 ? .compareGreaterThan : .compareEqualTo
            } : nil,
            dataBecameReadyNotification: .passUnretained(kCMSampleBufferNotification_DataBecameReady),
            getSize: { buffer, _ in CMSampleBufferGetTotalSampleSize(unsafeBitCast(buffer, to: CMSampleBuffer.self)) }))
        self.callbacks = UnsafePointer(callbacks)
    }

    static let unsorted = SampleBufferCallbacks(isSorted: false), sorted = SampleBufferCallbacks(isSorted: true)
}

@_cdecl("CMBufferQueueGetCallbacksForUnsortedSampleBuffers") @implementation
public func CMBufferQueueGetCallbacksForUnsortedSampleBuffers() -> UnsafePointer<CMBufferCallbacks> { SampleBufferCallbacks.unsorted.callbacks }

@_cdecl("CMBufferQueueGetCallbacksForSampleBuffersSortedByOutputPTS") @implementation
public func CMBufferQueueGetCallbacksForSampleBuffersSortedByOutputPTS() -> UnsafePointer<CMBufferCallbacks> { SampleBufferCallbacks.sorted.callbacks }

// MARK: - Making queues

@c @implementation
public func CMBufferQueueGetTypeID() -> CFTypeID { MediaType.bufferQueue }

@_cdecl("CMBufferQueueCreate") @implementation
public func CMBufferQueueCreate(_ allocator: CFAllocator?, _ capacity: CMItemCount, _ callbacks: UnsafePointer<CMBufferCallbacks>,
                                _ queueOut: UnsafeMutablePointer<CMBufferQueue?>) -> OSStatus {
    create(queueOut, missing: missing) { () throws(MediaError) in
        if isMissing(callbacks) { throw missing }
        let own = callbacks.pointee, context = own.refcon
        guard own.version <= 1, !isMissing(own.getDuration) else { throw badCallbacks }
        var questions = Questions { MediaTime(own.getDuration($0, context)) }
        questions.decode = own.getDecodeTimeStamp.map { ask in { MediaTime(ask($0, context)) } }
        questions.presentation = own.getPresentationTimeStamp.map { ask in { MediaTime(ask($0, context)) } }
        questions.isReady = own.isDataReady.map { ask in { ask($0, context).boolValue } }
        questions.compare = own.compare.map { ask in { ask($0, $1, context).rawValue } }
        // Version 0 ends before this one.
        if own.version > 0 { questions.size = own.getSize.map { ask in { ask($0, context) } } }
        return BufferQueueObject(capacity: capacity, questions: questions, notification: own.dataBecameReadyNotification?.takeUnretainedValue())
    }
}

/// The blocks of CMBufferHandlers, a structure Swift isn't shown. Its members follow each other without gaps.
private struct Handlers {
    typealias AskTime = @convention(block) (AnyObject) -> CMTime
    let start: UnsafeRawPointer

    var version: UInt { start.loadUnaligned(as: UInt.self) }
    /// The block or string in a place, the first being the one after the version.
    func object(_ place: Int) -> AnyObject? {
        UnsafeRawPointer(bitPattern: start.loadUnaligned(fromByteOffset: place * 8, as: UInt.self))
            .map { Unmanaged<AnyObject>.fromOpaque($0).takeUnretainedValue() }
    }
    func block<Block>(_ place: Int, as _: Block.Type) -> Block? { object(place).map { unsafeBitCast($0.copy() as AnyObject, to: Block.self) } }
}

@_cdecl("CMBufferQueueCreateWithHandlers") @implementation
public func CMBufferQueueCreateWithHandlers(_ allocator: CFAllocator?, _ capacity: CMItemCount, _ handlers: OpaquePointer,
                                            _ queueOut: UnsafeMutablePointer<CMBufferQueue?>) -> OSStatus {
    create(queueOut, missing: missing) { () throws(MediaError) in
        if isMissing(handlers) { throw missing }
        let own = Handlers(start: UnsafeRawPointer(handlers))
        guard own.version == 1, let duration = own.block(3, as: Handlers.AskTime.self) else { throw badCallbacks }
        var questions = Questions { MediaTime(duration($0)) }
        questions.decode = own.block(1, as: Handlers.AskTime.self).map { ask in { MediaTime(ask($0)) } }
        questions.presentation = own.block(2, as: Handlers.AskTime.self).map { ask in { MediaTime(ask($0)) } }
        questions.isReady = own.block(4, as: (@convention(block) (AnyObject) -> DarwinBoolean).self).map { ask in { ask($0).boolValue } }
        questions.compare = own.block(5, as: (@convention(block) (AnyObject, AnyObject) -> CFComparisonResult).self)
            .map { ask in { ask($0, $1).rawValue } }
        questions.size = own.block(7, as: (@convention(block) (AnyObject) -> Int).self)
        return BufferQueueObject(capacity: capacity, questions: questions, notification: (own.object(6) as? NSString))
    }
}

// MARK: - Buffers

@_cdecl("CMBufferQueueEnqueue") @implementation
public func CMBufferQueueEnqueue(_ queue: CMBufferQueue, _ buf: CMBuffer) -> OSStatus {
    change(queue) { (queue) throws(MediaError) in
        if isMissing(buf) { throw missing }
        try queue.enqueue(buf)
    }
}

// Swift isn't shown the two functions that take a buffer out.

@_cdecl("CMBufferQueueDequeueAndRetain")
public func dequeue(_ queue: AnyObject?) -> Unmanaged<AnyObject>? { model(queue)?.dequeue().map { .passRetained($0) } }

@_cdecl("CMBufferQueueDequeueIfDataReadyAndRetain")
public func dequeueIfReady(_ queue: AnyObject?) -> Unmanaged<AnyObject>? { model(queue)?.dequeue(onlyIfReady: true).map { .passRetained($0) } }

@_cdecl("CMBufferQueueGetHead") @implementation
public func CMBufferQueueGetHead(_ queue: CMBufferQueue) -> Unmanaged<CMBuffer>? { model(queue)?.first.map { .passUnretained($0) } }

// An object that Swift returns as it is would be autoreleased, and the caller owns this one.
@_cdecl("CMBufferQueueCopyHead")
public func copyHead(_ queue: AnyObject?) -> Unmanaged<AnyObject>? { model(queue)?.first.map { .passRetained($0) } }

@_cdecl("CMBufferQueueIsEmpty") @implementation
public func CMBufferQueueIsEmpty(_ queue: CMBufferQueue) -> Bool { model(queue)?.count ?? 0 == 0 }

@_cdecl("CMBufferQueueMarkEndOfData") @implementation
public func CMBufferQueueMarkEndOfData(_ queue: CMBufferQueue) -> OSStatus { change(queue) { (queue) throws(MediaError) in try queue.markEnd() } }

@_cdecl("CMBufferQueueContainsEndOfData") @implementation
public func CMBufferQueueContainsEndOfData(_ queue: CMBufferQueue) -> Bool { model(queue)?.containsEnd ?? true }

@_cdecl("CMBufferQueueIsAtEndOfData") @implementation
public func CMBufferQueueIsAtEndOfData(_ queue: CMBufferQueue) -> Bool { model(queue)?.isAtEnd ?? true }

@_cdecl("CMBufferQueueReset") @implementation
public func CMBufferQueueReset(_ queue: CMBufferQueue) -> OSStatus { change(queue) { (queue) throws(MediaError) in try queue.reset() } }

@_cdecl("CMBufferQueueResetWithCallback") @implementation
public func CMBufferQueueResetWithCallback(_ queue: CMBufferQueue, _ callback: (@convention(c) (CMBuffer, UnsafeMutableRawPointer?) -> Void)?,
                                           _ refcon: UnsafeMutableRawPointer?) -> OSStatus {
    change(queue) { (queue) throws(MediaError) in for buffer in try queue.reset() { callback?(buffer, refcon) } }
}

@_cdecl("CMBufferQueueGetBufferCount") @implementation
public func CMBufferQueueGetBufferCount(_ queue: CMBufferQueue) -> CMItemCount { model(queue)?.count ?? 0 }

@_cdecl("CMBufferQueueGetDuration") @implementation
public func CMBufferQueueGetDuration(_ queue: CMBufferQueue) -> CMTime { time(queue, \.duration) }

@_cdecl("CMBufferQueueGetMinDecodeTimeStamp") @implementation
public func CMBufferQueueGetMinDecodeTimeStamp(_ queue: CMBufferQueue) -> CMTime { time(queue, \.leastDecode) }

@_cdecl("CMBufferQueueGetFirstDecodeTimeStamp") @implementation
public func CMBufferQueueGetFirstDecodeTimeStamp(_ queue: CMBufferQueue) -> CMTime { time(queue, \.firstDecode) }

@_cdecl("CMBufferQueueGetMinPresentationTimeStamp") @implementation
public func CMBufferQueueGetMinPresentationTimeStamp(_ queue: CMBufferQueue) -> CMTime { time(queue, \.leastPresentation) }

@_cdecl("CMBufferQueueGetFirstPresentationTimeStamp") @implementation
public func CMBufferQueueGetFirstPresentationTimeStamp(_ queue: CMBufferQueue) -> CMTime { time(queue, \.firstPresentation) }

@_cdecl("CMBufferQueueGetMaxPresentationTimeStamp") @implementation
public func CMBufferQueueGetMaxPresentationTimeStamp(_ queue: CMBufferQueue) -> CMTime { time(queue, \.greatestPresentation) }

@_cdecl("CMBufferQueueGetEndPresentationTimeStamp") @implementation
public func CMBufferQueueGetEndPresentationTimeStamp(_ queue: CMBufferQueue) -> CMTime { time(queue, \.end) }

@_cdecl("CMBufferQueueGetTotalSize") @implementation
public func CMBufferQueueGetTotalSize(_ queue: CMBufferQueue) -> Int { model(queue)?.size ?? 0 }

@_cdecl("CMBufferQueueCallForEachBuffer") @implementation
public func CMBufferQueueCallForEachBuffer(_ queue: CMBufferQueue, _ callback: (@convention(c) (CMBuffer, UnsafeMutableRawPointer?) -> OSStatus)?,
                                           _ refcon: UnsafeMutableRawPointer?) -> OSStatus {
    change(queue) { (queue) throws(MediaError) in
        guard let callback else { return }
        for buffer in queue.all {
            let code = callback(buffer, refcon)
            if code != 0 { throw MediaError(code) }
        }
    }
}

@_cdecl("CMBufferQueueSetValidationCallback") @implementation
public func CMBufferQueueSetValidationCallback(_ queue: CMBufferQueue, _ callback: CMBufferValidationCallback,
                                               _ refcon: UnsafeMutableRawPointer?) -> OSStatus {
    if isMissing(callback) { return missing.code }
    return CMBufferQueueSetValidationHandler(queue) { callback($0, $1, refcon) }
}

@_cdecl("CMBufferQueueSetValidationHandler") @implementation
public func CMBufferQueueSetValidationHandler(_ queue: CMBufferQueue, _ handler: @escaping CMBufferValidationHandler) -> OSStatus {
    change(queue) { model in model.setValidation { [unowned queue] in handler(queue, $0) } }
}

// MARK: - Triggers

private typealias Condition = MediaBufferQueue<AnyObject>.Condition

private func install(_ queue: AnyObject?, _ tokenOut: UnsafeMutablePointer<CMBufferQueueTriggerToken?>?, _ action: CMBufferQueueTriggerHandler?,
                     _ condition: () throws(MediaError) -> Condition) -> OSStatus {
    change(queue) { (queue) throws(MediaError) in
        // A program gets the token before the trigger can go off.
        queue.addTrigger(try condition(), tokenOut: { tokenOut?.pointee = OpaquePointer(bitPattern: $0) },
                         action: action.map { action in { action(OpaquePointer(bitPattern: $0)!) } })
    }
}

private func action(_ callback: CMBufferQueueTriggerCallback?, _ context: UnsafeMutableRawPointer?) -> CMBufferQueueTriggerHandler? {
    callback.map { callback in { callback(context, $0) } }
}

@_cdecl("CMBufferQueueInstallTrigger") @implementation
public func CMBufferQueueInstallTrigger(_ queue: CMBufferQueue, _ callback: CMBufferQueueTriggerCallback?, _ refcon: UnsafeMutableRawPointer?,
                                        _ condition: CMBufferQueueTriggerCondition, _ time: CMTime,
                                        _ triggerTokenOut: UnsafeMutablePointer<CMBufferQueueTriggerToken?>?) -> OSStatus {
    install(queue, triggerTokenOut, action(callback, refcon)) { () throws(MediaError) in try Condition(condition, time: MediaTime(time)) }
}

@_cdecl("CMBufferQueueInstallTriggerWithIntegerThreshold") @implementation
public func CMBufferQueueInstallTriggerWithIntegerThreshold(_ queue: CMBufferQueue, _ callback: CMBufferQueueTriggerCallback?,
                                                            _ refcon: UnsafeMutableRawPointer?, _ condition: CMBufferQueueTriggerCondition,
                                                            _ threshold: CMItemCount,
                                                            _ triggerTokenOut: UnsafeMutablePointer<CMBufferQueueTriggerToken?>?) -> OSStatus {
    install(queue, triggerTokenOut, action(callback, refcon)) { () throws(MediaError) in try Condition(condition, count: threshold) }
}

@_cdecl("CMBufferQueueInstallTriggerHandler") @implementation
public func CMBufferQueueInstallTriggerHandler(_ queue: CMBufferQueue, _ condition: CMBufferQueueTriggerCondition, _ time: CMTime,
                                               _ triggerTokenOut: UnsafeMutablePointer<CMBufferQueueTriggerToken?>?,
                                               _ handler: CMBufferQueueTriggerHandler?) -> OSStatus {
    install(queue, triggerTokenOut, handler) { () throws(MediaError) in try Condition(condition, time: MediaTime(time)) }
}

@_cdecl("CMBufferQueueInstallTriggerHandlerWithIntegerThreshold") @implementation
public func CMBufferQueueInstallTriggerHandlerWithIntegerThreshold(_ queue: CMBufferQueue, _ condition: CMBufferQueueTriggerCondition,
                                                                   _ threshold: CMItemCount,
                                                                   _ triggerTokenOut: UnsafeMutablePointer<CMBufferQueueTriggerToken?>?,
                                                                   _ handler: CMBufferQueueTriggerHandler?) -> OSStatus {
    install(queue, triggerTokenOut, handler) { () throws(MediaError) in try Condition(condition, count: threshold) }
}

@_cdecl("CMBufferQueueRemoveTrigger") @implementation
public func CMBufferQueueRemoveTrigger(_ queue: CMBufferQueue, _ triggerToken: CMBufferQueueTriggerToken) -> OSStatus {
    change(queue) { (queue) throws(MediaError) in try queue.removeTrigger(Int(bitPattern: triggerToken)) }
}

@_cdecl("CMBufferQueueTestTrigger") @implementation
public func CMBufferQueueTestTrigger(_ queue: CMBufferQueue, _ triggerToken: CMBufferQueueTriggerToken) -> Bool {
    model(queue)?.testTrigger(Int(bitPattern: triggerToken)) ?? false
}
