import GraphiteText
import HIToolboxPrivate
import Testing

@Suite struct TextDocumentFileTests {
    private let text: UInt32 = 0x5445_5854, unicode: UInt32 = 0x7574_7874

    @Test func theFormFollowsTheTypeAndTheEncoding() {
        #expect(TextFileForm(fileType: text, encoding: 0) == .roman)
        #expect(TextFileForm(fileType: text, encoding: 1) == .roman)
        #expect(TextFileForm(fileType: text, encoding: 2) == .unicode)
        #expect(TextFileForm(fileType: unicode, encoding: 0) == .unicode)
        #expect(TextFileForm(fileType: 0x7478_746E, encoding: 0) == nil) // 'txtn'
        #expect(TextFileForm(fileType: text, encoding: 3) == nil)
    }

    @Test func aByteOrderMarkTellsTheOrder() {
        let native = withUnsafeBytes(of: UInt16(0x0041)) { Array($0) }
        #expect(TextFileForm.unicode.text(of: [0xFE, 0xFF, 0x00, 0x41]) == native)
        #expect(TextFileForm.unicode.text(of: [0xFF, 0xFE, 0x41, 0x00]) == native)
        #expect(TextFileForm.unicode.text(of: native) == native)
        #expect(TextFileForm.unicode.text(of: [0x41]) == nil)
        #expect(TextFileForm.unicode.text(of: []) == [])
        #expect(TextFileForm.roman.text(of: [0xFE, 0xFF]) == [0xFE, 0xFF])
    }

    private let plain = TextEditStyle(font: 3, size: 12)
    private let red = TextEditStyle(font: 21, face: 1, size: 24, red: 0xFFFF)

    @Test func stylesAreAStyleScrap() {
        let bytes = StyleResource.bytes([.init(start: 0, style: plain), .init(start: 6, style: red)]) { style in
            style.size == 12 ? (16, 12) : (32, 24)
        }
        #expect(bytes == [0, 2,
                          0, 0, 0, 0, 0, 16, 0, 12, 0, 3, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0,
                          0, 0, 0, 6, 0, 32, 0, 24, 0, 21, 1, 0, 0, 24, 0xFF, 0xFF, 0, 0, 0, 0])
        #expect(StyleResource.runs(in: bytes) == [.init(start: 0, style: plain), .init(start: 6, style: red)])
        #expect(StyleResource.runs(in: [0, 0]) == [])
    }

    @Test func aBrokenResourceHasNoStyles() {
        let runs = [TextEditStyleRun(start: 6, style: plain), TextEditStyleRun(start: 0, style: red)]
        let disordered = StyleResource.bytes(runs) { _ in (0, 0) }
        #expect(StyleResource.runs(in: disordered) == nil)
        #expect(StyleResource.runs(in: Array(disordered.dropLast())) == nil)
        #expect(StyleResource.runs(in: [0]) == nil)
    }
}
