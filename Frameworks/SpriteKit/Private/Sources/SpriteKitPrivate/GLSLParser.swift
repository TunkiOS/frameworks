/// A shader source, parsed. The program is immutable; run it with a ``GLSLMachine``.
///
/// SpriteKit's inputs are declared before the source is read: the globals below, then the
/// uniforms and attributes the shader declares, each reachable by name without a
/// declaration in the source. A source may declare any of them again.
final class GLSLProgram {

    /// A uniform or attribute the caller sets, by name and type.
    struct Input: Equatable {
        var name: String
        var type: GLSLType
    }

    struct Initializer {
        var slot: Int
        var type: GLSLType
        var value: GLSLExpression
    }

    /// Slots of the predefined globals.
    enum Slot {
        static let fragColor = 0
        static let fragCoord = 1
        static let texCoord = 2
        static let colorMix = 3
        static let pathDistance = 4
        static let time = 5
        static let pathLength = 6
        static let spriteSize = 7
        static let texture = 8
    }

    static let predefined: [(name: String, type: GLSLType)] = [
        ("gl_FragColor", .vec4), ("gl_FragCoord", .vec4), ("v_tex_coord", .vec2), ("v_color_mix", .vec4),
        ("v_path_distance", .float), ("u_time", .float), ("u_path_length", .float), ("u_sprite_size", .vec2),
        ("u_texture", .sampler2D),
    ]

    let globalTypes: [GLSLType]
    let initializers: [Initializer]
    let functions: [GLSLFunction]
    let mainIndex: Int
    /// The slot of each uniform and each attribute passed to `init`, in order.
    let uniformSlots: [Int]
    let attributeSlots: [Int]

    /// Parses `source` as a fragment shader with the given uniforms and attributes.
    init(source: String, uniforms: [Input] = [], attributes: [Input] = []) throws {
        let parser = GLSLParser(tokens: try GLSLLexer.tokens(source))
        for (name, type) in Self.predefined { parser.declareGlobal(name, type) }
        var uniformSlots: [Int] = [], attributeSlots: [Int] = []
        for input in uniforms { uniformSlots.append(parser.declareGlobal(input.name, input.type)) }
        for input in attributes { attributeSlots.append(parser.declareGlobal(input.name, input.type)) }
        try parser.parseProgram()
        guard let main = parser.functionIndexes["main"]?.first(where: {
            parser.functions[$0].parameters.isEmpty && parser.functions[$0].body != nil
        }) else { throw GLSLError("there is no main function") }
        globalTypes = parser.globalTypes
        initializers = parser.initializers
        functions = parser.functions
        mainIndex = main
        self.uniformSlots = uniformSlots
        self.attributeSlots = attributeSlots
    }
}

/// Recursive-descent parser for the supported subset of GLSL ES 1.00.
final class GLSLParser {
    private var tokens: [GLSLToken]
    private var position = 0
    private(set) var globalNames: [String: Int] = [:]
    private(set) var globalTypes: [GLSLType] = []
    private(set) var initializers: [GLSLProgram.Initializer] = []
    private(set) var functions: [GLSLFunction] = []
    private(set) var functionIndexes: [String: [Int]] = [:]
    private var scopes: [[String: Int]] = []
    private var slotCount = 0
    private var returnType = GLSLType.void
    private var structures: [String: GLSLStructure] = [:]
    private var structureMemberNames: Set<String> = []
    /// Values of the integer constants declared so far, for sizes of arrays.
    private var globalConstants: [Int: Int] = [:]
    private var localConstants: [Int: Int] = [:]
    private static let arrayLimit = 4096

    init(tokens: [GLSLToken]) { self.tokens = tokens }

    @discardableResult
    func declareGlobal(_ name: String, _ type: GLSLType) -> Int {
        if let existing = globalNames[name] { return existing }
        globalNames[name] = globalTypes.count
        globalTypes.append(type)
        return globalTypes.count - 1
    }

    // MARK: - Tokens

    private var current: GLSLToken { tokens[position] }

    private func fail(_ message: String) -> GLSLError { GLSLError(message, line: max(current.line, 0)) }

    private func isWord(_ text: String) -> Bool {
        let token = current
        return (token.kind == .punctuation || token.kind == .identifier) && token.text == text
    }

    private func accept(_ text: String) -> Bool {
        guard isWord(text) else { return false }
        position += 1
        return true
    }

