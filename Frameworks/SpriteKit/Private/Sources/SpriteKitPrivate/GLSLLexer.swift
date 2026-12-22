/// A source that the shader interpreter cannot read or does not support.
public struct GLSLError: Error, CustomStringConvertible, Equatable {
    public var message: String
    /// The line of the source, counting from one; zero when no line applies.
    public var line: Int

    public init(_ message: String, line: Int = 0) {
        self.message = message
        self.line = line
    }

    public var description: String { line > 0 ? "line \(line): \(message)" : message }
}

/// A word, number or punctuation mark of a shader source.
struct GLSLToken {
    enum Kind { case identifier, integer, number, punctuation, end }
    var kind: Kind
    var text: String
    var value: Double = 0
    var line: Int
    /// Whether no white space separates the token from the one before it.
    var tight = false
}

/// A name defined with `#define`: replaced by its body, and when `parameters` is given,
/// only where it is followed by an argument list.
struct GLSLMacro {
    var parameters: [String]?
    var body: [GLSLToken]
}

/// Turns a shader source into tokens: removes comments, applies the preprocessor lines the
/// subset knows (`#define` of names and of macros with parameters, `#undef`, `#ifdef`,
/// `#ifndef`, `#if`, `#elif`, `#else`, `#endif`, `#error`; `#version`, `#extension`,
/// `#pragma` and `#line` are ignored) and substitutes the defined names and the predefined
/// `__LINE__` and `__VERSION__`. The source is read as ASCII bytes.
enum GLSLLexer {

    /// The most tokens one source may expand to.
    private static let expansionLimit = 200_000

    static func tokens(_ source: String) throws -> [GLSLToken] {
        let lines = stripComments(Array(source.utf8))
        var macros: [String: GLSLMacro] = [:]
        var conditions: [(parentActive: Bool, active: Bool, taken: Bool)] = []
        var active = true
        var result: [GLSLToken] = []
        /// Tokens read since the last directive that changes the macros; expanded together,
        /// so that a macro's arguments may continue on the next line.
        var pending: [GLSLToken] = []
        var produced = 0
        func flush() throws {
            try expand(pending, macros: macros, hidden: [], into: &result, produced: &produced, depth: 0)
            pending = []
        }
        var number = 0
        for bytes in lines {
            number += 1
            let trimmed = bytes.drop { $0 == 0x20 || $0 == 0x09 }
            if trimmed.first == 0x23 {
                let directive = try tokenize(Array(trimmed.dropFirst()), line: number)
                guard let name = directive.first, name.kind == .identifier || name.kind == .integer else { continue }
                let rest = Array(directive.dropFirst())
                switch name.text {
                case "ifdef", "ifndef":
                    guard let macro = rest.first else { throw GLSLError("#\(name.text) needs a name", line: number) }
                    let defined = macros[macro.text] != nil
                    let take = active && (name.text == "ifdef") == defined
                    conditions.append((active, take, take))
                    active = take
                case "if":
                    let take = try active && evaluate(rest, macros: macros, line: number)
                    conditions.append((active, take, take))
                    active = take
                case "elif":
                    guard var top = conditions.popLast() else { throw GLSLError("#elif without #if", line: number) }
                    let take = try top.parentActive && !top.taken && evaluate(rest, macros: macros, line: number)
                    top.active = take
                    top.taken = top.taken || take
                    conditions.append(top)
                    active = take
                case "else":
                    guard var top = conditions.popLast() else { throw GLSLError("#else without #if", line: number) }
                    top.active = top.parentActive && !top.taken
                    top.taken = true
                    conditions.append(top)
                    active = top.active
                case "endif":
                    guard let top = conditions.popLast() else { throw GLSLError("#endif without #if", line: number) }
                    active = top.parentActive
                case "define" where active:
                    try flush()
                    guard let macro = rest.first, macro.kind == .identifier else {
                        throw GLSLError("#define needs a name", line: number)
                    }
                    macros[macro.text] = try definition(Array(rest.dropFirst()), line: number)
                case "undef" where active:
                    try flush()
                    guard let macro = rest.first, macro.kind == .identifier else {
                        throw GLSLError("#undef needs a name", line: number)
                    }
                    macros[macro.text] = nil
                case "define", "undef", "version", "extension", "pragma", "line":
                    break
                case "error" where active:
                    let message = rest.map(\.text).joined(separator: " ")
                    throw GLSLError(message.isEmpty ? "#error" : "#error \(message)", line: number)
                case "error":
                    break
                default:
                    if active { throw GLSLError("unsupported directive #\(name.text)", line: number) }
                }
                continue
            }
            guard active else { continue }
            pending += try tokenize(bytes, line: number)
        }
        if !conditions.isEmpty { throw GLSLError("#if without #endif", line: number) }
        try flush()
        result.append(GLSLToken(kind: .end, text: "", line: number))
        return result
    }

