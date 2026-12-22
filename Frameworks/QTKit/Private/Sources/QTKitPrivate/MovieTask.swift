import Dispatch
import Foundation

/// Work that goes on by itself on another thread, and can be watched, waited for and
/// stopped from any. It runs once.
public final class MovieTask: @unchecked Sendable {
    public enum State: Equatable, Sendable {
        case ready
        /// Finding out what there is to do.
        case preparing
        case running
        case succeeded
        /// There was nothing to do.
        case notRequired
        case failed(MovieError)
        case cancelled
    }

    private let condition = NSCondition()
    private var storedState: State
    private var storedProgress = 0.0
    private var toldProgress = 0.0
    /// Whether the thread is at it. It still is for a moment after it is cancelled.
    private var isWorking = false
    /// Whether it is too late to cancel, as the file is taking its place.
    private var isCommitted = false
    private var watchers: [(Double) -> Void] = []
    private var enders: [(State) -> Void] = []
    private var work: ((MovieTask) throws -> State)?

    /// Work that gives the state it ends in, or throws why it failed. It asks `proceed` often.
    init(_ work: @escaping (MovieTask) throws -> State) {
        storedState = .ready
        self.work = work
    }

    private func locked<Result>(_ body: () -> Result) -> Result {
        condition.lock()
        defer { condition.unlock() }
        return body()
    }

    public var state: State { locked { storedState } }

    /// From 0 to 1. It never goes back.
    public var progress: Double { locked { storedProgress } }

    /// Whether it was started and hasn't stopped.
    public var isRunning: Bool { locked { isWorking } }

    /// Whether it is over, however it went. A cancelled one is once it has stopped.
    public var isOver: Bool { locked { isEnded } }

    private var isEnded: Bool {
        switch storedState {
        case .ready, .preparing, .running: false
        case .succeeded, .notRequired, .failed, .cancelled: !isWorking
        }
    }

    /// Calls a closure with each progress made, on the thread that works.
    public func whenProgressing(_ body: @escaping (Double) -> Void) { locked { watchers.append(body) } }

    /// Calls a closure once it is over: on the thread that worked, or at once if it is already.
    public func whenOver(_ body: @escaping (State) -> Void) {
        let ended: State? = locked {
            guard isEnded else { enders.append(body); return nil }
            return storedState
        }
        if let ended { body(ended) }
    }

    /// Starts it, unless it was started or cancelled before.
    public func start() {
        let work: ((MovieTask) throws -> State)? = locked {
            guard storedState == .ready else { return nil }
            (storedState, isWorking) = (.preparing, true)
            defer { self.work = nil }
            return self.work
        }
        guard let work else { return }
        DispatchQueue.global(qos: .userInitiated).async { [self] in
            let result: State
            do { result = try work(self) } catch { result = .failed(error as? MovieError ?? .unwritable) }
            finish(result)
        }
    }

    /// Stops it soon, or keeps it from starting. What is over stays as it is.
    public func cancel() {
        let wasReady: Bool = locked {
            guard !isCommitted else { return false }
            switch storedState {
            case .ready:
                storedState = .cancelled
                return true
            case .preparing, .running:
                storedState = .cancelled
                return false
            default: return false
            }
        }
        if wasReady { finish(.cancelled) }
    }

    /// Waits until it is over, and gives how it went. One that wasn't started isn't waited for.
    public func wait() -> State {
        locked {
            while isWorking { condition.wait() }
            return storedState
        }
    }

    // MARK: For the work

    /// Says that the work itself starts now, and whether it should.
    func begin() -> Bool {
        locked {
            guard storedState == .preparing else { return false }
            storedState = .running
            return true
        }
    }

    /// Says how much is done, and whether to go on. At 1 all of it is, and it can't be
    /// cancelled any more.
    func proceed(_ progress: Double) -> Bool {
        let told: [(Double) -> Void]? = locked {
            guard storedState != .cancelled else { return nil }
            isCommitted = progress >= 1
            storedProgress = max(storedProgress, min(progress, 1))
            // Each hundredth, so that being told costs little.
            guard storedProgress >= toldProgress + 0.01 || isCommitted else { return [] }
            toldProgress = storedProgress
            return watchers
        }
        guard let told else { return false }
        for watcher in told { watcher(toldProgress) }
        return true
    }

    private func finish(_ result: State) {
        let (state, told): (State, [(State) -> Void]) = locked {
            if storedState != .cancelled { storedState = result }
            isWorking = false
            condition.broadcast()
            defer { (watchers, enders, work) = ([], [], nil) }
            return (storedState, enders)
        }
        for ender in told { ender(state) }
    }
}
