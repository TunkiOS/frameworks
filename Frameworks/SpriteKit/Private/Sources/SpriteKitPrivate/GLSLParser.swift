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
        "ivec2", "ivec3", "ivec4", "bvec2", "bvec3", "bvec4", "struct", "samplerCube", "mat2x2", "mat3x3", "mat4x4",
        "uint", "double", "dvec2", "dvec3", "dvec4",
    ]

    private func typeKeyword(_ token: GLSLToken) -> GLSLType? {
        token.kind == .identifier ? GLSLType(keyword: token.text) : nil
    }

    private func parseType() throws -> GLSLType {
        if Self.unsupportedTypes.contains(current.text) { throw fail("the type \(current.text) is not supported") }
        guard let type = typeKeyword(current) else { throw fail("expected a type but found '\(current.text)'") }
        position += 1
        return type
    }

    func parseProgram() throws {
        while current.kind != .end {
            if accept(";") { continue }
            if isWord("precision") { throw fail("precision statements are not accepted") }
            if isWord("struct") { throw fail("structures are not supported") }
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
            let name = try identifier()
            if isWord("(") {
                try parseFunction(returns: type, name: name)
                continue
            }
            try parseGlobalDeclarators(type: type, first: name, storage: storage)
        }
    }

    private func parseGlobalDeclarators(type: GLSLType, first: String, storage: String?) throws {
        var name = first
        while true {
            if isWord("[") { throw fail("arrays are not supported") }
            var initial: GLSLExpression?
            if accept("=") { initial = try parseAssignment() }
            let declaredByCaller = ["uniform", "attribute", "varying"].contains(storage ?? "")
            if declaredByCaller, globalNames[name] != nil {
                // The shader's own declaration of a value SpriteKit already provides.
            } else {
                let slot = declareGlobal(name, type)
                if let initial { initializers.append(.init(slot: slot, type: type, value: initial)) }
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
            let parameterType = try parseType()
            let slot = slotCount
            slotCount += 1
            if current.kind == .identifier { scopes[0][try identifier()] = slot }
            if isWord("[") { throw fail("arrays are not supported") }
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
        if Self.unsupportedTypes.contains(current.text) { return true }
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
        while accept("const") || Self.precisionQualifiers.contains(current.text) && accept(current.text) {}
        let type = try parseType()
        var declarations: [GLSLStatement] = []
        while true {
            let name = try identifier()
            if isWord("[") { throw fail("arrays are not supported") }
            let initial = accept("=") ? try parseAssignment() : nil
            let slot = slotCount
            slotCount += 1
            scopes[scopes.count - 1][name] = slot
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
    ]

    private func parseAssignment() throws -> GLSLExpression {
        let target = try parseConditional()
        guard current.kind == .punctuation, let op = Self.assignments[current.text] else {
            if current.text == "<<=" || current.text == ">>=" { throw fail("shifts are not supported") }
            return target
        }
        switch target {
        case .local, .global, .swizzle, .index: break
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

    private static let precedences: [String: (Int, GLSLBinaryOperator?)] = [
        "||": (1, nil), "^^": (2, .logicalXor), "&&": (3, nil),
        "==": (4, .equal), "!=": (4, .notEqual),
        "<": (5, .less), ">": (5, .greater), "<=": (5, .lessOrEqual), ">=": (5, .greaterOrEqual),
        "+": (6, .add), "-": (6, .subtract), "*": (7, .multiply), "/": (7, .divide), "%": (7, .remainder),
    ]

    private func parseBinary(_ minimum: Int) throws -> GLSLExpression {
        var left = try parseUnary()
        while current.kind == .punctuation {
            if ["&", "|", "^", "<<", ">>"].contains(current.text) { throw fail("bit operations are not supported") }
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
            throw fail("bit operations are not supported")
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
                result = .swizzle(result, try Self.components(of: name, line: current.line))
            } else if isWord("++") || isWord("--") {
                let delta = current.text == "++" ? 1 : -1
                position += 1
                result = .step(delta: delta, prefix: false, result)
            } else {
                return result
            }
        }
    }

    private static func components(of name: String, line: Int) throws -> [Int] {
        let sets = ["xyzw", "rgba", "stpq"].map { Array($0.utf8) }
        let letters = Array(name.utf8)
        guard (1...4).contains(letters.count),
              let set = sets.first(where: { $0.contains(letters[0]) }) else { throw GLSLError("unknown member \(name)", line: line) }
        return try letters.map { letter in
            guard let index = set.firstIndex(of: letter) else { throw GLSLError("unknown member \(name)", line: line) }
            return index
        }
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