    /// The macro a `#define` makes from the tokens after its name.
    private static func definition(_ tokens: [GLSLToken], line: Int) throws -> GLSLMacro {
        // A macro with parameters has its parenthesis right after the name.
        guard let open = tokens.first, open.text == "(", open.kind == .punctuation, open.tight else {
            return GLSLMacro(parameters: nil, body: tokens)
        }
        var parameters: [String] = []
        var index = 1
        if tokens.count > index, tokens[index].text == ")" {
            index += 1
        } else {
            while true {
                guard index < tokens.count, tokens[index].kind == .identifier else {
                    throw GLSLError("a macro's parameter list is malformed", line: line)
                }
                if parameters.contains(tokens[index].text) { throw GLSLError("a macro repeats the parameter \(tokens[index].text)", line: line) }
                parameters.append(tokens[index].text)
                index += 1
                guard index < tokens.count else { throw GLSLError("a macro's parameter list is not closed", line: line) }
                if tokens[index].text == "," { index += 1; continue }
                guard tokens[index].text == ")" else { throw GLSLError("a macro's parameter list is malformed", line: line) }
                index += 1
                break
            }
        }
        return GLSLMacro(parameters: parameters, body: Array(tokens[index...]))
    }

    /// Replaces the names of macros in `tokens`. A name is not replaced inside its own
    /// replacement; a name with parameters is replaced only when an argument list follows.
    private static func expand(_ tokens: [GLSLToken], macros: [String: GLSLMacro], hidden: Set<String>,
                               into result: inout [GLSLToken], produced: inout Int, depth: Int) throws {
        guard depth < 64 else { throw GLSLError("macros nest too deeply", line: tokens.first?.line ?? 0) }
        var i = 0
        while i < tokens.count {
            let token = tokens[i]
            i += 1
            guard token.kind == .identifier, let macro = macros[token.text], !hidden.contains(token.text) else {
                var token = token
                if token.kind == .identifier, macros[token.text] == nil, let value = predefinedValue(of: token) {
                    token = GLSLToken(kind: .integer, text: String(value), value: Double(value), line: token.line, tight: token.tight)
                }
                produced += 1
                if produced > expansionLimit { throw GLSLError("macros expand to too much", line: token.line) }
                result.append(token)
                continue
            }
            var replacement: [GLSLToken]
            if let parameters = macro.parameters {
                guard i < tokens.count, tokens[i].kind == .punctuation, tokens[i].text == "(" else {
                    result.append(token)
                    continue
                }
                var arguments: [[GLSLToken]] = [[]]
                var nesting = 0
                var closed = false
                i += 1
                while i < tokens.count {
                    let piece = tokens[i]
                    i += 1
                    if piece.kind == .punctuation {
                        if piece.text == "(" { nesting += 1 }
                        if piece.text == ")" {
                            if nesting == 0 { closed = true; break }
                            nesting -= 1
                        }
                        if piece.text == ",", nesting == 0 { arguments.append([]); continue }
                    }
                    arguments[arguments.count - 1].append(piece)
                }
                guard closed else { throw GLSLError("the arguments of \(token.text) are not closed", line: token.line) }
                if parameters.isEmpty, arguments.count == 1, arguments[0].isEmpty { arguments = [] }
                guard arguments.count == parameters.count else {
                    throw GLSLError("\(token.text) takes \(parameters.count) arguments but \(arguments.count) were given", line: token.line)
                }
                // Arguments are expanded before they replace the parameters.
                var expanded: [String: [GLSLToken]] = [:]
                for (name, argument) in zip(parameters, arguments) {
                    var done: [GLSLToken] = []
                    try expand(argument, macros: macros, hidden: hidden, into: &done, produced: &produced, depth: depth + 1)
                    expanded[name] = done
                }
                replacement = []
                for piece in macro.body {
                    if piece.kind == .identifier, let argument = expanded[piece.text] {
                        replacement += argument
                    } else {
                        replacement.append(piece)
                    }
                }
            } else {
                replacement = macro.body
            }
            for k in replacement.indices { replacement[k].line = token.line }
            try expand(replacement, macros: macros, hidden: hidden.union([token.text]), into: &result,
                       produced: &produced, depth: depth + 1)
        }
    }

