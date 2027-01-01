import GraphiteCore
import Testing
@testable import CarbonCorePrivate

/// The tokens resource, and the splitting of text by it. What is expected is what Inside Macintosh: Text says of IntlTokenize and 'itl4'.
struct TextTokenizerTests {

    private func tokenizer() -> TextTokenizer {
        var tokenizer = TextTokenizer(resource: .roman)
        tokenizer.quotes = [(left: 51, right: 51), (left: 52, right: 52)]
        // (* and *), { and }
        tokenizer.comments = [(left: [16, 26], right: [26, 17]), (left: [20], right: [21])]
        tokenizer.escape = 30
        tokenizer.decimalPoint = 46
        return tokenizer
    }

    private func codes(_ text: String, _ tokenizer: TextTokenizer? = nil) -> [Int16] { (tokenizer ?? self.tokenizer()).tokens(of: MacRoman.encode(text)!).tokens.map(\.code) }

    @Test func wordsAndSymbols() {
        #expect(codes("size := 12.5 + π\r") == [4, 1, 39, 1, 12, 1, 24, 1, 61, 6])
        #expect(codes("a<=b>=c==d<>e!=f") == [4, 34, 4, 36, 4, 38, 4, 41, 4, 42, 4])
        #expect(codes("≤≥≠é…") == [35, 37, 40, 4, 77])
        #expect(codes("a_b  \t c") == [4, 56, 4, 1, 4])
    }

    @Test func numbers() {
        // A decimal point follows a digit.
        #expect(codes(".5") == [46, 5])
        #expect(codes("12.") == [12])
        #expect(codes("1.2.3") == [12, 46, 5])
        #expect(codes("a12") == [4, 5])
        var tokenizer = tokenizer()
        tokenizer.lettersTakeDigits = true
        #expect(codes("a12 3b 45", tokenizer) == [4, 1, 4, 1, 5])
    }

    @Test func quotesAndEscapes() {
        let found = tokenizer().tokens(of: Array(#"x"ab\ncd"y"#.utf8))
        #expect(found.result == .done)
        #expect(found.tokens.map(\.code) == [4, 2, 9, 10, 4, 9, 3, 4])
        #expect(found.tokens.map { String(decoding: $0.text, as: UTF8.self) } == ["x", "\"", "ab", "\\", "n", "cd", "\"", "y"])
        #expect(codes("''") == [2, 3])
        #expect(tokenizer().tokens(of: Array("a 'b".utf8)).result == .missingDelimiter)
        // Out of quotes it is a character like others.
        #expect(codes("\\a") == [30, 4])
    }

    @Test func comments() {
        #expect(codes("a(* b *)c{d}") == [4, 7, 9, 8, 4, 7, 9, 8])
        #expect(codes("(*(* a *) b") == [7, 9, 8, 1, 4])
        var tokenizer = tokenizer()
        tokenizer.commentsNest = true
        #expect(codes("(*(* a *) b *)", tokenizer) == [7, 9, 8])
        #expect(tokenizer.tokens(of: Array("(*(* a *) b".utf8)).result == .missingDelimiter)
        #expect(codes("(a)") == [16, 4, 17])
    }

    @Test func otherDigitsAndTwoBytes() {
        var tokenizer = tokenizer()
        for byte in 0xB0 ... 0xB9 { tokenizer.resource.codes[byte] = 11 }
        tokenizer.resource.codes[0x81] = -1
        tokenizer.resource.numberParts.otherDigits = (0xB0 ... 0xB9).map { UInt16($0) }
        let found = tokenizer.tokens(of: [0xB2, 0xB4, 0x2E, 0xB8, 0x81, 0x22, 0xB1])
        #expect(found.tokens.map(\.code) == [13, 0, 11])
        #expect(found.tokens.map(\.text) == [Array("24.8".utf8), [0x81, 0x22], Array("1".utf8)])
    }

    @Test func strings() {
        #expect(TextTokenizer.string(Array("ab".utf8)) == [2, 0x61, 0x62, 0])
        #expect(TextTokenizer.string(Array("a".utf8)) == [1, 0x61, 0, 0])
    }

    @Test func resourceInMemory() throws {
        let bytes = TokensResource.roman.bytes, read = try #require(TokensResource(bytes))
        #expect(read.codes == TokensResource.roman.codes && read.numberParts == .roman)
        #expect(TokensResource(Array(bytes.prefix(100))) == nil && TokensResource([]) == nil)
        let (parts, size) = TokensResource.place(of: .numberParts, in: bytes)
        #expect(size == 172 && parts + size == bytes.count)
        #expect(TokensResource.place(of: .whiteSpace, in: bytes) == (0, 0))
        // The text of a token: ":=".
        let texts = TokensResource.place(of: .tokenTexts, in: bytes).offset
        func word(_ offset: Int) -> Int { bytes.withUnsafeBytes { Int($0.loadUnaligned(fromByteOffset: offset, as: UInt16.self)) } }
        let start = texts + word(texts + 4 + 2 * 39)
        #expect(Array(bytes[start ..< start + 3]) == [2, 0x3A, 0x3D])
        #expect(word(texts + 2) == 78 && bytes[texts + word(texts + 4)] == 0)
    }

    @Test func partsAreValid() { #expect(NumberParts.roman.isValid && NumberParts.roman.words.count * 2 == NumberParts.size) }
}
