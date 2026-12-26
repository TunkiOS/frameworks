import Testing
@testable import QuartzComposerPrivate

private func hex(_ bytes: [UInt8]) -> String { bytes.map { ($0 < 16 ? "0" : "") + String($0, radix: 16) }.joined() }

@Suite struct DigestTests {
    @Test func examplesOfTheStandard() {
        #expect(hex(md5([])) == "d41d8cd98f00b204e9800998ecf8427e")
        #expect(hex(md5(Array("abc".utf8))) == "900150983cd24fb0d6963f7d28e17f72")
        #expect(hex(md5(Array("abcdefghijklmnopqrstuvwxyz".utf8))) == "c3fcd3d76192e4007dfb496cca67e13b")
        #expect(hex(md5(Array(String(repeating: "1234567890", count: 8).utf8))) == "57edf4a22be3c955ac49da2e2107b67a")
    }

    @Test func shortStrings() {
        #expect(hex(stringDigest("".utf16)) == String(repeating: "0", count: 32))
        #expect(hex(stringDigest("abc".utf16)) == "61006200630000000000000000000000")
        #expect(hex(stringDigest("é€😀".utf16)) == "e900ac203dd800de0000000000000000")
        #expect(hex(stringDigest("abcdefgh".utf16)) == "61006200630064006500660067006800")
    }

    @Test func longStrings() {
        #expect(hex(stringDigest("abcdefghi".utf16)) == "ee9b83728020239908f76e28de6cfcfe")
        #expect(hex(stringDigest("abcdefghij".utf16)) == "b6210a7aba7a8645a52d4bbbb61b4ade")
        #expect(hex(stringDigest("some longer string with é€😀".utf16)) == "40671ff282429acdefef0366a4ae7174")
        #expect(hex(stringDigest(String(repeating: "xyzé", count: 3000).utf16)) == "997bdce2298f6c197ad03bb2aa6cd85e")
    }
}
