import Foundation
import UIKit

// Dynamics, motion effects, the accelerometer and event attribution. The
// values behaviours start with were read from the system's UIKit on Mac
// Catalyst 27.0. Catalyst moves nothing for a reference view in no window,
// so the motion checked at the end follows the documented iOS behaviour:
// gravity of magnitude 1 is 1000 points a second squared.

private final class PauseWatcher: NSObject, UIDynamicAnimatorDelegate, UICollisionBehaviorDelegate {
    var pauses = 0, resumes = 0, boundaryContacts: [String?] = []
    func dynamicAnimatorDidPause(_ animator: UIDynamicAnimator) { pauses += 1 }
    func dynamicAnimatorWillResume(_ animator: UIDynamicAnimator) { resumes += 1 }
    func collisionBehavior(_ behavior: UICollisionBehavior, beganContactFor item: any UIDynamicItem, withBoundaryIdentifier identifier: (any NSCopying)?, at p: CGPoint) {
        boundaryContacts.append(identifier as? String)
    }
}

private final class Reader: NSObject {
    var readings: [NSObject] = []
    @objc(accelerometer:didAccelerate:) func accelerometer(_ accelerometer: NSObject, didAccelerate acceleration: NSObject) { readings.append(acceleration) }
}

func runDynamicsTests() {
    let reference = UIView(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
    let a = UIView(frame: CGRect(x: 100, y: 100, width: 100, height: 100))
    let b = UIView(frame: CGRect(x: 300, y: 100, width: 50, height: 50))
    reference.addSubview(a)
    reference.addSubview(b)

    let gravity = UIGravityBehavior(items: [a])
    check(gravity.gravityDirection == CGVector(dx: 0, dy: 1) && gravity.magnitude == 1 && abs(gravity.angle - .pi / 2) < 1e-6, "gravity pulls down at 1")
    gravity.magnitude = 2
    check(abs(gravity.gravityDirection.dy - 2) < 1e-6 && abs(gravity.angle - .pi / 2) < 1e-6, "the magnitude keeps the angle")
    gravity.gravityDirection = CGVector(dx: 3, dy: 4)
    check(abs(gravity.magnitude - 5) < 1e-6 && abs(gravity.angle - atan2(4, 3)) < 1e-6, "the vector sets both")
    gravity.addItem(a)
    check(gravity.items.count == 1, "an item is added once")
    gravity.gravityDirection = CGVector(dx: 0, dy: 1)

    let push = UIPushBehavior(items: [a], mode: .instantaneous)
    check(push.mode == .instantaneous && push.active && push.magnitude == 0 && push.pushDirection == .zero && push.targetOffsetFromCenter(for: a) == .zero,
          "a push starts active with no strength")
    push.setTargetOffsetFromCenter(UIOffset(horizontal: 3, vertical: 4), for: a)
    check(push.targetOffsetFromCenter(for: a) == UIOffset(horizontal: 3, vertical: 4), "a push keeps its offsets")

    let anchored = UIAttachmentBehavior(item: a, attachedToAnchor: CGPoint(x: 150, y: 0))
    check(anchored.length == 0 && anchored.damping == 0 && anchored.frequency == 0 && anchored.frictionTorque == 0, "an attachment starts with nothing measured")
    check(anchored.attachmentRange.minimum == 0 && anchored.attachmentRange.maximum == 0 && anchored.anchorPoint == CGPoint(x: 150, y: 0), "and no range")
    check(anchored.attachedBehaviorType == .anchor && UIAttachmentBehavior(item: a, attachedTo: b).attachedBehaviorType == .items, "its kind follows its items")
    let slide = UIAttachmentBehavior.slidingAttachment(with: a, attachmentAnchor: .zero, axisOfTranslation: CGVector(dx: 1, dy: 0))
    check(slide.attachmentRange.minimum == -.infinity && slide.attachmentRange.maximum == .infinity, "a slide is unlimited")
    let rope = UIAttachmentBehavior.limitAttachment(with: a, offsetFromCenter: .zero, attachedTo: b, offsetFromCenter: .zero)
    check(abs(rope.length - hypot(175, 25)) < 1e-6, "a rope measures itself at once")
    let pin = UIAttachmentBehavior.pinAttachment(with: a, attachedTo: b, attachmentAnchor: CGPoint(x: 250, y: 150))
    check(pin.length == 0 && pin.anchorPoint == CGPoint(x: 250, y: 150) && type(of: pin) == UIAttachmentBehavior.self, "a pin keeps its anchor")

    let snap = UISnapBehavior(item: a, snapTo: CGPoint(x: 10, y: 20))
    check(snap.damping == 0.5 && snap.snapPoint == CGPoint(x: 10, y: 20), "a snap starts half damped")

    let properties = UIDynamicItemBehavior(items: [a])
    check(properties.elasticity == 0.2 && properties.friction == 0.2 && properties.density == 1, "item properties start bouncy and rough")
    check(properties.resistance == 0.1 && properties.angularResistance == 0.1 && properties.charge == 0 && !properties.isAnchored && properties.allowsRotation,
          "and slightly damped")
    properties.addLinearVelocity(CGPoint(x: 5, y: 0), for: a)
    check(properties.linearVelocity(for: a) == .zero, "speed outside an animator is dropped")

    let collision = UICollisionBehavior(items: [a, b])
    check(collision.collisionMode == .everything && !collision.translatesReferenceBoundsIntoBoundary && collision.boundaryIdentifiers == nil,
          "a collision starts with no boundaries")
    collision.addBoundary(withIdentifier: "line" as NSString, from: .zero, to: CGPoint(x: 10, y: 0))
    check(collision.boundary(withIdentifier: "line" as NSString)?.bounds == CGRect(x: 0, y: 0, width: 10, height: 0), "a line is a boundary")
    collision.addBoundary(withIdentifier: "line" as NSString, for: UIBezierPath(rect: CGRect(x: 0, y: 0, width: 5, height: 5)))
    check(collision.boundaryIdentifiers?.count == 1 && collision.boundary(withIdentifier: "line" as NSString)?.bounds.width == 5, "a boundary is replaced")
    collision.translatesReferenceBoundsIntoBoundary = true
    check(collision.boundaryIdentifiers?.count == 1, "the reference bounds are not listed")
    collision.removeAllBoundaries()
    check(collision.boundaryIdentifiers == nil && collision.translatesReferenceBoundsIntoBoundary, "removing every boundary keeps the reference bounds")

    let fields: [UIFieldBehavior] = [.dragField(), .radialGravityField(position: CGPoint(x: 1, y: 2)), .linearGravityField(direction: CGVector(dx: 0, dy: 1)),
                                     .noiseField(smoothness: 0.3, animationSpeed: 2), .springField(), .electricField()]
    check(fields.allSatisfy { $0.strength == 1 && $0.minimumRadius == 25.0 / 8192 && $0.region === UIRegion.infinite }, "fields start at strength 1 everywhere")
    check(fields.map(\.falloff) == [0, 2, 0, 0, -1, 1], "each kind has its fall-off")
    check(fields[1].position == CGPoint(x: 1, y: 2) && fields[2].direction == CGVector(dx: 0, dy: 1) && fields[3].smoothness == 0.3 && fields[3].animationSpeed == 2,
          "factories keep their values")

    let group = UIDynamicItemGroup(items: [a, b])
    check(group.center == CGPoint(x: 225, y: 150) && group.bounds == CGRect(x: 0, y: 0, width: 250, height: 100) && group.items.count == 2,
          "a group spans its items")
    check(group.transform == CGAffineTransform(a: 0, b: 0, c: 0, d: 0, tx: 0, ty: 0), "a group's transform reads zero")

    let animator = UIDynamicAnimator(referenceView: reference)
    check(!animator.isRunning && animator.elapsedTime == 0 && animator.behaviors.isEmpty && animator.referenceView === reference, "a new animator is idle")
    let parent = UIDynamicBehavior()
    parent.addChildBehavior(gravity)
    parent.addChildBehavior(gravity)
    check(parent.childBehaviors.count == 1 && gravity.dynamicAnimator == nil, "a child is added once")
    animator.addBehavior(parent)
    animator.addBehavior(parent)
    check(animator.behaviors.count == 1 && gravity.dynamicAnimator === animator && animator.isRunning, "adding a behaviour starts the animator")
    check(animator.items(in: reference.bounds).count == 1 && animator.items(in: CGRect(x: 0, y: 0, width: 10, height: 10)).isEmpty, "items are found by frame")
    animator.removeAllBehaviors()
    check(animator.behaviors.isEmpty && gravity.dynamicAnimator == nil && !animator.isRunning, "removing every behaviour stops it")

    // Motion, as documented for iOS.
    let watcher = PauseWatcher()
    let falling = UIView(frame: CGRect(x: 100, y: 0, width: 100, height: 100))
    reference.addSubview(falling)
    let world = UIDynamicAnimator(referenceView: reference)
    world.delegate = watcher
    let fall = UIGravityBehavior(items: [falling])
    var steps = 0
    fall.action = { steps += 1 }
    let floor = UICollisionBehavior(items: [falling])
    floor.translatesReferenceBoundsIntoBoundary = true
    floor.collisionDelegate = watcher
    world.addBehavior(fall)
    world.addBehavior(floor)
    RunLoop.main.run(until: Date().addingTimeInterval(0.3))
    check(falling.center.y > 50 && steps > 5 && world.elapsedTime > 0.2, "gravity pulls an item down")
    RunLoop.main.run(until: Date().addingTimeInterval(2.5))
    check(abs(falling.center.y - 750) < 1 && watcher.boundaryContacts.contains(nil), "the reference bounds stop it")
    check(watcher.pauses == 1 && !world.isRunning && watcher.resumes == 1, "the animator pauses once the item rests")

    let flung = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let kick = UIPushBehavior(items: [flung], mode: .instantaneous)
    kick.pushDirection = CGVector(dx: 1, dy: 0)
    let slow = UIDynamicItemBehavior(items: [flung])
    slow.resistance = 0
    let still = UIDynamicAnimator(referenceView: reference)
    still.addBehavior(kick)
    still.addBehavior(slow)
    RunLoop.main.run(until: Date().addingTimeInterval(0.2))
    check(!kick.active && abs(slow.linearVelocity(for: flung).x - 100) < 1 && flung.center.x > 55, "an instantaneous push gives speed once")
    slow.addLinearVelocity(CGPoint(x: 0, y: 50), for: flung)
    check(abs(slow.linearVelocity(for: flung).y - 50) < 1, "speed can be added in an animator")
    still.removeAllBehaviors()
}

private func pointValue(_ point: CGPoint) -> NSValue {
    var copy = point
    return NSValue(bytes: &copy, objCType: "{CGPoint=dd}")
}

private func point(of value: Any?) -> CGPoint? {
    guard let value = value as? NSValue, String(cString: value.objCType).hasPrefix("{CGPoint=") else { return nil }
    var result = CGPoint.zero
    value.getValue(&result, size: MemoryLayout<CGPoint>.size)
    return result
}

func runMotionTests() {
    // Mac Catalyst answers nil for every offset and nil for a copy; these
    // follow the documented iOS behaviour instead.
    let effect = UIInterpolatingMotionEffect(keyPath: "center.x", type: .tiltAlongHorizontalAxis)
    check(effect.keyPath == "center.x" && effect.type == .tiltAlongHorizontalAxis && effect.minimumRelativeValue == nil, "an effect keeps its key path")
    check(effect.keyPathsAndRelativeValues(forViewerOffset: .zero) == nil, "an effect with no values changes nothing")
    effect.minimumRelativeValue = -10
    effect.maximumRelativeValue = 10
    let right = effect.keyPathsAndRelativeValues(forViewerOffset: UIOffset(horizontal: 1, vertical: 0))
    let half = effect.keyPathsAndRelativeValues(forViewerOffset: UIOffset(horizontal: -0.5, vertical: 1))
    check((right?["center.x"] as? NSNumber)?.doubleValue == 10 && (half?["center.x"] as? NSNumber)?.doubleValue == -5, "values follow the tilt")
    let vertical = UIInterpolatingMotionEffect(keyPath: "center", type: .tiltAlongVerticalAxis)
    vertical.minimumRelativeValue = pointValue(CGPoint(x: -4, y: -2))
    vertical.maximumRelativeValue = pointValue(CGPoint(x: 4, y: 2))
    let up = vertical.keyPathsAndRelativeValues(forViewerOffset: UIOffset(horizontal: 0, vertical: 0.5))
    check(point(of: up?["center"]) == CGPoint(x: 2, y: 1), "points are interpolated")
    let copy = effect.copy() as? UIInterpolatingMotionEffect
    check(copy !== effect && copy?.keyPath == "center.x" && (copy?.maximumRelativeValue as? NSNumber) == 10, "a copy keeps the values")

    let group = UIMotionEffectGroup()
    check(group.motionEffects == nil && group.keyPathsAndRelativeValues(forViewerOffset: .zero) == nil, "a new group is empty")
    let other = UIInterpolatingMotionEffect(keyPath: "center.x", type: .tiltAlongVerticalAxis)
    other.minimumRelativeValue = 0
    other.maximumRelativeValue = 4
    group.motionEffects = [effect, other, vertical]
    let summed = group.keyPathsAndRelativeValues(forViewerOffset: UIOffset(horizontal: 1, vertical: 1))
    check((summed?["center.x"] as? NSNumber)?.doubleValue == 14 && summed?["center"] != nil, "a group adds its effects' values")
    check(UIMotionEffect().keyPathsAndRelativeValues(forViewerOffset: .zero) == nil, "the base effect changes nothing")

    let view = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    view.addMotionEffect(effect)
    view.addMotionEffect(effect)
    view.addMotionEffect(group)
    check(view.motionEffects.count == 2 && view.center == CGPoint(x: 5, y: 5), "an effect is added once and moves nothing")
    view.removeMotionEffect(effect)
    check(view.motionEffects.count == 1 && view.motionEffects[0] === group, "an effect is taken out")
    view.motionEffects = []
    check(view.motionEffects.isEmpty, "the list can be set")

    // The accelerometer is out of Swift's reach (its declarations are
    // obsoleted), so it is driven through the runtime.
    let accelerometerClass = NSClassFromString("UIAccelerometer") as AnyObject
    let accelerometer = accelerometerClass.perform(Selector(("sharedAccelerometer")))!.takeUnretainedValue() as! NSObject
    check(accelerometer === accelerometerClass.perform(Selector(("sharedAccelerometer")))!.takeUnretainedValue(), "one accelerometer")
    check((accelerometer.value(forKey: "updateInterval") as? Double) == 0, "no interval set")
    accelerometer.setValue(5.0, forKey: "updateInterval")
    check((accelerometer.value(forKey: "updateInterval") as? Double) == 5, "the interval keeps its value")
    accelerometer.setValue(0.05, forKey: "updateInterval")
    let reader = Reader()
    accelerometer.setValue(reader, forKey: "delegate")
    RunLoop.main.run(until: Date().addingTimeInterval(0.4))
    accelerometer.setValue(nil, forKey: "delegate")
    // Mac Catalyst never calls the delegate: there is no accelerometer.
    if let last = reader.readings.last {
        check(last.value(forKey: "x") as? Double == 0 && last.value(forKey: "y") as? Double == -1 && last.value(forKey: "z") as? Double == 0,
              "a still upright device feels gravity down its bottom edge")
        check((last.value(forKey: "timestamp") as? Double ?? 0) > 0, "readings are timed")
    }
    let plain = (NSClassFromString("UIAcceleration") as! NSObject.Type).init()
    check(plain.value(forKey: "x") as? Double == 0 && plain.value(forKey: "timestamp") as? Double == 0, "a plain reading is zero")

    let url = URL(string: "https://example.com/a")!
    let attribution = UIEventAttribution(sourceIdentifier: 7, destinationURL: url, sourceDescription: "Ad", purchaser: "Shop")
    check(attribution.sourceIdentifier == 7 && attribution.destinationURL == url && attribution.sourceDescription == "Ad" && attribution.purchaser == "Shop",
          "an attribution keeps its values")
    check(attribution.reportEndpoint == nil && (attribution.copy() as AnyObject) === attribution, "with no endpoint, copied as itself")
    let overlay = UIEventAttributionView()
    check(overlay.frame == .zero && !overlay.isUserInteractionEnabled && overlay.backgroundColor == nil, "the attribution view takes no touches")
}

private final class UpdateTarget: NSObject {
    var calls = 0
    @objc func update(_ link: UIUpdateLink, info: UIUpdateInfo) { calls += 1 }
}

func runUpdateLinkTests() {
    // Mac Catalyst has no update links; these follow the iOS documentation.
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    let link = UIUpdateLink(view: view)
    check(!link.isEnabled && link.currentUpdateInfo() == nil && !link.requiresContinuousUpdates, "a new link is off")
    var order: [String] = []
    var seen: UIUpdateInfo?
    link.addAction(to: .afterUpdateComplete) { _, _ in order.append("last") }
    link.addAction(to: .afterUpdateScheduled) { current, info in
        order.append("first")
        seen = info
        check(current.currentUpdateInfo() === info && UIUpdateInfo.current(for: view) === info, "the update is current while it runs")
    }
    link.addAction(to: .beforeLowLatencyEventDispatch) { _, _ in order.append("late") }
    let target = UpdateTarget()
    link.addAction(target: target, selector: #selector(UpdateTarget.update(_:info:)))
    link.isEnabled = true
    RunLoop.main.run(until: Date().addingTimeInterval(0.1))
    check(order.isEmpty, "a link of a view in no window does not run")
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    window.addSubview(view)
    RunLoop.main.run(until: Date().addingTimeInterval(0.2))
    link.isEnabled = false
    check(order.count >= 2 && Array(order.prefix(2)) == ["first", "last"] && !order.contains("late"), "actions run in phase order, low-latency ones skipped")
    check(target.calls > 0 && link.currentUpdateInfo() == nil && UIUpdateInfo.current(for: view) == nil, "messages are sent too")
    if let seen {
        check(seen.completionDeadlineTime > seen.modelTime && seen.estimatedPresentationTime > seen.completionDeadlineTime, "a frame's times follow each other")
        check(!seen.isLowLatencyEventDispatchConfirmed && !seen.isPerformingLowLatencyPhases && !seen.isImmediatePresentationExpected, "no low latency")
    }
    check(UIUpdateActionPhase.afterUpdateScheduled === UIUpdateActionPhase.afterUpdateScheduled, "each phase is one object")
    window.isHidden = true
}
