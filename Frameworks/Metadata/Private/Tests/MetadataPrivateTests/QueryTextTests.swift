import Testing
import MetadataPrivate

// What the system takes for a query and what not, as MDQueryCreate answered on macOS 27.0.
@Suite struct QueryTextTests {
    @Test(arguments: [
        #"kMDItemFSName == "a""#, #"kMDItemFSName = "a""#, #"kMDItemFSName == "a*"cd"#,
        "kMDItemFSSize > 10 && kMDItemFSSize <= 20", "(kMDItemFSName == 'a' || kMDItemFSSize != 3)",
        "InRange(kMDItemFSSize, 1, 2)", "kMDItemFSCreationDate > $time.now(-3600)", #""a" == kMDItemFSName"#,
        #"!(kMDItemFSName == "a")"#, "kMDItemFSName == a", #"org.example.unknown == "a""#, "kMDItemFSSize == 5",
        "   kMDItemFSSize == 5   ", "kMDItemFSSize==5", "true",
    ])
    func taken(_ text: String) {
        #expect(QueryText.isValid(text))
    }

    @Test(arguments: [
        "", "this is ((( not a query", "kMDItemFSName", #"== "a""#, "kMDItemFSName == ", #"kMDItemFSName == "a" &&"#,
        "*", #"(kMDItemFSName == "a""#,
    ])
    func refused(_ text: String) {
        #expect(!QueryText.isValid(text))
    }

    @Test(arguments: [#"kMDItemFSName == "a")"#, #"kMDItemFSName == "a" AND kMDItemFSSize == 5"#])
    func takenWithWhatFollowsIgnored(_ text: String) {
        #expect(QueryText.isValid(text))
    }

    @Test func quotesAndEscapes() {
        #expect(QueryText.isValid(#"kMDItemFSName == "a \" b""#))
        #expect(QueryText.isValid(#"kMDItemFSName == "a && b""#))
        #expect(!QueryText.isValid(#"kMDItemFSName == "unclosed"#))
        #expect(!QueryText.isValid("kMDItemFSSize == 1 || "))
        #expect(QueryText.isValid("trueName == 1"))
        #expect(!QueryText.isValid("InRange(kMDItemFSSize, 1"))
    }
}
