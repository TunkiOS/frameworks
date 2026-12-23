import CFNetworkPrivate
import Foundation
import Testing

@Suite struct MessageRecordTests {
    private func read(_ text: String, isRequest: Bool = false) -> MessageRecord {
        var record = MessageRecord(isRequest: isRequest)
        record.append(Data(text.utf8))
        return record
    }
    private func text(_ data: Data?) -> String? { data.map { String(decoding: $0, as: UTF8.self) } }

    @Test func requests() {
        var request = MessageRecord(method: "get", url: URL(string: "http://user:pw@h:81/a%20b/c?d=e#f")!, version: "HTTP/1.1")
        #expect(text(request.bytes) == "GET /a%20b/c?d=e HTTP/1.1\r\n\r\n")
        request.set("x-One", "1")
        request.set("content-type", "a")
        request.set("X-ONE", "2")
        request.set("Host", "h")
        request.body = Data("body".utf8)
        #expect(text(request.bytes) == "GET /a%20b/c?d=e HTTP/1.1\r\nHost: h\r\nX-ONE: 2\r\nContent-Type: a\r\n\r\nbody")
        request.set("x-one", nil)
        #expect(request.headers["X-One"] == nil)
        #expect(request.url?.absoluteString == "http://user:pw@h:81/a%20b/c?d=e#f")
        #expect(MessageRecord(method: "GET", url: URL(string: "https://h")!, version: "HTTP/1.0").startLine == "GET / HTTP/1.0")
        #expect(MessageRecord(method: "GET", url: URL(string: "x?y", relativeTo: URL(string: "http://h:8/a/b"))!, version: "HTTP/1.1").startLine == "GET /a/x?y HTTP/1.1")
    }

    /// A value can't begin another line, which would let it add fields.
    @Test func lineBreaks() {
        var request = MessageRecord(method: "GET", url: URL(string: "http://h/")!, version: "HTTP/1.1")
        request.set("Z", "a\r\nB: c")
        request.set("Y\n", "a")
        request.set("E", "")
        #expect(text(request.bytes) == "GET / HTTP/1.1\r\nE: \r\n\r\n")
    }

    @Test func responses() {
        func line(_ status: Int, _ reason: String? = nil) -> String? { MessageRecord(status: status, reason: reason, version: "HTTP/1.1").startLine }
        #expect(line(404) == "HTTP/1.1 404 Not Found")
        #expect(line(200, "Fine") == "HTTP/1.1 200 Fine")
        #expect(line(200, "") == "HTTP/1.1 200 ")
        #expect(line(299) == "HTTP/1.1 299 OK")
        #expect(line(99) == "HTTP/1.1 099 Continue")
        #expect(line(1000) == "HTTP/1.1 000 Internal Server Error")
    }

    @Test func emptyMessages() {
        #expect(MessageRecord(isRequest: true).bytes == nil)
        #expect(text(MessageRecord(isRequest: false).bytes) == "\r\n\r\n")
        #expect(MessageRecord(isRequest: false).status == 200)
    }

    /// The pieces may end anywhere.
    @Test(arguments: 1...12) func pieces(size: Int) {
        let whole = Array("HTTP/1.1 404 Not  Found\r\nX: a\r\n b\r\nSet-Cookie: a=b\r\nSet-Cookie: c=d\r\nbad line\r\n: none\r\n\r\nbody\r\n\r\n".utf8)
        var record = MessageRecord(isRequest: false)
        for start in stride(from: 0, to: whole.count, by: size) { record.append(Data(whole[start..<min(start + size, whole.count)])) }
        #expect(record.isComplete)
        #expect(record.status == 404)
        #expect(record.reason == "Not  Found")
        #expect(record.headers.dictionary == ["X": "a b", "Set-Cookie": "a=b, c=d"])
        #expect(text(record.body) == "body\r\n\r\n")
    }

    @Test func reading() {
        #expect(read("HTTP/1.1 200\r\n\r\n").startLine == "HTTP/1.1 200")
        #expect(read("HTTP/1.1 200\r\n\r\n").body == nil)
        #expect(read("HTTP/1.0 200 OK\nA: b\n\nbody").headers["a"] == "b")
        #expect(!read("HTTP/1.1 200 OK\r\nA: b\r\n").isComplete)
        for text in ["garbage\r\n\r\n", "HTTP/1.1 abc OK\r\n\r\n", "\r\n\r\nHTTP/1.1 200 OK\r\n\r\n", "HTTP/2 200 \r\n\r\n"] {
            let record = read(text)
            #expect(record.isComplete && record.version == nil && record.body == Data(text.utf8))
        }
        // Bytes that aren't ASCII are written as they were read.
        let bytes = Data("HTTP/1.1 200 OK\r\nA: é\r\n\r\n".utf8)
        var record = MessageRecord(isRequest: false)
        record.append(bytes)
        #expect(record.bytes == bytes)
    }

