import Foundation
import UIKit

// Buttons and segmented controls that a drag held over them works. The interactions and what their behavior answers were
// recorded on Mac Catalyst 27.0; what activation does follows Apple's documentation of spring loading, not an observation.

@MainActor private func springs(_ view: UIView) -> [UISpringLoadedInteraction] { view.interactions.compactMap { $0 as? UISpringLoadedInteraction } }

/// Holds a drag at a point for five seconds.
@MainActor private func hold(_ view: UIView, _ point: CGPoint, from time: TimeInterval) {
    for step in 0...50 { springs(view).first?._compatDrag(atLocation: point, time: time + Double(step) / 10) }
    springs(view).first?._compatDragEnded()
}

private final class Context: NSObject, UISpringLoadedInteractionContext {
    var state = UISpringLoadedInteractionEffectState.inactive
    var targetView: UIView?
    var targetItem: Any?
    var point = CGPoint.zero
    func location(in view: UIView?) -> CGPoint { point }
}

@MainActor func runControlSpringLoadingTests() {
    var pressed = 0
    let button = UIButton(frame: CGRect(x: 0, y: 0, width: 100, height: 40), primaryAction: UIAction { _ in pressed += 1 })
    check(!button.isSpringLoaded && springs(button).isEmpty, "a button does not spring open at first")
    button.isSpringLoaded = true
    button.isSpringLoaded = true
    check(button.isSpringLoaded && springs(button).count == 1, "turning it on twice adds one interaction")
    hold(button, CGPoint(x: 10, y: 10), from: 100)
    check(pressed == 1 && !button.isHighlighted, "a drag held over it presses it once: \(pressed)")
    pressed = 0
    var order: [String] = []
    button.addAction(UIAction { _ in order.append("up") }, for: .touchUpInside)
    button.addAction(UIAction { _ in order.append("primary") }, for: .primaryActionTriggered)
    button.sendActions(for: .touchUpInside)
    check(order == ["up", "primary"] && pressed == 1, "a button's touch up inside is its primary action too: \(order)")
    button.sendActions(for: .primaryActionTriggered)
    check(order == ["up", "primary", "primary"], "which goes out alone as well")
    pressed = 1
    button.isEnabled = false
    let context = Context()
    check(springs(button).first.map { $0.interactionBehavior.shouldAllow($0, with: context) } == true, "a disabled one lets the drag go on")
    hold(button, CGPoint(x: 10, y: 10), from: 200)
    check(pressed == 1, "and is not pressed")
    button.isSpringLoaded = false
    check(!button.isSpringLoaded && springs(button).isEmpty, "turning it off takes the interaction away")

    var changes = 0
    let control = UISegmentedControl(items: ["a", "b", "c"])
    control.frame = CGRect(x: 0, y: 0, width: 300, height: 32)
    control.addAction(UIAction { _ in changes += 1 }, for: .valueChanged)
    check(!control.isSpringLoaded && springs(control).isEmpty, "nor does a segmented control")
    control.isSpringLoaded = true
    context.point = CGPoint(x: 250, y: 10)
    guard let spring = springs(control).first else { return check(false, "an interaction of its own") }
    check(spring.interactionBehavior.shouldAllow(spring, with: context) && context.targetItem as? Int == 2, "the item is the segment's index")
    spring.interactionBehavior.interactionDidFinish?(spring)
    context.point = CGPoint(x: 350, y: 10)
    check(!spring.interactionBehavior.shouldAllow(spring, with: context), "there is none past the end")
    hold(control, CGPoint(x: 150, y: 10), from: 300)
    check(control.selectedSegmentIndex == 1 && changes == 1, "a drag held over a segment selects it: \(control.selectedSegmentIndex) \(changes)")
    control.setEnabled(false, forSegmentAt: 2)
    hold(control, CGPoint(x: 250, y: 10), from: 400)
    check(control.selectedSegmentIndex == 1 && changes == 1, "but not a disabled one")
    control.isSpringLoaded = false
    check(springs(control).isEmpty, "and it can be turned off")
}
