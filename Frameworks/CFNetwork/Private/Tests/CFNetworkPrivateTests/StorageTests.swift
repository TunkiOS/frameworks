import Foundation
import Testing
@testable import CFNetworkPrivate

private let now = Date(timeIntervalSince1970: 1_700_000_000)

@Suite struct StorageTests {
    private func parse(_ field: String, secure: Bool = false) -> [Cookie] { Cookie.parse(field, host: "a.com", path: "/x/y/z", isSecure: secure, now: now) }

    @Test func cookieParsing() {
        let first = parse("n=v")[0]
        #expect(first.domain == "a.com" && first.path == "/x/y" && first.isSessionOnly)
        #expect(parse("n=v; domain=a.com")[0].domain == ".a.com" && parse("n=v; domain=1.2.3.4")[0].domain == "1.2.3.4")
        #expect(parse("n=v; Secure").isEmpty && parse("n=v; Secure", secure: true)[0].isSecure)
        #expect(parse("n=v; SameSite=LAX; HttpOnly")[0].sameSite == "lax" && parse("n=v; HttpOnly")[0].isHTTPOnly)
        #expect(parse("=b").isEmpty && parse("a").isEmpty && parse("").isEmpty && parse("a=")[0].value == "" && parse("a=b=c")[0].value == "b=c")
        #expect(parse("a=\"q\"; path=\"/p\"")[0].value == "\"q\"" && parse("a=\"q\"; path=\"/p\"")[0].path == "/p")
        #expect(parse("a=b; port=\"80,81\"; version=1; comment=c")[0].ports == [0])
        let two = parse("a=1; expires=Wed, 15 Nov 2023 00:00:00 GMT, b=2; path=/")
        #expect(two.map(\.name) == ["a", "b"] && two[0].expires == HTTPDate.date("Wed, 15 Nov 2023 00:00:00 GMT") && two[1].path == "/")
        #expect(Cookie.header(parse("a=1, b=2 3")) == "a=1; b=2 3")
    }

    @Test func cookieLifetimes() {
        #expect(parse("a=b; max-age=10; expires=Wed, 15 Nov 2023 00:00:00 GMT")[0].expires == now + 10)
        #expect(parse("a=b; max-age=0")[0].expires == now)
        #expect(parse("a=b; max-age=99999999999")[0].expires == now + 400 * 86400)
        #expect(parse("a=b; expires=junk")[0].isSessionOnly)
        #expect(Cookie(name: "a", value: "b", domain: "c", path: "/", expires: .distantFuture, now: now).expires == now + 400 * 86400)
    }

    @Test func cookieMatching() {
        func cookie(_ name: String, _ domain: String, _ path: String = "/") -> Cookie { Cookie(name: name, value: "", domain: domain, path: path, now: now) }
        var jar = CookieJar()
        for item in [cookie("host", "a.com"), cookie("dom", ".a.com"), cookie("deep", "a.com", "/x/y")] { jar.set(item, now: now) }
        func names(_ host: String, _ path: String) -> [String] { jar.cookies(host: host, path: path, isSecure: false, now: now).map(\.name) }
        #expect(names("A.com", "/x/y/z") == ["deep", "host", "dom"] && names("b.a.com", "/x/y") == ["dom"] && names("a.com", "/x/yy") == ["host", "dom"] && names("ba.com", "/") == [])
        var secure = cookie("s", "a.com")
        secure.isSecure = true
        jar.set(secure, now: now)
        #expect(!names("a.com", "/").contains("s") && jar.cookies(host: "a.com", path: "/", isSecure: true, now: now).contains(secure))
        var over = cookie("host", "a.com")
        over.expires = now
        jar.set(over, now: now)
        #expect(!names("a.com", "/").contains("host"))
        jar.delete(cookie("dom", ".a.com"))
        jar.removeAll(since: now + 1)
        #expect(jar.cookies.count == 2)
        jar.removeAll(since: now)
        #expect(jar.cookies.isEmpty)
    }

    @Test func cookiePolicies() {
        func cookies(_ policy: CookieJar.Policy, _ domain: String, main: String?) -> Int {
            var jar = CookieJar()
            jar.policy = policy
            jar.set([Cookie(name: "a", value: "", domain: domain, path: "/", now: now)], host: "t.com", mainHost: main, now: now)
            return jar.cookies.count
        }
        #expect(cookies(.never, "t.com", main: nil) == 0 && cookies(.always, "t.com", main: "z.com") == 1)
        #expect(cookies(.mainDocument, "t.com", main: "z.com") == 0 && cookies(.mainDocument, "t.com", main: "www.t.com") == 1 && cookies(.mainDocument, "t.com", main: nil) == 1)
        #expect(cookies(.always, ".b.com", main: nil) == 0 && cookies(.always, ".com", main: nil) == 0)
    }

