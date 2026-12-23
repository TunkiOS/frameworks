import Testing
@testable import CoreMediaPrivate

@Suite struct MetadataTests {
    @Test(arguments: [
        ("a/b %c", "mdta", "mdta/a%2Fb%20%25c"), ("©nam", "udta", "udta/%A9nam"), ("TIT2", "org.id3", "id3/TIT2"),
        ("ü+é", "icy ", "icy/%9F+%8E"), ("A-Z_.~!*'()&=+$,;:@?#[]", "mdta", "mdta/A-Z_.~!*'()&=+$,;:@?%23%5B%5D"), ("x", "ab/c", "ab%2Fc/x"),
    ])
    func identifiers(key: String, space: String, text: String) throws {
        #expect(try MetadataIdentifier(key: .text(key), space: space).text == text)
    }

    @Test func keys() throws {
        #expect(try MetadataIdentifier(key: .number(5), space: "uiso").text == "uiso/%00%00%00%05")
        #expect(try MetadataIdentifier("itsk/%A9nam").key == .number(Int32(bitPattern: 0xA96E_616D)))
        #expect(try MetadataIdentifier("a/b/c").key == .bytes(Array("b/c".utf8)))
        #expect(try MetadataIdentifier("id3/TIT2").space == "org.id3")
    }

    @Test func textWithZero() throws {
        let identifier = try MetadataIdentifier(key: .bytes(Array("ab\0c".utf8)), space: "mdta")
        #expect(identifier.text == "mdta/ab%00c" && identifier.key == .text("ab"))
    }

    @Test(arguments: [("abc", -16307), ("/abc", -16307), ("mdta/", -16307), ("", -16307), ("mdta/%", -16302), ("mdta/%zz", -16302),
                      ("udta/abcde", -16303)])
    func wrongIdentifiers(text: String, code: Int32) { #expect(throws: MediaError(code)) { try MetadataIdentifier(text) } }

    @Test func wrongKeys() {
        #expect(throws: MediaError(-16306)) { try MetadataIdentifier(key: .text("x"), space: "") }
        #expect(throws: MediaError(-16306)) { try MetadataIdentifier(key: .text("x"), space: "my space") }
        #expect(throws: MediaError(-16303)) { try MetadataIdentifier(key: .text(""), space: "mdta") }
        #expect(throws: MediaError(-16303)) { try MetadataIdentifier(key: .text("abcde"), space: "udta") }
    }

    @Test func types() throws {
        let registry = MetadataTypeRegistry(), text = "com.apple.metadata.datatype.UTF-8", small = "com.apple.metadata.datatype.int8"
        #expect(registry.baseNames.count == 30 && registry.isBase(text) && registry.base(of: text) == text)
        #expect(registry.base(of: "com.apple.quicktime.location.ISO6709") == text)
        try registry.register("org.x.a", description: "A", parents: [text])
        try registry.register("org.x.c", description: "C", parents: ["org.x.a"])
        #expect(registry.base(of: "org.x.c") == text && registry.conforms("org.x.c", to: "org.x.a") && !registry.conforms("org.x.a", to: "org.x.c"))
        #expect(registry.parents(of: "org.x.c") == ["org.x.a"] && registry.description(of: "org.x.a") == "A")
        #expect(throws: MediaError(-16314)) { try registry.register("org.x.b", description: "B", parents: []) }
        #expect(throws: MediaError(-16315)) { try registry.register("org.x.d", description: "D", parents: [text, small]) }
        #expect(throws: MediaError(-16313)) { try registry.register(text, description: "", parents: [text]) }
        #expect(!registry.isRegistered("org.x.d"))
        #expect(metadataTypeCode(of: text) == 1 && metadataTypeCode(of: small) == 65)
        #expect(metadataTypeCode(of: "com.apple.metadata.datatype.MacRoman") == nil)
    }
}
