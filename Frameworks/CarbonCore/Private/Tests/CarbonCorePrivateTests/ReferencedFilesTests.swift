import Foundation
import Testing
import GraphiteCore
import GraphiteFiles
@testable import CarbonCorePrivate

// The File Manager's calls with FSRefs and forks, from the File Manager
// Reference.

@Suite struct ReferencedFilesTests {

    /// A folder of its own for a test, gone at the end.
    private final class Folder {
        let path: String
        let files: ReferencedFiles
        let reference: FileReference

        init() throws {
            let made = FileManager.default.temporaryDirectory.appendingPathComponent("referenced-" + UUID().uuidString)
            try FileManager.default.createDirectory(at: made, withIntermediateDirectories: true)
            files = ReferencedFiles(files: FileSystem(defaultFolder: made.path, knownFolders: [made.path], knowsUserFolders: false))
            reference = try files.reference(toPath: made.path)
            path = try files.path(of: reference)
        }

        deinit { try? FileManager.default.removeItem(atPath: path) }

        func make(_ name: String, isDirectory: Bool = false) throws -> FileReference {
            try files.create(in: reference, named: Array(name.utf16), isDirectory: isDirectory, [], nil)
        }

        /// Puts bytes in a file's data fork.
        func write(_ text: String, to file: FileReference) throws {
            let fork = try files.openFork(file, named: [], permission: 3)
            _ = try Array(text.utf8).withUnsafeBytes { try files.write(fork, mode: 1, offset: 0, $0) }
            try files.files.close(fork)
        }

        func text(of file: FileReference) throws -> String { try String(contentsOfFile: files.path(of: file), encoding: .utf8) }
    }

    private static func code(_ body: () throws -> Void) -> Int32 {
        do {
            try body()
            return 0
        } catch {
            return (error as? MacError).map { Int32($0.code) } ?? 1
        }
    }

    @Test func namingItems() throws {
        let folder = try Folder(), files = folder.files
        let letter = try folder.make("Letter")
        #expect(!letter.isDirectory && folder.reference.isDirectory && letter.volume == -100)
        #expect(try files.path(of: letter) == folder.path + "/Letter")
        #expect(try files.item(of: folder.reference, named: Array("Letter".utf16)) == letter)
        #expect(try files.item(of: folder.reference, named: []) == folder.reference)
        #expect(Self.code { _ = try files.item(of: folder.reference, named: Array("Reply".utf16)) } == -43)
        #expect(Self.code { _ = try files.item(of: letter, named: Array("Reply".utf16)) } == -1407)
        #expect(Self.code { _ = try folder.make("Letter") } == -48)
        #expect(Self.code { _ = try folder.make("") } == -1411)
        #expect(Self.code { _ = try folder.make("a:b") } == -37)
        #expect(Self.code { _ = try folder.make(String(repeating: "a", count: 256)) } == -1410)
        #expect(files.displayName("/") == Array("Macintosh HD".utf16))

        // The bytes of an FSRef name it again.
        var record = [UInt8](repeating: 0xFF, count: FileReference.size)
        record.withUnsafeMutableBytes { letter.store(in: $0.baseAddress!) }
        #expect(record.withUnsafeBytes { FileReference($0.baseAddress!) } == letter)
        #expect(Self.code { _ = try files.path(of: FileReference(volume: -100, isDirectory: false, node: 1, parent: 9999, link: 1)) } != 0)
        #expect(Self.code { _ = try files.path(of: FileReference(volume: -7, isDirectory: false, node: 1, parent: 1, link: 1)) } == -1401)
    }

    @Test func aSlashInAName() throws {
        let folder = try Folder()
        let letter = try folder.make("In/Out")
        #expect(try folder.files.path(of: letter) == folder.path + "/In:Out")
        #expect(folder.files.displayName(try folder.files.path(of: letter)) == Array("In/Out".utf16))
    }

    @Test func links() throws {
        let folder = try Folder(), files = folder.files
        let letter = try folder.make("Letter")
        try FileManager.default.createSymbolicLink(atPath: folder.path + "/Link", withDestinationPath: folder.path + "/Letter")
        #expect(try files.path(of: files.reference(toPath: folder.path + "/Link")) == files.path(of: letter))
        #expect(try files.path(of: files.reference(toPath: folder.path + "/Link", followingLinks: false)) == folder.path + "/Link")
        #expect(Self.code { _ = try files.reference(toPath: "") } == -43)
        #expect(Self.code { _ = try files.reference(toPath: folder.path + "/Nothing") } == -43)
    }