    /// The integer a predefined name stands for: `__LINE__` is the line it is used on and
    /// `__VERSION__` the language version, 100. `GL_ES` is left undefined.
    private static func predefinedValue(of token: GLSLToken) -> Int? {
        switch token.text {
        case "__LINE__": token.line
        case "__VERSION__": 100
        default: nil
        }
    }

    /// The truth of a `#if` condition: integers, macros, `defined`, parentheses, and the
    /// operators of the language's integer expressions that make sense here. A name that is
    /// not a macro is zero.
    private static func evaluate(_ tokens: [GLSLToken], macros: [String: GLSLMacro], line: Int) throws -> Bool {
        guard !tokens.isEmpty else { throw GLSLError("#if needs a condition", line: line) }
        // `defined` looks at the names before they are replaced.
        var words: [GLSLToken] = []
        var i = 0
        while i < tokens.count {
            let token = tokens[i]
            i += 1
            guard token.kind == .identifier, token.text == "defined" else {
                words.append(token)
                continue
            }
            let parenthesized = i < tokens.count && tokens[i].text == "("
            if parenthesized { i += 1 }
            guard i < tokens.count, tokens[i].kind == .identifier else { throw GLSLError("defined needs a name", line: line) }
            let defined = macros[tokens[i].text] != nil
            i += 1
            if parenthesized {
                guard i < tokens.count, tokens[i].text == ")" else { throw GLSLError("defined needs a closing parenthesis", line: line) }
                i += 1
            }
            words.append(GLSLToken(kind: .integer, text: defined ? "1" : "0", value: defined ? 1 : 0, line: line))
        }
        var expanded: [GLSLToken] = []
        var produced = 0
        try expand(words, macros: macros, hidden: [], into: &expanded, produced: &produced, depth: 0)
        var position = 0
        let value = try condition(expanded, &position, minimum: 1, line: line)
        guard position == expanded.count else { throw GLSLError("unsupported #if condition", line: line) }
        return value != 0
    }

    /// The operators of a `#if` condition by how tightly they bind, loosest first, as the
    /// preprocessor's operator table orders them.
    private static let conditionOperators: [String: Int] = [
        "||": 1, "&&": 2, "|": 3, "^": 4, "&": 5, "==": 6, "!=": 6, "<": 7, ">": 7, "<=": 7, ">=": 7,
        "<<": 8, ">>": 8, "+": 9, "-": 9, "*": 10, "/": 10, "%": 10,
    ]
    /// How tightly the unary operators of a `#if` condition bind: above every binary one.
    private static let conditionUnaryLevel = 11

