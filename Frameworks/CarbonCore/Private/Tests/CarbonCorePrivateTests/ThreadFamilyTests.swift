import Testing
@testable import CarbonCorePrivate

// The Thread Manager's cooperative threads, from the Thread Manager
// Reference. Each test's own thread is the first of a family of its own.

/// What the threads of a test leave behind, at the address they are given.
private struct Trail {
    static let room = 16
    let start = UnsafeMutablePointer<UInt>.allocate(capacity: room)
    init() { start.initialize(repeating: 0, count: Self.room) }
    var raw: UnsafeMutableRawPointer { UnsafeMutableRawPointer(start) }
    /// The values that were left, in their order.
    var values: [UInt] { (0..<Int(start[0])).map { start[$0 + 1] } }
    static func add(_ value: UInt, to raw: UnsafeMutableRawPointer?) {
        let start = raw!.assumingMemoryBound(to: UInt.self)
        start[0] += 1
        start[Int(start[0])] = value
    }
}

/// The family of the test that runs, for its threads' functions.
nonisolated(unsafe) private var family: ThreadFamily!

@Suite(.serialized) struct ThreadFamilyTests {

    init() { family = ThreadFamily(first: SystemThread.current) }

    private func make(_ parameter: UnsafeMutableRawPointer?, options: UInt32 = 0, result: UnsafeMutablePointer<UnsafeMutableRawPointer?>? = nil, _ entry: @escaping ThreadFamily.EntryProc) -> UInt {
        var made: UInt = 0
        #expect(family.make(style: 1, entry, parameter, stackSize: 0, options: options, result: result, &made) == 0)
        return made
    }

    private func phase(_ thread: UInt) -> UInt16 {
        var phase: UInt16 = 9
        #expect(family.phase(of: thread, &phase) == 0)
        return phase
    }

    @Test func takingTurns() {
        let trail = Trail(), result = UnsafeMutablePointer<UnsafeMutableRawPointer?>.allocate(capacity: 1)
        result.initialize(to: nil)
        let first = make(trail.raw, result: result) { trail in
            Trail.add(1, to: trail)
            _ = family.yield()
            Trail.add(3, to: trail)
            return trail
        }
        _ = make(trail.raw) { trail in
            Trail.add(2, to: trail)
            return nil
        }
        #expect(trail.values.isEmpty && phase(first) == 0 && phase(1) == 2)
        #expect(family.yield() == 0 && trail.values == [1, 2] && result.pointee == nil)
        #expect(family.yield() == 0 && trail.values == [1, 2, 3] && result.pointee == trail.raw)
        var gone: UInt16 = 0
        #expect(family.phase(of: first, &gone) == -618)
        #expect(family.yield() == 0)
    }

    @Test func stoppedThreads() {
        let trail = Trail()
        let thread = make(trail.raw, options: 1) { trail in
            Trail.add(1, to: trail)
            #expect(family.set(1, state: 1, suggested: 0) == 0)
            Trail.add(2, to: trail)
            return nil
        }
        #expect(phase(thread) == 1 && family.yield(to: thread) == 0 && trail.values.isEmpty)
        #expect(family.makeReady(thread) == 0 && family.yield(to: thread) == 0 && trail.values == [1] && phase(thread) == 1)
        #expect(family.set(thread, state: 0, suggested: 0) == 0 && family.yield() == 0 && trail.values == [1, 2])
        // The last one that is ready can't stop, and none can be made to run.
        #expect(family.set(1, state: 1, suggested: 0) == -619 && family.set(thread, state: 0, suggested: 0) == -618)
    }

    @Test func disposingOfThreads() {
        let trail = Trail(), result = UnsafeMutablePointer<UnsafeMutableRawPointer?>.allocate(capacity: 1)
        result.initialize(to: nil)
        let waiting = make(trail.raw, result: result) { _ in nil }
        #expect(family.setTerminator(waiting, { thread, trail in Trail.add(7, to: trail) }, trail.raw) == 0)
        #expect(family.dispose(waiting, result: trail.raw, isRecycled: false) == 0 && result.pointee == trail.raw && trail.values == [7])
        #expect(family.dispose(waiting, result: nil, isRecycled: false) == -618 && family.dispose(2, result: nil, isRecycled: false) == -619)
        // One that ends itself doesn't come back.
        _ = make(trail.raw) { trail in
            Trail.add(8, to: trail)
            _ = family.dispose(1, result: nil, isRecycled: false)
            Trail.add(9, to: trail)
            return nil
        }
        #expect(family.yield() == 0 && trail.values == [7, 8])
    }

    @Test func criticalSectionsAndSwitchers() {
        let trail = Trail()
        let thread = make(trail.raw) { trail in
            Trail.add(1, to: trail)
            return nil
        }
        #expect(family.setSwitcher(thread, { _, trail in Trail.add(5, to: trail) }, trail.raw, isIn: true) == 0)
        #expect(family.setSwitcher(1, { _, trail in Trail.add(6, to: trail) }, trail.raw, isIn: false) == 0)
        #expect(family.endCritical() == -619 && family.beginCritical() == 0 && family.yield() == -619 && trail.values.isEmpty)
        #expect(family.set(1, state: 0, suggested: thread, endingCritical: true) == 0 && trail.values == [6, 5, 1])
        #expect(family.endCritical() == -619)
    }

    @Test func aProgramsScheduler() {
        let trail = Trail()
        for value in 1...2 as ClosedRange<UInt> {
            _ = make(trail.raw + Int(value) * 4 * MemoryLayout<UInt>.size) { trail in
                Trail.add(1, to: trail)
                return nil
            }
        }
        // It is told of the running thread, and has the program go on.
        #expect(family.setScheduler { record in record!.loadUnaligned(as: UInt32.self) == 4 + 3 * MemoryLayout<UInt>.size ? record!.loadUnaligned(fromByteOffset: 4, as: UInt.self) : 0 } == 0)
        #expect(family.yield() == 0 && trail.start[4] == 0 && family.setScheduler(nil) == 0)
        #expect(family.yield() == 0 && trail.start[4] == 1)
    }

    @Test func threadsMadeAheadOfTime() {
        #expect(family.makePool(style: 2, count: 1, stackSize: 0) == -50 && family.makePool(style: 1, count: 2, stackSize: 600_000) == 0)
        #expect(family.pooled() == 2 && family.pooled(stackSize: 700_000) == 0)
        for left in [1, 0, 0] as [Int16] {
            _ = make(nil, options: 2) { _ in nil }
            #expect(family.pooled() == left)
        }
        #expect(family.yield() == 0)
        var made: UInt = 7
        #expect(family.make(style: 2, { _ in nil }, nil, stackSize: 0, options: 0, result: nil, &made) == -50 && made == 0)
        var free: UInt = 0
        #expect(family.stackLeft(1, &free) == 0 && free > 4096 && family.stackLeft(99, &free) == -618)
    }
}
