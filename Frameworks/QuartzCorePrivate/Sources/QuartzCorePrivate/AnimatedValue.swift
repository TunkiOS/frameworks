import CoreGraphics
import Foundation

// The values an animation moves between, read into numbers: a number, a
// list of numbers, a struct of numbers boxed in an NSValue (a point, a
// size, a rect, a transform), or a color. Interpolating, adding and
// measuring work on those numbers; the value goes back into the same
// kind of object when it is done. Anything else is opaque and only
// switches.

public struct AnimatedValue {
    /// What a struct's numbers mean, where that decides how they mix.
    public enum Role { case plain, affine, transform3D }

    public enum Kind {
        case number
        case list
        case structure(encoding: String, role: Role)
        case color(CGColor)
        case opaque(AnyObject)
    }

    public var kind: Kind
    public var scalars: [Double]

    // MARK: Reading

    /// The value an object stands for; nil for nothing.
    public init?(_ object: Any?) {
        guard let object else { return nil }
        let ref = object as AnyObject
        if let number = ref as? NSNumber {
            self.init(kind: .number, scalars: [number.doubleValue])
        } else if let value = ref as? NSValue {
            guard let (encoding, scalars) = AnimatedValue.read(value) else {
                self.init(kind: .opaque(ref), scalars: [])
                return
            }
            var role = Role.plain
            if encoding.contains("CATransform3D"), scalars.count == 16 { role = .transform3D }
            if encoding.contains("CGAffineTransform"), scalars.count == 6 { role = .affine }
            self.init(kind: .structure(encoding: encoding, role: role), scalars: scalars)
        } else if let array = ref as? [Any], !array.isEmpty, array.allSatisfy({ $0 is NSNumber }) {
            self.init(kind: .list, scalars: array.map { ($0 as! NSNumber).doubleValue })
        } else if CFGetTypeID(ref) == CGColor.typeID {
            let color = ref as! CGColor
            self.init(kind: .color(color), scalars: (color.components ?? []).map { Double($0) })
        } else {
            self.init(kind: .opaque(ref), scalars: [])
        }
    }

    public init(kind: Kind, scalars: [Double]) {
        self.kind = kind
        self.scalars = scalars
    }

    public static func number(_ x: Double) -> AnimatedValue { AnimatedValue(kind: .number, scalars: [x]) }

    /// The numbers of a boxed struct whose fields are all doubles (or all
    /// floats), with the type encoding; nil for any other.
    private static func read(_ value: NSValue) -> (String, [Double])? {
        let encoding = String(cString: value.objCType)
        var codes: [Character] = []
        var inName = false
        for character in encoding {
            if inName { if character == "=" { inName = false }; continue }
            if character == "{" { inName = true } else if character != "}" { codes.append(character) }
        }
        guard let first = codes.first, first == "d" || first == "f", codes.allSatisfy({ $0 == first }) else { return nil }
        if first == "d" {
            var buffer = [Double](repeating: 0, count: codes.count)
            value.getValue(&buffer, size: buffer.count * 8)
            return (encoding, buffer)
        }
        var buffer = [Float](repeating: 0, count: codes.count)
        value.getValue(&buffer, size: buffer.count * 4)
        return (encoding, buffer.map { Double($0) })
    }

    // MARK: Writing

    /// The object for the value.
    public var object: Any {
        switch kind {
        case .number: return NSNumber(value: scalars[0])
        case .list: return scalars.map { NSNumber(value: $0) } as NSArray
        case .structure(let encoding, _):
            if encoding.contains("f"), !encoding.contains("d") {
                var floats = scalars.map { Float($0) }
                return encoding.withCString { NSValue(bytes: &floats, objCType: $0) }
            }
            var doubles = scalars
            return encoding.withCString { NSValue(bytes: &doubles, objCType: $0) }
        case .color(let template):
            guard let space = template.colorSpace,
                  let color = CGColor(colorSpace: space, components: scalars.map { CGFloat($0) }) else { return template }
            return color
        case .opaque(let object): return object
        }
    }

    // MARK: Arithmetic

    /// Whether the two can be mixed numerically.
    private func matches(_ other: AnimatedValue) -> Bool {
        switch (kind, other.kind) {
        case (.number, .number): return true
        case (.list, .list), (.structure, .structure), (.color, .color): return scalars.count == other.scalars.count
        default: return false
        }
    }