    /// Precedence climbing over the tokens of a `#if` condition.
    private static func condition(_ tokens: [GLSLToken], _ position: inout Int, minimum: Int, line: Int) throws -> Int {
        guard position < tokens.count else { throw GLSLError("unsupported #if condition", line: line) }
        let token = tokens[position]
        position += 1
        var left: Int
        switch (token.kind, token.text) {
        case (.integer, _): left = Int(token.value)
        case (.identifier, _): left = 0
        case (.punctuation, "("):
            left = try condition(tokens, &position, minimum: 1, line: line)
            guard position < tokens.count, tokens[position].text == ")" else { throw GLSLError("unsupported #if condition", line: line) }
            position += 1
        case (.punctuation, "!"): left = try condition(tokens, &position, minimum: conditionUnaryLevel, line: line) == 0 ? 1 : 0
        case (.punctuation, "-"): left = 0 &- (try condition(tokens, &position, minimum: conditionUnaryLevel, line: line))
        case (.punctuation, "+"): left = try condition(tokens, &position, minimum: conditionUnaryLevel, line: line)
        case (.punctuation, "~"): left = ~(try condition(tokens, &position, minimum: conditionUnaryLevel, line: line))
        default: throw GLSLError("unsupported #if condition", line: line)
        }
        while position < tokens.count, tokens[position].kind == .punctuation,
              let level = conditionOperators[tokens[position].text], level >= minimum {
            let symbol = tokens[position].text
            position += 1
            let right = try condition(tokens, &position, minimum: level + 1, line: line)
            switch symbol {
            case "||": left = (left != 0 || right != 0) ? 1 : 0
            case "&&": left = (left != 0 && right != 0) ? 1 : 0
            case "==": left = left == right ? 1 : 0
            case "!=": left = left != right ? 1 : 0
            case "<": left = left < right ? 1 : 0
            case ">": left = left > right ? 1 : 0
            case "<=": left = left <= right ? 1 : 0
            case ">=": left = left >= right ? 1 : 0
            case "+": left = left &+ right
            case "-": left = left &- right
            case "*": left = left &* right
            case "&": left = left & right
            case "|": left = left | right
            case "^": left = left ^ right
            case "<<": left = right < 0 || right > 63 ? 0 : left << right
            case ">>": left = right < 0 ? 0 : left >> min(right, 63)
            default:
                guard right != 0 else { throw GLSLError("#if divides by zero", line: line) }
                left = symbol == "/" ? left / right : left % right
            }
        }
        return left
    }

    /// The source's lines with comments replaced by a space, keeping every newline.
    private static func stripComments(_ bytes: [UInt8]) -> [[UInt8]] {
        var lines: [[UInt8]] = [[]]
        var i = 0
        while i < bytes.count {
            let byte = bytes[i]
            if byte == 0x2F, i + 1 < bytes.count, bytes[i + 1] == 0x2F {
                while i < bytes.count, bytes[i] != 0x0A { i += 1 }
                continue
            }
            if byte == 0x2F, i + 1 < bytes.count, bytes[i + 1] == 0x2A {
                i += 2
                while i < bytes.count, !(bytes[i] == 0x2A && i + 1 < bytes.count && bytes[i + 1] == 0x2F) {
                    if bytes[i] == 0x0A { lines.append([]) }
                    i += 1
                }
                i += 2
                lines[lines.count - 1].append(0x20)
                continue
            }
            if byte == 0x0A {
                lines.append([])
            } else if byte != 0x0D {
                lines[lines.count - 1].append(byte)
            }
            i += 1
        }
        return lines
    }

    private static let punctuation: [String] = [
        "<<=", ">>=", "++", "--", "+=", "-=", "*=", "/=", "%=", "&=", "|=", "^=", "==", "!=", "<=", ">=", "&&", "||", "^^", "<<", ">>",
        "&", "|", "^", "~", "!", "+", "-", "*", "/", "%", "<", ">", "=", "?", ":", ";", ",", ".", "(", ")", "[", "]", "{", "}",
    ]

