//
//  FeatureFlagsShims.swift
//  SwiftUICore
//
//  Status: Complete


/// Identifies a feature flag by its domain and feature name.
package protocol FeatureFlagsKey {
    /// The domain that owns the feature, such as `"SwiftUI"`.
    var domain: StaticString { get }

    /// The feature name within the domain.
    var feature: StaticString { get }
}

/// Returns whether the feature identified by a key is enabled.
///
/// When `SWIFTUI_LINK_FEATUREFLAGS` is enabled, queries the key's domain
/// in the system FeatureFlags framework. If an `"SwiftUI"` lookup returns
/// `false`, also checks the same feature in `"SwiftUI"`. A `true` result in
/// either domain enables the feature. An SwiftUI flag cannot disable a
/// feature enabled by SwiftUI.
///
/// The SwiftUI feature flag configuration is stored at
/// `/System/Library/FeatureFlags/Domain/SwiftUI.plist`.
///
/// Returns `false` when `SWIFTUI_LINK_FEATUREFLAGS` is disabled.
package func isFeatureEnabled(_ key: any FeatureFlagsKey) -> Bool {
    // TODO: Provide a platform implementation when FeatureFlags framework is not avaiable
    _swiftUIPlatformUnimplementedWarning()
    return false
}