    @Test func movedAndRenamedItemsAreFound() throws {
        let folder = try Folder(), files = folder.files
        let letter = try folder.make("Letter"), box = try folder.make("Box", isDirectory: true)
        let inBox = try files.create(in: box, named: Array("Note".utf16), isDirectory: false, [], nil)
        _ = try files.rename(letter, to: Array("Reply".utf16))
        #expect(try files.path(of: letter) == folder.path + "/Reply")
        _ = try files.move(letter, into: box)
        #expect(try files.path(of: letter) == folder.path + "/Box/Reply")
        // What is in a folder goes with it.
        _ = try files.rename(box, to: Array("Crate".utf16))
        #expect(try files.path(of: inBox) == folder.path + "/Crate/Note")
        // And a file that another program moved.
        try FileManager.default.moveItem(atPath: folder.path + "/Crate/Note", toPath: folder.path + "/Note")
        #expect(try files.path(of: inBox) == folder.path + "/Note")
        #expect(Self.code { _ = try files.move(box, into: box) } == -122)
        #expect(Self.code { _ = try files.move(inBox, into: letter) } == -1407)
    }

    @Test func comparing() throws {
        let folder = try Folder(), files = folder.files
        let one = try folder.make("One"), two = try folder.make("Two")
        #expect(Self.code { try files.compare(one, one) } == 0)
        #expect(Self.code { try files.compare(one, two) } == -1420)
        var other = two
        other.volume = -101
        #expect(Self.code { try files.compare(one, other) } == -1303)
    }

    @Test func deleting() throws {
        let folder = try Folder(), files = folder.files
        let box = try folder.make("Box", isDirectory: true)
        let note = try files.create(in: box, named: Array("Note".utf16), isDirectory: false, [], nil)
        #expect(Self.code { try files.delete(box) } == -47)
        let fork = try files.openFork(note, named: [], permission: 1)
        #expect(Self.code { try files.delete(note) } == -47)
        #expect(Self.code { try files.delete(note, evenIfOpen: true) } == 0)
        try files.files.close(fork)
        #expect(Self.code { _ = try files.path(of: note) } == -43)
        // A new file of the name isn't the old one.
        _ = try files.create(in: box, named: Array("Note".utf16), isDirectory: false, [], nil)
        #expect(Self.code { _ = try files.path(of: note) } == -43)
    }

    @Test func exchanging() throws {
        let folder = try Folder(), files = folder.files
        let one = try folder.make("One"), two = try folder.make("Two")
        try folder.write("first", to: one)
        try folder.write("second", to: two)
        try files.exchange(one, two)
        #expect(try files.path(of: one) == folder.path + "/One" && files.path(of: two) == folder.path + "/Two")
        #expect(try folder.text(of: one) == "second" && folder.text(of: two) == "first")
    }

    @Test func byNumber() throws {
        let folder = try Folder(), files = folder.files
        let letter = try folder.make("Letter")
        let id = try #require(files.files.directoryID(ofFolder: folder.path))
        #expect(try files.path(of: files.item(node: id.rawValue, volume: -100)) == folder.path)
        #expect(try files.item(node: UInt32(truncatingIfNeeded: letter.node), volume: -100) == letter)
        #expect(Self.code { _ = try files.item(node: id.rawValue, volume: -5) } == -35)
    }

    // MARK: Information

