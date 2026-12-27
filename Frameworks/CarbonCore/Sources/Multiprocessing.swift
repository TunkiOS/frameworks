// Multiprocessing Services' exports, over CarbonCorePrivate's TaskWorld.
import CarbonCorePrivate
import Foundation

private var world: TaskWorld { TaskWorld.shared }

/// An ID, which programs only pass on.
private func id(_ number: UInt) -> UnsafeMutableRawPointer? { UnsafeMutableRawPointer(bitPattern: number) }
private func number(_ pointer: UnsafeMutableRawPointer?) -> UInt { UInt(bitPattern: pointer) }

private func make(_ kind: TaskWorld.Kind, _ result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let result else { return TaskStatus.parameter }
    result.pointee = id(world.make(kind))
    return 0
}

// MARK: - Processors and the library

/// How many processors the machine has.
@_cdecl("MPProcessors")
public func MPProcessors() -> UInt { UInt(max(1, ProcessInfo.processInfo.processorCount)) }

/// How many processors tasks can run on now.
@_cdecl("MPProcessorsScheduled")
public func MPProcessorsScheduled() -> UInt { UInt(max(1, ProcessInfo.processInfo.activeProcessorCount)) }

/// Whether the library can be used, which it always can.
@_cdecl("_MPIsFullyInitialized")
public func _MPIsFullyInitialized() -> UInt8 { 1 }

/// The library's version, 2.3.1.
private let version: (major: UInt32, minor: UInt32, release: UInt32, revision: UInt32) = (2, 3, 1, 1)
nonisolated(unsafe) private let versionText = UnsafePointer<CChar>(OpaquePointer(("2.3" as StaticString).utf8Start))

/// The library's version as text and as four numbers.
@_cdecl("_MPLibraryVersion")
public func _MPLibraryVersion(_ versionCString: UnsafeMutablePointer<UnsafePointer<CChar>?>?, _ major: UnsafeMutablePointer<UInt32>?, _ minor: UnsafeMutablePointer<UInt32>?, _ release: UnsafeMutablePointer<UInt32>?, _ revision: UnsafeMutablePointer<UInt32>?) {
    versionCString?.pointee = versionText
    major?.pointee = version.major
    minor?.pointee = version.minor
    release?.pointee = version.release
    revision?.pointee = version.revision
}

/// Whether a program built for some version can use this one: of the same major version, and no newer.
@_cdecl("_MPLibraryIsCompatible")
public func _MPLibraryIsCompatible(_ versionCString: UnsafePointer<CChar>?, _ major: UInt32, _ minor: UInt32, _ release: UInt32, _ revision: UInt32) -> UInt8 {
    major == version.major && minor <= version.minor ? 1 : 0
}

// MARK: - Tasks

/// Starts a function as a task. When it ends, a message with two words of the caller's and its result goes to a
/// queue.
///
/// QUIRK: a task made suspended runs at once like any other. Observed on macOS 27.0; pinned by TestTasks.
@_cdecl("MPCreateTask")
public func MPCreateTask(_ entryPoint: UnsafeRawPointer?, _ parameter: UnsafeMutableRawPointer?, _ stackSize: UInt, _ notifyQueue: UnsafeMutableRawPointer?, _ terminationParameter1: UnsafeMutableRawPointer?, _ terminationParameter2: UnsafeMutableRawPointer?, _ options: UInt32, _ task: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let entryPoint else { return TaskStatus.parameter }
    return world.start(unsafeBitCast(entryPoint, to: TaskWorld.TaskProcedure.self), parameter, stackSize: stackSize, queue: number(notifyQueue),
                       words: (number(terminationParameter1), number(terminationParameter2))) { task?.pointee = id($0) }
}

/// Asks a task to end.
///
/// QUIRK: the task goes on until it ends by itself, with its own result; asking again is
/// kMPInsufficientResourcesErr. Observed on macOS 27.0; pinned by TestTasks.
@_cdecl("MPTerminateTask")
public func MPTerminateTask(_ task: UnsafeMutableRawPointer?, _ terminationStatus: Int32) -> Int32 { world.terminate(number(task)) }

