// StoreKit 2's Swift API, as far as apps check what has been bought and
// offer more: there is no App Store behind it, so nothing has been bought,
// no product is for sale, and a purchase ends as cancelled. The declarations
// follow the SDK's StoreKit interface (frozen types and their cases), so
// programs built against the SDK bind to them by the same symbols.

public import Foundation
#if canImport(UIKit)
import UIKit
#endif

// MARK: - Verification

/// The outcome of checking a signed value: either the value that passed,
/// or the value with the reason it failed.
@available(iOS 15.0, *)
@frozen public enum VerificationResult<SignedType> {
    /// The value arrived, but verification failed for the given reason.
    case unverified(SignedType, VerificationResult<SignedType>.VerificationError)
    /// The value arrived and passed verification.
    case verified(SignedType)

    /// The value if it was verified; otherwise the verification error is thrown.
    public var payloadValue: SignedType {
        get throws {
            switch self {
            case let .verified(value): return value
            case let .unverified(_, error): throw error
            }
        }
    }

    /// The value whether or not it was verified; do not trust it without checking.
    public var unsafePayloadValue: SignedType {
        switch self {
        case let .verified(value), let .unverified(value, _): return value
        }
    }
}

@available(iOS 15.0, *)
extension VerificationResult {
    /// Why a signed value failed verification.
    public enum VerificationError: Error {
        /// A certificate in the signing chain has been revoked.
        case revokedCertificate
        /// The signing certificate chain is not valid.
        case invalidCertificateChain
        /// The device verification data does not match this device.
        case invalidDeviceVerification
        /// The signed data is not encoded as expected.
        case invalidEncoding
        /// The signature does not match the content.
        case invalidSignature
        /// The signed content lacks properties it must have.
        case missingRequiredProperties
    }
}

@available(iOS 15.0, *)
extension VerificationResult: Sendable where SignedType: Sendable {}

// MARK: - Transaction

/// A purchase. None have been made here.
@available(iOS 15.0, *)
public struct Transaction: Identifiable, Sendable {
    /// The transaction's unique identifier.
    public let id: UInt64
    /// The identifier of the first transaction in this purchase's chain, such as the original purchase of a renewed subscription.
    public let originalID: UInt64
    /// The identifier of the product that was bought.
    public let productID: String
    /// When the purchase happened.
    public let purchaseDate: Date
    /// When the purchase was revoked, if it was.
    public let revocationDate: Date?
    /// When the purchase stops granting access, if it expires.
    public let expirationDate: Date?

    /// Marks the transaction's content as delivered; here it does nothing.
    public func finish() async {}
}

@available(iOS 15.0, *)
extension Transaction {
    /// Transactions as they come: none, here.
    public struct Transactions: AsyncSequence, Sendable {
        /// The type of element the sequence produces.
        public typealias Element = VerificationResult<Transaction>

        /// Walks the sequence; it ends at once, as there is nothing to deliver.
        public struct AsyncIterator: AsyncIteratorProtocol {
            /// Returns the next element; there is none.
            public mutating func next() async -> VerificationResult<Transaction>? { nil }
        }

        /// Makes an iterator over the sequence.
        public func makeAsyncIterator() -> AsyncIterator { AsyncIterator() }
    }

    /// Every transaction the user has: none.
    public static var all: Transactions { Transactions() }
    /// The transactions that currently grant access: none.
    public static var currentEntitlements: Transactions { Transactions() }
    /// Transactions whose content has not been marked delivered: none.
    public static var unfinished: Transactions { Transactions() }
    /// Transactions that arrive while the app runs: none.
    public static var updates: Transactions { Transactions() }

    /// The most recent transaction for a product: none, here.
    public static func latest(for productID: String) async -> VerificationResult<Transaction>? { nil }
    /// The transaction currently granting access to a product: none, here.
    public static func currentEntitlement(for productID: String) async -> VerificationResult<Transaction>? { nil }
}

// MARK: - Product

/// Something for sale on the App Store. None is offered here.
@available(iOS 15.0, *)
public struct Product: Identifiable, Sendable {
    /// The product's identifier.
    public let id: String
    /// The product's name for display.
    public let displayName: String
    /// The product's description for display.
    public let description: String
    /// The product's price formatted for display.
    public let displayPrice: String
    /// The product's price as a number.
    public let price: Decimal

    /// The products with these identifiers that are for sale: none.
    public static func products<Identifiers>(for identifiers: Identifiers) async throws -> [Product]
    where Identifiers: Swift.Collection, Identifiers.Element == String {
        []
    }

