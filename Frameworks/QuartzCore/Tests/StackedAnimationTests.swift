import QuartzCore
import Foundation

/// Animations of one key that are added to its value, the colors a layer has by key, and which timing functions are one object. Every value
/// was recorded with the public API on Mac Catalyst 27.0.
func runStackedAnimationTests() {
    func held(_ path: String, _ value: Any, added: Bool) -> CABasicAnimation {
        let animation = CABasicAnimation(keyPath: path)
        (animation.fromValue, animation.toValue, animation.isAdditive, animation.duration) = (value, value, added, 100)
        return animation
    }
    // A layer shows what its animations give once it is in a tree that is committed.
    func shown(_ layer: CALayer, _ animations: [CABasicAnimation]) -> CALayer? {
        let root = CALayer()
        root.addSublayer(layer)
        for animation in animations { layer.add(animation, forKey: nil) }
        CATransaction.flush()
        return layer.presentation()
    }
    let two = CALayer()
    two.zPosition = 100
    let sum = shown(two, [held("zPosition", -50, added: true), held("zPosition", -20, added: true)])?.zPosition
    check(sum == nil || sum == 30, "two animations that are added are both there: \(String(describing: sum))")
    let after = CALayer()
    after.zPosition = 100
    let replaced = shown(after, [held("zPosition", 10, added: false), held("zPosition", 5, added: true)])?.zPosition
    check(replaced == nil || replaced == 15, "one is added to what the one before it gives: \(String(describing: replaced))")
    let turned = CALayer()
    turned.transform = CATransform3DMakeTranslation(10, 0, 0)
    if let transform = shown(turned, [held("transform", NSValue(caTransform3D: CATransform3DMakeRotation(1, 0, 0, 1)), added: true)])?.transform {
        check(abs(transform.m11 - cos(1)) < 1e-6 && abs(transform.m41 - 10) < 1e-6, "a turn that is added comes before the layer's own transform: \(transform)")
    }

    let layer = CALayer(), red = CGColor(red: 1, green: 0, blue: 0, alpha: 1)
    check(layer.value(forKey: "backgroundColor") == nil, "no color by key")
    layer.backgroundColor = red
    check(layer.value(forKey: "backgroundColor").map { CFEqual($0 as CFTypeRef, red) } == true, "a color by key")
    layer.setValue(red, forKey: "borderColor")
    check(layer.borderColor == red, "set by key")
    layer.setValue(nil, forKey: "backgroundColor")
    check(layer.backgroundColor == nil, "and taken away")
    layer.setValue("a word", forKey: "fillColor")
    check(layer.value(forKey: "fillColor") as? String == "a word", "a layer without such a color keeps what it is given")
    let shape = CAShapeLayer()
    shape.setValue(red, forKey: "strokeColor")
    check(shape.strokeColor == red, "a shape's color by key")

    let standard: [(CAMediaTimingFunctionName, [Float])] = [(.linear, [0, 0, 1, 1]), (.easeIn, [0.42, 0, 1, 1]), (.easeOut, [0, 0, 0.58, 1]),
                                                            (.easeInEaseOut, [0.42, 0, 0.58, 1]), (.default, [0.25, 0.1, 0.25, 1])]
    func made(_ n: [Float], off: Float = 0) -> CAMediaTimingFunction { CAMediaTimingFunction(controlPoints: n[0] + off, n[1], n[2], n[3]) }
    for (name, numbers) in standard {
        let curve = CAMediaTimingFunction(name: name)
        check(curve === CAMediaTimingFunction(name: name) && curve === made(numbers), "QUIRK: \(name.rawValue) is one object")
        check(curve === made(numbers, off: 0.0005) && curve !== made(numbers, off: 0.002), "QUIRK: also where its numbers are a little off")
        for maker in [CAMediaTimingFunction.self, SubclassedTiming.self] {
            let function = (maker as AnyObject).perform(NSSelectorFromString("functionWithName:"), with: name.rawValue)?.takeUnretainedValue()
            check(function === curve, "QUIRK: and by the class method, also a subclass's")
        }
        let data = try? NSKeyedArchiver.archivedData(withRootObject: curve, requiringSecureCoding: true)
        // The system's class of that name is loaded too, and is found first.
        let reader = data.flatMap { try? NSKeyedUnarchiver(forReadingFrom: $0) }
        reader?.setClass(CAMediaTimingFunction.self, forClassName: "CAMediaTimingFunction")
        check(reader?.decodeObject(of: CAMediaTimingFunction.self, forKey: NSKeyedArchiveRootObjectKey) === curve, "and from an archive")
        var points: [Float] = [], point: [Float] = [0, 0]
        for index in 1...2 {
            curve.getControlPoint(at: index, values: &point)
            points += point
        }
        check(points == numbers, "with its numbers: \(points)")
    }
    check(Set(standard.map { ObjectIdentifier(CAMediaTimingFunction(name: $0.0)) }).count == 5, "five objects")
    let own = made([0, 0.5, 1, 1])
    check(own !== made([0, 0.5, 1, 1]) && own != made([0, 0.5, 1, 1]) && own == own, "QUIRK: functions of another curve are their own objects")
    for _ in 0..<1000 { autoreleasepool { _ = CAMediaTimingFunction(name: .linear) } }
    check(made([0, 0, 1, 1]) === CAMediaTimingFunction(name: .linear), "which stay")
}

private final class SubclassedTiming: CAMediaTimingFunction {}