    private func expect(_ text: String) throws {
        guard accept(text) else {
            throw fail("expected '\(text)' but found '\(current.kind == .end ? "end of source" : current.text)'")
        }
    }

    private func identifier() throws -> String {
        guard current.kind == .identifier else { throw fail("expected a name") }
        position += 1
        return tokens[position - 1].text
    }

    // MARK: - Declarations

    private static let precisionQualifiers: Set<String> = ["lowp", "mediump", "highp"]
    private static let unsupportedTypes: Set<String> = [
        "samplerCube", "mat2x2", "mat3x3", "mat4x4", "uint", "double", "dvec2", "dvec3", "dvec4",
    ]

    /// The type a word names: a built-in type or a structure declared earlier.
    private func typeKeyword(_ token: GLSLToken) -> GLSLType? {
        guard token.kind == .identifier else { return nil }
        if let type = GLSLType(keyword: token.text) { return type }
        return structures[token.text].map { .structure($0) }
    }

    /// A type, which may be an array type such as `float[3]` or `float[2][3]`.
    private func parseType() throws -> GLSLType {
        let type: GLSLType
        if isWord("struct") {
            type = .structure(try parseStructure())
        } else {
            if Self.unsupportedTypes.contains(current.text) { throw fail("the type \(current.text) is not supported") }
            guard let named = typeKeyword(current) else { throw fail("expected a type but found '\(current.text)'") }
            position += 1
            type = named
        }
        return try parseArraySuffix(type)
    }

    /// `struct name { members }`, which declares the structure.
    private func parseStructure() throws -> GLSLStructure {
        try expect("struct")
        var name = ""
        if current.kind == .identifier {
            name = try identifier()
            if structures[name] != nil || GLSLType(keyword: name) != nil { throw fail("the type \(name) is declared twice") }
        }
        try expect("{")
        var members: [(name: String, type: GLSLType)] = []
        while !isWord("}") {
            guard current.kind != .end else { throw fail("the structure \(name) is not closed") }
            while Self.precisionQualifiers.contains(current.text) { position += 1 }
            let type = try parseType()
            repeat {
                let member = try identifier()
                if members.contains(where: { $0.name == member }) { throw fail("the structure \(name) has two members called \(member)") }
                members.append((member, try parseArraySuffix(type)))
            } while accept(",")
            try expect(";")
        }
        position += 1
        guard !members.isEmpty else { throw fail("the structure \(name) has no members") }
        let structure = GLSLStructure(name: name, members: members)
        if !name.isEmpty { structures[name] = structure }
        for member in members { structureMemberNames.insert(member.name) }
        return structure
    }

    /// `type` followed by any number of `[size]`, such as the declarator `name[2][3]`.
    private func parseArraySuffix(_ type: GLSLType) throws -> GLSLType {
        guard accept("[") else { return type }
        return try Self.nest(type, in: parseArraySizes(first: try parseArraySize()))
    }

    /// An array of arrays, as later versions of the language describe them (OpenGL ES Shading
    /// Language 3.10, section 4.1.9): the first size is the outermost, so `float[2][3]` is two
    /// arrays of three floats, and sizes after the name of a declared array type come before
    /// that type's own, so `float[3] a[2]` is the same type.
    private static func nest(_ element: GLSLType, in sizes: [Int]) -> GLSLType {
        sizes.reversed().reduce(element) { .array($0, $1) }
    }

    /// `first`, then the sizes of any more `[size]` that follow.
    private func parseArraySizes(first: Int) throws -> [Int] {
        var sizes = [first]
        while accept("[") { sizes.append(try parseArraySize()) }
        return sizes
    }

    /// The size between the brackets of an array, through the `]`. With `unsized`, empty
    /// brackets are accepted and give zero, for the initializer to settle.
    private func parseArraySize(unsized: Bool = false) throws -> Int {
        if unsized, accept("]") { return 0 }
        let size = try parseExpression()
        try expect("]")
        guard let count = constantInteger(size) else { throw fail("the size of an array must be a constant integer") }
        guard count > 0, count <= Self.arrayLimit else { throw fail("an array has from 1 to \(Self.arrayLimit) elements") }
        return count
    }

