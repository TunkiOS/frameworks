/// Why there is no location, or none better, as a set of the reasons Core Location gives.
public struct Diagnostics: OptionSet, Equatable, Sendable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }

    public static let authorizationDenied = Diagnostics(rawValue: 1)
    /// Location is off for every program.
    public static let authorizationDeniedGlobally = Diagnostics(rawValue: 2)
    public static let authorizationRestricted = Diagnostics(rawValue: 4)
    public static let authorizationRequestInProgress = Diagnostics(rawValue: 8)
    public static let locationUnavailable = Diagnostics(rawValue: 16)
    public static let conditionUnsupported = Diagnostics(rawValue: 32)
    public static let conditionLimitExceeded = Diagnostics(rawValue: 64)
}

extension LocationService {
    /// Why a program that follows the location gets none now.
    public var diagnostics: Diagnostics {
        sync {
            switch authorization {
            case .always, .whenInUse: return []
            case .restricted: return .authorizationRestricted
            case .denied: return isEnabled ? .authorizationDenied : [.authorizationDenied, .authorizationDeniedGlobally]
            case .notDetermined: return isRequesting ? .authorizationRequestInProgress : []
            }
        }
    }
}