    private func number<T: FixedWidthInteger>(_ record: [UInt8], _ offset: Int, _: T.Type) -> T {
        record.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: offset, as: T.self) }
    }

    @Test func catalogInformation() throws {
        let folder = try Folder(), files = folder.files
        let letter = try folder.make("Letter")
        try folder.write("hello", to: letter)
        var record = [UInt8](repeating: 0xFF, count: CatalogRecord.size)
        try record.withUnsafeMutableBytes { try files.information(files.path(of: letter), [.nodeFlags, .parent, .dataSizes, .modified], in: $0.baseAddress!) }
        #expect(number(record, 0, UInt16.self) == 0)
        #expect(number(record, 4, UInt32.self) == files.files.directoryID(ofFolder: folder.path)?.rawValue)
        #expect(number(record, 104, UInt64.self) == 5)
        // What wasn't asked for stays: the volume, the first date and the count of items.
        #expect(record[2] == 0xFF && record[16] == 0xFF && record[136] == 0xFF)
        let seconds = Int64(number(record, 24, UInt16.self)) << 32 | Int64(number(record, 26, UInt32.self))
        #expect(abs(seconds - 2_082_844_800 - Int64(Date().timeIntervalSince1970)) < 100)

        try record.withUnsafeMutableBytes { try files.information(folder.path, [.nodeFlags, .valence], in: $0.baseAddress!) }
        #expect(number(record, 0, UInt16.self) == 0x10 && number(record, 136, UInt32.self) == 1)
    }

    @Test func settingInformation() throws {
        let folder = try Folder(), files = folder.files
        let letter = try folder.make("Letter")
        var record = [UInt8](repeating: 0, count: CatalogRecord.size)
        record.withUnsafeMutableBytes {
            $0.storeBytes(of: 1, toByteOffset: 0, as: UInt16.self)  // locked
            $0.storeBytes(of: UInt16(0), toByteOffset: 24, as: UInt16.self)
            $0.storeBytes(of: UInt32(3_000_000_000), toByteOffset: 26, as: UInt32.self)
            $0.storeBytes(of: 0x5445_5854, toByteOffset: 72, as: UInt32.self)  // 'TEXT'
            $0.storeBytes(of: 0x7474_7874, toByteOffset: 76, as: UInt32.self)  // 'ttxt'
        }
        try record.withUnsafeBytes { try files.setInformation(letter, [.nodeFlags, .modified, .finderInfo], $0.baseAddress!) }
        let info = try files.files.catalogInfo(at: files.path(of: letter))
        #expect(info.isLocked && info.contentModified.utcSeconds == 3_000_000_000)
        #expect(Array(info.finderInfo.bytes[0..<8]) == Array("TEXTttxt".utf8))
        #expect(Self.code { try files.delete(letter) } == -45)

        var back = [UInt8](repeating: 0, count: CatalogRecord.size)
        try back.withUnsafeMutableBytes { try files.information(files.path(of: letter), [.nodeFlags, .modified, .finderInfo], in: $0.baseAddress!) }
        #expect(back == record)

        record[0] = 0
        record[1] = 0
        try record.withUnsafeBytes { try files.setInformation(letter, .nodeFlags, $0.baseAddress!) }
        #expect(try !files.files.catalogInfo(at: files.path(of: letter)).isLocked)
        // A file's size can't be set so.
        #expect(Self.code { try record.withUnsafeBytes { try files.setInformation(letter, .dataSizes, $0.baseAddress!) } } == -1405)
        #expect(Self.code { try files.setInformation(letter, .nodeFlags, nil) } == -1406)
    }

    @Test func goingThroughAFolder() throws {
        let folder = try Folder(), files = folder.files
        for name in ["One", "Two", "Three"] { _ = try folder.make(name) }
        let items = try files.items(of: folder.reference, flags: 0)
        var names: Set<String> = []
        try files.delete(files.item(of: folder.reference, named: Array("Two".utf16)))
        while let path = files.next(items) { names.insert(ReferencedFiles.name(of: path)) }
        #expect(names == ["One", "Three"])
        #expect(Self.code { _ = try files.items(of: folder.reference, flags: 4) } == -1422)
        let one = try files.item(of: folder.reference, named: Array("One".utf16))
        #expect(Self.code { _ = try files.items(of: one, flags: 0) } == -1407)
    }

    @Test func goingThroughFoldersInAFolder() throws {
        let folder = try Folder(), files = folder.files
        _ = try folder.make("One")
        let inner = try files.create(in: folder.reference, named: Array("Inner".utf16), isDirectory: true, [], nil)
        _ = try files.create(in: inner, named: Array("Two".utf16), isDirectory: false, [], nil)
        let items = try files.items(of: folder.reference, flags: 1)
        var names: [String] = []
        while let path = files.next(items) { names.append(ReferencedFiles.name(of: path)) }
        #expect(names.sorted() == ["Inner", "One", "Two"])
        #expect(try #require(names.firstIndex(of: "Inner")) < #require(names.firstIndex(of: "Two")))
    }

    // MARK: Forks

    @Test func readingAndWritingForks() throws {
        let folder = try Folder(), files = folder.files
        let fork = try files.openFork(folder.make("Letter"), named: [], permission: 3)
        #expect(try Array("one\rtwo\rthree".utf8).withUnsafeBytes { try files.write(fork, mode: 1, offset: 0, $0) } == 13)
        #expect(try files.position(fork) == 13 && files.size(fork) == 13)

        var buffer = [UInt8](repeating: 0, count: 20)
        func read(_ count: Int, _ mode: UInt16, _ offset: Int64) throws -> (text: String, isEnd: Bool) {
            let read = try buffer.withUnsafeMutableBytes { try files.read(fork, mode: mode, offset: offset, into: .init(rebasing: $0[..<count])) }
            return (String(decoding: buffer[..<read.count], as: UTF8.self), read.isEnd)
        }
        #expect(try read(3, 1, 4) == ("two", false))
        // From the mark, then a line at a time: the high byte is the character and 0x80 asks for it.
        #expect(try read(3, 0, 99) == ("\rth", false))
        #expect(try read(20, 0x0D81, 0) == ("one\r", false) && files.position(fork) == 4)
        #expect(try read(20, 0x0D80, 0) == ("two\r", false))
        #expect(try read(20, 0x0D80, 0) == ("three", true))
        #expect(try read(2, 2, -2) == ("ee", false))
        #expect(try read(5, 2, -2) == ("ee", true))
        #expect(Self.code { _ = try read(1, 1, -1) } == -40)

        #expect(Self.code { try files.setPosition(fork, mode: 1, offset: 50) } == -39)
        #expect(try files.position(fork) == 13)
        try files.setSize(fork, mode: 2, offset: -10)
        #expect(try files.size(fork) == 3 && files.position(fork) == 3)
        #expect(Self.code { try files.setSize(fork, mode: 2, offset: -10) } == -40)
        #expect(try files.allocate(fork, mode: 2, offset: 0, count: 1) >= 1)
        #expect(Self.code { _ = try files.allocate(fork, mode: 2, offset: 0, count: 1 << 60) } == -34)
        #expect(try files.size(fork) == 3)
        try files.flush(fork)
        try files.files.close(fork)
        #expect(Self.code { _ = try files.size(fork) } == -51)
    }

    @Test func theTwoForks() throws {
        let folder = try Folder(), files = folder.files, resources = ReferencedFiles.resourceForkName
        let letter = try folder.make("Letter")
        #expect(Self.code { try files.createFork(letter, named: resources) } == 0)
        #expect(Self.code { try files.createFork(letter, named: Array("Other".utf16)) } == -1402)
        #expect(Self.code { _ = try files.openFork(folder.reference, named: [], permission: 1) } == -1409)
        let fork = try files.openFork(letter, named: resources, permission: 3)
        _ = try Array("hello".utf8).withUnsafeBytes { try files.write(fork, mode: 1, offset: 0, $0) }
        let open = try files.openFork(0, after: fork - 1, volume: 0)
        #expect(open.number == fork && open.fork.kind == .resource)
        #expect(Self.code { _ = try files.openFork(0, after: fork, volume: 0) } == -1417)

        var record = [UInt8](repeating: 0xFF, count: ForkRecord.size)
        record.withUnsafeMutableBytes { ForkRecord.store(open.fork, node: 7, volume: -100, in: $0.baseAddress!) }
        #expect(record[0] == 3 && record[1] == 3 && number(record, 2, Int16.self) == -100 && number(record, 8, UInt32.self) == 7)
        #expect(number(record, 16, UInt64.self) == 5 && number(record, 24, UInt64.self) == 5 && number(record, 32, UInt64.self) == 512)
        try files.files.close(fork)

        #expect(try files.fork(letter, at: 0).size == 0)
        let second = try files.fork(letter, at: 1)
        #expect(second.name == resources && second.size == 5)
        #expect(Self.code { _ = try files.fork(letter, at: 2) } == -1417)
        #expect(Self.code { _ = try files.fork(folder.reference, at: 0) } == -1417)
        #expect(Self.code { try files.createFork(letter, named: resources) } == -1421)
        try files.deleteFork(letter, named: resources)
        #expect(try files.fork(letter, at: 1).size == 0)
    }
}
