/// Whether the person allows notifications.
@frozen public enum NotificationPermission: Int, Sendable {
    case notDetermined, denied, allowed
}

/// What is shown of a notification.
public struct Notice: Equatable, Sendable {
    public struct Action: Equatable, Sendable {
        public var identifier: String, title: String
        public init(identifier: String, title: String) { (self.identifier, self.title) = (identifier, title) }
    }

    public var identifier: String, title: String, body: String
    public var actions: [Action]

    public init(identifier: String, title: String, body: String, actions: [Action] = []) {
        (self.identifier, self.title, self.body, self.actions) = (identifier, title, body, actions)
    }

    /// The lines of a text that aren't empty.
    public static func body(_ lines: [String]) -> String { lines.filter { !$0.isEmpty }.joined(separator: "\n") }
}

/// What shows notifications. The service makes every call on its queue, and `events` is to be called there too.
public protocol NotificationBackend: AnyObject {
    var events: NotificationEvents? { get set }
    func permission() -> NotificationPermission
    /// Asks the person. If this is true, the answer comes to `events`.
    func requestPermission() -> Bool
    /// Shows a notice in place of the one with its identifier. It is false if nothing can.
    func show(_ notice: Notice) -> Bool
    func close(_ identifier: String)
    /// Gives the events that are waiting.
    func pump()
}

public protocol NotificationEvents: AnyObject {
    func permissionChanged()
    /// The person chose an action, or the notification itself for nil.
    func activated(_ identifier: String, action: String?)
}
