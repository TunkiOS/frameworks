import Foundation
import Testing
import GraphiteCore
import GraphiteFiles
import GraphiteResources
@testable import CarbonCorePrivate

// Alias records and alias files, from the Alias Manager Reference.

@Suite struct AliasManagerTests {

    private final class Folder {
        let path: String
        let aliases: AliasManager

        init() throws {
            // In a folder of its own: a target that is gone is looked for in the folder above too, where another
            // test's new file could have the number that it had.
            let made = FileManager.default.temporaryDirectory.appendingPathComponent("aliases-" + UUID().uuidString + "/Disk")
            try FileManager.default.createDirectory(at: made, withIntermediateDirectories: true)
            path = made.resolvingSymlinksInPath().path
            aliases = AliasManager(files: FileSystem(defaultFolder: path, knownFolders: [path], knowsUserFolders: false))
        }

        deinit { try? FileManager.default.removeItem(atPath: ReferencedFiles.parent(of: path)) }

        /// Makes a file, and the folders it is in.
        func file(_ name: String) throws -> String {
            let place = path + "/" + name
            try FileManager.default.createDirectory(atPath: ReferencedFiles.parent(of: place), withIntermediateDirectories: true)
            try Data("text".utf8).write(to: URL(fileURLWithPath: place))
            return place
        }

        func move(_ old: String, _ new: String) throws -> String {
            let place = path + "/" + new
            try FileManager.default.createDirectory(atPath: ReferencedFiles.parent(of: place), withIntermediateDirectories: true)
            try FileManager.default.moveItem(atPath: old, toPath: place)
            return place
        }

        /// Makes an alias file for an item.
        func aliasFile(_ name: String, of target: String) throws -> String {
            let place = path + "/" + name, files = aliases.files
            let chain = ResourceChain(fileSystem: files)
            try chain.create(place)
            let reference = try chain.open(place, permission: .readWrite)
            try chain.file(reference)?.add(Resource(type: "alis", id: 0), bytes: try aliases.record(of: target, from: place).bytes)
            try chain.close(reference)
            var info = try files.finderInfo(at: place).bytes
            info[8] |= 0x80
            try files.setFinderInfo(FinderInfo(bytes: info), at: place)
            return place
        }
    }

