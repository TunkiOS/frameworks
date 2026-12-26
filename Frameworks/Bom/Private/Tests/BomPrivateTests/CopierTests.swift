import Foundation
import Testing
@testable import BomPrivate

/// A folder of the test's own.
private final class Folder {
    let path = NSTemporaryDirectory() + "bom-" + UUID().uuidString
    init() throws { try FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true) }
    deinit { try? FileManager.default.removeItem(atPath: path) }

    func put(_ name: String, _ data: Data) throws {
        let file = path + "/" + name
        try FileManager.default.createDirectory(atPath: (file as NSString).deletingLastPathComponent, withIntermediateDirectories: true)
        try data.write(to: URL(fileURLWithPath: file))
    }
    func text(_ name: String) -> String? { FileManager.default.contents(atPath: path + "/" + name).map { String(decoding: $0, as: UTF8.self) } }
    func exists(_ name: String) -> Bool { (try? FileManager.default.attributesOfItem(atPath: path + "/" + name)) != nil }
}

private func cpio(_ items: [(name: String, mode: Int, text: String)]) -> Data {
    func octal(_ value: Int, _ width: Int) -> String {
        let digits = String(value, radix: 8)
        return String(repeating: "0", count: width - digits.count) + digits
    }
    var out = Data()
    for item in items + [("TRAILER!!!", 0, "")] {
        let head = [0, 0, item.mode, 0, 0, 1, 0].map { octal($0, 6) }.joined()
        out += Data(("070707" + head + octal(981_173_106, 11) + octal(item.name.utf8.count + 1, 6) + octal(item.text.utf8.count, 11) + item.name + "\0" + item.text).utf8)
    }
    return out
}

@Suite struct CopierTests {
    @Test func copiesAFolder() throws {
        let folder = try Folder(), copier = Copier()
        try folder.put("from/a", Data("one".utf8))
        try folder.put("from/b/c", Data("two".utf8))
        try FileManager.default.createSymbolicLink(atPath: folder.path + "/from/l", withDestinationPath: "a")
        var begun: Set<String> = [], done: [String] = []
        copier.handlers.started = { name, _, _ in begun.insert(name); return 0 }
        copier.handlers.finished = { name, _, _ in done.append(name) }
        #expect(copier.copy(folder.path + "/from", to: folder.path + "/to") == .complete)
        #expect(folder.text("to/a") == "one" && folder.text("to/b/c") == "two" && folder.text("to/l") == "one")
        #expect(begun == ["./a", "./b", "./b/c", "./l"] && Set(done) == begun)
        #expect(try #require(done.firstIndex(of: "./b/c")) < #require(done.firstIndex(of: "./b")))
        #expect(try FileManager.default.destinationOfSymbolicLink(atPath: folder.path + "/to/l") == "a")
    }

    @Test func answersAndCancelling() throws {
        let folder = try Folder(), copier = Copier()
        try folder.put("from/a", Data("one".utf8))
        copier.handlers.started = { _, _, _ in 2 }
        #expect(copier.copy(folder.path + "/from", to: folder.path + "/to") == .ended)
        copier.handlers.started = { _, _, _ in 1 }
        #expect(copier.copy(folder.path + "/from", to: folder.path + "/to") == .complete)
        #expect(!folder.exists("to/a"))
        copier.handlers.started = nil
        // What was written of a file goes when the copy is ended.
        copier.handlers.updated = { [unowned copier] _, _, _ in copier.cancel() }
        #expect(copier.copy(folder.path + "/from", to: folder.path + "/to") == .ended)
        #expect(!folder.exists("to/a"))
        copier.handlers.updated = nil
        #expect(copier.copy(folder.path + "/from", to: folder.path + "/to") == .complete)
    }

    @Test func staysInItsFolder() throws {
        #expect(Copier.parts("../../a/./b//c/../d") == ["a", "b", "d"])
        #expect(Copier.parts("/x") == ["x"])
        #expect(Copier.parts("..").isEmpty)

        let folder = try Folder(), copier = Copier()
        try folder.put("outside/keep", Data("safe".utf8))
        // Through a link of the archive, and through one that was there.
        try folder.put("a.cpio", cpio([("l", 0o120777, folder.path + "/outside"), ("l/keep", 0o100644, "bad"), ("m/keep", 0o100644, "bad")]))
        try folder.put("to/x", Data())
        try FileManager.default.createSymbolicLink(atPath: folder.path + "/to/m", withDestinationPath: folder.path + "/outside")
        var errors: [Int32] = []
        copier.handlers.failed = { _, error in errors.append(error); return 0 }
        var options = Copier.Options()
        options.unpacks = .cpio
        #expect(copier.copy(folder.path + "/a.cpio", to: folder.path + "/to", options) == .incomplete)
        #expect(folder.text("outside/keep") == "safe")
        #expect(errors.contains(ENOTDIR))
    }

    @Test func countsItems() throws {
        let folder = try Folder()
        try folder.put("a.cpio", cpio([("a", 0o100644, "1"), ("b", 0o100644, "2")]))
        try folder.put("short", cpio([("a", 0o100644, "1")]).prefix(90))
        try folder.put("text", Data("words".utf8))
        #expect(Copier.count(folder.path + "/a.cpio") == (0, 2))
        #expect(Copier.count(folder.path + "/short") == (1, nil))
        #expect(Copier.count(folder.path + "/text") == (3, nil))
        #expect(Copier.count(folder.path) == (3, nil))
        #expect(Copier.count(folder.path + "/none") == (ENOENT, nil))
    }
}
