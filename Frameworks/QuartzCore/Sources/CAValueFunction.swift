import Foundation
import QuartzCorePrivate

@objc @implementation
extension CAValueFunction {
    @nonobjc private let storedName = NameBox()

    /// Makes a function with no name, which gives the identity.
    @objc override init() { super.init() }

    /// Makes the function with a name; nil for a name that is none of the constants.
    @objc(initWithName:)
    convenience init?(name: CAValueFunctionName) {
        guard CAValueFunction.names.contains(name.rawValue) else { return nil }
        self.init()
        storedName.value = name.rawValue
    }

    /// The function with a name; nil for a name that is none of the constants.
    @objc(functionWithName:)
    class func function(withName name: CAValueFunctionName) -> CAValueFunction? {
        CAValueFunction(name: name)
    }

    /// The name the function was made with.
    @objc var name: CAValueFunctionName { CAValueFunctionName(rawValue: storedName.value) }

    /// The transform the function makes of numbers, as 16 numbers row by row.
    @objc(_compatTransformEntriesForValues:)
    func _compatTransformEntries(forValues values: [NSNumber]) -> [NSNumber] {
        func input(_ i: Int) -> Double { i < values.count ? values[i].doubleValue : 0 }
        var m = Matrix4.identity
        func rotate(_ angle: Double, axis: Int) {
            let (c, s) = (cos(angle), sin(angle))
            switch axis {
            case 0: (m[5], m[6], m[9], m[10]) = (c, s, -s, c)
            case 1: (m[0], m[2], m[8], m[10]) = (c, -s, s, c)
            default: (m[0], m[1], m[4], m[5]) = (c, s, -s, c)
            }
        }
        switch storedName.value {
        case "rotateX": rotate(input(0), axis: 0)
        case "rotateY": rotate(input(0), axis: 1)
        case "rotateZ": rotate(input(0), axis: 2)
        case "scale":
            let factors = values.count == 1 ? [input(0), input(0), input(0)] : [input(0), input(1), input(2)]
            (m[0], m[5], m[10]) = (factors[0], factors[1], factors[2])
        case "scaleX": m[0] = input(0)
        case "scaleY": m[5] = input(0)
        case "scaleZ": m[10] = input(0)
        case "translate": (m[12], m[13], m[14]) = (input(0), input(1), input(2))
        case "translateX": m[12] = input(0)
        case "translateY": m[13] = input(0)
        case "translateZ": m[14] = input(0)
        default: break
        }
        return m.map { NSNumber(value: $0) }
    }

    /// The names the constants stand for.
    @nonobjc static let names: Set<String> = [
        "rotateX", "rotateY", "rotateZ", "scale", "scaleX", "scaleY", "scaleZ", "translate", "translateX", "translateY", "translateZ",
    ]
}

/// A name in an object of its own.
final class NameBox { var value = "" }
