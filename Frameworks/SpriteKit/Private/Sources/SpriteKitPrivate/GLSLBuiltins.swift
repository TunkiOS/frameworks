#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// The math and geometry functions of the shading language, by the definitions of the
/// OpenGL ES Shading Language 1.00 specification. Texture lookups are the machine's.
enum GLSLBuiltins {

    /// The result of calling `builtin` with `arguments`, or nil when the arguments do not
    /// fit the function.
    static func evaluate(_ builtin: GLSLBuiltin, _ arguments: [GLSLValue]) -> GLSLValue? {
        switch builtin {
        case .sin: return map(arguments, sinf)
        case .cos: return map(arguments, cosf)
        case .tan: return map(arguments, tanf)
        case .asin: return map(arguments, asinf)
        case .acos: return map(arguments, acosf)
        case .atan:
            if arguments.count == 2 { return zip(arguments) { atan2f($0, $1) } }
            return map(arguments, atanf)
        case .radians: return map(arguments) { $0 * (Float.pi / 180) }
        case .degrees: return map(arguments) { $0 * (180 / Float.pi) }
        case .exp: return map(arguments, expf)
        case .log: return map(arguments, logf)
        case .exp2: return map(arguments, exp2f)
        case .log2: return map(arguments, log2f)
        case .sqrt: return map(arguments, sqrtf)
        case .inversesqrt: return map(arguments) { 1 / sqrtf($0) }
        case .abs: return mapKeepingInts(arguments) { Swift.abs($0) }
        case .sign: return mapKeepingInts(arguments) { $0 > 0 ? 1 : ($0 < 0 ? -1 : 0) }
        case .floor: return map(arguments, floorf)
        case .ceil: return map(arguments, ceilf)
        case .fract: return map(arguments) { $0 - floorf($0) }
        case .trunc: return map(arguments, truncf)
        case .round: return map(arguments, roundf)
        case .pow: return zip(arguments, powf)
        case .mod: return zip(arguments) { $0 - $1 * floorf($0 / $1) }
        case .min: return zipKeepingInts(arguments) { $1 < $0 ? $1 : $0 }
        case .max: return zipKeepingInts(arguments) { $1 > $0 ? $1 : $0 }
        case .step: return zip(arguments) { $1 < $0 ? 0 : 1 }
        case .clamp: return ternary(arguments, keepingInts: true) { x, low, high in Swift.min(Swift.max(x, low), high) }
        case .mix: return ternary(arguments, keepingInts: false) { x, y, a in x * (1 - a) + y * a }
        case .smoothstep:
            return ternary(arguments, keepingInts: false) { low, high, x in
                let t = Swift.min(Swift.max((x - low) / (high - low), 0), 1)
                return t * t * (3 - 2 * t)
            }
        case .length:
            guard arguments.count == 1, let x = arguments[0].laneForm else { return nil }
            return .float(norm(x.lanes))
        case .distance:
            guard arguments.count == 2, let x = arguments[0].laneForm, let y = arguments[1].laneForm,
                  x.count == y.count else { return nil }
            return .float(norm(x.lanes - y.lanes))
        case .dot:
            guard arguments.count == 2, let x = arguments[0].laneForm, let y = arguments[1].laneForm,
                  x.count == y.count else { return nil }
            return .float((x.lanes * y.lanes).sum())
        case .cross:
            guard arguments.count == 2, case let .vector(3, a) = arguments[0], case let .vector(3, b) = arguments[1] else { return nil }
            return .vector(3, SIMD4(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x, 0))
        case .normalize:
            guard arguments.count == 1, let x = arguments[0].laneForm else { return nil }
            return .lanes(x.count, x.lanes / norm(x.lanes))
        case .reflect:
            guard arguments.count == 2, let i = arguments[0].laneForm, let n = arguments[1].laneForm,
                  i.count == n.count else { return nil }
            return .lanes(i.count, i.lanes - n.lanes * (2 * (n.lanes * i.lanes).sum()))
        case .refract:
            guard arguments.count == 3, let i = arguments[0].laneForm, let n = arguments[1].laneForm,
                  i.count == n.count, let eta = arguments[2].scalar else { return nil }
            let d = (n.lanes * i.lanes).sum()
            let k = 1 - eta * eta * (1 - d * d)
            if k < 0 { return .lanes(i.count, SIMD4()) }
            return .lanes(i.count, i.lanes * eta - n.lanes * (eta * d + sqrtf(k)))
        case .faceforward:
            guard arguments.count == 3, let n = arguments[0].laneForm, let i = arguments[1].laneForm,
                  let r = arguments[2].laneForm, n.count == i.count, n.count == r.count else { return nil }
            return .lanes(n.count, (r.lanes * i.lanes).sum() < 0 ? n.lanes : -n.lanes)
        case .matrixCompMult:
            guard arguments.count == 2, case let .matrix(n, a) = arguments[0], case let .matrix(m, b) = arguments[1], n == m
            else { return nil }
            var result = GLSLMatrix()
            for i in 0..<n { result[i] = a[i] * b[i] }
            return .matrix(n, result)
        case .transpose:
            guard arguments.count == 1, case let .matrix(n, a) = arguments[0] else { return nil }
            var result = GLSLMatrix()
            for i in 0..<n { for j in 0..<n { result[i][j] = a[j][i] } }
            return .matrix(n, result)
        case .lessThan, .lessThanEqual, .greaterThan, .greaterThanEqual, .equal, .notEqual:
            return compare(builtin, arguments)
        case .any, .all:
            guard arguments.count == 1, case let .boolVector(count, lanes) = arguments[0] else { return nil }
            let set = (0..<count).map { lanes[$0] != 0 }
            return .bool(builtin == .any ? set.contains(true) : !set.contains(false))
        case .not:
            guard arguments.count == 1, case let .boolVector(count, lanes) = arguments[0] else { return nil }
            var result = SIMD4<Int32>()
            for i in 0..<count { result[i] = lanes[i] == 0 ? 1 : 0 }
            return .boolVector(count, result)
        case .texture2D, .texture, .SKDefaultShading:
            return nil
        }
    }

