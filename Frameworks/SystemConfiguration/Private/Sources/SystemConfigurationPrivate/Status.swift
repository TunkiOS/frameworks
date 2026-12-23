/// The codes that say how a function went.
public enum Status: Int32, CaseIterable, Sendable {
    case ok = 0, failed = 1001, invalidArgument, accessError, noKey, keyExists, locked, needsLock
    case noStoreSession = 2001, noStoreServer, notifierActive
    case noPreferencesSession = 3001, preferencesBusy, noConfigurationFile, noLink, stale, tooManyLinks
    case reachabilityUnknown = 4001
    case noConnectionService = 5001, ignoredConnection

    public var text: StaticString {
        switch self {
        case .ok: "Success!"
        case .failed: "Failed!"
        case .invalidArgument: "Invalid argument"
        case .accessError: "Permission denied"
        case .noKey: "No such key"
        case .keyExists: "Key already defined"
        case .locked: "Lock already held"
        case .needsLock: "Lock required for this operation"
        case .noStoreSession: "Configuration daemon session not active"
        case .noStoreServer: "Configuration daemon not (no longer) available"
        case .notifierActive: "Notifier is currently active"
        case .noPreferencesSession: "Preference session not active"
        case .preferencesBusy: "Preferences update currently in progress"
        case .noConfigurationFile: "Configuration file not found"
        case .noLink: "No such link"
        case .stale: "Write attempted on stale version of object"
        case .tooManyLinks: "Maximum link count exceeded"
        case .reachabilityUnknown: "Network reachability cannot be determined"
        case .noConnectionService: "Network service for connection not available"
        case .ignoredConnection: "Network connection information not available at this time"
        }
    }
}

/// Why something could not be done.
public struct Failure: Error, Equatable, Sendable {
    public let status: Status
    public init(_ status: Status) { self.status = status }
}
