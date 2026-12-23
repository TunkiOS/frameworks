import Testing
@testable import CoreMediaPrivate

/// Mac OS Roman against the Unicode Consortium's published mapping (VENDORS/APPLE/ROMAN.TXT).
@Suite struct MacRomanTests {
    @Test(arguments: [("A", 0x41), ("Ä", 0x80), ("é", 0x8E), ("ü", 0x9F), ("†", 0xA0), ("©", 0xA9), ("π", 0xB9),
                      ("\u{A0}", 0xCA), ("€", 0xDB), ("ﬂ", 0xDF), ("\u{F8FF}", 0xF0), ("ˇ", 0xFF)])
    func characters(text: String, byte: Int) {
        #expect(MacRoman.bytes(of: text) == [UInt8(byte)])
        #expect(MacRoman.text(of: [UInt8(byte)]) == text)
    }

    @Test func everyByteGoesBothWays() {
        let bytes = (0...255).map(UInt8.init)
        #expect(MacRoman.bytes(of: MacRoman.text(of: bytes)) == bytes)
    }

    @Test func accentsAreComposed() {
        #expect(MacRoman.bytes(of: "e\u{301}") == [0x8E])
    }

    @Test func charactersWithoutAByte() {
        #expect(MacRoman.bytes(of: "😀") == nil)
        #expect(MacRoman.bytes(of: "Ж") == nil)
    }
}
