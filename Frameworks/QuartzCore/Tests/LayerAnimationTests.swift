import CoreGraphics
import Foundation
import QuartzCore

// Animations running on layers: adding, finding and removing them, the
// layer's own timing as CAMediaTiming, and the presentation layer at
// chosen times. Times are in the layer's own time, which for a layer
// with no superlayer and the default timing is the media time.

private func near(_ a: Double, _ b: Double, _ tolerance: Double = 1e-6) -> Bool { abs(a - b) <= tolerance }

private func box(_ numbers: [Double], _ type: String) -> NSValue {
    var copy = numbers
    return type.withCString { NSValue(bytes: &copy, objCType: $0) }
}

private func point(_ x: Double, _ y: Double) -> NSValue { box([x, y], "{CGPoint=dd}") }

private func fade(from: Float, to: Float, duration: Double, begin: Double) -> CABasicAnimation {
    let animation = CABasicAnimation(keyPath: "opacity")
    animation.fromValue = from
    animation.toValue = to
    animation.duration = duration
    animation.beginTime = begin
    return animation
}

func runLayerAnimationTests() {
    // The layer adopts CAMediaTiming, with a fill mode.
    let layer = CALayer()
    check((layer as CAMediaTiming).speed == 1, "a layer is a CAMediaTiming")
    check(layer.fillMode == .removed, "the fill mode starts as removed")
    layer.fillMode = .both
    check(layer.fillMode == .both, "the fill mode reads back")
    check(layer.presentation()?.fillMode == .both, "a presentation layer copies the fill mode")

    // Adding, finding and removing.
    let host = CALayer()
    check(host.animationKeys() == nil, "no keys before any animation")
    let first = fade(from: 0, to: 1, duration: 1, begin: 10)
    host.add(first, forKey: "a")
    check(host.animation(forKey: "a") != nil, "an added animation is found by its key")
    check(host.animation(forKey: "a") !== first, "the layer keeps a copy")
    first.duration = 99
    check(host.animation(forKey: "a")?.duration == 1, "changing the original later changes nothing")
    host.add(fade(from: 1, to: 0, duration: 2, begin: 10), forKey: "b")
    check(host.animationKeys() == ["a", "b"], "keys come in the order added")
    host.add(fade(from: 1, to: 0, duration: 3, begin: 10), forKey: "a")
    check(host.animationKeys() == ["b", "a"], "an animation under an existing key replaces it, and goes last")
    check(host.animation(forKey: "a")?.duration == 3, "the replacement is the one found")
    host.add(fade(from: 1, to: 0, duration: 1, begin: 10), forKey: nil)
    check(host.animationKeys() == ["b", "a"], "an animation with no key runs but is not listed")
    host.removeAnimation(forKey: "b")
    check(host.animationKeys() == ["a"], "removing a key stops that animation")
    host.removeAnimation(forKey: "absent")
    host.removeAllAnimations()
    check(host.animationKeys() == nil && host.animation(forKey: "a") == nil, "removing all leaves none")

    // An animation with no begin time starts now, in the layer's time.
    let started = CALayer()
    let before = CACurrentMediaTime()
    started.add(CABasicAnimation(keyPath: "opacity"), forKey: "now")
    let after = CACurrentMediaTime()
    let begin = started.animation(forKey: "now")?.beginTime ?? -1
    check(begin >= before && begin <= after, "a zero begin time becomes the time it was added")
    let later = CALayer()
    later.beginTime = 5
    later.speed = 2
    later.add(CABasicAnimation(keyPath: "opacity"), forKey: "now")
    check((later.animation(forKey: "now")?.beginTime ?? 0) != 0, "an animation on a layer with its own timing is given a time too")

    // The presentation layer shows the animation at a time; the model keeps its value.
    let fading = CALayer()
    fading.opacity = 0.9
    fading.add(fade(from: 0, to: 1, duration: 1, begin: 10), forKey: "fade")
    check(near(Double(fading._compatPresentationLayer(atTime: 10.5)?.opacity ?? -1), 0.5), "halfway through, the presentation is halfway")
    check(near(Double(fading._compatPresentationLayer(atTime: 10)?.opacity ?? -1), 0), "at the begin time it is the from value")
    check(near(Double(fading._compatPresentationLayer(atTime: 9)?.opacity ?? -1), 0.9), "before the begin time it is the model's value")
    check(near(Double(fading._compatPresentationLayer(atTime: 11.5)?.opacity ?? -1), 0.9), "after the end it is the model's value")
    check(near(Double(fading.opacity), 0.9), "the model layer is untouched")
    check(fading._compatPresentationLayer(atTime: 10.5)?.animationKeys() == nil, "a presentation layer runs no animations of its own")
    check(fading._compatPresentationLayer(atTime: 10.5)?.model() === fading, "and its model is the layer")

    // The fill mode of the animation holds the ends.
    let filled = CALayer()
    filled.opacity = 0.9
    let held = fade(from: 0.1, to: 0.3, duration: 1, begin: 10)
    held.fillMode = .both
    filled.add(held, forKey: "held")
    check(near(Double(filled._compatPresentationLayer(atTime: 5)?.opacity ?? -1), 0.1), "a backwards fill shows the from value before it begins")
    check(near(Double(filled._compatPresentationLayer(atTime: 20)?.opacity ?? -1), 0.3), "a forwards fill keeps the to value after it ends")

    // Animations of structures, by whole value and by part.
    let moving = CALayer()
    moving.position = CGPoint(x: 100, y: 50)
    let slide = CABasicAnimation(keyPath: "position")
    slide.fromValue = point(0, 0)
    slide.toValue = point(100, 40)
    slide.duration = 2
    slide.beginTime = 1
    moving.add(slide, forKey: "slide")
    let mid = moving._compatPresentationLayer(atTime: 2)?.position ?? .zero
    check(near(Double(mid.x), 50) && near(Double(mid.y), 20), "a point animation mixes both numbers")
    let partial = CALayer()
    partial.position = CGPoint(x: 100, y: 50)
    let along = CABasicAnimation(keyPath: "position.x")
    along.fromValue = 0.0
    along.toValue = 100.0
    along.duration = 1
    along.beginTime = 1
    partial.add(along, forKey: "x")
    let half = partial._compatPresentationLayer(atTime: 1.5)?.position ?? .zero
    check(near(Double(half.x), 50) && near(Double(half.y), 50), "a part of a point moves alone")

    // An additive animation changes the model's value.
    let nudged = CALayer()
    nudged.position = CGPoint(x: 100, y: 50)
    let nudge = CABasicAnimation(keyPath: "position.x")
    nudge.fromValue = -10.0
    nudge.toValue = 0.0
    nudge.isAdditive = true
    nudge.duration = 1
    nudge.beginTime = 1
    nudged.add(nudge, forKey: "nudge")
    check(near(Double(nudged._compatPresentationLayer(atTime: 1)?.position.x ?? 0), 90), "an additive animation starts from the model less the change")
    check(near(Double(nudged._compatPresentationLayer(atTime: 1.5)?.position.x ?? 0), 95), "and ends at the model's value")

    // Key paths into the transform.
    let turning = CALayer()
    turning.setValue(0.5, forKeyPath: "transform.rotation.z")
    check(near((turning.value(forKeyPath: "transform.rotation.z") as? Double) ?? 9, 0.5), "the rotation about z reads back")
    turning.setValue(3.0, forKeyPath: "transform.scale.x")
    check(near((turning.value(forKeyPath: "transform.scale.x") as? Double) ?? 9, 3), "a scale along x reads back")
    check(near((turning.value(forKeyPath: "transform.rotation.z") as? Double) ?? 9, 0.5), "and leaves the rotation as it was")
    turning.setValue(7.0, forKeyPath: "transform.translation.y")
    check(near(Double(turning.transform.m42), 7), "a translation sets the matrix entry")
    turning.setValue(1.25, forKeyPath: "transform.rotation.z")
    check(near(Double(turning.transform.m42), 7) && near((turning.value(forKeyPath: "transform.rotation.z") as? Double) ?? 9, 1.25), "turning keeps the translation")
    let all = CALayer()
    all.setValue(2.0, forKeyPath: "transform.scale")
    check(near(Double(all.transform.m11), 2) && near(Double(all.transform.m22), 2) && near(Double(all.transform.m33), 2), "a bare scale sets every axis")

    let spinning = CALayer()
    let spin = CABasicAnimation(keyPath: "transform.rotation.z")
    spin.fromValue = 0.0
    spin.toValue = Double.pi
    spin.duration = 2
    spin.beginTime = 1
    spinning.add(spin, forKey: "spin")
    check(near((spinning._compatPresentationLayer(atTime: 2)?.value(forKeyPath: "transform.rotation.z") as? Double) ?? 9, Double.pi / 2), "a rotation animation turns the presented transform")
    check(near((spinning.value(forKeyPath: "transform.rotation.z") as? Double) ?? 9, 0), "the model's transform stays")

    // A group runs each of its animations; later animations on the same key win.
    let grouped = CALayer()
    let group = CAAnimationGroup()
    group.duration = 1
    group.beginTime = 10
    let a = CABasicAnimation(keyPath: "opacity")
    a.fromValue = 0.0
    a.toValue = 1.0
    let b = CABasicAnimation(keyPath: "position.x")
    b.fromValue = 0.0
    b.toValue = 10.0
    group.animations = [a, b]
    grouped.add(group, forKey: "group")
    let groupPresented = grouped._compatPresentationLayer(atTime: 10.5)
    check(near(Double(groupPresented?.opacity ?? -1), 0.5) && near(Double(groupPresented?.position.x ?? -1), 5), "a group changes what each child animates")
    let stacked = CALayer()
    stacked.add(fade(from: 0, to: 1, duration: 1, begin: 10), forKey: "one")
    stacked.add(fade(from: 1, to: 0, duration: 1, begin: 10), forKey: "two")
    check(near(Double(stacked._compatPresentationLayer(atTime: 10.25)?.opacity ?? -1), 0.75), "the animation added last is the one shown")

    // Presenting is not a change: nothing is asked for an action.
    let watched = Recorder()
    let observed = CALayer()
    observed.delegate = watched
    observed.add(fade(from: 0, to: 1, duration: 1, begin: 10), forKey: "fade")
    watched.asked = []
    _ = observed._compatPresentationLayer(atTime: 10.5)
    check(watched.asked.isEmpty, "making a presentation layer asks for no actions")

    // Finished animations are removed unless they are told to stay.
    let ending = CALayer()
    ending.add(fade(from: 0, to: 1, duration: 1, begin: 10), forKey: "ends")
    let stays = fade(from: 0, to: 1, duration: 1, begin: 10)
    stays.isRemovedOnCompletion = false
    stays.fillMode = .forwards
    ending.add(stays, forKey: "stays")
    ending.add(fade(from: 0, to: 1, duration: 5, begin: 10), forKey: "longer")
    check(ending._compatRemoveFinishedAnimations(atTime: 10.5) == 0, "nothing ends before its time")
    check(ending._compatRemoveFinishedAnimations(atTime: 11.5) == 1, "one animation has ended and is removed")
    check(ending.animationKeys() == ["stays", "longer"], "the others stay")
    let repeating = CALayer()
    let forever = fade(from: 0, to: 1, duration: 1, begin: 10)
    forever.repeatCount = .infinity
    repeating.add(forever, forKey: "forever")
    check(repeating._compatRemoveFinishedAnimations(atTime: 1000) == 0, "an animation that never ends is never removed")
}