    /// Buys the product: with nothing to buy from, the user is taken to
    /// have cancelled.
    @MainActor
    public func purchase(options: Set<PurchaseOption> = []) async throws -> PurchaseResult {
        .userCancelled
    }
}

@available(iOS 15.0, *)
extension Product {
    /// An extra setting passed to a purchase.
    public struct PurchaseOption: Equatable, Hashable, Sendable {
        let key: String

        /// Ties the purchase to an account identifier chosen by the app.
        public static func appAccountToken(_ token: UUID) -> PurchaseOption { PurchaseOption(key: "appAccountToken") }
        /// Sets how many of the product to buy.
        public static func quantity(_ quantity: Int) -> PurchaseOption { PurchaseOption(key: "quantity") }
    }

    /// How a purchase attempt ended.
    public enum PurchaseResult: Sendable {
        /// The purchase went through, with its transaction.
        case success(VerificationResult<Transaction>)
        /// The user cancelled the purchase.
        case userCancelled
        /// The purchase awaits approval and has not completed.
        case pending
    }

    /// Reasons a purchase cannot be started.
    public enum PurchaseError: Error {
        /// The requested quantity is not allowed.
        case invalidQuantity
        /// The product is not available for sale.
        case productUnavailable
        /// This user or device may not make purchases.
        case purchaseNotAllowed
        /// The user does not qualify for the offer.
        case ineligibleForOffer
        /// The offer identifier is not recognized.
        case invalidOfferIdentifier
        /// The offer's price is not valid.
        case invalidOfferPrice
        /// The offer's signature is not valid.
        case invalidOfferSignature
        /// The offer lacks parameters it needs.
        case missingOfferParameters
    }
}

// MARK: - AppStore

/// Store-wide queries and actions.
@available(iOS 15.0, *)
public enum AppStore {
    /// Whether the user may pay: nothing here takes payment, so never.
    public static var canMakePayments: Bool { false }

    /// An identifier used when checking device verification data: none, here.
    public static var deviceVerificationID: UUID? { nil }

    /// Brings the transactions up to date with the App Store: there are none.
    public static func sync() async throws {}
}

// MARK: - Errors

/// An error for a request the store rejected as malformed.
public struct InvalidRequestError: Error {
    /// A numeric code for the failure.
    public let code: Int64
    /// A description of the failure.
    public let message: String
}

/// Errors the store framework reports.
public enum StoreKitError: Error {
    /// The cause is not known.
    case unknown
    /// The user cancelled the request.
    case userCancelled
    /// The request failed on the network.
    case networkError(URLError)
    /// The system reported a failure.
    case systemError(any Error)
    /// The item cannot be had in the user's storefront.
    case notAvailableInStorefront
    /// The user has no right to the item.
    case notEntitled
    /// The request is not supported.
    case unsupported
    /// The interface to present in cannot be used.
    case invalidPresentationContext
}

extension StoreKitError: Sendable {}

extension StoreKitError: LocalizedError {
    /// A short description of the error.
    public var errorDescription: String? {
        switch self {
        case .unknown: return "An unknown error occurred."
        case .userCancelled: return "The user cancelled the request."
        case .networkError: return "A network error occurred."
        case .systemError: return "A system error occurred."
        case .notAvailableInStorefront: return "The item is not available in the storefront."
        case .notEntitled: return "The user is not entitled to the item."
        case .unsupported: return "The request is not supported."
        case .invalidPresentationContext: return "The presentation context is not valid."
        }
    }

    /// Why the request failed; the same text as the description.
    public var failureReason: String? { errorDescription }
    /// A suggestion for recovering: none.
    public var recoverySuggestion: String? { nil }
}

// MARK: - Storefront

/// The App Store's storefront: none is known, as there is no App Store.
public struct Storefront: Identifiable, Sendable {
    /// The storefront's country code.
    public let countryCode: String
    /// The storefront's identifier.
    public let id: String

    /// The user's current storefront: none is known.
    public static var current: Storefront? {
        get async { nil }
    }

    /// The type of a storefront's identifier.
    public typealias ID = String
}

extension Storefront {
    /// An asynchronous sequence of storefront changes; here it is always empty.
    public struct Storefronts: AsyncSequence, Sendable {
        /// The type of element the sequence produces.
        public typealias Element = Storefront

