import Foundation

@objc @implementation
extension UIEvent {
    @objc override init() { super.init() }

    @objc var type: UIEvent.EventType { .touches }
    @objc var subtype: UIEvent.EventSubtype { .none }
    @objc var timestamp: TimeInterval { 0 }
}
