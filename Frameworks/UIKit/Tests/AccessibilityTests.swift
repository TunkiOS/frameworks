import Foundation
import UIKit

// Accessibility and feedback, checked against the system's Mac Catalyst
// UIKit (macOS 27.0) with no assistive technology running and the
// accessibility settings as they are by default.

private final class AccessibilityTarget: NSObject {
    var hits = 0
    @objc func performAction() -> Bool { hits += 1; return true }
}

func runAccessibilityTests() {
    let outer = UIView(frame: CGRect(x: 7, y: 9, width: 300, height: 300))
    let container = UIView(frame: CGRect(x: 10, y: 20, width: 100, height: 100))
    outer.addSubview(container)

    let element = UIAccessibilityElement(accessibilityContainer: container)
    check(element.isAccessibilityElement && element.accessibilityLabel == nil && element.accessibilityTraits == .none,
          "a new element is an element with no label or traits")
    check(element.accessibilityFrame == .zero && element.accessibilityFrameInContainerSpace.isNull, "it has no frames")
    check(element.accessibilityContainer === container && element.next === container, "its container is its next responder")
    element.accessibilityFrameInContainerSpace = CGRect(x: 5, y: 5, width: 10, height: 10)
    check(element.accessibilityFrame == .zero, "a container frame in no window gives no screen frame")
    element.accessibilityFrame = CGRect(x: 1, y: 2, width: 3, height: 4)
    check(element.accessibilityFrame == CGRect(x: 1, y: 2, width: 3, height: 4) && element.accessibilityFrameInContainerSpace.isNull,
          "setting the screen frame clears the container frame")
    element.accessibilityLabel = "Label"
    element.accessibilityTraits = [.button, .selected]
    check(element.accessibilityLabel == "Label" && element.accessibilityTraits == [.button, .selected], "an element keeps its values")

    let target = AccessibilityTarget()
    let action = UIAccessibilityCustomAction(name: "Go", target: target, selector: #selector(AccessibilityTarget.performAction))
    check(action.name == "Go" && action.attributedName.string == "Go" && action.target === target, "an action keeps its name and target")
    check(action.selector == #selector(AccessibilityTarget.performAction) && action.image == nil && action.actionHandler == nil && action.category == nil,
          "and its selector, with no image, handler or category")
    action.attributedName = NSAttributedString(string: "Styled", attributes: [.kern: 2])
    check(action.name == "Styled", "the attributed name sets the name")
    action.name = "Plain"
    check(action.attributedName.length == 5 && action.attributedName.attributes(at: 0, effectiveRange: nil).isEmpty,
          "the name sets a plain attributed name")
    let handled = UIAccessibilityCustomAction(name: "H") { _ in true }
    check(handled.target == nil && handled.actionHandler != nil, "an action with a block has no target")

    let rotor = UIAccessibilityCustomRotor(name: "R") { _ in nil }
    check(rotor.name == "R" && rotor.attributedName.string == "R" && rotor.systemRotorType == .none, "a named rotor has no system kind")
    let headings = UIAccessibilityCustomRotor(systemType: .heading) { _ in nil }
    check(headings.name == "" && headings.systemRotorType == .heading, "a system rotor has an empty name")
    let predicate = UIAccessibilityCustomRotorSearchPredicate()
    check(predicate.searchDirection == .previous && predicate.value(forKey: "currentItem") == nil, "a new predicate searches back from nothing")
    let result = UIAccessibilityCustomRotorItemResult(targetElement: element, targetRange: nil)
    check(result.targetElement === element && result.targetRange == nil, "a result keeps its element")

    let location = UIAccessibilityLocationDescriptor(name: "L", view: container)
    check(location.name == "L" && location.point == .zero && location.view === container && location.attributedName.string == "L",
          "a descriptor for a view is at its origin")
    check(UIAccessibilityLocationDescriptor(name: "L", point: CGPoint(x: 3, y: 4), in: container).point == CGPoint(x: 3, y: 4),
          "a descriptor keeps its point")

    let object = NSObject()
    check(!object.accessibilityActivate() && !object.accessibilityPerformEscape() && !object.accessibilityPerformMagicTap(),
          "the default actions decline")
    check(!object.accessibilityScroll(.down) && !object.accessibilityZoomIn(at: .zero) && !object.accessibilityZoomOut(at: .zero),
          "and so do scrolling and zooming")
    check(!object.accessibilityElementIsFocused() && object.accessibilityAssistiveTechnologyFocusedIdentifiers() == nil, "nothing is focused")
    check(object.accessibilityHitTest(.zero, event: nil) == nil && container.accessibilityHitTest(CGPoint(x: 5, y: 5), event: nil) == nil,
          "a hit test finds nothing")
    object.accessibilityElements = ["a", element]
    check(object.accessibilityElementCount() == 0 && object.accessibilityElement(at: 1) == nil && object.index(ofAccessibilityElement: element) == NSNotFound,
          "the container methods count no elements, a list set or not")
    var blockCalls = 0
    object.accessibilityIncrementBlock = { blockCalls += 1 }
    object.accessibilityIncrement()
    object.accessibilityDecrement()
    check(blockCalls == 0, "the default increment does not run the block")

    check(!UIAccessibility.isVoiceOverRunning && !UIAccessibility.isReduceMotionEnabled && !UIAccessibility.isSwitchControlRunning,
          "no assistive technology runs and motion is not reduced")
    check(UIAccessibility.hearingDevicePairedEar == [] && UIAccessibility.focusedElement(using: nil) == nil, "no hearing device or focus")
    check(UIAccessibility.convertToScreenCoordinates(CGRect(x: 1, y: 1, width: 2, height: 2), in: container) == CGRect(x: 1, y: 1, width: 2, height: 2),
          "a rectangle in a view in no window is left as it is")
    let path = UIBezierPath(rect: CGRect(x: 0, y: 0, width: 2, height: 2))
    let converted = UIAccessibility.convertToScreenCoordinates(path, in: container)
    check(converted === path, "a path in a view in no window is given back")
    check(UIAccessibility.guidedAccessRestrictionState(forIdentifier: "x") == .allow, "every restriction allows")
    UIAccessibility.post(notification: .announcement, argument: "hello")
    UIAccessibility.post(notification: .screenChanged, argument: nil)

    var guided: Bool?
    var configured: (Bool, NSError?)?
    UIAccessibility.requestGuidedAccessSession(enabled: true) { guided = $0 }
    UIAccessibility.configureForGuidedAccess(features: [.zoom], enabled: true) { configured = ($0, $1 as NSError?) }
    check(guided == nil && configured == nil, "the guided access handlers are called later")
    RunLoop.main.run(until: Date().addingTimeInterval(0.2))
    check(guided == false, "a guided access session is refused")
    check(configured?.0 == false && configured?.1?.domain == UIAccessibility.guidedAccessErrorDomain && configured?.1?.code == 0,
          "configuring features fails with a permission error")

    let view = UIView()
    let impact = UIImpactFeedbackGenerator(style: .heavy, view: view)
    check(view.interactions.count == 1 && impact.view === view, "a generator made for a view is added to it")
    impact.prepare()
    impact.impactOccurred()
    impact.impactOccurred(intensity: 0.5)
    check(UISelectionFeedbackGenerator().view == nil, "a plain generator is in no view")
    let notifier = UINotificationFeedbackGenerator(view: view)
    notifier.notificationOccurred(.success)
    check(type(of: notifier) == UINotificationFeedbackGenerator.self && view.interactions.count == 2, "the factory makes the class it is sent to")
    view.removeInteraction(impact)
    check(impact.view == nil, "a generator taken out has no view")
    UICanvasFeedbackGenerator(view: view).alignmentOccurred(at: .zero)
}
