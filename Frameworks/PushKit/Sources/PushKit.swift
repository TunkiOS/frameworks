import Foundation
import PushKitPrivate

@objc @implementation
extension PKPushRegistry {
    @nonobjc private let registration = PushRegistration()
    @nonobjc private let callbackQueue: DispatchQueue

    /// Creates a registry associated with the supplied queue or the main queue.
    public init(queue: DispatchQueue?) {
        callbackQueue = queue ?? .main
        super.init()
    }

    /// The recipient of registration and delivery callbacks.
    weak var delegate: (any PKPushRegistryDelegate)?

    /// The notification categories selected by the caller.
    var desiredPushTypes: Set<PKPushType>? {
        get { registration.desiredTypes.map { Set($0.map { PKPushType(rawValue: $0) }) } }
        set { registration.desiredTypes = newValue.map { Set($0.map(\.rawValue)) } }
    }

    /// Gets the token, if one has been issued by the push service.
    func pushToken(forType type: PKPushType) -> Data? { registration.token(forType: type.rawValue) }
}

@objc @implementation
extension PKPushCredentials {
    /// Token bytes for unavailable credentials.
    var token: Data { UnavailablePush.token }
    /// Notification type for unavailable credentials.
    var type: PKPushType { PKPushType(rawValue: UnavailablePush.type) }
}

@objc @implementation
extension PKPushPayload {
    /// Empty payload when no push was received.
    var dictionaryPayload: [AnyHashable: Any] { UnavailablePush.payload }
    /// Notification type for unavailable payloads.
    var type: PKPushType { PKPushType(rawValue: UnavailablePush.type) }
}

@available(macOS 26.4, iOS 26.4, macCatalyst 26.4, *)
@objc @implementation
extension PKVoIPPushMetadata {
    /// There is no incoming call to report for unavailable notification metadata.
    var mustReport: Bool { UnavailablePush.mustReport }
}
