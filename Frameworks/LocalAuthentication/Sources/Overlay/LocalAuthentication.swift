// The Swift API of LocalAuthentication that has no Objective-C header: the declarations
// the SDK's module interface lists. The SDK builds them into the framework binary, so
// they are part of the framework here too. The package build leaves this folder out.
import Combine
import Foundation
import Observation

@available(macOS 15.0, iOS 18.0, *)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
extension LADomainStateCompanion {
    /// The companion kinds currently usable, as `LACompanionType` values.
    public var availableCompanionTypes: Set<LACompanionType> {
        Set(__availableCompanionTypes.compactMap { LACompanionType(rawValue: $0.intValue) })
    }
}

/// A context can be observed through Observation and Combine. This context has no
/// published properties, so its publisher fires only when a caller sends on it.
@available(macOS 13.0, iOS 18.0, visionOS 2.0, watchOS 11.0, *)
@available(tvOS, unavailable)
extension LAContext: Observable, ObservableObject {
    /// The publisher a context uses to announce changes.
    @available(macOS 13.0, iOS 18.0, watchOS 11.0, visionOS 2.0, *)
    @available(tvOS, unavailable)
    public typealias ObjectWillChangePublisher = ObservableObjectPublisher
}
