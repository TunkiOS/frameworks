// ActivityKit: Live Activities, the status an app keeps on the lock screen
// and in the Dynamic Island. This overlay provides the API but no activities:
// they are never enabled, requests fail as unsupported, and the activity
// lists and update streams are empty. The declarations are the framework's
// binary interface, so library evolution is on and the types are resilient.
import Foundation

// MARK: - Attributes

/// Describes an activity: its fixed attributes and the type of its changing state.
@available(iOS 16.1, *)
public protocol ActivityAttributes: Decodable, Encodable {
    associatedtype ContentState: Decodable, Encodable, Hashable
}

/// How the system presents an activity.
@available(iOS 16.1, *)
public enum ActivityStyle {
    /// Stays on screen until it ends or is dismissed.
    case standard
    /// Shown briefly, then removed by the system.
    case transient
}

// MARK: - Content

/// The state of an activity together with when it goes stale and how relevant it is.
@available(iOS 16.2, *)
public struct ActivityContent<State> where State: Decodable, State: Encodable, State: Hashable {
    /// The activity's current state value.
    public let state: State
    /// When the content stops being current, if known.
    public let staleDate: Date?
    /// How important this activity is compared with others.
    public let relevanceScore: Double

    /// Creates content from a state, an optional stale date and a relevance score.
    public init(state: State, staleDate: Date?, relevanceScore: Double = 0.0) {
        self.state = state
        self.staleDate = staleDate
        self.relevanceScore = relevanceScore
    }
}

@available(iOS 16.2, *)
extension ActivityContent: Sendable where State: Sendable {}

@available(iOS 16.2, *)
extension ActivityContent: CustomStringConvertible {
    /// A textual form of the content.
    public var description: String {
        "ActivityContent(state: \(state), staleDate: \(staleDate.map { "\($0)" } ?? "nil"), relevanceScore: \(relevanceScore))"
    }
}

/// Where an activity is in its life.
@available(iOS 16.1, *)
public enum ActivityState: Sendable, Codable, Hashable {
    /// Requested but not yet started.
    @available(iOS 26.0, *)
    case pending
    /// Running and visible.
    case active
    /// Finished but possibly still shown.
    case ended
    /// Removed from the screen.
    case dismissed
    /// Running with content past its stale date.
    @available(iOS 16.2, *)
    case stale
}

// MARK: - Alerts and dismissal

/// The title, body and sound of an alert that accompanies an update.
public struct AlertConfiguration: Equatable, Sendable {
    /// The alert's heading.
    public var title: LocalizedStringResource
    /// The alert's text.
    public var body: LocalizedStringResource
    /// The sound played with the alert.
    public var sound: AlertSound

    /// Creates an alert from a title, body and sound.
    public init(title: LocalizedStringResource, body: LocalizedStringResource, sound: AlertSound) {
        self.title = title
        self.body = body
        self.sound = sound
    }

    /// A choice of alert sound.
    public struct AlertSound: Equatable, Sendable {
        var name: String?

        /// The standard system alert sound.
        public static var `default`: AlertSound { AlertSound(name: nil) }

        /// A sound looked up by file name.
        public static func named(_ name: String) -> AlertSound { AlertSound(name: name) }
    }
}

/// When an ended activity is removed from the screen.
public struct ActivityUIDismissalPolicy: Equatable, Sendable {
    enum Kind: Equatable, Sendable {
        case `default`
        case immediate
        case after(Date)
    }

    var kind: Kind

    /// Removed after the system's usual delay.
    public static let `default` = ActivityUIDismissalPolicy(kind: .default)
    /// Removed as soon as the activity ends.
    public static let immediate = ActivityUIDismissalPolicy(kind: .immediate)

    /// Removed at the given date.
    public static func after(_ date: Date) -> ActivityUIDismissalPolicy { ActivityUIDismissalPolicy(kind: .after(date)) }
}

