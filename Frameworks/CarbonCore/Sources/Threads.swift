// The Thread Manager. Each cooperative thread is a thread of the system's that waits until it is its turn, so
// each has a stack of its own and only one of them runs at a time. CarbonCorePrivate says whose turn it is.
//
// The program's main thread is the first cooperative thread. Threads made in other ways aren't among them, and
// can't yield.
import CarbonCorePrivate
import Darwin

private typealias EntryProc = @convention(c) (UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?
private typealias SwitchProc = @convention(c) (UInt, UnsafeMutableRawPointer?) -> Void
private typealias DebuggerProc = @convention(c) (UInt) -> Void
private typealias SchedulerProc = @convention(c) (UnsafeMutableRawPointer?) -> UInt

private let currentThread: UInt = 1, applicationThread: UInt = 2

/// How large a thread's stack is when a program doesn't say. Observed on macOS 27.0; pinned by TestThreads.
private let defaultStackSize = 524_288

/// The program's main thread, which is the first of its threads.
private func mainThread() -> pthread_t {
    guard pthread_main_np() == 0 else { return pthread_self() }
    var list: thread_act_array_t?
    var count: mach_msg_type_number_t = 0
    guard task_threads(mach_task_self_, &list, &count) == KERN_SUCCESS, let list else { return pthread_self() }
    let main = count > 0 ? pthread_from_mach_thread_np(list[0]) : nil
    for index in 0..<Int(count) { mach_port_deallocate(mach_task_self_, list[index]) }
    vm_deallocate(mach_task_self_, vm_address_t(UInt(bitPattern: list)), vm_size_t(Int(count) * MemoryLayout<thread_act_t>.stride))
    return main ?? pthread_self()
}

private struct Callback {
    var proc: SwitchProc
    var parameter: UnsafeMutableRawPointer?

    init?(_ proc: UnsafeRawPointer?, _ parameter: UnsafeMutableRawPointer?) {
        guard let proc else { return nil }
        self.proc = unsafeBitCast(proc, to: SwitchProc.self)
        self.parameter = parameter
    }
}

private final class CooperativeThread {
    var id: UInt = 0
    let entry: EntryProc?
    let parameter: UnsafeMutableRawPointer?
    let result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?
    let turn = UnsafeMutablePointer<pthread_cond_t>.allocate(capacity: 1)
    var isDisposed = false
    var switchedIn: Callback?
    var switchedOut: Callback?
    var terminator: Callback?

    init(entry: EntryProc?, parameter: UnsafeMutableRawPointer?, result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) {
        self.entry = entry
        self.parameter = parameter
        self.result = result
        pthread_cond_init(turn, nil)
    }

    deinit {
        pthread_cond_destroy(turn)
        turn.deallocate()
    }
}

/// The threads and whose turn it is. Everything here is reached with `lock` held.
private final class ThreadFamily: @unchecked Sendable {
    static let shared = ThreadFamily()

    let lock = UnsafeMutablePointer<pthread_mutex_t>.allocate(capacity: 1)
    var threads: [UInt: CooperativeThread] = [:]
    var schedule: CooperativeSchedule
    let first: UInt
    var scheduler: SchedulerProc?
    var debuggerNew: DebuggerProc?
    var debuggerDispose: DebuggerProc?

    private init() {
        pthread_mutex_init(lock, nil)
        first = UInt(bitPattern: mainThread())
        schedule = CooperativeSchedule(first: first)
        let main = CooperativeThread(entry: nil, parameter: nil, result: nil)
        main.id = first
        threads[first] = main
    }

    /// The thread an ID names: 1 is the caller and 2 the program's first.
    func thread(_ id: UInt) -> CooperativeThread? {
        switch id {
        case currentThread: threads[UInt(bitPattern: pthread_self())]
        case applicationThread: threads[first]
        default: threads[id]
        }
    }

    /// Whether the caller is the cooperative thread whose turn it is.
    var isMyTurn: Bool { schedule.current == UInt(bitPattern: pthread_self()) }

    /// Runs a program's function without the lock.
    func unlocked<Result>(_ body: () -> Result) -> Result {
        pthread_mutex_unlock(lock)
        defer { pthread_mutex_lock(lock) }
        return body()
    }

    /// Asks the program's scheduler, if there is one, which thread to run; 0 leaves it to us.
    func suggestion(_ suggested: UInt) -> UInt {
        guard let scheduler else { return suggested }
        // A SchedulerInfoRec is packed: its size, the current thread, the suggested one, and one interrupted.
        let size = 28
        let record = UnsafeMutableRawPointer.allocate(byteCount: size, alignment: 8)
        defer { record.deallocate() }
        record.storeBytes(of: UInt32(size), as: UInt32.self)
        record.storeBytes(of: schedule.current, toByteOffset: 4, as: UInt.self)
        record.storeBytes(of: suggested, toByteOffset: 12, as: UInt.self)
        record.storeBytes(of: 0, toByteOffset: 20, as: UInt.self)
        let chosen = unlocked { scheduler(record) }
        guard chosen != 0 else { return suggested }
        return thread(chosen)?.id ?? chosen
    }

    /// Gives the turn to another thread, and waits for it to come back.
    func run(_ next: UInt, leavingStopped: Bool = false) {
        guard let me = threads[schedule.current], let other = threads[next] else { return }
        if next == me.id {
            schedule.run(next)
            return
        }
        if let callback = me.switchedOut { unlocked { callback.proc(me.id, callback.parameter) } }
        schedule.run(next, leavingStopped: leavingStopped)
        pthread_cond_signal(other.turn)
        wait(me)
    }

    /// Waits for a thread's turn. If the thread is disposed of meanwhile it ends here.
    func wait(_ me: CooperativeThread) {
        while schedule.current != me.id && !me.isDisposed { pthread_cond_wait(me.turn, lock) }
        if me.isDisposed {
            pthread_mutex_unlock(lock)
            pthread_exit(nil)
        }
        if let callback = me.switchedIn { unlocked { callback.proc(me.id, callback.parameter) } }
    }

    /// Ends a thread with a result. The caller goes on, unless it is that thread: then `finishTurn` comes next.
    func end(_ thread: CooperativeThread, result: UnsafeMutableRawPointer?) {
        if let callback = thread.terminator { unlocked { callback.proc(thread.id, callback.parameter) } }
        if let debuggerDispose { unlocked { debuggerDispose(thread.id) } }
        thread.result?.pointee = result
    }

    /// Gives away the turn of a thread that has ended.
    func finishTurn(_ thread: CooperativeThread) {
        let place = schedule.order(of: thread.id)
        let suggested = suggestion(0)
        schedule.remove(thread.id)
        threads[thread.id] = nil
        // The first thread can't end, so there is one to run unless the program stopped it; then it runs anyway.
        let next = schedule.next(after: place, suggested: suggested) ?? first
        schedule.run(next)
        if let other = threads[next] { pthread_cond_signal(other.turn) }
    }
}

private func family(_ body: (ThreadFamily) -> Int16) -> Int16 {
    let family = ThreadFamily.shared
    pthread_mutex_lock(family.lock)
    defer { pthread_mutex_unlock(family.lock) }
    return body(family)
}

/// Does something with a thread, or gives threadNotFoundErr.
private func with(_ id: UInt, _ body: (ThreadFamily, CooperativeThread) -> Int16) -> Int16 {
    family { family in family.thread(id).map { body(family, $0) } ?? ThreadStatus.notFound }
}

// MARK: - Making and ending threads

/// Makes a cooperative thread, which runs when it is its turn; preemptive ones can't be made. `threadResult` gets
/// what it ends with.
@_cdecl("NewThread")
public func NewThread(_ threadStyle: UInt32, _ threadEntry: UnsafeRawPointer?, _ threadParam: UnsafeMutableRawPointer?, _ stackSize: Int, _ options: UInt32, _ threadResult: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ threadMade: UnsafeMutablePointer<UInt>?) -> Int16 {
    guard threadStyle & 2 == 0, let threadEntry else { return MemoryStatus.parameter }
    let thread = CooperativeThread(entry: unsafeBitCast(threadEntry, to: EntryProc.self), parameter: threadParam, result: threadResult)
    return family { family in
        var attributes = pthread_attr_t()
        pthread_attr_init(&attributes)
        defer { pthread_attr_destroy(&attributes) }
        pthread_attr_setdetachstate(&attributes, PTHREAD_CREATE_DETACHED)
        let page = Int(getpagesize())
        let size = max(stackSize > 0 ? stackSize : defaultStackSize, 65536)
        pthread_attr_setstacksize(&attributes, (size + page - 1) / page * page)
        let own = Unmanaged.passRetained(thread)
        var made: pthread_t?
        let status = pthread_create(&made, &attributes, { argument in
            runThread(Unmanaged<CooperativeThread>.fromOpaque(argument).takeRetainedValue())
            return nil
        }, own.toOpaque())
        guard status == 0, let made else {
            own.release()
            return ThreadStatus.tooMany
        }
        thread.id = UInt(bitPattern: made)
        family.threads[thread.id] = thread
        let suspended: UInt32 = 1
        family.schedule.add(thread.id, stopped: options & suspended != 0)
        threadMade?.pointee = thread.id
        if let notify = family.debuggerNew { family.unlocked { notify(thread.id) } }
        return 0
    }
}

/// A cooperative thread from its first turn to its end.
private func runThread(_ thread: CooperativeThread) {
    let family = ThreadFamily.shared
    pthread_mutex_lock(family.lock)
    family.wait(thread)
    let result = family.unlocked { thread.entry?(thread.parameter) }
    family.end(thread, result: result)
    family.finishTurn(thread)
    pthread_mutex_unlock(family.lock)
}

/// Ends a thread with a result. A thread that ends itself doesn't come back; the program's first can't be ended.
@_cdecl("DisposeThread")
public func DisposeThread(_ threadToDump: UInt, _ threadResult: UnsafeMutableRawPointer?, _ recycleThread: UInt8) -> Int16 {
    with(threadToDump) { family, thread in
        guard thread.id != family.first else { return ThreadStatus.badProtocol }
        family.end(thread, result: threadResult)
        if thread.id == family.schedule.current {
            family.finishTurn(thread)
            pthread_mutex_unlock(family.lock)
            pthread_exit(nil)
        }
        family.schedule.remove(thread.id)
        family.threads[thread.id] = nil
        thread.isDisposed = true
        pthread_cond_signal(thread.turn)
        return 0
    }
}

/// Makes threads ahead of time, which gains nothing here: they are made when they are asked for.
@_cdecl("CreateThreadPool")
public func CreateThreadPool(_ threadStyle: UInt32, _ numToCreate: Int16, _ stackSize: Int) -> Int16 { threadStyle & 2 == 0 ? 0 : MemoryStatus.parameter }

// MARK: - What is known of threads

/// The calling thread's ID.
@_cdecl("GetCurrentThread")
public func GetCurrentThread(_ currentThreadID: UnsafeMutablePointer<UInt>?) -> Int16 {
    currentThreadID?.pointee = UInt(bitPattern: pthread_self())
    return 0
}

/// How large a thread's stack is unless its maker says.
@_cdecl("GetDefaultThreadStackSize")
public func GetDefaultThreadStackSize(_ threadStyle: UInt32, _ stackSize: UnsafeMutablePointer<Int>?) -> Int16 {
    stackSize?.pointee = defaultStackSize
    return 0
}

/// How much of a thread's stack is left.
@_cdecl("ThreadCurrentStackSpace")
public func ThreadCurrentStackSpace(_ thread: UInt, _ freeStack: UnsafeMutablePointer<UInt>?) -> Int16 {
    with(thread) { _, found in
        guard let own = pthread_t(bitPattern: found.id) else { return ThreadStatus.notFound }
        var free = pthread_get_stacksize_np(own)
        if pthread_equal(own, pthread_self()) != 0 {
            let bottom = UInt(bitPattern: pthread_get_stackaddr_np(own)) - UInt(free)
            free = withUnsafePointer(to: &free) { Int(UInt(bitPattern: $0) - bottom) }
        }
        freeStack?.pointee = UInt(max(free, 0))
        return 0
    }
}

/// Whether a thread is ready (0), stopped (1) or running (2).
@_cdecl("GetThreadState")
public func GetThreadState(_ threadToGet: UInt, _ threadState: UnsafeMutablePointer<UInt16>?) -> Int16 {
    with(threadToGet) { family, thread in
        threadState?.pointee = (family.schedule.phase(of: thread.id) ?? .stopped).rawValue
        return 0
    }
}

/// What stands for the program's threads as a whole, for calls made where they can't be told from others.
@_cdecl("GetThreadCurrentTaskRef")
public func GetThreadCurrentTaskRef(_ threadTRef: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    threadTRef?.pointee = Unmanaged.passUnretained(ThreadFamily.shared).toOpaque()
    return 0
}

/// GetThreadState, of a thread among those a reference stands for.
@_cdecl("GetThreadStateGivenTaskRef")
public func GetThreadStateGivenTaskRef(_ threadTRef: UnsafeMutableRawPointer?, _ threadToGet: UInt, _ threadState: UnsafeMutablePointer<UInt16>?) -> Int16 {
    GetThreadState(threadToGet, threadState)
}

// MARK: - Taking turns

private func yield(_ suggested: UInt) -> Int16 {
    family { family in
        guard family.isMyTurn, family.schedule.criticalDepth == 0 else { return ThreadStatus.badProtocol }
        var target: UInt = 0
        if suggested != 0 {
            guard let thread = family.thread(suggested) else { return ThreadStatus.notFound }
            target = thread.id
        }
        let chosen = family.suggestion(target)
        // QUIRK: yielding to a thread that isn't ready is no error, and the caller goes on. Observed on macOS 27.0;
        // pinned by TestThreads.
        if chosen != 0, family.schedule.phase(of: chosen) != .ready { return 0 }
        if let next = family.schedule.next(suggested: chosen) { family.run(next) }
        return 0
    }
}

/// Lets the other threads that are ready run, each until it yields.
@_cdecl("YieldToAnyThread")
public func YieldToAnyThread() -> Int16 { yield(0) }

/// Lets a thread run now, if it is ready.
@_cdecl("YieldToThread")
public func YieldToThread(_ suggestedThread: UInt) -> Int16 { yield(suggestedThread) }

private func setState(_ family: ThreadFamily, _ thread: CooperativeThread, _ state: UInt16, _ suggested: UInt) -> Int16 {
    guard let phase = ThreadPhase(rawValue: state) else { return ThreadStatus.badProtocol }
    guard thread.id == family.schedule.current else {
        guard phase != .running else { return ThreadStatus.badProtocol }
        family.schedule.set(thread.id, stopped: phase == .stopped)
        return 0
    }
    guard phase != .running else { return 0 }
    guard family.isMyTurn, family.schedule.criticalDepth == 0 else { return ThreadStatus.badProtocol }
    let chosen = family.suggestion(family.thread(suggested)?.id ?? 0)
    if let next = family.schedule.next(suggested: chosen) {
        family.run(next, leavingStopped: phase == .stopped)
        return 0
    }
    // A thread that stops with none to take over would stop the program.
    return phase == .stopped ? ThreadStatus.badProtocol : 0
}

/// Makes a thread ready or stopped. For the running thread that lets another run: the suggested one, if it can.
@_cdecl("SetThreadState")
public func SetThreadState(_ threadToSet: UInt, _ newState: UInt16, _ suggestedThread: UInt) -> Int16 {
    with(threadToSet) { setState($0, $1, newState, suggestedThread) }
}

/// Leaves a critical section and makes a thread ready or stopped, with nothing between the two.
@_cdecl("SetThreadStateEndCritical")
public func SetThreadStateEndCritical(_ threadToSet: UInt, _ newState: UInt16, _ suggestedThread: UInt) -> Int16 {
    with(threadToSet) { family, thread in
        guard family.schedule.endCritical() else { return ThreadStatus.badProtocol }
        return setState(family, thread, newState, suggestedThread)
    }
}

/// Makes a stopped thread ready, from code that isn't one of the threads.
@_cdecl("SetThreadReadyGivenTaskRef")
public func SetThreadReadyGivenTaskRef(_ threadTRef: UnsafeMutableRawPointer?, _ threadToSet: UInt) -> Int16 {
    with(threadToSet) { family, thread in
        family.schedule.set(thread.id, stopped: false)
        return 0
    }
}

/// Begins a critical section, in which the thread can't yield.
@_cdecl("ThreadBeginCritical")
public func ThreadBeginCritical() -> Int16 {
    family { $0.schedule.beginCritical(); return 0 }
}

/// Ends a critical section.
@_cdecl("ThreadEndCritical")
public func ThreadEndCritical() -> Int16 { family { $0.schedule.endCritical() ? 0 : ThreadStatus.badProtocol } }

// MARK: - A program's own procedures

/// Sets the function that chooses the next thread; without one they go in turn.
@_cdecl("SetThreadScheduler")
public func SetThreadScheduler(_ threadScheduler: UnsafeRawPointer?) -> Int16 {
    family { $0.scheduler = threadScheduler.map { unsafeBitCast($0, to: SchedulerProc.self) }; return 0 }
}

/// Sets the function called whenever a thread is switched to, or away from.
@_cdecl("SetThreadSwitcher")
public func SetThreadSwitcher(_ thread: UInt, _ threadSwitcher: UnsafeRawPointer?, _ switchProcParam: UnsafeMutableRawPointer?, _ inOrOut: UInt8) -> Int16 {
    with(thread) { _, found in
        let callback = Callback(threadSwitcher, switchProcParam)
        if inOrOut != 0 { found.switchedIn = callback } else { found.switchedOut = callback }
        return 0
    }
}

/// Sets the function called when a thread ends.
@_cdecl("SetThreadTerminator")
public func SetThreadTerminator(_ thread: UInt, _ threadTerminator: UnsafeRawPointer?, _ terminationProcParam: UnsafeMutableRawPointer?) -> Int16 {
    with(thread) { _, found in
        found.terminator = Callback(threadTerminator, terminationProcParam)
        return 0
    }
}

/// Sets the functions a debugger is called through when threads come, go and are chosen.
@_cdecl("SetDebuggerNotificationProcs")
public func SetDebuggerNotificationProcs(_ notifyNewThread: UnsafeRawPointer?, _ notifyDisposeThread: UnsafeRawPointer?, _ notifyThreadScheduler: UnsafeRawPointer?) -> Int16 {
    family { family in
        family.debuggerNew = notifyNewThread.map { unsafeBitCast($0, to: DebuggerProc.self) }
        family.debuggerDispose = notifyDisposeThread.map { unsafeBitCast($0, to: DebuggerProc.self) }
        if let notifyThreadScheduler { family.scheduler = unsafeBitCast(notifyThreadScheduler, to: SchedulerProc.self) }
        return 0
    }
}
