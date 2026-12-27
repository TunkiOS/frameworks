import Foundation
import Testing
import GraphiteCore
import GraphiteFiles
import GraphiteResources
@testable import CarbonCorePrivate

// The Resource Manager's files and what is written to them, from the
// Resource Manager Reference.

@Suite struct ResourceFilesTests {

    /// A folder of its own for a test, gone at the end.
    private final class Folder {
        let path: String
        let files: FileSystem
        let memory = MemoryManager()
        let resources: ResourceManager

        init() throws {
            let made = FileManager.default.temporaryDirectory.appendingPathComponent("resources-" + UUID().uuidString)
            try FileManager.default.createDirectory(at: made, withIntermediateDirectories: true)
            path = made.resolvingSymlinksInPath().path
            files = FileSystem(defaultFolder: path, knownFolders: [path], knowsUserFolders: false)
            resources = ResourceManager(chain: ResourceChain(fileSystem: files), memory: memory)
        }

        deinit { try? FileManager.default.removeItem(atPath: path) }

        func spec(_ name: PascalString) throws -> FileSpec { try files.makeSpec(volume: 0, directory: 0, name: name).spec }

        func handle(_ text: String) -> UInt {
            let handle = memory.newHandle(text.utf8.count)
            memory.setBytes(Array(text.utf8), of: handle)
            return handle
        }

        /// A new file with one resource, open.
        func open(_ name: PascalString, _ text: String) throws -> Int16 {
            let spec = try spec(name)
            resources.create(spec)
            let reference = resources.open(spec, permission: 3)
            resources.add(handle(text), type: ResourceFilesTests.text, id: 128, name: nil)
            return reference
        }
    }

    private static let text: UInt32 = 0x5445_5854  // 'TEXT'

    @Test func makingAndOpening() throws {
        let folder = try Folder(), resources = folder.resources, spec = try folder.spec("Settings")
        #expect(resources.open(spec, permission: 1) == -1 && resources.lastError == -43)
        resources.create(spec, creator: 0x7474_7874, type: Self.text)
        #expect(resources.lastError == 0)
        #expect(try Array(folder.files.finderInfo(at: folder.path + "/Settings").bytes.prefix(8)) == Array("TEXTttxt".utf8))
        resources.create(spec)
        #expect(resources.lastError == -48)
        let reference = resources.open(spec, permission: 3)
        #expect(reference > 0 && resources.currentFile == reference && resources.lastError == 0)
        // Opened again it is the same one.
        #expect(resources.open(spec, permission: 3) == reference)
        #expect(resources.openFile(path: folder.path + "/Settings")?.isSearched == true)
        resources.close(reference)
        #expect(resources.lastError == 0 && resources.openFile(path: folder.path + "/Settings") == nil)
    }

    @Test func aFileWithNoResources() throws {
        let folder = try Folder(), resources = folder.resources, spec = try folder.spec("Plain")
        try folder.files.createFile(spec, creator: "ttxt", type: "TEXT")
        #expect(resources.open(spec, permission: 1) == -1 && resources.lastError == -39)
    }

    @Test func resourcesAreWritten() throws {
        let folder = try Folder(), resources = folder.resources
        let reference = try folder.open("Settings", "hello")
        #expect(resources.lastError == 0)
        #expect(resources.fileAttributes(of: reference).map { $0 & 0x20 } == 0x20)
        resources.update(reference)
        #expect(resources.lastError == 0)
        let handle = resources.get(type: Self.text, id: 128)
        folder.memory.setBytes(Array("changed".utf8), of: handle)
        resources.markChanged(handle)
        resources.close(reference)
        #expect(!folder.memory.isHandle(handle))
        let again = resources.open(try folder.spec("Settings"), permission: 1)
        #expect(folder.memory.bytes(of: resources.get(type: Self.text, id: 128)) == Array("changed".utf8))
        resources.close(again)
    }

    @Test func resourcesInADataFork() throws {
        let folder = try Folder(), resources = folder.resources, path = folder.path + "/Program.rsrc"
        #expect(FileManager.default.createFile(atPath: path, contents: nil))
        resources.create(path: path, .data)
        #expect(resources.lastError == 0)
        let reference = resources.open(path: path, .data, permission: 3)
        resources.add(folder.handle("text"), type: Self.text, id: 1, name: "Name")
        resources.close(reference)
        #expect(try Data(contentsOf: URL(fileURLWithPath: path)).count > 256)
        resources.create(path: path, .data)
        #expect(resources.lastError == -48)
    }