        /// Walks the sequence; it ends at once, as there is nothing to deliver.
        public struct AsyncIterator: AsyncIteratorProtocol {
            /// Returns the next element; there is none.
            public mutating func next() async -> Storefront? { nil }
            /// The type of element the sequence produces.
            public typealias Element = Storefront
        }

        /// Makes an iterator over the sequence.
        public func makeAsyncIterator() -> AsyncIterator { AsyncIterator() }
    }

    /// Transactions that arrive while the app runs: none.
    public static var updates: Storefronts { Storefronts() }
}

// MARK: - Subscriptions and representations

@available(iOS 15.0, *)
extension Transaction {
    /// The record as JSON data; empty, here.
    public var jsonRepresentation: Data { Data() }
}

@available(iOS 15.0, *)
extension VerificationResult where SignedType == Transaction {
    /// The signed form of the record; empty, here.
    public var jwsRepresentation: String { "" }
}

@available(iOS 15.0, *)
extension Product.PurchaseOption {
    /// A purchase option with a key and data of the app's own.
    public static func custom(key: String, value: Data) -> Product.PurchaseOption { Product.PurchaseOption(key: key) }
}

@available(iOS 15.0, *)
extension Product {
    /// What a subscription renews to: no subscription is held, so no
    /// renewal is known.
    public struct SubscriptionInfo {
        /// The identifier of the group the subscription belongs to.
        public let subscriptionGroupID: String

        /// Details of how a subscription will renew.
        public struct RenewalInfo {
            /// The product the subscription will renew as; empty, here.
            public var currentProductID: String { "" }
            /// The record as JSON data; empty, here.
            public var jsonRepresentation: Data { Data() }
        }

        /// The state of one subscription.
        public struct Status {
            /// The transaction behind the subscription.
            public let transaction: VerificationResult<Transaction>
            /// How the subscription will renew.
            public let renewalInfo: VerificationResult<RenewalInfo>

            /// The changes to subscriptions' statuses: none.
            public struct Statuses: AsyncSequence {
                /// The type of element the sequence produces.
                public typealias Element = Status

                /// Walks the sequence; it ends at once, as there is nothing to deliver.
                public struct AsyncIterator: AsyncIteratorProtocol {
                    /// Returns the next element; there is none.
                    public mutating func next() async -> Status? { nil }
                    /// The type of element the sequence produces.
                    public typealias Element = Status
                }

                /// Makes an iterator over the sequence.
                public func makeAsyncIterator() -> AsyncIterator { AsyncIterator() }
            }

            /// Transactions that arrive while the app runs: none.
            public static var updates: Statuses { Statuses() }
        }
    }
}

@available(iOS 15.0, *)
extension AppStore {
#if canImport(UIKit)
    /// Asks for a review: there is no App Store to review in.
    @MainActor public static func requestReview(in scene: UIWindowScene) {}
#endif
}

// MARK: - The app's own transaction

@available(iOS 16.0, *)
extension AppStore {
    /// Where the app was bought: nowhere here, so production.
    public struct Environment: RawRepresentable, Equatable, Hashable, Sendable {
        /// The environment's name.
        public let rawValue: String
        /// Makes an environment from its name.
        public init(rawValue: String) { self.rawValue = rawValue }
        /// Purchases made in the live store.
        public static let production = Environment(rawValue: "Production")
        /// Purchases made in the test store.
        public static let sandbox = Environment(rawValue: "Sandbox")
        /// Purchases made in a local test session.
        public static let xcode = Environment(rawValue: "Xcode")
    }
}

@available(iOS 16.0, *)
extension Transaction {
    /// Where the transaction was made; production, here.
    public var environment: AppStore.Environment { .production }
}

/// The record of the app's purchase. There is no App Store here to sign
/// one, so asking for it fails, as it does with no network.
@available(iOS 16.0, *)
public struct AppTransaction: Sendable {
    /// The record as JSON data; empty, here.
    public var jsonRepresentation: Data { Data() }
    /// The app's store identifier.
    public let appID: UInt64?
    /// The version of the app that is running.
    public let appVersion: String
    /// The store's identifier for that version.
    public let appVersionID: UInt64?
    /// The app's bundle identifier.
    public let bundleID: String
    /// Where the app was obtained.
    public let environment: AppStore.Environment
    /// The version first bought by the user.
    public let originalAppVersion: String
    /// When the user first got the app.
    public let originalPurchaseDate: Date
    /// When the user pre-ordered the app, if they did.
    public let preorderDate: Date?
    /// Data for checking the record belongs to this device.
    public let deviceVerification: Data
    /// The nonce that goes with the device verification data.
    public let deviceVerificationNonce: UUID
    /// When the record was signed.
    public let signedDate: Date

