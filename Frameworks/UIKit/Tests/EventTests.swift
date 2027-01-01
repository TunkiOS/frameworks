import Foundation
import UIKit

// A UIEvent says what kind it is and when it happened; one made with init is of
// no kind (observed on Mac Catalyst 27.0).
final class ShakeEvent: UIEvent {
    override var type: UIEvent.EventType { .motion }
    override var subtype: UIEvent.EventSubtype { .motionShake }
    override var timestamp: TimeInterval { 12.5 }
}

func runEventTests() {
    let plain = UIEvent()
    check(plain.type.rawValue == -1 && plain.subtype == .none, "QUIRK: an event made with init is of no declared kind")
    check(UIEvent._compatEvent(withTouches: [], timestamp: 0).type == .touches, "an event made with touches is a touch event")
    let shake = ShakeEvent()
    check(shake.type == .motion && shake.subtype == .motionShake && shake.timestamp == 12.5, "subclasses report their own kind")
    check(UIEvent.EventType.touches.rawValue == 0 && UIEvent.EventType.transform.rawValue == 14 && UIEvent.EventType.hover.rawValue == 11 && UIEvent.EventType.scroll.rawValue == 10, "event types keep the SDK's values")
    check(UIEvent.EventSubtype.remoteControlPlay.rawValue == 100 && UIEvent.EventSubtype.remoteControlEndSeekingForward.rawValue == 109, "subtypes keep the SDK's values")
}
