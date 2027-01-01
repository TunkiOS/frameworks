// Splits the text of a programming language into tokens, as IntlTokenize does.

/// How IntlTokenize went.
public enum TokenizerResult: Int8, Sendable {
    case done = 0, tooManyTokens, tooMuchText, missingDelimiter, badEnding, failed
}

public struct TextToken: Equatable, Sendable {
    public var code: Int16
    /// Where the token is in the text.
    public var range: Range<Int>
    /// The token's text, with ASCII digits and a period as the decimal point.
    public var text: [UInt8]
}

public struct TextTokenizer: Sendable {

    public var resource: TokensResource
    /// The tokens that start and end quoted text, in pairs.
    public var quotes: [(left: Int16, right: Int16)] = []
    /// The tokens that start and end comments, one or two each.
    public var comments: [(left: [Int16], right: [Int16])] = []
    /// The token that makes the next one in quoted text stand for something else.
    public var escape = TokenCode.none
    /// The token that is a decimal point after a digit.
    public var decimalPoint = TokenCode.none
    /// Whether digits next to letters count as letters.
    public var lettersTakeDigits = false
    /// Whether there are comments in comments.
    public var commentsNest = false

    public init(resource: TokensResource) { self.resource = resource }

    private func code(_ text: [UInt8], _ index: Int) -> Int16? { index < text.count ? Int16(resource.codes[Int(text[index])]) : nil }

    /// The size of the character at a place.
    private func size(_ text: [UInt8], _ index: Int) -> Int { code(text, index) == TokenCode.twoBytes && index + 1 < text.count ? 2 : 1 }

    /// Where a delimiter ends that starts at a place, or nil if there is none.
    private func end(of delimiter: [Int16], _ text: [UInt8], _ index: Int) -> Int? {
        guard !delimiter.isEmpty else { return nil }
        for (offset, wanted) in delimiter.enumerated() where code(text, index + offset) != wanted { return nil }
        return index + delimiter.count
    }

    private func isDigit(_ code: Int16?) -> Bool { code == TokenCode.number || code == TokenCode.otherNumber }

    /// A number's text with the digits of ASCII.
    private func number(_ bytes: ArraySlice<UInt8>) -> [UInt8] {
        bytes.map { byte in
            switch Int16(resource.codes[Int(byte)]) {
            case TokenCode.otherNumber: return resource.numberParts.otherDigits.firstIndex(of: UInt16(byte)).map { UInt8(0x30 + $0) } ?? byte
            case TokenCode.number: return byte
            default: return UInt8(ascii: ".")
            }
        }
    }

    /// The tokens of a text, up to the first delimiter that has no other end.
    public func tokens(of text: [UInt8]) -> (tokens: [TextToken], result: TokenizerResult) {
        var tokens: [TextToken] = [], index = 0
        func add(_ code: Int16, _ end: Int) {
            guard end > index else { return }
            tokens.append(TextToken(code: code, range: index ..< end, text: Array(text[index ..< end])))
            index = end
        }
        while index < text.count {
            if let (comment, end) = comments.lazy.compactMap({ comment in self.end(of: comment.left, text, index).map { (comment, $0) } }).first {
                add(TokenCode.leftComment, end)
                guard let close = self.end(ofComment: comment, text, index) else { return (tokens, .missingDelimiter) }
                add(TokenCode.literal, close.lowerBound)
                add(TokenCode.rightComment, close.upperBound)
            } else if let quote = quotes.first(where: { $0.left == code(text, index) }) {
                add(TokenCode.leftLiteral, index + 1)
                guard addQuoted(until: quote.right, text, &index, &tokens) else { return (tokens, .missingDelimiter) }
            } else {
                let token = token(text, index)
                tokens.append(token)
                index = token.range.upperBound
            }
        }
        return (tokens, .done)
    }

    /// Where the end of a comment is that has begun.
    private func end(ofComment comment: (left: [Int16], right: [Int16]), _ text: [UInt8], _ start: Int) -> Range<Int>? {
        var index = start, depth = 1
        while index < text.count {
            if let end = end(of: comment.right, text, index) {
                depth -= 1
                if depth == 0 { return index ..< end }
                index = end
            } else if commentsNest, let end = end(of: comment.left, text, index) {
                depth += 1
                index = end
            } else {
                index += size(text, index)
            }
        }
        return nil
    }

    /// Adds the tokens of quoted text with its end, and says whether it has one.
    private func addQuoted(until right: Int16, _ text: [UInt8], _ index: inout Int, _ tokens: inout [TextToken]) -> Bool {
        func add(_ code: Int16, _ range: Range<Int>) {
            if !range.isEmpty { tokens.append(TextToken(code: code, range: range, text: Array(text[range]))) }
        }
        var start = index
        while let code = code(text, index) {
            // An escape can be the same character as the end: only one that something follows is an escape.
            if code == escape, code != right, index + 1 < text.count {
                add(TokenCode.literal, start ..< index)
                add(TokenCode.escape, index ..< index + 1)
                let end = index + 1 + size(text, index + 1)
                add(self.code(text, index + 1)!, index + 1 ..< end)
                (index, start) = (end, end)
            } else if code == right {
                add(TokenCode.literal, start ..< index)
                add(TokenCode.rightLiteral, index ..< index + 1)
                index += 1
                return true
            } else {
                index += size(text, index)
            }
        }
        return false
    }

    /// The token at a place outside of quotes and comments.
    private func token(_ text: [UInt8], _ start: Int) -> TextToken {
        let first = code(text, start)!
        func run(from start: Int, while isPart: (Int16?) -> Bool) -> Int {
            var end = start
            while end < text.count, isPart(code(text, end)) { end += size(text, end) }
            return min(end, text.count)
        }
        func made(_ code: Int16, _ end: Int) -> TextToken { TextToken(code: code, range: start ..< end, text: Array(text[start ..< end])) }

        if first == TokenCode.letters || lettersTakeDigits && isDigit(first) {
            let end = run(from: start) { $0 == TokenCode.letters || lettersTakeDigits && isDigit($0) }
            if (start ..< end).contains(where: { code(text, $0) == TokenCode.letters }) { return made(TokenCode.letters, end) }
        }
        if isDigit(first) {
            var end = run(from: start, while: { $0 == first }), result = first
            if code(text, end) == decimalPoint {
                end = run(from: end + 1, while: { $0 == first })
                result = first == TokenCode.number ? TokenCode.realNumber : TokenCode.otherRealNumber
            }
            return TextToken(code: result, range: start ..< end, text: number(text[start ..< end]))
        }
        if first == TokenCode.white { return made(first, run(from: start, while: { $0 == first })) }
        if let pair = TokensResource.pairs.first(where: { $0.first == first && $0.second == code(text, start + 1) }) { return made(pair.code, start + 2) }
        return made(first == TokenCode.twoBytes ? TokenCode.unknown : first, start + size(text, start))
    }

    /// A token's text as it is kept in memory: a Pascal string and a zero, with another if that makes the size even.
    public static func string(_ text: [UInt8]) -> [UInt8] {
        let text = text.prefix(255), string = [UInt8(text.count)] + text + [0]
        return string.count % 2 == 0 ? string : string + [0]
    }
}
