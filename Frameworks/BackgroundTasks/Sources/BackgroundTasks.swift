#if os(iOS)
import Foundation
import BackgroundTasksPrivate

@objc @implementation
extension BGTaskRequest {
    @nonobjc fileprivate var state = TaskRequestState()

    /// The request identifier.
    var identifier: String { state.identifier }

    /// The requested earliest start.
    var earliestBeginDate: Date? {
        get { state.earliestBeginDate }
        set { state.earliestBeginDate = newValue }
    }

    /// Returns an independent request with the same settings.
    @objc(copyWithZone:) public func copy(with zone: NSZone?) -> Any {
        let result: BGTaskRequest
        #if !targetEnvironment(macCatalyst)
        if #available(iOS 26.0, *), self is BGContinuedProcessingTaskRequest {
            let copy = BGContinuedProcessingTaskRequest(identifier: identifier, title: state.title, subtitle: state.subtitle)
            copy.state = state.copied()
            return copy
        }
        #endif
        if #available(iOS 17.0, *), self is BGHealthResearchTaskRequest {
            result = BGHealthResearchTaskRequest(identifier: identifier)
        } else if self is BGProcessingTaskRequest {
            result = BGProcessingTaskRequest(identifier: identifier)
        } else if self is BGAppRefreshTaskRequest {
            result = BGAppRefreshTaskRequest(identifier: identifier)
        } else {
            result = BGTaskRequest()
        }
        result.state = state.copied()
        return result
    }
}

@objc @implementation
extension BGAppRefreshTaskRequest {
    /// Creates a request for a refresh task.
    public init(identifier: String) {
        super.init()
        state.identifier = identifier
    }
}

@objc @implementation
extension BGProcessingTaskRequest {
    /// Creates a request for a processing task.
    public init(identifier: String) {
        super.init()
        state.identifier = identifier
    }

    /// Whether network connectivity is required.
    var requiresNetworkConnectivity: Bool {
        get { state.requiresNetworkConnectivity }
        set { state.requiresNetworkConnectivity = newValue }
    }

    /// Whether external power is required.
    var requiresExternalPower: Bool {
        get { state.requiresExternalPower }
        set { state.requiresExternalPower = newValue }
    }
}

// The assign-qualified NSString typedef is imported as an unbridged property.
// These adapters expose its value-backed storage to the small Objective-C
// accessor implementation, preserving the header's property ABI.
extension BGTaskRequest {
    @objc(_bgFileProtectionValue) func fileProtectionValue() -> NSString? { state.protectionType as NSString? }
    @objc(_bgSetFileProtectionValue:) func setFileProtectionValue(_ value: NSString?) { state.protectionType = value as String? }
}

#if !targetEnvironment(macCatalyst)
@available(iOS 26.0, *)
@objc @implementation
extension BGContinuedProcessingTaskRequest {
    /// Creates continued work with a title and subtitle.
    public init(identifier: String, title: String, subtitle: String) {
        super.init()
        state.identifier = identifier
        state.title = title
        state.subtitle = subtitle
    }

    /// The title shown to the user.
    var title: String {
        get { state.title }
        set { state.title = newValue }
    }

    /// The subtitle shown to the user.
    var subtitle: String {
        get { state.subtitle }
        set { state.subtitle = newValue }
    }

    /// The strategy when work cannot begin immediately.
    var strategy: BGContinuedProcessingTaskRequest.SubmissionStrategy {
        get { BGContinuedProcessingTaskRequest.SubmissionStrategy(rawValue: state.strategy) ?? .queue }
        set { state.strategy = newValue.rawValue }
    }

    /// The additional resources requested.
    var requiredResources: BGContinuedProcessingTaskRequest.Resources {
        get { BGContinuedProcessingTaskRequest.Resources(rawValue: state.requiredResources) }
        set { state.requiredResources = newValue.rawValue }
    }
}
#endif

@objc @implementation
extension BGTask {
    @nonobjc fileprivate let execution = TaskExecutionState()

    /// The execution's identifier.
    var identifier: String { execution.identifier }

    /// Optional expiration callback.
    var expirationHandler: (() -> Void)?

    /// Records the outcome and releases the expiration callback.
    @objc(setTaskCompletedWithSuccess:) func setTaskCompletedWithSuccess(_ success: Bool) {
        execution.complete(success: success)
        expirationHandler = nil
    }
}

@objc @implementation
extension BGProcessingTask {}

@objc @implementation
extension BGAppRefreshTask {}

@available(iOS 17.0, *)
@objc @implementation
extension BGHealthResearchTask {}

#if !targetEnvironment(macCatalyst)
@available(iOS 26.0, *)
@objc @implementation
extension BGContinuedProcessingTask {
    @nonobjc private let progressValue = Progress(totalUnitCount: 0)

    /// User-visible title.
    var title: String { execution.title }
    /// User-visible subtitle.
    var subtitle: String { execution.subtitle }
    /// Progress recorded for this execution.
    public var progress: Progress { progressValue }

    /// Updates the title and subtitle.
    func updateTitle(_ title: String, subtitle: String) {
        execution.title = title
        execution.subtitle = subtitle
    }
}
#endif

@objc @implementation
extension BGTaskScheduler {
    @nonobjc private static let instance = BGTaskScheduler()
    @nonobjc private let scheduler = InactiveScheduler()

    /// The process-wide scheduler.
    @objc(sharedScheduler) class var shared: BGTaskScheduler { instance }

    #if !targetEnvironment(macCatalyst)
    /// Resources supported by this scheduler.
    @available(iOS 26.0, *)
    class var supportedResources: BGContinuedProcessingTaskRequest.Resources {
        BGContinuedProcessingTaskRequest.Resources(rawValue: instance.scheduler.supportedResources)
    }
    #endif

    /// Accepts registration without starting background execution.
    @objc(registerForTaskWithIdentifier:usingQueue:launchHandler:)
    func registerForTask(withIdentifier identifier: String, using queue: DispatchQueue?, launchHandler: @escaping (BGTask) -> Void) -> Bool {
        scheduler.register(identifier: identifier)
    }

    /// Accepts a request without scheduling execution.
    func submitTaskRequest(_ taskRequest: BGTaskRequest) throws { scheduler.submit(identifier: taskRequest.identifier) }

    /// Accepts a request and invokes its completion callback.
    @available(iOS 27.0, *)
    func submitTaskRequest(_ taskRequest: BGTaskRequest, completionHandler: @escaping ((any Error)?) -> Void) {
        scheduler.submit(identifier: taskRequest.identifier)
        completionHandler(nil)
    }

    /// Cancels pending work for an identifier.
    func cancelTaskRequest(withIdentifier identifier: String) { scheduler.cancel(identifier: identifier) }

    /// Cancels all pending work.
    func cancelAllTaskRequests() { scheduler.cancelAll() }

    /// Delivers the inactive scheduler's empty request list.
    func getPendingTaskRequests(completionHandler: @escaping ([BGTaskRequest]) -> Void) {
        completionHandler(scheduler.pendingIdentifiers.map { identifier in
            let request = BGTaskRequest()
            request.state.identifier = identifier
            return request
        })
    }
}
#endif
