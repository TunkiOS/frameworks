import NetworkPrivate
import Testing

@Suite struct LinkTests {
    @Test func rules() {
        var rules = InterfaceRules()
        #expect(rules.isEmpty && rules.allow("en0", .wifi))
        rules.prohibit(.wifi)
        rules.prohibit(.wifi)
        #expect(rules.prohibitedKinds == [.wifi] && !rules.allow("en0", .wifi) && rules.allow("en1", .wired))
        rules.clearProhibitedKinds()
        rules.requiredKind = .wired
        rules.prohibitedNames = ["en1"]
        #expect(!rules.allow("en0", .wifi) && !rules.allow("en1", .wired) && rules.allow("en2", .wired))
        rules = InterfaceRules()
        rules.prohibitsExpensive = true
        #expect(!rules.allow("pdp_ip0", .cellular) && rules.allow("en0", .wifi))
    }

    @Test func addressesTakeTurns() { #expect(inTurns(["6a", "6b", "6c"], ["4a"]) == ["6a", "4a", "6b", "6c"] && inTurns([], ["4a"]) == ["4a"]) }

    @Test func frames() {
        let plain = EthernetFrame(destination: [1, 2, 3, 4, 5, 6], source: [7, 8, 9, 10, 11, 12], type: 0x88b5, payload: [42])
        #expect(plain.bytes == [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 0x88, 0xb5, 42] && EthernetFrame(plain.bytes) == plain)
        var tagged = plain
        tagged.tag = 5
        #expect(tagged.bytes.dropFirst(12).prefix(6) == [0x81, 0, 0, 5, 0x88, 0xb5] && EthernetFrame(tagged.bytes) == tagged)
        #expect(EthernetFrame([1, 2, 3]) == nil)
        // Two frames as the kernel's filter gives them: with a header of 18 bytes each, at multiples of 4.
        func captured(_ frame: EthernetFrame) -> [UInt8] {
            let length = UInt8(frame.bytes.count), bytes = [0, 0, 0, 0, 0, 0, 0, 0, length, 0, 0, 0, length, 0, 0, 0, 18, 0] + frame.bytes
            return bytes + [UInt8](repeating: 0, count: (4 - bytes.count % 4) % 4)
        }
        #expect(EthernetFrame.captured(in: captured(plain) + captured(tagged)) == [plain, tagged])
        #expect(EthernetFrame.captured(in: Array(captured(plain).dropLast(4))).isEmpty)
    }

    /// A message of the routing table with an address of four bytes, a router and a mask.
    private func route(_ destination: [UInt8], mask: [UInt8], flags: UInt8, scope: UInt8 = 0) -> [UInt8] {
        var message = [UInt8](repeating: 0, count: 92)
        message[4] = 7
        (message[8], message[11], message[12]) = (flags, scope, 0x7)
        for address in [destination, [10, 0, 0, 1], mask] { message += [16, 2, 0, 0] + address + [UInt8](repeating: 0, count: 8) }
        message[0] = UInt8(message.count)
        return message
    }

    @Test func routes() {
        let router: [UInt8] = [16, 2, 0, 0, 10, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0], any: [UInt8] = [0, 0, 0, 0]
        let table = route(any, mask: any, flags: 3) + route([10, 0, 0, 0], mask: [255, 0, 0, 0], flags: 3) + route(any, mask: any, flags: 3, scope: 1) + route(any, mask: any, flags: 1)
        #expect(DefaultRoute.all(in: table).map(\.router) == [router, nil, router])
        #expect(DefaultRoute.all(in: table).allSatisfy { $0.isVersion4 && $0.interfaceIndex == 7 } && DefaultRoute.all(in: [1, 2, 3]).isEmpty)
    }
}
