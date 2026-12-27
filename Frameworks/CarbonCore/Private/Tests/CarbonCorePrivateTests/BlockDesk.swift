import Foundation
import Testing
import GraphiteCore
import GraphiteFiles
@testable import CarbonCorePrivate

/// A folder of its own and one parameter block, with the memory that the block has addresses of.
final class BlockDesk {
    let path: String
    let classic: ClassicFiles
    let calls: FileBlockCalls
    private let record = UnsafeMutableRawPointer.allocate(byteCount: 144, alignment: 8)
    private var things: [UnsafeMutableRawPointer] = []

    init() throws {
        let made = FileManager.default.temporaryDirectory.appendingPathComponent("desk-" + UUID().uuidString)
        try FileManager.default.createDirectory(at: made, withIntermediateDirectories: true)
        path = made.resolvingSymlinksInPath().path
        classic = ClassicFiles(files: FileSystem(defaultFolder: path, knownFolders: [path], knowsUserFolders: false))
        calls = FileBlockCalls(classic)
        clear()
    }

    deinit {
        for thing in things + [record] { thing.deallocate() }
        try? FileManager.default.removeItem(atPath: path)
    }

    var block: FileBlock { FileBlock(record) { [things] in things[Int($0) - 1] } }

    func clear() { record.initializeMemory(as: UInt8.self, repeating: 0, count: 144) }

    /// The address of some room that starts with these bytes.
    func address(_ bytes: [UInt8] = []) -> UInt32 {
        let thing = UnsafeMutableRawPointer.allocate(byteCount: 1024, alignment: 8)
        thing.initializeMemory(as: UInt8.self, repeating: 0, count: 1024)
        thing.copyMemory(from: bytes, byteCount: bytes.count)
        things.append(thing)
        return UInt32(things.count)
    }

    func address(_ name: String) -> UInt32 { address([UInt8(name.utf8.count)] + name.utf8) }

    /// Another block at an address.
    func block(at address: UInt32) -> FileBlock { FileBlock(things[Int(address) - 1]) { [things] in things[Int($0) - 1] } }

    func bytes(_ address: UInt32, _ count: Int) -> [UInt8] { Array(UnsafeRawBufferPointer(start: things[Int(address) - 1], count: count)) }

    func string(_ address: UInt32) -> String {
        let bytes = bytes(address, 256)
        return String(decoding: bytes[1...].prefix(Int(bytes[0])), as: UTF8.self)
    }

    /// The name in the spec with a place in an array.
    func spec(_ address: UInt32, _ index: Int) -> String {
        let bytes = bytes(address, (index + 1) * FileSpec.recordSize)[(index * FileSpec.recordSize)...].dropFirst(6)
        return String(decoding: bytes.dropFirst().prefix(Int(bytes.first!)), as: UTF8.self)
    }

    func call(_ call: (FileBlock) -> Int16) -> Int16 { block.perform(asynchronously: false, call) }

    /// Makes a file with some text, in the folder or in one in it.
    func file(_ name: String, _ text: String = "") throws { try text.write(toFile: path + "/" + name, atomically: false, encoding: .utf8) }
}
