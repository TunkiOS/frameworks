import Foundation
import UIKit

// Touches and touch delivery, as the documentation describes them.

final class Catcher: UIResponder {
    var parent: UIResponder?
    var log: [String] = []
    override var next: UIResponder? { parent }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { log.append("began \(touches.count)") }
}

final class Forwarder: UIResponder {
    var parent: UIResponder?
    override var next: UIResponder? { parent }
}

func runTouchTests() {
    let touch = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 10, y: 20), timestamp: 5, tapCount: 2)
    check(touch.phase == .began && touch.tapCount == 2 && touch.timestamp == 5, "a touch keeps its phase, tap count and time")
    check(touch.windowLocation == CGPoint(x: 10, y: 20) && touch.previousWindowLocation == CGPoint(x: 10, y: 20), "a new touch's previous location is its location")
    touch._compatUpdate(with: .moved, windowLocation: CGPoint(x: 14, y: 20), timestamp: 6)
    check(touch.phase == .moved && touch.windowLocation.x == 14 && touch.previousWindowLocation.x == 10 && touch.timestamp == 6, "a move remembers the previous location")
    check(touch.type == .direct && touch.force == 0 && touch.estimatedProperties.isEmpty, "a finger has no pressure or estimates")
    check(touch.altitudeAngle == .pi / 2, "a finger stands upright")
    check(UITouch.Phase.cancelled.rawValue == 4 && UITouch.Phase.regionExited.rawValue == 7, "phases keep the SDK's values")
    check(UITouch.TouchType.indirectPointer.rawValue == 3 && UITouch.TouchType.stylus == .pencil, "touch types keep the SDK's values")
    check(UITouch.Properties.location.rawValue == 8, "touch properties keep the SDK's values")
    // Observed on Mac Catalyst 27.0: -[UITouch gestureRecognizers] of a new touch is nil.
    check(UITouch().gestureRecognizers == nil, "a touch no window has delivered has no recognizer list")

    let event = UIEvent._compatEvent(withTouches: [touch], timestamp: 6)
    check(event.allTouches == [touch] && event.timestamp == 6, "an event carries its touches and time")
    check(UIEvent().allTouches == nil, "QUIRK: an event made with init has no set of touches")
    check(UIEvent._compatEvent(withTouches: [], timestamp: 0).allTouches?.isEmpty == true, "a touch event without touches has an empty one")
    check(event.coalescedTouches(for: touch) == [touch], "coalesced touches are the touch alone")
    check(event.predictedTouches(for: touch)?.isEmpty == true, "no touches are predicted")

    // An unhandled touch goes up the chain to the first responder that handles it.
    let top = Catcher()
    let middle = Forwarder()
    let bottom = Forwarder()
    bottom.parent = middle
    middle.parent = top
    bottom.touchesBegan([touch], with: event)
    check(top.log == ["began 1"], "touchesBegan reaches the responder that handles it")
    bottom.touchesMoved([touch], with: event)
    bottom.touchesEnded([touch], with: event)
    bottom.touchesCancelled([touch], with: event)
    bottom.motionBegan(.motionShake, with: event)
    check(top.log == ["began 1"], "the end of the chain swallows the other messages")
}
