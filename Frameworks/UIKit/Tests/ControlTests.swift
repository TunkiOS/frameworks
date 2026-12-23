import Foundation
import UIKit

// UIControl's state, targets and actions, action objects and touch tracking,
// with UIAction. Expectations marked "observed" were read from the system's
// UIKit on Mac Catalyst 27.0 through the same calls.

final class ControlSink: NSObject {
    var log: [String] = []
    @objc func plain() { log.append("plain") }
    @objc func withSender(_ sender: Any) { log.append("sender") }
    @objc func withEvent(_ sender: Any, _ event: UIEvent?) { log.append(event == nil ? "event:nil" : "event") }
}

/// A control that records its tracking calls.
final class TrackingControl: UIControl {
    var calls: [String] = []
    var keepTracking = true
    override init(frame: CGRect) { super.init(frame: frame) }
    override init() { super.init() }
    required init?(coder: NSCoder) { fatalError("archives are not read") }
    override func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool { calls.append("begin"); return keepTracking }
    override func continueTracking(_ touch: UITouch, with event: UIEvent?) -> Bool { calls.append("continue"); return keepTracking }
    override func endTracking(_ touch: UITouch?, with event: UIEvent?) { calls.append("end") }
    override func cancelTracking(with event: UIEvent?) { calls.append("cancel") }
}

/// An action made the way the class factories make one.
func makeAction(_ title: String, image: UIImage?, identifier: UIAction.Identifier?, handler: @escaping (UIAction) -> Void) -> UIAction {
    let action = UIAction()
    action._compatConfigure(title: title, image: image, identifier: identifier, handler: handler)
    return action
}

func runControlTests() {
    runControlStateTests()
    runControlTargetTests()
    runControlActionObjectTests()
    runControlTrackingTests()
}

