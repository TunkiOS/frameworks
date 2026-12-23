import Foundation
import Testing
@testable import CFNetworkPrivate

private func bytes(_ text: String) -> Data { Data(text.utf8) }

@Suite struct MessageTests {
    @Test func dates() {
        let date = Date(timeIntervalSince1970: 784_111_777)
        #expect(HTTPDate.string(date) == "Sun, 06 Nov 1994 08:49:37 GMT")
        for text in ["Sun, 06 Nov 1994 08:49:37 GMT", "Sunday, 06-Nov-94 08:49:37 GMT", "Sun Nov  6 08:49:37 1994"] { #expect(HTTPDate.date(text) == date) }
        #expect(HTTPDate.string(Date(timeIntervalSince1970: 1_709_164_800)) == "Thu, 29 Feb 2024 00:00:00 GMT")
        #expect(HTTPDate.string(Date(timeIntervalSince1970: -1)) == "Wed, 31 Dec 1969 23:59:59 GMT")
        for text in ["", "junk", "06 Nov 1994", "Sun, 06 Nov 1994 25:00:00 GMT", "0"] { #expect(HTTPDate.date(text) == nil) }
        for day in stride(from: -200_000, to: 200_000, by: 97) {
            let (y, m, d) = HTTPDate.civil(day)
            #expect(HTTPDate.dayNumber(y, m, d) == day)
        }
    }

    @Test func headers() {
        var headers = HTTPHeaders()
        headers["content-type"] = "a/b"
        #expect(headers.dictionary == ["Content-Type": "a/b"])
        headers["x-a"] = "1"
        headers.add("2", to: "X-A")
        #expect(headers.dictionary["X-A"] == "1,2" && headers["x-A"] == "1,2")
        headers["x-a"] = nil
        #expect(headers.dictionary == ["Content-Type": "a/b"])
        #expect(!HTTPHeaders.isValid(name: "a", value: "b\r\nc: d") && !HTTPHeaders.isValid(name: "a b", value: "") && HTTPHeaders.isValid(name: "X-A", value: "é"))
        #expect(HTTPHeaders.split("a, \"b, \\\" c\" ,d", by: ",") == ["a", "\"b, \\\" c\"", "d"])
    }

    @Test func methods() {
        #expect(HTTPMethod.canonical("post") == "POST" && HTTPMethod.canonical("foo") == "foo" && HTTPMethod.canonical("") == "")
        #expect(HTTPMethod.isIdempotent("PUT") && !HTTPMethod.isIdempotent("POST"))
    }

    @Test func contentTypes() {
        func check(_ field: String?, _ type: String?, _ charset: String?) {
            let result = ResponseInfo.contentType(field)
            #expect(result.type == type && result.charset == charset, "\(field ?? "nil")")
        }
        check("TEXT/html; Charset=UTF-8", "text/html", "utf-8")
        check("text/html; charset=\"utf-8\"", "text/html", "\"utf-8\"")
        check("text/html; charset = x", "text/html", nil)
        check("a/b; x=\";charset=no\"; charset=yes", "a/b", "yes")
        check("a/b, c/d", "a/b", nil)
        check(" foo ", "foo", nil)
        check("", nil, nil)
        check(nil, nil, nil)
    }

    @Test func sniffedTypes() {
        for (body, type) in [("\0\u{1}", "application/octet-stream"), (" <!DOCTYPE HTML>", "text/html"), ("<html>", "text/html"), ("GIF89a", "image/gif"), ("%PDF-1.4", "application/pdf"), ("{}", "text/plain"), ("é", "text/plain"), ("", "text/plain"), ("<?xml version", "text/xml")] {
            #expect(ResponseInfo.sniffedType(bytes(body)) == type)
        }
    }

    @Test func lengths() {
        for (text, length) in [("12", 12), ("-3", -1), ("abc", 0), ("12abc", 12), (" 7 ", 7), ("3, 3", 3)] as [(String, Int64)] {
            #expect(ResponseInfo.contentLength(text) == length)
        }
        #expect(ResponseInfo.contentLength(nil) == -1)
    }

    @Test func filenames() {
        func name(_ field: String) -> String? { ResponseInfo.filename(disposition: field) }
        #expect(name("attachment; filename=q.txt") == "q.txt")
        #expect(name("attachment; filename=\"/x/../a.txt\"") == "_x_.._a.txt")
        #expect(name("attachment; filename=no; filename*=UTF-8''%e2%82%ac.txt") == "€.txt")
        #expect(name("attachment; filename=\"a\\\"b\"") == "a\"b")
        #expect(name("attachment; filename=.htaccess") == "htaccess")
        #expect(name("filename=q") == nil && name("attachment; filename=") == nil)
        func suggested(_ url: String, _ type: String?) -> String { ResponseInfo.suggestedFilename(disposition: nil, url: URL(string: url), mimeType: type) }
        #expect(suggested("http://a.com/x/y.html", "text/html") == "y.html")
        #expect(suggested("http://a.com/", nil) == "a.com")
        #expect(suggested("http://a.com", "image/png") == "Unknown.png")
        #expect(suggested("http://x/a/b.txt", "image/png") == "b.txt.png")
        #expect(suggested("http://x/a/b%20c", "image/png") == "b c.png")
        #expect(suggested("http://x/a/", "text/html") == "a.html")
    }

    @Test func statuses() {
        for (code, text) in [(200, "no error"), (199, "informational"), (299, "success"), (399, "redirected"), (404, "not found"), (499, "client error"), (599, "server error"), (0, "server error"), (600, "")] {
            #expect(ResponseInfo.text(status: code) == text)
        }
    }

    @Test func dataURLs() {
        #expect(DataURL("data:text/html;charset=utf-8;base64,aGk=")?.data == bytes("hi"))
        #expect(DataURL("data:text/html;charset=utf-8;base64,aGk=")?.charset == "utf-8")
        #expect(DataURL("data:,a%20b")?.data == bytes("a b") && DataURL("data:,x")?.mimeType == "text/plain")
        #expect(DataURL("data:nocomma") == nil && DataURL("http://a") == nil)
    }

    @Test func requests() {
        var headers = HTTPHeaders()
        headers["Host"] = HTTPRequestMessage.host("a.com", port: 80, isSecure: false)
        headers["X-Bad"] = "1\r\nX: 2"
        #expect(HTTPRequestMessage.head(method: "GET", target: "", headers: headers) == bytes("GET / HTTP/1.1\r\nHost: a.com\r\n\r\n"))
        #expect(HTTPRequestMessage.host("::1", port: 8080, isSecure: true) == "[::1]:8080")
        #expect(HTTPRequestMessage.chunk(Data(count: 26)).prefix(4) == bytes("1a\r\n"))
    }

    /// Reads a response a byte at a time and all at once: both must give the same.
    private func read(_ text: String, method: String = "GET", closes: Bool = false) throws -> (heads: [HTTPResponseReader.Head], body: String, rest: Data?) {
        func run(_ pieces: [Data]) throws -> (heads: [HTTPResponseReader.Head], body: String, rest: Data?) {
            var reader = HTTPResponseReader(method: method), heads: [HTTPResponseReader.Head] = [], body = Data(), rest: Data?
            var events = try pieces.flatMap { reader.isDone ? [] : try reader.read($0) }
            if closes { events += try reader.close() }
            for event in events {
                switch event {
                case .informational(let head), .head(let head): heads.append(head)
                case .data(let data): body += data
                case .end(let left): rest = left
                }
            }
            return (heads, String(decoding: body, as: UTF8.self), rest)
        }
        let whole = try run([bytes(text)]), pieces = try run(text.utf8.map { Data([$0]) })
        #expect(whole.heads == pieces.heads && whole.body == pieces.body && (whole.rest == nil) == (pieces.rest == nil))
        return whole
    }

    @Test func responses() throws {
        let plain = try read("HTTP/1.1 200 OK\r\nContent-Length: 5\r\nX-A: 1\r\nx-a: 2\r\n\r\nhelloHTTP")
        #expect(plain.body == "hello" && plain.rest == bytes("HTTP") && plain.heads[0].headers["X-A"] == "1, 2" && plain.heads[0].keepsAlive)
        let chunked = try read("HTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\n\r\n3;x=y\r\none\r\nA\r\n0123456789\r\n0\r\nTrailer: x\r\n\r\n")
        #expect(chunked.body == "one0123456789" && chunked.rest != nil)
        let closed = try read("HTTP/1.1 200 OK\r\n\r\nuntil", closes: true)
        #expect(closed.body == "until" && closed.rest != nil && !closed.heads[0].keepsAlive)
        let informed = try read("HTTP/1.1 100 Continue\r\n\r\nHTTP/1.1 204 No\r\n\r\n")
        #expect(informed.heads.map(\.status) == [100, 204] && informed.rest != nil)
        #expect(try read("HTTP/1.1 200 OK\r\nContent-Length: 5\r\n\r\n", method: "HEAD").rest != nil)
        #expect(try read("HTTP/1.1 304 X\nContent-Length: 5\n\n").rest != nil)
        #expect(try read("HTTP/1.1 101 S\r\nUpgrade: websocket\r\n\r\n").heads[0].status == 101)
        #expect(try !read("HTTP/1.0 200 OK\r\nContent-Length: 0\r\n\r\n").heads[0].keepsAlive)
    }

    @Test func messageWithoutHead() throws { #expect(try read("garbage\r\n\r\n", closes: true).body == "garbage\r\n\r\n") }

    @Test func badResponses() {
        #expect(throws: HTTPResponseReader.Failure.lost) { try read("HTTP/1.1 200 OK\r\nContent-Length: 100\r\n\r\nabc", closes: true) }
        #expect(throws: HTTPResponseReader.Failure.lost) { try read("", closes: true) }
        #expect(throws: HTTPResponseReader.Failure.badResponse) { try read("HTTP/1.1 x\r\n\r\n") }
        #expect(throws: HTTPResponseReader.Failure.badResponse) { try read("HTTP/1.1 200 OK\r\nTransfer-Encoding: chunked\r\n\r\nzz\r\n") }
    }

    @Test func redirects() {
        for (status, method, result) in [(301, "POST", "GET"), (301, "PUT", "PUT"), (302, "POST", "GET"), (302, "HEAD", "HEAD"), (303, "PUT", "GET"), (303, "HEAD", "GET"), (307, "POST", "POST"), (308, "PUT", "PUT")] {
            #expect(Redirect.method(status: status, method: method) == result)
        }
        let url = URL(string: "http://a.com/x/y?q#f")!
        #expect(Redirect.url(location: "z", from: url)?.absoluteString == "http://a.com/x/z#f")
        #expect(Redirect.url(location: "/é b#g", from: url)?.absoluteString == "http://a.com/%C3%A9%20b#g")
        #expect(Redirect.url(location: "", from: url) == nil)
        #expect(Redirect.isSameOrigin(url, URL(string: "HTTP://A.com:80/")!) && !Redirect.isSameOrigin(url, URL(string: "https://a.com/")!))
    }
}
