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
}

/// Turns a shader source into tokens: removes comments, applies the preprocessor lines the
/// subset knows (`#define` of plain names, `#undef`, `#ifdef`, `#ifndef`, `#if`, `#elif`,
/// `#else`, `#endif`; `#version`, `#extension`, `#pragma` and `#line` are ignored) and
/// substitutes the defined names. The source is read as ASCII bytes.
enum GLSLLexer {

    static func tokens(_ source: String) throws -> [GLSLToken] {
        let lines = stripComments(Array(source.utf8))
        var macros: [String: [GLSLToken]] = [:]
        var conditions: [(parentActive: Bool, active: Bool, taken: Bool)] = []
        var active = true
        var result: [GLSLToken] = []
        var number = 0
        for bytes in lines {
            number += 1
            let trimmed = bytes.drop { $0 == 0x20 || $0 == 0x09 }
            if trimmed.first == 0x23 {
                let directive = try tokenize(Array(trimmed.dropFirst()), line: number, directive: true)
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
                    let truth = try evaluate(rest, macros: macros, line: number)
                    let take = active && truth
                    conditions.append((active, take, take))
                    active = take
                case "elif":
                    guard var top = conditions.popLast() else { throw GLSLError("#elif without #if", line: number) }
                    let truth = try evaluate(rest, macros: macros, line: number)
                    let take = top.parentActive && !top.taken && truth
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
                    guard let macro = rest.first, macro.kind == .identifier else {
                        throw GLSLError("#define needs a name", line: number)
                    }
                    // A function-like macro has its parenthesis right after the name.
                    if rest.count > 1, rest[1].text == "(", rest[1].line == -1 {
                        throw GLSLError("macros with parameters are not supported", line: number)
                    }
                    macros[macro.text] = Array(rest.dropFirst())
                case "undef" where active:
                    if let macro = rest.first { macros[macro.text] = nil }
                case "define", "undef", "version", "extension", "pragma", "line":
                    break
                case "error" where active:
                    throw GLSLError("#error", line: number)
                case "error":
                    break
                default:
                    if active { throw GLSLError("unsupported directive #\(name.text)", line: number) }
                }
                continue
            }
            guard active else { continue }
            for token in try tokenize(bytes, line: number) {
                try expand(token, macros: macros, expanding: [], into: &result, depth: 0)
            }
        }
        if !conditions.isEmpty { throw GLSLError("#if without #endif", line: number) }
        result.append(GLSLToken(kind: .end, text: "", line: number))
        return result
    }

    private static func expand(_ token: GLSLToken, macros: [String: [GLSLToken]], expanding: Set<String>,
                               into result: inout [GLSLToken], depth: Int) throws {
        guard token.kind == .identifier, let body = macros[token.text], !expanding.contains(token.text) else {
            result.append(token)
            return
        }
        guard depth < 16 else { throw GLSLError("macros nest too deeply", line: token.line) }
        for var piece in body {
            piece.line = token.line
            try expand(piece, macros: macros, expanding: expanding.union([token.text]), into: &result, depth: depth + 1)
        }
    }

    /// The truth of a `#if` condition: integers, names of macros, `defined`, and `!`.
    private static func evaluate(_ tokens: [GLSLToken], macros: [String: [GLSLToken]], line: Int) throws -> Bool {
        var words = tokens
        var negate = false
        while words.first?.text == "!" {
            negate.toggle()
            words.removeFirst()
        }
        guard let first = words.first else { throw GLSLError("#if needs a condition", line: line) }
        var truth: Bool
        if first.text == "defined" {
            let names = words.dropFirst().filter { $0.kind == .identifier }
            guard let name = names.first else { throw GLSLError("defined needs a name", line: line) }
            truth = macros[name.text] != nil
        } else if first.kind == .integer {
            truth = first.value != 0
        } else if first.kind == .identifier {
            guard let body = macros[first.text] else { return negate }
            truth = body.first.map { $0.kind == .integer ? $0.value != 0 : true } ?? false
        } else {
            throw GLSLError("unsupported #if condition", line: line)
        }
        if negate { truth.toggle() }
        return truth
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
        "<<=", ">>=", "++", "--", "+=", "-=", "*=", "/=", "%=", "==", "!=", "<=", ">=", "&&", "||", "^^", "<<", ">>",
        "&", "|", "^", "~", "!", "+", "-", "*", "/", "%", "<", ">", "=", "?", ":", ";", ",", ".", "(", ")", "[", "]", "{", "}",
    ]

    private static func isDigit(_ byte: UInt8) -> Bool { byte >= 0x30 && byte <= 0x39 }
    private static func isLetter(_ byte: UInt8) -> Bool {
        (byte >= 0x41 && byte <= 0x5A) || (byte >= 0x61 && byte <= 0x7A) || byte == 0x5F
    }

    private static func tokenize(_ bytes: [UInt8], line: Int, directive: Bool = false) throws -> [GLSLToken] {
        var tokens: [GLSLToken] = []
        var i = 0
        while i < bytes.count {
            let byte = bytes[i]
            if byte == 0x20 || byte == 0x09 || byte == 0x0B || byte == 0x0C {
                i += 1
            } else if isLetter(byte) {
                let start = i
                while i < bytes.count, isLetter(bytes[i]) || isDigit(bytes[i]) { i += 1 }
                tokens.append(GLSLToken(kind: .identifier, text: String(decoding: bytes[start..<i], as: UTF8.self), line: line))
            } else if isDigit(byte) || (byte == 0x2E && i + 1 < bytes.count && isDigit(bytes[i + 1])) {
                tokens.append(try number(bytes, &i, line: line))
            } else if let mark = punctuation.first(where: { mark in
                let m = Array(mark.utf8)
                return i + m.count <= bytes.count && Array(bytes[i..<(i + m.count)]) == m
            }) {
                var token = GLSLToken(kind: .punctuation, text: mark, line: line)
                // Remember that a parenthesis follows a name directly, for `#define`.
                if directive, mark == "(", i > 0, isLetter(bytes[i - 1]) || isDigit(bytes[i - 1]) { token.line = -1 }
                tokens.append(token)
                i += mark.utf8.count
            } else {
                throw GLSLError("unexpected character \(byte)", line: line)
            }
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
