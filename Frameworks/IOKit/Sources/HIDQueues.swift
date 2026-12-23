import Foundation
import IOKitPrivate

/// The values of some elements, in the order they came, until a program fetches them.
final class HIDQueue: HIDObject {
    override class var type: CFTypeID { HIDType.queue }
    let device: HIDDevice, delivery = Delivery()
    var values: HIDValueQueue<HIDValueObject>, elements: [HIDElementObject] = []
    var available: (() -> Void)?
    fileprivate let arrival = NSCondition()

    init(device: HIDDevice, depth: Int) {
        self.device = device
        values = HIDValueQueue(depth: depth)
        super.init()
        device.add(self)
    }

    func receive(_ value: HIDValueObject) {
        guard elements.contains(value.element), values.add(value) else { return }
        arrival.withLock { arrival.broadcast() }
        if let available { delivery.isReady ? delivery.perform(available) : device.perform(available) }
    }
}

private func withQueue<Result>(_ reference: IOHIDQueue, _ body: (HIDQueue) -> Result) -> Result { System.use { _ in body(object(reference)) } }

@_cdecl("IOHIDQueueGetTypeID") @implementation
public func IOHIDQueueGetTypeID() -> CFTypeID { HIDType.queue }

@_cdecl("IOHIDQueueCreate") @implementation
public func IOHIDQueueCreate(_ allocator: CFAllocator?, _ device: IOHIDDevice, _ depth: CFIndex, _ options: IOOptionBits) -> Unmanaged<IOHIDQueue>? {
    System.use { _ in owned(HIDQueue(device: object(device), depth: depth)) }
}

@_cdecl("IOHIDQueueGetDevice") @implementation
public func IOHIDQueueGetDevice(_ queue: IOHIDQueue) -> Unmanaged<IOHIDDevice> { borrowed(object(queue, as: HIDQueue.self).device) }
@_cdecl("IOHIDQueueGetDepth") @implementation
public func IOHIDQueueGetDepth(_ queue: IOHIDQueue) -> CFIndex { withQueue(queue) { $0.values.depth } }
@_cdecl("IOHIDQueueSetDepth") @implementation
public func IOHIDQueueSetDepth(_ queue: IOHIDQueue, _ depth: CFIndex) { withQueue(queue) { $0.values.depth = depth } }

@_cdecl("IOHIDQueueAddElement") @implementation
public func IOHIDQueueAddElement(_ queue: IOHIDQueue, _ element: IOHIDElement) {
    withQueue(queue) { queue in if !queue.elements.contains(object(element)) { queue.elements.append(object(element)) } }
}
@_cdecl("IOHIDQueueRemoveElement") @implementation
public func IOHIDQueueRemoveElement(_ queue: IOHIDQueue, _ element: IOHIDElement) { withQueue(queue) { $0.elements.removeAll { $0 === element } } }
@_cdecl("IOHIDQueueContainsElement") @implementation
public func IOHIDQueueContainsElement(_ queue: IOHIDQueue, _ element: IOHIDElement) -> Bool { withQueue(queue) { $0.elements.contains(object(element)) } }

@_cdecl("IOHIDQueueStart") @implementation
public func IOHIDQueueStart(_ queue: IOHIDQueue) { withQueue(queue) { $0.values.isStarted = true } }
@_cdecl("IOHIDQueueStop") @implementation
public func IOHIDQueueStop(_ queue: IOHIDQueue) { withQueue(queue) { $0.values.isStarted = false } }

@_cdecl("IOHIDQueueScheduleWithRunLoop") @implementation
public func IOHIDQueueScheduleWithRunLoop(_ queue: IOHIDQueue, _ runLoop: CFRunLoop, _ runLoopMode: CFString) { withQueue(queue) { $0.delivery.schedule(runLoop, runLoopMode) } }
@_cdecl("IOHIDQueueUnscheduleFromRunLoop") @implementation
public func IOHIDQueueUnscheduleFromRunLoop(_ queue: IOHIDQueue, _ runLoop: CFRunLoop, _ runLoopMode: CFString) { withQueue(queue) { $0.delivery.unschedule(runLoop, runLoopMode) } }
@_cdecl("IOHIDQueueSetDispatchQueue") @implementation
public func IOHIDQueueSetDispatchQueue(_ queue: IOHIDQueue, _ dispatchQueue: dispatch_queue_t) { withQueue(queue) { $0.delivery.use(dispatchQueue) } }
@_cdecl("IOHIDQueueSetCancelHandler") @implementation
public func IOHIDQueueSetCancelHandler(_ queue: IOHIDQueue, _ handler: @escaping () -> Void) { withQueue(queue) { $0.delivery.onCancel(handler) } }
@_cdecl("IOHIDQueueActivate") @implementation
public func IOHIDQueueActivate(_ queue: IOHIDQueue) { withQueue(queue) { $0.delivery.activate() } }
@_cdecl("IOHIDQueueCancel") @implementation
public func IOHIDQueueCancel(_ queue: IOHIDQueue) { withQueue(queue) { $0.delivery.cancel() } }