    /// `a` at 0 and `b` at 1; values that cannot be mixed switch halfway.
    public static func interpolate(_ a: AnimatedValue, _ b: AnimatedValue, _ t: Double) -> AnimatedValue {
        let b = b.inSpace(of: a)
        guard a.matches(b) else { return t < 0.5 ? a : b }
        if case .structure(_, let role) = a.kind, case .structure(_, let other) = b.kind, role == other, role != .plain,
           let p = a.decomposed, let q = b.decomposed {
            return a.withTransform(p.mixed(with: q, t))
        }
        var result = a
        result.scalars = zip(a.scalars, b.scalars).map { $0 + ($1 - $0) * t }
        return result
    }

    /// The sum of two values: the numbers added; for transforms, `delta`
    /// applied first and then `base`; for colors, the sum held to 1.
    public static func add(_ base: AnimatedValue, _ delta: AnimatedValue) -> AnimatedValue {
        let delta = delta.inSpace(of: base)
        guard base.matches(delta) else { return delta }
        if let m = base.matrix, let n = delta.matrix { return base.withMatrix(Matrix4.multiply(n, m)) }
        var result = base
        if case .color = base.kind {
            result.scalars = zip(base.scalars, delta.scalars).map { min($0 + $1, 1) }
        } else {
            result.scalars = zip(base.scalars, delta.scalars).map { $0 + $1 }
        }
        return result
    }

    /// `a` take `b`: the value that `add` would turn back into `a` from `b` as the delta.
    public static func subtract(_ a: AnimatedValue, _ b: AnimatedValue) -> AnimatedValue {
        let b = b.inSpace(of: a)
        guard a.matches(b) else { return a }
        if let m = a.matrix, let n = b.matrix, let inverse = Matrix4.inverse(n) { return a.withMatrix(Matrix4.multiply(inverse, m)) }
        var result = a
        if case .color = a.kind {
            result.scalars = zip(a.scalars, b.scalars).map { max($0 - $1, 0) }
        } else {
            result.scalars = zip(a.scalars, b.scalars).map { $0 - $1 }
        }
        return result
    }

    /// The value of the same kind with nothing in it: zeros, the identity for a transform.
    public var zero: AnimatedValue {
        var result = self
        if case .structure(_, let role) = kind, role != .plain {
            result.scalars = role == .affine ? [1, 0, 0, 1, 0, 0] : Matrix4.identity
        } else if case .opaque = kind {
            return self
        } else {
            result.scalars = scalars.map { _ in 0 }
        }
        return result
    }

    /// How far apart two values are, for pacing: the length of the
    /// difference of their numbers. Values that are not numbers are one apart.
    public func distance(to other: AnimatedValue) -> Double {
        guard matches(other) else { return 1 }
        return zip(scalars, other.scalars).reduce(0) { $0 + ($1.0 - $1.1) * ($1.0 - $1.1) }.squareRoot()
    }

    /// Whether the value is made of numbers (everything but an opaque object).
    public var isNumeric: Bool {
        switch kind {
        case .opaque: return false
        default: return true
        }
    }

    // MARK: Colors

    /// A color in the color space of another, so that components line up.
    private func inSpace(of other: AnimatedValue) -> AnimatedValue {
        guard case .color(let mine) = kind, case .color(let theirs) = other.kind, let space = theirs.colorSpace,
              mine.colorSpace != space, let converted = mine.converted(to: space, intent: .defaultIntent, options: nil) else { return self }
        return AnimatedValue(kind: .color(converted), scalars: (converted.components ?? []).map { Double($0) })
    }

    // MARK: Transforms

    /// The 4x4 matrix of a transform value; nil for any other.
    private var matrix: [Double]? {
        guard case .structure(_, let role) = kind else { return nil }
        switch role {
        case .transform3D: return scalars
        case .affine:
            var m = Matrix4.identity
            (m[0], m[1], m[4], m[5], m[12], m[13]) = (scalars[0], scalars[1], scalars[2], scalars[3], scalars[4], scalars[5])
            return m
        case .plain: return nil
        }
    }

