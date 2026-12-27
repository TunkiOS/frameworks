import Foundation
import Testing
import GraphiteCore
import GraphiteFiles
@testable import CarbonCorePrivate

// The File Manager's calls with specs and reference numbers, from the File
// Manager Reference.

@Suite struct ClassicFilesTests {

    /// A folder of its own for a test, gone at the end.
    private final class Folder {
        let path: String
        let classic: ClassicFiles

        init() throws {
            let made = FileManager.default.temporaryDirectory.appendingPathComponent("classic-" + UUID().uuidString)
            try FileManager.default.createDirectory(at: made, withIntermediateDirectories: true)
            path = made.resolvingSymlinksInPath().path
            classic = ClassicFiles(files: FileSystem(defaultFolder: path, knownFolders: [path], knowsUserFolders: false))
        }

        deinit { try? FileManager.default.removeItem(atPath: path) }

        /// The spec of a name in the folder.
        func spec(_ name: PascalString) throws -> FileSpec { try #require(classic.makeSpec(volume: 0, folder: 0, name: name).spec) }
    }

    private static let text: UInt32 = 0x5445_5854  // 'TEXT'
    private static let editor: UInt32 = 0x7474_7874  // 'ttxt'

    @Test func aSpecKeepsItsBytes() {
        let spec = FileSpec(volume: -100, parent: DirectoryID(0x0102_0304), name: "Read Me")
        var record = [UInt8](repeating: 0xFF, count: FileSpec.recordSize)
        record.withUnsafeMutableBytes { spec.store(in: $0.baseAddress!) }
        #expect(record.withUnsafeBytes { $0.loadUnaligned(as: Int16.self) } == -100)
        #expect(record.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 2, as: UInt32.self) } == 0x0102_0304)
        #expect(Array(record[6..<14]) == [7] + Array("Read Me".utf8))
        #expect(record[14...].allSatisfy { $0 == 0 })
        #expect(record.withUnsafeBytes { FileSpec(record: $0.baseAddress!) } == spec)
    }

    @Test func makingSpecs() throws {
        let folder = try Folder()
        let missing = folder.classic.makeSpec(volume: 0, folder: 0, name: "Letter")
        #expect(missing.result == -43 && missing.spec?.name == "Letter")
        #expect(folder.classic.create(try #require(missing.spec), creator: Self.editor, type: Self.text) == 0)
        #expect(folder.classic.makeSpec(volume: 0, folder: 0, name: "Letter").result == 0)
        let lost = folder.classic.makeSpec(volume: 0, folder: 0, name: ":No Folder:Letter")
        #expect(lost.spec == nil && lost.result == -120)
        #expect(folder.classic.named(volume: 0, folder: 0, name: ":No Folder:Letter") { _ in 0 } == -120)
    }

    @Test func finderInformation() throws {
        let folder = try Folder()
        let letter = try folder.spec("Letter")
        #expect(folder.classic.finderInfo(letter).result == -43)
        #expect(folder.classic.create(letter, creator: Self.editor, type: Self.text) == 0)
        #expect(folder.classic.create(letter, creator: Self.editor, type: Self.text) == -48)
        var info = folder.classic.finderInfo(letter)
        #expect(info.result == 0 && info.bytes == Array("TEXTttxt".utf8) + [UInt8](repeating: 0, count: 8))
        info.bytes.replaceSubrange(0..<4, with: Array("PICT".utf8))
        #expect(folder.classic.setFinderInfo(info.bytes, letter) == 0)
        #expect(folder.classic.finderInfo(letter).bytes == info.bytes)
        // A folder has none that these calls give.
        let made = try folder.spec("Letters")
        #expect(folder.classic.createFolder(made).result == 0)
        #expect(folder.classic.finderInfo(made).result == -43)
    }

    @Test func settingTheInformationKeepsTheExtended() throws {
        let folder = try Folder()
        let letter = try folder.spec("Letter")
        #expect(folder.classic.create(letter, creator: Self.editor, type: Self.text) == 0)
        let whole = (0..<32).map { UInt8($0 + 1) }
        try folder.classic.files.setFinderInfo(FinderInfo(bytes: whole), at: folder.path + "/Letter")
        #expect(folder.classic.setFinderInfo([UInt8](repeating: 9, count: 16), letter) == 0)
        #expect(try folder.classic.files.finderInfo(at: folder.path + "/Letter").bytes == [UInt8](repeating: 9, count: 16) + whole[16...])
    }

    @Test func readingAndWriting() throws {
        let folder = try Folder()
        let letter = try folder.spec("Letter"), classic = folder.classic
        #expect(classic.open(letter, .data, permission: 3).result == -43)
        #expect(classic.create(letter, creator: Self.editor, type: Self.text) == 0)
        let file = classic.open(letter, .data, permission: 3)
        #expect(file.result == 0 && file.reference > 0)
        var count: Int32 = 5
        #expect(classic.write(file.reference, from: Array("hello".utf8), count: &count) == 0 && count == 5)
        #expect(classic.size(file.reference) == (5, 0) && classic.position(file.reference) == (5, 0))
        count = 0
        #expect(classic.write(file.reference, from: Array("hello".utf8), count: &count) == -50)

        #expect(classic.setPosition(file.reference, mode: 1, offset: 1) == 0)
        var buffer = [UInt8](repeating: 0, count: 10)
        count = 2
        #expect(classic.read(file.reference, into: &buffer, count: &count) == 0 && count == 2 && buffer[0..<2] == [0x65, 0x6C])
        // What there is, and the end.
        count = 10
        #expect(classic.read(file.reference, into: &buffer, count: &count) == -39 && count == 2)
        #expect(classic.position(file.reference).value == 5)
        count = 0
        #expect(classic.read(file.reference, into: nil, count: &count) == 0)

        #expect(classic.close(file.reference) == 0)
        #expect(classic.close(file.reference) == -51)
        count = 1
        #expect(classic.read(file.reference, into: &buffer, count: &count) == -51)
        #expect(classic.size(file.reference).result == -51)
    }