    private static func isDigit(_ byte: UInt8) -> Bool { byte >= 0x30 && byte <= 0x39 }
    private static func isLetter(_ byte: UInt8) -> Bool {
        (byte >= 0x41 && byte <= 0x5A) || (byte >= 0x61 && byte <= 0x7A) || byte == 0x5F
    }

    private static func isSpace(_ byte: UInt8) -> Bool { byte == 0x20 || byte == 0x09 || byte == 0x0B || byte == 0x0C }

    private static func tokenize(_ bytes: [UInt8], line: Int) throws -> [GLSLToken] {
        var tokens: [GLSLToken] = []
        var i = 0
        while i < bytes.count {
            let byte = bytes[i]
            if isSpace(byte) {
                i += 1
                continue
            }
            let start = i
            if isLetter(byte) {
                while i < bytes.count, isLetter(bytes[i]) || isDigit(bytes[i]) { i += 1 }
                tokens.append(GLSLToken(kind: .identifier, text: String(decoding: bytes[start..<i], as: UTF8.self), line: line))
            } else if isDigit(byte) || (byte == 0x2E && i + 1 < bytes.count && isDigit(bytes[i + 1])) {
                tokens.append(try number(bytes, &i, line: line))
            } else if let mark = punctuation.first(where: { mark in
                let m = Array(mark.utf8)
                return i + m.count <= bytes.count && Array(bytes[i..<(i + m.count)]) == m
            }) {
                tokens.append(GLSLToken(kind: .punctuation, text: mark, line: line))
                i += mark.utf8.count
            } else {
                throw GLSLError("unexpected character \(byte)", line: line)
            }
            tokens[tokens.count - 1].tight = start > 0 && !isSpace(bytes[start - 1])
        }
        return tokens
    }

    private static func number(_ bytes: [UInt8], _ i: inout Int, line: Int) throws -> GLSLToken {
        let start = i
        if bytes[i] == 0x30, i + 1 < bytes.count, bytes[i + 1] == 0x78 || bytes[i + 1] == 0x58 {
            i += 2
            var value = 0.0
            while i < bytes.count, let digit = hexValue(bytes[i]) {
                value = value * 16 + Double(digit)
                i += 1
            }
            return GLSLToken(kind: .integer, text: String(decoding: bytes[start..<i], as: UTF8.self), value: value, line: line)
        }
        var isFloat = false
        while i < bytes.count, isDigit(bytes[i]) { i += 1 }
        if i < bytes.count, bytes[i] == 0x2E {
            isFloat = true
            i += 1
            while i < bytes.count, isDigit(bytes[i]) { i += 1 }
        }
        if i < bytes.count, bytes[i] == 0x65 || bytes[i] == 0x45 {
            var j = i + 1
            if j < bytes.count, bytes[j] == 0x2B || bytes[j] == 0x2D { j += 1 }
            if j < bytes.count, isDigit(bytes[j]) {
                isFloat = true
                while j < bytes.count, isDigit(bytes[j]) { j += 1 }
                i = j
            }
        }
        let text = String(decoding: bytes[start..<i], as: UTF8.self)
        if i < bytes.count, bytes[i] == 0x66 || bytes[i] == 0x46 { i += 1; isFloat = true }
        guard let value = Double(text) else { throw GLSLError("bad number \(text)", line: line) }
        return GLSLToken(kind: isFloat ? .number : .integer, text: text, value: value, line: line)
    }

    private static func hexValue(_ byte: UInt8) -> Int? {
        switch byte {
        case 0x30...0x39: Int(byte) - 0x30
        case 0x41...0x46: Int(byte) - 0x41 + 10
        case 0x61...0x66: Int(byte) - 0x61 + 10
        default: nil
        }
    }
}
