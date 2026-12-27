// FileHandle's Swift API: what is read, nil at the end of the file, errors that
// are thrown and not raised, and the bytes as an asynchronous sequence.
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

/// The error thrown, by its domain and code and those of the one under it.
func failure(_ body: () throws -> Void) -> String {
    do { try body() } catch let error as NSError {
        let under = error.userInfo[NSUnderlyingErrorKey] as? NSError
        return "\(error.domain) \(error.code)" + (under.map { " \($0.domain) \($0.code)" } ?? "")
    }
    return "none"
}

let path = NSTemporaryDirectory() + "FileHandle-\(getpid())"
guard FileManager.default.createFile(atPath: path, contents: Data("hello".utf8)) else { fatalError("can't write \(path)") }
let reader = FileHandle(forReadingAtPath: path)!, writer = FileHandle(forWritingAtPath: path)!

expect(try reader.read(upToCount: 3), Data("hel".utf8), "three bytes")
expect(try reader.offset(), 3, "offset")
expect(try reader.read(upToCount: 0), nil, "no bytes")
expect(try reader.readToEnd(), Data("lo".utf8), "the rest")
expect(try reader.readToEnd(), nil, "the rest, at the end")
expect(try reader.read(upToCount: 1), nil, "a byte, at the end")
expect(try reader.seekToEnd(), 5, "the end's offset")
try reader.seek(toOffset: 1)
expect(try reader.read(upToCount: .max), Data("ello".utf8), "more than there are")
try writer.write(contentsOf: [UInt8(65), 66])
expect(try writer.offset(), 2, "offset after a write")
expect(FileManager.default.contents(atPath: path), Data("ABllo".utf8), "what is written")

// EBADF is 9 and ESPIPE 29.
expect(failure { try reader.write(contentsOf: Data([1])) }, "NSCocoaErrorDomain 512 NSPOSIXErrorDomain 9", "writing to a file opened to read")
// The first failed read of a program may give an errno from before it.
_ = try? writer.read(upToCount: 2)
expect(failure { _ = try writer.read(upToCount: 2) }, "NSCocoaErrorDomain 256 NSPOSIXErrorDomain 9", "reading one opened to write")
let pipe = Pipe()
expect(failure { _ = try pipe.fileHandleForReading.offset() }, "NSCocoaErrorDomain 256 NSPOSIXErrorDomain 29", "a pipe's offset")
expect(failure { _ = try pipe.fileHandleForReading.seekToEnd() }, "NSCocoaErrorDomain 256 NSPOSIXErrorDomain 29", "a pipe's end")
let none = FileHandle(fileDescriptor: 987)
expect(failure { _ = try none.offset() }, "NSCocoaErrorDomain 256 NSPOSIXErrorDomain 9", "offset, not open")
expect(failure { _ = try none.readToEnd() }, "NSCocoaErrorDomain 256 NSPOSIXErrorDomain 9", "reading, not open")
expect(failure { _ = try none.read(upToCount: 4) }, "NSCocoaErrorDomain 256 NSPOSIXErrorDomain 9", "reading some, not open")
expect(failure { _ = try none.seekToEnd() }, "NSCocoaErrorDomain 256 NSPOSIXErrorDomain 9", "seeking, not open")
expect(failure { try none.write(contentsOf: Data([1])) }, "NSCocoaErrorDomain 512 NSPOSIXErrorDomain 9", "writing, not open")
try writer.close()
expect(failure { try writer.write(contentsOf: Data([1])) }, "NSCocoaErrorDomain 512", "writing, closed")
expect(failure { try writer.write(contentsOf: Data()) }, "NSCocoaErrorDomain 512", "writing nothing, closed")
expect(failure { try reader.write(contentsOf: Data()) }, "none", "writing nothing to a file opened to read")
expect(failure { try pipe.fileHandleForWriting.write(contentsOf: Data()) }, "none", "writing nothing to a pipe")

// The null device. Whether writing to it throws is not checked: Apple's takes the
// bytes in most programs, and in some, the same source built again, always throws
// the error of a closed handle.
let nothing = FileHandle.nullDevice
nothing.write(Data([1]))
expect(try nothing.read(upToCount: 1), nil, "a byte of the null device")
expect(try nothing.readToEnd(), nil, "all of the null device")
expect(try nothing.offset(), 0, "offset of the null device")
expect(try nothing.seekToEnd(), 0, "end of the null device")

// The bytes, from the offset on.
let long = Data((0..<40000).map { UInt8(truncatingIfNeeded: $0 % 251) })
try long.write(to: URL(fileURLWithPath: path))
let file = FileHandle(forReadingAtPath: path)!
try file.seek(toOffset: 3)
var read = Data()
for try await byte in file.bytes { read.append(byte) }
expect(read, long.dropFirst(3), "a file's bytes")
expect(try file.offset(), 40000, "offset after the bytes")
for try await _ in file.bytes { expect(true, false, "a byte after the end") }
for try await _ in FileHandle.nullDevice.bytes { expect(true, false, "a byte of the null device") }

let lines = Pipe()
try lines.fileHandleForWriting.write(contentsOf: Data("a\nb\nlast".utf8))
try lines.fileHandleForWriting.close()
var texts: [String] = []
for try await line in lines.fileHandleForReading.bytes.lines { texts.append(line) }
expect(texts, ["a", "b", "last"], "a pipe's lines")

// A pipe's bytes come while it is still open.
let open = Pipe()
try open.fileHandleForWriting.write(contentsOf: Data([7]))
var bytes = open.fileHandleForReading.bytes.makeAsyncIterator()
expect(try await bytes.next(), 7, "a byte of an open pipe")

do {
    for try await _ in none.bytes { expect(true, false, "a byte of a file that isn't open") }
    expect(true, false, "bytes of a file that isn't open")
} catch let error as NSError {
    expect("\(error.domain) \(error.code)", "NSPOSIXErrorDomain 9", "bytes of a file that isn't open")
}

// A file closed while its bytes or lines are given: what is in the buffer,
// then an error.
try Data("ab\ncd\nef".utf8).write(to: URL(fileURLWithPath: path))
for inLines in [false, true] {
    let closing = FileHandle(forReadingAtPath: path)!
    var given = 0
    do {
        if inLines {
            for try await _ in closing.bytes.lines { given += 1; if given == 1 { try closing.close() } }
        } else {
            for try await _ in closing.bytes { given += 1; if given == 1 { try closing.close() } }
        }
        expect(true, false, "reading on in a closed file")
    } catch let error as NSError {
        expect("\(error.domain) \(error.code)", "NSPOSIXErrorDomain 9", "reading on in a closed file")
    }
    expect(given, inLines ? 2 : 8, "what a file gives after it is closed")
}

try? FileManager.default.removeItem(atPath: path)
print(failures == 0 ? "PASS" : "\(failures) failures")
exit(failures == 0 ? 0 : 1)
