// Multiprocessing Services: tasks, which are threads of the system's, and what they share. The objects' rules are
// in TaskObjects.swift; here are the IDs that name them, the waiting, the threads and the timers.
import Dispatch
import Foundation
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Android)
import Android
#endif

#if canImport(Glibc)
// The Swift module of the C library doesn't have malloc.h.
@_silgen_name("malloc_usable_size")
private func malloc_usable_size(_ block: UnsafeMutableRawPointer?) -> Int
#endif

/// Every object by its ID, and those who wait. Everything private here is reached with `guardian` held.
public final class TaskWorld: @unchecked Sendable {

    public typealias TaskProcedure = @convention(c) (UnsafeMutableRawPointer?) -> Int32
    public typealias RemoteProcedure = @convention(c) (UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?

    /// The program's.
    public static let shared = TaskWorld()

    /// A task.
    private final class Task: TaskObject {
        /// Whether MPCreateTask made it, and not the program in another way.
        let isPreemptive: Bool
        var queue: TaskQueue?
        var words: (UInt, UInt) = (0, 0)
        var isTerminated = false
        var storage: [UInt: UInt] = [:]

        init(isPreemptive: Bool) { self.isPreemptive = isPreemptive }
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

    private let guardian = SystemLock()
    private var objects: [UInt: (object: TaskObject, changed: SystemCondition)] = [:]
    private var ids: [ObjectIdentifier: UInt] = [:]
    private var lastID: UInt = 0x100
    private var storageIndexes: Set<UInt> = []
    private var lastStorageIndex: UInt = 0x100
    /// Each thread's own task.
    private let currentTask: pthread_key_t
    private let timers = DispatchQueue(label: "CarbonCore.Multiprocessing.timers", qos: .userInteractive)

    private init() {
        var key = pthread_key_t()
        // A task that ends in any way is forgotten.
        pthread_key_create(&key) { value in
            let world = TaskWorld.shared, id = UInt(bitPattern: value)
            world.locked { world.remove(id) }
        }
        currentTask = key
    }

    private func locked<Result>(_ body: () -> Result) -> Result {
        guardian.lock()
        defer { guardian.unlock() }
        return body()
    }

    private func add(_ object: TaskObject) -> UInt {
        lastID += 1
        objects[lastID] = (object, SystemCondition())
        ids[ObjectIdentifier(object)] = lastID
        return lastID
    }

    private func object<Kind: TaskObject>(_ id: UInt, as kind: Kind.Type = Kind.self) -> Kind? { objects[id]?.object as? Kind }

    /// Does something with an object, or gives kMPInvalidIDErr.
    private func with<Kind: TaskObject>(_ id: UInt, _ kind: Kind.Type, _ body: (Kind) -> Int32) -> Int32 {
        locked { object(id, as: kind).map(body) ?? TaskStatus.badID }
    }

    /// Forgets an object, and lets those who wait for it go.
    private func remove(_ id: UInt) {
        guard let entry = objects.removeValue(forKey: id) else { return }
        entry.object.isDeleted = true
        ids[ObjectIdentifier(entry.object)] = nil
        entry.changed.broadcast()
    }

    /// Wakes those who wait for an object, after it changed.
    private func changed(_ object: TaskObject) {
        if let id = ids[ObjectIdentifier(object)] { objects[id]?.changed.broadcast() }
    }

    /// Takes something from an object, waiting for as long as a duration for it to be there.
    private func take<Kind: TaskObject>(_ id: UInt, _ timeout: Int32, as kind: Kind.Type, _ attempt: (Kind) -> Bool) -> Int32 {
        locked {
            guard let entry = objects[id], let object = entry.object as? Kind else { return TaskStatus.badID }
            if attempt(object) { return 0 }
            guard timeout != 0 else { return TaskStatus.timeout }
            let end = timeout == DurationMath.forever ? nil : MachineClock.nanoseconds + DurationMath.nanoseconds(timeout)
            while true {
                if let end {
                    let now = MachineClock.nanoseconds
                    guard now < end else { return TaskStatus.timeout }
                    entry.changed.wait(guardian, atMost: end - now)
                } else {
                    entry.changed.wait(guardian)
                }
                if object.isDeleted { return TaskStatus.deleted }
                if attempt(object) { return 0 }
            }
        }
    }

    /// Tells an object something: a message for a queue, flags for an event group, or that a semaphore or a
    /// notification is to be signalled.
    private func tell(_ object: TaskObject, _ message: TaskMessage) {
        switch object {
        case let queue as TaskQueue: queue.post(message)
        case let event as TaskEvent: event.set(UInt32(truncatingIfNeeded: message.first))
        case let semaphore as TaskSemaphore: _ = semaphore.signal()
        case let notification as TaskNotification: notification.cause().forEach(changed)
        default: break
        }
        changed(object)
    }

    // MARK: Objects of every kind

    /// The kinds that a program makes and deletes.
    public enum Kind: Sendable { case queue, region, event, notification, timer, semaphore }

    /// Makes an object and gives its ID.
    public func make(_ kind: Kind) -> UInt {
        let object = switch kind {
        case .queue: TaskQueue()
        case .region: TaskRegion()
        case .event: TaskEvent()
        case .notification: TaskNotification()
        case .timer: Timer()
        // One that counts as far as it can.
        case .semaphore: TaskSemaphore(most: .max, count: 0)!
        } as TaskObject
        return locked { add(object) }
    }

    /// Makes a semaphore with a count, and the most the count can be; nil if it is more.
    public func makeSemaphore(most: UInt, count: UInt) -> UInt? {
        TaskSemaphore(most: most, count: count).map { semaphore in locked { add(semaphore) } }
    }

    /// Deletes an object of a kind. Tasks that wait for it get kMPDeletedErr.
    public func delete(_ id: UInt, _ kind: Kind) -> Int32 {
        let type = switch kind {
        case .queue: TaskQueue.self
        case .region: TaskRegion.self
        case .event: TaskEvent.self
        case .notification: TaskNotification.self
        case .timer: Timer.self
        case .semaphore: TaskSemaphore.self
        } as TaskObject.Type
        return locked {
            guard let entry = objects[id], Swift.type(of: entry.object) == type else { return TaskStatus.badID }
            remove(id)
            return 0
        }
    }

    // MARK: Tasks

    /// The calling task's ID. A thread the program made in another way gets one the first time it asks.
    private func current() -> UInt {
        let known = UInt(bitPattern: pthread_getspecific(currentTask))
        if known != 0 { return known }
        let made = add(Task(isPreemptive: false))
        pthread_setspecific(currentTask, UnsafeRawPointer(bitPattern: made))
        return made
    }

    public var currentID: UInt { locked { current() } }

    /// Starts a function as a task. When it ends, a message with two words of the caller's and its result goes to a
    /// queue.
    ///
    /// QUIRK: a task made suspended runs at once like any other. Observed on macOS 27.0; pinned by TestTasks.
    public func start(_ procedure: @escaping TaskProcedure, _ parameter: UnsafeMutableRawPointer?, stackSize: UInt, queue id: UInt, words: (UInt, UInt), _ made: (UInt) -> Void) -> Int32 {
        locked {
            let task = Task(isPreemptive: true)
            if id != 0 {
                task.queue = object(id)
                guard task.queue != nil else { return TaskStatus.badID }
            }
            task.words = words
            let own = add(task)
            // The new thread stops at the lock until its ID is where the program wants it.
            guard SystemThread.start(stackSize: Int(clamping: stackSize), {
                self.locked { _ = pthread_setspecific(self.currentTask, UnsafeRawPointer(bitPattern: own)) }
                self.finish(procedure(parameter))
            }) != nil else {
                remove(own)
                return TaskStatus.insufficient
            }
            made(own)
            return 0
        }
    }

    /// Ends the calling task with a result, which its queue hears of.
    private func finish(_ status: Int32) {
        locked {
            let own = UInt(bitPattern: pthread_getspecific(currentTask))
            guard let task = object(own, as: Task.self) else { return }
            if let queue = task.queue, !queue.isDeleted { tell(queue, TaskMessage(task.words.0, task.words.1, UInt(bitPattern: Int(status)))) }
            task.queue = nil
        }
    }

    /// Ends the calling task with a result.
    public func exit(_ status: Int32) -> Never {
        finish(status)
        SystemThread.end()
    }

    /// Asks a task to end.
    ///
    /// QUIRK: the task goes on until it ends by itself, with its own result; asking again is
    /// kMPInsufficientResourcesErr. Observed on macOS 27.0; pinned by TestTasks.
    public func terminate(_ id: UInt) -> Int32 {
        with(id, Task.self) { task in
            guard !task.isTerminated else { return TaskStatus.insufficient }
            task.isTerminated = true
            return 0
        }
    }

    public func yield() { SystemThread.yield() }

    /// Whether a task, or for 0 the calling one, is one `start` made.
    public func isPreemptive(_ id: UInt) -> Bool { locked { object(id == 0 ? current() : id, as: Task.self)?.isPreemptive == true } }

    /// Says how much of the processors a task should get, from 1 to 10000. Nothing comes of it here.
    public func setWeight(_ id: UInt, _ weight: UInt32) -> Int32 { with(id, Task.self) { _ in (1...10000).contains(weight) ? 0 : TaskStatus.parameter } }

    /// The task made after another one, or the first for 0; 0 after the last.
    public func task(after id: UInt) -> UInt { locked { objects.keys.filter { $0 > id && objects[$0]!.object is Task }.min() ?? 0 } }

    // MARK: Each task's own values

    /// Makes an index for a value each task has its own of.
    public func makeStorageIndex() -> UInt {
        locked {
            lastStorageIndex += 1
            storageIndexes.insert(lastStorageIndex)
            return lastStorageIndex
        }
    }

    /// Gives an index back.
    public func removeStorageIndex(_ index: UInt) -> Int32 { locked { storageIndexes.remove(index) == nil ? TaskStatus.insufficient : 0 } }

    /// Sets the calling task's value at an index.
    public func store(_ value: UInt, at index: UInt) -> Int32 {
        locked {
            guard storageIndexes.contains(index) else { return TaskStatus.insufficient }
            object(current(), as: Task.self)?.storage[index] = value
            return 0
        }
    }

    /// The calling task's value at an index, 0 until it is set.
    public func stored(at index: UInt) -> UInt { locked { storageIndexes.contains(index) ? object(current(), as: Task.self)?.storage[index] ?? 0 : 0 } }

    // MARK: Queues, semaphores, regions and events

    /// Puts a message on a queue.
    public func post(_ message: TaskMessage, to queue: UInt) -> Int32 {
        with(queue, TaskQueue.self) { queue in
            tell(queue, message)
            return 0
        }
    }

    /// Makes sure a queue has room for some messages, which it always has.
    public func reserve(_ queue: UInt) -> Int32 { with(queue, TaskQueue.self) { _ in 0 } }

    /// Takes the first message off a queue, waiting for one at most as long as a duration.
    public func waitForMessage(_ queue: UInt, _ timeout: Int32, _ found: (TaskMessage) -> Void) -> Int32 {
        take(queue, timeout, as: TaskQueue.self) { queue in
            guard let message = queue.take() else { return false }
            found(message)
            return true
        }
    }

    /// Adds one to a semaphore's count; kMPInsufficientResourcesErr when it is at its most.
    public func signal(_ semaphore: UInt) -> Int32 {
        with(semaphore, TaskSemaphore.self) { semaphore in
            defer { changed(semaphore) }
            return semaphore.signal()
        }
    }

    /// Takes one from a semaphore's count, waiting until it is above 0 at most as long as a duration.
    public func waitForSemaphore(_ semaphore: UInt, _ timeout: Int32) -> Int32 { take(semaphore, timeout, as: TaskSemaphore.self) { $0.take() } }

    /// Enters a region, waiting at most as long as a duration for the task in it to leave. A task can enter again.
    public func enter(_ region: UInt, _ timeout: Int32) -> Int32 {
        let thread = SystemThread.current
        return take(region, timeout, as: TaskRegion.self) { $0.enter(thread) }
    }

    /// Leaves a region, once for each time it was entered.
    public func leave(_ region: UInt) -> Int32 {
        let thread = SystemThread.current
        return with(region, TaskRegion.self) { region in
            defer { changed(region) }
            return region.exit(thread)
        }
    }

    /// Sets flags of an event group, beside those that are set.
    public func set(_ event: UInt, _ flags: UInt32) -> Int32 {
        with(event, TaskEvent.self) { event in
            event.set(flags)
            changed(event)
            return 0
        }
    }

    /// Takes the flags of an event group, which are clear after, waiting for one at most as long as a duration.
    public func waitForEvent(_ event: UInt, _ timeout: Int32, _ found: (UInt32) -> Void) -> Int32 {
        take(event, timeout, as: TaskEvent.self) { event in
            guard let flags = event.take() else { return false }
            found(flags)
            return true
        }
    }

    // MARK: Notifications and timers

    /// Adds a queue with a message, an event group with flags, or a semaphore to a notification.
    public func attach(_ id: UInt, to notification: UInt, _ message: TaskMessage) -> Int32 {
        with(notification, TaskNotification.self) { notification in
            guard let object: TaskObject = object(id) else { return TaskStatus.badID }
            return notification.attach(object, message) ? 0 : TaskStatus.badID
        }
    }

    /// Changes the message or the flags of what a notification already tells, by its kind: 4 for a queue, 5 for a
    /// semaphore and 9 for an event group.
    public func change(_ notification: UInt, kind: UInt32, _ message: TaskMessage) -> Int32 {
        with(notification, TaskNotification.self) { notification in
            let parts: [UInt32: TaskNotification.Part] = [4: .queue, 5: .semaphore, 9: .event]
            guard let part = parts[kind] else { return TaskStatus.parameter }
            return notification.change(part, message) ? 0 : TaskStatus.badID
        }
    }

    /// Tells everything a notification has.
    public func cause(_ notification: UInt) -> Int32 {
        with(notification, TaskNotification.self) { notification in
            notification.cause().forEach(changed)
            return 0
        }
    }

    /// Sets what a timer tells when it is due: a queue, an event group, a semaphore or a notification.
    public func setTarget(_ id: UInt, of timer: UInt, _ message: TaskMessage) -> Int32 {
        with(timer, Timer.self) { timer in
            guard let target: TaskObject = object(id) else { return TaskStatus.badID }
            timer.target = target
            timer.message = message
            return 0
        }
    }

    /// Starts a timer for a time in ticks. It is deleted when it is due unless it is to be kept.
    public func arm(_ id: UInt, at due: UInt64, isKept: Bool) -> Int32 {
        with(id, Timer.self) { timer in
            timer.due = due
            timer.number += 1
            let armed = timer.number
            timers.asyncAfter(deadline: DispatchTime(uptimeNanoseconds: max(MachineClock.rate.nanoseconds(ticks: due), 1)), qos: .userInteractive, flags: .enforceQoS) {
                self.locked {
                    guard let timer: Timer = self.object(id), timer.due != nil, timer.number == armed else { return }
                    timer.due = nil
                    if let target = timer.target, !target.isDeleted { self.tell(target, timer.message) }
                    if !isKept { self.remove(id) }
                }
            }
            return 0
        }
    }

    /// The same, for what MPArmTimer has: a time, a time from now or a duration, by the options.
    public func arm(_ id: UInt, _ time: UnsafeRawPointer, options: UInt32) -> Int32 {
        let isKept = options & 1 != 0, isDelta = options & 2 != 0, isDuration = options & 4 != 0
        let due = switch (isDuration, isDelta) {
        case (true, _): MachineClock.ticks + MachineClock.rate.ticks(nanoseconds: DurationMath.nanoseconds(time.loadUnaligned(as: Int32.self)))
        case (_, true): MachineClock.ticks &+ time.loadUnaligned(as: UInt64.self)
        default: time.loadUnaligned(as: UInt64.self)
        }
        return arm(id, at: due, isKept: isKept)
    }

    /// Stops a timer, and gives how much time was left, in ticks.
    public func cancel(_ timer: UInt, _ left: (UInt64) -> Void) -> Int32 {
        with(timer, Timer.self) { timer in
            left(DurationMath.subtract(timer.due ?? 0, MachineClock.ticks))
            timer.due = nil
            return 0
        }
    }

    // MARK: Calls on the main task

    /// Calls a function on the program's main thread, while its run loop runs, and waits for the result.
    public func callOnMain(_ procedure: @escaping RemoteProcedure, _ parameter: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? {
        if Thread.isMainThread { return procedure(parameter) }
        nonisolated(unsafe) let argument = parameter
        nonisolated(unsafe) var result: UnsafeMutableRawPointer?
        DispatchQueue.main.sync { result = procedure(argument) }
        return result
    }
}

/// Blocks of memory that tasks can share, which every block can.
public enum TaskMemory {

    public static func allocate(_ size: UInt) -> UnsafeMutableRawPointer? { malloc(Int(clamping: size)) }

    /// A block at an address that is a multiple of 2 to a power, or one of the numbers for a processor's cache line
    /// or a page.
    public static func allocate(_ size: UInt, alignment: UInt8, isClear: Bool) -> UnsafeMutableRawPointer? {
        let boundary = switch alignment {
        case 0..<4: 16
        case 4...16: 1 << Int(alignment)
        case 254: Int(getpagesize())
        default: 128
        }
        var block: UnsafeMutableRawPointer?
        let count = Int(clamping: size)
        guard posix_memalign(&block, boundary, max(count, 1)) == 0, let block else { return nil }
        if isClear { memset(block, 0, count) }
        return block
    }

    public static func free(_ block: UnsafeMutableRawPointer?) {
        #if canImport(Darwin)
        Darwin.free(block)
        #elseif canImport(Glibc)
        Glibc.free(block)
        #elseif canImport(Android)
        Android.free(block)
        #endif
    }

    /// How many bytes a block has room for.
    public static func size(_ block: UnsafeMutableRawPointer?) -> UInt {
        guard let block else { return 0 }
        #if canImport(Darwin)
        return UInt(malloc_size(block))
        #else
        return UInt(malloc_usable_size(block))
        #endif
    }

    /// Copies bytes, which may overlap.
    public static func copy(_ source: UnsafeMutableRawPointer?, to destination: UnsafeMutableRawPointer?, _ size: UInt) {
        guard let source, let destination else { return }
        memmove(destination, source, Int(clamping: size))
    }

    /// Makes bytes 0.
    public static func clear(_ address: UnsafeMutableRawPointer?, _ size: UInt) {
        guard let address else { return }
        memset(address, 0, Int(clamping: size))
    }
}
