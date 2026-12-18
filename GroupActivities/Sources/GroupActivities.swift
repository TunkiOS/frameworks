// GroupActivities: shared activities (SharePlay). This overlay stands in for a
// system with no call to share an activity in: the device reports that it is
// not eligible for a group session, no session ever starts, and an activity
// that asks to start one is told activation is disabled. The declarations
// match the SDK's, since compiled programs bind to them by Swift symbol, so
// library evolution is on and the types are resilient.
import Combine
import CoreGraphics
import Foundation

// MARK: - Sessions

/// A shared session of one activity type, with its state and participants.
@available(iOS 15, macOS 12, tvOS 15, *)
@available(watchOS, unavailable)
final public class GroupSession<ActivityType>: ObservableObject where ActivityType: GroupActivity {
    /// Where a session is in its lifetime.
    public enum State: Sendable {
        /// The session exists but has not been joined.
        case waiting
        /// The local participant has joined.
        case joined
        /// The session is over; the error says why.
        case invalidated(reason: any Error)
    }

    /// Identifies this session.
    final public let id = UUID()

    /// Current lifecycle state.
    @Published final public private(set) var state: State = .waiting
    /// The activity the session is sharing.
    @Published final public var activity: ActivityType
    /// Participants currently in the session.
    @Published final public private(set) var activeParticipants: Set<Participant> = []

    /// The participant that represents this device.
    final public let localParticipant = Participant(id: UUID())

    /// Identifier of the scene tied to the session, if any; always nil here.
    @available(iOS 17, macOS 14, tvOS 17, visionOS 1, *)
    @available(watchOS, unavailable)
    final public var sceneSessionIdentifier: String? { nil }

    /// Whether this device started the session.
    @available(iOS 18.0, watchOS 11.0, visionOS 2.0, macCatalyst 18.0, macOS 15.0, *)
    final public var isLocallyInitiated: Bool { true }

    init(activity: ActivityType) { self.activity = activity }

    /// Joins the session; does nothing here.
    final public func join() {}
    /// Leaves the session, invalidating it locally.
    final public func leave() { state = .invalidated(reason: GroupSessionError.ended) }
    /// Ends the session for everyone, invalidating it.
    final public func end() { state = .invalidated(reason: GroupSessionError.ended) }
    /// Asks the system to bring the app forward; does nothing here.
    final public func requestForegroundPresentation() {}

    /// Publisher announcing changes to the object.
    @available(macOS 12, iOS 15, tvOS 15, *)
    @available(watchOS, unavailable)
    public typealias ObjectWillChangePublisher = ObservableObjectPublisher
}

private enum GroupSessionError: Error { case ended }

@available(iOS 15, macOS 12, tvOS 15, *)
@available(watchOS, unavailable)
extension GroupSession.State: Equatable {
    /// Two states are equal when they are the same case; failure reasons are not compared.
    public static func == (lhs: GroupSession<ActivityType>.State, rhs: GroupSession<ActivityType>.State) -> Bool {
        switch (lhs, rhs) {
        case (.waiting, .waiting), (.joined, .joined): return true
        case (.invalidated, .invalidated): return true
        default: return false
        }
    }
}

@available(iOS 15, macOS 12, tvOS 15, *)
@available(watchOS, unavailable)
extension GroupSession: CustomStringConvertible {
    /// A short description with the id and state.
    final public var description: String { "GroupSession(id: \(id), state: \(state))" }
}

@available(iOS 15, macOS 12, tvOS 15, *)
@available(watchOS, unavailable)
extension GroupSession {
    /// The sessions that start for an activity type: none do, so it ends at once.
    public struct Sessions: AsyncSequence {
        /// The element type: a session.
        public typealias Element = GroupSession<ActivityType>

        /// Makes an iterator over sessions.
        public func makeAsyncIterator() -> Iterator { Iterator() }

        /// Iterator over sessions.
        public struct Iterator: AsyncIteratorProtocol {
            /// Returns the next session, or nil when there are none.
            public mutating func next() async -> GroupSession<ActivityType>? { nil }
            /// The element type: a session.
            public typealias Element = GroupSession<ActivityType>
        }
    }
}