    /// The type of a variable's declarator, `name`, `name[size]` or, when an initializer
    /// follows, `name[]`; then its initializer, if it has one. An array without a size takes
    /// the size of its initializer.
    private func parseDeclarator(_ declaredType: GLSLType) throws -> (type: GLSLType, initial: GLSLExpression?) {
        var type = declaredType
        if accept("[") {
            // Only the outermost size may be left for the initializer.
            let first = try parseArraySize(unsized: isWord("]"))
            type = Self.nest(declaredType, in: try parseArraySizes(first: first))
            if case .array(_, 0) = type, !isWord("=") { throw fail("an array without a size needs a list of its elements") }
        }
        guard accept("=") else { return (type, nil) }
        let initial = try parseInitializer(for: type)
        if case let .array(element, 0) = type {
            guard case let .construct(.array(_, count), _) = initial else { throw fail("an array without a size needs a list of its elements") }
            type = .array(element, count)
        }
        return (type, initial)
    }

    /// The value a declarator is initialized with: an expression or, in braces, the elements
    /// of an array or the members of a structure.
    private func parseInitializer(for type: GLSLType) throws -> GLSLExpression {
        guard accept("{") else {
            let start = position
            let value = try parseAssignment()
            if case let .array(element, count) = type {
                switch value {
                case .constant, .unary, .binary, .logical, .builtin:
                    position = start
                    throw fail("an array is initialized with an array")
                case let .construct(.array(otherElement, otherCount), _):
                    guard otherElement == element, count == 0 || otherCount == count else {
                        position = start
                        throw fail("the array initializer has another type")
                    }
                case .construct:
                    position = start
                    throw fail("an array is initialized with an array")
                default:
                    break
                }
            }
            return value
        }
        var elements: [GLSLExpression] = []
        switch type {
        case let .array(element, count):
            repeat {
                if isWord("}") { break }
                elements.append(try parseInitializer(for: element))
            } while accept(",")
            try expect("}")
            guard !elements.isEmpty, count == 0 || elements.count == count else { throw fail("the list has \(elements.count) elements for an array of \(count)") }
            return .construct(.array(element, elements.count), elements)
        case let .structure(structure):
            repeat {
                if isWord("}") { break }
                guard elements.count < structure.members.count else { throw fail("the list has more values than \(structure.name) has members") }
                elements.append(try parseInitializer(for: structure.members[elements.count].type))
            } while accept(",")
            try expect("}")
            guard elements.count == structure.members.count else { throw fail("the list has fewer values than \(structure.name) has members") }
            return .construct(type, elements)
        default:
            throw fail("a list in braces initializes only arrays and structures")
        }
    }

    /// The value of an expression made of integer literals, constants and operators.
    private func constantInteger(_ expression: GLSLExpression) -> Int? {
        switch expression {
        case let .constant(.int(x)): return x
        case let .global(slot): return globalConstants[slot]
        case let .local(slot): return localConstants[slot]
        case let .unary(op, operand):
            guard let x = constantInteger(operand), let value = GLSLOperators.unary(op, .int(x)), case let .int(result) = value else { return nil }
            return result
        case let .binary(op, left, right):
            guard let x = constantInteger(left), let y = constantInteger(right),
                  let value = GLSLOperators.binary(op, .int(x), .int(y)), case let .int(result) = value else { return nil }
            return result
        default: return nil
        }
    }

    func parseProgram() throws {
        while current.kind != .end {
            if accept(";") { continue }
            // QUIRK: SpriteKit's own compiler rejects a precision statement: a shader that has one
            // fails to compile and logs "unknown type name 'precision'". Observed by compiling
            // `precision mediump float;` and `precision highp int;` through SKShader and SKRenderer
            // on macOS 27 (Darwin 27.0.0); pinned by `precisionStatementsAreRejected`.
            if isWord("precision") { throw fail("precision statements are not accepted") }
            var storage: String?
            while true {
                if isWord("uniform") || isWord("attribute") || isWord("varying") || isWord("const") {
                    storage = current.text
                    position += 1
                } else if Self.precisionQualifiers.contains(current.text) || isWord("invariant") {
                    position += 1
                } else {
                    break
                }
            }
            let type = try parseType()
            // A structure declaration with no variables.
            if case .structure = type, accept(";") { continue }
            let name = try identifier()
            if isWord("(") {
                try parseFunction(returns: type, name: name)
                continue
            }
            try parseGlobalDeclarators(type: type, first: name, storage: storage)
        }
    }

