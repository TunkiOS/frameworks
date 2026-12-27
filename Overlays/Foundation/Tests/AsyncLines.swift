// The lines of asynchronous bytes: what ends one, and what isn't one.
// Run by Scripts/test-foundation-additions.sh against this project's
// Foundation or, with no build directory, the system's; the expectations are
// what Apple's Foundation gave on macOS 27.0.1.
import Foundation

var failures = 0

func expect<T: Equatable>(_ actual: T, _ expected: T, _ label: String) {
    guard actual != expected else { return }
    print("FAIL \(label): \(actual), expected \(expected)")
    failures += 1
}

struct Bytes: AsyncSequence {
    var bytes: [UInt8]
    struct Iterator: AsyncIteratorProtocol {
        var rest: ArraySlice<UInt8>
        mutating func next() async -> UInt8? { rest.popFirst() }
    }
    func makeAsyncIterator() -> Iterator { Iterator(rest: bytes[...]) }
}
func lines(_ bytes: [UInt8]) async -> [String] {
    var lines: [String] = []
    for await line in Bytes(bytes: bytes).lines { lines.append(line) }
    return lines
}

let texts: [(String, [String])] = [
    ("", []), ("a", ["a"]), ("a\n", ["a"]), ("\n", []), ("\n\n", []), ("a\nb", ["a", "b"]), ("a\n\nb", ["a", "b"]), ("\na", ["a"]),
    ("a\rb", ["a", "b"]), ("a\r\nb", ["a", "b"]), ("a\n\rb", ["a", "b"]), ("\r\r", []), ("a\r", ["a"]), ("a\r\r\nb\r\n\r\n", ["a", "b"]),
    ("a\u{B}b\u{C}c", ["a", "b", "c"]), ("a\u{85}b", ["a", "b"]), ("a\r\u{85}b", ["a", "b"]), ("a\u{2028}b\u{2029}c", ["a", "b", "c"]), ("\u{2028}x", ["x"]),
    ("a\u{0}b\u{1C}c\u{1E}d", ["a\u{0}b\u{1C}c\u{1E}d"]), (" \n ", [" ", " "]), ("\u{E9}\u{A9}\u{20AC}\u{2027}\u{1F600}\n\u{85}", ["\u{E9}\u{A9}\u{20AC}\u{2027}\u{1F600}"]),
]
for (text, wanted) in texts { expect(await lines(Array(text.utf8)), wanted, text.debugDescription) }

// Bytes that begin a line break of several bytes and don't complete it take the next with them.
let broken: [([UInt8], [String])] = [
    ([0x41, 0xC2], ["A\u{FFFD}"]), ([0x41, 0xC2, 0x0A, 0x42], ["A\u{FFFD}\nB"]), ([0x41, 0xE2, 0x0D, 0x42], ["A\u{FFFD}\rB"]),
    ([0x41, 0xE2, 0x80, 0x0A, 0x42], ["A\u{FFFD}\nB"]), ([0x41, 0xE2, 0x80, 0xE2, 0x80, 0xA8, 0x42], ["A\u{FFFD}\u{2028}B"]),
    ([0x41, 0xC2, 0xC2, 0x85, 0x42], ["A\u{FFFD}\u{85}B"]), ([0x41, 0x85, 0x42], ["A\u{FFFD}B"]), ([0xF0, 0x9F, 0x0A, 0x41], ["\u{FFFD}", "A"]),
    ([0x0D, 0xC2, 0x85, 0x41], ["A"]), ([0x41, 0x0D, 0xC2, 0x0A], ["A", "\u{FFFD}\n"]),
]
for (bytes, wanted) in broken { expect(await lines(bytes), wanted, "\(bytes)") }

var iterator = Bytes(bytes: [0x41, 0x0A]).lines.makeAsyncIterator()
expect(await iterator.next(), "A", "a line")
expect(await iterator.next(), nil, "the end")
expect(await iterator.next(), nil, "after the end")

let file = URL(fileURLWithPath: NSTemporaryDirectory() + "AsyncLines-\(getpid())")
try Data("one\n\ntwo\r\n\r\nthree\n".utf8).write(to: file)
var read: [String] = []
for try await line in file.lines { read.append(line) }
expect(read, ["one", "two", "three"], "a file's lines")

// A line is given once its end is known: after a carriage return, with the next byte.
func isGivenAtOnce(_ text: String) async throws -> Bool {
    let pipe = Pipe()
    try pipe.fileHandleForWriting.write(contentsOf: Data(text.utf8))
    let given = Task {
        var lines = pipe.fileHandleForReading.bytes.lines.makeAsyncIterator()
        expect(try await lines.next(), "a", "the line of \(text.debugDescription)")
        return Date()
    }
    try await Task.sleep(nanoseconds: 400_000_000)
    let more = Date()
    try pipe.fileHandleForWriting.write(contentsOf: Data("b\n".utf8))
    try pipe.fileHandleForWriting.close()
    return try await given.value < more
}
expect(try await isGivenAtOnce("a\n"), true, "a line feed, at once")
expect(try await isGivenAtOnce("a\r"), false, "a carriage return, at once")

struct Failing: AsyncSequence {
    struct Iterator: AsyncIteratorProtocol {
        var count = 0
        mutating func next() async throws -> UInt8? {
            count += 1
            if count > 3 { throw CocoaError(.fileReadUnknown) }
            return count == 2 ? 0x0A : 0x61
        }
    }
    func makeAsyncIterator() -> Iterator { Iterator() }
}
var before: [String] = []
do {
    for try await line in Failing().lines { before.append(line) }
    expect(true, false, "an error thrown")
} catch {
    expect((error as NSError).code, 256, "the error")
}
expect(before, ["a"], "lines before an error")

try? FileManager.default.removeItem(at: file)
print(failures == 0 ? "PASS" : "\(failures) failures")
exit(failures == 0 ? 0 : 1)