    @Test func readingRequests() {
        func url(_ text: String) -> String? { read(text, isRequest: true).url?.absoluteString }
        #expect(url("GET /p?q HTTP/1.1\r\nHost: h.com:80\r\n\r\n") == "http://h.com:80/p?q")
        #expect(url("GET / HTTP/1.1\r\n\r\n") == "fake://host/")
        #expect(url("GET http://a.b/c HTTP/1.0\r\n\r\n") == "http://a.b/c")
        #expect(url("CONNECT h:443 HTTP/1.1\r\nHost: h:443\r\n\r\n") == "h:443")
        #expect(url("GET /a b HTTP/1.1\r\n\r\n") == "fake://host/a%20b")
        #expect(url("nonsense\r\n\r\n") == nil)
        #expect(read("GET http://a.b/c HTTP/1.0\r\n\r\n", isRequest: true).startLine == "GET /c HTTP/1.0")
        #expect(read("nonsense\r\n\r\n", isRequest: true).isComplete)
        var made = MessageRecord(method: "PUT", url: URL(string: "http://h/x")!, version: "HTTP/1.1")
        made.append(Data("A: b\r\n\r\nzz".utf8))
        #expect(text(made.bytes) == "PUT /x HTTP/1.1\r\nA: b\r\n\r\nzz")
    }

    // MARK: Passwords

    private let url = URL(string: "http://h:8/dir/x?y")!

    @Test func basicPlaces() {
        var place = PasswordGuard(field: "Basic realm=\"R\"", url: url, isProxy: false)
        #expect(place.method == "Basic" && place.realm == "R" && !place.countsAnswers)
        #expect(place.domains.map(\.absoluteString) == ["http://h:8/dir/"])
        #expect(["/dir/z", "/dir/sub/k"].allSatisfy { place.covers(URL(string: "http://h:8" + $0)!) })
        #expect(!["http://h:8/", "http://h:8/directory", "http://h/dir/x", "https://h:8/dir/x"].contains { place.covers(URL(string: $0)!) })
        let field = place.answer(user: "Aladdin", password: "open sesame", method: "GET", target: "/", clientNonce: "")
        #expect(field?.name == "Authorization" && field?.value == "Basic QWxhZGRpbjpvcGVuIHNlc2FtZQ==") // RFC 7617
        #expect(PasswordGuard(field: "Basic", url: url, isProxy: false).realm == "h")
    }

    @Test func digestPlaces() {
        let whole = PasswordGuard(field: "Basic realm=\"b\", Digest realm=\"D\", nonce=\"n\"", url: url, isProxy: false)
        #expect(whole.method == "Digest" && whole.domains.map(\.absoluteString) == ["http://h:8"] && whole.covers(URL(string: "http://h:8/")!))
        var parts = PasswordGuard(field: "Digest realm=\"D\", nonce=\"n\", qop=\"auth\", domain=\"/a http://other/b\"", url: url, isProxy: false)
        #expect(parts.domains.map(\.absoluteString) == ["http://h:8/a", "http://other/b"] && parts.countsAnswers)
        #expect(["http://h:8/a/b", "http://other/b", "http://h:8/dir/z"].allSatisfy { parts.covers(URL(string: $0)!) })
        #expect(!["http://h:8/", "http://h:8/ab", "http://other/"].contains { parts.covers(URL(string: $0)!) })
        for count in 1...2 { #expect(parts.answer(user: "u", password: "p", method: "GET", target: "/", clientNonce: "c")?.value.contains("nc=0000000\(count)") == true) }
    }

    @Test func proxiesAndUnknownWays() {
        var proxy = PasswordGuard(field: "Basic", url: url, isProxy: true)
        #expect(proxy.covers(URL(string: "http://elsewhere/")!))
        #expect(proxy.answer(user: "u", password: "p", method: "GET", target: "/", clientNonce: "")?.name == "Proxy-Authorization")
        #expect(PasswordGuard(field: "Bearer realm=\"x\"", url: url, isProxy: false).challenge == nil)
        #expect(PasswordGuard(field: "Basic", url: nil, isProxy: false).challenge == nil)
    }
}