    @Test func movingTheMarkAndTheEnd() throws {
        let folder = try Folder()
        let letter = try folder.spec("Letter"), classic = folder.classic
        #expect(classic.create(letter, creator: Self.editor, type: Self.text) == 0)
        let file = classic.open(letter, .data, permission: 3).reference
        #expect(classic.setSize(file, 100) == 0 && classic.size(file).value == 100 && classic.position(file).value == 0)
        #expect(classic.setPosition(file, mode: 2, offset: -10) == 0 && classic.position(file).value == 90)
        #expect(classic.setPosition(file, mode: 3, offset: -40) == 0 && classic.position(file).value == 50)
        #expect(classic.setPosition(file, mode: 0, offset: 7) == 0 && classic.position(file).value == 50)
        #expect(classic.setPosition(file, mode: 1, offset: -1) == -40 && classic.position(file).value == 50)
        #expect(classic.setPosition(file, mode: 1, offset: 101) == -39 && classic.position(file).value == 100)
        #expect(classic.setSize(file, 3) == 0 && classic.position(file).value == 3)
        #expect(classic.volume(of: file) == -100 && classic.volume(of: 499) == nil)
        #expect(classic.close(file) == 0)
    }

    @Test func roomToGrow() throws {
        let folder = try Folder()
        let letter = try folder.spec("Letter"), classic = folder.classic
        #expect(classic.create(letter, creator: Self.editor, type: Self.text) == 0)
        let file = classic.open(letter, .data, permission: 3).reference
        var count: Int32 = 1
        #expect(classic.allocate(file, count: &count, contiguous: false) == 0 && count >= 512 && count % 512 == 0)
        #expect(classic.size(file).value == 0)
        count = 1
        #expect(classic.allocate(499, count: &count, contiguous: true) == -51)
        #expect(classic.close(file) == 0)
        let reader = classic.open(letter, .data, permission: 1).reference
        count = 1
        #expect(classic.allocate(reader, count: &count, contiguous: true) == -61)
        #expect(classic.close(reader) == 0)
    }

    @Test func theResourceForkIsApart() throws {
        let folder = try Folder()
        let letter = try folder.spec("Letter"), classic = folder.classic
        #expect(classic.create(letter, creator: Self.editor, type: Self.text) == 0)
        let file = classic.open(letter, .resource, permission: 3)
        var count: Int32 = 3
        #expect(file.result == 0 && classic.write(file.reference, from: [1, 2, 3] as [UInt8], count: &count) == 0)
        #expect(classic.flush(volume: 0, name: "") == 0 && classic.flush(volume: 5, name: "") == -35)
        #expect(classic.close(file.reference) == 0)
        let again = classic.open(letter, .resource, permission: 1).reference, data = classic.open(letter, .data, permission: 1).reference
        #expect(classic.size(again).value == 3 && classic.size(data).value == 0)
        #expect(classic.close(again) == 0 && classic.close(data) == 0)
        #expect(classic.finderInfo(letter).bytes.starts(with: Array("TEXTttxt".utf8)))
    }

    @Test func changingTheCatalog() throws {
        let folder = try Folder()
        let classic = folder.classic, letter = try folder.spec("Letter"), box = try folder.spec("Box")
        #expect(classic.create(letter, creator: Self.editor, type: Self.text) == 0)
        let made = classic.createFolder(box)
        #expect(made.result == 0)
        #expect(classic.setLocked(true, letter) == 0 && classic.delete(letter) == -45)
        #expect(classic.setLocked(false, letter) == 0 && classic.rename(letter, to: "Note") == 0)
        // An empty name with the folder's own ID is the folder.
        let id = try #require(made.id)
        let destination = try #require(classic.makeSpec(volume: 0, folder: id, name: ":").spec)
        #expect(classic.move(try folder.spec("Note"), into: destination) == 0)
        let moved = classic.makeSpec(volume: 0, folder: id, name: "Note")
        #expect(moved.result == 0 && classic.delete(box) == -47)
        #expect(classic.delete(try #require(moved.spec)) == 0 && classic.delete(box) == 0)
    }

    @Test func theDefaultFolder() throws {
        let folder = try Folder()
        let classic = folder.classic, before = classic.defaultFolder
        #expect(before.volume == -100 && before.name == "Macintosh HD")
        let made = classic.createFolder(try folder.spec("Box"))
        let id = try #require(made.id)
        #expect(classic.setDefaultFolder(volume: 0, folder: id, name: "") == 0 && classic.defaultFolder.folder == id)
        #expect(classic.create(try folder.spec("Letter"), creator: Self.editor, type: Self.text) == 0)
        #expect(FileManager.default.fileExists(atPath: folder.path + "/Box/Letter"))
        #expect(classic.setDefaultFolder(volume: 0, folder: before.folder, name: "") == 0 && classic.defaultFolder.folder == before.folder)
        #expect(classic.setDefaultFolder(volume: 0, folder: 0, name: ":Box") == 0 && classic.defaultFolder.folder == id)
        // A file is no folder, and the default stays.
        #expect(classic.setDefaultFolder(volume: 0, folder: 0, name: "Letter") == -120 && classic.defaultFolder.folder == id)
        #expect(classic.setDefaultFolder(volume: -7, folder: 0, name: "") == -35)
        #expect(classic.setDefaultFolder(volume: 0, folder: 0, name: "Macintosh HD:") == 0 && classic.defaultFolder.folder == 2)
    }
}