    private func decide(_ policy: CacheRules.Policy, _ response: [String: String], age: TimeInterval = 5, request: [String: String] = [:]) -> CacheRules.Decision {
        CacheRules.decide(policy: policy, request: HTTPHeaders(request), stored: (200, HTTPHeaders(response), HTTPHeaders(), now), now: now + age)
    }

    @Test func freshness() {
        #expect(decide(.useProtocol, ["Cache-Control": "max-age=10"]) == .useStored)
        #expect(decide(.useProtocol, ["Cache-Control": "max-age=10", "ETag": "e"], age: 11) == .revalidate(["If-None-Match": "e"]))
        #expect(decide(.useProtocol, ["Cache-Control": "max-age=10", "Age": "6"]) == .load)
        #expect(decide(.useProtocol, ["Cache-Control": "no-cache", "Last-Modified": "x"]) == .revalidate(["If-Modified-Since": "x"]))
        #expect(decide(.useProtocol, ["Expires": HTTPDate.string(now + 100), "Date": HTTPDate.string(now)]) == .useStored)
        #expect(decide(.useProtocol, ["Last-Modified": HTTPDate.string(now - 1000), "Date": HTTPDate.string(now)]) == .useStored)
        #expect(decide(.useProtocol, [:]) == .load && decide(.useProtocol, ["Cache-Control": "max-age=10"], request: ["Cache-Control": "no-cache"]) == .load)
        #expect(decide(.elseLoad, [:], age: 1e6) == .useStored && decide(.ignoreLocal, ["Cache-Control": "max-age=10"]) == .load)
        #expect(decide(.revalidate, ["Cache-Control": "max-age=10", "ETag": "e"]) == .revalidate(["If-None-Match": "e"]))
        #expect(decide(.useProtocol, ["Cache-Control": "max-age=10", "Vary": "Accept"], request: ["Accept": "x"]) == .load)
        #expect(CacheRules.decide(policy: .dontLoad, request: HTTPHeaders(), stored: nil) == .fail && CacheRules.decide(policy: .elseLoad, request: HTTPHeaders(), stored: nil) == .load)
        #expect(CacheRules.updated(HTTPHeaders(["A": "1", "Content-Length": "5"]), by: HTTPHeaders(["A": "2", "Content-Length": "0"])).dictionary == ["A": "2", "Content-Length": "5"])
    }

    @Test func storable() {
        func check(_ method: String, _ status: Int, _ response: [String: String] = [:]) -> [Bool] {
            [CacheRules.isOffered(method: method, status: status, request: HTTPHeaders(), response: HTTPHeaders(response)),
             CacheRules.isStorable(method: method, status: status, request: HTTPHeaders(), response: HTTPHeaders(response))]
        }
        #expect(check("GET", 200) == [true, true] && check("POST", 200) == [true, false] && check("PUT", 200) == [false, false] && check("GET", 302) == [false, false])
        #expect(check("GET", 200, ["Cache-Control": "no-store"]) == [false, false] && check("GET", 200, ["Vary": "*"]) == [true, false])
    }

    @Test func store() {
        var store = CostLimitedStore<Int>(capacity: 100)
        store.set(1, cost: 50, for: "big")
        #expect(store.value(for: "big") == nil && store.totalCost == 0)
        for i in 0..<20 { store.set(i, cost: 5, for: "\(i)") }
        #expect(store.value(for: "0") == 0 && store.totalCost == 100)
        store.set(20, cost: 5, for: "20")
        #expect(store.value(for: "0") == 0 && store.value(for: "1") == nil)
        store.removeAll { $0 < 10 }
        #expect(store.totalCost == 55)
        store.capacity = 10
        #expect(store.totalCost == 10)
    }

    private func hex(_ function: ([UInt8]) -> [UInt8], _ text: String) -> String { Hash.hex(function(Array(text.utf8))) }

    @Test func hashes() {
        #expect(hex(Hash.md5, "") == "d41d8cd98f00b204e9800998ecf8427e" && hex(Hash.md5, "abc") == "900150983cd24fb0d6963f7d28e17f72")
        #expect(hex(Hash.md5, String(repeating: "1234567890", count: 8)) == "57edf4a22be3c955ac49da2e2107b67a")
        #expect(hex(Hash.sha1, "abc") == "a9993e364706816aba3e25717850c26c9cd0d89d")
        #expect(hex(Hash.sha256, "abc") == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
        #expect(hex(Hash.sha256, "abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq") == "248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1")
    }

