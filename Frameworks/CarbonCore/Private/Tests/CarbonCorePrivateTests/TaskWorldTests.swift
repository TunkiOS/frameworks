import Foundation
import Testing
@testable import CarbonCorePrivate

// Multiprocessing Services' tasks and what they share, from the
// Multiprocessing Services Reference.

private let world = TaskWorld.shared

@Suite struct TaskWorldTests {

    private func message(_ queue: UInt, _ timeout: Int32 = 5000) -> (result: Int32, message: TaskMessage?) {
        var found: TaskMessage?
        return (world.waitForMessage(queue, timeout) { found = $0 }, found)
    }

    @Test func tasksAndTheirQueue() {
        let queue = world.make(.queue)
        #expect(message(queue, 0).result == TaskStatus.timeout && message(queue, -2000).result == TaskStatus.timeout)
        var task: UInt = 0
        let add: TaskWorld.TaskProcedure = { Int32(Int(bitPattern: $0)) + 1 }
        #expect(world.start(add, UnsafeMutableRawPointer(bitPattern: 20), stackSize: 0, queue: queue, words: (1, 2), { task = $0 }) == 0 && task != 0)
        #expect(message(queue) == (0, TaskMessage(1, 2, 21)))
        #expect(world.start(add, nil, stackSize: 0, queue: 0xFFFF_FFF, words: (0, 0), { _ in }) == TaskStatus.badID)
        // One that ends itself.
        #expect(world.start({ _ in TaskWorld.shared.exit(-7) }, nil, stackSize: 100_000, queue: queue, words: (3, 4), { _ in }) == 0)
        #expect(message(queue) == (0, TaskMessage(3, 4, UInt(bitPattern: -7))))
        #expect(world.delete(queue, .semaphore) == TaskStatus.badID && world.delete(queue, .queue) == 0 && message(queue).result == TaskStatus.badID)
    }

    @Test func aTaskKnowsItself() {
        let queue = world.make(.queue)
        #expect(!world.isPreemptive(0) && world.currentID != 0)
        var task: UInt = 0
        #expect(world.start({ _ in TaskWorld.shared.isPreemptive(0) ? Int32(truncatingIfNeeded: TaskWorld.shared.currentID) : 0 }, nil, stackSize: 0, queue: queue, words: (0, 0), { task = $0 }) == 0)
        #expect(message(queue).message?.third == task)
        #expect(world.setWeight(world.currentID, 100) == 0 && world.setWeight(world.currentID, 0) == -50 && world.setWeight(1, 100) == TaskStatus.badID)
    }

    @Test func deletingWakesThoseWhoWait() {
        let queue = world.make(.queue), semaphore = world.make(.semaphore)
        #expect(world.start({ TaskWorld.shared.waitForSemaphore(UInt(bitPattern: $0), .max) }, UnsafeMutableRawPointer(bitPattern: semaphore), stackSize: 0, queue: queue, words: (0, 0), { _ in }) == 0)
        Thread.sleep(forTimeInterval: 0.02)
        #expect(world.delete(semaphore, .semaphore) == 0)
        let result = Int32(truncatingIfNeeded: message(queue).message?.third ?? 0)
        // It may not have come to wait yet.
        #expect(result == TaskStatus.deleted || result == TaskStatus.badID)
    }

    @Test func semaphoresRegionsAndEvents() throws {
        #expect(world.makeSemaphore(most: 1, count: 2) == nil)
        let semaphore = try #require(world.makeSemaphore(most: 2, count: 1))
        #expect(world.waitForSemaphore(semaphore, 0) == 0 && world.waitForSemaphore(semaphore, 0) == TaskStatus.timeout)
        #expect(world.signal(semaphore) == 0 && world.signal(semaphore) == 0 && world.signal(semaphore) == TaskStatus.insufficient)
        let region = world.make(.region)
        #expect(world.enter(region, 0) == 0 && world.enter(region, 0) == 0 && world.leave(region) == 0 && world.leave(region) == 0 && world.leave(region) == TaskStatus.insufficient)
        let event = world.make(.event)
        var flags: UInt32 = 0
        #expect(world.set(event, 5) == 0 && world.set(event, 2) == 0 && world.waitForEvent(event, 0) { flags = $0 } == 0 && flags == 7)
        #expect(world.waitForEvent(event, 0) { _ in } == TaskStatus.timeout)
    }

    @Test func notificationsAndTimers() throws {
        let queue = world.make(.queue), notification = world.make(.notification), timer = world.make(.timer)
        #expect(world.attach(queue, to: notification, TaskMessage(1, 2, 3)) == 0 && world.attach(timer, to: notification, TaskMessage(0, 0, 0)) == TaskStatus.badID)
        #expect(world.cause(notification) == 0 && message(queue).message == TaskMessage(1, 2, 3))
        #expect(world.change(notification, kind: 4, TaskMessage(4, 5, 6)) == 0 && world.change(notification, kind: 9, TaskMessage(0, 0, 0)) == TaskStatus.badID)
        #expect(world.setTarget(notification, of: timer, TaskMessage(0, 0, 0)) == 0)
        // For a duration, and kept.
        var duration: Int32 = 5
        #expect(world.arm(timer, &duration, options: 5) == 0 && message(queue) == (0, TaskMessage(4, 5, 6)))
        // Taken back before it is due.
        duration = 60_000
        var left: UInt64 = 0
        #expect(world.arm(timer, &duration, options: 5) == 0 && world.cancel(timer) { left = $0 } == 0)
        #expect(MachineClock.rate.nanoseconds(ticks: left) > 50_000_000_000)
        // One that isn't kept goes when it is due.
        duration = -100
        #expect(world.arm(timer, &duration, options: 4) == 0 && message(queue).result == 0)
        #expect(world.delete(timer, .timer) == TaskStatus.badID)
    }

    @Test func eachTasksValues() {
        let index = world.makeStorageIndex(), queue = world.make(.queue)
        #expect(world.store(5, at: index) == 0 && world.stored(at: index) == 5)
        #expect(world.start({ Int32(TaskWorld.shared.stored(at: UInt(bitPattern: $0))) + 1 }, UnsafeMutableRawPointer(bitPattern: index), stackSize: 0, queue: queue, words: (0, 0), { _ in }) == 0)
        #expect(message(queue).message?.third == 1)
        #expect(world.removeStorageIndex(index) == 0 && world.removeStorageIndex(index) == TaskStatus.insufficient && world.store(1, at: index) == TaskStatus.insufficient && world.stored(at: index) == 0)
    }

    @Test func memory() throws {
        let block = try #require(TaskMemory.allocate(100, alignment: 12, isClear: true))
        #expect(UInt(bitPattern: block) % 4096 == 0 && TaskMemory.size(block) >= 100 && block.load(fromByteOffset: 99, as: UInt8.self) == 0)
        block.storeBytes(of: 7, as: UInt8.self)
        TaskMemory.copy(block, to: block + 1, 50)
        #expect(block.load(fromByteOffset: 1, as: UInt8.self) == 7)
        TaskMemory.clear(block, 2)
        #expect(block.load(as: UInt16.self) == 0 && TaskMemory.size(nil) == 0)
        TaskMemory.free(block)
    }

    @Test func waitingForATime() {
        let start = MachineClock.nanoseconds
        MachineClock.wait(until: MachineClock.ticks + MachineClock.rate.ticks(nanoseconds: 5_000_000))
        #expect(MachineClock.nanoseconds - start >= 4_999_000)
        MachineClock.wait(until: 0)
    }
}
