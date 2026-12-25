import AEPrivate
import Testing

@Suite struct EventTests {
    private let event = Descriptor.event(
        eventClass: fourCharCode("tstc"), eventID: fourCharCode("tsti"), target: Descriptor(type: Code.processID, bytes: [7, 0, 0, 0]),
        returnID: 12, transactionID: 34, sender: 56)

    @Test func attributes() throws {
        #expect(try event.count() == 0)
        #expect(event.isRecord)
        #expect(try event.attribute(forKey: Code.eventClass) == .code(fourCharCode("tstc")))
        #expect(try event.attribute(forKey: Code.eventID) == .code(fourCharCode("tsti")))
        #expect(try event.attribute(forKey: Code.address).type == Code.processID)
        #expect(try event.attribute(forKey: Code.returnID) == .int16(12))
        #expect(try event.attribute(forKey: Code.transactionID) == .int32(34))
        #expect(try event.attribute(forKey: Code.timeout) == .int32(0))
        #expect(try event.attribute(forKey: Code.interactionLevel) == .int32(0x70))
        #expect(try event.attribute(forKey: Code.eventSource) == .int16(3))
        #expect(try event.attribute(forKey: Code.sender) == Descriptor(type: Code.processSerialNumber, bytes: [1, 0, 0, 0, 56, 0, 0, 0]))
        #expect(try event.attribute(forKey: Code.replyRequested) == .int32(0))
        #expect(throws: Failure.notFound) { try event.attribute(forKey: Code.list) }
        #expect(throws: Failure.parameter) { try Descriptor.emptyRecord.attribute(forKey: Code.eventClass) }
    }

    @Test func parametersAndAttributesAreApart() throws {
        var event = event
        let key = fourCharCode("subj")
        try event.setAttribute(.text("s"), forKey: key)
        #expect(throws: Failure.notFound) { try event.value(forKey: key) }
        try event.set(.int32(1), forKey: key)
        #expect(try event.attribute(forKey: key) == .text("s"))
        #expect(try event.count() == 1)
    }

    @Test func optionalParameters() throws {
        var event = event
        let first = fourCharCode("aaaa"), second = fourCharCode("bbbb")
        try event.markOptional(first)
        try event.markOptional(second)
        try event.markOptional(first)
        #expect(event.optionalKeywords == [first, second])
        #expect(try event.attribute(forKey: Code.optionalKeywords).printed == "[ 'keyw'(\"aaaa\"), 'keyw'(\"bbbb\") ]")
    }

    @Test func reply() throws {
        let reply = event.reply(sender: 7)
        #expect(try reply.attribute(forKey: Code.eventClass).codeValue == Code.coreEventClass)
        #expect(try reply.attribute(forKey: Code.eventID).codeValue == Code.answer)
        #expect(try reply.attribute(forKey: Code.returnID) == .int16(12))
        #expect(try reply.attribute(forKey: Code.transactionID) == .int32(34))
        #expect(try reply.attribute(forKey: Code.address) == event.attribute(forKey: Code.sender))
    }
}
