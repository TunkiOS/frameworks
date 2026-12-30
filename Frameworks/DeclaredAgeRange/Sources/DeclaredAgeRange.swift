// DeclaredAgeRange: the age range a person's account shares with an app.
// No account is attached to this implementation, so no range is ever
// shared: a request fails as unavailable, the device is not eligible for
// age features, and no regulatory feature is required. The declarations
// match the framework's own, which apps bind to by Swift symbol, so
// library evolution is on and the types are resilient.
import Foundation
import SwiftUI
#if canImport(UIKit) && !os(macOS)
import UIKit
#endif
#if canImport(AppKit)
import AppKit
#endif

/// Entry point for asking which age range the person has chosen to share.
@available(iOS 26.0, macOS 26.0, *)
@available(visionOS, unavailable)
public struct AgeRangeService {
    /// The shared service instance.
    public static let shared = AgeRangeService()

    private init() {}

    /// Reasons an age-range request can fail.
    public enum Error: LocalizedError {
        /// Age ranges cannot be shared on this device.
        case notAvailable
        /// The arguments of the request were not acceptable.
        case invalidRequest
        /// The account cannot be used for the request.
        @available(iOS 27.0, macOS 27.0, *)
        case invalidAccount
        /// The person left the onboarding flow without finishing it.
        @available(iOS 27.0, macOS 27.0, *)
        case declinedOnboarding
        /// The request could not reach the network.
        @available(iOS 27.0, macOS 27.0, *)
        case network
    }

    /// How the shared age range was established.
    public enum AgeRangeDeclaration: Sendable {
        /// The person stated their own age range.
        case selfDeclared
        /// A parent or guardian stated the range.
        case guardianDeclared
        /// The person's range was verified by some other means.
        @available(iOS 26.2, macOS 26.2, *)
        @available(*, deprecated, renamed: "confirmed")
        case checkedByOtherMethod
        /// A guardian's declaration was verified by some other means.
        @available(iOS 26.2, macOS 26.2, *)
        @available(*, deprecated, renamed: "confirmed")
        case guardianCheckedByOtherMethod
        /// The range was verified against a government identity document.
        @available(iOS 26.2, macOS 26.2, *)
        @available(*, deprecated, renamed: "confirmed")
        case governmentIDChecked
        /// A guardian was verified against a government identity document.
        @available(iOS 26.2, macOS 26.2, *)
        @available(*, deprecated, renamed: "confirmed")
        case guardianGovernmentIDChecked
        /// The range was verified through a payment method.
        @available(iOS 26.2, macOS 26.2, *)
        @available(*, deprecated, renamed: "confirmed")
        case paymentChecked
        /// A guardian was verified through a payment method.
        @available(iOS 26.2, macOS 26.2, *)
        @available(*, deprecated, renamed: "confirmed")
        case guardianPaymentChecked
        /// The range was confirmed by a verification step.
        @available(iOS 26.5, macOS 26.5, *)
        case confirmed
    }

    /// Parental controls that are active for the account.
    public struct ParentalControls: OptionSet, Sendable {
        /// The bit mask of the controls in the set.
        public let rawValue: Int

        /// Communication with others is limited.
        public static let communicationLimits = ParentalControls(rawValue: 1 << 0)
        /// A guardian must approve significant changes to the app.
        @available(iOS 26.2, macOS 26.2, *)
        @available(visionOS, unavailable)
        @available(iOS, deprecated: 26.4, message: "Use requiredRegulatoryFeatures to check for significantAppChangeRequiresParentalConsent instead")
        @available(macOS, deprecated: 26.4, message: "Use requiredRegulatoryFeatures to check for significantAppChangeRequiresParentalConsent instead")
        public static let significantAppChangeApprovalRequired = ParentalControls(rawValue: 1 << 1)

        /// Creates a set from its bit mask.
        public init(rawValue: Int) { self.rawValue = rawValue }

        /// A textual form showing the bit mask.
        public var description: String { "ParentalControls(\(rawValue))" }
    }

    /// An age range the person has agreed to share.
    public struct AgeRange: Sendable {
        /// The youngest age in the range, if it has a lower limit.
        public var lowerBound: Int?
        /// The oldest age in the range, if it has an upper limit.
        public var upperBound: Int?
        /// How the range was established, if known.
        public var ageRangeDeclaration: AgeRangeDeclaration?
        /// The parental controls in force for the account.
        public var activeParentalControls: ParentalControls
    }

