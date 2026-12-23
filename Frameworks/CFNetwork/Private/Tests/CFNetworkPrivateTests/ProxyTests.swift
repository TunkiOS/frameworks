import CFNetworkPrivate
import Foundation
import Testing

@Suite struct ProxyTests {
    private var rules: ProxyRules {
        var rules = ProxyRules()
        (rules.http, rules.https, rules.ftp, rules.socks) = (.init(host: "p", port: 81), .init(host: "s", port: nil), .init(host: "f", port: 83), .init(host: "k", port: nil))
        rules.exceptions = ["*.local", "10.0.0.0/8", "192.168/16", "Ex.com"]
        return rules
    }

    @Test func schemes() {
        let socks = ProxyRoute.socks(host: "k", port: 1080)
        #expect(rules.routes(scheme: "http", host: "h") == [.http(host: "p", port: 81), socks])
        #expect(rules.routes(scheme: "HTTPS", host: "h") == [.https(host: "s", port: 443), socks])
        #expect(rules.routes(scheme: "ftp", host: "h") == [.http(host: "f", port: 83), .ftp(host: "f", port: 83), socks])
        #expect(rules.routes(scheme: "ws", host: "h") == [socks])
        #expect(ProxyRules().routes(scheme: "http", host: "h") == [.direct])
    }

    @Test func exceptions() {
        for host in ["x.local", "10.2.3.4", "192.168.7.1", "ex.com", "EX.COM", "localhost", "127.0.0.1", "127.1.2.3", "::1"] { #expect(rules.routes(scheme: "http", host: host) == [.direct], "\(host)") }
        for host in ["www.ex.com", "11.2.3.4", "local", "10.2.3", "h"] { #expect(rules.routes(scheme: "http", host: host) != [.direct], "\(host)") }
        var plain = rules
        plain.excludesSimpleNames = true
        #expect(plain.routes(scheme: "http", host: "h") == [.direct] && plain.routes(scheme: "http", host: "a.b") != [.direct])
    }

    @Test func scripts() {
        var rules = ProxyRules()
        rules.script = "text"
        #expect(rules.routes(scheme: "http", host: "a.b") == [.script("text"), .direct])
        rules.scriptAddress = "http://h/x.pac"
        rules.http = .init(host: "p", port: nil)
        #expect(rules.routes(scheme: "http", host: "a.b") == [.scriptAt("http://h/x.pac"), .http(host: "p", port: 80)])
    }

    @Test func answers() {
        #expect(ProxyRules.routes(answer: "PROXY a:81 ;;  \tSOCKS\tb:82; direct") == [.http(host: "a", port: 81), .socks(host: "b", port: 82), .direct])
        #expect(ProxyRules.routes(answer: "PROXY a; PROXY [::1]:8; PROXY [::1]") == [.http(host: "a", port: 80), .http(host: "::1", port: 8), .http(host: "::1", port: 80)])
        #expect(ProxyRules.routes(answer: "SOCKS5 b:1; HTTPS c:2; PROXY") == [])
        #expect(ProxyRules.shortened(URL(string: "http://www.example.com:99/a?b")!) == "http://www.example.com:99/")
    }
}