    /// The record of the app's purchase; it is not available here, so asking throws.
    public static var shared: VerificationResult<AppTransaction> {
        get async throws { throw StoreKitError.notAvailableInStorefront }
    }

    /// Asks the store for a fresh record; it throws, as there is no store.
    public static func refresh() async throws -> VerificationResult<AppTransaction> {
        throw StoreKitError.notAvailableInStorefront
    }
}

@available(iOS 16.0, *)
extension AppTransaction: Equatable {
    /// Whether two records describe the same app version signed at the same moment.
    public static func == (lhs: AppTransaction, rhs: AppTransaction) -> Bool {
        lhs.bundleID == rhs.bundleID && lhs.appVersion == rhs.appVersion && lhs.signedDate == rhs.signedDate
    }
}

@available(iOS 16.0, *)
extension AppTransaction: Hashable {
    /// Hashes the values that identify the record.
    public func hash(into hasher: inout Hasher) {
        hasher.combine(bundleID)
        hasher.combine(appVersion)
        hasher.combine(signedDate)
    }
}

@available(iOS 16.0, *)
extension AppTransaction: CustomDebugStringConvertible {
    /// A short text naming the app and its version.
    public var debugDescription: String { "AppTransaction(\(bundleID) \(appVersion))" }
}

@available(iOS 16.0, *)
extension VerificationResult where SignedType == AppTransaction {
    /// The signed form of the record; empty, here.
    public var jwsRepresentation: String { "" }
    /// The signed record's header; empty, here.
    public var headerData: Data { Data() }
    /// The signed record's payload; empty, here.
    public var payloadData: Data { Data() }
}

// MARK: - Messages

/// A message the App Store has for the user (a price increase to consent to,
/// a billing issue): none comes, here.
@available(iOS 16.0, *)
public struct Message: Sendable {
    /// Why the message is being shown.
    public let reason: Reason

    /// The cause of a store message.
    public struct Reason: RawRepresentable, Equatable, Hashable, Sendable {
        /// The reason's numeric value.
        public let rawValue: Int
        /// Makes a reason from its numeric value.
        public init(rawValue: Int) { self.rawValue = rawValue }

        /// A message with no specific cause.
        public static let generic = Reason(rawValue: 0)
        /// A subscription's price is going up and needs consent.
        public static let priceIncreaseConsent = Reason(rawValue: 1)
        /// Payment for the subscription failed.
        @available(iOS 16.4, *)
        public static let billingIssue = Reason(rawValue: 2)
        /// An offer to return to a lapsed subscription.
        @available(iOS 18.0, *)
        public static let winBackOffer = Reason(rawValue: 3)
    }
}

@available(iOS 16.0, *)
extension Message: Equatable {
    /// Whether two messages have the same reason.
    public static func == (lhs: Message, rhs: Message) -> Bool { lhs.reason == rhs.reason }
}

@available(iOS 16.0, *)
extension Message: Hashable {
    /// Hashes the values that identify the record.
    public func hash(into hasher: inout Hasher) { hasher.combine(reason) }
}

@available(iOS 16.0, *)
extension Message {
#if canImport(UIKit)
    /// Shows the message's sheet: there is none to show.
    @MainActor public func display(in scene: UIWindowScene) throws {}
#endif
}

@available(iOS 16.0, *)
extension Message {
    /// The messages as they come: none.
    public struct Messages: AsyncSequence, Sendable {
        /// The type of element the sequence produces.
        public typealias Element = Message

        /// Walks the sequence; it ends at once, as there is nothing to deliver.
        public struct AsyncIterator: AsyncIteratorProtocol {
            /// Returns the next element; there is none.
            public mutating func next() async -> Message? { nil }
            /// The type of element the sequence produces.
            public typealias Element = Message
        }

        /// Makes an iterator over the sequence.
        public func makeAsyncIterator() -> AsyncIterator { AsyncIterator() }
    }

    /// Messages as they arrive: none.
    public static var messages: Messages { Messages() }
}

@available(iOS 16.0, *)
extension Message.Reason {
    /// A readable name for the reason.
    public var localizedDescription: String {
        switch self {
        case .priceIncreaseConsent: "Price Increase Consent"
        case .billingIssue: "Billing Issue"
        case .winBackOffer: "Win-Back Offer"
        default: "Generic"
        }
    }
}
