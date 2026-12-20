#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

/// A number inside a layer's transform, reached by a key path such as
/// "transform.rotation.z" or "transform.scale.x": the rotation about an
/// axis, the scale along one, or the translation along one. A bare
/// "rotation" is the rotation about z, and a bare "scale" is all three
/// scales together. Transforms are 16 numbers, row by row, as `Matrix4` has them.
public enum TransformPart {
    /// An axis of the transform.
    public enum Axis { case x, y, z }
    /// The rotation about an axis.
    case rotation(Axis)
    /// The scale along an axis, or along all three when there is none.
    case scale(Axis?)
    /// The translation along an axis.
    case translation(Axis)

    /// The part a key path names; nil when it names none.
    public init?(_ keyPath: String) {
        let parts = keyPath.split(separator: ".").map(String.init)
        guard parts.count >= 2, parts[0] == "transform" else { return nil }
        func axis(_ name: String?) -> Axis? {
            switch name { case "x": return .x; case "y": return .y; case "z": return .z; default: return nil }
        }
        let last = parts.count > 2 ? parts[2] : nil
        switch (parts[1], parts.count) {
        case ("rotation", 2): self = .rotation(.z)
        case ("rotation", 3): guard let a = axis(last) else { return nil }; self = .rotation(a)
        case ("scale", 2): self = .scale(nil)
        case ("scale", 3): guard let a = axis(last) else { return nil }; self = .scale(a)
        case ("translation", 3): guard let a = axis(last) else { return nil }; self = .translation(a)
        default: return nil
        }
    }

    /// The length of each of a transform's three axes.
    private static func scales(_ t: [Double]) -> (x: Double, y: Double, z: Double) {
        ((t[0] * t[0] + t[1] * t[1] + t[2] * t[2]).squareRoot(),
         (t[4] * t[4] + t[5] * t[5] + t[6] * t[6]).squareRoot(),
         (t[8] * t[8] + t[9] * t[9] + t[10] * t[10]).squareRoot())
    }

    /// The number this part is in a transform.
    public func read(_ t: [Double]) -> Double {
        switch self {
        case .translation(.x): return t[12]
        case .translation(.y): return t[13]
        case .translation(.z): return t[14]
        case .scale(nil), .scale(.x?): return TransformPart.scales(t).x
        case .scale(.y?): return TransformPart.scales(t).y
        case .scale(.z?): return TransformPart.scales(t).z
        case .rotation(.z): return atan2(t[1], t[0])
        case .rotation(.x): return atan2(t[6], t[10])
        case .rotation(.y): return atan2(-t[2], (t[0] * t[0] + t[1] * t[1]).squareRoot())
        }
    }

    /// The transform with this one number replaced and the rest kept.
    public func write(_ value: Double, into transform: [Double]) -> [Double] {
        var t = transform
        switch self {
        case .translation(.x): t[12] = value
        case .translation(.y): t[13] = value
        case .translation(.z): t[14] = value
        case .scale(let axis):
            let now = TransformPart.scales(t)
            func stretch(_ factor: Double, _ row: Int) { for k in 0..<3 { t[row * 4 + k] *= factor } }
            if axis == nil || axis == .x, now.x != 0 { stretch(value / now.x, 0) }
            if axis == nil || axis == .y, now.y != 0 { stretch(value / now.y, 1) }
            if axis == nil || axis == .z, now.z != 0 { stretch(value / now.z, 2) }
        case .rotation(let axis):
            // Turn what is there by the difference, about the axis, before the translation.
            let name = axis == .x ? "rotateX" : axis == .y ? "rotateY" : "rotateZ"
            let rotation = ValueFunction.transformEntries(named: name, values: [value - read(t)])
            let translation = (t[12], t[13], t[14])
            t = Matrix4.multiply(t, rotation)
            (t[12], t[13], t[14]) = translation
        }
        return t
    }
}
