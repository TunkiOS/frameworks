import Dispatch
import Foundation

/// Where work is done.
public enum WorkPlace: Sendable {
    /// Where the caller is, who also waits for a delay.
    case here
    /// On the main thread, at once if the caller is on it.
    case main
    case queue(DispatchQueue)
    case operations(OperationQueue)

    public func run(_ work: @escaping () -> Void) {
        // It is done once, in one of these places.
        nonisolated(unsafe) let work = work
        switch self {
        case .here: work()
        case .main: if Thread.isMainThread { work() } else { DispatchQueue.main.async { work() } }
        case .queue(let queue): queue.async { work() }
        case .operations(let queue): queue.addOperation { work() }
        }
    }
    public func run(after seconds: Double, _ work: @escaping () -> Void) {
        nonisolated(unsafe) let work = work
        switch self {
        case .here:
            Thread.sleep(forTimeInterval: seconds)
            work()
        case .main: DispatchQueue.main.asyncAfter(deadline: .now() + seconds) { work() }
        case .queue(let queue): queue.asyncAfter(deadline: .now() + seconds) { work() }
        case .operations: DispatchQueue.global().asyncAfter(deadline: .now() + seconds) { run(work) }
        }
    }
}
