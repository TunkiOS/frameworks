import Foundation
import Testing
import GraphiteCore
import GraphiteFiles
@testable import CarbonCorePrivate

// The File Manager's calls with parameter blocks, from the File Manager
// Reference and from what Mac OS 9.2.2 answered to the same calls, in
// Graphite's ReferenceTests/Retro68/FileManagerBlocks.

@Suite struct FileBlockTests {

    /// A folder of its own and one block, with the memory it has addresses of.
    private final class Desk {
        let path: String
        let classic: ClassicFiles
        let calls: FileBlockCalls
        private let record = UnsafeMutableRawPointer.allocate(byteCount: 144, alignment: 8)
        private var things: [UnsafeMutableRawPointer] = []

        init() throws {
            let made = FileManager.default.temporaryDirectory.appendingPathComponent("blocks-" + UUID().uuidString)
            try FileManager.default.createDirectory(at: made, withIntermediateDirectories: true)
            path = made.resolvingSymlinksInPath().path
            classic = ClassicFiles(files: FileSystem(defaultFolder: path, knownFolders: [path], knowsUserFolders: false))
            calls = FileBlockCalls(classic)
            record.initializeMemory(as: UInt8.self, repeating: 0, count: 144)
        }

        deinit {
            for thing in things + [record] { thing.deallocate() }
            try? FileManager.default.removeItem(atPath: path)
        }

        var block: FileBlock { FileBlock(record) { [things] in things[Int($0) - 1] } }

        /// The address of some bytes, which can be read back.
        func address(_ bytes: [UInt8]) -> UInt32 {
            let thing = UnsafeMutableRawPointer.allocate(byteCount: 256, alignment: 8)
            thing.initializeMemory(as: UInt8.self, repeating: 0, count: 256)
            thing.copyMemory(from: bytes, byteCount: bytes.count)
            things.append(thing)
            return UInt32(things.count)
        }

        func address(_ name: String) -> UInt32 { address([UInt8(name.utf8.count)] + name.utf8) }

        func bytes(_ address: UInt32, _ count: Int) -> [UInt8] {
            Array(UnsafeRawBufferPointer(start: things[Int(address) - 1], count: count))
        }

        func string(_ address: UInt32) -> String {
            let bytes = bytes(address, 256)
            return String(decoding: bytes[1...].prefix(Int(bytes[0])), as: UTF8.self)
        }

        /// An empty block that names an item.
        func name(_ name: String, in folder: Int32 = 0) {
            record.initializeMemory(as: UInt8.self, repeating: 0, count: 144)
            block[.name] = address(name)
            block[.folder] = folder
        }

        func call(_ call: (FileBlock) -> Int16) -> Int16 { block.perform(asynchronously: false, call) }

        /// Makes a file with some text.
        func file(_ name: String, _ text: String = "Hello world") throws {
            self.name(name)
            #expect(call(calls.create) == 0)
            #expect(call(calls.openData) == 0)
            block[.buffer] = address(Array(text.utf8))
            block[.requestCount] = Int32(text.utf8.count)
            #expect(call(calls.write) == 0)
            #expect(call(calls.close) == 0)
        }
    }

    @Test func resultsAndCompletionRoutines() throws {
        let desk = try Desk()
        #expect(FileBlock.perform(nil, asynchronously: false) { _ in 0 } == -50)
        desk.name("Nothing")
        #expect(desk.call(desk.calls.fileInformation) == -43)
        #expect(desk.block[.result] == -43)
        // The function answers noErr when it needn't be waited for.
        desk.block[.completion] = 77
        var seen: [Int32] = []
        let result = desk.block.perform(asynchronously: true, { block in
            seen.append(Int32(block[.result]))
            return desk.calls.fileInformation(block)
        }, completion: { base, routine in
            #expect(base == desk.block.base)
            seen += [Int32(routine), Int32(FileBlock(base)[.result])]
        })
        #expect(result == 0 && seen == [1, 77, -43])
    }

