/// The binary operators of the supported subset. Logical `&&` and `||` short-circuit, so
/// the evaluator handles them itself.
enum GLSLBinaryOperator {
    case add, subtract, multiply, divide, remainder
    case equal, notEqual, less, greater, lessOrEqual, greaterOrEqual
    case logicalXor
    /// `&`, `|`, `^`, `<<` and `>>`, on integers and integer vectors.
    case bitAnd, bitOr, bitXor, shiftLeft, shiftRight
}

enum GLSLUnaryOperator {
    /// `~` is `complement`, on integers and integer vectors.
    case negate, plus, not, complement
}

/// Arithmetic and comparison on values, with GLSL's rules: a scalar combines with each
/// component of a vector or matrix, and a matrix multiplied by a vector or matrix is the
/// linear-algebra product. A combination the language does not allow gives nil.
enum GLSLOperators {

    static func binary(_ op: GLSLBinaryOperator, _ a: GLSLValue, _ b: GLSLValue) -> GLSLValue? {
        switch op {
        case .equal: return equals(a, b).map { .bool($0) }
        case .notEqual: return equals(a, b).map { .bool(!$0) }
        case .less, .greater, .lessOrEqual, .greaterOrEqual:
            guard let x = a.scalar, let y = b.scalar, !isBool(a), !isBool(b) else { return nil }
            switch op {
            case .less: return .bool(x < y)
            case .greater: return .bool(x > y)
            case .lessOrEqual: return .bool(x <= y)
            default: return .bool(x >= y)
            }
        case .logicalXor:
            guard case let .bool(x) = a, case let .bool(y) = b else { return nil }
            return .bool(x != y)
        case .add, .subtract, .multiply, .divide, .remainder:
            return arithmetic(op, a, b)
        case .bitAnd, .bitOr, .bitXor, .shiftLeft, .shiftRight:
            return bitwise(op, a, b)
        }
    }

    static func unary(_ op: GLSLUnaryOperator, _ a: GLSLValue) -> GLSLValue? {
        switch (op, a) {
        case let (.not, .bool(x)): return .bool(!x)
        case (.plus, .float), (.plus, .int), (.plus, .vector), (.plus, .matrix), (.plus, .intVector): return a
        case let (.complement, .int(x)): return .int(Int(~Int32(truncatingIfNeeded: x)))
        case let (.complement, .intVector(n, v)): return .intVector(n, Self.unusedLanesCleared(n, ~v))
        case let (.negate, .intVector(n, v)): return .intVector(n, SIMD4<Int32>() &- v)
        case let (.negate, .float(x)): return .float(-x)
        case let (.negate, .int(x)): return .int(-x)
        case let (.negate, .vector(n, v)): return .vector(n, -v)
        case let (.negate, .matrix(n, m)):
            var r = m
            for i in 0..<n { r[i] = -m[i] }
            return .matrix(n, r)
        default: return nil
        }
    }

    private static func isBool(_ value: GLSLValue) -> Bool {
        if case .bool = value { return true }
        return false
    }

    private static func equals(_ a: GLSLValue, _ b: GLSLValue) -> Bool? {
        switch (a, b) {
        case let (.bool(x), .bool(y)): return x == y
        case (.bool, _), (_, .bool): return nil
        case let (.array(x), .array(y)):
            guard x.count == y.count else { return nil }
            return all(zip(x, y))
        case let (.structure(s, x), .structure(t, y)):
            guard s.isCompatible(with: t) else { return nil }
            return all(zip(x, y))
        case let (.intVector(n, x), .intVector(m, y)), let (.boolVector(n, x), .boolVector(m, y)):
            return n == m ? x == y : nil
        case (.array, _), (_, .array), (.structure, _), (_, .structure), (.boolVector, _), (_, .boolVector): return nil
        case (.intVector, _), (_, .intVector): return nil
        case let (.sampler(x), .sampler(y)): return x == y
        case (.sampler, _), (_, .sampler), (.void, _), (_, .void): return nil
        default:
            if let x = a.scalar, let y = b.scalar { return x == y }
            guard a.type == b.type else { return nil }
            return a.components == b.components
        }
    }

