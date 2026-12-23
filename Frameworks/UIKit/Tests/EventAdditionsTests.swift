import Foundation
import UIKit

// The newer members of touches, events, responders and recognizers. Expected
// values were recorded from the system's UIKit on Mac Catalyst 27.0.

private final class RemoteTarget: UIView {
    var received = 0
    override func remoteControlReceived(with event: UIEvent?) { received += 1 }
}

func runEventAdditionsTests() {
    // Button numbers.
    let masks = (-3...66).map { UIEvent.ButtonMask.button($0).rawValue }
    check(masks[0...2].allSatisfy { $0 == 0 }, "a negative button number has no mask")
    check(masks[3] == 1 && masks[4] == 1 && masks[5] == 2 && masks[6] == 4, "button 0 and 1 are the primary button; 2 is the secondary")
    check(masks[65] == 1 << 61 && masks[66...].allSatisfy { $0 == 0 }, "button 62 is the last with a mask")

    // A responder that makes no Touch Bar has none.
    let touchBarSelector = NSSelectorFromString("touchBar")
    check(UIResponder().responds(to: touchBarSelector) && UIResponder().perform(touchBarSelector) == nil, "a plain responder has no Touch Bar")

    // Events and touches.
    let event = UIEvent()
    check(event.buttonMask.rawValue == 0 && event.modifierFlags.rawValue == 0, "a new event has no buttons or modifiers")
    check(event.touches(for: UITapGestureRecognizer()) == nil, "an event without touches has none for a recognizer")
    let touch = UITouch()
    check(touch.azimuthAngle(in: nil) == 0 && touch.azimuthUnitVector(in: nil) == CGVector(dx: 0, dy: 0), "a finger points nowhere")
    check(touch.preciseLocation(in: nil) == touch.location(in: nil) && touch.precisePreviousLocation(in: nil) == touch.previousLocation(in: nil), "precise locations are the locations")
    check(touch.estimationUpdateIndex == nil, "a touch with nothing estimated has no update index")

    // Responders.
    let target = RemoteTarget()
    let view = UIView()
    target.addSubview(view)
    view.remoteControlReceived(with: event)
    check(target.received == 1, "remote-control commands go up the responder chain")
    check(UIResponder().editingInteractionConfiguration == .default && UIView().editingInteractionConfiguration == .default, "responders take part in editing gestures")

    // Recognizers.
    let tap = UITapGestureRecognizer()
    check(tap.allowedTouchTypes == [0, 1, 2, 3].map { NSNumber(value: $0) }, "a recognizer takes every touch type")
    check(tap.allowedPressTypes.isEmpty && tap.requiresExclusiveTouchType, "no press types, one touch type at a time")
    check(tap.buttonMask.rawValue == 0 && tap.modifierFlags.rawValue == 0, "a new recognizer saw no buttons or modifiers")
    check(tap.buttonMaskRequired == .primary, "a tap needs the primary button")
    check(tap.shouldReceive(event), "a recognizer receives events")
    tap.allowedTouchTypes = [NSNumber(value: 2)]
    check(tap.allowedTouchTypes == [NSNumber(value: 2)], "the allowed touch types are kept")
    let pan = UIPanGestureRecognizer()
    check(pan.allowedScrollTypesMask.rawValue == 0, "a pan takes no scrolling by default")
    pan.allowedScrollTypesMask = .all
    check(pan.allowedScrollTypesMask.rawValue == 3, "the scroll types are kept")
    check(UILongPressGestureRecognizer().numberOfTapsRequired == 0, "a long press needs no taps first")
}