@available(iOS 15, macOS 12, tvOS 15, *)
@available(watchOS, unavailable)
extension GroupSession.Sessions: Sendable where ActivityType: Sendable {}
@available(iOS 15, macOS 12, tvOS 15, *)
@available(watchOS, unavailable)
extension GroupSession.Sessions.Iterator: Sendable where ActivityType: Sendable {}

// MARK: - Activities

/// What an activity learns when it asks to start sharing.
@available(iOS 15, macOS 12, tvOS 15, *)
@available(watchOS, unavailable)
public enum GroupActivityActivationResult: Sendable {
    /// Starting the shared activity is the preferred choice.
    case activationPreferred
    /// Sharing is not possible right now.
    case activationDisabled
    /// The request was cancelled.
    case cancelled
}

/// An activity that a group can share, described by metadata and an identifier.
@available(iOS 15, macOS 12, tvOS 15, *)
@available(watchOS, unavailable)
public protocol GroupActivity: Decodable, Encodable {
    /// Stable identifier of the activity type.
    static var activityIdentifier: String { get }
    /// Describes the activity to the system and other participants.
    var metadata: GroupActivityMetadata { get async }
    static func _identifiable(by activityIdentifier: String) -> Bool
    @available(iOS 26.0, macOS 26.0, tvOS 26.0, *)
    @available(watchOS, unavailable)
    static func _identifiable(by activityIdentifier: String, staticIdentifier: String?) -> Bool
}

@available(iOS 15, macOS 12, tvOS 15, *)
@available(watchOS, unavailable)
extension GroupActivity {
    /// Default identifier: the reflected name of the type.
    public static var activityIdentifier: String { String(reflecting: Self.self) }

    /// Whether the given identifier names this activity type.
    public static func _identifiable(by activityIdentifier: String) -> Bool {
        Self.activityIdentifier == activityIdentifier
    }

    /// Whether the given identifiers name this activity type.
    /// Matches on the activity identifier alone.
    @available(iOS 26.0, macOS 26.0, tvOS 26.0, *)
    @available(watchOS, unavailable)
    public static func _identifiable(by activityIdentifier: String, staticIdentifier: String?) -> Bool {
        _identifiable(by: activityIdentifier)
    }
}

@available(iOS 15, macOS 12, tvOS 15, *)
@available(watchOS, unavailable)
extension GroupActivity {
    /// Reports whether the activity should start sharing; always disabled here.
    public func prepareForActivation() async -> GroupActivityActivationResult { .activationDisabled }
    /// Starts the activity for the group; returns false because nothing starts here.
    public func activate() async throws -> Bool { false }
}

@available(iOS 15, macOS 12, tvOS 15, *)
@available(watchOS, unavailable)
extension GroupActivity {
    /// The asynchronous sequence of this activity's sessions.
    public typealias Sessions = GroupSession<Self>.Sessions
    /// Returns the sequence of sessions for this activity type.
    public static func sessions() -> Self.Sessions { GroupSession<Self>.Sessions() }
}

// MARK: - State

/// Reports whether a group session could start now.
@available(iOS 15, macOS 12, tvOS 15, *)
@available(watchOS, unavailable)
final public class GroupStateObserver: ObservableObject {
    /// True when the device could start or join a group session; false here.
    @Published final public private(set) var isEligibleForGroupSession: Bool = false

    private init(unused: Void) {}

    /// Creates an observer.
    convenience public init() { self.init(unused: ()) }

    /// Publisher announcing changes to the object.
    @available(macOS 12, iOS 15, tvOS 15, *)
    @available(watchOS, unavailable)
    public typealias ObjectWillChangePublisher = ObservableObjectPublisher
}

// MARK: - Messages

/// Sends and receives messages between the participants of a session.
@available(iOS 15, macOS 12, tvOS 15, *)
@available(watchOS, unavailable)
final public class GroupSessionMessenger: @unchecked Sendable {
    private let mode: DeliveryMode

    /// How messages are delivered.
    @available(iOS 16, macOS 13, tvOS 16, *)
    @available(watchOS, unavailable)
    final public var deliveryMode: DeliveryMode { mode }

    /// Creates a messenger for a session with reliable delivery.
    public init<Activity>(session: GroupSession<Activity>) where Activity: GroupActivity {
        mode = .reliable
    }