    /// Whether every pair is equal; nil when a pair cannot be compared.
    private static func all(_ pairs: Zip2Sequence<[GLSLValue], [GLSLValue]>) -> Bool? {
        var result = true
        for (x, y) in pairs {
            guard let same = equals(x, y) else { return nil }
            if !same { result = false }
        }
        return result
    }

    private static func scalarOperation(_ op: GLSLBinaryOperator, _ x: Float, _ y: Float) -> Float {
        switch op {
        case .add: x + y
        case .subtract: x - y
        case .multiply: x * y
        case .divide: x / y
        default: x.truncatingRemainder(dividingBy: y)
        }
    }

    private static func arithmetic(_ op: GLSLBinaryOperator, _ a: GLSLValue, _ b: GLSLValue) -> GLSLValue? {
        if case let .int(x) = a, case let .int(y) = b {
            switch op {
            case .add: return .int(x &+ y)
            case .subtract: return .int(x &- y)
            case .multiply: return .int(x &* y)
            case .divide: return .int(y == 0 ? 0 : x / y)
            default: return .int(y == 0 ? 0 : x % y)
            }
        }
        switch (a, b) {
        case (.intVector, _), (_, .intVector):
            return intArithmetic(op, a, b)
        case let (.matrix(n, x), .matrix(m, y)):
            guard n == m else { return nil }
            if op == .multiply { return .matrix(n, product(n, x, y)) }
            var r = GLSLMatrix()
            for i in 0..<n { r[i] = combine(op, x[i], y[i]) }
            return .matrix(n, r)
        case let (.matrix(n, x), .vector(m, v)):
            guard op == .multiply, n == m else { return nil }
            var r = SIMD4<Float>()
            for j in 0..<n { r += x[j] * v[j] }
            return .vector(n, r)
        case let (.vector(m, v), .matrix(n, x)):
            guard op == .multiply, n == m else { return nil }
            var r = SIMD4<Float>()
            for j in 0..<n {
                var sum: Float = 0
                for i in 0..<n { sum += v[i] * x[j][i] }
                r[j] = sum
            }
            return .vector(n, r)
        case let (.matrix(n, x), _):
            guard let s = b.scalar, !isBool(b) else { return nil }
            var r = GLSLMatrix()
            for i in 0..<n { r[i] = combine(op, x[i], SIMD4(repeating: s)) }
            return .matrix(n, r)
        case let (_, .matrix(n, y)):
            guard let s = a.scalar, !isBool(a) else { return nil }
            var r = GLSLMatrix()
            for i in 0..<n { r[i] = combine(op, SIMD4(repeating: s), y[i]) }
            return .matrix(n, r)
        default:
            guard !isBool(a), !isBool(b), let x = a.laneForm, let y = b.laneForm,
                  x.count == y.count || x.count == 1 || y.count == 1 else { return nil }
            let count = max(x.count, y.count)
            let left = x.count == 1 ? SIMD4(repeating: x.lanes.x) : x.lanes
            let right = y.count == 1 ? SIMD4(repeating: y.lanes.x) : y.lanes
            return .lanes(count, combine(op, left, right))
        }
    }

