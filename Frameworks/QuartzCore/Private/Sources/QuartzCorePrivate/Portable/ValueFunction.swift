#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

/// What the named value functions do: the transform a list of numbers
/// stands for, as 16 numbers row by row.
public enum ValueFunction {
    /// The names a value function can have.
    public static let names: Set<String> = [
        "rotateX", "rotateY", "rotateZ", "scale", "scaleX", "scaleY", "scaleZ", "translate", "translateX", "translateY", "translateZ",
    ]

    /// The transform the function with a name makes of numbers; the identity for a name that is not one.
    public static func transformEntries(named name: String, values: [Double]) -> [Double] {
        func input(_ i: Int) -> Double { i < values.count ? values[i] : 0 }
        var m = Matrix4.identity
        func rotate(_ angle: Double, axis: Int) {
            let (c, s) = (cos(angle), sin(angle))
            switch axis {
            case 0: (m[5], m[6], m[9], m[10]) = (c, s, -s, c)
            case 1: (m[0], m[2], m[8], m[10]) = (c, -s, s, c)
            default: (m[0], m[1], m[4], m[5]) = (c, s, -s, c)
            }
        }
        switch name {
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
        return m
    }
}