/// How an activity receives remote updates.
public struct PushType: Equatable {
    var channel: String?

    /// Updates sent to the activity's own push token.
    public static var token: PushType { PushType(channel: nil) }

    /// Updates broadcast on a named channel.
    public static func channel(_ name: String) -> PushType { PushType(channel: name) }
}

// MARK: - Authorization

/// Reasons an activity request can fail.
public enum ActivityAuthorizationError: CustomNSError, LocalizedError {
    /// The attributes and state exceed the size limit.
    case attributesTooLarge
    /// Live Activities are not available.
    case unsupported
    /// The user has turned Live Activities off.
    case denied
    /// The system-wide limit of activities is reached.
    case globalMaximumExceeded
    /// The limit for this app is reached.
    case targetMaximumExceeded
    /// Live Activities are not available.
    case unsupportedTarget
    /// The app is not in a state that allows starting one.
    case visibility
    /// The activity could not be stored.
    case persistenceFailure
    /// The requesting process has no identifier.
    case missingProcessIdentifier
    /// The app lacks the needed entitlement.
    case unentitled
    /// The activity identifier is invalid.
    case malformedActivityIdentifier
    /// Reconnecting to the activity is not allowed.
    case reconnectNotPermitted

    /// The error domain name.
    public static var errorDomain: String { "ActivityKit.ActivityAuthorizationError" }

    /// The numeric code of this case.
    public var errorCode: Int {
        switch self {
        case .attributesTooLarge: 0
        case .unsupported: 1
        case .denied: 2
        case .globalMaximumExceeded: 3
        case .targetMaximumExceeded: 4
        case .unsupportedTarget: 5
        case .visibility: 6
        case .persistenceFailure: 7
        case .missingProcessIdentifier: 8
        case .unentitled: 9
        case .malformedActivityIdentifier: 10
        case .reconnectNotPermitted: 11
        }
    }

    /// A short explanation of the failure.
    public var failureReason: String? {
        switch self {
        case .unsupported: "Live Activities are not supported on this device."
        case .denied: "Live Activities are turned off."
        default: "The activity could not be started."
        }
    }

    /// A suggested remedy; none is offered.
    public var recoverySuggestion: String? { nil }
}

/// Whether activities can be started: they cannot, and that never changes.
final public class ActivityAuthorizationInfo {
    /// Stream of changes to whether activities are enabled; it never yields.
    public struct ActivityEnablementUpdates: AsyncSequence {
        /// The type of value the sequence yields.
        public typealias Element = Bool

        /// Creates the iterator.
        public func makeAsyncIterator() -> Iterator { Iterator() }

        /// Iterator that finishes immediately.
        public struct Iterator: AsyncIteratorProtocol {
            /// Returns nil: there are no updates.
            public mutating func next() async -> Bool? { nil }
        }
    }

    /// Stream of changes to the frequent-push setting; it never yields.
    public struct FrequentPushEnablementUpdates: AsyncSequence {
        /// The type of value the sequence yields.
        public typealias Element = Bool

        /// Creates the iterator.
        public func makeAsyncIterator() -> Iterator { Iterator() }

        /// Iterator that finishes immediately.
        public struct Iterator: AsyncIteratorProtocol {
            /// Returns nil: there are no updates.
            public mutating func next() async -> Bool? { nil }
        }
    }

    /// Whether frequent pushes are allowed; always false.
    final public var frequentPushesEnabled: Bool { false }
    /// Whether activities may be started; always false.
    final public var areActivitiesEnabled: Bool { false }
    /// Changes to `areActivitiesEnabled`.
    final public let activityEnablementUpdates: ActivityEnablementUpdates
    /// Changes to `frequentPushesEnabled`.
    final public let frequentPushEnablementUpdates: FrequentPushEnablementUpdates

    /// Creates an authorization info object.
    public init() {
        activityEnablementUpdates = ActivityEnablementUpdates()
        frequentPushEnablementUpdates = FrequentPushEnablementUpdates()
    }
}