    @Test func readingAndWriting() throws {
        let desk = try Desk(), calls = desk.calls
        desk.name("Letter")
        #expect(desk.call(calls.create) == 0)
        #expect(desk.call(calls.create) == -48)
        #expect(desk.call(calls.openData) == 0)
        let block = desk.block, reference = block[.reference]
        #expect(reference > 0)
        block[.buffer] = desk.address(Array("Hello world".utf8))
        block[.requestCount] = 11
        #expect(desk.call(calls.write) == 0)
        #expect(desk.block[.actualCount] == 11 && desk.block[.positionOffset] == 11)
        #expect(desk.call(calls.size) == 0 && desk.block[.miscellaneous] == 11)

        // From the start, as far as there is.
        let buffer = desk.address([])
        desk.block[.buffer] = buffer
        desk.block[.requestCount] = 20
        desk.block[.positionMode] = 1
        desk.block[.positionOffset] = 6
        #expect(desk.call(calls.read) == -39)
        #expect(desk.block[.actualCount] == 5 && desk.block[.positionOffset] == 11)
        #expect(desk.bytes(buffer, 6) == Array("world\0".utf8))

        #expect(desk.call(calls.position) == 0)
        #expect(desk.block[.positionOffset] == 11 && desk.block[.requestCount] == 0 && desk.block[.positionMode] == 0)
        desk.block[.positionMode] = 1
        desk.block[.positionOffset] = 99
        #expect(desk.call(calls.setPosition) == -39)
        #expect(desk.block[.positionOffset] == 11)
        desk.block[.miscellaneous] = 5
        #expect(desk.call(calls.setSize) == 0)
        desk.block[.requestCount] = 100
        #expect(desk.call(calls.allocate) == 0 && desk.block[.actualCount] >= 100)
        #expect(desk.call(calls.flushFile) == 0)
        #expect(desk.call(calls.close) == 0)
        #expect(desk.call(calls.close) == -38)
        #expect(desk.call(calls.size) == -51)
        #expect(try String(contentsOfFile: desk.path + "/Letter", encoding: .utf8) == "Hello")
    }

    @Test func noBufferIsAnError() throws {
        let desk = try Desk()
        try desk.file("Letter")
        #expect(desk.call(desk.calls.openData) == 0)
        desk.block[.buffer] = 0
        desk.block[.positionMode] = 1
        desk.block[.positionOffset] = 0
        desk.block[.requestCount] = 3
        #expect(desk.call(desk.calls.read) == -50)
        #expect(desk.call(desk.calls.write) == -50)
        #expect(desk.call(desk.calls.close) == 0)
    }

    @Test func movingAndRenaming() throws {
        let desk = try Desk(), calls = desk.calls
        try desk.file("Letter")
        desk.name("Folder")
        #expect(desk.call(calls.createFolder) == 0)
        let folder = desk.block[.folder]
        #expect(folder != 0)
        desk.name("Letter")
        desk.block[.miscellaneous] = desk.address("Note")
        #expect(desk.call(calls.rename) == 0)
        desk.name("Note")
        desk.block[.newFolder] = folder
        #expect(desk.call(calls.move) == 0)
        #expect(desk.call(calls.move) == -43)
        #expect(FileManager.default.fileExists(atPath: desk.path + "/Folder/Note"))
        desk.name("Folder")
        #expect(desk.call(calls.delete) == -47)

        desk.name("Note", in: folder)
        #expect(desk.call(calls.lock) == 0)
        #expect(desk.call(calls.fileInformation) == 0)
        #expect(desk.block[.attributes] & 1 == 1)
        desk.name("Note", in: folder)
        #expect(desk.call(calls.delete) == -45)
        #expect(desk.call(calls.unlock) == 0)
        #expect(desk.call(calls.delete) == 0)
    }

    @Test func exchangingFiles() throws {
        let desk = try Desk()
        try desk.file("One", "1")
        try desk.file("Two", "2")
        desk.name("One")
        desk.block[.newName] = desk.address("Two")
        #expect(desk.call(desk.calls.exchange) == 0)
        #expect(try String(contentsOfFile: desk.path + "/One", encoding: .utf8) == "2")
        desk.block[.newName] = desk.address("Three")
        #expect(desk.call(desk.calls.exchange) == -43)
    }

    @Test func specs() throws {
        let desk = try Desk()
        desk.name("Letter")
        #expect(desk.call(desk.calls.makeSpec) == -50)
        let record = desk.address([UInt8](repeating: 0xFF, count: 70))
        desk.block[.miscellaneous] = record
        #expect(desk.call(desk.calls.makeSpec) == -43)
        let spec = desk.bytes(record, 70).withUnsafeBytes { FileSpec(record: $0.baseAddress!) }
        #expect(spec.name == "Letter" && spec.volume == -100)
        desk.name(":Nowhere:Letter")
        desk.block[.miscellaneous] = record
        #expect(desk.call(desk.calls.makeSpec) == -120)
        #expect(desk.bytes(record, 70).allSatisfy { $0 == 0 })
    }

