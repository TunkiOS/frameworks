/// A texture a shader samples: premultiplied RGBA bytes, the top row first.
struct GLSLImage {
    var width: Int
    var height: Int
    var pixels: [UInt8]

    /// The color at `coordinate`, whose y runs up from the bottom row: the four texels around
    /// it mixed by how near each is, with the edges clamped, or with `nearest` the texel it
    /// falls in. A missing or empty image is opaque white.
    func sample(_ coordinate: SIMD2<Float>, nearest: Bool = false) -> SIMD4<Float> {
        guard width > 0, height > 0, pixels.count >= width * height * 4 else { return SIMD4(repeating: 1) }
        let u = coordinate.x.isFinite ? coordinate.x : 0, v = coordinate.y.isFinite ? coordinate.y : 0
        // Texel space with rows running down; texel centers sit at half steps.
        let x = u * Float(width), y = (1 - v) * Float(height)
        if nearest { return texel(Self.cell(x), Self.cell(y)) }
        let left = (x - 0.5).rounded(.down), top = (y - 0.5).rounded(.down)
        let across = x - 0.5 - left, down = y - 0.5 - top
        let column = Self.cell(left), row = Self.cell(top)
        let upper = texel(column, row) * (1 - across) + texel(column + 1, row) * across
        let lower = texel(column, row + 1) * (1 - across) + texel(column + 1, row + 1) * across
        return upper * (1 - down) + lower * down
    }

    /// The whole texel a coordinate falls in, kept within a range any image fits so that
    /// far-off coordinates convert safely; ``texel(_:_:)`` clamps it to the image.
    private static func cell(_ coordinate: Float) -> Int {
        Int(Swift.min(Swift.max(coordinate.rounded(.down), -1), 16_777_216))
    }

    /// The texel at a column and row, each clamped to the image.
    private func texel(_ column: Int, _ row: Int) -> SIMD4<Float> {
        let x = Swift.min(Swift.max(column, 0), width - 1), y = Swift.min(Swift.max(row, 0), height - 1)
        let i = (y * width + x) * 4
        return SIMD4(Float(pixels[i]), Float(pixels[i + 1]), Float(pixels[i + 2]), Float(pixels[i + 3])) / 255
    }
}

/// Runs a ``GLSLProgram`` for one fragment at a time.
///
/// Set the program's uniforms and attributes with ``setInput(slot:_:)``, the texture
/// units with ``images``, then call ``run(...)`` for each pixel. Loops and calls draw on a
/// budget for each run; a run that spends it stops where it is and keeps the color written
/// so far. A fragment whose evaluation meets something the language forbids sets ``faulted``.
final class GLSLMachine {
    let program: GLSLProgram
    private var globals: [GLSLValue]
    private var locals: [GLSLValue] = []
    private var budget = 0
    private var depth = 0
    private var returnValue = GLSLValue.void

    /// The texture units; unit 0 is `u_texture`. A missing image samples as opaque white.
    var images: [GLSLImage?] = [nil]

    /// Whether any run has done something the language does not allow, such as adding a
    /// vector to a matrix. The values after it are meaningless.
    private(set) var faulted = false

    /// Steps allowed for one run: loop iterations and calls.
    static let stepLimit = 100_000
    private static let depthLimit = 24

    private enum Flow { case normal, breakLoop, continueLoop, returned, discarded, exhausted }

    init(program: GLSLProgram) {
        self.program = program
        globals = program.globalTypes.map { GLSLValue.zero($0) }
    }

    func setInput(slot: Int, _ value: GLSLValue) {
        guard globals.indices.contains(slot) else { return }
        globals[slot] = value.coerced(to: program.globalTypes[slot])
    }

    func setTime(_ time: Float, pathLength: Float, spriteSize: SIMD2<Float>) {
        globals[GLSLProgram.Slot.time] = .float(time)
        globals[GLSLProgram.Slot.pathLength] = .float(pathLength)
        globals[GLSLProgram.Slot.spriteSize] = .vector(2, SIMD4(spriteSize.x, spriteSize.y, 0, 0))
    }

