// Multiprocessing Services: tasks, which are threads of the system's, and what they share. The objects' rules are
// CarbonCorePrivate's; here are the IDs that name them, the waiting, and the threads.
import CarbonCorePrivate
import Darwin
import Dispatch

private typealias TaskProcedure = @convention(c) (UnsafeMutableRawPointer?) -> Int32
private typealias RemoteProcedure = @convention(c) (UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?

/// An ID, which programs only pass on.
private func id(_ number: UInt) -> UnsafeMutableRawPointer? { UnsafeMutableRawPointer(bitPattern: number) }
private func number(_ pointer: UnsafeMutableRawPointer?) -> UInt { UInt(bitPattern: pointer) }
private func number(_ pointer: UnsafeRawPointer?) -> UInt { UInt(bitPattern: pointer) }

// MARK: - The objects

/// A task.
private final class Task: TaskObject {
    let thread: pthread_t
    /// Whether MPCreateTask made it, and not the program in another way.
    let isPreemptive: Bool
    var queue: TaskQueue?
    var words: (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) = (nil, nil)
    var isTerminated = false
    var storage: [UInt: UnsafeMutableRawPointer] = [:]

    init(thread: pthread_t, isPreemptive: Bool) {
        self.thread = thread
        self.isPreemptive = isPreemptive
    }
}

/// A timer, which does something with another object when it is due.
private final class Timer: TaskObject {
    var target: TaskObject?
    var message = TaskMessage(0, 0, 0)
    /// When it is due, while it is armed, in ticks.
    var due: UInt64?
    /// Tells one arming from another.
    var number: UInt64 = 0
}

/// Every object by its ID, and those who wait. Everything here is reached with `lock` held.
private final class TaskWorld: @unchecked Sendable {
    static let shared = TaskWorld()

    private let lock = UnsafeMutablePointer<pthread_mutex_t>.allocate(capacity: 1)
    private var objects: [UInt: (object: TaskObject, changed: UnsafeMutablePointer<pthread_cond_t>)] = [:]
    private var ids: [ObjectIdentifier: UInt] = [:]
    private var lastID: UInt = 0x100
    private var waiting: [UInt: Int] = [:]
    var storageIndexes: Set<UInt> = []
    var lastStorageIndex: UInt = 0x100
    let currentTask: pthread_key_t
    let timers = DispatchQueue(label: "CarbonCore.Multiprocessing.timers", qos: .userInteractive)

    private init() {
        pthread_mutex_init(lock, nil)
        var key = pthread_key_t()
        // A task that ends in any way is forgotten.
        pthread_key_create(&key) { value in TaskWorld.shared.with { $0.remove(UInt(bitPattern: value)) } }
        currentTask = key
    }

    func with<Result>(_ body: (TaskWorld) -> Result) -> Result {
        pthread_mutex_lock(lock)
        defer { pthread_mutex_unlock(lock) }
        return body(self)
    }

    func add(_ object: TaskObject) -> UInt {
        lastID += 1
        let changed = UnsafeMutablePointer<pthread_cond_t>.allocate(capacity: 1)
        pthread_cond_init(changed, nil)
        objects[lastID] = (object, changed)
        ids[ObjectIdentifier(object)] = lastID
        return lastID
    }

    func object<Kind: TaskObject>(_ id: UInt, as kind: Kind.Type = Kind.self) -> Kind? { objects[id]?.object as? Kind }

    /// Forgets an object, and lets those who wait for it go.
    func remove(_ id: UInt) {
        guard let entry = objects.removeValue(forKey: id) else { return }
        entry.object.isDeleted = true
        ids[ObjectIdentifier(entry.object)] = nil
        if waiting[id] == nil {
            pthread_cond_destroy(entry.changed)
            entry.changed.deallocate()
        } else {
            // The last of them frees it.
            pthread_cond_broadcast(entry.changed)
        }
    }

    /// Wakes those who wait for an object, after it changed.
    func changed(_ object: TaskObject) {
        guard let id = ids[ObjectIdentifier(object)] else { return }
        if waiting[id] != nil, let entry = objects[id] { pthread_cond_broadcast(entry.changed) }
    }

    /// Takes something from an object, waiting for as long as a duration for it to be there.
    func take<Kind: TaskObject>(_ id: UInt, _ timeout: Int32, as kind: Kind.Type, _ attempt: (Kind) -> Bool) -> Int32 {
        guard let entry = objects[id], let object = entry.object as? Kind else { return TaskStatus.badID }
        if attempt(object) { return 0 }
        guard timeout != 0 else { return TaskStatus.timeout }
        let forever = timeout == .max
        let end = uptimeNanoseconds() + (forever ? 0 : DurationMath.nanoseconds(timeout))
        waiting[id, default: 0] += 1
        defer {
            waiting[id]! -= 1
            if waiting[id] == 0 {
                waiting[id] = nil
                if object.isDeleted {
                    pthread_cond_destroy(entry.changed)
                    entry.changed.deallocate()
                }
            }
        }
        while true {
            if forever {
                pthread_cond_wait(entry.changed, lock)
            } else {
                let now = uptimeNanoseconds()
                guard now < end else { return TaskStatus.timeout }
                var left = timespec(tv_sec: Int((end - now) / 1_000_000_000), tv_nsec: Int((end - now) % 1_000_000_000))
                pthread_cond_timedwait_relative_np(entry.changed, lock, &left)
            }
            if object.isDeleted { return TaskStatus.deleted }
            if attempt(object) { return 0 }
        }
    }

    /// The calling task's ID. A thread the program made in another way gets one the first time it asks.
    func currentID() -> UInt {
        let known = UInt(bitPattern: pthread_getspecific(currentTask))
        if known != 0 { return known }
        let made = add(Task(thread: pthread_self(), isPreemptive: false))
        pthread_setspecific(currentTask, UnsafeRawPointer(bitPattern: made))
        return made
    }

    /// Tells an object something: a message for a queue, flags for an event group, or that a semaphore or a
    /// notification is to be signalled.
    func tell(_ object: TaskObject, _ message: TaskMessage) {
        switch object {
        case let queue as TaskQueue: queue.post(message)
        case let event as TaskEvent: event.set(UInt32(truncatingIfNeeded: message.first))
        case let semaphore as TaskSemaphore: _ = semaphore.signal()
        case let notification as TaskNotification: notification.cause().forEach(changed)
        default: break
        }
        changed(object)
    }

    /// The task made after another one, or the first for 0; 0 after the last.
    func task(after id: UInt) -> UInt { objects.keys.filter { $0 > id && objects[$0]!.object is Task }.min() ?? 0 }
}

private func world<Result>(_ body: (TaskWorld) -> Result) -> Result { TaskWorld.shared.with(body) }

/// Does something with an object, or gives kMPInvalidIDErr.
private func with<Kind: TaskObject>(_ id: UnsafeMutableRawPointer?, _ kind: Kind.Type, _ body: (TaskWorld, Kind) -> Int32) -> Int32 {
    world { world in world.object(number(id), as: kind).map { body(world, $0) } ?? TaskStatus.badID }
}

private func delete<Kind: TaskObject>(_ id: UnsafeMutableRawPointer?, _ kind: Kind.Type) -> Int32 {
    with(id, kind) { world, _ in world.remove(number(id)); return 0 }
}

private func make(_ object: TaskObject, _ result: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let result else { return TaskStatus.parameter }
    result.pointee = id(world { $0.add(object) })
    return 0
}

private func processors(_ name: String) -> UInt {
    var value: Int32 = 0, size = MemoryLayout<Int32>.size
    return sysctlbyname(name, &value, &size, nil, 0) == 0 && value > 0 ? UInt(value) : 1
}

// MARK: - Processors and the library

/// How many processors the machine has.
@_cdecl("MPProcessors")
public func MPProcessors() -> UInt { processors("hw.logicalcpu_max") }

/// How many processors tasks can run on now.
@_cdecl("MPProcessorsScheduled")
public func MPProcessorsScheduled() -> UInt { processors("hw.logicalcpu") }

/// Whether the library can be used, which it always can.
@_cdecl("_MPIsFullyInitialized")
public func _MPIsFullyInitialized() -> UInt8 { 1 }

/// The library's version, 2.3.1.
private let version: (major: UInt32, minor: UInt32, release: UInt32, revision: UInt32) = (2, 3, 1, 1)
nonisolated(unsafe) private let versionText = UnsafePointer<CChar>(strdup("2.3")!)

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

private struct TaskStart {
    var procedure: TaskProcedure
    var parameter: UnsafeMutableRawPointer?
    var id: UInt
}

/// Ends the calling task with a result, which its queue hears of.
private func finish(_ status: Int32) {
    world { world in
        let own = UInt(bitPattern: pthread_getspecific(world.currentTask))
        guard let task = world.object(own, as: Task.self) else { return }
        if let queue = task.queue, !queue.isDeleted { world.tell(queue, TaskMessage(number(task.words.0), number(task.words.1), UInt(bitPattern: Int(status)))) }
        task.queue = nil
    }
}

/// Starts a function as a task. When it ends, a message with two words of the caller's and its result goes to a
/// queue.
///
/// QUIRK: a task made suspended runs at once like any other. Observed on macOS 27.0; pinned by TestTasks.
@_cdecl("MPCreateTask")
public func MPCreateTask(_ entryPoint: UnsafeRawPointer?, _ parameter: UnsafeMutableRawPointer?, _ stackSize: UInt, _ notifyQueue: UnsafeMutableRawPointer?, _ terminationParameter1: UnsafeMutableRawPointer?, _ terminationParameter2: UnsafeMutableRawPointer?, _ options: UInt32, _ task: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let entryPoint else { return TaskStatus.parameter }
    return world { world in
        var queue: TaskQueue?
        if notifyQueue != nil {
            queue = world.object(number(notifyQueue))
            guard queue != nil else { return TaskStatus.badID }
        }
        var attributes = pthread_attr_t()
        pthread_attr_init(&attributes)
        defer { pthread_attr_destroy(&attributes) }
        pthread_attr_setdetachstate(&attributes, PTHREAD_CREATE_DETACHED)
        if stackSize > 0 {
            let page = UInt(getpagesize())
            pthread_attr_setstacksize(&attributes, Int((max(stackSize, 65536) + page - 1) / page * page))
        }
        let start = UnsafeMutablePointer<TaskStart>.allocate(capacity: 1)
        start.initialize(to: TaskStart(procedure: unsafeBitCast(entryPoint, to: TaskProcedure.self), parameter: parameter, id: 0))
        var thread: pthread_t?
        // The new thread stops at the lock until its task is in place.
        let status = pthread_create(&thread, &attributes, { argument in
            let place = argument.assumingMemoryBound(to: TaskStart.self)
            let start = TaskWorld.shared.with { world in
                pthread_setspecific(world.currentTask, UnsafeRawPointer(bitPattern: place.pointee.id))
                return place.move()
            }
            place.deallocate()
            finish(start.procedure(start.parameter))
            return nil
        }, start)
        guard status == 0, let thread else {
            start.deallocate()
            return TaskStatus.insufficient
        }
        let made = Task(thread: thread, isPreemptive: true)
        made.queue = queue
        made.words = (terminationParameter1, terminationParameter2)
        start.pointee.id = world.add(made)
        task?.pointee = id(start.pointee.id)
        return 0
    }
}

/// Asks a task to end.
///
/// QUIRK: the task goes on until it ends by itself, with its own result; asking again is
/// kMPInsufficientResourcesErr. Observed on macOS 27.0; pinned by TestTasks.
@_cdecl("MPTerminateTask")
public func MPTerminateTask(_ task: UnsafeMutableRawPointer?, _ terminationStatus: Int32) -> Int32 {
    with(task, Task.self) { _, task in
        guard !task.isTerminated else { return TaskStatus.insufficient }
        task.isTerminated = true
        return 0
    }
}

/// Ends the calling task with a result.
@_cdecl("MPExit")
public func MPExit(_ status: Int32) {
    finish(status)
    pthread_exit(nil)
}

/// Lets other tasks run.
@_cdecl("MPYield")
public func MPYield() { sched_yield() }

/// The calling task's ID.
@_cdecl("MPCurrentTaskID")
public func MPCurrentTaskID() -> UnsafeMutableRawPointer? { id(world { $0.currentID() }) }

/// Whether a task is one MPCreateTask made.
@_cdecl("MPTaskIsPreemptive")
public func MPTaskIsPreemptive(_ taskID: UnsafeMutableRawPointer?) -> UInt8 {
    world { world in world.object(taskID == nil ? world.currentID() : number(taskID), as: Task.self)?.isPreemptive == true ? 1 : 0 }
}

/// Says how much of the processors a task should get, from 1 to 10000. Nothing comes of it here.
@_cdecl("MPSetTaskWeight")
public func MPSetTaskWeight(_ task: UnsafeMutableRawPointer?, _ weight: UInt32) -> Int32 {
    with(task, Task.self) { _, _ in (1...10000).contains(weight) ? 0 : TaskStatus.parameter }
}

/// Says what kind of work a task does. Nothing comes of it.
@_cdecl("MPSetTaskType")
public func MPSetTaskType(_ task: UnsafeMutableRawPointer?, _ taskType: UInt32) -> Int32 { 0 }

/// The task that was made after another, nil after the last.
@_cdecl("MPGetNextTaskID")
public func MPGetNextTaskID(_ owningProcessID: UnsafeMutableRawPointer?, _ taskID: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    guard let taskID else { return TaskStatus.parameter }
    let next = world { $0.task(after: number(taskID.pointee)) }
    taskID.pointee = id(next)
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
    taskIndex.pointee = world { world in
        world.lastStorageIndex += 1
        world.storageIndexes.insert(world.lastStorageIndex)
        return world.lastStorageIndex
    }
    return 0
}

/// Gives an index back.
@_cdecl("MPDeallocateTaskStorageIndex")
public func MPDeallocateTaskStorageIndex(_ taskIndex: UInt) -> Int32 {
    world { $0.storageIndexes.remove(taskIndex) == nil ? TaskStatus.insufficient : 0 }
}

/// Sets the calling task's value at an index.
@_cdecl("MPSetTaskStorageValue")
public func MPSetTaskStorageValue(_ taskIndex: UInt, _ value: UnsafeMutableRawPointer?) -> Int32 {
    world { world in
        guard world.storageIndexes.contains(taskIndex) else { return TaskStatus.insufficient }
        world.object(world.currentID(), as: Task.self)?.storage[taskIndex] = value
        return 0
    }
}

/// The calling task's value at an index, nil until it is set.
@_cdecl("MPGetTaskStorageValue")
public func MPGetTaskStorageValue(_ taskIndex: UInt) -> UnsafeMutableRawPointer? {
    world { world in
        world.storageIndexes.contains(taskIndex) ? world.object(world.currentID(), as: Task.self)?.storage[taskIndex] : nil
    }
}

// MARK: - Queues

/// Makes a queue of messages.
@_cdecl("MPCreateQueue")
public func MPCreateQueue(_ queue: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 { make(TaskQueue(), queue) }

/// Deletes a queue. Tasks that wait for it get kMPDeletedErr.
@_cdecl("MPDeleteQueue")
public func MPDeleteQueue(_ queue: UnsafeMutableRawPointer?) -> Int32 { delete(queue, TaskQueue.self) }

/// Puts a message of three words on a queue.
@_cdecl("MPNotifyQueue")
public func MPNotifyQueue(_ queue: UnsafeMutableRawPointer?, _ param1: UnsafeMutableRawPointer?, _ param2: UnsafeMutableRawPointer?, _ param3: UnsafeMutableRawPointer?) -> Int32 {
    with(queue, TaskQueue.self) { world, queue in
        world.tell(queue, TaskMessage(number(param1), number(param2), number(param3)))
        return 0
    }
}

/// Takes the first message off a queue, waiting for one at most as long as a duration.
@_cdecl("MPWaitOnQueue")
public func MPWaitOnQueue(_ queue: UnsafeMutableRawPointer?, _ param1: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ param2: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ param3: UnsafeMutablePointer<UnsafeMutableRawPointer?>?, _ timeout: Int32) -> Int32 {
    world { world in
        world.take(number(queue), timeout, as: TaskQueue.self) { queue in
            guard let message = queue.take() else { return false }
            param1?.pointee = id(message.first)
            param2?.pointee = id(message.second)
            param3?.pointee = id(message.third)
            return true
        }
    }
}

/// Makes sure a queue has room for some messages, which it always has.
@_cdecl("MPSetQueueReserve")
public func MPSetQueueReserve(_ queue: UnsafeMutableRawPointer?, _ count: UInt) -> Int32 { with(queue, TaskQueue.self) { _, _ in 0 } }

// MARK: - Semaphores

/// Makes a semaphore with a count, and the most the count can be.
@_cdecl("MPCreateSemaphore")
public func MPCreateSemaphore(_ maximumValue: UInt, _ initialValue: UInt, _ semaphore: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 {
    TaskSemaphore(most: maximumValue, count: initialValue).map { make($0, semaphore) } ?? TaskStatus.parameter
}

/// Deletes a semaphore. Tasks that wait for it get kMPDeletedErr.
@_cdecl("MPDeleteSemaphore")
public func MPDeleteSemaphore(_ semaphore: UnsafeMutableRawPointer?) -> Int32 { delete(semaphore, TaskSemaphore.self) }

/// Adds one to a semaphore's count; kMPInsufficientResourcesErr when it is at its most.
@_cdecl("MPSignalSemaphore")
public func MPSignalSemaphore(_ semaphore: UnsafeMutableRawPointer?) -> Int32 {
    with(semaphore, TaskSemaphore.self) { world, semaphore in
        defer { world.changed(semaphore) }
        return semaphore.signal()
    }
}

/// Takes one from a semaphore's count, waiting until it is above 0 at most as long as a duration.
@_cdecl("MPWaitOnSemaphore")
public func MPWaitOnSemaphore(_ semaphore: UnsafeMutableRawPointer?, _ timeout: Int32) -> Int32 {
    world { $0.take(number(semaphore), timeout, as: TaskSemaphore.self) { $0.take() } }
}

// MARK: - Critical regions

/// Makes a region that one task is in at a time.
@_cdecl("MPCreateCriticalRegion")
public func MPCreateCriticalRegion(_ criticalRegion: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 { make(TaskRegion(), criticalRegion) }

/// Deletes a region. Tasks that wait for it get kMPDeletedErr.
@_cdecl("MPDeleteCriticalRegion")
public func MPDeleteCriticalRegion(_ criticalRegion: UnsafeMutableRawPointer?) -> Int32 { delete(criticalRegion, TaskRegion.self) }

/// Enters a region, waiting at most as long as a duration for the task in it to leave. A task can enter again.
@_cdecl("MPEnterCriticalRegion")
public func MPEnterCriticalRegion(_ criticalRegion: UnsafeMutableRawPointer?, _ timeout: Int32) -> Int32 {
    let task = UInt(bitPattern: pthread_self())
    return world { $0.take(number(criticalRegion), timeout, as: TaskRegion.self) { $0.enter(task) } }
}

/// Leaves a region, once for each time it was entered.
@_cdecl("MPExitCriticalRegion")
public func MPExitCriticalRegion(_ criticalRegion: UnsafeMutableRawPointer?) -> Int32 {
    let task = UInt(bitPattern: pthread_self())
    return with(criticalRegion, TaskRegion.self) { world, region in
        defer { world.changed(region) }
        return region.exit(task)
    }
}

// MARK: - Events

/// Makes a group of 32 flags, all clear.
@_cdecl("MPCreateEvent")
public func MPCreateEvent(_ event: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 { make(TaskEvent(), event) }

/// Deletes an event group. Tasks that wait for it get kMPDeletedErr.
@_cdecl("MPDeleteEvent")
public func MPDeleteEvent(_ event: UnsafeMutableRawPointer?) -> Int32 { delete(event, TaskEvent.self) }

/// Sets flags of an event group, beside those that are set.
@_cdecl("MPSetEvent")
public func MPSetEvent(_ event: UnsafeMutableRawPointer?, _ flags: UInt32) -> Int32 {
    with(event, TaskEvent.self) { world, event in
        event.set(flags)
        world.changed(event)
        return 0
    }
}

/// Takes the flags of an event group, which are clear after, waiting for one at most as long as a duration.
@_cdecl("MPWaitForEvent")
public func MPWaitForEvent(_ event: UnsafeMutableRawPointer?, _ flags: UnsafeMutablePointer<UInt32>?, _ timeout: Int32) -> Int32 {
    var taken: UInt32 = 0
    let status = world { world in
        world.take(number(event), timeout, as: TaskEvent.self) { event in
            guard let found = event.take() else { return false }
            taken = found
            return true
        }
    }
    if status == 0 { flags?.pointee = taken }
    return status
}

// MARK: - Notifications

/// Makes a notification, which can tell a queue, an event group and a semaphore at once.
@_cdecl("MPCreateNotification")
public func MPCreateNotification(_ notificationID: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 { make(TaskNotification(), notificationID) }

/// Deletes a notification.
@_cdecl("MPDeleteNotification")
public func MPDeleteNotification(_ notificationID: UnsafeMutableRawPointer?) -> Int32 { delete(notificationID, TaskNotification.self) }

/// Adds a queue with a message, an event group with flags, or a semaphore to a notification.
@_cdecl("MPModifyNotification")
public func MPModifyNotification(_ notificationID: UnsafeMutableRawPointer?, _ anID: UnsafeMutableRawPointer?, _ notifyParam1: UnsafeMutableRawPointer?, _ notifyParam2: UnsafeMutableRawPointer?, _ notifyParam3: UnsafeMutableRawPointer?) -> Int32 {
    with(notificationID, TaskNotification.self) { world, notification in
        guard let object: TaskObject = world.object(number(anID)) else { return TaskStatus.badID }
        return notification.attach(object, TaskMessage(number(notifyParam1), number(notifyParam2), number(notifyParam3))) ? 0 : TaskStatus.badID
    }
}

/// Changes the message or the flags of what a notification already tells, by its kind.
@_cdecl("MPModifyNotificationParameters")
public func MPModifyNotificationParameters(_ notificationID: UnsafeMutableRawPointer?, _ kind: UInt32, _ notifyParam1: UnsafeMutableRawPointer?, _ notifyParam2: UnsafeMutableRawPointer?, _ notifyParam3: UnsafeMutableRawPointer?) -> Int32 {
    with(notificationID, TaskNotification.self) { _, notification in
        let parts: [UInt32: TaskNotification.Part] = [4: .queue, 5: .semaphore, 9: .event]
        guard let part = parts[kind] else { return TaskStatus.parameter }
        return notification.change(part, TaskMessage(number(notifyParam1), number(notifyParam2), number(notifyParam3))) ? 0 : TaskStatus.badID
    }
}

/// Tells everything a notification has.
@_cdecl("MPCauseNotification")
public func MPCauseNotification(_ notificationID: UnsafeMutableRawPointer?) -> Int32 {
    with(notificationID, TaskNotification.self) { world, notification in
        notification.cause().forEach(world.changed)
        return 0
    }
}

// MARK: - Timers

/// Makes a timer.
@_cdecl("MPCreateTimer")
public func MPCreateTimer(_ timerID: UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 { make(Timer(), timerID) }

/// Deletes a timer, which then does nothing when it is due.
@_cdecl("MPDeleteTimer")
public func MPDeleteTimer(_ timerID: UnsafeMutableRawPointer?) -> Int32 { delete(timerID, Timer.self) }

/// Sets what a timer tells when it is due: a queue, an event group, a semaphore or a notification.
@_cdecl("MPSetTimerNotify")
public func MPSetTimerNotify(_ timerID: UnsafeMutableRawPointer?, _ anID: UnsafeMutableRawPointer?, _ notifyParam1: UnsafeMutableRawPointer?, _ notifyParam2: UnsafeMutableRawPointer?, _ notifyParam3: UnsafeMutableRawPointer?) -> Int32 {
    with(timerID, Timer.self) { world, timer in
        guard let target: TaskObject = world.object(number(anID)) else { return TaskStatus.badID }
        timer.target = target
        timer.message = TaskMessage(number(notifyParam1), number(notifyParam2), number(notifyParam3))
        return 0
    }
}

/// Starts a timer for a time, or for a time from now or a duration, by the options. It is deleted when it is due
/// unless the options say to keep it.
@_cdecl("MPArmTimer")
public func MPArmTimer(_ timerID: UnsafeMutableRawPointer?, _ expirationTime: UnsafeMutableRawPointer?, _ options: UInt32) -> Int32 {
    guard let expirationTime else { return TaskStatus.parameter }
    let isKept = options & 1 != 0, isDelta = options & 2 != 0, isDuration = options & 4 != 0
    let due = switch (isDuration, isDelta) {
    case (true, _): mach_absolute_time() + clockRate.ticks(nanoseconds: DurationMath.nanoseconds(expirationTime.loadUnaligned(as: Int32.self)))
    case (_, true): mach_absolute_time() &+ expirationTime.loadUnaligned(as: UInt64.self)
    default: expirationTime.loadUnaligned(as: UInt64.self)
    }
    let own = number(timerID)
    return with(timerID, Timer.self) { world, timer in
        timer.due = due
        timer.number += 1
        let armed = timer.number
        world.timers.asyncAfter(deadline: DispatchTime(uptimeNanoseconds: max(clockRate.nanoseconds(ticks: due), 1)), qos: .userInteractive, flags: .enforceQoS) {
            TaskWorld.shared.with { world in
                guard let timer: Timer = world.object(own), timer.due != nil, timer.number == armed else { return }
                timer.due = nil
                if let target = timer.target, !target.isDeleted { world.tell(target, timer.message) }
                if !isKept { world.remove(own) }
            }
        }
        return 0
    }
}

/// Stops a timer, and gives how much time was left.
@_cdecl("MPCancelTimer")
public func MPCancelTimer(_ timerID: UnsafeMutableRawPointer?, _ timeRemaining: UnsafeMutableRawPointer?) -> Int32 {
    with(timerID, Timer.self) { _, timer in
        timeRemaining?.storeBytes(of: DurationMath.subtract(timer.due ?? 0, mach_absolute_time()), as: UInt64.self)
        timer.due = nil
        return 0
    }
}

/// Waits until a time.
@_cdecl("MPDelayUntil")
public func MPDelayUntil(_ expirationTime: UnsafeRawPointer?) -> Int32 {
    guard let expirationTime else { return TaskStatus.parameter }
    waitUntil(expirationTime.loadUnaligned(as: UInt64.self))
    return 0
}

// MARK: - Memory

/// A block of memory tasks can share; every block is one here.
@_cdecl("MPAllocate")
public func MPAllocate(_ size: UInt) -> UnsafeMutableRawPointer? { malloc(Int(clamping: size)) }

/// A block of memory at an address that is a multiple of a power of 2, clear if the options say so.
@_cdecl("MPAllocateAligned")
public func MPAllocateAligned(_ size: UInt, _ alignment: UInt8, _ options: UInt32) -> UnsafeMutableRawPointer? {
    let page = Int(getpagesize())
    let boundary = switch alignment {
    case 0..<4: 16
    case 4...16: 1 << Int(alignment)
    case 254: page
    default: 128
    }
    var block: UnsafeMutableRawPointer?
    let count = Int(clamping: size)
    guard posix_memalign(&block, boundary, max(count, 1)) == 0, let block else { return nil }
    let clear: UInt32 = 1
    if options & clear != 0 { memset(block, 0, count) }
    return block
}

/// Lets go of a block of memory.
@_cdecl("MPFree")
public func MPFree(_ object: UnsafeMutableRawPointer?) { free(object) }

/// How many bytes a block of memory has room for.
@_cdecl("MPGetAllocatedBlockSize")
public func MPGetAllocatedBlockSize(_ object: UnsafeMutableRawPointer?) -> UInt { UInt(malloc_size(object)) }

/// Copies bytes, which may overlap.
@_cdecl("MPBlockCopy")
public func MPBlockCopy(_ source: UnsafeMutableRawPointer?, _ destination: UnsafeMutableRawPointer?, _ size: UInt) {
    guard let source, let destination else { return }
    memmove(destination, source, Int(clamping: size))
}

/// Makes bytes 0.
@_cdecl("MPBlockClear")
public func MPBlockClear(_ address: UnsafeMutableRawPointer?, _ size: UInt) {
    guard let address else { return }
    memset(address, 0, Int(clamping: size))
}

// MARK: - Calls on the main task

/// Calls a function on the program's main thread, while its run loop runs, and waits for the result.
@_cdecl("MPRemoteCall")
public func MPRemoteCall(_ remoteProc: UnsafeRawPointer?, _ parameter: UnsafeMutableRawPointer?, _ context: UInt8) -> UnsafeMutableRawPointer? {
    guard let remoteProc else { return nil }
    let procedure = unsafeBitCast(remoteProc, to: RemoteProcedure.self)
    if pthread_main_np() != 0 { return procedure(parameter) }
    nonisolated(unsafe) let argument = parameter
    nonisolated(unsafe) var result: UnsafeMutableRawPointer?
    DispatchQueue.main.sync { result = procedure(argument) }
    return result
}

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
