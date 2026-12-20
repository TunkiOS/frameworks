import Testing
@testable import QuartzCorePrivate

@Suite struct ImageQueueTests {
    private func buffer(_ pixels: [UInt8]) -> UnsafeMutableRawPointer {
        let memory = UnsafeMutableRawPointer.allocate(byteCount: pixels.count, alignment: 4)
        memory.copyMemory(from: pixels, byteCount: pixels.count)
        return memory
    }

    @Test func bgraFramesAreCopiedAsTheyAre() throws {
        let bytes = buffer([1, 2, 3, 255, 4, 5, 6, 255])
        defer { bytes.deallocate() }
        let queue = ImageQueueState(capacity: 0)
        let id = queue.register(bytes: bytes, stride: 8, width: 2, height: 1, format: 1)
        #expect(id != 0)
        #expect(queue.insert(type: 3, id: id, release: nil, context: nil))
        let frame = try #require(queue.currentFrame()).frame
        #expect(frame.width == 2 && frame.height == 1)
        #expect(frame.pixels == [1, 2, 3, 255, 4, 5, 6, 255])
    }

    @Test func argbFramesAreReordered() throws {
        let bytes = buffer([255, 10, 20, 30])
        defer { bytes.deallocate() }
        let queue = ImageQueueState(capacity: 1)
        let id = queue.register(bytes: bytes, stride: 4, width: 1, height: 1, format: 0)
        #expect(queue.insert(type: 3, id: id, release: nil, context: nil))
        #expect(try #require(queue.currentFrame()).frame.pixels == [30, 20, 10, 255])
    }

    @Test func badBuffersAreRefused() {
        let bytes = buffer([0, 0, 0, 0])
        defer { bytes.deallocate() }
        let queue = ImageQueueState(capacity: 1)
        #expect(queue.register(bytes: bytes, stride: 4, width: 0, height: 1, format: 1) == 0)
        #expect(queue.register(bytes: bytes, stride: 2, width: 1, height: 1, format: 1) == 0)
        #expect(queue.register(bytes: bytes, stride: 4, width: 1, height: 1, format: 9) == 0)
        #expect(!queue.insert(type: 3, id: 99, release: nil, context: nil))
    }

    @Test func aFullQueueRefusesUntilCollected() {
        let bytes = buffer([0, 0, 0, 0])
        defer { bytes.deallocate() }
        let queue = ImageQueueState(capacity: 2)
        let id = queue.register(bytes: bytes, stride: 4, width: 1, height: 1, format: 1)
        #expect(queue.insert(type: 3, id: id, release: nil, context: nil))
        #expect(queue.insert(type: 3, id: id, release: nil, context: nil))
        #expect(!queue.insert(type: 3, id: id, release: nil, context: nil))
        #expect(queue.collect() == 2)
        #expect(queue.insert(type: 3, id: id, release: nil, context: nil))
    }

    @Test func flushClearsTheFrameAndCollects() {
        let bytes = buffer([0, 0, 0, 0])
        defer { bytes.deallocate() }
        let queue = ImageQueueState(capacity: 3)
        let id = queue.register(bytes: bytes, stride: 4, width: 1, height: 1, format: 1)
        let before = queue.seed
        _ = queue.insert(type: 3, id: id, release: nil, context: nil)
        #expect(queue.seed == before &+ 1)
        queue.flush()
        #expect(queue.currentFrame() == nil)
        #expect(queue.collect() == 0)
    }

    @Test func deletedBuffersCannotBeInserted() {
        let bytes = buffer([0, 0, 0, 0])
        defer { bytes.deallocate() }
        let queue = ImageQueueState(capacity: 3)
        let id = queue.register(bytes: bytes, stride: 4, width: 1, height: 1, format: 1)
        queue.delete(id)
        #expect(!queue.insert(type: 3, id: id, release: nil, context: nil))
    }
}