    /// Shades one fragment: the color it writes, premultiplied, or nil when it is discarded.
    func run(fragCoord: SIMD4<Float>, texCoord: SIMD2<Float>, colorMix: SIMD4<Float>, pathDistance: Float) -> SIMD4<Float>? {
        globals[GLSLProgram.Slot.fragColor] = .vector(4, SIMD4())
        globals[GLSLProgram.Slot.fragCoord] = .vector(4, fragCoord)
        globals[GLSLProgram.Slot.texCoord] = .vector(2, SIMD4(texCoord.x, texCoord.y, 0, 0))
        globals[GLSLProgram.Slot.colorMix] = .vector(4, colorMix)
        globals[GLSLProgram.Slot.pathDistance] = .float(pathDistance)
        budget = Self.stepLimit
        depth = 0
        locals = []
        for initializer in program.initializers {
            globals[initializer.slot] = initial(eval(initializer.value), initializer.type)
        }
        discardRequested = false
        let flow = execute(function: program.mainIndex, arguments: [])
        if flow == .discarded || discardRequested { return nil }
        guard case let .vector(4, color) = globals[GLSLProgram.Slot.fragColor] else { return SIMD4() }
        return color
    }

    /// What `SKDefaultShading()` returns for the fragment being run.
    private func defaultShading() -> GLSLValue {
        guard case let .vector(_, uv) = globals[GLSLProgram.Slot.texCoord],
              case let .vector(_, mix) = globals[GLSLProgram.Slot.colorMix] else { return .vector(4, SIMD4()) }
        return .vector(4, sample(0, SIMD2(uv.x, uv.y)) * mix)
    }

    /// A texture unit's color at a coordinate, always mixed from the four nearest texels.
    ///
    /// QUIRK: a custom shader samples linearly whatever the texture's `filteringMode`, for
    /// `u_texture` and for texture uniforms alike, while the same texture drawn without a shader
    /// honours `.nearest`; observed by drawing a two-texel texture stretched over sixteen pixels
    /// through `SKView.texture(from:)` on macOS 27.0.1, pinned by
    /// `ShaderTests.shadersSampleLinearlyWhateverTheFiltering`.
    private func sample(_ unit: Int, _ coordinate: SIMD2<Float>) -> SIMD4<Float> {
        guard images.indices.contains(unit), let image = images[unit] else { return SIMD4(repeating: 1) }
        return image.sample(coordinate)
    }

    // MARK: - Functions

    private func execute(function index: Int, arguments: [GLSLValue]) -> Flow {
        let function = program.functions[index]
        guard let body = function.body, depth < Self.depthLimit else {
            faulted = true
            return .exhausted
        }
        let saved = locals
        locals = Array(repeating: .float(0), count: function.slotCount)
        for (parameter, argument) in zip(function.parameters, arguments) {
            locals[parameter.slot] = argument.coerced(to: parameter.type)
        }
        depth += 1
        var flow = Flow.normal
        for statement in body {
            flow = run(statement)
            if flow != .normal { break }
        }
        depth -= 1
        calleeFrame = locals
        locals = saved
        return flow
    }

    /// The frame of the function that ran last, for copying `out` parameters back.
    private var calleeFrame: [GLSLValue] = []

    private func call(_ candidates: [Int], _ argumentExpressions: [GLSLExpression]) -> GLSLValue {
        let values = argumentExpressions.map { eval($0) }
        let matching = candidates.first { index in
            let parameters = program.functions[index].parameters
            return parameters.count == values.count && zip(parameters, values).allSatisfy { $1.fits($0.type, widening: false) }
        } ?? candidates.first { index in
            let parameters = program.functions[index].parameters
            return parameters.count == values.count && zip(parameters, values).allSatisfy { $1.fits($0.type, widening: true) }
        }
        guard let index = matching else {
            faulted = true
            return .void
        }
        budget -= 1
        if budget < 0 { return .void }
        let function = program.functions[index]
        let saved = returnValue
        returnValue = .zero(function.returnType)
        let flow = execute(function: index, arguments: values)
        let result = returnValue.coerced(to: function.returnType)
        returnValue = saved
        if flow == .exhausted { budget = -1 }
        if flow == .discarded { discardRequested = true }
        let frame = calleeFrame
        for (parameter, expression) in zip(function.parameters, argumentExpressions) where parameter.direction != .input {
            if frame.indices.contains(parameter.slot) { store(frame[parameter.slot], in: expression) }
        }
        return result
    }

