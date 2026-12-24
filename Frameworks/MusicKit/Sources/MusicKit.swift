// MusicKit: the app's authorization to use Apple Music and the user's
// subscription. A provider library in the process (Provider.swift) answers
// for Apple Music where there is one; without it, access is denied and stays
// so. The declarations are the framework's own, which programs bind to by
// Swift symbol, so library evolution is on and the types are resilient.
import Foundation

/// Gates an app's access to the Apple Music catalog and the user's library.
@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
public struct MusicAuthorization {
    /// The current authorization state, as the provider reports it; `.denied`
    /// when there is no provider.
    public static var currentStatus: MusicAuthorization.Status {
        Status(providerValue: Provider.authorizationStatus)
    }

    /// Asks the user for access through the provider and returns the state it
    /// ends in; `.denied` at once when there is no provider.
    public static func request() async -> MusicAuthorization.Status {
        Status(providerValue: await Provider.requestAuthorization())
    }
}

@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
extension MusicAuthorization {
    /// The states an app's access to Apple Music can be in.
    public enum Status: String, Sendable {
        /// The user has not been asked yet.
        case notDetermined
        /// The user, or the system, refused access.
        case denied
        /// Access is blocked by restrictions the user cannot change.
        case restricted
        /// Access was granted.
        case authorized

        /// The state a provider's status number stands for: 0 not
        /// determined, 2 restricted, 3 authorized, anything else (and no
        /// provider) denied.
        init(providerValue: Int32?) {
            switch providerValue {
            case 0: self = .notDetermined
            case 2: self = .restricted
            case 3: self = .authorized
            default: self = .denied
            }
        }
    }
}

@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
extension MusicAuthorization.Status: CustomStringConvertible {
    /// The case name as text.
    public var description: String { rawValue }
}

/// What the user's Apple Music account can do.
@available(iOS 15.0, macOS 12.0, tvOS 15.0, watchOS 8.0, visionOS 1.0, *)
public struct MusicSubscription: Equatable, Hashable, Sendable, CustomStringConvertible {
    /// Whether the subscription plays the Apple Music catalog.
    public let canPlayCatalogContent: Bool
    /// Whether the user could be offered a subscription: access is granted
    /// but the catalog does not play.
    public let canBecomeSubscriber: Bool
    /// Whether the user's iCloud Music Library is on; never reported here,
    /// so always false.
    public let hasCloudLibraryEnabled: Bool

    init(canPlayCatalogContent: Bool, canBecomeSubscriber: Bool, hasCloudLibraryEnabled: Bool) {
        self.canPlayCatalogContent = canPlayCatalogContent
        self.canBecomeSubscriber = canBecomeSubscriber
        self.hasCloudLibraryEnabled = hasCloudLibraryEnabled
    }

    /// The subscription as the provider sees it now. Without authorized
    /// access (or without a provider) nothing is possible.
    public static var current: MusicSubscription {
        get async throws {
            let authorized = MusicAuthorization.currentStatus == .authorized
            let plays = authorized && Provider.canPlayCatalog
            return MusicSubscription(canPlayCatalogContent: plays,
                                     canBecomeSubscriber: authorized && !plays,
                                     hasCloudLibraryEnabled: false)
        }
    }

    /// The three capabilities, by name.
    public var description: String {
        "MusicSubscription(canPlayCatalogContent: \(canPlayCatalogContent), "
            + "canBecomeSubscriber: \(canBecomeSubscriber), "
            + "hasCloudLibraryEnabled: \(hasCloudLibraryEnabled))"
    }

    /// Whether two subscriptions allow the same things.
    public static func == (a: MusicSubscription, b: MusicSubscription) -> Bool {
        a.canPlayCatalogContent == b.canPlayCatalogContent
            && a.canBecomeSubscriber == b.canBecomeSubscriber
            && a.hasCloudLibraryEnabled == b.hasCloudLibraryEnabled
    }

    /// Hashes the three capabilities.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(canPlayCatalogContent)
        hasher.combine(canBecomeSubscriber)
        hasher.combine(hasCloudLibraryEnabled)
    }
}