@_cdecl("IOHIDQueueRegisterValueAvailableCallback") @implementation
public func IOHIDQueueRegisterValueAvailableCallback(_ queue: IOHIDQueue, _ callback: IOHIDCallback, _ context: UnsafeMutableRawPointer?) {
    withQueue(queue) { queue in
        queue.available = { [unowned queue] in callback(context, kernSuccess, Unmanaged.passUnretained(queue).toOpaque()) }
    }
}

@_cdecl("IOHIDQueueCopyNextValue") @implementation
public func IOHIDQueueCopyNextValue(_ queue: IOHIDQueue) -> Unmanaged<IOHIDValue>? { withQueue(queue) { $0.values.next().map { owned($0) } } }

@_cdecl("IOHIDQueueCopyNextValueWithTimeout") @implementation
public func IOHIDQueueCopyNextValueWithTimeout(_ queue: IOHIDQueue, _ timeout: CFTimeInterval) -> Unmanaged<IOHIDValue>? {
    let deadline = Date(timeIntervalSinceNow: timeout), arrival = object(queue, as: HIDQueue.self).arrival
    while true {
        if let value = IOHIDQueueCopyNextValue(queue) { return value }
        // The platform's events come on the main thread, which has to go on for them.
        if Thread.isMainThread {
            guard deadline.timeIntervalSinceNow > 0 else { return nil }
            CFRunLoopRunInMode(.defaultMode, min(0.01, deadline.timeIntervalSinceNow), true)
        } else {
            arrival.lock()
            // It looks again soon, in case a value came just before the wait.
            arrival.wait(until: min(deadline, Date(timeIntervalSinceNow: 0.01)))
            arrival.unlock()
            if deadline.timeIntervalSinceNow <= 0 { return IOHIDQueueCopyNextValue(queue) }
        }
    }
}

// MARK: Transactions

/// Values that go to a device together, or come from it.
final class HIDTransaction: HIDObject {
    override class var type: CFTypeID { HIDType.transaction }
    let device: HIDDevice
    fileprivate var direction: IOHIDTransactionDirectionType, elements: [HIDElementObject] = []
    fileprivate var defaults: [ObjectIdentifier: HIDValueObject] = [:], results: [ObjectIdentifier: HIDValueObject] = [:]
    fileprivate var isOutput: Bool { direction.rawValue == 1 }
    init(device: HIDDevice, direction: IOHIDTransactionDirectionType) { (self.device, self.direction) = (device, direction) }
}

private func withTransaction<Result>(_ reference: IOHIDTransaction, _ body: (HIDTransaction) -> Result) -> Result { System.use { _ in body(object(reference)) } }

@_cdecl("IOHIDTransactionGetTypeID") @implementation
public func IOHIDTransactionGetTypeID() -> CFTypeID { HIDType.transaction }

@_cdecl("IOHIDTransactionCreate") @implementation
public func IOHIDTransactionCreate(_ allocator: CFAllocator?, _ device: IOHIDDevice, _ direction: IOHIDTransactionDirectionType, _ options: IOOptionBits) -> Unmanaged<IOHIDTransaction>? {
    owned(HIDTransaction(device: object(device), direction: direction))
}

@_cdecl("IOHIDTransactionGetDevice") @implementation
public func IOHIDTransactionGetDevice(_ transaction: IOHIDTransaction) -> Unmanaged<IOHIDDevice> { borrowed(object(transaction, as: HIDTransaction.self).device) }
@_cdecl("IOHIDTransactionGetDirection") @implementation
public func IOHIDTransactionGetDirection(_ transaction: IOHIDTransaction) -> IOHIDTransactionDirectionType { withTransaction(transaction) { $0.direction } }
@_cdecl("IOHIDTransactionSetDirection") @implementation
public func IOHIDTransactionSetDirection(_ transaction: IOHIDTransaction, _ direction: IOHIDTransactionDirectionType) { withTransaction(transaction) { $0.direction = direction } }

