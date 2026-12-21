// The values the shader interpreter computes with. The language they follow is the
// published OpenGL ES Shading Language 1.00 (Khronos); only the subset the interpreter
// supports is modelled: float, int, bool, the vector types, mat2-4, sampler2D, fixed-size
// arrays and structures.

/// A structure type a shader declares: its name and its members, in declaration order.
/// Two structure types are the same type only when they are the same declaration.
final class GLSLStructure: Equatable {
    let name: String
    let members: [(name: String, type: GLSLType)]
    private let indexes: [String: Int]

    init(name: String, members: [(name: String, type: GLSLType)]) {
        self.name = name
        self.members = members
        var indexes: [String: Int] = [:]
        for (i, member) in members.enumerated() { indexes[member.name] = i }
        self.indexes = indexes
    }

    /// The position of the member called `name`, if there is one.
    func index(of name: String) -> Int? { indexes[name] }

    static func == (left: GLSLStructure, right: GLSLStructure) -> Bool { left === right }

    /// Whether `other` declares the same structure under the same name and member names. A
    /// uniform whose type the caller describes is such a structure to the shader that declares it.
    func isCompatible(with other: GLSLStructure) -> Bool {
        self === other || (name == other.name && members.count == other.members.count
                           && zip(members, other.members).allSatisfy { $0.name == $1.name })
    }
}

/// A GLSL type the interpreter knows.
indirect enum GLSLType: Equatable {
    case void, float, int, bool, vec2, vec3, vec4, mat2, mat3, mat4, sampler2D
    case ivec2, ivec3, ivec4, bvec2, bvec3, bvec4
    /// A one-dimensional array of a fixed number of elements.
    case array(GLSLType, Int)
    case structure(GLSLStructure)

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
        case "ivec2": self = .ivec2
        case "ivec3": self = .ivec3
        case "ivec4": self = .ivec4
        case "bvec2": self = .bvec2
        case "bvec3": self = .bvec3
        case "bvec4": self = .bvec4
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
        case .vec2, .mat2, .ivec2, .bvec2: 2
        case .vec3, .mat3, .ivec3, .bvec3: 3
        case .vec4, .mat4, .ivec4, .bvec4: 4
        default: 0
        }
    }

    var isVector: Bool { self == .vec2 || self == .vec3 || self == .vec4 }
    var isMatrix: Bool { self == .mat2 || self == .mat3 || self == .mat4 }
    var isIntVector: Bool { self == .ivec2 || self == .ivec3 || self == .ivec4 }
    var isBoolVector: Bool { self == .bvec2 || self == .bvec3 || self == .bvec4 }

    static func vector(_ size: Int) -> GLSLType { size == 2 ? .vec2 : size == 3 ? .vec3 : .vec4 }
    static func matrix(_ size: Int) -> GLSLType { size == 2 ? .mat2 : size == 3 ? .mat3 : .mat4 }
    static func intVector(_ size: Int) -> GLSLType { size == 2 ? .ivec2 : size == 3 ? .ivec3 : .ivec4 }
    static func boolVector(_ size: Int) -> GLSLType { size == 2 ? .bvec2 : size == 3 ? .bvec3 : .bvec4 }
}

/// The kind of scalar a vector holds.
enum GLSLScalarKind { case float, int, bool }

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
    /// A vector of two to four integers; unused lanes are zero.
    case intVector(Int, SIMD4<Int32>)
    /// A vector of two to four booleans, each lane zero or one; unused lanes are zero.
    case boolVector(Int, SIMD4<Int32>)
    /// The elements of an array, at least one.
    case array([GLSLValue])
    /// The members of a structure, in the order of its declaration.
    case structure(GLSLStructure, [GLSLValue])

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
        case .ivec2, .ivec3, .ivec4: .intVector(type.dimension, SIMD4<Int32>())
        case .bvec2, .bvec3, .bvec4: .boolVector(type.dimension, SIMD4<Int32>())
        case let .array(element, count): .array(Array(repeating: zero(element), count: count))
        case let .structure(structure): .structure(structure, structure.members.map { zero($0.type) })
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
        case let .intVector(count, _): .intVector(count)
        case let .boolVector(count, _): .boolVector(count)
        case let .array(elements): .array(elements.first?.type ?? .void, elements.count)
        case let .structure(structure, _): .structure(structure)
        }
    }

    /// The kind and size of a vector value; nil for the rest.
    var vectorShape: (kind: GLSLScalarKind, count: Int)? {
        switch self {
        case let .vector(count, _): (.float, count)
        case let .intVector(count, _): (.int, count)
        case let .boolVector(count, _): (.bool, count)
        default: nil
        }
    }

    /// The components of a vector, each as a scalar value; nil for the rest.
    var scalarComponents: [GLSLValue]? {
        switch self {
        case let .vector(count, lanes): (0..<count).map { .float(lanes[$0]) }
        case let .intVector(count, lanes): (0..<count).map { .int(Int(lanes[$0])) }
        case let .boolVector(count, lanes): (0..<count).map { .bool(lanes[$0] != 0) }
        default: nil
        }
    }

    /// A scalar for one component, otherwise the vector of the scalars' kind. The scalars
    /// must all be of one kind.
    static func vector(of scalars: [GLSLValue]) -> GLSLValue? {
        guard (1...4).contains(scalars.count) else { return nil }
        if scalars.count == 1 { return scalars[0] }
        switch scalars[0] {
        case .float:
            var lanes = SIMD4<Float>()
            for (i, scalar) in scalars.enumerated() {
                guard case let .float(x) = scalar else { return nil }
                lanes[i] = x
            }
            return .vector(scalars.count, lanes)
        case .int:
            var lanes = SIMD4<Int32>()
            for (i, scalar) in scalars.enumerated() {
                guard case let .int(x) = scalar else { return nil }
                lanes[i] = Int32(truncatingIfNeeded: x)
            }
            return .intVector(scalars.count, lanes)
        case .bool:
            var lanes = SIMD4<Int32>()
            for (i, scalar) in scalars.enumerated() {
                guard case let .bool(x) = scalar else { return nil }
                lanes[i] = x ? 1 : 0
            }
            return .boolVector(scalars.count, lanes)
        default:
            return nil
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
        case let .intVector(count, lanes), let .boolVector(count, lanes): (0..<count).map { Float(lanes[$0]) }
        case let .matrix(size, matrix): (0..<size).flatMap { column in (0..<size).map { matrix[column][$0] } }
        default: scalar.map { [$0] } ?? []
        }
    }

    /// Integers widen to floats where the declared type asks for one, also inside arrays
    /// and structures.
    func coerced(to type: GLSLType) -> GLSLValue {
        switch (self, type) {
        case let (.int(x), .float): return .float(Float(x))
        case let (.float(x), .int): return .int(Int(pinning: x))
        case let (.array(elements), .array(element, _)): return .array(elements.map { $0.coerced(to: element) })
        case let (.structure(structure, values), .structure(target)) where structure.isCompatible(with: target):
            return .structure(target, zip(values, target.members).map { $0.coerced(to: $1.type) })
        default: return self
        }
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