    @Test func theChain() throws {
        let folder = try Folder(), resources = folder.resources
        #expect(resources.file(after: nil) == 0 && resources.lastError == ResourceStatus.fileNotFound)
        let one = try folder.open("One", "1"), two = try folder.open("Two", "2"), three = try folder.open("Three", "3")
        func order() -> [Int16] { resources.chain.files.map(\.reference) }
        #expect(order() == [three, two, one])
        #expect(resources.file(after: nil) == three && resources.file(after: three) == two)
        #expect(resources.file(after: one) == 0 && resources.lastError == 0)
        #expect(resources.file(after: 99) == 0 && resources.lastError == ResourceStatus.fileNotFound)

        // One in the chain goes to its new place; the current file stays.
        resources.insertFile(three, ResourcePlace.belowApplication.rawValue)
        #expect(resources.lastError == 0 && order() == [two, one, three] && resources.currentFile == three)
        resources.insertFile(one, ResourcePlace.aboveAll.rawValue)
        #expect(order() == [one, two, three])
        resources.insertFile(one, 3)
        #expect(resources.lastError == ResourceStatus.parameter && order() == [one, two, three])

        resources.detachFile(two)
        #expect(order() == [one, three])
        #expect(resources.openFile(path: folder.path + "/Two")?.isSearched == false)
        resources.insertFile(two, ResourcePlace.aboveAll.rawValue)
        #expect(order() == [two, one, three])
        resources.insertFile(99, ResourcePlace.aboveAll.rawValue)
        #expect(resources.lastError == ResourceStatus.fileNotFound)
        for reference in [one, two, three] { resources.close(reference) }
    }

    @Test func anOrphanIsNotSearched() throws {
        let folder = try Folder(), resources = folder.resources
        resources.close(try folder.open("One", "1"))
        let orphan = resources.open(try folder.spec("One"), permission: 1, orphan: true)
        #expect(orphan > 0 && resources.currentFile == 0)
        #expect(resources.get(type: Self.text, id: 128) == 0)
        resources.use(orphan)
        #expect(resources.get(type: Self.text, id: 128) != 0)
        resources.close(orphan)
    }

    @Test func partsOfAResource() throws {
        let folder = try Folder(), resources = folder.resources
        resources.close(try folder.open("One", "hello"))
        let reference = resources.open(try folder.spec("One"), permission: 3)
        resources.loads = false
        let handle = resources.get(type: Self.text, id: 128)
        #expect(resources.readPart(of: handle, at: 1, count: 3) == Array("ell".utf8) && resources.lastError == 0)
        #expect(resources.readPart(of: handle, at: 3, count: 9) == Array("lo".utf8) && resources.lastError == ResourceStatus.outOfBounds)
        #expect(resources.readPart(of: handle, at: 6, count: 1).isEmpty && resources.lastError == ResourceStatus.outOfBounds)
        resources.writePart(Array("J".utf8), of: handle, at: 0)
        #expect(resources.lastError == 0)
        resources.writePart(Array("y!".utf8), of: handle, at: 4)
        #expect(resources.lastError == ResourceStatus.writingPastEnd)
        resources.writePart([1], of: handle, at: 7)
        #expect(resources.lastError == ResourceStatus.outOfBounds)
        resources.load(handle)
        #expect(folder.memory.bytes(of: handle) == Array("Jelly!".utf8))
        #expect(resources.readPart(of: handle, at: 0, count: 1) == Array("J".utf8) && resources.lastError == ResourceStatus.inMemory)
        #expect(resources.readPart(of: 0, at: 0, count: 1).isEmpty && resources.lastError == ResourceStatus.notFound)
        resources.close(reference)
    }

    @Test func stringLists() throws {
        let folder = try Folder(), resources = folder.resources
        let reference = try folder.open("One", "1"), list = StringList(strings: ["Yes", "No"]).bytes
        let handle = folder.memory.newHandle(list.count)
        folder.memory.setBytes(list, of: handle)
        resources.add(handle, type: 0x5354_5223, id: 128, name: nil)
        #expect(resources.string(at: 1, ofList: 128) == "Yes" && resources.string(at: 2, ofList: 128) == "No")
        for index in [-1, 0, 3] as [Int16] { #expect(resources.string(at: index, ofList: 128).isEmpty) }
        #expect(resources.string(at: 1, ofList: 129).isEmpty)
        resources.close(reference)
    }
}