    private func withMatrix(_ m: [Double]) -> AnimatedValue {
        var result = self
        if case .structure(_, .affine) = kind {
            result.scalars = [m[0], m[1], m[4], m[5], m[12], m[13]]
        } else {
            result.scalars = m
        }
        return result
    }

    /// The scale, rotation and translation of a transform that is flat; nil if it is not.
    private var decomposed: Decomposed2D? {
        guard let m = matrix, Matrix4.isFlat(m) else { return nil }
        return Decomposed2D(a: m[0], b: m[1], c: m[4], d: m[5], tx: m[12], ty: m[13])
    }

    private func withTransform(_ parts: Decomposed2D) -> AnimatedValue {
        var m = Matrix4.identity
        let (a, b, c, d) = parts.linear
        (m[0], m[1], m[4], m[5], m[12], m[13]) = (a, b, c, d, parts.tx, parts.ty)
        return withMatrix(m)
    }
}

// MARK: - Matrices

/// 4x4 matrices as 16 numbers, row by row, rows multiplied from the left by points (as CATransform3D is).
public enum Matrix4 {
    public static let identity: [Double] = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1]

    /// Whether the matrix only acts in the x-y plane.
    public static func isFlat(_ m: [Double]) -> Bool {
        [2, 3, 6, 7, 8, 9, 11, 14].allSatisfy { m[$0] == 0 } && m[10] == 1 && m[15] == 1
    }

    /// `a` then `b`.
    public static func multiply(_ a: [Double], _ b: [Double]) -> [Double] {
        var r = [Double](repeating: 0, count: 16)
        for row in 0..<4 { for column in 0..<4 {
            for k in 0..<4 { r[row * 4 + column] += a[row * 4 + k] * b[k * 4 + column] }
        } }
        return r
    }

    /// The inverse by Gauss-Jordan elimination; nil if the matrix is singular.
    public static func inverse(_ m: [Double]) -> [Double]? {
        var a = m
        var r = identity
        for column in 0..<4 {
            var pivot = column
            for row in column..<4 where abs(a[row * 4 + column]) > abs(a[pivot * 4 + column]) { pivot = row }
            guard abs(a[pivot * 4 + column]) > 1e-12 else { return nil }
            if pivot != column {
                for k in 0..<4 { a.swapAt(column * 4 + k, pivot * 4 + k); r.swapAt(column * 4 + k, pivot * 4 + k) }
            }
            let divisor = a[column * 4 + column]
            for k in 0..<4 { a[column * 4 + k] /= divisor; r[column * 4 + k] /= divisor }
            for row in 0..<4 where row != column {
                let factor = a[row * 4 + column]
                guard factor != 0 else { continue }
                for k in 0..<4 { a[row * 4 + k] -= factor * a[column * 4 + k]; r[row * 4 + k] -= factor * r[column * 4 + k] }
            }
        }
        return r
    }
}

/// A flat transform as scale, rotation, then translation, so that
/// mixing two turns instead of shearing.
public struct Decomposed2D {
    public var scaleX, scaleY, rotation, tx, ty: Double

    public init(a: Double, b: Double, c: Double, d: Double, tx: Double, ty: Double) {
        scaleX = (a * a + b * b).squareRoot()
        rotation = atan2(b, a)
        // The y axis's length, signed so a mirror image stays mirrored.
        let determinant = a * d - b * c
        scaleY = scaleX == 0 ? (c * c + d * d).squareRoot() : determinant / scaleX
        (self.tx, self.ty) = (tx, ty)
    }

    /// The four linear entries a, b, c, d.
    public var linear: (Double, Double, Double, Double) {
        let (c, s) = (cos(rotation), sin(rotation))
        return (scaleX * c, scaleX * s, -scaleY * s, scaleY * c)
    }

    public func mixed(with other: Decomposed2D, _ t: Double) -> Decomposed2D {
        var r = self
        func mix(_ x: Double, _ y: Double) -> Double { x + (y - x) * t }
        (r.scaleX, r.scaleY, r.rotation) = (mix(scaleX, other.scaleX), mix(scaleY, other.scaleY), mix(rotation, other.rotation))
        (r.tx, r.ty) = (mix(tx, other.tx), mix(ty, other.ty))
        return r
    }
}