@_cdecl("IOHIDTransactionAddElement") @implementation
public func IOHIDTransactionAddElement(_ transaction: IOHIDTransaction, _ element: IOHIDElement) {
    withTransaction(transaction) { transaction in
        let element: HIDElementObject = object(element)
        // An element that only gives values can't be sent one.
        guard !transaction.isOutput || [.output, .feature].contains(element.model.kind), !transaction.elements.contains(element) else { return }
        transaction.elements.append(element)
    }
}

@_cdecl("IOHIDTransactionRemoveElement") @implementation
public func IOHIDTransactionRemoveElement(_ transaction: IOHIDTransaction, _ element: IOHIDElement) { withTransaction(transaction) { $0.elements.removeAll { $0 === element } } }
@_cdecl("IOHIDTransactionContainsElement") @implementation
public func IOHIDTransactionContainsElement(_ transaction: IOHIDTransaction, _ element: IOHIDElement) -> Bool { withTransaction(transaction) { $0.elements.contains(object(element)) } }

// The two for run loops change nothing, as a transaction calls the program where its device does.
@_cdecl("IOHIDTransactionScheduleWithRunLoop")
public func scheduleTransaction(_ transaction: IOHIDTransaction, _ runLoop: CFRunLoop, _ runLoopMode: CFString) {}
@_cdecl("IOHIDTransactionUnscheduleFromRunLoop")
public func unscheduleTransaction(_ transaction: IOHIDTransaction, _ runLoop: CFRunLoop, _ runLoopMode: CFString) {}

// QUIRK: a value that is set to be sent can't be read back, only one that is set as the default. Observed on macOS 27.0 with the
// elements of a keyboard; no device here has an element to pin it with.
@_cdecl("IOHIDTransactionSetValue") @implementation
public func IOHIDTransactionSetValue(_ transaction: IOHIDTransaction, _ element: IOHIDElement, _ value: IOHIDValue, _ options: IOOptionBits) {
    withTransaction(transaction) { transaction in
        guard transaction.isOutput, options & 1 != 0, transaction.elements.contains(object(element)) else { return }
        transaction.defaults[ObjectIdentifier(element)] = object(value)
    }
}

@_cdecl("IOHIDTransactionGetValue") @implementation
public func IOHIDTransactionGetValue(_ transaction: IOHIDTransaction, _ element: IOHIDElement, _ options: IOOptionBits) -> Unmanaged<IOHIDValue>? {
    withTransaction(transaction) { transaction in
        let values = transaction.isOutput ? transaction.defaults : transaction.results
        return values[ObjectIdentifier(element)].map { borrowed($0) }
    }
}

@_cdecl("IOHIDTransactionCommit") @implementation
public func IOHIDTransactionCommit(_ transaction: IOHIDTransaction) -> IOReturn {
    withTransaction(transaction) { transaction in
        guard !transaction.elements.isEmpty else { return generalError }
        guard transaction.device.openings > 0 else { return notOpen }
        guard !transaction.isOutput else { return unsupported }
        for element in transaction.elements { transaction.results[ObjectIdentifier(element)] = transaction.device.value(of: element) }
        return kernSuccess
    }
}

@_cdecl("IOHIDTransactionCommitWithCallback") @implementation
public func IOHIDTransactionCommitWithCallback(_ transaction: IOHIDTransaction, _ timeout: CFTimeInterval, _ callback: IOHIDCallback?, _ context: UnsafeMutableRawPointer?) -> IOReturn {
    let result = IOHIDTransactionCommit(transaction)
    guard result == kernSuccess, let callback else { return result }
    withTransaction(transaction) { transaction in transaction.device.perform { callback(context, kernSuccess, Unmanaged.passUnretained(transaction).toOpaque()) } }
    return result
}

@_cdecl("IOHIDTransactionClear") @implementation
public func IOHIDTransactionClear(_ transaction: IOHIDTransaction) {
    withTransaction(transaction) { transaction in (transaction.elements, transaction.defaults, transaction.results) = ([], [:], [:]) }
}
