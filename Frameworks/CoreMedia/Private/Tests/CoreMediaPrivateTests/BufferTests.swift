import Foundation
import Testing
@testable import CoreMediaPrivate

@Suite struct BufferTests {
    /// Memory with some text, which is freed with it.
    private func memory(_ text: String) -> MediaMemory {
        let start = UnsafeMutableRawPointer.allocate(byteCount: text.utf8.count, alignment: 16)
        start.copyMemory(from: Array(text.utf8), byteCount: text.utf8.count)
        return MediaMemory(start: start, size: text.utf8.count, allocate: nil, free: { memory, _ in memory.deallocate() })
    }
    private func late(_ size: Int) -> MediaMemory {
        MediaMemory(start: nil, size: size, allocate: { .allocate(byteCount: $0, alignment: 16) }, free: { memory, _ in memory.deallocate() })
    }
    private func text(_ buffer: MediaBlockBuffer, _ offset: Int, _ length: Int) throws -> String {
        var bytes = [UInt8](repeating: 0, count: length)
        try bytes.withUnsafeMutableBytes { try buffer.copyBytes(offset: offset, length: length, to: $0.baseAddress!) }
        return String(decoding: bytes, as: UTF8.self)
    }

    @Test func pieces() throws {
        let buffer = MediaBlockBuffer()
        #expect(buffer.isEmpty)
        try buffer.append(memory("ABCDE"), offset: 0, length: 5)
        try buffer.append(memory("fghij"), offset: 1, length: 3)
        #expect(try buffer.length == 8 && text(buffer, 4, 4) == "Eghi")
        #expect(buffer.isContiguous(offset: 5, length: 3) && !buffer.isContiguous(offset: 4, length: 2))
        #expect(try buffer.contiguousBytes(at: 6).count == 2)
        #expect(throws: MediaError.badOffset) { try buffer.contiguousBytes(at: 8) }
        #expect(throws: MediaError.badLength) { try text(buffer, 0, 9) }
        try buffer.replaceBytes(offset: 4, length: 2, with: "12")
        try buffer.fill(offset: 0, length: 2, with: UInt8(ascii: "x"))
        #expect(try text(buffer, 0, 8) == "xxCD12hi")
        let part = MediaBlockBuffer()
        try part.append(buffer, offset: 3, length: 4, mayBeEmpty: false)
        #expect(try text(part, 0, 4) == "D12h")
        #expect(throws: MediaError.emptyBuffer) { try part.append(MediaBlockBuffer(), offset: 0, length: 0, mayBeEmpty: false) }
    }

    @Test func accessingUnallocated() throws {
        let buffer = MediaBlockBuffer()
        try buffer.append(memory("ABCDE"), offset: 0, length: 5)
        try buffer.append(late(4), offset: 0, length: 4)
        let room = UnsafeMutableRawPointer.allocate(byteCount: 16, alignment: 16)
        defer { room.deallocate() }
        #expect(throws: MediaError.unallocatedBlock) { try buffer.accessBytes(offset: 5, length: 1, temporary: room) }
        #expect(throws: MediaError.badLength) { try buffer.accessBytes(offset: 0, length: 9, temporary: room) }
        #expect(throws: MediaError.unallocatedBlock) { try text(buffer, 0, 9) }
        try buffer.assure()
        #expect(try buffer.accessBytes(offset: 0, length: 9, temporary: room) == room)
        #expect(try buffer.accessBytes(offset: 1, length: 2, temporary: room) != room)
    }

    @Test func rings() {
        let ring = MediaRing<Int>(capacity: 2)
        #expect(ring.enqueue(1))
        #expect(ring.enqueue(2))
        #expect(!ring.enqueue(3))
        #expect(ring.dequeue() == 1)
        #expect(ring.enqueue(3))
        #expect(ring.head == 2 && ring.count == 2)
        ring.removeAll()
        #expect(ring.dequeue() == nil && ring.count == 0)
    }

    @Test func attachments() {
        let attachments = MediaAttachments<Int>()
        #expect(attachments.values(mode: 1) == nil)
        attachments.set(1, for: "a", mode: 1)
        attachments.set(2, for: "b", mode: 0)
        attachments.set(3, for: "a", mode: 0)
        #expect(attachments.value(for: "a")?.value == 3 && attachments.value(for: "a")?.mode == 0)
        #expect(attachments.values(mode: 0) == ["a": 3, "b": 2])
        attachments.set(nil, for: "a", mode: 0)
        #expect(attachments.value(for: "a") == nil)
        attachments.removeAll()
        #expect(attachments.value(for: "b") == nil)
    }

    @Test func shelves() throws {
        let shelf = MediaMemoryShelf(period: 1, now: { 0 })
        let first = try #require(shelf.allocate(100))
        #expect(shelf.size(of: first) >= 100)
        shelf.giveBack(first)
        #expect(shelf.freeCount == 1)
        #expect(shelf.allocate(100) == first)
        shelf.giveBack(first)
        shelf.removeAll()
        #expect(shelf.freeCount == 0)
        let last = try #require(shelf.allocate(100))
        shelf.close()
        shelf.giveBack(last)
        #expect(shelf.freeCount == 0)
    }
}
