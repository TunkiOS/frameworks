import AEPrivate
import Testing

@Suite struct StreamTests {
    private let key = fourCharCode("aaaa")

    @Test func nesting() throws {
        var stream = DescriptorStream()
        try stream.openList()
        try stream.write(.int32(1))
        try stream.openRecord(type: fourCharCode("abcd"))
        stream.writeKey(key)
        try stream.openData(type: Code.text)
        try stream.writeData(Array("he".utf8))
        try stream.writeData(Array("llo".utf8))
        try stream.closeData()
        let early = failure { () throws(Failure) in try stream.closeList() }
        #expect(early == .streamBadNesting)
        try stream.setRecordType(fourCharCode("efgh"))
        try stream.closeRecord()
        try stream.closeList()
        let result = try stream.close()
        #expect(result.printed == "[ 1, 'efgh'{ 'aaaa':\"hello\" } ]")
    }

    @Test func refusals() throws {
        var stream = DescriptorStream()
        let empty = failure { () throws(Failure) in _ = try stream.close() }
        let list = failure { () throws(Failure) in try stream.closeList() }
        let record = failure { () throws(Failure) in try stream.closeRecord() }
        let type = failure { () throws(Failure) in try stream.setRecordType(Code.list) }
        let data = failure { () throws(Failure) in try stream.writeData([1]) }
        #expect([empty, list, record, type, data].allSatisfy { $0 == .streamBadNesting })
    }

    @Test func closingWithSomethingOpen() throws {
        var one = DescriptorStream()
        try one.openList()
        try one.write(.int32(1))
        let result = try one.close()
        #expect(result.printed == "[ 1 ]")
        var two = DescriptorStream()
        try two.openList()
        try two.openList()
        let refused = failure { () throws(Failure) in _ = try two.close() }
        #expect(refused == .streamBadNesting)
    }

    @Test func leniency() throws {
        var stream = DescriptorStream()
        stream.writeKey(key)
        try stream.openRecord(type: Code.record)
        try stream.write(.int32(1))
        stream.writeKey(key)
        stream.writeKey(fourCharCode("bbbb"))
        try stream.write(.int32(2))
        try stream.closeRecord()
        try stream.write(.text("second"))
        let result = try stream.close()
        #expect(result.printed == "{ 'bbbb':2 }")
    }

    @Test func events() throws {
        let event = Descriptor.event(eventClass: Code.list, eventID: Code.record, target: .null, returnID: 1, transactionID: 0, sender: 1)
        var stream = try DescriptorStream(event: event)
        stream.writeKey(key)
        try stream.write(.int32(1))
        stream.markOptional(key)
        let result = try stream.close()
        #expect(try result.value(forKey: key) == .int32(1))
        #expect(result.optionalKeywords == [key])
        #expect(throws: Failure.notAnAppleEvent) { try DescriptorStream(event: .emptyRecord) }
    }

    @Test func dataOfARecordMakesTheRecord() throws {
        let record = try built("abcd{aaaa:1}")
        var stream = DescriptorStream()
        try stream.openData(type: record.type)
        try stream.writeData(Flattening.data(of: record))
        try stream.closeData()
        let result = try stream.close()
        #expect(result == record)
    }
}