    private func parseGlobalDeclarators(type declaredType: GLSLType, first: String, storage: String?) throws {
        var name = first
        while true {
            let (type, initial) = try parseDeclarator(declaredType)
            let declaredByCaller = ["uniform", "attribute", "varying"].contains(storage ?? "")
            if declaredByCaller, globalNames[name] != nil {
                // The shader's own declaration of a value SpriteKit already provides.
            } else {
                let slot = declareGlobal(name, type)
                if let initial {
                    initializers.append(.init(slot: slot, type: type, value: initial))
                    if storage == "const", type == .int, let value = constantInteger(initial) { globalConstants[slot] = value }
                }
            }
            if accept(",") { name = try identifier(); continue }
            try expect(";")
            return
        }
    }

    private func parseFunction(returns type: GLSLType, name: String) throws {
        try expect("(")
        scopes = [[:]]
        slotCount = 0
        localConstants = [:]
        var parameters: [GLSLParameter] = []
        if isWord("void"), tokens[position + 1].text == ")" { position += 1 }
        while !isWord(")") {
            var direction = GLSLParameter.Direction.input
            while true {
                if accept("const") || accept("in") {
                    continue
                } else if accept("out") {
                    direction = .output
                } else if accept("inout") {
                    direction = .inputOutput
                } else if Self.precisionQualifiers.contains(current.text) {
                    position += 1
                } else {
                    break
                }
            }
            var parameterType = try parseType()
            let slot = slotCount
            slotCount += 1
            if current.kind == .identifier { scopes[0][try identifier()] = slot }
            parameterType = try parseArraySuffix(parameterType)
            parameters.append(GLSLParameter(type: parameterType, direction: direction, slot: slot))
            if !accept(",") { break }
        }
        try expect(")")
        let types = parameters.map(\.type)
        var index = functionIndexes[name]?.first { functions[$0].parameters.map(\.type) == types }
        if let existing = index, functions[existing].returnType != type {
            throw fail("\(name) is declared again with another return type")
        }
        if index == nil {
            functions.append(GLSLFunction(name: name, returnType: type, parameters: parameters, body: nil, slotCount: slotCount))
            index = functions.count - 1
            functionIndexes[name, default: []].append(index!)
        }
        let target = index!
        if accept(";") { return }
        guard functions[target].body == nil else { throw fail("\(name) is defined twice") }
        // The parameters' slots follow the order of this declaration, which names them.
        functions[target].parameters = parameters
        returnType = type
        try expect("{")
        var body: [GLSLStatement] = []
        while !isWord("}") {
            guard current.kind != .end else { throw fail("the function \(name) is not closed") }
            body.append(try parseStatement())
        }
        position += 1
        functions[target].body = body
        functions[target].slotCount = slotCount
        scopes = []
    }

    // MARK: - Statements

    private func isDeclarationStart() -> Bool {
        if isWord("const") || Self.precisionQualifiers.contains(current.text) { return true }
        if Self.unsupportedTypes.contains(current.text) || isWord("struct") { return true }
        guard typeKeyword(current) != nil else { return false }
        return tokens[position + 1].text != "("
    }

    private func parseScoped() throws -> GLSLStatement {
        scopes.append([:])
        defer { scopes.removeLast() }
        return try parseStatement()
    }

    private func parseStatement() throws -> GLSLStatement {
        if accept("{") {
            scopes.append([:])
            defer { scopes.removeLast() }
            var statements: [GLSLStatement] = []
            while !isWord("}") {
                guard current.kind != .end else { throw fail("a block is not closed") }
                statements.append(try parseStatement())
            }
            position += 1
            return .block(statements)
        }
        if accept(";") { return .block([]) }
        if current.kind == .identifier {
            switch current.text {
            case "if":
                position += 1
                try expect("(")
                let condition = try parseExpression()
                try expect(")")
                let then = try parseScoped()
                let otherwise = accept("else") ? try parseScoped() : nil
                return .ifElse(condition, then, otherwise)
            case "for":
                position += 1
                try expect("(")
                scopes.append([:])
                defer { scopes.removeLast() }
                var initial: GLSLStatement?
                if !accept(";") {
                    if isDeclarationStart() {
                        initial = try parseDeclaration()
                    } else {
                        initial = .expression(try parseExpression())
                        try expect(";")
                    }
                }
                let condition = isWord(";") ? nil : try parseExpression()
                try expect(";")
                let step = isWord(")") ? nil : try parseExpression()
                try expect(")")
                return .forLoop(initial: initial, condition: condition, step: step, body: try parseScoped())
            case "while":
                position += 1
                try expect("(")
                let condition = try parseExpression()
                try expect(")")
                return .whileLoop(condition, try parseScoped())
            case "do":
                position += 1
                let body = try parseScoped()
                try expect("while")
                try expect("(")
                let condition = try parseExpression()
                try expect(")")
                try expect(";")
                return .doWhile(body, condition)
            case "return":
                position += 1
                if accept(";") { return .returned(nil) }
                let value = try parseExpression()
                try expect(";")
                return .returned(value)
            case "break":
                position += 1
                try expect(";")
                return .breakLoop
            case "continue":
                position += 1
                try expect(";")
                return .continueLoop
            case "discard":
                position += 1
                try expect(";")
                return .discard
            case "precision":
                // QUIRK: rejected inside a function too; see the same check in `parseProgram`.
                throw fail("precision statements are not accepted")
            default:
                if isDeclarationStart() { return try parseDeclaration() }
            }
        }
        let expression = try parseExpression()
        try expect(";")
        return .expression(expression)
    }

