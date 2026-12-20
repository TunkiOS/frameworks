#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif

/// State of a background task request.
public final class TaskRequestState {
    /// Creates a request for the given identifier.
    public init(identifier: String = "") { self.identifier = identifier }
    /// Application-provided task identifier.
    public var identifier: String
    /// Earliest requested execution time.
    public var earliestBeginDate: Date?
    /// Whether network connectivity is required.
    public var requiresNetworkConnectivity = false
    /// Whether external power is required.
    public var requiresExternalPower = false
    /// File protection needed for the request's data.
    public var protectionType: String?
    /// User-visible task title.
    public var title = ""
    /// User-visible task subtitle.
    public var subtitle = ""
    /// Whether the request may wait before beginning.
    public var strategy = 1
    /// The requested supplementary resources.
    public var requiredResources = 0

    /// Creates an independent copy of all request settings.
    public func copied() -> TaskRequestState {
        let result = TaskRequestState(identifier: identifier)
        result.earliestBeginDate = earliestBeginDate
        result.requiresNetworkConnectivity = requiresNetworkConnectivity
        result.requiresExternalPower = requiresExternalPower
        result.protectionType = protectionType
        result.title = title
        result.subtitle = subtitle
        result.strategy = strategy
        result.requiredResources = requiredResources
        return result
    }
}

/// State for background executions in the unavailable scheduler.
public final class TaskExecutionState {
    /// The task identifier.
    public var identifier = ""
    /// The presentation title.
    public var title = ""
    /// The presentation subtitle.
    public var subtitle = ""
    /// The outcome, if completion was reported.
    public private(set) var success: Bool?

    /// Creates an inactive execution.
    public init() {}

    /// Stores a completion outcome.
    public func complete(success: Bool) { self.success = success }
}

/// The scheduler for a host without a background execution service.
public final class InactiveScheduler {
    /// Creates a scheduler.
    public init() {}
    /// Accepts registration for the given identifier.
    public func register(identifier: String) -> Bool { true }
    /// Accepts a request.
    public func submit(identifier: String) {}
    /// The mask of supported supplemental resources.
    public var supportedResources: Int { 0 }
    /// Returns the identifiers pending execution.
    public var pendingIdentifiers: [String] { [] }
    /// Cancels any pending task for the identifier.
    public func cancel(identifier: String) {}
    /// Cancels all pending tasks.
    public func cancelAll() {}
}