    @Test func challenges() {
        let field = "Basic realm=\"r, 1\", Digest realm=\"http-auth@example.org\", qop=\"auth, auth-int\", algorithm=MD5, nonce=\"7ypf/xlj9XXwfDPEoM4URrv/xwf94BcCAzFZH4GiTo0v\", opaque=\"FQhe/qaU925kfnzjCev0ciny7QMkPqMAFRtzCUYo5tdS\", Negotiate"
        let found = AuthenticationChallenge.parse(field)
        #expect(found.map(\.scheme) == [.digest, .basic] && found[1].realm == "r, 1")
        // The example of RFC 7616.
        let answer = found[0].answer(user: "Mufasa", password: "Circle of Life", method: "GET", uri: "/dir/index.html", clientNonce: "f2/wE4q74E6zIJEtWaHKaf5wv/H5QzzpXusqGemxURZJ")
        #expect(answer.contains("response=\"8ca523f5e9506fed4657c9700eebdbec\"") && answer.contains("nc=00000001") && answer.contains("qop=auth,") == false)
        var stronger = found[0]
        stronger.parameters["algorithm"] = "SHA-256"
        #expect(stronger.answer(user: "Mufasa", password: "Circle of Life", method: "GET", uri: "/dir/index.html", clientNonce: "f2/wE4q74E6zIJEtWaHKaf5wv/H5QzzpXusqGemxURZJ").contains("753927fa0e85d155564e2e272a28d1802ca10daf4496794697cf8db5856cb6c1"))
        #expect(found[1].answer(user: "u", password: "p", method: "GET", uri: "/", clientNonce: "") == "Basic dTpw")
        #expect(AuthenticationChallenge.parse("Digest realm=a, nonce=b, algorithm=SHA-512-256").isEmpty && AuthenticationChallenge.parse("Basic")[0].realm == nil)
    }

    @Test func webSocketHandshake() {
        #expect(WebSocket.accept(key: "dGhlIHNhbXBsZSBub25jZQ==") == "s3pPLMBiTxaQ9kYGzzhZRbK+xOo=")
        let headers = HTTPHeaders(["Upgrade": "WebSocket", "Connection": "Upgrade", "Sec-WebSocket-Accept": "s3pPLMBiTxaQ9kYGzzhZRbK+xOo="])
        #expect(WebSocket.isAccepted(status: 101, headers: headers, key: "dGhlIHNhbXBsZSBub25jZQ==") && !WebSocket.isAccepted(status: 101, headers: headers, key: "x") && !WebSocket.isAccepted(status: 200, headers: headers, key: "dGhlIHNhbXBsZSBub25jZQ=="))
    }

    @Test func webSocketFrames() throws {
        // The examples of RFC 6455, section 5.7.
        #expect(WebSocket.frame(.text, Data("Hello".utf8), mask: [0x37, 0xfa, 0x21, 0x3d]) == Data([0x81, 0x85, 0x37, 0xfa, 0x21, 0x3d, 0x7f, 0x9f, 0x4d, 0x51, 0x58]))
        #expect(WebSocket.frame(.binary, Data(count: 256), mask: [0, 0, 0, 0]).prefix(4) == Data([0x82, 0xfe, 1, 0]) && WebSocket.frame(.binary, Data(count: 65536), mask: [0, 0, 0, 0]).prefix(10) == Data([0x82, 0xff, 0, 0, 0, 0, 0, 1, 0, 0]))
        var reader = WebSocket.Reader(limit: 300)
        #expect(try reader.read(Data([0x81, 5, 0x48, 0x65, 0x6c])) == [])
        #expect(try reader.read(Data([0x6c, 0x6f, 1, 3, 0x48, 0x65, 0x6c, 0x89, 1, 9, 0x80, 2, 0x6c, 0x6f])) == [.text("Hello"), .ping(Data([9])), .text("Hello")])
        #expect(try reader.read(Data([0x82, 126, 1, 0]) + Data(count: 256)) == [.binary(Data(count: 256))])
        #expect(try reader.read(Data([0x88, 5, 0x0f, 0xa1]) + Data("why".utf8)) == [.close(code: 4001, reason: Data("why".utf8))])
        #expect(try reader.read(Data([0x88, 0])) == [.close(code: 1005, reason: Data())])
        func fails(_ bytes: [UInt8]) -> WebSocket.Failure? {
            var reader = WebSocket.Reader(limit: 10)
            do { _ = try reader.read(Data(bytes)); return nil } catch { return error as? WebSocket.Failure }
        }
        #expect(fails([0x82, 11]) == .tooBig && fails([0x81, 1, 0xff]) == .badText && fails([0x80, 0]) == .protocolError && fails([0x81, 0x81]) == .protocolError && fails([0xc1, 0]) == .protocolError && fails([0x09, 0]) == .protocolError)
        #expect(WebSocket.closePayload(code: 1001, reason: Data("r".utf8)) == Data([3, 0xe9, 0x72]) && WebSocket.closePayload(code: 1005, reason: nil).isEmpty)
    }
}
