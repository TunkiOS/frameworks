import NetworkPrivate
import Testing

/// The examples are those of RFC 6455.
@Suite struct WebSocketTests {
    @Test func digests() {
        #expect(sha1("abc".utf8).map { ($0 < 16 ? "0" : "") + String($0, radix: 16) }.joined() == "a9993e364706816aba3e25717850c26c9cd0d89d")
        #expect(["", "f", "fo", "foo"].map { base64(Array($0.utf8)) } == ["", "Zg==", "Zm8=", "Zm9v"])
        #expect(WebSocketHandshake.accepting("dGhlIHNhbXBsZSBub25jZQ==") == "s3pPLMBiTxaQ9kYGzzhZRbK+xOo=")
    }

    @Test func frames() throws {
        let hello = Array("Hello".utf8), masked: [UInt8] = [0x81, 0x85, 0x37, 0xfa, 0x21, 0x3d, 0x7f, 0x9f, 0x4d, 0x51, 0x58]
        #expect(webSocketFrame(WebSocketOpcode.text, hello) == [0x81, 0x05] + hello)
        #expect(webSocketFrame(WebSocketOpcode.text, hello, mask: [0x37, 0xfa, 0x21, 0x3d]) == masked)
        #expect(webSocketFrame(WebSocketOpcode.binary, [UInt8](repeating: 0, count: 256)).prefix(4) == [0x82, 0x7e, 0x01, 0x00])
        #expect(webSocketFrame(WebSocketOpcode.binary, [UInt8](repeating: 0, count: 65536)).prefix(10) == [0x82, 0x7f, 0, 0, 0, 0, 0, 1, 0, 0])
        var reader = WebSocketReader(expectsMask: true, limit: 0)
        reader.add(Array(masked.dropLast()))
        #expect(try reader.next() == nil)
        reader.add([masked.last!])
        #expect(try reader.next() == .init(opcode: 1, payload: hello))
    }

    @Test func fragments() throws {
        var reader = WebSocketReader(expectsMask: false, limit: 5)
        // A ping can come between the parts of a message.
        reader.add(webSocketFrame(1, [1, 2], isFinal: false) + webSocketFrame(9, [7]) + webSocketFrame(0, [3], isFinal: false) + webSocketFrame(0, [4, 5]))
        #expect(try reader.next() == .init(opcode: 9, payload: [7]))
        #expect(try reader.next() == .init(opcode: 1, payload: [1, 2, 3, 4, 5]))
        reader.add(webSocketFrame(8, webSocketClosing(1001, reason: [65])) + webSocketFrame(8, webSocketClosing(1005)))
        #expect(try reader.next() == .init(opcode: 8, payload: [65], closeCode: 1001))
        #expect(try reader.next() == .init(opcode: 8, payload: [], closeCode: 1005))
    }

    @Test(arguments: [webSocketFrame(1, [1], mask: [1, 2, 3, 4]), webSocketFrame(3, []), webSocketFrame(0, []), webSocketFrame(8, [3]), webSocketFrame(9, [], isFinal: false), [0xc1, 0]])
    func violations(_ bytes: [UInt8]) {
        #expect(throws: WebSocketReader.Problem.violation) {
            var reader = WebSocketReader(expectsMask: false, limit: 0)
            reader.add(bytes)
            _ = try reader.next()
        }
    }

    @Test func tooLong() {
        #expect(throws: WebSocketReader.Problem.tooBig) {
            var reader = WebSocketReader(expectsMask: false, limit: 5)
            reader.add(webSocketFrame(1, [1, 2, 3], isFinal: false) + webSocketFrame(0, [4, 5, 6]))
            _ = try reader.next()
        }
    }

    private func head(_ bytes: [UInt8]) throws -> MessageHead {
        var queue = ByteQueue()
        queue.append(bytes)
        return try #require(try MessageHead.take(from: &queue))
    }

    @Test func handshakes() throws {
        let address = try #require(ResourceAddress("ws://example.com:81/chat"))
        // A field with a line break would be two, and is left out.
        let request = WebSocketHandshake.request(for: address, key: "key", subprotocols: ["a", "b"], fields: [HeaderField("X-A", "1"), HeaderField("X-B", "1\r\nX-C: 2")])
        let asked = try head(request)
        #expect(asked.start == "GET /chat HTTP/1.1" && asked.value("host") == "example.com:81")
        let offer = try WebSocketHandshake.Offer(asked)
        #expect(offer.subprotocols == ["a", "b"] && offer.fields == [HeaderField("Host", "example.com:81"), HeaderField("X-A", "1")])
        let accepted = try head(WebSocketHandshake.acceptance(of: offer, subprotocol: "b", fields: [HeaderField("X-D", "3")]))
        let agreement = try WebSocketHandshake.Agreement(accepted, key: "key", offered: ["a", "b"])
        #expect(agreement.subprotocol == "b" && agreement.fields == [HeaderField("X-D", "3")])
        #expect(throws: WebSocketHandshake.Problem.refused) { try WebSocketHandshake.Agreement(accepted, key: "other", offered: ["b"]) }
        #expect(throws: WebSocketHandshake.Problem.refused) { try WebSocketHandshake.Agreement(accepted, key: "key", offered: ["a"]) }
        #expect(throws: WebSocketHandshake.Problem.refused) { try WebSocketHandshake.Agreement(try head(WebSocketHandshake.refusal), key: "key", offered: []) }
        #expect(throws: WebSocketHandshake.Problem.refused) { try WebSocketHandshake.Offer(MessageHead("GET / HTTP/1.1\r\nHost: a")) }
    }

    @Test func partsOfHeads() throws {
        var queue = ByteQueue()
        queue.append("HTTP/1.1 200 OK\r\nA: b\r\n".utf8)
        #expect(try MessageHead.take(from: &queue) == nil)
        queue.append("\r\nrest".utf8)
        let head = try MessageHead.take(from: &queue)
        #expect(head?.fields == [HeaderField("A", "b")] && queue.takeAll() == Array("rest".utf8))
    }
}