func runControlStateTests() {
    let control = UIControl(frame: CGRect(x: 0, y: 0, width: 100, height: 40))
    check(control.state == .normal && control.isEnabled && !control.isSelected && !control.isHighlighted, "a new control is normal")
    check(control.contentHorizontalAlignment == .center && control.contentVerticalAlignment == .center, "content is centered")
    control.isHighlighted = true
    control.isSelected = true
    check(control.state.rawValue == 5, "highlighted and selected")
    control.isEnabled = false
    // Observed: a disabled control stays highlighted, so its state is 7.
    check(control.state.rawValue == 7 && control.isHighlighted, "disabled keeps the highlight")
    control.contentHorizontalAlignment = .leading
    check(control.effectiveContentHorizontalAlignment == .left, "leading is left")
    control.contentHorizontalAlignment = .trailing
    check(control.effectiveContentHorizontalAlignment == .right, "trailing is right")
    check(!control.showsMenuAsPrimaryAction && !control.isContextMenuInteractionEnabled && control.toolTip == nil && !control.isSymbolAnimationEnabled, "menu and pointer defaults")
    check(control.toolTipInteraction == nil, "no tool tip interaction at first")
    control.toolTip = "hi"
    let tipInteraction = control.toolTipInteraction
    check(tipInteraction?.defaultToolTip == "hi" && tipInteraction?.view === control && control.interactions.count == 1, "a tool tip adds an interaction holding it")
    control.toolTip = ""
    check(control.toolTipInteraction === tipInteraction && control.toolTip == "" && control.interactions.count == 1, "the same interaction holds the next tip")
    tipInteraction?.defaultToolTip = "changed"
    check(control.toolTip == "changed", "the tip is read from the interaction")
    control.toolTip = nil
    check(control.toolTipInteraction == nil && control.interactions.isEmpty, "no tip removes the interaction")
    control.toolTip = "x"
    check(control.toolTipInteraction != nil && control.toolTipInteraction !== tipInteraction, "and the next tip makes a new one")
    control.removeInteraction(control.toolTipInteraction!)
    check(control.toolTipInteraction == nil && control.toolTip == nil, "removing the interaction takes the tip")
    let added = UIControl()
    added.addInteraction(UIToolTipInteraction(defaultToolTip: "mine"))
    check(added.toolTipInteraction == nil && added.toolTip == nil, "an interaction added by the program is not the control's")
    check(UIControl.Event.allEvents.rawValue == 0xFFFF_FFFF && UIControl.Event.allTouchEvents.rawValue == 0xFFF, "event masks")

    // Observed: a disabled control, and its subviews, are passed over by hit testing.
    let host = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    let button = UIControl(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
    let inner = UIView(frame: button.bounds)
    button.addSubview(inner)
    host.addSubview(button)
    check(host.hitTest(CGPoint(x: 5, y: 5), with: nil) === inner, "an enabled control's subview is hit")
    button.isEnabled = false
    check(host.hitTest(CGPoint(x: 5, y: 5), with: nil) === host, "a disabled control is passed over")
    check(button.hitTest(CGPoint(x: 5, y: 5), with: nil) == nil, "and finds nothing itself")
}

func runControlTargetTests() {
    let control = UIControl(frame: CGRect(x: 0, y: 0, width: 100, height: 40))
    let sink = ControlSink(), other = ControlSink()
    control.addTarget(sink, action: #selector(ControlSink.plain), for: .touchUpInside)
    control.addTarget(sink, action: #selector(ControlSink.withSender(_:)), for: [.touchUpInside, .valueChanged])
    control.addTarget(sink, action: #selector(ControlSink.plain), for: .touchUpInside)
    control.addTarget(other, action: #selector(ControlSink.withEvent(_:_:)), for: .touchUpInside)
    control.addTarget(nil, action: #selector(ControlSink.plain), for: .touchDown)
    check(control.allControlEvents.rawValue == 4161, "every event with a pair")
    check(control.allTargets.count == 3 && control.allTargets.contains(NSNull()), "targets, with NSNull for none")
    // Observed: a pair is listed when its events contain every requested event.
    check(control.actions(forTarget: sink, forControlEvent: .touchUpInside) == ["withSender:", "plain"], "pairs for touch up inside, the re-added one last")
    check(control.actions(forTarget: sink, forControlEvent: [.touchUpInside, .valueChanged]) == ["withSender:"], "pairs for both events")
    check(control.actions(forTarget: nil, forControlEvent: .touchDown) == ["plain"], "the pair with no target")
    check(control.actions(forTarget: sink, forControlEvent: .editingChanged) == nil, "nil when none")

    var seen: [String] = []
    control.__enumerateEventHandlers { action, target, selector, events, _ in
        seen.append("\(action == nil) \(target == nil) \(selector.map { NSStringFromSelector($0) } ?? "-") \(events.rawValue)")
    }
    check(seen == ["true false withSender: 4160", "true false plain 64", "true false withEvent:: 64", "true true plain 1"], "enumeration in the order of the last additions: \(seen)")

    control.sendActions(for: .touchUpInside)
    check(sink.log == ["sender", "plain"] && other.log == ["event:nil"], "actions go through the application: \(sink.log) \(other.log)")

    control.removeTarget(sink, action: nil, for: .touchUpInside)
    check(control.actions(forTarget: sink, forControlEvent: .valueChanged) == ["withSender:"], "removing keeps other events")
    check(control.allControlEvents.rawValue == 4161, "every event still has a pair")
    control.removeTarget(nil, action: nil, for: .allEvents)
    check(control.allControlEvents.rawValue == 0 && control.allTargets.isEmpty, "removing nil and nil empties the control")
}

func runControlActionObjectTests() {
    var log: [String] = []
    let control = UIControl(frame: CGRect(x: 0, y: 0, width: 100, height: 40))
    let first = makeAction("first", image: nil, identifier: nil) { action in
        log.append("first \((action.sender as AnyObject?) === control)")
    }
    check(first.identifier.rawValue.hasPrefix("com.apple.action.dynamic.") && first.identifier.rawValue.count == 61, "a generated identifier")
    check(first.title == "first" && first.attributes == [] && first.state == .off && first.sender == nil && first.discoverabilityTitle == nil, "action defaults")
    control.addAction(first, for: .touchUpInside)
    control.addAction(first, for: .valueChanged)
    var count = 0
    control.__enumerateEventHandlers { action, _, _, events, _ in count += 1; check(action === first && events.rawValue == 4160, "one entry with both events") }
    check(count == 1, "an action object added twice is one entry")
    check(control.allControlEvents.rawValue == 4160 && control.allTargets.isEmpty, "action objects count in the events but not the targets")
    control.sendActions(for: .valueChanged)
    check(log == ["first true"] && first.sender == nil, "the handler sees the control as sender, only while it runs")

    let replacement = makeAction("second", image: nil, identifier: first.identifier) { _ in log.append("second") }
    control.addAction(replacement, for: .touchDown)
    control.__enumerateEventHandlers { action, _, _, events, _ in check(action === replacement && events.rawValue == 4161, "the same identifier replaces and merges") }
    control.removeAction(identifiedBy: first.identifier, for: [.touchUpInside, .valueChanged])
    check(control.allControlEvents == .touchDown, "removing by identifier takes those events")
    control.removeAction(replacement, for: .touchDown)
    check(control.allControlEvents.rawValue == 0, "and the last one")

    let primary = makeAction("", image: nil, identifier: nil) { _ in log.append("primary") }
    let made = UIControl(frame: .zero, primaryAction: primary)
    check(made.allControlEvents == .primaryActionTriggered, "a primary action answers the primary action event")
    made.performPrimaryAction()
    check(log.last == "primary", "performPrimaryAction runs it")

    let copied = first.copy() as! UIAction
    check(copied !== first && copied.isEqual(first) && copied.hash == first.hash && copied.identifier == first.identifier, "a copy is equal, with the same identifier")
    copied.title = "changed"
    check(!copied.isEqual(first) && first.title == "first", "the copy is separate")
}

func runControlTrackingTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    let control = TrackingControl(frame: CGRect(x: 10, y: 10, width: 100, height: 40))
    window.addSubview(control)
    window.makeKeyAndVisible()
    var events: [UInt] = []
    for bit in 0..<9 {
        let event = UIControl.Event(rawValue: 1 << UInt(bit))
        control.addAction(makeAction("", image: nil, identifier: UIAction.Identifier("e\(bit)")) { _ in events.append(1 << UInt(bit)) }, for: event)
    }

    let finger = Finger(window, 20, 20, at: 1)
    check(control.isTracking && control.isTouchInside && control.isHighlighted, "a touch inside tracks and highlights")
    check(events == [1] && control.calls == ["begin"], "touch down: \(events)")
    finger.move(30, 20, at: 1.1)
    check(events == [1, 4], "drag inside")
    finger.move(200, 200, at: 1.2)
    check(events == [1, 4, 8, 32] && !control.isTouchInside && !control.isHighlighted, "drag outside and exit: \(events)")
    finger.move(20, 30, at: 1.3)
    check(events == [1, 4, 8, 32, 4, 16] && control.isHighlighted, "drag inside and enter: \(events)")
    finger.up(at: 1.4)
    check(events.last == 64 && !control.isTracking && !control.isHighlighted, "touch up inside")
    check(control.calls == ["begin", "continue", "continue", "continue", "end"], "the tracking calls: \(control.calls)")

    events = []
    control.calls = []
    let outside = Finger(window, 20, 20, at: 2)
    outside.move(250, 250, at: 2.1)
    outside.up(at: 2.2)
    check(events == [1, 8, 32, 128], "touch up outside: \(events)")

    events = []
    control.calls = []
    let cancelled = Finger(window, 20, 20, at: 3)
    cancelled.cancel(at: 3.1)
    check(events == [1, 256] && control.calls == ["begin", "cancel"] && !control.isTracking, "touch cancel")

    events = []
    control.calls = []
    control.keepTracking = false
    let refused = Finger(window, 20, 20, at: 4)
    check(!control.isTracking && !control.isHighlighted && events == [1], "a refused touch still sends touch down")
    refused.up(at: 4.1)
    check(events == [1] && control.calls == ["begin"], "and nothing after it")
    control.keepTracking = true

    events = []
    control.isEnabled = false
    let ignored = Finger(window, 20, 20, at: 5)
    ignored.up(at: 5.1)
    check(events.isEmpty, "a disabled control takes no touches")
}