    /// Arithmetic on integer vectors: lane by lane, with an integer scalar standing for every
    /// lane. A lane divided by zero is zero, and a lane that overflows wraps.
    private static func intArithmetic(_ op: GLSLBinaryOperator, _ a: GLSLValue, _ b: GLSLValue) -> GLSLValue? {
        func lanes(_ value: GLSLValue) -> (count: Int, lanes: SIMD4<Int32>)? {
            switch value {
            case let .intVector(count, lanes): (count, lanes)
            case let .int(x): (1, SIMD4(repeating: Int32(truncatingIfNeeded: x)))
            default: nil
            }
        }
        guard let x = lanes(a), let y = lanes(b), x.count == y.count || x.count == 1 || y.count == 1 else { return nil }
        let count = max(x.count, y.count)
        var result = SIMD4<Int32>()
        for i in 0..<count {
            let left = x.lanes[x.count == 1 ? 0 : i], right = y.lanes[y.count == 1 ? 0 : i]
            switch op {
            case .add: result[i] = left &+ right
            case .subtract: result[i] = left &- right
            case .multiply: result[i] = left &* right
            case .divide: result[i] = right == 0 ? 0 : left.dividedReportingOverflow(by: right).partialValue
            case .remainder: result[i] = right == 0 ? 0 : left.remainderReportingOverflow(dividingBy: right).partialValue
            default: return nil
            }
        }
        return .intVector(count, result)
    }

    /// The bit operators, which the language takes from its later versions (OpenGL ES Shading
    /// Language 3.00, section 5.9). Integers are 32 bits. `&`, `|` and `^` take two integers or
    /// integer vectors of one size, or a scalar with a vector, which stands for every lane.
    /// A shift's result has the left side's type: a scalar shifts by a scalar, a vector by a
    /// scalar or a vector of its size. A shift by 32 or more gives zero, and to the right
    /// copies the sign, as an arithmetic shift does.
    private static func bitwise(_ op: GLSLBinaryOperator, _ a: GLSLValue, _ b: GLSLValue) -> GLSLValue? {
        func lanes(_ value: GLSLValue) -> (count: Int, lanes: SIMD4<Int32>)? {
            switch value {
            case let .intVector(count, lanes): (count, lanes)
            case let .int(x): (1, SIMD4(repeating: Int32(truncatingIfNeeded: x)))
            default: nil
            }
        }
        guard let x = lanes(a), let y = lanes(b) else { return nil }
        let isShift = op == .shiftLeft || op == .shiftRight
        if isShift {
            guard x.count == y.count || y.count == 1 else { return nil }
        } else {
            guard x.count == y.count || x.count == 1 || y.count == 1 else { return nil }
        }
        let count = max(x.count, y.count)
        var result = SIMD4<Int32>()
        for i in 0..<count {
            let left = x.lanes[x.count == 1 ? 0 : i], right = y.lanes[y.count == 1 ? 0 : i]
            switch op {
            case .bitAnd: result[i] = left & right
            case .bitOr: result[i] = left | right
            case .bitXor: result[i] = left ^ right
            case .shiftLeft: result[i] = right < 0 || right > 31 ? 0 : left << right
            default: result[i] = right < 0 ? 0 : left >> Swift.min(right, 31)
            }
        }
        return count == 1 ? .int(Int(result[0])) : .intVector(count, result)
    }

    /// The vector with the lanes past its size set to zero, as the interpreter keeps them.
    private static func unusedLanesCleared(_ size: Int, _ lanes: SIMD4<Int32>) -> SIMD4<Int32> {
        var result = lanes
        for i in size..<4 { result[i] = 0 }
        return result
    }

    private static func combine(_ op: GLSLBinaryOperator, _ x: SIMD4<Float>, _ y: SIMD4<Float>) -> SIMD4<Float> {
        switch op {
        case .add: return x + y
        case .subtract: return x - y
        case .multiply: return x * y
        case .divide: return x / y
        default:
            var r = SIMD4<Float>()
            for i in 0..<4 { r[i] = scalarOperation(op, x[i], y[i]) }
            return r
        }
    }

    /// `x * y` for square matrices of `size` columns.
    private static func product(_ size: Int, _ x: GLSLMatrix, _ y: GLSLMatrix) -> GLSLMatrix {
        var r = GLSLMatrix()
        for j in 0..<size {
            var column = SIMD4<Float>()
            for k in 0..<size { column += x[k] * y[j][k] }
            r[j] = column
        }
        return r
    }
}
