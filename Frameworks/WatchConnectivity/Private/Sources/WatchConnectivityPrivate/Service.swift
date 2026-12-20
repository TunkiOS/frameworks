import class Foundation.NSError

/// A watch connection on a host without a paired watch.
public final class UnavailableSession {
    /// Creates an unavailable session.
    public init() {}
    /// Whether this host can connect to a watch.
    public var isSupported: Bool { false }
    /// The error returned when a caller attempts communication.
    public var failure: NSError { NSError(domain: "WCErrorDomain", code: 7002) }
    /// The application context sent through the session.
    public var applicationContext: [String: Any] { [:] }
    /// The application context received from the watch.
    public var receivedApplicationContext: [String: Any] { [:] }
}
