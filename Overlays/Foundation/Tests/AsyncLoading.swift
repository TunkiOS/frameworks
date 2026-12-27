// URLSession's async methods when the task that calls them is cancelled,
// observed with Apple's Foundation on macOS 27.0.1: the request is cancelled
// with it, also when the task was cancelled before the call. The server is a
// socket that takes connections and never answers.
import Foundation

var failures = 0
func expect<T: Equatable>(_ value: T, _ expected: T, _ what: String) {
    if value != expected { print("FAIL \(what): \(value), not \(expected)"); failures += 1 }
}

let server = socket(AF_INET, SOCK_STREAM, 0)
var address = sockaddr_in()
address.sin_family = sa_family_t(AF_INET)
address.sin_addr.s_addr = inet_addr("127.0.0.1")
var length = socklen_t(MemoryLayout<sockaddr_in>.size)
withUnsafeMutablePointer(to: &address) {
    $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
        guard bind(server, $0, length) == 0, listen(server, 16) == 0, getsockname(server, $0, &length) == 0 else {
            fatalError("no server")
        }
    }
}
let url = URL(string: "http://127.0.0.1:\(UInt16(bigEndian: address.sin_port))/")!

typealias Call = @Sendable () async throws -> Void
let calls: [(String, Call)] = [
    ("data(from:)", { _ = try await URLSession.shared.data(from: url) }),
    ("bytes(from:)", { _ = try await URLSession.shared.bytes(from: url) }),
    ("download(from:)", { _ = try await URLSession.shared.download(from: url) }),
    ("upload(for:from:)", { _ = try await URLSession.shared.upload(for: URLRequest(url: url), from: Data()) }),
]
for (name, call) in calls {
    for wait in [0, 200] as [UInt64] {
        let start = Date()
        let task = Task { () -> String in
            if wait == 0 { while !Task.isCancelled { await Task.yield() } }
            do { try await call() } catch let error as NSError { return "\(error.domain) \(error.code)" }
            return "an answer"
        }
        try await Task.sleep(nanoseconds: wait * 1_000_000)
        task.cancel()
        expect(await task.value, "NSURLErrorDomain -999", "\(name) cancelled after \(wait) ms")
        expect(Date().timeIntervalSince(start) < 10, true, "\(name) ends at once")
    }
}

print(failures == 0 ? "PASS" : "\(failures) failures")
exit(failures == 0 ? 0 : 1)
