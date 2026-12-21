import Foundation
import MobileDevicePrivate

/// The layout of `struct am_device_notification_callback_info`.
struct NotificationInfo {
    var device: UnsafeRawPointer?
    var message: UInt32
    var subscription: UnsafeRawPointer?
}

public typealias NotificationCallback = @convention(c) (UnsafeRawPointer?, UnsafeMutableRawPointer?) -> Void

private struct QueuedEvent {
    var message: UInt32
    var udid: String
    var interface: Int32
}

/// One subscription: the object behind an `AMDeviceNotificationRef`. Events
/// arrive on libimobiledevice's thread, are queued, and are delivered by a
/// run loop source on the thread that subscribed.
final class SubscriptionObject: NSObject, @unchecked Sendable {
    fileprivate let callback: NotificationCallback
    fileprivate let context: UnsafeMutableRawPointer?
    private var source: RunLoopSource?
    private let lock = NSLock()
    private var queue: [QueuedEvent] = []

    fileprivate init(callback: @escaping NotificationCallback, context: UnsafeMutableRawPointer?) {
        (self.callback, self.context) = (callback, context)
        super.init()
        References.register(self)
        source = RunLoopSource { [unowned self] in self.deliver() }
    }

    deinit { References.unregister(self) }

    fileprivate func enqueue(_ event: QueuedEvent) {
        lock.withLock { queue.append(event) }
        source?.signal()
    }

    fileprivate func cancel() {
        source?.cancel()
        source = nil
    }

    /// Calls the program's callback for what is queued.
    private func deliver() {
        let events = lock.withLock { () -> [QueuedEvent] in
            defer { queue.removeAll() }
            return queue
        }
        for event in events {
            let device: DeviceObject?
            if event.message == DeviceEvents.Message.connected {
                device = Devices.attach(udid: event.udid, interface: event.interface)
            } else {
                device = Devices.find(udid: event.udid)
            }
            guard let device else { continue }
            var info = NotificationInfo(device: References.address(device), message: event.message, subscription: References.address(self))
            withUnsafeMutableBytes(of: &info) { _ = callback($0.baseAddress, context) }
            if event.message == DeviceEvents.Message.disconnected { Devices.detach(udid: event.udid) }
        }
    }
}

enum Notifications {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var subscriptions: [SubscriptionObject] = []
    nonisolated(unsafe) private static var listening = false

    /// Hears libimobiledevice's events, on its thread.
    private static func heard(_ event: BackendEvent) {
        guard let message = DeviceEvents.message(forEvent: event.event) else { return }
        let queued = QueuedEvent(message: message, udid: event.udid, interface: DeviceEvents.interfaceType(forConnection: event.connection))
        for subscription in lock.withLock({ subscriptions }) { subscription.enqueue(queued) }
    }

    /// Adds a subscription. Fails with an error number when no multiplexer can be reached.
    static func subscribe(callback: @escaping NotificationCallback, context: UnsafeMutableRawPointer?) -> (SubscriptionObject?, Int32) {
        guard let backend = Libraries.backend else { return (nil, AMDError.mux) }
        let made = SubscriptionObject(callback: callback, context: context)
        let first = lock.withLock { () -> Bool in
            subscriptions.append(made)
            defer { listening = true }
            return !listening
        }
        if first {
            let status = backend.subscribe { heard($0) }
            if status != 0 {
                _ = remove(made)
                return (nil, AMDError.mux)
            }
        } else {
            // The multiplexer told the first subscriber of the devices already there.
            for device in Devices.all() where device.isAttached {
                made.enqueue(QueuedEvent(message: DeviceEvents.Message.connected, udid: device.udid, interface: device.interface))
            }
        }
        return (made, AMDError.success)
    }

    /// Takes a subscription away; the last one stops the events.
    static func remove(_ subscription: SubscriptionObject) -> Bool {
        let outcome = lock.withLock { () -> Bool? in
            guard let index = subscriptions.firstIndex(where: { $0 === subscription }) else { return nil }
            subscriptions.remove(at: index)
            if subscriptions.isEmpty { listening = false }
            return subscriptions.isEmpty
        }
        guard let last = outcome else { return false }
        subscription.cancel()
        if last { _ = Libraries.backend?.unsubscribe() }
        return true
    }
}

/// Subscribes to device attach and detach events.
@c(AMDeviceNotificationSubscribe)
public func subscribeToDevices(_ callback: NotificationCallback?, _ unused0: UInt32, _ unused1: UInt32,
                               _ context: UnsafeMutableRawPointer?, _ notification: UnsafeMutablePointer<UnsafeRawPointer?>?) -> Int32 {
    guard let callback, let notification else { return AMDError.invalidArgument }
    let (made, error) = Notifications.subscribe(callback: callback, context: context)
    guard let made else { return error }
    notification.pointee = References.retained(made)
    return AMDError.success
}

/// Ends a subscription.
@c(AMDeviceNotificationUnsubscribe)
public func unsubscribeFromDevices(_ notification: UnsafeRawPointer?) -> Int32 {
    guard let subscription = References.resolve(notification, as: SubscriptionObject.self), Notifications.remove(subscription) else {
        return AMDError.invalidArgument
    }
    return AMDError.success
}
