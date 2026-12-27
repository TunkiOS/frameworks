import Foundation
import UIKit

// Dynamic behaviors, animators and motion effects made with a plain `init`, and the descriptions of all of them, as the
// system's UIKit gives them on Mac Catalyst 27.0.

private final class OwnGravity: UIGravityBehavior {
    var setUps = 0
    override init(items: [any UIDynamicItem]) { super.init(items: items); setUps += 1 }
}
private final class OwnBehavior: UIDynamicBehavior {
    let gravity = UIGravityBehavior()
    override init() { super.init(); addChildBehavior(gravity) }
}
private final class OwnAnimator: UIViewPropertyAnimator {
    static var setUps = 0
    override init(duration: TimeInterval, timingParameters parameters: any UITimingCurveProvider) {
        super.init(duration: duration, timingParameters: parameters)
        Self.setUps += 1
    }
}

/// A description with its addresses written as "@".
private func plain(_ object: NSObject) -> String {
    object.description.replacingOccurrences(of: "0x[0-9a-f]+", with: "@", options: .regularExpression)
}

@MainActor func runMadeDynamicsTests() {
    let gravity = UIGravityBehavior(), push = UIPushBehavior(), collision = UICollisionBehavior(), item = UIDynamicItemBehavior()
    check(gravity.items.isEmpty && gravity.gravityDirection == CGVector(dx: 0, dy: 1) && gravity.magnitude == 1, "gravity over nothing pulls down")
    check(push.items.isEmpty && push.mode == .continuous && push.active && push.magnitude == 0, "a push of nothing is continuous and active")
    check(collision.items.isEmpty && collision.collisionMode == .everything && collision.boundaryIdentifiers == nil && !collision.translatesReferenceBoundsIntoBoundary, "a collision of nothing")
    check(item.items.isEmpty && item.density == 1 && item.allowsRotation && !item.isAnchored, "an item behavior of nothing")
    check(plainlyMade(OwnGravity.self).setUps == 1, "init calls the initializer a subclass overrides, once")
    check(OwnBehavior().childBehaviors.count == 1, "and a composite behavior's init adds its children")

    check(plain(gravity) == "<UIGravityBehavior: @> {0, 1} ", "gravity's description: \(gravity)")
    check(plain(push) == "<UIPushBehavior: @> {0.000000, 0.000000} - <0.000000,0.000000> ", "a push's: \(push)")
    check(plain(item) == "<UIDynamicItemBehavior: @> ", "an item behavior's")

    // A push keeps its angle and strength apart from the vector.
    func near(_ push: UIPushBehavior, _ dx: CGFloat, _ dy: CGFloat, _ magnitude: CGFloat, _ angle: CGFloat) -> Bool {
        abs(push.pushDirection.dx - dx) < 1e-3 && abs(push.pushDirection.dy - dy) < 1e-3 && abs(push.magnitude - magnitude) < 1e-3 && abs(push.angle - angle) < 1e-3
    }
    for push in [UIPushBehavior(), UIPushBehavior(items: [], mode: .continuous), UIPushBehavior(items: [], mode: .instantaneous)] {
        push.angle = .pi / 2
        check(near(push, 0, 0, 0, .pi / 2), "a push of no strength keeps its angle: \(push)")
        push.magnitude = 2
        check(near(push, 0, 2, 2, .pi / 2), "and pushes that way once it has some: \(push)")
        push.magnitude = 0
        push.magnitude = 3
        check(near(push, 0, 3, 3, .pi / 2), "also after it had none: \(push)")
        push.setAngle(9, magnitude: 2)
        check(near(push, -1.8223, 0.8242, 2, 9), "an angle of more than a turn stays: \(push)")
        push.setAngle(1, magnitude: -2)
        check(near(push, -1.0806, -1.6829, -2, 1), "a strength below zero pushes against the angle: \(push)")
        push.pushDirection = CGVector(dx: -3, dy: -4)
        check(near(push, -3, -4, 5, -2.2143), "the vector sets both: \(push)")
        push.pushDirection = .zero
        push.magnitude = 1
        check(near(push, 1, 0, 1, 0), "a vector of zero has the angle 0: \(push)")
    }
    let pushed = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100)), down = UIPushBehavior(items: [pushed], mode: .continuous), pusher = UIDynamicAnimator()
    down.angle = .pi / 2
    down.magnitude = 2
    pusher.addBehavior(down)
    let pushLimit = Date(timeIntervalSinceNow: 5)
    while pushed.center.y < 51, pushLimit.timeIntervalSinceNow > 0 { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05)) }
    check(pushed.center.y > 50 && abs(pushed.center.x - 50) < 0.5, "an item is pushed down, not aside: \(pushed.center)")
    pusher.removeAllBehaviors()
    check(plain(collision) == "<UICollisionBehavior: @> (All) ((null)) ", "a collision's")
    collision.collisionMode = .items
    check(plain(collision) == "<UICollisionBehavior: @> (Items) ((null)) ", "with its mode")
    collision.collisionMode = .boundaries
    collision.translatesReferenceBoundsIntoBoundary = true
    check(plain(collision) == "<UICollisionBehavior: @> (Boundaries) (Reference Bounds) ", "and the reference bounds")
    let one = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 10)), two = UIView(frame: CGRect(x: 20, y: 0, width: 10, height: 10))
    gravity.addItem(one)
    gravity.addItem(two)
    let lined = UICollisionBehavior()
    lined.addBoundary(withIdentifier: "a" as NSString, from: .zero, to: CGPoint(x: 3, y: 3))
    let line = plain(lined).filter { !$0.isWhitespace }
    check(line == "<UICollisionBehavior:@>(All)({a=(\"NSPoint:{0,0}\",\"NSPoint:{3,3}\");})", "a boundary along a line is described by its ends: \(lined)")
    lined.addBoundary(withIdentifier: "a" as NSString, for: UIBezierPath(rect: CGRect(x: 0, y: 0, width: 2, height: 2)))
    check(plain(lined).contains("<UIBezierPath: @"), "and one along a path by the path")
    check(plain(gravity) == "<UIGravityBehavior: @> {0, 1} (2 items: [UIView:@, UIView:@])", "items are counted and listed")
    check(plain(UISnapBehavior(item: one, snapTo: CGPoint(x: 1, y: 2))).hasSuffix("> <--> {1, 2}"), "a snap gives its point")
    check(plain(UIAttachmentBehavior(item: one, attachedToAnchor: CGPoint(x: 3, y: 4))).hasSuffix("> <- D -> {3, 4}"), "an attachment its anchor")
    check(plain(UIAttachmentBehavior(item: one, attachedTo: two)).contains("> <- D -> <UIView: @"), "or its other item")

    // An animator without a reference view still moves the items.
    let animator = UIDynamicAnimator()
    check(animator.referenceView == nil && !animator.isRunning && animator.behaviors.isEmpty, "an animator of no view")
    check(animator.description.hasSuffix("> Stopped (0.000000s) in <(null): 0x0> {{inf, inf}, {0, 0}}"), "says so: \(animator)")
    let start = one.center.y
    animator.addBehavior(gravity)
    check(animator.isRunning && !animator.description.contains("Stopped"), "and starts with a behavior")
    let limit = Date(timeIntervalSinceNow: 5)
    while one.center.y <= start, limit.timeIntervalSinceNow > 0 { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05)) }
    check(one.center.y > start, "gravity made with init moves an item")
    animator.removeAllBehaviors()
    let reference = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    check(plain(UIDynamicAnimator(referenceView: reference)) == "<UIDynamicAnimator: @> Stopped (0.000000s) in <UIView: @> {{0, 0}, {300, 300}}", "a reference view is described")

    // Groups.
    let group = plainlyMade(UIDynamicItemGroup.self), empty = UIDynamicItemGroup(items: [])
    check(group.value(forKey: "items") == nil && empty.items.isEmpty, "a group made with init has no list of items")
    for group in [group, empty] {
        check(group.center == .zero && group.bounds == .zero, "a group of nothing is at zero")
        group.center = CGPoint(x: 3, y: 3)
        check(group.center == CGPoint(x: 3, y: 3), "and stays where it is put")
    }

    // Motion.
    let motion = UIInterpolatingMotionEffect()
    check(motion.keyPath == "" && motion.type == .tiltAlongHorizontalAxis && motion.minimumRelativeValue == nil && motion.maximumRelativeValue == nil, "a motion effect of no key path")
    (motion.minimumRelativeValue, motion.maximumRelativeValue) = (-1, 1)
    check(motion.keyPathsAndRelativeValues(forViewerOffset: UIOffset(horizontal: 1, vertical: 0)) == nil, "changes nothing")
    // The system answers nil for these on Mac Catalyst, where nothing tilts; these follow iOS's documentation.
    let sliding = UIInterpolatingMotionEffect(keyPath: "center.x", type: .tiltAlongVerticalAxis)
    (sliding.minimumRelativeValue, sliding.maximumRelativeValue) = (-5, 5)
    let effects = UIMotionEffectGroup()
    effects.motionEffects = [sliding, motion]
    let archived = try! NSKeyedArchiver.archivedData(withRootObject: effects, requiringSecureCoding: false)
    let unarchiver = try! NSKeyedUnarchiver(forReadingFrom: archived)
    unarchiver.requiresSecureCoding = false
    for read in [effects.copy() as? UIMotionEffectGroup, unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? UIMotionEffectGroup] {
        let first = read?.motionEffects?.first as? UIInterpolatingMotionEffect
        check(read !== effects && read?.motionEffects?.count == 2 && first?.keyPath == "center.x" && first?.type == .tiltAlongVerticalAxis
              && first?.minimumRelativeValue as? Int == -5 && first?.maximumRelativeValue as? Int == 5, "a group of motion effects is copied and read back with its effects")
    }

    // Property animators.
    let made = UIViewPropertyAnimator()
    check(made.duration == 0.2 && made.isInterruptible && made.isUserInteractionEnabled && made.scrubsLinearly && made.state == .inactive, "a property animator of the default duration")
    check(made.timingParameters?.cubicTimingParameters?.controlPoint1 == UICubicTimingParameters().controlPoint1, "and curve")
    check((made.copy() as! UIViewPropertyAnimator).duration == 0.2, "keeps them in a copy")
    OwnAnimator.setUps = 0
    _ = plainlyMade(OwnAnimator.self)
    check(OwnAnimator.setUps == 1, "init calls the designated initializer of a subclass, once")
    var descriptions = [plain(made)]
    made.addAnimations { one.alpha = 0 }
    made.startAnimation()
    descriptions.append(plain(made))
    made.isReversed = true
    made.pauseAnimation()
    descriptions.append(plain(made))
    made.stopAnimation(false)
    descriptions.append(plain(made))
    check(!made.isReversed, "stopping turns a reversed animator forward")
    made.finishAnimation(at: .current)
    made.isInterruptible = false
    descriptions.append(plain(made))
    check(descriptions == ["[inactive] interruptible", "[active] running interruptible", "[active] reversed interruptible", "[stopped] interruptible", "[inactive]"]
        .map { "<UIViewPropertyAnimator(@) \($0)>" }, "an animator's descriptions: \(descriptions)")
}
