import Foundation

/// Why a search has no places.
public enum SearchFailure: Equatable, Sendable { case nothingFound, cancelled }

/// The state of a request: each submission is answered once, and a request that was given up stays so.
public final class TicketState: @unchecked Sendable {
    private let lock = NSLock()
    private var isCancelled = false

    public init() {}
    public func cancel() { lock.withLock { isCancelled = true } }
    /// What to answer now. There is no map service here, so nothing is ever found.
    public var answer: SearchFailure { lock.withLock { isCancelled ? .cancelled : .nothingFound } }
}