/// A delegate that records the calls it gets.
final class AnimationLog: NSObject, CAAnimationDelegate {
    var events: [String] = []
    func animationDidStart(_ anim: CAAnimation) { events.append("start") }
    func animationDidStop(_ anim: CAAnimation, finished flag: Bool) { events.append("stop \(flag)") }
}

func runAnimationLifecycleTests() {
    // Delegates hear of a start and a stop as the layer's time passes the animation's.
    let layer = CALayer()
    let log = AnimationLog()
    let animation = fade(from: 0, to: 1, duration: 1, begin: 10)
    animation.delegate = log
    layer.add(animation, forKey: "fade")
    layer._compatRunAnimationEvents(atTime: 9)
    check(log.events.isEmpty, "nothing is heard before the begin time")
    layer._compatRunAnimationEvents(atTime: 10.5)
    check(log.events == ["start"], "the delegate hears the start once it has begun")
    layer._compatRunAnimationEvents(atTime: 10.6)
    check(log.events == ["start"], "and only once")
    check(layer.animationKeys() == ["fade"], "a running animation stays")
    layer._compatRunAnimationEvents(atTime: 11)
    check(log.events == ["start", "stop true"], "at its end the delegate hears it finished")
    check(layer.animationKeys() == nil, "an animation removed on completion is gone")
    layer._compatRunAnimationEvents(atTime: 12)
    check(log.events == ["start", "stop true"], "nothing is heard again")

    // An animation that stays after it ends is told once and kept.
    let kept = fade(from: 0, to: 1, duration: 1, begin: 10)
    let keptLog = AnimationLog()
    kept.delegate = keptLog
    kept.isRemovedOnCompletion = false
    kept.fillMode = .forwards
    layer.add(kept, forKey: "kept")
    layer._compatRunAnimationEvents(atTime: 20)
    check(keptLog.events == ["start", "stop true"], "one checked after its end hears both")
    check(layer.animationKeys() == ["kept"], "an animation set to stay is kept")
    layer.removeAllAnimations()
    check(keptLog.events == ["start", "stop true"], "removing one that has stopped says nothing more")

    // Removing one that is running says it was cut short; one that never began says nothing.
    let cut = fade(from: 0, to: 1, duration: 5, begin: 10)
    let cutLog = AnimationLog()
    cut.delegate = cutLog
    layer.add(cut, forKey: "cut")
    layer._compatRunAnimationEvents(atTime: 11)
    layer.removeAnimation(forKey: "cut")
    check(cutLog.events == ["start", "stop false"], "removing a running animation says it did not finish")
    let early = fade(from: 0, to: 1, duration: 5, begin: 10)
    let earlyLog = AnimationLog()
    early.delegate = earlyLog
    layer.add(early, forKey: "early")
    layer.removeAnimation(forKey: "early")
    check(earlyLog.events.isEmpty, "removing one that never began says nothing")
    let replaced = fade(from: 0, to: 1, duration: 5, begin: 10)
    let replacedLog = AnimationLog()
    replaced.delegate = replacedLog
    layer.add(replaced, forKey: "same")
    layer._compatRunAnimationEvents(atTime: 11)
    layer.add(fade(from: 0, to: 1, duration: 5, begin: 10), forKey: "same")
    check(replacedLog.events == ["start", "stop false"], "replacing a running animation stops it, unfinished")
    layer.removeAllAnimations()

    // A copy of an animation that already ran starts fresh.
    let again = fade(from: 0, to: 1, duration: 1, begin: 10)
    let againLog = AnimationLog()
    again.delegate = againLog
    layer.add(again, forKey: "again")
    layer._compatRunAnimationEvents(atTime: 11)
    layer.add(layer.animation(forKey: "again") ?? again, forKey: "second")
    layer._compatRunAnimationEvents(atTime: 11)
    check(againLog.events.filter { $0 == "start" }.count == 2, "adding a copy of a finished animation starts it again")

    // An animation is an action: run for a key, it is added under that key.
    let acting = CALayer()
    acting.actions = ["opacity": fade(from: 0, to: 1, duration: 1, begin: 10)]
    acting.opacity = 0.4
    check(acting.animationKeys() == ["opacity"], "a change that finds an animation as its action runs it")
    acting.removeAllAnimations()
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    acting.opacity = 0.6
    CATransaction.commit()
    check(acting.animationKeys() == nil, "with actions off, nothing runs")
}