    /// Set when a called function discards the fragment.
    private var discardRequested = false

    // MARK: - Statements

    private func run(_ statement: GLSLStatement) -> Flow {
        if discardRequested { return .discarded }
        if budget < 0 { return .exhausted }
        switch statement {
        case let .expression(expression):
            _ = eval(expression)
            return discardRequested ? .discarded : .normal
        case let .declare(slot, type, initial):
            locals[slot] = initial.map { self.initial(eval($0), type) } ?? .zero(type)
            return .normal
        case let .block(statements):
            for statement in statements {
                let flow = run(statement)
                if flow != .normal { return flow }
            }
            return .normal
        case let .ifElse(condition, then, otherwise):
            if truth(eval(condition)) { return run(then) }
            return otherwise.map { run($0) } ?? .normal
        case let .forLoop(initial, condition, step, body):
            if let initial {
                let flow = run(initial)
                if flow != .normal { return flow }
            }
            while true {
                if let condition, !truth(eval(condition)) { return .normal }
                budget -= 1
                if budget < 0 { return .exhausted }
                let flow = run(body)
                if flow == .breakLoop { return .normal }
                if flow != .normal, flow != .continueLoop { return flow }
                if let step { _ = eval(step) }
            }
        case let .whileLoop(condition, body):
            while truth(eval(condition)) {
                budget -= 1
                if budget < 0 { return .exhausted }
                let flow = run(body)
                if flow == .breakLoop { return .normal }
                if flow != .normal, flow != .continueLoop { return flow }
            }
            return .normal
        case let .doWhile(body, condition):
            repeat {
                budget -= 1
                if budget < 0 { return .exhausted }
                let flow = run(body)
                if flow == .breakLoop { return .normal }
                if flow != .normal, flow != .continueLoop { return flow }
            } while truth(eval(condition))
            return .normal
        case let .returned(value):
            if let value { returnValue = eval(value) }
            return .returned
        case .breakLoop: return .breakLoop
        case .continueLoop: return .continueLoop
        case .discard: return .discarded
        }
    }

    /// The value a variable of `type` starts with when it is initialized with `value`. An
    /// array takes only an array of its own type and size.
    private func initial(_ value: GLSLValue, _ type: GLSLType) -> GLSLValue {
        if case .array = type, !value.fits(type, widening: false) {
            faulted = true
            return .zero(type)
        }
        return value.coerced(to: type)
    }

    private func truth(_ value: GLSLValue) -> Bool {
        if case let .bool(b) = value { return b }
        faulted = true
        return false
    }

    // MARK: - Expressions

    private func eval(_ expression: GLSLExpression) -> GLSLValue {
        switch expression {
        case let .constant(value): return value
        case let .local(slot): return locals[slot]
        case let .global(slot): return globals[slot]
        case let .unary(op, operand):
            return GLSLOperators.unary(op, eval(operand)) ?? fault()
        case let .binary(op, left, right):
            return GLSLOperators.binary(op, eval(left), eval(right)) ?? fault()
        case let .logical(isAnd, left, right):
            let first = truth(eval(left))
            if isAnd ? !first : first { return .bool(first) }
            return .bool(truth(eval(right)))
        case let .conditional(condition, then, otherwise):
            return truth(eval(condition)) ? eval(then) : eval(otherwise)
        case let .call(candidates, arguments):
            return call(candidates, arguments)
        case let .builtin(builtin, arguments):
            return evaluate(builtin, arguments.map { eval($0) })
        case let .construct(type, arguments):
            return construct(type, arguments.map { eval($0) })
        case let .member(base, name, swizzle):
            return member(eval(base), name, swizzle)
        case let .index(base, index):
            return element(eval(base), eval(index))
        case let .assign(op, target, valueExpression):
            let value = eval(valueExpression)
            var result = value
            if let op {
                guard let combined = GLSLOperators.binary(op, eval(target), value) else { return fault() }
                result = combined
            }
            store(result, in: target)
            return eval(target)
        case let .step(delta, prefix, target):
            let old = eval(target)
            guard let new = GLSLOperators.binary(.add, old, .int(delta)) else { return fault() }
            store(new, in: target)
            return prefix ? eval(target) : old
        case let .sequence(first, second):
            _ = eval(first)
            return eval(second)
        }
    }