    /// Creates a messenger for a session with the chosen delivery mode.
    @available(iOS 16, macOS 13, tvOS 16, *)
    @available(watchOS, unavailable)
    public init<Activity>(session: GroupSession<Activity>, deliveryMode: DeliveryMode) where Activity: GroupActivity {
        mode = deliveryMode
    }
}

@available(iOS 15, macOS 12, tvOS 15, *)
@available(watchOS, unavailable)
extension GroupSessionMessenger {
    /// How a messenger delivers what it sends.
    public enum DeliveryMode: Sendable {
        /// Delivered in order and retried on loss.
        case reliable
        /// Delivered without guarantees, favoring speed.
        case unreliable
    }

    /// Details about a received message.
    public struct MessageContext: Sendable {
        /// The participant who sent it.
        public var source: Participant
    }

    /// The messages received: none, with nobody else in the session.
    public struct Messages<Message>: AsyncSequence where Message: Decodable, Message: Encodable {
        /// A message with its context.
        public typealias Element = (Message, MessageContext)

        /// Makes an iterator over sessions.
        public func makeAsyncIterator() -> Iterator { Iterator() }

        /// Iterator over sessions.
        public struct Iterator: AsyncIteratorProtocol {
            /// Returns the next message, or nil when there are none.
            public mutating func next() async -> (Message, MessageContext)? { nil }
            /// A message with its context.
            public typealias Element = (Message, MessageContext)
        }
    }

    /// Sends an encodable value, then calls the completion; succeeds at once here.
    final public func send<Message>(_ value: Message, to participants: Participants = .all,
                                    completion: @escaping ((any Error)?) -> Void) where Message: Decodable, Message: Encodable {
        completion(nil)
    }

    /// Sends raw data, then calls the completion; succeeds at once here.
    final public func send(_ value: Data, to participants: Participants = .all, completion: @escaping ((any Error)?) -> Void) {
        completion(nil)
    }

    /// Sends an encodable value to participants.
    @_unsafeInheritExecutor
    final public func send<Message>(_ value: Message, to participants: Participants = .all) async throws
        where Message: Decodable, Message: Encodable {}

    /// Sends raw data to participants.
    @_unsafeInheritExecutor
    final public func send(_ value: Data, to participants: Participants = .all) async throws {}

    /// Messages of the given type received from others.
    final public func messages<Message>(of type: Message.Type) -> Messages<Message> where Message: Decodable, Message: Encodable {
        Messages<Message>()
    }

    /// Raw data messages received from others.
    final public func messages(of type: Data.Type) -> Messages<Data> { Messages<Data>() }
}

@available(iOS 15, macOS 12, tvOS 15, *)
@available(watchOS, unavailable)
extension GroupSessionMessenger.Messages: Sendable where Message: Sendable {}
@available(iOS 15, macOS 12, tvOS 15, *)
@available(watchOS, unavailable)
extension GroupSessionMessenger.Messages.Iterator: Sendable where Message: Sendable {}

/// A message type that names itself with its own identifier.
public protocol CustomMessageIdentifiable {
    /// The identifier for this message type.
    static var messageIdentifier: String { get }
}

// MARK: - Participants

/// A person taking part in a session.
public struct Participant: Hashable, Identifiable, Sendable {
    /// Identifies the participant.
    public let id: UUID

    /// Whether the participant is physically close to this device.
    @available(macCatalyst, unavailable)
    public var isNearbyWithLocalParticipant: Bool { false }
}

extension Participant: CustomStringConvertible {
    /// A short description with the id.
    public var description: String { "Participant(id: \(id))" }
}

/// The recipients of a message.
public enum Participants: Sendable {
    /// Everyone in the session.
    case all
    /// Only the listed participants.
    case only(Set<Participant>)
}

extension Participants {
    /// Addresses a single participant.
    public static func only(_ participant: Participant) -> Participants { .only([participant]) }
}

// MARK: - Metadata

/// Options for how an activity is broadcast.
@available(iOS 15, macOS 12, tvOS 15, *)
@available(watchOS, unavailable)
public struct BroadcastOptions: OptionSet, Sendable {
    /// The raw option bits.
    public let rawValue: Int
    /// Creates options from raw bits.
    public init(rawValue: Int) { self.rawValue = rawValue }
    /// Mirror the video when broadcasting.
    public static let mirroredVideo = BroadcastOptions(rawValue: 1)
}

