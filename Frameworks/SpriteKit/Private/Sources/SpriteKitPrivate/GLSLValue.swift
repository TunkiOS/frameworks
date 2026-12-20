// The values the shader interpreter computes with. The language they follow is the
// published OpenGL ES Shading Language 1.00 (Khronos); only the subset the interpreter
// supports is modelled: float, int, bool, vec2-4, mat2-4 and sampler2D.

/// A GLSL type the interpreter knows.
enum GLSLType: Equatable {
    case void, float, int, bool, vec2, vec3, vec4, mat2, mat3, mat4, sampler2D

    /// The type a keyword names, if it names a supported one.
    init?(keyword: String) {
        switch keyword {
        case "void": self = .void
        case "float": self = .float
        case "int": self = .int
        case "bool": self = .bool
        case "vec2": self = .vec2
        case "vec3": self = .vec3
        case "vec4": self = .vec4
        case "mat2": self = .mat2
        case "mat3": self = .mat3
        case "mat4": self = .mat4
        case "sampler2D": self = .sampler2D
        default: return nil
        }
    }

    /// Components of a vector type, or columns of a matrix type; zero for the rest.
    var dimension: Int {
        switch self {
        case .vec2, .mat2: 2
        case .vec3, .mat3: 3
        case .vec4, .mat4: 4
        default: 0
        }
    }

    var isVector: Bool { self == .vec2 || self == .vec3 || self == .vec4 }
    var isMatrix: Bool { self == .mat2 || self == .mat3 || self == .mat4 }

    static func vector(_ size: Int) -> GLSLType { size == 2 ? .vec2 : size == 3 ? .vec3 : .vec4 }
    static func matrix(_ size: Int) -> GLSLType { size == 2 ? .mat2 : size == 3 ? .mat3 : .mat4 }
}

/// A square matrix of up to four columns, stored as four four-lane columns.
struct GLSLMatrix {
    var c0 = SIMD4<Float>(), c1 = SIMD4<Float>(), c2 = SIMD4<Float>(), c3 = SIMD4<Float>()

    subscript(column: Int) -> SIMD4<Float> {
        get {
            switch column {
            case 0: c0
            case 1: c1
            case 2: c2
            default: c3
            }
        }
        set {
            switch column {
            case 0: c0 = newValue
            case 1: c1 = newValue
            case 2: c2 = newValue
            default: c3 = newValue
            }
        }
    }

    /// The matrix with `value` on its diagonal.
    static func diagonal(_ size: Int, _ value: Float) -> GLSLMatrix {
        var result = GLSLMatrix()
        for i in 0..<size { result[i][i] = value }
        return result
    }
}

/// A value of a shader expression.
enum GLSLValue {
    case void
    case float(Float)
    case int(Int)
    case bool(Bool)
    /// A vector of two to four components; unused lanes are zero.
    case vector(Int, SIMD4<Float>)
    /// A square matrix of two to four columns.
    case matrix(Int, GLSLMatrix)
    /// A texture unit, by index into the machine's images.
    case sampler(Int)

    /// A scalar for one lane, otherwise a vector.
    static func lanes(_ count: Int, _ value: SIMD4<Float>) -> GLSLValue {
        count == 1 ? .float(value.x) : .vector(count, value)
    }

    static func zero(_ type: GLSLType) -> GLSLValue {
        switch type {
        case .void: .void
        case .float: .float(0)
        case .int: .int(0)
        case .bool: .bool(false)
        case .vec2, .vec3, .vec4: .vector(type.dimension, SIMD4<Float>())
        case .mat2, .mat3, .mat4: .matrix(type.dimension, GLSLMatrix())
        case .sampler2D: .sampler(0)
        }
    }

    var type: GLSLType {
        switch self {
        case .void: .void
        case .float: .float
        case .int: .int
        case .bool: .bool
        case let .vector(count, _): .vector(count)
        case let .matrix(size, _): .matrix(size)
        case .sampler: .sampler2D
        }
    }

    /// The lane count and lanes of a scalar or vector; nil for the rest. Integers and
    /// booleans become floats.
    var laneForm: (count: Int, lanes: SIMD4<Float>)? {
        switch self {
        case let .float(x): (1, SIMD4(x, 0, 0, 0))
        case let .int(x): (1, SIMD4(Float(x), 0, 0, 0))
        case let .bool(x): (1, SIMD4(x ? 1 : 0, 0, 0, 0))
        case let .vector(count, lanes): (count, lanes)
        default: nil
        }
    }

    /// The value as a float, for scalars.
    var scalar: Float? {
        switch self {
        case let .float(x): x
        case let .int(x): Float(x)
        case let .bool(x): x ? 1 : 0
        default: nil
        }
    }

    /// Every component, matrices column by column.
    var components: [Float] {
        switch self {
        case let .vector(count, lanes): (0..<count).map { lanes[$0] }
        case let .matrix(size, matrix): (0..<size).flatMap { column in (0..<size).map { matrix[column][$0] } }
        default: scalar.map { [$0] } ?? []
        }
    }

    /// Integers widen to floats where the declared type asks for one.
    func coerced(to type: GLSLType) -> GLSLValue {
        if case let .int(x) = self, type == .float { return .float(Float(x)) }
        if case let .float(x) = self, type == .int { return .int(Int(pinning: x)) }
        return self
    }

    /// Whether this value can be passed where `type` is declared.
    func fits(_ type: GLSLType, widening: Bool) -> Bool {
        self.type == type || (widening && self.type == .int && type == .float)
    }
}

extension Int {
    /// The integer a float truncates to, with the unrepresentable cases pinned.
    init(pinning value: Float) {
        if value.isNaN { self = 0 } else if value >= 2_147_483_648 { self = 2_147_483_647 } else if value <= -2_147_483_648 {
            self = -2_147_483_648
        } else { self = Int(value) }
    }
}
