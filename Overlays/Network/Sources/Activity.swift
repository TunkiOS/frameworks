import Foundation

/// Local lifecycle state for the Network activity associated with a request.
/// The activity is independent of the connection and its transport.
public final class NWActivity: CustomStringConvertible, @unchecked Sendable {
    /// The `CompletionReason` enumeration.
    public enum CompletionReason: Sendable {
        /// The none case.
        case none
        /// The success case.
        case success
        /// The failure case.
        case failure
        /// The cancelled case.
        case cancelled
        /// The failure with underlying error case, with an associated value.
        case failureWithUnderlyingError(Int, Int)
        /// The failure with underlying error string case, with an associated value.
        case failureWithUnderlyingErrorString(String, Int)

        /// The `failure` operation, returning `Self`.
        public static func failure(withUnderlyingError error: NSError) -> Self {
            .failureWithUnderlyingErrorString(error.domain, error.code)
        }
    }

    /// The token (`UUID`).
    public let token: UUID
    /// The domain (`Int`).
    public let domain: Int
    /// The label (`Int`).
    public let label: Int
    private let lock = NSLock()
    private var parent: NWActivity?
    private var activated = false
    private var result: CompletionReason?

    /// Creates an instance from the given `domain`, `label`.
    public init(domain: Int, label: Int) {
        self.domain = domain
        self.label = label
        token = UUID()
    }

    /// Creates an instance from the given `token`.
    public init(token: UUID) {
        self.token = token
        domain = 0
        label = 0
    }

    /// Creates an instance from the given `retryOf`.
    public init(retryOf activity: NWActivity) {
        token = UUID()
        domain = activity.domain
        label = activity.label
        parent = activity.parentActivity
    }

    /// The parent activity (`NWActivity?`).
    public var parentActivity: NWActivity? {
        get { lock.withLock { parent } }
        set { lock.withLock { parent = newValue } }
    }

    /// Whether the value is activated.
    public var isActivated: Bool { lock.withLock { activated } }
    /// Whether the value is complete.
    public var isComplete: Bool { lock.withLock { result != nil } }
    /// The completion reason (`CompletionReason`).
    public var completionReason: CompletionReason { lock.withLock { result ?? .none } }

    /// The `activate` operation.
    public func activate() {
        lock.withLock {
            if result == nil { activated = true }
        }
    }

    /// The `complete` operation.
    public func complete(reason: CompletionReason) {
        lock.withLock {
            if result == nil { result = reason }
        }
    }

    /// The description (`String`).
    public var description: String {
        "NWActivity(\(domain):\(label), \(token))"
    }
}
