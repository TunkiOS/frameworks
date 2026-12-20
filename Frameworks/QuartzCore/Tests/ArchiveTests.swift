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
                                CAMediaTimingFunction.self, CAValueFunction.self,
                                CALayer.self, CAShapeLayer.self, CAGradientLayer.self, CATextLayer.self, CAReplicatorLayer.self,
                                CATransformLayer.self, CAConstraint.self, CAEmitterCell.self]
        for cls in ours { unarchiver.setClass(cls, forClassName: NSStringFromClass(cls).components(separatedBy: ".").last!) }
        defer { unarchiver.finishDecoding() }
        return unarchiver.decodeObject(of: ours + [NSNumber.self, NSString.self, NSArray.self, NSDictionary.self, NSValue.self], forKey: NSKeyedArchiveRootObjectKey) as? T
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

    // Layers keep their values, colors and transforms, and their sublayers.
    let layer = CALayer()
    layer.name = "root"
    layer.bounds = CGRect(x: 1, y: 2, width: 30, height: 40)
    layer.position = CGPoint(x: 5, y: 6)
    layer.cornerRadius = 4
    layer.opacity = 0.5
    layer.isHidden = true
    layer.backgroundColor = CGColor(srgbRed: 0.25, green: 0.5, blue: 0.75, alpha: 1)
    layer.transform = CATransform3DMakeScale(2, 3, 1)
    layer.contentsGravity = .topLeft
    layer.duration = 2
    let shape = CAShapeLayer()
    shape.lineWidth = 7
    shape.fillColor = CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1)
    shape.lineCap = .round
    shape.lineDashPattern = [1, 2]
    layer.addSublayer(shape)
    let gradient = CAGradientLayer()
    gradient.colors = [CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1), CGColor(srgbRed: 0, green: 0, blue: 1, alpha: 1)]
    gradient.endPoint = CGPoint(x: 1, y: 0)
    layer.addSublayer(gradient)
    if let copy = roundTrip(layer) {
        check(copy.name == "root" && copy.bounds == layer.bounds && copy.position == layer.position, "geometry and name")
        check(copy.cornerRadius == 4 && copy.opacity == 0.5 && copy.isHidden && copy.duration == 2, "scalars and timing")
        check(copy.contentsGravity == .topLeft, "typed names")
        let color = copy.backgroundColor?.converted(to: CGColorSpace(name: CGColorSpace.sRGB)!, intent: .defaultIntent, options: nil)
        check(color?.components == [0.25, 0.5, 0.75, 1], "colors: \(String(describing: color?.components))")
        check(CATransform3DEqualToTransform(copy.transform, layer.transform), "the transform")
        check(copy.sublayers?.count == 2, "sublayers come back")
        let copyShape = copy.sublayers?.first as? CAShapeLayer
        check(copyShape?.lineWidth == 7 && copyShape?.lineCap == .round && copyShape?.fillColor != nil, "a shape layer's values")
        check((copyShape?.lineDashPattern as? [Double]) == [1, 2], "and its dash pattern")
        let copyGradient = copy.sublayers?.last as? CAGradientLayer
        check(copyGradient?.colors?.count == 2 && copyGradient?.endPoint == CGPoint(x: 1, y: 0), "a gradient layer's values")
        check(copyShape?.superlayer === copy, "sublayers belong to the copy")
    } else {
        check(false, "a layer archives")
    }

    let constraint = CAConstraint.constraint(attribute: .maxX, relativeTo: "other", attribute: .minX, scale: 0.5, offset: -3)
    if let copy = roundTrip(constraint) {
        check(copy.attribute == .maxX && copy.sourceName == "other" && copy.sourceAttribute == .minX && copy.scale == 0.5 && copy.offset == -3, "a constraint keeps its values")
    } else {
        check(false, "a constraint archives")
    }

    let child = CAEmitterCell()
    child.birthRate = 9
    let parentCell = CAEmitterCell()
    parentCell.name = "spark"
    parentCell.velocity = 40
    parentCell.lifetime = 3
    parentCell.color = CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1)
    parentCell.emitterCells = [child]
    if let copy = roundTrip(parentCell) {
        check(copy.name == "spark" && copy.velocity == 40 && copy.lifetime == 3 && copy.birthRate == 0, "a cell keeps what was set")
        check(copy.color != nil && copy.emitterCells?.first?.birthRate == 9, "its color and nested cells")
    } else {
        check(false, "a cell archives")
    }
}