    private func fault() -> GLSLValue {
        faulted = true
        return .float(0)
    }

    private func evaluate(_ builtin: GLSLBuiltin, _ arguments: [GLSLValue]) -> GLSLValue {
        switch builtin {
        case .texture2D, .texture:
            guard arguments.count >= 2, case let .sampler(unit) = arguments[0],
                  case let .vector(2, coordinate) = arguments[1] else { return fault() }
            return .vector(4, sample(unit, SIMD2(coordinate.x, coordinate.y)))
        case .SKDefaultShading:
            return defaultShading()
        default:
            return GLSLBuiltins.evaluate(builtin, arguments) ?? fault()
        }
    }

    /// A member of a structure, or the components of a vector that a swizzle names.
    private func member(_ base: GLSLValue, _ name: String, _ swizzle: [Int]?) -> GLSLValue {
        if case let .structure(structure, values) = base {
            guard let index = structure.index(of: name) else { return fault() }
            return values[index]
        }
        guard let swizzle else { return fault() }
        if case let .vector(count, lanes) = base {
            guard swizzle.allSatisfy({ $0 < count }) else { return fault() }
            var result = SIMD4<Float>()
            for (i, component) in swizzle.enumerated() { result[i] = lanes[component] }
            return .lanes(swizzle.count, result)
        }
        guard let scalars = base.scalarComponents, swizzle.allSatisfy({ $0 < scalars.count }),
              let result = GLSLValue.vector(of: swizzle.map { scalars[$0] }) else { return fault() }
        return result
    }

    /// An element of an array or vector, or a column of a matrix. An index past the end
    /// reads the last element, as the language leaves that case undefined.
    private func element(_ base: GLSLValue, _ index: GLSLValue) -> GLSLValue {
        guard case let .int(i) = index else { return fault() }
        func clamped(_ count: Int) -> Int { Swift.min(Swift.max(i, 0), count - 1) }
        switch base {
        case let .vector(count, lanes): return .float(lanes[clamped(count)])
        case let .intVector(count, lanes): return .int(Int(lanes[clamped(count)]))
        case let .boolVector(count, lanes): return .bool(lanes[clamped(count)] != 0)
        case let .matrix(size, matrix): return .vector(size, matrix[clamped(size)])
        case let .array(elements): return elements[clamped(elements.count)]
        default: return fault()
        }
    }

    // MARK: - Constructors

    private func construct(_ type: GLSLType, _ arguments: [GLSLValue]) -> GLSLValue {
        guard !arguments.isEmpty else { return fault() }
        switch type {
        case .float:
            return arguments[0].components.first.map { .float($0) } ?? fault()
        case .int:
            return arguments[0].components.first.map { .int(Int(pinning: $0)) } ?? fault()
        case .bool:
            return arguments[0].components.first.map { .bool($0 != 0) } ?? fault()
        case .vec2, .vec3, .vec4:
            let size = type.dimension
            let parts = arguments.flatMap(\.components)
            if parts.count == 1 && arguments.count == 1 { return .lanes(size, SIMD4(repeating: parts[0])).withZeroTail(size) }
            guard parts.count >= size else { return fault() }
            var result = SIMD4<Float>()
            for i in 0..<size { result[i] = parts[i] }
            return .vector(size, result)
        case .ivec2, .ivec3, .ivec4, .bvec2, .bvec3, .bvec4:
            let size = type.dimension
            let parts = arguments.flatMap(\.components)
            guard parts.count == 1 && arguments.count == 1 || parts.count >= size else { return fault() }
            var lanes = SIMD4<Int32>()
            for i in 0..<size {
                let part = parts[parts.count == 1 ? 0 : i]
                lanes[i] = type.isIntVector ? Int32(truncatingIfNeeded: Int(pinning: part)) : (part != 0 ? 1 : 0)
            }
            return type.isIntVector ? .intVector(size, lanes) : .boolVector(size, lanes)
        case let .array(element, count):
            guard arguments.count == count, arguments.allSatisfy({ $0.fits(element, widening: true) }) else { return fault() }
            return .array(arguments.map { $0.coerced(to: element) })
        case let .structure(structure):
            guard arguments.count == structure.members.count,
                  zip(arguments, structure.members).allSatisfy({ $0.fits($1.type, widening: true) }) else { return fault() }
            return .structure(structure, zip(arguments, structure.members).map { $0.coerced(to: $1.type) })
        case .mat2, .mat3, .mat4:
            let size = type.dimension
            if arguments.count == 1, case let .matrix(other, source) = arguments[0] {
                var result = GLSLMatrix.diagonal(size, 1)
                for column in 0..<Swift.min(size, other) {
                    for row in 0..<Swift.min(size, other) { result[column][row] = source[column][row] }
                }
                return .matrix(size, result)
            }
            let parts = arguments.flatMap(\.components)
            if parts.count == 1 && arguments.count == 1 { return .matrix(size, .diagonal(size, parts[0])) }
            guard parts.count >= size * size else { return fault() }
            var result = GLSLMatrix()
            for column in 0..<size { for row in 0..<size { result[column][row] = parts[column * size + row] } }
            return .matrix(size, result)
        default:
            return fault()
        }
    }