/// How an activity ties to the app's scenes.
public struct SceneAssociationBehavior: Equatable, Sendable {
    private let content: String?
    private let none: Bool

    /// Let the system choose the scene.
    public static let `default` = SceneAssociationBehavior(content: nil, none: false)
    /// Prefer the scene showing the given content.
    public static func content(_ contentIdentifier: String) -> SceneAssociationBehavior {
        SceneAssociationBehavior(content: contentIdentifier, none: false)
    }
    /// Tie the activity to no scene.
    public static let none = SceneAssociationBehavior(content: nil, none: true)
}

/// Describes an activity: kind, title, preview and sharing preferences.
public struct GroupActivityMetadata: Equatable, Sendable {
    /// The kind of activity.
    public struct ActivityType: Hashable, Sendable {
        private let name: String
        /// No specific kind.
        public static let generic = ActivityType(name: "generic")
        /// Listening to audio together.
        public static let listenTogether = ActivityType(name: "listenTogether")
        /// Watching video together.
        public static let watchTogether = ActivityType(name: "watchTogether")
        /// Playing a game together.
        public static let playTogether = ActivityType(name: "playTogether")
        /// Exercising together.
        public static let workoutTogether = ActivityType(name: "workoutTogether")
        /// Shopping together.
        public static let shopTogether = ActivityType(name: "shopTogether")
        /// Reading together.
        public static let readTogether = ActivityType(name: "readTogether")
        /// Exploring together.
        public static let exploreTogether = ActivityType(name: "exploreTogether")
        /// Learning together.
        public static let learnTogether = ActivityType(name: "learnTogether")
        /// Creating together.
        public static let createTogether = ActivityType(name: "createTogether")
    }

    /// When a session ends.
    public struct LifetimePolicy: Hashable, Sendable {
        private let name: String
        /// The system decides.
        public static let automatic = LifetimePolicy(name: "automatic")
        /// The session ends when the person who started it leaves.
        public static let endsWhenInitiatorLeaves = LifetimePolicy(name: "endsWhenInitiatorLeaves")
    }

    /// The kind of activity.
    public var type: ActivityType = .generic
    /// Title shown to participants.
    public var title: String?
    /// Subtitle shown to participants.
    public var subtitle: String?
    /// Image shown as a preview.
    public var previewImage: CGImage?
    /// Page for people who cannot join in the app.
    public var fallbackURL: URL?
    /// Preferred broadcast options.
    public var preferredBroadcastOptions: BroadcastOptions = []
    /// Whether the activity can continue on a TV.
    public var supportsContinuationOnTV: Bool = false
    /// How the activity ties to scenes.
    public var sceneAssociationBehavior: SceneAssociationBehavior = .default
    /// When the session ends.
    public var lifetimePolicy: LifetimePolicy = .automatic

    /// Creates metadata with default values.
    public init() {}

    /// Compares every field except the preview image.
    public static func == (a: GroupActivityMetadata, b: GroupActivityMetadata) -> Bool {
        a.type == b.type && a.title == b.title && a.subtitle == b.subtitle && a.fallbackURL == b.fallbackURL
            && a.preferredBroadcastOptions == b.preferredBroadcastOptions
            && a.supportsContinuationOnTV == b.supportsContinuationOnTV
            && a.sceneAssociationBehavior == b.sceneAssociationBehavior && a.lifetimePolicy == b.lifetimePolicy
    }
}

extension GroupActivityMetadata: Codable {
    private enum Keys: String, CodingKey { case title, subtitle, fallbackURL }

    /// Decodes the title, subtitle and fallback URL.
    public init(from decoder: any Decoder) throws {
        let values = try decoder.container(keyedBy: Keys.self)
        title = try values.decodeIfPresent(String.self, forKey: .title)
        subtitle = try values.decodeIfPresent(String.self, forKey: .subtitle)
        fallbackURL = try values.decodeIfPresent(URL.self, forKey: .fallbackURL)
    }

    /// Encodes the title, subtitle and fallback URL.
    public func encode(to encoder: any Encoder) throws {
        var values = encoder.container(keyedBy: Keys.self)
        try values.encodeIfPresent(title, forKey: .title)
        try values.encodeIfPresent(subtitle, forKey: .subtitle)
        try values.encodeIfPresent(fallbackURL, forKey: .fallbackURL)
    }
}
