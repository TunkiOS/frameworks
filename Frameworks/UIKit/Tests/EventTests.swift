import Foundation
import UIKit

// A UIEvent says what kind it is and when it happened; a plain one is a
// touch event with no subtype.
final class ShakeEvent: UIEvent {
    override var type: UIEvent.EventType { .motion }
    override var subtype: UIEvent.EventSubtype { .motionShake }
    override var timestamp: TimeInterval { 12.5 }
}

func runEventTests() {
    let plain = UIEvent()
    check(plain.type == .touches && plain.subtype == .none, "a plain event is a touch event with no subtype")
    let shake = ShakeEvent()
    check(shake.type == .motion && shake.subtype == .motionShake && shake.timestamp == 12.5, "subclasses report their own kind")
    check(UIEvent.EventType.touches.rawValue == 0 && UIEvent.EventType.transform.rawValue == 14 && UIEvent.EventType.hover.rawValue == 11 && UIEvent.EventType.scroll.rawValue == 10, "event types keep the SDK's values")
    check(UIEvent.EventSubtype.remoteControlPlay.rawValue == 100 && UIEvent.EventSubtype.remoteControlEndSeekingForward.rawValue == 109, "subtypes keep the SDK's values")
}
