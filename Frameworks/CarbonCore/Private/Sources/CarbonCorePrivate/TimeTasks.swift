// The Time Manager: a program's TMTask records, each with a task of
// Graphite's, which calls the record's function on a thread that isn't the
// program's main one.
import GraphiteTasks
import Synchronization

public final class TimeTasks: Sendable {

    public typealias Procedure = @convention(c) (UnsafeMutableRawPointer?) -> Void

    /// The program's.
    public static let shared = TimeTasks()

    /// A TMTask, which is packed: the next in a queue, its kind, the function and the count.
    private struct Record {
        static let isActive: UInt16 = 0x8000
        private static let word = MemoryLayout<UInt>.size
        let start: UnsafeMutableRawPointer

        var type: UInt16 {
            get { start.loadUnaligned(fromByteOffset: Self.word, as: UInt16.self) }
            nonmutating set { start.storeBytes(of: newValue, toByteOffset: Self.word, as: UInt16.self) }
        }
        var procedure: Procedure? {
            start.loadUnaligned(fromByteOffset: Self.word + 2, as: UnsafeRawPointer?.self).map { unsafeBitCast($0, to: Procedure.self) }
        }
        nonmutating func setCount(_ count: Int) { start.storeBytes(of: count, toByteOffset: 2 * Self.word + 2, as: Int.self) }
    }

    /// The tasks by the addresses of their records.
    private let tasks = Mutex<[UInt: TimeManagerTask]>([:])

    init() {}

    /// Makes a record ready to be primed. An extended one that is primed again by its own function counts from when it was due.
    public func install(_ element: UnsafeMutableRawPointer, isExtended: Bool) {
        let address = UInt(bitPattern: element)
        let task = TimeManagerTask(extended: isExtended) { _ in
            let record = Record(start: UnsafeMutableRawPointer(bitPattern: address)!)
            record.type &= ~Record.isActive
            record.procedure?(record.start)
        }
        task.install()
        tasks.withLock { $0.updateValue(task, forKey: address) }?.remove()
        Record(start: element).type &= ~Record.isActive
    }

    /// Has a record's function called once after some milliseconds, or microseconds for a count below 0. One that is primed keeps its time.
    public func prime(_ element: UnsafeMutableRawPointer, _ count: Int) {
        let address = UInt(bitPattern: element)
        if tasks.withLock({ $0[address] }) == nil { install(element, isExtended: false) }
        guard let task = tasks.withLock({ $0[address] }), !task.isPrimed else { return }
        let record = Record(start: element)
        record.setCount(count)
        record.type |= Record.isActive
        task.prime(Int32(clamping: count))
    }

    /// Takes a record back. Its count is then the time that was left, in microseconds below 0, or in milliseconds when those are too many.
    public func remove(_ element: UnsafeMutableRawPointer) {
        let left = tasks.withLock { $0.removeValue(forKey: UInt(bitPattern: element)) }?.remove() ?? 0
        let record = Record(start: element)
        record.setCount(Int(left))
        record.type &= ~Record.isActive
    }
}
