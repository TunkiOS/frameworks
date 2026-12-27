// An operation on an item that goes on beside the program: how far it is, who
// is told, and how it is stopped.
import GraphiteCore
import GraphiteFiles
import Synchronization

/// What a program hears of an operation.
public struct ItemOperationReport: Equatable, Sendable {

    /// What an operation is doing.
    public enum Stage: UInt32, Sendable {
        case undefined, preflighting, running, complete
    }

    public var stage = Stage.undefined
    public var error: Int32 = 0
    /// The path of the item it is about.
    public var item: String?
    public var total = TransferSize()
    public var done = TransferSize()
    /// The items that the program named itself: there is one.
    public var visibleItemsDone = 0
    public var bytesPerSecond: Int64 = 0

    public init() {}

    /// The numbers of the status dictionary, by their keys.
    public var numbers: [(key: String, value: Int64)] {
        guard stage != .undefined else { return [] }
        var numbers: [(key: String, value: Int64)] = [
            ("kFSOperationTotalBytesKey", total.bytes), ("kFSOperationTotalObjectsKey", Int64(total.items)), ("kFSOperationTotalUserVisibleObjectsKey", 1),
            ("kFSOperationUserVisibleObjectsDoneKey", Int64(visibleItemsDone)), ("kFSOperationUserVisibleObjectsRemainingKey", Int64(1 - visibleItemsDone)),
        ]
        guard stage != .preflighting else { return numbers }
        numbers += [
            ("kFSOperationBytesDoneKey", done.bytes), ("kFSOperationBytesRemainingKey", max(0, total.bytes - done.bytes)),
            ("kFSOperationObjectsDoneKey", Int64(done.items)), ("kFSOperationObjectsRemainingKey", Int64(max(0, total.items - done.items))),
        ]
        if error == 0 { numbers.append(("kFSOperationThroughput", bytesPerSecond)) }
        return numbers
    }
}

/// One copy or move, which can be started once.
public final class ItemOperation: Sendable {

    private struct State {
        var report = ItemOperationReport()
        var isCancelled = false
        var hasStarted = false
    }

    private let state = Mutex(State())
    private let operations: ItemOperations

    public init(_ operations: ItemOperations = .shared) { self.operations = operations }

    /// How far it is.
    public var report: ItemOperationReport { state.withLock { $0.report } }

    /// Stops it, at the next piece it would copy.
    public func cancel() { state.withLock { $0.isCancelled = true } }

    /// Takes the operation for one copy or move: false if it had one.
    public func claim() -> Bool {
        state.withLock { state in
            defer { state.hasStarted = true }
            return !state.hasStarted
        }
    }

    /// Does the work on a thread of its own. False if there can be none.
    public func start(
        _ action: ItemAction, _ path: String, into folder: String?, named name: [UInt16]?, options: TransferOptions, interval: Double,
        report: @escaping @Sendable (ItemOperationReport) -> Void
    ) -> Bool {
        SystemThread.start { [self] in run(action, path, into: folder, named: name, options: options, interval: interval, report: report) } != nil
    }

    /// Does the work, and tells of each stage, and of the progress in between
    /// once in an interval of seconds, or with each item for no interval.
    func run(
        _ action: ItemAction, _ path: String, into folder: String?, named name: [UInt16]?, options: TransferOptions, interval: Double,
        clock: () -> UInt64 = { MachineClock.nanoseconds }, report: (ItemOperationReport) -> Void
    ) {
        func tell(_ change: (inout ItemOperationReport) -> Void) {
            report(state.withLock { state in
                change(&state.report)
                return state.report
            })
        }
        func finish(_ error: MacError) {
            tell {
                $0.stage = .complete
                $0.error = error.code
                $0.item = path
            }
        }
        let total: TransferSize
        do {
            total = try operations.files.files.transferSize(at: path)
        } catch {
            return finish(error)
        }
        tell {
            $0.stage = .preflighting
            $0.item = path
            $0.total = total
        }
        guard !state.withLock({ $0.isCancelled }) else { return finish(.userCanceled) }
        tell { $0.stage = .running }
        let start = clock(), step = interval.isFinite && interval > 0 ? UInt64(min(interval, 1e9) * 1e9) : 0
        var last = start, told = TransferSize()
        do {
            let target = try operations.perform(action, path, into: folder, named: name, options: options) { done in
                let now = clock()
                if step > 0 ? now - last >= step : done.items > told.items, done != told, done.items < total.items {
                    (last, told) = (now, done)
                    tell {
                        $0.done = done
                        $0.bytesPerSecond = Self.rate(done.bytes, now - start)
                    }
                }
                return !state.withLock { $0.isCancelled }
            }
            let time = clock() - start
            tell {
                $0.stage = .complete
                $0.item = target
                $0.done = total
                $0.visibleItemsDone = 1
                $0.bytesPerSecond = Self.rate(total.bytes, time)
            }
        } catch {
            finish(error)
        }
    }

    private static func rate(_ bytes: Int64, _ nanoseconds: UInt64) -> Int64 {
        nanoseconds == 0 ? 0 : Int64(min(Double(bytes) * 1e9 / Double(nanoseconds), 9e18))
    }
}
