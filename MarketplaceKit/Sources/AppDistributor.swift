// The AppDistributor type of MarketplaceKit: the channel an app was
// installed through. This implementation always reports the App Store and
// no eligibility region.

/// The channel through which the running app was installed.
@available(iOS 17.4, *)
public enum AppDistributor {
    /// The distributor of the running app. This implementation always
    /// answers `.appStore`.
    public static var current: AppDistributor {
        get async throws { .appStore }
    }

    /// The region whose eligibility for alternative distribution applies to
    /// the device, if any. This implementation always answers `nil`.
    @available(iOS 26.4, *)
    public static var eligibilityRegion: String? {
        get async { nil }
    }

    /// Installed from the App Store.
    case appStore
    /// Installed through TestFlight.
    case testFlight
    /// Installed from the alternative marketplace with the given identifier.
    case marketplace(String)
    /// Installed from the developer's website.
    @available(iOS 17.5, *)
    case web
    /// Installed some other way.
    case other
}

/// The numeric identifier of an item in the App Store catalog.
public typealias AppleItemID = UInt64
