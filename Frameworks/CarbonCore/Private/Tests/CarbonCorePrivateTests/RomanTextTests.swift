import GraphiteCore
import Testing
@testable import CarbonCorePrivate

// The Text Utilities for the Roman script, from the Text Utilities and Script
// Manager References.

@Suite struct RomanTextTests {

    private func bytes(_ text: String) -> [UInt8] { MacRoman.encode(text)! }

    @Test func caseAndAccents() {
        #expect(bytes("Éa1ñπß").map(RomanText.uppercase) == bytes("ÉA1Ñπß"))
        #expect(bytes("ÉA1ÑΩ").map(RomanText.lowercase) == bytes("éa1ñΩ"))
        #expect(bytes("Rosé Åø≠").map(RomanText.withoutAccent) == bytes("Rose Ao≠"))
    }

    /// The file system's rules find a string and its capitals the same, as they were measured on Mac OS 9.2.2.
    @Test func fileSystemCapitals() {
        for byte in UInt8.min ... .max {
            for keeps in [true, false] {
                let capital = PascalString(bytes: [RomanText.fileSystemUppercase(byte, keepingAccents: keeps)])
                #expect(TextUtilities.equalString(PascalString(bytes: [byte]), capital, caseSensitive: false, diacriticSensitive: keeps), "\(byte) \(keeps)")
            }
        }
        // There is no capital for á below 0xD8.
        #expect(RomanText.fileSystemUppercase(0x87, keepingAccents: true) == 0x87)
        #expect(RomanText.fileSystemUppercase(0x87, keepingAccents: false) == UInt8(ascii: "A"))
    }

    @Test func order() {
        #expect(RomanText.isSame(bytes("Rose"), bytes("rosé")) && !RomanText.isSame(bytes("Rose"), bytes("Rosa")))
        #expect(RomanText.compare(bytes("apple"), bytes("Banana")) == -1)
        #expect(RomanText.compare(bytes("Rose"), bytes("Rose")) == 0)
        let roses = RomanText.compare(bytes("Rose"), bytes("rosé"))
        #expect(roses != 0 && RomanText.compare(bytes("rosé"), bytes("Rose")) == -roses)
        // What comes later decides before case does.
        #expect(RomanText.compare(bytes("Rose"), bytes("roses")) == -1 && RomanText.compare(bytes("rose"), bytes("Roses")) == -1)
        #expect(RomanText.compareCodes(0, 1) == -1 && RomanText.compareCodes(-1, 0) == 0 && RomanText.compareCodes(7, 2) == 1)
    }

    @Test func orderOfLongTexts() {
        let long = [UInt8](repeating: 0x61, count: 600)
        #expect(RomanText.compare(long, long) == 0)
        #expect(RomanText.compare(long, long + [0x61]) == -1)
        #expect(RomanText.compare(Array(long.dropLast()) + [0x62], long) == 1)
        #expect(RomanText.compare(Array(long.prefix(255)), long) == -1)
    }

    @Test func kinds() {
        #expect(RomanText.type(of: UInt8(ascii: "a")) == 1 && RomanText.type(of: UInt8(ascii: "A")) == 0x4001)
        #expect(RomanText.type(of: bytes("é")[0]) == 7 && RomanText.type(of: bytes("É")[0]) == 0x4007)
        #expect(RomanText.type(of: UInt8(ascii: "7")) == 0x100 && RomanText.type(of: UInt8(ascii: "+")) == 0x200)
        #expect(RomanText.type(of: UInt8(ascii: " ")) == 0x300 && RomanText.type(of: UInt8(ascii: ",")) == 0)
    }

    @Test func words() {
        let text = bytes("It isn’t so,  é2 'x'")
        func word(_ index: Int) -> String { MacRoman.decode(text[RomanText.word(in: text, at: index)]) }
        #expect([0, 2, 3, 6, 9, 11, 12, 14, 17, 18].map(word) == ["It", " ", "isn’t", "isn’t", "so", ",", "  ", "é2", "'", "x"])
        #expect(RomanText.word(in: text, at: -1) == 0 ..< 0 && RomanText.word(in: text, at: 99) == text.count ..< text.count)
    }
}