// MARK: - Activity

/// A running Live Activity of a given attributes type.
@available(iOS 16.1, *)
public class Activity<Attributes>: Identifiable where Attributes: ActivityAttributes {
    /// The type of the activity's changing state.
    public typealias ContentState = Attributes.ContentState

    // Requests fail: there is no activity to hand back.
    /// Starts an activity; always throws `unsupported`.
    public static func request(attributes: Attributes, contentState: ContentState, pushType: PushType? = nil) throws -> Activity<Attributes> {
        throw ActivityAuthorizationError.unsupported
    }

    /// Starts an activity; always throws `unsupported`.
    @available(iOS 16.2, *)
    public static func request(attributes: Attributes, content: ActivityContent<ContentState>, pushType: PushType? = nil) throws -> Activity<Attributes> {
        throw ActivityAuthorizationError.unsupported
    }

    /// Starts an activity; always throws `unsupported`.
    @available(iOS 18.0, *)
    public static func request(attributes: Attributes, content: ActivityContent<ContentState>, pushType: PushType? = nil, style: ActivityStyle) throws -> Activity<Attributes> {
        throw ActivityAuthorizationError.unsupported
    }

    /// Starts an activity; always throws `unsupported`.
    @available(iOS 26.0, *)
    public static func request(attributes: Attributes, content: ActivityContent<ContentState>, pushType: PushType? = nil, style: ActivityStyle, alertConfiguration: AlertConfiguration, start: Date) throws -> Activity<Attributes> {
        throw ActivityAuthorizationError.unsupported
    }

    /// Starts an activity; always throws `unsupported`.
    @available(iOS 26.0, *)
    public static func request(attributes: Attributes, content: ActivityContent<ContentState>, pushType: PushType? = nil, style: ActivityStyle, alertConfiguration: AlertConfiguration, startDate: Date) throws -> Activity<Attributes> {
        throw ActivityAuthorizationError.unsupported
    }

    /// The app's current activities; always empty.
    public static var activities: [Activity<Attributes>] { [] }

    /// Stream of newly created activities; it never yields.
    public static var activityUpdates: ActivityUpdates { ActivityUpdates() }

    /// The activity's unique identifier.
    final public let id: String

    /// The activity's lifecycle state.
    public var activityState: ActivityState { .ended }

    /// The activity's lifecycle state.
    public var activityStateUpdates: ActivityStateUpdates { ActivityStateUpdates() }

    /// The activity's current state value.
    public var contentState: ContentState { storedContent.state }

    /// Stream of state changes.
    public var contentStateUpdates: ContentStateUpdates { ContentStateUpdates() }

    /// The activity's current content.
    @available(iOS 16.2, *)
    public var content: ActivityContent<ContentState> { storedContent }

    /// Stream of content changes.
    @available(iOS 16.2, *)
    public var contentUpdates: ContentUpdates { ContentUpdates() }

    /// The activity's push token, if any; always nil.
    public var pushToken: Data? { nil }

    /// The activity's push token, if any; always nil.
    public var pushTokenUpdates: PushTokenUpdates { PushTokenUpdates() }

    /// Stream of tokens that can start activities remotely.
    @available(iOS 17.2, *)
    public static var pushToStartTokenUpdates: PushTokenUpdates { PushTokenUpdates() }

    /// A token that can start activities remotely; always nil.
    @available(iOS 17.2, *)
    public static var pushToStartToken: Data? { nil }

    /// The activity's fixed attributes.
    final public let attributes: Attributes

    private let storedContent: ActivityContent<ContentState>

    init(id: String, attributes: Attributes, content: ActivityContent<ContentState>) {
        self.id = id
        self.attributes = attributes
        self.storedContent = content
    }

    /// Changes the activity's content; does nothing.
    public func update(using contentState: ContentState) async {}