/// Ends the calling task with a result.
@_cdecl("MPExit")
public func MPExit(_ status: Int32) { world.exit(status) }

/// Lets other tasks run.
@_cdecl("MPYield")
public func MPYield() { world.yield() }

/// The calling task's ID.
@_cdecl("MPCurrentTaskID")
public func MPCurrentTaskID() -> UnsafeMutableRawPointer? { id(world.currentID) }

/// Whether a task is one MPCreateTask made.
@_cdecl("MPTaskIsPreemptive")
public func MPTaskIsPreemptive(_ taskID: UnsafeMutableRawPointer?) -> UInt8 { world.isPreemptive(number(taskID)) ? 1 : 0 }

/// Says how much of the processors a task should get, from 1 to 10000. Nothing comes of it here.
@_cdecl("MPSetTaskWeight")
public func MPSetTaskWeight(_ task: UnsafeMutableRawPointer?, _ weight: UInt32) -> Int32 { world.setWeight(number(task), weight) }

/// Says what kind of work a task does. Nothing comes of it.
@_cdecl("MPSetTaskType")
public func MPSetTaskType(_ task: UnsafeMutableRawPointer?, _ taskType: UInt32) -> Int32 { 0 }

/// The task that was made after another, nil after the last.
@_cdecl("MPGetNextTaskID")
public func MPGetNextTaskID(_ owningProcessID: UnsafeMutableRawPointer?, _ taskID: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let taskID else { return TaskStatus.parameter }
    taskID.pointee = id(world.task(after: number(taskID.pointee)))
    return 0
}

/// The processor after another; there is never one to give.
@_cdecl("MPGetNextCpuID")
public func MPGetNextCpuID(_ owningCoherenceID: UnsafeMutableRawPointer?, _ cpuID: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    cpuID?.pointee = nil
    return 0
}

// MARK: - Each task's own values

/// Makes an index for a value each task has its own of.
@_cdecl("MPAllocateTaskStorageIndex")
public func MPAllocateTaskStorageIndex(_ taskIndex: UnsafeMutablePointer<UInt>?) -> Int32 {
    guard let taskIndex else { return TaskStatus.parameter }
    taskIndex.pointee = world.makeStorageIndex()
    return 0
}

/// Gives an index back.
@_cdecl("MPDeallocateTaskStorageIndex")
public func MPDeallocateTaskStorageIndex(_ taskIndex: UInt) -> Int32 { world.removeStorageIndex(taskIndex) }

/// Sets the calling task's value at an index.
@_cdecl("MPSetTaskStorageValue")
public func MPSetTaskStorageValue(_ taskIndex: UInt, _ value: UnsafeMutableRawPointer?) -> Int32 { world.store(number(value), at: taskIndex) }

/// The calling task's value at an index, nil until it is set.
@_cdecl("MPGetTaskStorageValue")
public func MPGetTaskStorageValue(_ taskIndex: UInt) -> UnsafeMutableRawPointer? { id(world.stored(at: taskIndex)) }

// MARK: - Queues

