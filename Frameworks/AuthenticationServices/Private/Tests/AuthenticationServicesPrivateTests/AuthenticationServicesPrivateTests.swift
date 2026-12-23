import Foundation
import Testing
import AuthenticationServicesPrivate

@Suite struct CallbackPatternTests {
    private func matches(_ pattern: CallbackPattern, _ address: String) -> Bool { pattern.matches(URL(string: address)!) }

    @Test func schemes() {
        let pattern = CallbackPattern.scheme("MyApp")
        for address in ["myapp://x", "MyApp:foo", "MYAPP://"] { #expect(matches(pattern, address), "\(address)") }
        for address in ["myapp2://x", "https://myapp", "x"] { #expect(!matches(pattern, address), "\(address)") }
    }

    @Test(arguments: ["/Call", "call", "/call/"])
    func pages(path: String) {
        let pattern = CallbackPattern.page(host: "Example.com", path: path)
        for address in ["https://example.com/Call", "https://EXAMPLE.com/call?x=1#f", "HTTPS://example.com/call/",
                        "https://example.com:8443/call", "https://u:p@example.com/call"] {
            #expect(matches(pattern, address), "\(address)")
        }
        for address in ["http://example.com/call", "https://example.com/call/more", "https://www.example.com/call",
                        "https://example.com", "https://example.com//call", "/call"] {
            #expect(!matches(pattern, address), "\(address)")
        }
    }

    @Test(arguments: ["", "/"])
    func firstPage(path: String) {
        let pattern = CallbackPattern.page(host: "example.com", path: path)
        #expect(matches(pattern, "https://example.com") && matches(pattern, "https://example.com/"))
        #expect(!matches(pattern, "https://example.com/call"))
    }

    @Test func escapes() {
        #expect(matches(.page(host: "example.com", path: "/a b"), "https://example.com/a%20b"))
    }
}