    /// The record as a program's file keeps it.
    private func kept(_ record: AliasContents) throws -> AliasContents { try #require(AliasContents(record.bytes)) }

    @Test func aTargetInItsPlace() throws {
        let folder = try Folder(), aliases = folder.aliases, file = try folder.file("a/Letter")
        let record = try kept(aliases.record(of: file))
        #expect(record.fullPath == file && !record.isDirectory && record.targetNumber != nil)
        let found = try aliases.resolve(record)
        #expect(found.path == file && found.updated == nil)
        #expect(try kept(aliases.record(of: folder.path)).isDirectory)
    }

    @Test func aTargetThatMoved() throws {
        let folder = try Folder(), aliases = folder.aliases, file = try folder.file("a/Letter")
        let record = try kept(aliases.record(of: file)), minimal = try kept(aliases.record(of: file, isMinimal: true))
        let moved = try folder.move(file, "a/b/Reply")
        let found = try aliases.resolve(record)
        #expect(found.path == moved && found.updated?.fullPath == moved)
        // A minimal record is never updated.
        let other = try aliases.resolve(minimal)
        #expect(other.path == moved && other.updated == nil)
        try FileManager.default.removeItem(atPath: moved)
        #expect(throws: MacError.fileNotFound) { try aliases.resolve(record) }
    }

    @Test func anotherItemInItsPlace() throws {
        let folder = try Folder(), aliases = folder.aliases, file = try folder.file("Letter")
        let record = try kept(aliases.record(of: file))
        // The old file is still there, so the new one has another number.
        _ = try folder.move(file, "Old Letter")
        _ = try folder.file("Letter")
        #expect(try aliases.resolve(record).path == folder.path + "/Old Letter")
        #expect(aliases.candidates(record, from: nil) == [folder.path + "/Old Letter", file])
        try FileManager.default.removeItem(atPath: folder.path + "/Old Letter")
        #expect(try aliases.resolve(record).path == file)
    }

    @Test func relativeToAnotherFile() throws {
        let folder = try Folder(), aliases = folder.aliases
        let from = try folder.file("a/Program"), file = try folder.file("a/data/Letter")
        let record = try kept(aliases.record(of: file, from: from))
        #expect(record.levels.map { [$0.up, $0.down] } == [1, 2])
        // A copy of both, with the first ones gone.
        let newFrom = try folder.file("b/Program"), newFile = try folder.file("b/data/Letter")
        #expect(aliases.candidates(record, from: newFrom) == [file, newFile])
        try FileManager.default.removeItem(atPath: folder.path + "/a")
        #expect(try aliases.resolve(record, from: newFrom).path == newFile)
        #expect(throws: MacError.fileNotFound) { try aliases.resolve(record) }
    }

    @Test func aTargetThatIsNotThere() throws {
        let folder = try Folder(), aliases = folder.aliases
        let record = try kept(aliases.record(of: folder.path + "/None", isDirectory: true))
        #expect(record.isDirectory && record.targetNumber == nil && record.targetName == "None")
        #expect(throws: MacError.fileNotFound) { try aliases.resolve(record) }
        #expect(throws: MacError.directoryNotFound) { try aliases.record(of: folder.path + "/no/None") }
        let file = try folder.file("None")
        #expect(try aliases.resolve(record).path == file)
    }

    @Test func colonPaths() throws {
        let folder = try Folder(), aliases = folder.aliases, file = try folder.file("Letter")
        let text = try #require(PascalString("Macintosh HD" + file.replacingOccurrences(of: "/", with: ":")))
        #expect(try aliases.resolve(aliases.record(ofColonPath: text)).path == file)
        let other = try kept(aliases.record(ofColonPath: "Disk:Folder:File"))
        #expect(other.fullPath == "/Volumes/Disk/Folder/File" && other.volumeName == "Disk" && other.isMinimal)
        #expect(throws: MacError.parameter) { try aliases.record(ofColonPath: "") }
    }

    @Test func names() throws {
        let aliases = try Folder().aliases
        let record = AliasContents(isDirectory: false, volumeName: "Macintosh HD", volumeDate: 0, targetName: "File", path: "Users/Me/File", mountPoint: "/")
        #expect(try (0...4).map { try aliases.name($0, in: record) } == ["File", "Me", "Users", "Macintosh HD", ""])
        #expect(try [-1, -2, -3].map { try aliases.name($0, in: record) } == ["Macintosh HD", "", ""])
        #expect(throws: MacError.parameter) { try aliases.name(-4, in: record) }
    }

    @Test func aProgramsOwnBytesStay() throws {
        let old = AliasContents(isDirectory: false, volumeName: "Disk", volumeDate: 0, targetName: "File", path: "File", mountPoint: "/")
        let new = AliasContents(isDirectory: false, volumeName: "Disk", volumeDate: 0, targetName: "Longer Name", path: "Folder/Longer Name", mountPoint: "/")
        var bytes = old.bytes
        bytes.replaceSubrange(0..<4, with: Array("mine".utf8))
        let changed = AliasManager.bytes(of: new, replacing: bytes + [1, 2, 3])
        #expect(changed.prefix(4).elementsEqual("mine".utf8) && changed.suffix(3) == [1, 2, 3])
        #expect(AliasManager.size(of: changed) == changed.count - 3)
        #expect(AliasContents(changed)?.targetName == "Longer Name")
    }

    @Test func aliasFiles() throws {
        let folder = try Folder(), aliases = folder.aliases, file = try folder.file("Letter")
        let one = try folder.aliasFile("Letter alias", of: file), two = try folder.aliasFile("Alias alias", of: one)
        #expect(aliases.isAlias(one) && !aliases.isAlias(file) && !aliases.isAlias(folder.path))
        #expect(try aliases.resolveFile(file, followingChains: true) == (file, false))
        #expect(try aliases.resolveFile(two, followingChains: false) == (one, true))
        #expect(try aliases.resolveFile(two, followingChains: true) == (file, true))
        try FileManager.default.removeItem(atPath: file)
        #expect(throws: MacError.fileNotFound) { try aliases.resolveFile(one, followingChains: true) }
    }

    @Test func links() throws {
        let folder = try Folder(), aliases = folder.aliases, file = try folder.file("a/Letter")
        let link = folder.path + "/link", round = folder.path + "/round"
        try FileManager.default.createSymbolicLink(atPath: link, withDestinationPath: "a/../a/Letter")
        try FileManager.default.createSymbolicLink(atPath: round, withDestinationPath: "round")
        #expect(aliases.isAlias(link))
        #expect(try aliases.resolveFile(link, followingChains: true) == (file, true))
        #expect(throws: MacError.fileNotFound) { try aliases.resolveFile(round, followingChains: true) }
    }
}
