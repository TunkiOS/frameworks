/// What a remote notification from CloudKit says.
public struct PushPayload: Equatable, Sendable {
    /// What changed, numbered as CKNotificationType.
    @frozen public enum Kind: Int, Sendable { case unknown = 0, query = 1, zone = 2, database = 4 }

    public var kind = Kind.unknown
    public var container: String?, notification: String?, subscription: String?, subscriber: String?
    public var record: String?, zone: String?, owner: String?
    /// Why a query's notification was sent, numbered as CKQueryNotificationReason.
    public var reason = 0
    /// CKDatabaseScope's number: 1 is public, 2 private and 3 shared.
    public var scope = 0
    /// Whether what was too large for the notification was left out.
    public var isPruned = false

    // QUIRK: the layout under "ck" isn't documented, and programs hand over what the server sent. It was observed on macOS 27.0
    // by giving dictionaries to +[CKNotification notificationFromRemoteNotificationDictionary:]. In "dbs", 1 is the private
    // database and 2 the public one. PushPayloadTests pins it.
    /// Reads the part of CloudKit, or is nil if the notification isn't from it.
    public init?(_ dictionary: [String: Any]) {
        guard let body = dictionary["ck"] as? [String: Any] else { return nil }
        container = body["cid"] as? String
        notification = body["nid"] as? String
        subscriber = body["ckuserid"] as? String
        isPruned = Self.number(body["p"]) == 1
        for (key, kind) in [("qry", Kind.query), ("fet", .zone), ("met", .database)] {
            guard let part = body[key] as? [String: Any] else { continue }
            self.kind = kind
            subscription = part["sid"] as? String
            record = part["rid"] as? String
            zone = part["zid"] as? String
            owner = part["zoid"] as? String
            reason = Self.number(part["fo"])
            scope = switch Self.number(part["dbs"]) {
            case 1: 2
            case 2: 1
            case let other: other
            }
            break
        }
    }

    static func number(_ value: Any?) -> Int { (value as? Int) ?? 0 }
}
