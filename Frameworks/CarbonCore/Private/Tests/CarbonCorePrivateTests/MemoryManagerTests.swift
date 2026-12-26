import Testing
@testable import CarbonCorePrivate

// Handles and pointers, from the Memory Manager Reference's account of them.

@Suite struct MemoryManagerTests {

    private let memory = MemoryManager()

    @Test func aHandleHoldsItsBlock() {
        let handle = memory.newHandle(16, clear: true)
        #expect(handle != 0 && memory.lastError == 0)
        #expect(memory.size(of: handle) == 16)
        #expect(memory.bytes(of: handle) == [UInt8](repeating: 0, count: 16))
        #expect(memory.recover(memory.block(of: handle)) == handle)
        memory.disposeHandle(handle)
        #expect(!memory.isHandle(handle))
        memory.disposeHandle(0)
        #expect(memory.lastError == 0)
    }

    @Test func growingMovesAnUnlockedBlockButNotALockedOne() {
        let handle = memory.newHandle(4)
        memory.setBytes([1, 2, 3, 4], of: handle)
        #expect(memory.setSize(of: handle, to: 4096) == 0)
        #expect(Array(memory.bytes(of: handle).prefix(4)) == [1, 2, 3, 4])
        memory.change(handle, set: .locked)
        #expect(memory.setSize(of: handle, to: 8192) == MemoryStatus.full)
        #expect(memory.setSize(of: handle, to: 2) == 0)
        #expect(memory.bytes(of: handle) == [1, 2])
        #expect(memory.state(of: handle) == .locked)
        memory.disposeHandle(handle)
    }

    @Test func anEmptyHandleHasNoBlock() {
        let handle = memory.newEmptyHandle()
        #expect(memory.block(of: handle) == 0)
        #expect(memory.size(of: handle) == 0 && memory.lastError == MemoryStatus.nilHandle)
        memory.reallocate(handle, size: 8)
        #expect(memory.size(of: handle) == 8)
        memory.change(handle, set: .locked)
        memory.empty(handle)
        #expect(memory.lastError == MemoryStatus.purged)
        memory.change(handle, clear: .locked)
        memory.empty(handle)
        #expect(memory.block(of: handle) == 0)
        memory.disposeHandle(handle)
    }

    @Test func bytesAddedToTheEnd() {
        let handle = memory.newHandle(0)
        let tail: [UInt8] = [9, 8, 7]
        tail.withUnsafeBytes { #expect(memory.append($0, to: handle) == 0) }
        tail.withUnsafeBytes { _ = memory.append($0, to: handle) }
        #expect(memory.bytes(of: handle) == [9, 8, 7, 9, 8, 7])
        memory.disposeHandle(handle)
    }

    @Test func pointersShrinkButDontGrow() {
        let pointer = memory.newPointer(32, clear: true)
        #expect(memory.size(ofPointer: pointer) == 32)
        memory.setSize(ofPointer: pointer, to: 64)
        #expect(memory.lastError == MemoryStatus.full)
        memory.setSize(ofPointer: pointer, to: 8)
        #expect(memory.size(ofPointer: pointer) == 8)
        memory.disposePointer(pointer)
        memory.disposePointer(pointer)
        #expect(memory.lastError == MemoryStatus.wrongZone)
        #expect(memory.newHandle(-1) == 0 && memory.lastError == MemoryStatus.full)
    }
}

extension MemoryManagerTests {

    @Test func anotherLibrarysHandleIsLeftAlone() {
        var cell: UInt = 0
        let foreign = withUnsafeMutablePointer(to: &cell) { UInt(bitPattern: $0) }
        memory.change(foreign, set: .locked)
        #expect(memory.lastError == 0)
        memory.change(0, set: .locked)
        #expect(memory.lastError == MemoryStatus.nilHandle)
    }

    @Test func aLockedBlockGrowsIntoItsRoom() {
        let handle = memory.newHandle(4)
        memory.setBytes([1, 2, 3, 4], of: handle)
        memory.change(handle, set: .locked)
        let block = memory.block(of: handle)
        memory.room = { _ in 4 }
        #expect(memory.setSize(of: handle, to: 5) == MemoryStatus.full)
        // Less than any allocation takes up, so it stays where it is.
        memory.room = { _ in 8 }
        #expect(memory.setSize(of: handle, to: 8) == 0 && memory.block(of: handle) == block)
        #expect(memory.bytes(of: handle).prefix(4) == [1, 2, 3, 4])
        memory.disposeHandle(handle)
    }

    @Test func livePointers() {
        let pointer = memory.newPointer(8)
        #expect(memory.isPointer(pointer))
        memory.disposePointer(pointer)
        #expect(!memory.isPointer(pointer))
    }
}
