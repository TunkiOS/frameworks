import Testing
@testable import WebKitPrivate

// The expected values are what Apple's WebKit did on macOS 27.0 with the same calls, unless a comment says something else.

@Suite struct PageLoadTests {
    private func values(_ load: PageLoad) -> String { "\(load.address ?? "-") \(load.isLoading) \(load.progress)" }

    @Test func failing() {
        var load = PageLoad()
        #expect(values(load) == "- false 0.0")
        let number = load.begin("a:1")
        #expect(values(load) == "a:1 true 0.1")
        let tooEarly = load.fail(number), starts = load.answer(number, isAllowed: true), startsAgain = load.answer(number, isAllowed: true)
        #expect(!tooEarly && starts && !startsAgain && values(load) == "a:1 true 0.1")
        let fails = load.fail(number), failsAgain = load.fail(number)
        #expect(fails && !failsAgain && !load.isStopped && values(load) == "- false 0.1")
        load.settle(number)
        #expect(values(load) == "- false 1.0")
    }
    @Test func refusing() {
        var load = PageLoad()
        let number = load.begin("a:1"), starts = load.answer(number, isAllowed: false)
        #expect(!starts && values(load) == "- false 1.0")
    }
    @Test func replacing() {
        var load = PageLoad()
        let first = load.begin("a:1"), second = load.begin("a:2")
        let firstStarts = load.answer(first, isAllowed: true)
        #expect(!firstStarts && values(load) == "a:2 true 0.1")
        let secondStarts = load.answer(second, isAllowed: true), firstFails = load.fail(first)
        #expect(secondStarts && !firstFails && load.isLoading)
    }
    /// Not as Apple's: there, one that is stopped before its start seems to load for good.
    @Test func stoppingEarly() {
        var load = PageLoad()
        load.stop()
        #expect(values(load) == "- false 0.0")
        let number = load.begin("a:1")
        load.stop()
        let starts = load.answer(number, isAllowed: true), fails = load.fail(number)
        #expect(!starts && !fails && !load.isStopped && values(load) == "- false 1.0")
    }
    @Test func stopping() {
        var load = PageLoad()
        let number = load.begin("a:1"), starts = load.answer(number, isAllowed: true)
        load.stop()
        #expect(starts && load.isStopped && values(load) == "a:1 true 0.1")
        let fails = load.fail(number), next = load.begin("a:2")
        load.settle(number)
        #expect(fails && next != number && !load.isStopped && values(load) == "a:2 true 0.1")
    }
}