    // MARK: - Assignment

    /// Writes `value` into the variable, component or column that `target` names.
    private func store(_ value: GLSLValue, in target: GLSLExpression) {
        switch target {
        case let .local(slot):
            locals[slot] = value.coerced(to: locals[slot].type)
        case let .global(slot):
            globals[slot] = value.coerced(to: globals[slot].type)
        case let .member(base, name, swizzle):
            let container = eval(base)
            if case let .structure(structure, values) = container {
                guard let index = structure.index(of: name), value.fits(structure.members[index].type, widening: true) else {
                    faulted = true
                    return
                }
                var result = values
                result[index] = value.coerced(to: structure.members[index].type)
                store(.structure(structure, result), in: base)
                return
            }
            guard let swizzle, let shape = container.vectorShape, let old = container.scalarComponents,
                  swizzle.allSatisfy({ $0 < shape.count }), Set(swizzle).count == swizzle.count else {
                faulted = true
                return
            }
            // Each assigned component must be of the kind the vector holds; numbers widen to floats.
            let parts: [GLSLValue] = (value.scalarComponents ?? [value]).compactMap { part in
                switch (shape.kind, part) {
                case (.float, _): part.scalar.map { .float($0) }
                case (.int, .int), (.bool, .bool): part
                default: nil
                }
            }
            guard parts.count == swizzle.count else {
                faulted = true
                return
            }
            let new = parts
            var scalars = old
            for (i, component) in swizzle.enumerated() { scalars[component] = new[i] }
            guard let result = GLSLValue.vector(of: scalars) else { faulted = true; return }
            store(result, in: base)
        case let .index(base, indexExpression):
            guard case let .int(i) = eval(indexExpression) else {
                faulted = true
                return
            }
            switch eval(base) {
            case let .vector(count, lanes):
                guard let new = value.scalar, i >= 0, i < count else { faulted = true; return }
                var result = lanes
                result[i] = new
                store(.vector(count, result), in: base)
            case let .intVector(count, lanes):
                guard case let .int(new) = value, i >= 0, i < count else { faulted = true; return }
                var result = lanes
                result[i] = Int32(truncatingIfNeeded: new)
                store(.intVector(count, result), in: base)
            case let .boolVector(count, lanes):
                guard case let .bool(new) = value, i >= 0, i < count else { faulted = true; return }
                var result = lanes
                result[i] = new ? 1 : 0
                store(.boolVector(count, result), in: base)
            case let .matrix(size, matrix):
                guard case let .vector(count, column) = value, count == size, i >= 0, i < size else { faulted = true; return }
                var result = matrix
                result[i] = column
                store(.matrix(size, result), in: base)
            case let .array(elements):
                guard i >= 0, i < elements.count, value.type == elements[0].type || value.fits(elements[0].type, widening: true) else {
                    faulted = true
                    return
                }
                var result = elements
                result[i] = value.coerced(to: elements[0].type)
                store(.array(result), in: base)
            default:
                faulted = true
            }
        default:
            faulted = true
        }
    }
}

private extension GLSLValue {
    /// A vector whose lanes beyond `count` are zero, as every vector value is kept.
    func withZeroTail(_ count: Int) -> GLSLValue {
        guard case let .vector(_, lanes) = self else { return self }
        var result = SIMD4<Float>()
        for i in 0..<count { result[i] = lanes[i] }
        return .vector(count, result)
    }
}