    @Test func informationAboutFiles() throws {
        let desk = try Desk(), calls = desk.calls
        try desk.file("B letter")
        try desk.file("D letter", "Hi")
        for name in ["A folder", "C folder"] {
            desk.name(name)
            #expect(desk.call(calls.createFolder) == 0)
        }
        desk.name("B letter")
        #expect(desk.call(calls.fileInformation) == 0)
        #expect(desk.block[.dataSize] == 11 && desk.block[.resourceSize] == 0 && desk.block[.attributes] == 0)
        #expect(desk.block[.folder] != 0 && desk.block[.modified] != 0)
        desk.name("A folder")
        #expect(desk.call(calls.fileInformation) == -43)

        // Folders are not counted.
        for (index, name, result) in [(1, "B letter", 0), (2, "D letter", 0), (3, "", -43)] as [(Int16, String, Int16)] {
            desk.name("")
            let answer = desk.block[.name]
            desk.block[.directoryIndex] = index
            #expect(desk.call(calls.fileInformation) == result)
            #expect(desk.string(answer) == name)
        }

        // A type and a creator, in the machine's order.
        desk.name("B letter")
        #expect(desk.call(calls.fileInformation) == 0)
        desk.block[FileBlock.Field<UInt32>(32)] = 0x5445_5854
        desk.block[FileBlock.Field<UInt32>(36)] = 0x7474_7874
        desk.block[.folder] = 0
        desk.block[.modified] = 3_000_000_000
        #expect(desk.call(calls.setFileInformation) == 0)
        let spec = try #require(desk.classic.makeSpec(volume: 0, folder: 0, name: "B letter").spec)
        #expect(Array(desk.classic.finderInfo(spec).bytes.prefix(8)) == Array("TEXTttxt".utf8))
        desk.name("B letter")
        #expect(desk.call(calls.catalogInformation) == 0)
        #expect(desk.block[FileBlock.Field<UInt32>(32)] == 0x5445_5854)
        #expect(desk.block[.modified] == 3_000_000_000)
    }

    @Test func informationAboutTheCatalog() throws {
        let desk = try Desk(), calls = desk.calls
        desk.name("Folder")
        #expect(desk.call(calls.createFolder) == 0)
        let folder = desk.block[.folder]
        try desk.file("Letter")
        // Index 0 is the item with the name.
        desk.name("Folder")
        #expect(desk.call(calls.catalogInformation) == 0)
        #expect(desk.block[.attributes] & 0x10 != 0 && desk.block[.folder] == folder && desk.block[.itemCount] == 0)
        let parent = desk.block[.parent]
        // One above it is a place, folders too.
        for (index, name) in [(1, "Folder"), (2, "Letter")] as [(Int16, String)] {
            desk.name("", in: parent)
            let answer = desk.block[.name]
            desk.block[.directoryIndex] = index
            #expect(desk.call(calls.catalogInformation) == 0)
            #expect(desk.string(answer) == name && desk.block[.parent] == parent)
        }
        desk.block[.folder] = parent
        desk.block[.directoryIndex] = 3
        #expect(desk.call(calls.catalogInformation) == -43)
        // Below it is the folder that the number is of.
        desk.name("", in: folder)
        let answer = desk.block[.name]
        desk.block[.directoryIndex] = -1
        #expect(desk.call(calls.catalogInformation) == 0)
        #expect(desk.string(answer) == "Folder" && desk.block[.parent] == parent)

        // All of a folder's Finder information can be set.
        desk.block[.folder] = 0
        desk.block.setBytes(Array(1...16), at: FileBlock.extendedFinderInfo)
        #expect(desk.call(calls.setCatalogInformation) == 0)
        desk.name("Folder")
        #expect(desk.call(calls.catalogInformation) == 0)
        #expect(desk.block.bytes(at: FileBlock.extendedFinderInfo) == Array(1...16))
    }

    @Test func aFoldersBlockIsShorter() throws {
        let desk = try Desk()
        desk.name("Folder")
        #expect(desk.call(desk.calls.createFolder) == 0)
        desk.block[.folder] = 0
        desk.block[.clumpSize] = 0x1234_5678
        #expect(desk.call(desk.calls.catalogInformation) == 0)
        #expect(desk.block[.clumpSize] == 0x1234_5678)
    }

    @Test func openFiles() throws {
        let desk = try Desk(), calls = desk.calls
        try desk.file("Letter")
        desk.name("Letter")
        desk.block[.permission] = 1
        #expect(desk.call(calls.openData) == 0)
        let reference = desk.block[.reference]
        #expect(desk.call(calls.fileInformation) == 0)
        #expect(desk.block[.reference] == reference && desk.block[.attributes] == 0x88)

        for index in [0, 1] as [Int16] {
            desk.name("")
            let answer = desk.block[.name]
            desk.block[.reference] = index == 0 ? reference : 0
            desk.block[OpenFileField.index] = index
            #expect(desk.call(calls.openFile) == 0)
            #expect(desk.string(answer) == "Letter" && desk.block[.reference] == reference)
            #expect(desk.block[OpenFileField.size] == 11 && desk.block[OpenFileField.position] == 0)
            // Read only, and the data fork.
            #expect(desk.block[OpenFileField.flags] == 0 && desk.block[OpenFileField.volume] == -100)
        }
        desk.block[OpenFileField.index] = 2
        #expect(desk.call(calls.openFile) == -38)
        #expect(desk.classic.close(reference) == 0)
        desk.block[OpenFileField.index] = 0
        #expect(desk.call(calls.openFile) == -51)
    }

