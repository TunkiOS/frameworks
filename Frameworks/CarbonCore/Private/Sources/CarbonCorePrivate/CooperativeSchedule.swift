// The Thread Manager's rules: which of a program's cooperative threads runs next. One runs at a time, and goes on
// until it yields. This knows nothing of how a thread is really stopped and started.

/// What the Thread Manager's calls can come to.
public enum ThreadStatus {
    public static let tooMany: Int16 = -617
    public static let notFound: Int16 = -618
    public static let badProtocol: Int16 = -619
}

/// Whether a thread can run.
public enum ThreadPhase: UInt16, Sendable {
    case ready = 0
    case stopped = 1
    case running = 2
}

public struct CooperativeSchedule: Sendable {

    private var threads: [(id: UInt, phase: ThreadPhase)]
    /// The thread that runs.
    public private(set) var current: UInt
    /// How many critical sections the running thread is in; it can't yield in one.
    public private(set) var criticalDepth = 0

    /// A program starts with one thread, which runs.
    public init(first: UInt) {
        threads = [(first, .running)]
        current = first
    }

    private func place(_ id: UInt) -> Int? { threads.firstIndex { $0.id == id } }

    public func phase(of id: UInt) -> ThreadPhase? { place(id).map { threads[$0].phase } }

    /// Adds a thread behind the others.
    public mutating func add(_ id: UInt, stopped: Bool) { threads.append((id, stopped ? .stopped : .ready)) }

    /// Removes a thread. If it is the one that runs, another must be switched to.
    public mutating func remove(_ id: UInt) { threads.removeAll { $0.id == id } }

    /// Lets a thread that doesn't run be ready, or not.
    public mutating func set(_ id: UInt, stopped: Bool) {
        guard let place = place(id), id != current else { return }
        threads[place].phase = stopped ? .stopped : .ready
    }

    /// The thread that comes next: the one suggested if it is ready, or else the first ready one after a place in
    /// the order, going around. That place is the running thread's unless it is given.
    public func next(after start: Int? = nil, suggested: UInt = 0) -> UInt? {
        if suggested != 0, phase(of: suggested) == .ready { return suggested }
        guard !threads.isEmpty else { return nil }
        let start = start ?? place(current).map { $0 + 1 } ?? 0
        for step in 0..<threads.count {
            let thread = threads[(start + step) % threads.count]
            if thread.phase == .ready { return thread.id }
        }
        return nil
    }

    /// A thread's place in the order.
    public func order(of id: UInt) -> Int? { place(id) }

    /// Makes another thread the running one, and leaves the one before it ready or stopped.
    public mutating func run(_ id: UInt, leavingStopped: Bool = false) {
        if let place = place(current) { threads[place].phase = leavingStopped ? .stopped : .ready }
        if let place = place(id) { threads[place].phase = .running }
        current = id
    }

    public mutating func beginCritical() { criticalDepth += 1 }

    /// Leaves a critical section; false when the thread is in none.
    public mutating func endCritical() -> Bool {
        guard criticalDepth > 0 else { return false }
        criticalDepth -= 1
        return true
    }
}
