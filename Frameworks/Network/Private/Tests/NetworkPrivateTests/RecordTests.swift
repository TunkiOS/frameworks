import NetworkPrivate
import Testing

@Suite struct RecordTests {
    @Test func keysAndValues() {
        var record = TextRecord()
        #expect(record.bytes == [0])
        let results = [record.set("a", [1]), record.set("b", nil), record.set("c", []), record.set("A", [2, 3])]
        #expect(results == [true, true, true, true])
        // What is replaced goes to the end, whatever its case.
        #expect(record.entries.map(\.key) == ["b", "c", "A"])
        #expect([record.finding("a"), record.finding("B"), record.finding("c"), record.finding("d")] == [.value, .noValue, .emptyValue, .absent])
        #expect(record.bytes == [1, 98, 2, 99, 61, 4, 65, 61, 2, 3])
        #expect(TextRecord(bytes: record.bytes) == record)
    }

    @Test func keysThatCannotBe() {
        var record = TextRecord()
        let results = [record.set("", nil), record.set("a=b", nil), record.set("a\n", nil), record.set("big", [UInt8](repeating: 1, count: 251)),
                       record.set("big", [UInt8](repeating: 1, count: 250)), record.set(String(repeating: "k", count: 255), nil)]
        #expect(results == [false, false, false, false, true, false])
    }

    @Test func malformedBytes() {
        var record = TextRecord(bytes: [9, 1, 2])
        let wasSet = record.set("a", nil)
        #expect(!wasSet && !record.isWellFormed && record.entries.isEmpty && record.bytes == [9, 1, 2])
    }

    @Test func orderDoesNotCount() {
        let one = TextRecord(bytes: [1, 97, 1, 98]), other = TextRecord(bytes: [1, 98, 1, 97])
        #expect(one.says(sameAs: other) && one != other && !one.says(sameAs: TextRecord(bytes: [1, 97])))
    }

    @Test func serviceNames() {
        #expect(fullServiceName("a b.c", type: "_http._tcp", domain: "local.") == "a\\032b\\.c._http._tcp.local.")
    }

    @Test func addresses() throws {
        let address = try #require(ResourceAddress("https://User:pw@Example.com:8443/a?b=c#d"))
        #expect(address.scheme == "https" && address.host == "Example.com" && address.port == 8443 && address.target == "/a?b=c")
        #expect(ResourceAddress("ws://[::1]")?.host == "::1" && ResourceAddress("ws://[::1]")?.port == 80 && ResourceAddress("ws://h")?.target == "/")
        #expect(ResourceAddress("example.com") == nil && ResourceAddress("mailto:a@b")?.host == "")
        #expect(["ws", "wss", "ftp", "gopher"].map(ResourceAddress.usualPort(of:)) == [80, 443, 21, 0])
    }
}