    /// Changes the activity's content; does nothing.
    @available(iOS 16.2, *)
    public func update(_ content: ActivityContent<ContentState>) async {}

    /// Changes the activity's content; does nothing.
    public func update(using contentState: ContentState, alertConfiguration: AlertConfiguration? = nil) async {}

    /// Changes the activity's content; does nothing.
    @available(iOS 16.2, *)
    public func update(_ content: ActivityContent<ContentState>, alertConfiguration: AlertConfiguration? = nil) async {}

    /// Changes the activity's content; does nothing.
    @available(iOS 17.2, *)
    public func update(_ content: ActivityContent<ContentState>, alertConfiguration: AlertConfiguration? = nil, timestamp: Date) async {}

    /// Ends the activity; does nothing.
    public func end(using contentState: ContentState? = nil, dismissalPolicy: ActivityUIDismissalPolicy = .default) async {}

    /// Ends the activity; does nothing.
    @available(iOS 16.2, *)
    public func end(_ content: ActivityContent<ContentState>?, dismissalPolicy: ActivityUIDismissalPolicy = .default) async {}

    /// Ends the activity; does nothing.
    @available(iOS 17.2, *)
    public func end(_ content: ActivityContent<ContentState>?, dismissalPolicy: ActivityUIDismissalPolicy = .default, timestamp: Date) async {}

    /// The identifier type.
    public typealias ID = String
}

// Updates of activities arrive from the system, which has none: each
// sequence ends as it begins.
@available(iOS 16.1, *)
extension Activity {
    /// Stream of activities as they are created.
    public struct ActivityUpdates: AsyncSequence {
        /// The type of value the sequence yields.
        public typealias Element = Activity<Attributes>

        /// Creates the iterator.
        public func makeAsyncIterator() -> Iterator { Iterator() }

        /// Iterator that finishes immediately.
        public struct Iterator: AsyncIteratorProtocol {
            /// Returns nil: there are no updates.
            public func next() async -> Element? { nil }
        }
    }

    /// Stream of lifecycle state changes.
    public struct ActivityStateUpdates: AsyncSequence {
        /// The type of value the sequence yields.
        public typealias Element = ActivityState

        /// Creates the iterator.
        public func makeAsyncIterator() -> Iterator { Iterator() }

        /// Iterator that finishes immediately.
        public struct Iterator: AsyncIteratorProtocol, Sendable {
            /// Returns nil: there are no updates.
            public func next() async -> Element? { nil }
        }
    }

    /// Stream of state values.
    public struct ContentStateUpdates: AsyncSequence {
        /// The type of value the sequence yields.
        public typealias Element = ContentState

        /// Creates the iterator.
        public func makeAsyncIterator() -> Iterator { Iterator() }

        /// Iterator that finishes immediately.
        public struct Iterator: AsyncIteratorProtocol {
            /// Returns nil: there are no updates.
            public func next() async -> Element? { nil }
        }
    }

    /// Stream of content values.
    @available(iOS 16.2, *)
    public struct ContentUpdates: AsyncSequence {
        /// The type of value the sequence yields.
        public typealias Element = ActivityContent<ContentState>

        /// Creates the iterator.
        public func makeAsyncIterator() -> Iterator { Iterator() }

        /// Iterator that finishes immediately.
        public struct Iterator: AsyncIteratorProtocol {
            /// Returns nil: there are no updates.
            public func next() async -> Element? { nil }
        }
    }

    /// Stream of push token data.
    public struct PushTokenUpdates: AsyncSequence {
        /// The type of value the sequence yields.
        public typealias Element = Data

        /// Creates the iterator.
        public func makeAsyncIterator() -> Iterator { Iterator() }

        /// Iterator that finishes immediately.
        public struct Iterator: AsyncIteratorProtocol {
            /// Returns nil: there are no updates.
            public func next() async -> Element? { nil }
        }
    }
}