    /// A local declaration, through its semicolon.
    private func parseDeclaration() throws -> GLSLStatement {
        var isConstant = false
        while true {
            if accept("const") { isConstant = true } else if Self.precisionQualifiers.contains(current.text) { position += 1 } else { break }
        }
        let declaredType = try parseType()
        // A structure declaration with no variables.
        if case .structure = declaredType, accept(";") { return .block([]) }
        var declarations: [GLSLStatement] = []
        while true {
            let name = try identifier()
            let (type, initial) = try parseDeclarator(declaredType)
            let slot = slotCount
            slotCount += 1
            scopes[scopes.count - 1][name] = slot
            if isConstant, type == .int, let initial, let value = constantInteger(initial) { localConstants[slot] = value }
            declarations.append(.declare(slot: slot, type: type, initial: initial))
            if !accept(",") { break }
        }
        try expect(";")
        return .block(declarations)
    }

    // MARK: - Expressions

    func parseExpression() throws -> GLSLExpression {
        var result = try parseAssignment()
        while accept(",") { result = .sequence(result, try parseAssignment()) }
        return result
    }

    private static let assignments: [String: GLSLBinaryOperator?] = [
        "=": nil, "+=": .add, "-=": .subtract, "*=": .multiply, "/=": .divide, "%=": .remainder,
        "&=": .bitAnd, "|=": .bitOr, "^=": .bitXor, "<<=": .shiftLeft, ">>=": .shiftRight,
    ]

    private func parseAssignment() throws -> GLSLExpression {
        let target = try parseConditional()
        guard current.kind == .punctuation, let op = Self.assignments[current.text] else { return target }
        switch target {
        case .local, .global, .member, .index: break
        default: throw fail("the left side of an assignment must be a variable")
        }
        position += 1
        return .assign(op, target, try parseAssignment())
    }

    private func parseConditional() throws -> GLSLExpression {
        let condition = try parseBinary(1)
        guard accept("?") else { return condition }
        let then = try parseExpression()
        try expect(":")
        return .conditional(condition, then, try parseAssignment())
    }

    /// Binary operators by how tightly they bind, loosest first, as the language's operator
    /// table orders them; the bit operators sit between the logical and the equality ones.
    private static let precedences: [String: (Int, GLSLBinaryOperator?)] = [
        "||": (1, nil), "^^": (2, .logicalXor), "&&": (3, nil),
        "|": (4, .bitOr), "^": (5, .bitXor), "&": (6, .bitAnd),
        "==": (7, .equal), "!=": (7, .notEqual),
        "<": (8, .less), ">": (8, .greater), "<=": (8, .lessOrEqual), ">=": (8, .greaterOrEqual),
        "<<": (9, .shiftLeft), ">>": (9, .shiftRight),
        "+": (10, .add), "-": (10, .subtract), "*": (11, .multiply), "/": (11, .divide), "%": (11, .remainder),
    ]

    private func parseBinary(_ minimum: Int) throws -> GLSLExpression {
        var left = try parseUnary()
        while current.kind == .punctuation {
            guard let (level, op) = Self.precedences[current.text], level >= minimum else { break }
            let symbol = current.text
            position += 1
            let right = try parseBinary(level + 1)
            if let op {
                left = .binary(op, left, right)
            } else {
                left = .logical(isAnd: symbol == "&&", left, right)
            }
        }
        return left
    }

