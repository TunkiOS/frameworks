// The Thread Manager's exports, over CarbonCorePrivate's ThreadFamily.
import CarbonCorePrivate

private var family: ThreadFamily { ThreadFamily.shared }

private func procedure<Proc>(_ pointer: UnsafeRawPointer?, as type: Proc.Type) -> Proc? { pointer.map { unsafeBitCast($0, to: type) } }

// MARK: - Making and ending threads

/// Makes a cooperative thread, which runs when it is its turn; preemptive ones can't be made. `threadResult` gets
/// what it ends with.
@_cdecl("NewThread")
public func NewThread(_ threadStyle: UInt32, _ threadEntry: UnsafeRawPointer?, _ threadParam: UnsafeMutableRawPointer?, _ stackSize: Int, _ options: UInt32, _ threadResult: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ threadMade: UnsafeMutablePointer<UInt>?) -> Int16 {
    family.make(style: threadStyle, procedure(threadEntry, as: ThreadFamily.EntryProc.self), threadParam, stackSize: stackSize, options: options, result: threadResult, threadMade)
}

/// Ends a thread with a result. A thread that ends itself doesn't come back; the program's first can't be ended.
@_cdecl("DisposeThread")
public func DisposeThread(_ threadToDump: UInt, _ threadResult: UnsafeMutableRawPointer?, _ recycleThread: UInt8) -> Int16 {
    family.dispose(threadToDump, result: threadResult, isRecycled: recycleThread != 0)
}

/// Makes threads ahead of time, which gains nothing here: they are made when they are asked for.
@_cdecl("CreateThreadPool")
public func CreateThreadPool(_ threadStyle: UInt32, _ numToCreate: Int16, _ stackSize: Int) -> Int16 { family.makePool(style: threadStyle, count: numToCreate, stackSize: stackSize) }

// MARK: - What is known of threads

/// The calling thread's ID.
@_cdecl("GetCurrentThread")
public func GetCurrentThread(_ currentThreadID: UnsafeMutablePointer<UInt>?) -> Int16 {
    currentThreadID?.pointee = family.current
    return 0
}

/// How large a thread's stack is unless its maker says.
@_cdecl("GetDefaultThreadStackSize")
public func GetDefaultThreadStackSize(_ threadStyle: UInt32, _ stackSize: UnsafeMutablePointer<Int>?) -> Int16 {
    stackSize?.pointee = ThreadFamily.defaultStackSize
    return 0
}

/// How much of a thread's stack is left.
@_cdecl("ThreadCurrentStackSpace")
public func ThreadCurrentStackSpace(_ thread: UInt, _ freeStack: UnsafeMutablePointer<UInt>?) -> Int16 { family.stackLeft(thread, freeStack) }

/// Whether a thread is ready (0), stopped (1) or running (2).
@_cdecl("GetThreadState")
public func GetThreadState(_ threadToGet: UInt, _ threadState: UnsafeMutablePointer<UInt16>?) -> Int16 { family.phase(of: threadToGet, threadState) }

/// What stands for the program's threads as a whole, for calls made where they can't be told from others.
@_cdecl("GetThreadCurrentTaskRef")
public func GetThreadCurrentTaskRef(_ threadTRef: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int16 {
    threadTRef?.pointee = Unmanaged.passUnretained(family).toOpaque()
    return 0
}

/// GetThreadState, of a thread among those a reference stands for.
@_cdecl("GetThreadStateGivenTaskRef")
public func GetThreadStateGivenTaskRef(_ threadTRef: UnsafeMutableRawPointer?, _ threadToGet: UInt, _ threadState: UnsafeMutablePointer<UInt16>?) -> Int16 {
    family.phase(of: threadToGet, threadState)
}

// MARK: - Taking turns

/// Lets the other threads that are ready run, each until it yields.
@_cdecl("YieldToAnyThread")
public func YieldToAnyThread() -> Int16 { family.yield() }

/// Lets a thread run now, if it is ready.
@_cdecl("YieldToThread")
public func YieldToThread(_ suggestedThread: UInt) -> Int16 { family.yield(to: suggestedThread) }

/// Makes a thread ready or stopped. For the running thread that lets another run: the suggested one, if it can.
@_cdecl("SetThreadState")
public func SetThreadState(_ threadToSet: UInt, _ newState: UInt16, _ suggestedThread: UInt) -> Int16 { family.set(threadToSet, state: newState, suggested: suggestedThread) }

/// Leaves a critical section and makes a thread ready or stopped, with nothing between the two.
@_cdecl("SetThreadStateEndCritical")
public func SetThreadStateEndCritical(_ threadToSet: UInt, _ newState: UInt16, _ suggestedThread: UInt) -> Int16 {
    family.set(threadToSet, state: newState, suggested: suggestedThread, endingCritical: true)
}

/// Makes a stopped thread ready, from code that isn't one of the threads.
@_cdecl("SetThreadReadyGivenTaskRef")
public func SetThreadReadyGivenTaskRef(_ threadTRef: UnsafeMutableRawPointer?, _ threadToSet: UInt) -> Int16 { family.makeReady(threadToSet) }

/// Begins a critical section, in which the thread can't yield.
@_cdecl("ThreadBeginCritical")
public func ThreadBeginCritical() -> Int16 { family.beginCritical() }

/// Ends a critical section.
@_cdecl("ThreadEndCritical")
public func ThreadEndCritical() -> Int16 { family.endCritical() }

// MARK: - A program's own procedures

/// Sets the function that chooses the next thread; without one they go in turn.
@_cdecl("SetThreadScheduler")
public func SetThreadScheduler(_ threadScheduler: UnsafeRawPointer?) -> Int16 { family.setScheduler(procedure(threadScheduler, as: ThreadFamily.SchedulerProc.self)) }

/// Sets the function called whenever a thread is switched to, or away from.
@_cdecl("SetThreadSwitcher")
public func SetThreadSwitcher(_ thread: UInt, _ threadSwitcher: UnsafeRawPointer?, _ switchProcParam: UnsafeMutableRawPointer?, _ inOrOut: UInt8) -> Int16 {
    family.setSwitcher(thread, procedure(threadSwitcher, as: ThreadFamily.SwitchProc.self), switchProcParam, isIn: inOrOut != 0)
}

/// Sets the function called when a thread ends.
@_cdecl("SetThreadTerminator")
public func SetThreadTerminator(_ thread: UInt, _ threadTerminator: UnsafeRawPointer?, _ terminationProcParam: UnsafeMutableRawPointer?) -> Int16 {
    family.setTerminator(thread, procedure(threadTerminator, as: ThreadFamily.SwitchProc.self), terminationProcParam)
}

/// Sets the functions a debugger is called through when threads come, go and are chosen.
@_cdecl("SetDebuggerNotificationProcs")
public func SetDebuggerNotificationProcs(_ notifyNewThread: UnsafeRawPointer?, _ notifyDisposeThread: UnsafeRawPointer?, _ notifyThreadScheduler: UnsafeRawPointer?) -> Int16 {
    family.setDebugger(new: procedure(notifyNewThread, as: ThreadFamily.DebuggerProc.self), dispose: procedure(notifyDisposeThread, as: ThreadFamily.DebuggerProc.self),
                       scheduler: procedure(notifyThreadScheduler, as: ThreadFamily.SchedulerProc.self))
}
