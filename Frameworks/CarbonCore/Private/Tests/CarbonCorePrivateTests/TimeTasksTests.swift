import Foundation
import Synchronization
import Testing
@testable import CarbonCorePrivate

// The Time Manager's records, from the Time Manager Reference and from what
// macOS 27.0 answers.

private let fired = Mutex<[UInt: Int]>([:])

@Suite struct TimeTasksTests {

    /// A TMTask whose function counts its calls, and primes itself again for as many times as its last field says.
    private final class Record {
        private static let word = MemoryLayout<UInt>.size, reserved = 2 + 4 * word
        let start = UnsafeMutableRawPointer.allocate(byteCount: 48, alignment: 8)

        init(again: Int = 0) {
            start.initializeMemory(as: UInt8.self, repeating: 0, count: 48)
            let procedure: TimeTasks.Procedure = { record in
                let again = record!.loadUnaligned(fromByteOffset: Record.reserved, as: Int.self)
                record!.storeBytes(of: again - 1, toByteOffset: Record.reserved, as: Int.self)
                if again > 0 { TimeTasks.shared.prime(record!, 1) }
                fired.withLock { $0[UInt(bitPattern: record), default: 0] += 1 }
            }
            start.storeBytes(of: unsafeBitCast(procedure, to: UInt.self), toByteOffset: Self.word + 2, as: UInt.self)
            start.storeBytes(of: again, toByteOffset: Self.reserved, as: Int.self)
            fired.withLock { $0[UInt(bitPattern: start)] = 0 }
        }

        var isActive: Bool { start.loadUnaligned(fromByteOffset: Self.word, as: UInt16.self) & 0x8000 != 0 }
        var count: Int { start.loadUnaligned(fromByteOffset: 2 * Self.word + 2, as: Int.self) }
        var calls: Int { fired.withLock { $0[UInt(bitPattern: start)] ?? 0 } }

        /// The calls after as long as those that are waited for take.
        func calls(waitingFor wanted: Int) -> Int {
            for _ in 0..<500 where calls < wanted { Thread.sleep(forTimeInterval: 0.01) }
            return calls
        }
    }

    @Test func priming() {
        let tasks = TimeTasks.shared, record = Record()
        tasks.install(record.start, isExtended: false)
        #expect(!record.isActive)
        tasks.prime(record.start, 20)
        #expect(record.isActive)
        // Doesn't put it off.
        tasks.prime(record.start, 60_000)
        #expect(record.calls(waitingFor: 1) == 1 && !record.isActive)
        tasks.remove(record.start)
        #expect(record.count == 0)
    }

    @Test(arguments: [false, true]) func primingAgainFromTheFunction(isExtended: Bool) {
        let record = Record(again: 3)
        TimeTasks.shared.install(record.start, isExtended: isExtended)
        TimeTasks.shared.prime(record.start, -500)
        #expect(record.calls(waitingFor: 4) == 4)
        TimeTasks.shared.remove(record.start)
    }

    @Test func whatIsLeft() {
        let tasks = TimeTasks.shared, record = Record()
        tasks.install(record.start, isExtended: false)
        tasks.prime(record.start, 5000)
        tasks.remove(record.start)
        #expect(record.count < -4_000_000 && record.count >= -5_000_000 && !record.isActive && record.calls == 0)
        tasks.install(record.start, isExtended: false)
        tasks.prime(record.start, 3_000_000)
        tasks.remove(record.start)
        #expect(record.count > 2_990_000 && record.count <= 3_000_000)
    }
}
