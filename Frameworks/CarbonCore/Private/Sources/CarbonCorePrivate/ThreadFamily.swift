// The Thread Manager. Each cooperative thread is a thread of the system's that waits until it is its turn, so
// each has a stack of its own and only one of them runs at a time. CooperativeSchedule says whose turn it is.
//
// The program's main thread is the first cooperative thread. Threads made in other ways aren't among them, and
// can't yield.

/// The threads and whose turn it is. Everything private here is reached with `guardian` held.
public final class ThreadFamily: @unchecked Sendable {

    public typealias EntryProc = @convention(c) (UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?
    public typealias SwitchProc = @convention(c) (UInt, UnsafeMutableRawPointer?) -> Void
    public typealias DebuggerProc = @convention(c) (UInt) -> Void
    public typealias SchedulerProc = @convention(c) (UnsafeMutableRawPointer?) -> UInt

    /// The program's.
    public static let shared = ThreadFamily(first: SystemThread.main)

    /// How large a thread's stack is when a program doesn't say. Observed on macOS 27.0; pinned by TestThreads.
    public static let defaultStackSize = 524_288

    /// The numbers that stand for the caller and for the program's first thread.
    private static let currentThread: UInt = 1, applicationThread: UInt = 2
    /// The bits of the style of a thread that can be interrupted, and of the options of a new one.
    private static let preemptive: UInt32 = 2, suspended: UInt32 = 1, premade: UInt32 = 2

    private struct Callback {
        var proc: SwitchProc
        var parameter: UnsafeMutableRawPointer?

        init?(_ proc: SwitchProc?, _ parameter: UnsafeMutableRawPointer?) {
            guard let proc else { return nil }
            self.proc = proc
            self.parameter = parameter
        }
    }

    private final class CooperativeThread {
        var id: UInt = 0
        let entry: EntryProc?
        let parameter: UnsafeMutableRawPointer?
        let result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?
        let turn = SystemCondition()
        var isDisposed = false
        var switchedIn: Callback?
        var switchedOut: Callback?
        var terminator: Callback?

        init(entry: EntryProc?, parameter: UnsafeMutableRawPointer?, result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) {
            self.entry = entry
            self.parameter = parameter
            self.result = result
        }
    }

    private let guardian = SystemLock()
    private var threads: [UInt: CooperativeThread] = [:]
    private var schedule: CooperativeSchedule
    private let first: UInt
    private var scheduler: SchedulerProc?
    private var debuggerNew: DebuggerProc?
    private var debuggerDispose: DebuggerProc?
    /// The stack sizes of the threads that a program made ahead of time and hasn't used. They are only counted: each is
    /// made when it is asked for.
    private var pool: [Int] = []

    init(first: UInt) {
        self.first = first
        schedule = CooperativeSchedule(first: first)
        let main = CooperativeThread(entry: nil, parameter: nil, result: nil)
        main.id = first
        threads[first] = main
    }

    private func locked<Result>(_ body: () -> Result) -> Result {
        guardian.lock()
        defer { guardian.unlock() }
        return body()
    }

    /// Runs a program's function without the lock.
    private func unlocked<Result>(_ body: () -> Result) -> Result {
        guardian.unlock()
        defer { guardian.lock() }
        return body()
    }

    /// The thread an ID names: 1 is the caller and 2 the program's first.
    private func thread(_ id: UInt) -> CooperativeThread? {
        switch id {
        case Self.currentThread: threads[SystemThread.current]
        case Self.applicationThread: threads[first]
        default: threads[id]
        }
    }

    /// Does something with a thread, or gives threadNotFoundErr.
    private func with(_ id: UInt, _ body: (CooperativeThread) -> Int16) -> Int16 {
        locked { thread(id).map(body) ?? ThreadStatus.notFound }
    }

    /// Whether the caller is the cooperative thread whose turn it is.
    private var isMyTurn: Bool { schedule.current == SystemThread.current }

    /// Asks the program's scheduler, if there is one, which thread to run; 0 leaves it to us.
    private func suggestion(_ suggested: UInt) -> UInt {
        guard let scheduler else { return suggested }
        // A SchedulerInfoRec is packed: its size, the current thread, the suggested one, and one interrupted.
        let word = MemoryLayout<UInt>.size, size = 4 + 3 * word
        let record = UnsafeMutableRawPointer.allocate(byteCount: size, alignment: 8)
        defer { record.deallocate() }
        record.storeBytes(of: UInt32(size), as: UInt32.self)
        for (index, thread) in [schedule.current, suggested, 0].enumerated() { record.storeBytes(of: thread, toByteOffset: 4 + index * word, as: UInt.self) }
        let chosen = unlocked { scheduler(record) }
        guard chosen != 0 else { return suggested }
        return thread(chosen)?.id ?? chosen
    }

    /// Gives the turn to another thread, and waits for it to come back.
    private func run(_ next: UInt, leavingStopped: Bool = false) {
        guard let me = threads[schedule.current], let other = threads[next] else { return }
        if next == me.id {
            schedule.run(next)
            return
        }
        if let callback = me.switchedOut { unlocked { callback.proc(me.id, callback.parameter) } }
        schedule.run(next, leavingStopped: leavingStopped)
        other.turn.signal()
        wait(me)
    }

    /// Waits for a thread's turn. If the thread is disposed of meanwhile it ends here.
    private func wait(_ me: CooperativeThread) {
        while schedule.current != me.id && !me.isDisposed { me.turn.wait(guardian) }
        if me.isDisposed {
            guardian.unlock()
            SystemThread.end()
        }
        if let callback = me.switchedIn { unlocked { callback.proc(me.id, callback.parameter) } }
    }

    /// Ends a thread with a result. The caller goes on, unless it is that thread: then `finishTurn` comes next.
    private func end(_ thread: CooperativeThread, result: UnsafeMutableRawPointer?) {
        if let callback = thread.terminator { unlocked { callback.proc(thread.id, callback.parameter) } }
        if let debuggerDispose { unlocked { debuggerDispose(thread.id) } }
        thread.result?.pointee = result
    }

    /// Gives away the turn of a thread that has ended.
    private func finishTurn(_ thread: CooperativeThread) {
        let place = schedule.order(of: thread.id)
        let suggested = suggestion(0)
        schedule.remove(thread.id)
        threads[thread.id] = nil
        // The first thread can't end, so there is one to run unless the program stopped it; then it runs anyway.
        let next = schedule.next(after: place, suggested: suggested) ?? first
        schedule.run(next)
        threads[next]?.turn.signal()
    }

    // MARK: Making and ending threads

    /// Makes a cooperative thread, which runs when it is its turn; preemptive ones can't be made. `result` gets what it
    /// ends with.
    public func make(style: UInt32, _ entry: EntryProc?, _ parameter: UnsafeMutableRawPointer?, stackSize: Int, options: UInt32, result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?,
                     _ made: UnsafeMutablePointer<UInt>?) -> Int16 {
        made?.pointee = 0
        guard style & Self.preemptive == 0, let entry else { return -50 }
        let thread = CooperativeThread(entry: entry, parameter: parameter, result: result)
        return locked {
            let size = stackSize > 0 ? stackSize : Self.defaultStackSize
            // The new thread stops at the lock until it is in place.
            guard let id = SystemThread.start(stackSize: size, { self.live(thread) }) else { return ThreadStatus.tooMany }
            thread.id = id
            threads[id] = thread
            schedule.add(id, stopped: options & Self.suspended != 0)
            made?.pointee = id
            // QUIRK: with none made ahead of time a new thread is made, where the reference has an error. Observed on
            // macOS 27.0; pinned by ThreadFamilyTests.
            if options & Self.premade != 0, let place = fitting(size) { pool.remove(at: place) }
            if let notify = debuggerNew { unlocked { notify(id) } }
            return 0
        }
    }

    /// The place of the smallest thread made ahead of time with a stack of some size or more.
    private func fitting(_ size: Int) -> Int? { pool.indices.filter { pool[$0] >= size }.min { pool[$0] < pool[$1] } }

    /// A cooperative thread from its first turn to its end.
    private func live(_ thread: CooperativeThread) {
        guardian.lock()
        wait(thread)
        let result = unlocked { thread.entry?(thread.parameter) }
        end(thread, result: result)
        finishTurn(thread)
        guardian.unlock()
    }

    /// Ends a thread with a result. A thread that ends itself doesn't come back; the program's first can't be ended.
    public func dispose(_ id: UInt, result: UnsafeMutableRawPointer?, isRecycled: Bool) -> Int16 {
        guardian.lock()
        guard let thread = thread(id), thread.id != first else {
            defer { guardian.unlock() }
            return thread(id) == nil ? ThreadStatus.notFound : ThreadStatus.badProtocol
        }
        end(thread, result: result)
        if isRecycled { pool.append(Self.defaultStackSize) }
        guard thread.id != schedule.current else {
            finishTurn(thread)
            guardian.unlock()
            SystemThread.end()
        }
        schedule.remove(thread.id)
        threads[thread.id] = nil
        thread.isDisposed = true
        thread.turn.signal()
        guardian.unlock()
        return 0
    }

    /// Makes threads ahead of time.
    public func makePool(style: UInt32, count: Int16, stackSize: Int) -> Int16 {
        guard style & Self.preemptive == 0 else { return -50 }
        locked { pool += Array(repeating: stackSize > 0 ? stackSize : Self.defaultStackSize, count: max(0, Int(count))) }
        return 0
    }

    /// How many threads made ahead of time there are with a stack of some size or more.
    public func pooled(stackSize: Int = 0) -> Int16 { locked { Int16(clamping: pool.filter { $0 >= stackSize }.count) } }

    // MARK: What is known of threads

    /// The calling thread's ID.
    public var current: UInt { SystemThread.current }

    /// How much of a thread's stack is left.
    public func stackLeft(_ id: UInt, _ free: UnsafeMutablePointer<UInt>?) -> Int16 {
        with(id) { found in
            free?.pointee = UInt(SystemThread.stackLeft(found.id) ?? Self.defaultStackSize)
            return 0
        }
    }

    /// Whether a thread is ready, stopped or running.
    public func phase(of id: UInt, _ phase: UnsafeMutablePointer<UInt16>?) -> Int16 {
        with(id) { thread in
            phase?.pointee = (schedule.phase(of: thread.id) ?? .stopped).rawValue
            return 0
        }
    }

    // MARK: Taking turns

    /// Lets the other threads that are ready run, each until it yields, or for an ID that one alone.
    public func yield(to id: UInt = 0) -> Int16 {
        locked {
            guard isMyTurn, schedule.criticalDepth == 0 else { return ThreadStatus.badProtocol }
            var target: UInt = 0
            if id != 0 {
                guard let thread = thread(id) else { return ThreadStatus.notFound }
                target = thread.id
            }
            let chosen = suggestion(target)
            // QUIRK: yielding to a thread that isn't ready is no error, and the caller goes on. Observed on macOS 27.0;
            // pinned by TestThreads.
            if chosen != 0, schedule.phase(of: chosen) != .ready { return 0 }
            if let next = schedule.next(suggested: chosen) { run(next) }
            return 0
        }
    }

    private func set(_ thread: CooperativeThread, _ state: UInt16, _ suggested: UInt) -> Int16 {
        guard let phase = ThreadPhase(rawValue: state) else { return ThreadStatus.badProtocol }
        guard thread.id == schedule.current else {
            guard phase != .running else { return ThreadStatus.badProtocol }
            schedule.set(thread.id, stopped: phase == .stopped)
            return 0
        }
        guard phase != .running else { return 0 }
        guard isMyTurn, schedule.criticalDepth == 0 else { return ThreadStatus.badProtocol }
        let chosen = suggestion(self.thread(suggested)?.id ?? 0)
        if let next = schedule.next(suggested: chosen) {
            run(next, leavingStopped: phase == .stopped)
            return 0
        }
        // A thread that stops with none to take over would stop the program.
        return phase == .stopped ? ThreadStatus.badProtocol : 0
    }

    /// Makes a thread ready or stopped. For the running thread that lets another run: the suggested one, if it can.
    /// It can leave a critical section first, with nothing between the two.
    public func set(_ id: UInt, state: UInt16, suggested: UInt, endingCritical: Bool = false) -> Int16 {
        with(id) { thread in
            guard !endingCritical || schedule.endCritical() else { return ThreadStatus.badProtocol }
            return set(thread, state, suggested)
        }
    }

    /// Makes a stopped thread ready, from code that isn't one of the threads.
    public func makeReady(_ id: UInt) -> Int16 {
        with(id) { thread in
            schedule.set(thread.id, stopped: false)
            return 0
        }
    }

    /// Begins a critical section, in which the thread can't yield.
    public func beginCritical() -> Int16 {
        locked { schedule.beginCritical() }
        return 0
    }

    public func endCritical() -> Int16 { locked { schedule.endCritical() ? 0 : ThreadStatus.badProtocol } }

    // MARK: A program's own procedures

    /// Sets the function that chooses the next thread; without one they go in turn.
    public func setScheduler(_ scheduler: SchedulerProc?) -> Int16 {
        locked { self.scheduler = scheduler }
        return 0
    }

    /// Sets the function called whenever a thread is switched to, or away from.
    public func setSwitcher(_ id: UInt, _ proc: SwitchProc?, _ parameter: UnsafeMutableRawPointer?, isIn: Bool) -> Int16 {
        with(id) { thread in
            if isIn { thread.switchedIn = Callback(proc, parameter) } else { thread.switchedOut = Callback(proc, parameter) }
            return 0
        }
    }

    /// Sets the function called when a thread ends.
    public func setTerminator(_ id: UInt, _ proc: SwitchProc?, _ parameter: UnsafeMutableRawPointer?) -> Int16 {
        with(id) { thread in
            thread.terminator = Callback(proc, parameter)
            return 0
        }
    }

    /// Sets the functions a debugger is called through when threads come, go and are chosen.
    public func setDebugger(new: DebuggerProc?, dispose: DebuggerProc?, scheduler: SchedulerProc?) -> Int16 {
        locked {
            debuggerNew = new
            debuggerDispose = dispose
            if let scheduler { self.scheduler = scheduler }
        }
        return 0
    }
}
