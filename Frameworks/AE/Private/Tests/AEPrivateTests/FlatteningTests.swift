import AEPrivate
import Testing

@Suite struct FlatteningTests {
    private func bytes(_ text: String) -> [UInt8] { Array(text.utf8) }

    @Test func data() throws {
        let flat = Flattening.flatten(.int32(0x0102_0304))
        #expect(flat == bytes("dle2") + [0, 0, 0, 0] + bytes("long") + [0, 0, 0, 4, 1, 2, 3, 4])
        #expect(try Flattening.unflatten(flat) == .int32(0x0102_0304))
        // An unsigned number of 64 bits is left as it is.
        let wide = Descriptor(type: Code.uint64, bytes: [1, 2, 3, 4, 5, 6, 7, 8])
        #expect(Flattening.flatten(wide).suffix(8) == [1, 2, 3, 4, 5, 6, 7, 8])
        #expect(Flattening.data(of: .int32(1)) == [1, 0, 0, 0])
    }

    @Test func headers() throws {
        #expect(Flattening.data(of: .emptyList) == bytes("dle2") + [0, 0, 0, 0] + bytes("list") + [0, 0, 0, 24]
            + [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 24] + bytes("list") + [0, 0, 0, 0, 0, 0, 0, 0])
        // A record of a type of its own has only the number of items before them.
        #expect(Flattening.data(of: try built("abcd{aaaa:1}")) == bytes("dle2") + [0, 0, 0, 0] + bytes("abcd") + [0, 0, 0, 22]
            + [0, 0, 0, 1, 0, 0, 0, 0] + bytes("aaaashor") + [0, 0, 0, 2, 0, 1])
    }

    @Test func oddSizesAreFilledUp() throws {
        let list = try built("[\"abc\",\"d\"]")
        let flat = Flattening.flatten(list)
        #expect(flat.count == 40 + (8 + 4) + (8 + 2))
        #expect(try Flattening.unflatten(flat) == list)
    }

    @Test(arguments: [
        "[1,[2,\"x\"],{aaaa:[3]}]", "{aaaa:1,bbbb:abcd{cccc:efgh{dddd:2}}}", "[abcd{aaaa:\"odd\"},true()]", "[]", "{}", "abcd{aaaa:[]}",
    ])
    func roundTrips(_ text: String) throws {
        let value = try built(text)
        #expect(try Flattening.unflatten(Flattening.flatten(value)) == value)
        #expect(try Flattening.descriptor(type: value.type, bytes: Flattening.data(of: value)) == value)
    }

    @Test func events() throws {
        var event = Descriptor.event(eventClass: Code.list, eventID: Code.record, target: .null, returnID: 1, transactionID: 2, sender: 3)
        try event.set(.text("value"), forKey: Code.directObject)
        try event.markOptional(Code.directObject)
        #expect(try Flattening.unflatten(Flattening.flatten(event)) == event)
        let list = Descriptor(type: Code.list, content: .list([event]))
        #expect(try Flattening.unflatten(Flattening.flatten(list)) == list)
    }

    @Test func recordsThatLookLikeData() throws {
        let type = fourCharCode("abcd")
        let empty = try Flattening.unflatten(Flattening.flatten(try built("abcd{}")))
        #expect(empty == Descriptor(type: type, bytes: [UInt8](repeating: 0, count: 8)))
        // Items that don't fill the data exactly make no record.
        let item: [UInt8] = [0, 0, 0, 1, 0, 0, 0, 0] + bytes("aaaalong") + [0, 0, 0, 4, 1, 2, 3, 4]
        for body in [item + [0, 0], [0, 0, 0, 2] + item.dropFirst(4), [0, 0, 0, 1, 0, 0, 0, 5] + item.dropFirst(8)] {
            let data = Descriptor(type: type, bytes: body)
            #expect(try Flattening.unflatten(Flattening.flatten(data)) == data)
        }
        #expect(try Flattening.unflatten(Flattening.flatten(Descriptor(type: type, bytes: item))).isRecord)
    }

    @Test func bytesOfAnotherTypeStayData() throws {
        let form = Flattening.data(of: try built("{aaaa:1}"))
        let type = fourCharCode("abcd")
        #expect(try Flattening.descriptor(type: type, bytes: form) == Descriptor(type: type, bytes: form))
        #expect(try Flattening.descriptor(type: Code.record, bytes: form + [0]) == Descriptor(type: Code.record, bytes: form + [0]))
    }

    @Test func malformed() throws {
        let flat = Flattening.flatten(try built("[1,2]"))
        func changed(_ place: Int, _ value: UInt8) -> [UInt8] {
            var copy = flat
            copy[place] = value
            return copy
        }
        #expect(throws: Failure.truncated) { try Flattening.unflatten(Array(flat.prefix(4))) }
        #expect(throws: Failure.truncated) { try Flattening.unflatten(Array(flat.dropLast())) }
        #expect(throws: Failure.parameter) { try Flattening.unflatten(changed(0, 0)) }
        #expect(throws: Failure.parameter) { try Flattening.unflatten(changed(7, 1)) }
        #expect(throws: Failure.notFound) { try Flattening.unflatten(changed(35, 3)) }
        #expect(throws: Failure.corruptData) { try Flattening.unflatten(changed(46, 1)) }
        #expect(try Flattening.unflatten(changed(35, 1)).printed == "[ 1 ]")
        #expect(try Flattening.unflatten(flat + [9, 9]).printed == "[ 1, 2 ]")
        // No bytes stop the program, whatever word is changed.
        for place in flat.indices { _ = try? Flattening.unflatten(changed(place, 0xFF)) }
    }
}
