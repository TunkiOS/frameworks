import Foundation

@objc @implementation
extension UIEvent {
    /// Makes a touch event with no subtype.
    @objc override init() { super.init() }

    /// The kind of event.
    @objc var type: UIEvent.EventType { .touches }
    /// The event's subtype, `.none` for most kinds.
    @objc var subtype: UIEvent.EventSubtype { .none }
    /// When the event happened, in seconds since the system started.
    @objc var timestamp: TimeInterval { 0 }
}