    /// The component-wise comparisons of two vectors of the same kind and size. Only
    /// `equal` and `notEqual` take boolean vectors.
    private static func compare(_ builtin: GLSLBuiltin, _ arguments: [GLSLValue]) -> GLSLValue? {
        guard arguments.count == 2, let left = arguments[0].vectorShape, let right = arguments[1].vectorShape,
              left.kind == right.kind, left.count == right.count,
              let x = arguments[0].scalarComponents, let y = arguments[1].scalarComponents else { return nil }
        if left.kind == .bool, builtin != .equal, builtin != .notEqual { return nil }
        func number(_ value: GLSLValue) -> Double {
            switch value {
            case let .float(v): Double(v)
            case let .int(v): Double(v)
            case let .bool(v): v ? 1 : 0
            default: 0
            }
        }
        var result = SIMD4<Int32>()
        for i in 0..<left.count {
            let a = number(x[i]), b = number(y[i])
            let holds: Bool
            switch builtin {
            case .lessThan: holds = a < b
            case .lessThanEqual: holds = a <= b
            case .greaterThan: holds = a > b
            case .greaterThanEqual: holds = a >= b
            case .equal: holds = a == b
            default: holds = a != b
            }
            result[i] = holds ? 1 : 0
        }
        return .boolVector(left.count, result)
    }

    private static func norm(_ lanes: SIMD4<Float>) -> Float { sqrtf((lanes * lanes).sum()) }

    /// Applies `f` to each component of one argument.
    private static func map(_ arguments: [GLSLValue], _ f: (Float) -> Float) -> GLSLValue? {
        guard arguments.count == 1, let x = arguments[0].laneForm else { return nil }
        var result = SIMD4<Float>()
        for i in 0..<x.count { result[i] = f(x.lanes[i]) }
        return .lanes(x.count, result)
    }

    /// As `map`, giving an integer for an integer argument.
    private static func mapKeepingInts(_ arguments: [GLSLValue], _ f: (Float) -> Float) -> GLSLValue? {
        if arguments.count == 1, case let .int(x) = arguments[0] { return .int(Int(pinning: f(Float(x)))) }
        return map(arguments, f)
    }

    /// Lanes of two arguments, one of which may be a scalar standing for every lane of the other.
    private static func pair(_ arguments: [GLSLValue]) -> (Int, SIMD4<Float>, SIMD4<Float>)? {
        guard arguments.count == 2, let x = arguments[0].laneForm, let y = arguments[1].laneForm,
              x.count == y.count || x.count == 1 || y.count == 1 else { return nil }
        let count = Swift.max(x.count, y.count)
        return (count, x.count == 1 ? SIMD4(repeating: x.lanes.x) : x.lanes, y.count == 1 ? SIMD4(repeating: y.lanes.x) : y.lanes)
    }

    private static func zip(_ arguments: [GLSLValue], _ f: (Float, Float) -> Float) -> GLSLValue? {
        guard let (count, x, y) = pair(arguments) else { return nil }
        var result = SIMD4<Float>()
        for i in 0..<count { result[i] = f(x[i], y[i]) }
        return .lanes(count, result)
    }

    private static func zipKeepingInts(_ arguments: [GLSLValue], _ f: (Float, Float) -> Float) -> GLSLValue? {
        if arguments.count == 2, case let .int(a) = arguments[0], case let .int(b) = arguments[1] {
            return .int(Int(pinning: f(Float(a), Float(b))))
        }
        return zip(arguments, f)
    }

    private static func ternary(_ arguments: [GLSLValue], keepingInts: Bool, _ f: (Float, Float, Float) -> Float) -> GLSLValue? {
        guard arguments.count == 3 else { return nil }
        if keepingInts, case let .int(a) = arguments[0], case let .int(b) = arguments[1], case let .int(c) = arguments[2] {
            return .int(Int(pinning: f(Float(a), Float(b), Float(c))))
        }
        guard let a = arguments[0].laneForm, let b = arguments[1].laneForm, let c = arguments[2].laneForm else { return nil }
        let count = Swift.max(a.count, b.count, c.count)
        guard [a.count, b.count, c.count].allSatisfy({ $0 == count || $0 == 1 }) else { return nil }
        func lane(_ x: (count: Int, lanes: SIMD4<Float>), _ i: Int) -> Float { x.count == 1 ? x.lanes.x : x.lanes[i] }
        var result = SIMD4<Float>()
        for i in 0..<count { result[i] = f(lane(a, i), lane(b, i), lane(c, i)) }
        return .lanes(count, result)
    }
}
