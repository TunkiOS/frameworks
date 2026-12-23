#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif

/// What code has to be signed like, in the language for that
/// (https://developer.apple.com/library/archive/documentation/Security/Conceptual/CodeSigningGuide/RequirementLang/RequirementLang.html).
/// `always`, `never`, `anchor apple`, `anchor apple generic`, `identifier`, `!`, `and`, `or` and parentheses are known here.
///
/// QUIRK: The numbers in the compiled form were observed with `SecRequirementCopyData` for texts with one of these each, on
/// macOS 27.0. `requirements` in the tests pins them.
public indirect enum CodeRequirement: Equatable, Sendable {
    case never, always, appleAnchor, appleGenericAnchor
    case identifier(String)
    case not(CodeRequirement)
    case and(CodeRequirement, CodeRequirement)
    case or(CodeRequirement, CodeRequirement)

    public enum Failure: Error { case syntax, unsupported }

    private enum Token: Equatable { case word(String), quoted(String), symbol(Character) }

    /// Reads a requirement's text.
    public init(_ text: String) throws(Failure) {
        var tokens: [Token] = [], rest = text[...]
        while let first = rest.first {
            if first.isWhitespace {
                rest.removeFirst()
            } else if "()!=".contains(first) {
                tokens.append(.symbol(rest.removeFirst()))
            } else if first == "\"" {
                rest.removeFirst()
                var value = ""
                while let next = rest.first, next != "\"" {
                    rest.removeFirst()
                    if next == "\\", !rest.isEmpty { value.append(rest.removeFirst()) } else { value.append(next) }
                }
                guard rest.popFirst() == "\"" else { throw .syntax }
                tokens.append(.quoted(value))
            } else {
                let word = rest.prefix { !$0.isWhitespace && !"()!=\"".contains($0) }
                tokens.append(.word(String(word)))
                rest = rest.dropFirst(word.count)
            }
        }
        var parser = Parser(tokens: tokens[...])
        self = try parser.alternatives()
        guard parser.tokens.isEmpty else { throw .syntax }
    }

    private struct Parser {
        var tokens: ArraySlice<Token>
        var depth = 0

        mutating func take(_ token: Token) -> Bool {
            guard tokens.first == token else { return false }
            tokens.removeFirst()
            return true
        }

        mutating func alternatives() throws(Failure) -> CodeRequirement {
            depth += 1
            defer { depth -= 1 }
            guard depth < 100 else { throw .syntax }
            var result = try all()
            while take(.word("or")) { result = .or(result, try all()) }
            return result
        }

        mutating func all() throws(Failure) -> CodeRequirement {
            var result = try one()
            while take(.word("and")) { result = .and(result, try one()) }
            return result
        }

        mutating func one() throws(Failure) -> CodeRequirement {
            var negations = 0
            while take(.symbol("!")) { negations += 1 }
            var result: CodeRequirement
            switch tokens.popFirst() {
            case .symbol("("):
                result = try alternatives()
                guard take(.symbol(")")) else { throw .syntax }
            case .word("always"), .word("true"): result = .always
            case .word("never"), .word("false"): result = .never
            case .word("anchor"):
                guard take(.word("apple")) else { throw .unsupported }
                result = take(.word("generic")) ? .appleGenericAnchor : .appleAnchor
            case .word("identifier"):
                _ = take(.symbol("="))
                switch tokens.popFirst() {
                case .word(let name) where name != "and" && name != "or", .quoted(let name): result = .identifier(name)
                default: throw .syntax
                }
            case .word("certificate"), .word("cert"), .word("cdhash"), .word("info"), .word("entitlement"), .word("platform"), .word("notarized"): throw .unsupported
            default: throw .syntax
            }
            guard negations < 100 else { throw .syntax }
            for _ in 0..<negations { result = .not(result) }
            return result
        }
    }

    private static func word(_ value: UInt32) -> Data { withUnsafeBytes(of: value.bigEndian) { Data($0) } }

    private var expression: Data {
        switch self {
        case .never: Self.word(0)
        case .always: Self.word(1)
        case .identifier(let name): Self.word(2) + Self.word(UInt32(name.utf8.count)) + Data(name.utf8) + Data(count: (4 - name.utf8.count % 4) % 4)
        case .appleAnchor: Self.word(3)
        case .and(let a, let b): Self.word(6) + a.expression + b.expression
        case .or(let a, let b): Self.word(7) + a.expression + b.expression
        case .not(let a): Self.word(9) + a.expression
        case .appleGenericAnchor: Self.word(15)
        }
    }

    static let magic: UInt32 = 0xfade_0c00

    /// The compiled form: a number to know it by, its length, the kind and the expression with the operators first.
    public var compiled: Data {
        let expression = expression
        return Self.word(Self.magic) + Self.word(UInt32(12 + expression.count)) + Self.word(1) + expression
    }

    /// Reads the compiled form, or gives nil if there is something in it that isn't known here.
    public init?(compiled data: Data) {
        guard Self.isCompiled(data), data.count % 4 == 0 else { return nil }
        var words = stride(from: 0, to: data.count, by: 4).map { start in data.dropFirst(start).prefix(4).reduce(UInt32(0)) { $0 << 8 | UInt32($1) } }[2...]
        guard words.popFirst() == 1, let result = Self.expression(&words, 0), words.isEmpty else { return nil }
        self = result
    }

    private static func expression(_ words: inout ArraySlice<UInt32>, _ depth: Int) -> CodeRequirement? {
        guard depth < 200, let operation = words.popFirst() else { return nil }
        func operand() -> CodeRequirement? { expression(&words, depth + 1) }
        switch operation {
        case 0: return .never
        case 1: return .always
        case 2:
            guard let length = words.popFirst().map(Int.init), (length + 3) / 4 <= words.count else { return nil }
            let bytes = words.prefix((length + 3) / 4).flatMap { word in [24, 16, 8, 0].map { UInt8(truncatingIfNeeded: word >> $0) } }
            words = words.dropFirst((length + 3) / 4)
            return .identifier(String(decoding: bytes.prefix(length), as: UTF8.self))
        case 3: return .appleAnchor
        case 6: return operand().flatMap { a in operand().map { .and(a, $0) } }
        case 7: return operand().flatMap { a in operand().map { .or(a, $0) } }
        case 9: return operand().map { .not($0) }
        case 15: return .appleGenericAnchor
        default: return nil
        }
    }

    /// The requirement in the language.
    public var text: String { text(inside: 0) }

    /// The text in an expression that binds as strongly as given: 0 for none or an `or`, 1 for an `and` and 2 for a `!`.
    private func text(inside strength: Int) -> String {
        func grouped(_ text: String, _ own: Int) -> String { own < strength ? "(" + text + ")" : text }
        switch self {
        case .never: return "never"
        case .always: return "always"
        case .appleAnchor: return "anchor apple"
        case .appleGenericAnchor: return "anchor apple generic"
        case .identifier(let name):
            // Only a plain word goes without quotation marks.
            let isPlain = name.first.map { $0.isASCII && $0.isLetter } == true && name.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber) }
            return "identifier " + (isPlain ? name : "\"" + name.flatMap { $0 == "\"" || $0 == "\\" ? ["\\", $0] : [$0] } + "\"")
        case .not(let a): return "! " + a.text(inside: 2)
        case .and(let a, let b): return grouped(a.text(inside: 1) + " and " + b.text(inside: 1), 1)
        case .or(let a, let b): return grouped(a.text(inside: 0) + " or " + b.text(inside: 0), 0)
        }
    }

    /// Whether data begins and is as long as a compiled requirement.
    public static func isCompiled(_ data: Data) -> Bool {
        data.count >= 12 && data.prefix(4) == word(magic) && data.dropFirst(4).prefix(4) == word(UInt32(truncatingIfNeeded: data.count))
    }
}
