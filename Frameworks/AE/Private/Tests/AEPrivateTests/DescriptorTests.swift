import AEPrivate
import Testing

/// The failure something ends with, or nothing.
func failure(_ body: () throws(Failure) -> Void) -> Failure? {
    do {
        try body()
        return nil
    } catch {
        return error
    }
}

/// A descriptor from its text.
func built(_ text: String) throws -> Descriptor {
    var none = NoBuildArguments()
    return try Builder.descriptor(from: Array(text.utf8), arguments: &none)
}

@Suite struct DescriptorTests {
    @Test func codes() {
        #expect(fourCharCode("abcd") == 0x6162_6364)
        #expect(fourCharCode("ab") == 0x6162_2020)
        #expect(Descriptor.code(Code.list).codeValue == Code.list)
        #expect(Descriptor.text("x").codeValue == nil)
    }

    @Test func places() throws {
        var list = Descriptor.emptyList
        try list.put(.int32(1), at: 0)
        try list.put(.int32(2), at: 2)
        try list.put(.int32(3), at: 0)
        try list.put(.int32(20), at: 2)
        #expect(list.printed == "[ 1, 20, 3 ]")
        let beyond = failure { () throws(Failure) in try list.put(.int32(9), at: 5) }
        let below = failure { () throws(Failure) in try list.put(.int32(9), at: -1) }
        #expect(beyond == .illegalIndex && below == .illegalIndex)
        #expect(try list.item(at: 1) == Field(key: Code.wildcard, value: .int32(1)))
        #expect(throws: Failure.notFound) { try list.item(at: 0) }
        #expect(throws: Failure.notFound) { try list.item(at: 4) }
    }

    @Test func removing() throws {
        var list = try built("[1,2,3]")
        try list.remove(at: 2)
        #expect(list.printed == "[ 1, 3 ]")
        let zero = failure { () throws(Failure) in try list.remove(at: 0) }
        let beyond = failure { () throws(Failure) in try list.remove(at: 3) }
        #expect(zero == .parameter && beyond == .notFound)
        var record = try built("{aaaa:1,bbbb:2}")
        try record.remove(at: 1)
        #expect(record.printed == "{ 'bbbb':2 }")
    }

    @Test func keywords() throws {
        var record = Descriptor.emptyRecord
        let first = fourCharCode("aaaa"), second = fourCharCode("bbbb")
        try record.set(.int32(1), forKey: first)
        try record.set(.int32(2), forKey: second)
        try record.set(.int32(3), forKey: first)
        #expect(record.printed == "{ 'aaaa':3, 'bbbb':2 }")
        #expect(try record.value(forKey: second) == .int32(2))
        try record.removeValue(forKey: first)
        let missing = failure { () throws(Failure) in try record.removeValue(forKey: first) }
        #expect(missing == .notFound)
        #expect(try record.count() == 1)
    }

    @Test func wrongKinds() throws {
        let list = Descriptor.emptyList, data = Descriptor.int32(1)
        #expect(throws: Failure.notADescriptor) { try list.value(forKey: Code.list) }
        #expect(throws: Failure.wrongDataType) { try data.count() }
        #expect(throws: Failure.wrongDataType) { try data.item(at: 1) }
        var record = Descriptor.emptyRecord
        let put = failure { () throws(Failure) in try record.put(data, at: 0) }
        #expect(put == .wrongDataType)
        #expect(record.isRecord && !list.isRecord && !data.isRecord)
    }

    @Test func equality() {
        #expect(Descriptor.int32(42) == .int32(42))
        #expect(Descriptor.int32(42) != .int16(42))
    }
}