/// Animations over real time, on the main queue: the delegate hears them as they pass.
func checkRealTimeAnimations(completion: @escaping () -> Void) {
    let layer = CALayer()
    let log = AnimationLog()
    let animation = CABasicAnimation(keyPath: "opacity")
    animation.fromValue = 0.0
    animation.toValue = 1.0
    animation.duration = 0.1
    animation.delegate = log
    layer.add(animation, forKey: "fade")
    check(log.events.isEmpty, "adding an animation tells nobody during the call")
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
        check(log.events == ["start"], "soon after it was added the animation has started")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            check(log.events == ["start", "stop true"], "when its time is up it has finished")
            check(layer.animationKeys() == nil, "and is gone")
            completion()
        }
    }
}

/// A transaction's completion block waits for the animations added in it.
func checkTransactionHolds(completion: @escaping () -> Void) {
    let layer = CALayer()
    // Far ahead, so that the clock running in the background does not touch them.
    let base = CACurrentMediaTime() + 1000
    var finished = 0
    var removed = 0
    var empty = 0

    CATransaction.begin()
    CATransaction.setCompletionBlock { empty += 1 }
    CATransaction.commit()

    CATransaction.begin()
    CATransaction.setCompletionBlock { finished += 1 }
    layer.add(fade(from: 0, to: 1, duration: 1, begin: base), forKey: "one")
    layer.add(fade(from: 0, to: 1, duration: 2, begin: base), forKey: "two")
    CATransaction.commit()

    CATransaction.begin()
    CATransaction.setCompletionBlock { removed += 1 }
    layer.add(fade(from: 0, to: 1, duration: 1, begin: base), forKey: "gone")
    CATransaction.commit()

    DispatchQueue.main.async {
        check(empty == 1, "a transaction with no animations runs its completion block")
        check(finished == 0, "a transaction that added animations waits for them")
        layer._compatRunAnimationEvents(atTime: base + 1.5)
        DispatchQueue.main.async {
            check(finished == 0, "one still running keeps holding it")
            layer._compatRunAnimationEvents(atTime: base + 2.5)
            layer.removeAnimation(forKey: "gone")
            DispatchQueue.main.async {
                check(finished == 1, "it runs once the last has finished")
                check(removed == 1, "an animation taken off the layer lets go too")
                completion()
            }
        }
    }
}
