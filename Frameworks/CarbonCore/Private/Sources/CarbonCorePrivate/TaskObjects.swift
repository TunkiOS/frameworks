// What Multiprocessing Services' tasks share: message queues, semaphores, event groups, critical regions and
// notifications. Each is only the state and the rules for changing it; whoever uses them holds a lock, and waits
// and tries again when something can't be taken yet.

/// What Multiprocessing Services' calls can come to.
public enum TaskStatus {
    public static let parameter: Int32 = -50
    public static let deleted: Int32 = -29295
    public static let timeout: Int32 = -29296
    public static let insufficient: Int32 = -29298
    public static let badID: Int32 = -29299
}

/// Three words a queue's message is made of.
public struct TaskMessage: Equatable, Sendable {
    public var first: UInt
    public var second: UInt
    public var third: UInt
    public init(_ first: UInt, _ second: UInt, _ third: UInt) {
        self.first = first
        self.second = second
        self.third = third
    }
}

/// Something tasks share, which an ID names.
open class TaskObject {
    /// Set when the object is deleted; those who wait for it then stop.
    public var isDeleted = false
    public init() {}
}

/// Messages, which come out in the order they went in.
public final class TaskQueue: TaskObject {
    private var messages: [TaskMessage] = []
    public func post(_ message: TaskMessage) { messages.append(message) }
    public func take() -> TaskMessage? { messages.isEmpty ? nil : messages.removeFirst() }
}

/// A count that waiting takes one from.
public final class TaskSemaphore: TaskObject {
    private let most: UInt
    private var count: UInt

    /// Nil when the count would start above the most it can be.
    public init?(most: UInt, count: UInt) {
        guard count <= most else { return nil }
        self.most = most
        self.count = count
    }

    public func signal() -> Int32 {
        guard count < most else { return TaskStatus.insufficient }
        count += 1
        return 0
    }

    public func take() -> Bool {
        guard count > 0 else { return false }
        count -= 1
        return true
    }
}

/// 32 flags that gather until someone takes them all.
public final class TaskEvent: TaskObject {
    private var flags: UInt32 = 0
    public func set(_ new: UInt32) { flags |= new }
    public func take() -> UInt32? {
        guard flags != 0 else { return nil }
        defer { flags = 0 }
        return flags
    }
}

/// A region one task is in at a time, as many times over as it likes.
public final class TaskRegion: TaskObject {
    private var owner: UInt = 0
    private var depth = 0

    public func enter(_ task: UInt) -> Bool {
        guard depth == 0 || owner == task else { return false }
        owner = task
        depth += 1
        return true
    }

    /// Leaves the region once. The task must be in it.
    public func exit(_ task: UInt) -> Int32 {
        guard depth > 0, owner == task else { return TaskStatus.insufficient }
        depth -= 1
        return 0
    }
}

/// Things to do together: a message for a queue, flags for an event group, and a signal for a semaphore.
public final class TaskNotification: TaskObject {
    public private(set) var queue: TaskQueue?
    public private(set) var event: TaskEvent?
    public private(set) var semaphore: TaskSemaphore?
    private var message = TaskMessage(0, 0, 0)
    private var flags: UInt32 = 0

    /// Which of its parts something is.
    public enum Part: Sendable { case queue, event, semaphore }

    /// Adds one of the three, or replaces it. For an event group the first word has the flags.
    public func attach(_ object: TaskObject, _ message: TaskMessage) -> Bool {
        switch object {
        case let object as TaskQueue: queue = object
        case let object as TaskEvent: event = object
        case let object as TaskSemaphore: semaphore = object; return true
        default: return false
        }
        return change(object is TaskQueue ? .queue : .event, message)
    }

    /// Changes what goes to a part that is there.
    public func change(_ part: Part, _ message: TaskMessage) -> Bool {
        switch part {
        case .queue where queue != nil: self.message = message
        case .event where event != nil: flags = UInt32(truncatingIfNeeded: message.first)
        case .semaphore where semaphore != nil: break
        default: return false
        }
        return true
    }

    /// Does all of it, and gives the objects that may have someone waiting.
    public func cause() -> [TaskObject] {
        queue?.post(message)
        event?.set(flags)
        _ = semaphore?.signal()
        return [queue, event, semaphore].compactMap { $0 }
    }
}
