import class Foundation.NSLock

/// Subscribers and launch measurement state for a host without metrics collection.
public final class MetricService {
    private let lock = NSLock()
    private var subscribers: [AnyObject] = []

    /// Creates a metrics service.
    public init() {}
    /// Adds a subscriber.
    public func add(_ subscriber: AnyObject) {
        lock.lock()
        defer { lock.unlock() }
        subscribers.append(subscriber)
    }
    /// Removes each registration of the subscriber.
    public func remove(_ subscriber: AnyObject) {
        lock.lock()
        defer { lock.unlock() }
        subscribers.removeAll { $0 === subscriber }
    }
    /// Reports the number of active registrations.
    public var subscriberCount: Int {
        lock.lock()
        defer { lock.unlock() }
        return subscribers.count
    }
    /// Accepts the launch measurement extension.
    public func extendLaunchMeasurement(taskID: String) {}
    /// Accepts the end of a launch measurement.
    public func finishLaunchMeasurement(taskID: String) {}
}
