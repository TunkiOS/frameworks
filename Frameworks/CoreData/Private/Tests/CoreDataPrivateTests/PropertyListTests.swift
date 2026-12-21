import Testing
@testable import CoreDataPrivate

@Test func binaryPropertyListRoundTrips() throws {
    let value = PropertyListValue.dictionary([
        (.string("flag"), .bool(true)),
        (.string("off"), .bool(false)),
        (.string("number"), .integer(-42)),
        (.string("real"), .real(2.5)),
        (.string("date"), .date(1000)),
        (.string("data"), .data([1, 2, 3])),
        (.string("text"), .string("plain")),
        (.string("wide"), .string("caf\u{E9} \u{1F600}")),
        (.string("uid"), .uid(7)),
        (.string("list"), .array([.integer(1), .string(String(repeating: "x", count: 40))])),
        (.string("set"), .set([.null])),
    ])
    let read = try BinaryPropertyListReader(bytes: PropertyListWriter.write(value)).read()
    #expect(read == value)
    #expect(read["number"]?.integerValue == -42)
    #expect(read["flag"]?.boolValue == true)
    #expect(read["wide"]?.stringValue == "caf\u{E9} \u{1F600}")
    #expect(read["missing"] == nil)
}

@Test func malformedPropertyListsAreRejected() {
    #expect(throws: PropertyListError.notBinaryPropertyList) { try BinaryPropertyListReader(bytes: Array("<?xml version".utf8)) }
    var bytes = PropertyListWriter.write(.array([.integer(1)]))
    bytes.removeLast(4)
    #expect(throws: PropertyListError.self) { try BinaryPropertyListReader(bytes: bytes).read() }
    var unknown = PropertyListWriter.write(.integer(1))
    unknown[8] = 0x70
    #expect(throws: PropertyListError.unknownMarker(0x70)) { try BinaryPropertyListReader(bytes: unknown).read() }
}

@Test func keyedArchiveResolvesReferences() throws {
    let builder = ArchiveBuilder()
    let text = builder.add(.string("hello"))
    let root = builder.add(builder.object(["Thing", "NSObject"], [("label", .uid(text)), ("count", .integer(3)), ("none", .uid(0))]))
    let archive = try KeyedArchive(bytes: builder.bytes(top: [("root", root)]))
    let object = try #require(archive.topObject(forKey: "root"))
    #expect(object.className == "Thing")
    #expect(object.classHierarchy == ["Thing", "NSObject"])
    #expect(object.string(forKey: "label") == "hello")
    #expect(object.integer(forKey: "count") == 3)
    #expect(object.integer(forKey: "absent") == 0)
    #expect(!object.bool(forKey: "absent"))
    #expect(object.object(forKey: "none") == nil)
    #expect(archive.objects(ofClass: "Thing").count == 1)
    #expect(throws: KeyedArchive.ArchiveError.notKeyedArchive) {
        try KeyedArchive(bytes: PropertyListWriter.write(.dictionary([])))
    }
}