@Suite struct SiteTests {
    @Test func schemes() {
        for scheme in ["http", "HTTP", "https", "about", "data", "file", "blob", "ftp", "ws", "wss", "javascript", "applewebdata"] { #expect(Sites.isNative(scheme: scheme), "\(scheme)") }
        for scheme in ["myapp", "webkit-extension", "mailto", "x-apple-ql-id", "resource", ""] { #expect(!Sites.isNative(scheme: scheme), "\(scheme)") }
        #expect(["MyApp", "a+b-c.1"].allSatisfy(Sites.isValid(scheme:)) && !["", "my app", "1a", "é"].contains(where: Sites.isValid(scheme:)))
    }
    @Test(arguments: [
        ("a.b.example.com", "example.com"), (".example.com", "example.com"), ("x.y.co.uk", "y.co.uk"), ("a.com.au", "a.com.au"), ("x.gov.br", "x.gov.br"), ("localhost", "localhost"),
        ("127.0.0.1", "127.0.0.1"), ("b.co", "b.co"), ("a.b.de", "b.de"), ("::1", "::1"),
    ])
    func registered(host: String, name: String) { #expect(Sites.registered(host: host) == name) }
    @Test func cookies() {
        func sends(_ domain: String, _ path: String, to host: String, _ requested: String) -> Bool {
            Sites.sends(domain: domain, path: path, isSecure: false, toHost: host, path: requested, isEncrypted: false)
        }
        #expect(sends("www.example.com", "/", to: "www.example.com", "/") && !sends("other.org", "/", to: "sub.other.org", "/") && sends("localhost", "/", to: "LOCALHOST", ""))
        #expect(sends(".example.com", "/x", to: "www.example.com", "/x/y") && sends(".example.com", "/x", to: "example.com", "/x") && !sends(".example.com", "/", to: "badexample.com", "/"))
        #expect(!sends("other.org", "/x", to: "other.org", "/xx") && !sends("other.org", "/x", to: "other.org", "/") && sends("other.org", "/a/", to: "other.org", "/a/b"))
        func sendsSecure(to host: String, isEncrypted: Bool) -> Bool { Sites.sends(domain: host, path: "/", isSecure: true, toHost: host, path: "/", isEncrypted: isEncrypted) }
        #expect(sendsSecure(to: "a.org", isEncrypted: true) && !sendsSecure(to: "a.org", isEncrypted: false) && sendsSecure(to: "localhost", isEncrypted: false))
    }
}

@Suite struct ContentRuleTests {
    private func list(_ trigger: String = #""url-filter":"a""#, action: String = #"{"type":"block"}"#) -> String { #"[{"trigger":{\#(trigger)},"action":\#(action)}]"# }

    @Test(arguments: [
        ("", "Failed to parse the JSON String."), ("{", "Failed to parse the JSON String."), ("{}", "Invalid input, the top level structure is not an array."),
        ("1", "Invalid input, the top level structure is not an array."), ("[]", "Empty extension."), ("[1]", "Invalid rule."), (#"[{"action":{"type":"block"}}]"#, "Invalid trigger object."),
        (#"[{"trigger":1,"action":{"type":"block"}}]"#, "Invalid trigger object."), (#"[{"trigger":{"url-filter":".*"}}]"#, "Invalid action object."),
        (#"[{"trigger":{"url-filter":"a"},"action":{"type":"zz"}},1]"#, "Invalid action type."),
    ])
    func mistakes(text: String, mistake: String) { #expect(ContentRules.mistake(in: text) == mistake) }

    @Test func triggers() {
        func mistake(_ trigger: String) -> String? { ContentRules.mistake(in: list(#""url-filter":"a","# + trigger)) }
        for trigger in [#""url-filter-is-case-sensitive":true"#, #""resource-type":[]"#, #""resource-type":["document","csp-report"]"#, #""load-type":["third-party","first-party"]"#,
                        #""load-context":["top-frame"]"#, #""if-domain":["*a.com"]"#, #""if-top-url":["a"]"#, #""request-method":"get""#, #""foo":1"#] {
            #expect(mistake(trigger) == nil, "\(trigger)")
        }
        #expect(mistake(#""resource-type":"image""#) == "Invalid trigger flags array.")
        #expect([#""resource-type":[1]"#, #""load-type":["x"]"#, #""load-context":["x"]"#].allSatisfy { mistake($0) == "Invalid string in the trigger flags array." })
        #expect([#""if-domain":[]"#, #""if-domain":"a""#, #""if-domain":[1]"#, #""if-top-url":[]"#].allSatisfy {
            mistake($0) == "Invalid list of if-domain, unless-domain, if-top-url, or unless-top-url conditions."
        })
        #expect([#""if-domain":["A.com"]"#, #""if-domain":["é.com"]"#].allSatisfy { mistake($0) == "Domains must be lower case ASCII. Use punycode to encode non-ASCII characters." })
        #expect(mistake(#""if-domain":["a.com"],"if-top-url":["b"]"#) == "A trigger cannot have more than one condition (if-domain, unless-domain, if-top-url, or unless-top-url)")
        #expect(mistake(#""request-method":"zork""#) ==
            #"The request-method string must be "get", "head", "options", "trace", "put", "delete", "post", "patch", or "connect"."#)
        #expect(mistake(#""unless-top-url":["("]"#) == "Invalid or unsupported regular expression.")
        #expect(["", #""url-filter":"""#, #""url-filter":1"#].allSatisfy { ContentRules.mistake(in: list($0)) == "Invalid url-filter object." })
    }
    @Test func actions() {
        func mistake(_ action: String) -> String? { ContentRules.mistake(in: list(action: action)) }
        for action in [#"{"type":"block-cookies"}"#, #"{"type":"ignore-previous-rules"}"#, #"{"type":"make-https"}"#, #"{"type":"css-display-none","selector":"p"}"#,
                       #"{"type":"redirect","redirect":{"url":"https://a"}}"#, #"{"type":"notify","notification":"x"}"#] {
            #expect(mistake(action) == nil, "\(action)")
        }
        #expect(mistake(#""block""#) == "Invalid action object." && mistake("{}") == "Invalid action type." && mistake(#"{"type":1}"#) == "Invalid action type.")
        #expect(mistake(#"{"type":"css-display-none"}"#) == "Invalid css-display-none action type. Requires a selector.")
        #expect(mistake(#"{"type":"css-display-none","selector":""}"#) == "Empty extension." && mistake(#"{"type":"css-display-none","selector":"!!"}"#) == "Empty extension.")
        #expect(mistake(#"{"type":"redirect"}"#) == "A redirect action must have a redirect member" && mistake(#"{"type":"modify-headers"}"#) == "A priority must be a positive integer")
    }
    @Test func patterns() {
        for pattern in ["a+", "a?", "[abc]", "[a-z]*", "^https?://", "a$", #"\."#, "(?:a)", #"(a)\1"#, ".*?", "()", "[^a]", #"\/"#] { #expect(ContentRules.isSupported(pattern: pattern), "\(pattern)") }
        for pattern in ["(a", "a|b", "a{2}", "$a", "a^b", #"\b"#, #"\d"#, #"\w"#, "(?=a)", "é", "*", "[a", "a)", "a**"] { #expect(!ContentRules.isSupported(pattern: pattern), "\(pattern)") }
    }
}
