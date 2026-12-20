import Foundation
import QuartzCore

/// Round-trips an object through a secure keyed archive.
private func roundTrip<T: NSObject & NSSecureCoding>(_ object: T) -> T? {
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
        // The system's QuartzCore is loaded too, and finds classes by name first; map the names to this framework's.
        let unarchiver = try NSKeyedUnarchiver(forReadingFrom: data)
        unarchiver.requiresSecureCoding = true
        let ours: [AnyClass] = [CAAnimation.self, CAPropertyAnimation.self, CABasicAnimation.self, CAKeyframeAnimation.self,
                                CASpringAnimation.self, CATransition.self, CAAnimationGroup.self,
                                CAMediaTimingFunction.self, CAValueFunction.self]
        for cls in ours { unarchiver.setClass(cls, forClassName: NSStringFromClass(cls).components(separatedBy: ".").last!) }
        defer { unarchiver.finishDecoding() }
        return unarchiver.decodeObject(of: ours + [NSNumber.self, NSString.self, NSArray.self], forKey: NSKeyedArchiveRootObjectKey) as? T
    } catch {
        return nil
    }
}

func runArchiveTests() {
    let basic = CABasicAnimation(keyPath: "opacity")
    basic.fromValue = 0.25
    basic.toValue = 1
    basic.duration = 2
    basic.autoreverses = true
    basic.fillMode = .forwards
    basic.isRemovedOnCompletion = false
    basic.timingFunction = CAMediaTimingFunction(controlPoints: 0.1, 0.2, 0.3, 0.4)
    if let copy = roundTrip(basic) {
        check(copy.keyPath == "opacity" && copy.fromValue as? Double == 0.25 && copy.toValue as? Int == 1, "basic animation values")
        check(copy.duration == 2 && copy.autoreverses && copy.fillMode == .forwards && !copy.isRemovedOnCompletion, "timing settings")
        var point: [Float] = [0, 0]
        copy.timingFunction?.getControlPoint(at: 2, values: &point)
        check(point == [0.3, 0.4], "the timing function")
        check(copy.speed == 1 && copy.beginTime == 0, "defaults stay")
    } else {
        check(false, "a basic animation archives")
    }

    let keyframes = CAKeyframeAnimation(keyPath: "position.x")
    keyframes.values = [0, 10, 20]
    keyframes.keyTimes = [0, 0.5, 1]
    keyframes.calculationMode = .cubic
    keyframes.timingFunctions = [CAMediaTimingFunction(name: .easeIn), CAMediaTimingFunction(name: .easeOut)]
    if let copy = roundTrip(keyframes) {
        check((copy.values as? [Int]) == [0, 10, 20] && (copy.keyTimes as? [Double]) == [0, 0.5, 1], "keyframe values and times")
        check(copy.calculationMode == .cubic && copy.timingFunctions?.count == 2, "keyframe mode and functions")
    } else {
        check(false, "a keyframe animation archives")
    }

    let spring = CASpringAnimation(keyPath: "position.y")
    spring.mass = 2; spring.stiffness = 300; spring.damping = 20; spring.initialVelocity = 5
    let group = CAAnimationGroup()
    group.animations = [spring, CATransition()]
    group.duration = 3
    if let copy = roundTrip(group) {
        let inner = copy.animations?.first as? CASpringAnimation
        check(copy.duration == 3 && copy.animations?.count == 2, "a group keeps its animations")
        check(inner?.mass == 2 && inner?.stiffness == 300 && inner?.damping == 20 && inner?.initialVelocity == 5, "a spring keeps its constants")
        check(copy.animations?.last is CATransition, "and their classes")
    } else {
        check(false, "a group archives")
    }

    let transition = CATransition()
    transition.type = .push
    transition.subtype = .fromLeft
    transition.endProgress = 0.5
    if let copy = roundTrip(transition) {
        check(copy.type == .push && copy.subtype == .fromLeft && copy.endProgress == 0.5, "a transition keeps its settings")
    } else {
        check(false, "a transition archives")
    }

    check(roundTrip(CAValueFunction(name: .rotateZ)!)?.name == .rotateZ, "a value function keeps its name")
}