/// Makes a queue of messages.
@_cdecl("MPCreateQueue")
public func MPCreateQueue(_ queue: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 { make(.queue, queue) }

/// Deletes a queue. Tasks that wait for it get kMPDeletedErr.
@_cdecl("MPDeleteQueue")
public func MPDeleteQueue(_ queue: UnsafeMutableRawPointer?) -> Int32 { world.delete(number(queue), .queue) }

/// Puts a message of three words on a queue.
@_cdecl("MPNotifyQueue")
public func MPNotifyQueue(_ queue: UnsafeMutableRawPointer?, _ param1: UnsafeMutableRawPointer?, _ param2: UnsafeMutableRawPointer?, _ param3: UnsafeMutableRawPointer?) -> Int32 { world.post(TaskMessage(number(param1), number(param2), number(param3)), to: number(queue)) }

/// Takes the first message off a queue, waiting for one at most as long as a duration.
@_cdecl("MPWaitOnQueue")
public func MPWaitOnQueue(_ queue: UnsafeMutableRawPointer?, _ param1: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ param2: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ param3: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ timeout: Int32) -> Int32 {
    world.waitForMessage(number(queue), timeout) { message in
        param1?.pointee = id(message.first)
        param2?.pointee = id(message.second)
        param3?.pointee = id(message.third)
    }
}

/// Makes sure a queue has room for some messages, which it always has.
@_cdecl("MPSetQueueReserve")
public func MPSetQueueReserve(_ queue: UnsafeMutableRawPointer?, _ count: UInt) -> Int32 { world.reserve(number(queue)) }

// MARK: - Semaphores

/// Makes a semaphore with a count, and the most the count can be.
@_cdecl("MPCreateSemaphore")
public func MPCreateSemaphore(_ maximumValue: UInt, _ initialValue: UInt, _ semaphore: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let semaphore else { return TaskStatus.parameter }
    guard let made = world.makeSemaphore(most: maximumValue, count: initialValue) else { return TaskStatus.parameter }
    semaphore.pointee = id(made)
    return 0
}

/// Deletes a semaphore. Tasks that wait for it get kMPDeletedErr.
@_cdecl("MPDeleteSemaphore")
public func MPDeleteSemaphore(_ semaphore: UnsafeMutableRawPointer?) -> Int32 { world.delete(number(semaphore), .semaphore) }

/// Adds one to a semaphore's count; kMPInsufficientResourcesErr when it is at its most.
@_cdecl("MPSignalSemaphore")
public func MPSignalSemaphore(_ semaphore: UnsafeMutableRawPointer?) -> Int32 { world.signal(number(semaphore)) }

/// Takes one from a semaphore's count, waiting until it is above 0 at most as long as a duration.
@_cdecl("MPWaitOnSemaphore")
public func MPWaitOnSemaphore(_ semaphore: UnsafeMutableRawPointer?, _ timeout: Int32) -> Int32 { world.waitForSemaphore(number(semaphore), timeout) }

// MARK: - Critical regions

/// Makes a region that one task is in at a time.
@_cdecl("MPCreateCriticalRegion")
public func MPCreateCriticalRegion(_ criticalRegion: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 { make(.region, criticalRegion) }

/// Deletes a region. Tasks that wait for it get kMPDeletedErr.
@_cdecl("MPDeleteCriticalRegion")
public func MPDeleteCriticalRegion(_ criticalRegion: UnsafeMutableRawPointer?) -> Int32 { world.delete(number(criticalRegion), .region) }

/// Enters a region, waiting at most as long as a duration for the task in it to leave. A task can enter again.
@_cdecl("MPEnterCriticalRegion")
public func MPEnterCriticalRegion(_ criticalRegion: UnsafeMutableRawPointer?, _ timeout: Int32) -> Int32 { world.enter(number(criticalRegion), timeout) }

/// Leaves a region, once for each time it was entered.
@_cdecl("MPExitCriticalRegion")
public func MPExitCriticalRegion(_ criticalRegion: UnsafeMutableRawPointer?) -> Int32 { world.leave(number(criticalRegion)) }

// MARK: - Events

/// Makes a group of 32 flags, all clear.
@_cdecl("MPCreateEvent")
public func MPCreateEvent(_ event: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 { make(.event, event) }

/// Deletes an event group. Tasks that wait for it get kMPDeletedErr.
@_cdecl("MPDeleteEvent")
public func MPDeleteEvent(_ event: UnsafeMutableRawPointer?) -> Int32 { world.delete(number(event), .event) }

/// Sets flags of an event group, beside those that are set.
@_cdecl("MPSetEvent")
public func MPSetEvent(_ event: UnsafeMutableRawPointer?, _ flags: UInt32) -> Int32 { world.set(number(event), flags) }

/// Takes the flags of an event group, which are clear after, waiting for one at most as long as a duration.
@_cdecl("MPWaitForEvent")
public func MPWaitForEvent(_ event: UnsafeMutableRawPointer?, _ flags: UnsafeMutablePointer<UInt32>?, _ timeout: Int32) -> Int32 { world.waitForEvent(number(event), timeout) { flags?.pointee = $0 } }

// MARK: - Notifications

/// Makes a notification, which can tell a queue, an event group and a semaphore at once.
@_cdecl("MPCreateNotification")
public func MPCreateNotification(_ notificationID: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 { make(.notification, notificationID) }

/// Deletes a notification.
@_cdecl("MPDeleteNotification")
public func MPDeleteNotification(_ notificationID: UnsafeMutableRawPointer?) -> Int32 { world.delete(number(notificationID), .notification) }

/// Adds a queue with a message, an event group with flags, or a semaphore to a notification.
@_cdecl("MPModifyNotification")
public func MPModifyNotification(_ notificationID: UnsafeMutableRawPointer?, _ anID: UnsafeMutableRawPointer?, _ notifyParam1: UnsafeMutableRawPointer?, _ notifyParam2: UnsafeMutableRawPointer?, _ notifyParam3: UnsafeMutableRawPointer?) -> Int32 { world.attach(number(anID), to: number(notificationID), TaskMessage(number(notifyParam1), number(notifyParam2), number(notifyParam3))) }

/// Changes the message or the flags of what a notification already tells, by its kind.
@_cdecl("MPModifyNotificationParameters")
public func MPModifyNotificationParameters(_ notificationID: UnsafeMutableRawPointer?, _ kind: UInt32, _ notifyParam1: UnsafeMutableRawPointer?, _ notifyParam2: UnsafeMutableRawPointer?, _ notifyParam3: UnsafeMutableRawPointer?) -> Int32 { world.change(number(notificationID), kind: kind, TaskMessage(number(notifyParam1), number(notifyParam2), number(notifyParam3))) }

/// Tells everything a notification has.
@_cdecl("MPCauseNotification")
public func MPCauseNotification(_ notificationID: UnsafeMutableRawPointer?) -> Int32 { world.cause(number(notificationID)) }

// MARK: - Timers

/// Makes a timer.
@_cdecl("MPCreateTimer")
public func MPCreateTimer(_ timerID: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 { make(.timer, timerID) }

/// Deletes a timer, which then does nothing when it is due.
@_cdecl("MPDeleteTimer")
public func MPDeleteTimer(_ timerID: UnsafeMutableRawPointer?) -> Int32 { world.delete(number(timerID), .timer) }

/// Sets what a timer tells when it is due: a queue, an event group, a semaphore or a notification.
@_cdecl("MPSetTimerNotify")
public func MPSetTimerNotify(_ timerID: UnsafeMutableRawPointer?, _ anID: UnsafeMutableRawPointer?, _ notifyParam1: UnsafeMutableRawPointer?, _ notifyParam2: UnsafeMutableRawPointer?, _ notifyParam3: UnsafeMutableRawPointer?) -> Int32 { world.setTarget(number(anID), of: number(timerID), TaskMessage(number(notifyParam1), number(notifyParam2), number(notifyParam3))) }

/// Starts a timer for a time, or for a time from now or a duration, by the options. It is deleted when it is due
/// unless the options say to keep it.
@_cdecl("MPArmTimer")
public func MPArmTimer(_ timerID: UnsafeMutableRawPointer?, _ expirationTime: UnsafeMutableRawPointer?, _ options: UInt32) -> Int32 { expirationTime.map { world.arm(number(timerID), $0, options: options) } ?? TaskStatus.parameter }

/// Stops a timer, and gives how much time was left.
@_cdecl("MPCancelTimer")
public func MPCancelTimer(_ timerID: UnsafeMutableRawPointer?, _ timeRemaining: UnsafeMutableRawPointer?) -> Int32 { world.cancel(number(timerID)) { timeRemaining?.storeBytes(of: $0, as: UInt64.self) } }

/// Waits until a time.
@_cdecl("MPDelayUntil")
public func MPDelayUntil(_ expirationTime: UnsafeRawPointer?) -> Int32 {
    guard let expirationTime else { return TaskStatus.parameter }
    MachineClock.wait(until: expirationTime.loadUnaligned(as: UInt64.self))
    return 0
}

// MARK: - Memory

/// A block of memory tasks can share; every block is one here.
@_cdecl("MPAllocate")
public func MPAllocate(_ size: UInt) -> UnsafeMutableRawPointer? { TaskMemory.allocate(size) }

/// A block of memory at an address that is a multiple of a power of 2, clear if the options say so.
@_cdecl("MPAllocateAligned")
public func MPAllocateAligned(_ size: UInt, _ alignment: UInt8, _ options: UInt32) -> UnsafeMutableRawPointer? { TaskMemory.allocate(size, alignment: alignment, isClear: options & 1 != 0) }

/// Lets go of a block of memory.
@_cdecl("MPFree")
public func MPFree(_ object: UnsafeMutableRawPointer?) { TaskMemory.free(object) }

/// How many bytes a block of memory has room for.
@_cdecl("MPGetAllocatedBlockSize")
public func MPGetAllocatedBlockSize(_ object: UnsafeMutableRawPointer?) -> UInt { TaskMemory.size(object) }

/// Copies bytes, which may overlap.
@_cdecl("MPBlockCopy")
public func MPBlockCopy(_ source: UnsafeMutableRawPointer?, _ destination: UnsafeMutableRawPointer?, _ size: UInt) { TaskMemory.copy(source, to: destination, size) }

/// Makes bytes 0.
@_cdecl("MPBlockClear")
public func MPBlockClear(_ address: UnsafeMutableRawPointer?, _ size: UInt) { TaskMemory.clear(address, size) }

// MARK: - Calls on the main task

/// Calls a function on the program's main thread, while its run loop runs, and waits for the result.
@_cdecl("MPRemoteCall")
public func MPRemoteCall(_ remoteProc: UnsafeRawPointer?, _ parameter: UnsafeMutableRawPointer?, _ context: UInt8) -> UnsafeMutableRawPointer? { remoteProc.flatMap { world.callOnMain(unsafeBitCast($0, to: TaskWorld.RemoteProcedure.self), parameter) } }

/// MPRemoteCall: a function's pointer is the same whatever library it comes from.
@_cdecl("MPRemoteCallCFM")
public func MPRemoteCallCFM(_ remoteProc: UnsafeRawPointer?, _ parameter: UnsafeMutableRawPointer?, _ context: UInt8) -> UnsafeMutableRawPointer? {
    MPRemoteCall(remoteProc, parameter, context)
}

// MARK: - What macOS does not do

// QUIRK: tasks' exceptions, their registers and debuggers are refused, with the results below. Observed on macOS
// 27.0; pinned by TestTasks.
private let unimplemented: Int32 = -4

/// Sets the queue that hears of a task's exceptions, which can't be done.
@_cdecl("MPSetExceptionHandler")
public func MPSetExceptionHandler(_ task: UnsafeMutableRawPointer?, _ exceptionQ: UnsafeMutableRawPointer?) -> Int32 { TaskStatus.badID }

/// Raises an exception in a task, which can't be done.
@_cdecl("MPThrowException")
public func MPThrowException(_ task: UnsafeMutableRawPointer?, _ kind: UInt32) -> Int32 { unimplemented }

/// Says what becomes of a task that has an exception, which none has.
@_cdecl("MPDisposeTaskException")
public func MPDisposeTaskException(_ task: UnsafeMutableRawPointer?, _ action: UInt32) -> Int32 { TaskStatus.badID }

/// The registers of a task stopped by an exception, which none is.
@_cdecl("MPExtractTaskState")
public func MPExtractTaskState(_ task: UnsafeMutableRawPointer?, _ kind: UInt32, _ info: UnsafeMutableRawPointer?) -> Int32 { TaskStatus.badID }

/// Changes the registers of a task stopped by an exception, which none is.
@_cdecl("MPSetTaskState")
public func MPSetTaskState(_ task: UnsafeMutableRawPointer?, _ kind: UInt32, _ info: UnsafeMutableRawPointer?) -> Int32 { TaskStatus.badID }

/// Makes a queue a debugger's, which can't be done.
@_cdecl("MPRegisterDebugger")
public func MPRegisterDebugger(_ queue: UnsafeMutableRawPointer?, _ level: UInt32) -> Int32 { unimplemented }

/// Takes a queue from a debugger, which can't be done.
@_cdecl("MPUnregisterDebugger")
public func MPUnregisterDebugger(_ queue: UnsafeMutableRawPointer?) -> Int32 { unimplemented }