    /// The outcome of a request that was answered.
    public enum Response {
        /// The person chose not to share an age range.
        case declinedSharing
        /// The person shared the given range.
        case sharing(range: AgeRange)
    }

    /// A legal requirement an app must meet in the person's region.
    @available(iOS 26.4, macOS 26.4, *)
    public enum RegulatoryFeature: Hashable, Sendable {
        /// Adults must be told about significant app changes.
        case significantAppChangeRequiresAdultNotification
        /// A parent's consent is needed for significant app changes.
        case significantAppChangeRequiresParentalConsent
        /// The app must ask for the declared age range.
        case declaredAgeRangeRequired
    }

    #if os(macOS)
    /// Asks for the person's age range relative to up to three age
    /// thresholds, presenting over the given window. Always throws
    /// `Error.notAvailable` here.
    public func requestAgeRange(ageGates threshold1: Int, _ threshold2: Int? = nil, _ threshold3: Int? = nil,
                                in window: NSWindow) async throws -> Response {
        throw Error.notAvailable
    }
    #else
    /// Asks for the person's age range relative to up to three age
    /// thresholds, presenting from the given view controller. Always throws
    /// `Error.notAvailable` here.
    public func requestAgeRange(ageGates threshold1: Int, _ threshold2: Int? = nil, _ threshold3: Int? = nil,
                                in viewController: UIViewController) async throws -> Response {
        throw Error.notAvailable
    }
    #endif

    /// Whether the person is subject to age-based features; always false here.
    @available(iOS 26.2, macOS 26.2, *)
    public var isEligibleForAgeFeatures: Bool {
        get async throws { false }
    }

    /// The regulatory features the app must support; always empty here.
    @available(iOS 26.4, macOS 26.4, *)
    public var requiredRegulatoryFeatures: Set<RegulatoryFeature> {
        get async throws { [] }
    }

    #if !os(macOS)
    /// Asks the person to acknowledge a significant app update, presenting
    /// in the given scene. Always throws `Error.notAvailable` here.
    @available(iOS 26.4, *)
    @available(macOS, unavailable)
    @available(visionOS, unavailable)
    @MainActor public func showSignificantUpdateAcknowledgment(in windowScene: UIWindowScene,
                                                              updateDescription: String) async throws {
        throw Error.notAvailable
    }
    #endif
}

@available(iOS 26.0, macOS 26.0, *)
@available(visionOS, unavailable)
extension AgeRangeService.Error: Equatable {}
@available(iOS 26.0, macOS 26.0, *)
@available(visionOS, unavailable)
extension AgeRangeService.Error: Hashable {}
@available(iOS 26.0, macOS 26.0, *)
@available(visionOS, unavailable)
extension AgeRangeService.AgeRangeDeclaration: Equatable {}
@available(iOS 26.0, macOS 26.0, *)
@available(visionOS, unavailable)
extension AgeRangeService.AgeRangeDeclaration: Hashable {}

/// The callable value in the SwiftUI environment that requests an age range.
@available(iOS 26.0, macOS 26.0, *)
@available(visionOS, unavailable)
public struct DeclaredAgeRangeAction {
    /// Requests the age range relative to up to three thresholds. Always
    /// throws `AgeRangeService.Error.notAvailable` here.
    public func callAsFunction(ageGates threshold1: Int, _ threshold2: Int? = nil,
                               _ threshold3: Int? = nil) async throws -> AgeRangeService.Response {
        throw AgeRangeService.Error.notAvailable
    }
}

@available(iOS 26.0, macOS 26.0, *)
@available(visionOS, unavailable)
extension EnvironmentValues {
    /// The action that requests the person's declared age range.
    public var requestAgeRange: DeclaredAgeRangeAction { DeclaredAgeRangeAction() }
}

/// The callable value in the SwiftUI environment that asks the person to
/// acknowledge a significant app update.
@available(iOS 26.4, *)
@available(macOS, unavailable)
@available(visionOS, unavailable)
public struct SignificantUpdateAction {
    /// Shows the acknowledgment for the described update. Always throws
    /// `AgeRangeService.Error.notAvailable` here.
    public func callAsFunction(updateDescription: String) async throws {
        throw AgeRangeService.Error.notAvailable
    }
}

@available(iOS 26.4, *)
@available(macOS, unavailable)
@available(visionOS, unavailable)
extension EnvironmentValues {
    /// The action that asks for acknowledgment of a significant update.
    public var showSignificantUpdateAcknowledgment: SignificantUpdateAction { SignificantUpdateAction() }
}
