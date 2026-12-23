import Foundation
import NetAppsUtilitiesPrivate

/// Runs blocks at a place.
private final class PlaceScheduler: NSObject, NASchedulerProtocol {
    static let global = PlaceScheduler(.queue(.global())), main = PlaceScheduler(.main), immediate = PlaceScheduler(.here)

    private let place: WorkPlace
    init(_ place: WorkPlace) { self.place = place }

    func perform(_ block: @escaping () -> Void) { place.run(block) }
    func performCancelableBlock(_ block: @escaping () -> Void) -> any NACancelable {
        let token = NACancelationToken()
        place.run { if !token.isCanceled { block() } }
        return token
    }
    func afterDelay(_ delay: TimeInterval, perform block: @escaping () -> Void) -> any NACancelable {
        let token = NACancelationToken()
        place.run(after: delay) { if !token.isCanceled { block() } }
        return token
    }
}

@objc @implementation
extension NAScheduler {
    @objc(globalAsyncScheduler) class var globalAsync: any NASchedulerProtocol { PlaceScheduler.global }
    @objc(mainThreadScheduler) class var mainThread: any NASchedulerProtocol { PlaceScheduler.main }
    @objc(immediateScheduler) class var immediate: any NASchedulerProtocol { PlaceScheduler.immediate }

    @objc(serialDispatchQueueSchedulerWithName:)
    class func serialDispatchQueue(withName name: String) -> any NASchedulerProtocol { PlaceScheduler(.queue(DispatchQueue(label: name))) }
    @objc(schedulerWithDispatchQueue:)
    class func scheduler(with queue: DispatchQueue) -> any NASchedulerProtocol { PlaceScheduler(.queue(queue)) }
    @objc(operationQueueSchedulerWithMaxConcurrentOperationCount:)
    class func operationQueue(withMaxConcurrentOperationCount count: UInt) -> any NASchedulerProtocol {
        let queue = OperationQueue()
        queue.maxConcurrentOperationCount = Int(clamping: count)
        return PlaceScheduler(.operations(queue))
    }
}