    private func parseUnary() throws -> GLSLExpression {
        guard current.kind == .punctuation else { return try parsePostfix() }
        switch current.text {
        case "-":
            position += 1
            let operand = try parseUnary()
            if case let .constant(value) = operand, let folded = GLSLOperators.unary(.negate, value) { return .constant(folded) }
            return .unary(.negate, operand)
        case "+":
            position += 1
            return try parseUnary()
        case "!":
            position += 1
            return .unary(.not, try parseUnary())
        case "++", "--":
            let delta = current.text == "++" ? 1 : -1
            position += 1
            return .step(delta: delta, prefix: true, try parseUnary())
        case "~":
            position += 1
            return .unary(.complement, try parseUnary())
        default:
            return try parsePostfix()
        }
    }

    private func parsePostfix() throws -> GLSLExpression {
        var result = try parsePrimary()
        while true {
            if accept("[") {
                let index = try parseExpression()
                try expect("]")
                result = .index(result, index)
            } else if accept(".") {
                let name = try identifier()
                let swizzle = Self.components(of: name)
                if swizzle == nil, !structureMemberNames.contains(name) { throw fail("unknown member \(name)") }
                result = .member(result, name: name, swizzle: swizzle)
            } else if isWord("++") || isWord("--") {
                let delta = current.text == "++" ? 1 : -1
                position += 1
                result = .step(delta: delta, prefix: false, result)
            } else {
                return result
            }
        }
    }

    /// The lanes a swizzle names, or nil when the name is not one: one to four letters of
    /// a single set of `xyzw`, `rgba` or `stpq`.
    private static func components(of name: String) -> [Int]? {
        let sets = ["xyzw", "rgba", "stpq"].map { Array($0.utf8) }
        let letters = Array(name.utf8)
        guard (1...4).contains(letters.count), let set = sets.first(where: { $0.contains(letters[0]) }) else { return nil }
        let indexes = letters.compactMap { set.firstIndex(of: $0) }
        return indexes.count == letters.count ? indexes : nil
    }

    private func parseArguments() throws -> [GLSLExpression] {
        try expect("(")
        var arguments: [GLSLExpression] = []
        if accept(")") { return arguments }
        // `f(void)` is a call with no arguments.
        if isWord("void"), tokens[position + 1].text == ")" { position += 2; return arguments }
        repeat { arguments.append(try parseAssignment()) } while accept(",")
        try expect(")")
        return arguments
    }

    private func parsePrimary() throws -> GLSLExpression {
        let token = current
        switch token.kind {
        case .integer:
            position += 1
            return .constant(.int(Int(pinning: Float(token.value))))
        case .number:
            position += 1
            return .constant(.float(Float(token.value)))
        case .punctuation:
            guard accept("(") else { throw fail("unexpected '\(token.text)'") }
            let inner = try parseExpression()
            try expect(")")
            return inner
        case .end:
            throw fail("the source ends in the middle of an expression")
        case .identifier:
            break
        }
        if token.text == "true" || token.text == "false" {
            position += 1
            return .constant(.bool(token.text == "true"))
        }
        if Self.unsupportedTypes.contains(token.text) { throw fail("the type \(token.text) is not supported") }
        if let element = typeKeyword(token), tokens[position + 1].text == "[" {
            // An array constructor, `float[3](...)`, or `float[](...)` sized by its arguments;
            // further sizes, `float[2][3](...)`, make it an array of arrays.
            position += 2
            let sizes = try parseArraySizes(first: try parseArraySize(unsized: isWord("]")))
            let count = sizes[0]
            let element = Self.nest(element, in: Array(sizes.dropFirst()))
            let arguments = try parseArguments()
            guard !arguments.isEmpty, count == 0 || arguments.count == count else {
                throw GLSLError("the constructor of an array of \(count) has \(arguments.count) elements", line: token.line)
            }
            return .construct(.array(element, arguments.count), arguments)
        }
        let isCall = tokens[position + 1].text == "(" && tokens[position + 1].kind == .punctuation
        if let type = typeKeyword(token), isCall {
            position += 1
            return .construct(type, try parseArguments())
        }
        if isCall {
            position += 1
            let arguments = try parseArguments()
            if let candidates = functionIndexes[token.text] { return .call(candidates, arguments) }
            if let builtin = GLSLBuiltin(rawValue: token.text) { return .builtin(builtin, arguments) }
            throw GLSLError("unknown function \(token.text)", line: token.line)
        }
        position += 1
        for scope in scopes.reversed() {
            if let slot = scope[token.text] { return .local(slot) }
        }
        if let slot = globalNames[token.text] { return .global(slot) }
        throw GLSLError("unknown name \(token.text)", line: token.line)
    }
}