    @Test func denyModes() throws {
        let desk = try Desk(), calls = desk.calls
        try desk.file("Letter")
        desk.name("Letter")
        // To read, with nobody else writing.
        desk.block[.denyModes] = 0x21
        #expect(desk.call(calls.openDataDenying) == 0)
        desk.block[.buffer] = desk.address(Array("x".utf8))
        desk.block[.requestCount] = 1
        #expect(desk.call(calls.write) == -61)
        #expect(desk.call(calls.close) == 0)
    }

    @Test func fileIDs() throws {
        let desk = try Desk(), calls = desk.calls
        try desk.file("Letter")
        desk.name("Folder")
        #expect(desk.call(calls.createFolder) == 0)
        let folder = desk.block[.folder]
        desk.name("Folder")
        #expect(desk.call(calls.createFileID) == -1302)
        desk.name("Letter")
        #expect(desk.call(calls.createFileID) == 0)
        let id = desk.block[.fileID]
        desk.block[.fileID] = 0
        #expect(desk.call(calls.createFileID) == -1301)
        #expect(desk.block[.fileID] == id)

        desk.name("Letter")
        desk.block[.newFolder] = folder
        #expect(desk.call(calls.move) == 0)
        desk.name("")
        let answer = desk.block[.name]
        desk.block[.fileID] = id
        #expect(desk.call(calls.resolveFileID) == 0)
        #expect(desk.string(answer) == "Letter" && desk.block[.folder] == folder)
        #expect(desk.call(calls.deleteFileID) == 0)
        #expect(desk.call(calls.deleteFileID) == 0)
        #expect(desk.call(calls.resolveFileID) == 0)
        desk.block[.fileID] = id &+ 1_000_000
        #expect(desk.call(calls.resolveFileID) == -1300)
    }

    @Test func theDefaultFolder() throws {
        let desk = try Desk(), calls = desk.calls
        desk.name("Folder")
        #expect(desk.call(calls.createFolder) == 0)
        let folder = desk.block[.folder]
        desk.name("Folder")
        #expect(desk.call(calls.setDefaultFolder) == 0)
        desk.name("")
        let answer = desk.block[.name]
        #expect(desk.call(calls.defaultFolder) == 0)
        #expect(desk.string(answer) == "Macintosh HD")
        #expect(desk.block[.folder] == folder && desk.block[.volume] == -100 && desk.block[WorkingFolderField.volume] == -100)
    }

    @Test func volumes() throws {
        let desk = try Desk(), calls = desk.calls
        for (volume, index, name) in [(0, 0, ""), (-100, 0, ""), (0, 1, ""), (0, -1, "Macintosh HD:")] as [(Int16, Int16, String)] {
            desk.name(name)
            let answer = desk.block[.name]
            desk.block[.volume] = volume
            desk.block[VolumeField.index] = index
            #expect(desk.call(calls.largeVolume) == 0)
            #expect(desk.string(answer) == "Macintosh HD" && desk.block[.volume] == -100)
            #expect(desk.block[VolumeField.blocks] > 0 && desk.block[VolumeField.blockSize] > 0)
            #expect(desk.block[VolumeField.totalBytes] >= desk.block[VolumeField.freeBytes])
            #expect(desk.block[VolumeField.totalBytes] > 0)
        }
        desk.block[VolumeField.index] = 2
        #expect(desk.call(calls.volume) == -35)
        desk.name("")
        #expect(desk.call(calls.flushVolume) == 0)
        desk.block[.volume] = -7
        #expect(desk.call(calls.flushVolume) == -35)
        #expect(desk.call(calls.volumeParameters) == -35)
    }

    @Test func whatAVolumeCanDo() throws {
        let desk = try Desk(), calls = desk.calls
        #expect(desk.call(calls.volumeParameters) == -50)
        let buffer = desk.address([UInt8](repeating: 0xEE, count: 40))
        desk.block[.buffer] = buffer
        desk.block[.requestCount] = 6
        #expect(desk.call(calls.volumeParameters) == 0)
        #expect(desk.block[.actualCount] == 6)
        #expect(desk.bytes(buffer, 7).last == 0xEE)
        desk.block[.requestCount] = 40
        #expect(desk.call(calls.volumeParameters) == 0)
        #expect(desk.block[.actualCount] == 32)
        desk.bytes(buffer, 40).withUnsafeBytes {
            #expect($0.loadUnaligned(as: Int16.self) == 4)
            // File IDs, and no copying by the volume itself.
            #expect($0.loadUnaligned(fromByteOffset: 2, as: UInt32.self) & (1 << 6 | 1 << 14) == 1 << 6)
            #expect($0.loadUnaligned(fromByteOffset: 28, as: UInt32.self) == 255)
        }
    }
}
