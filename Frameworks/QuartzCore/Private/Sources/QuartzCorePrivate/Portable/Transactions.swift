import Dispatch

// The settings of a transaction, kept as a stack. The implicit transaction
// is the one used when the stack is empty, and ends on the main queue after
// the turn in which it was first changed.
public struct TransactionState {
    public var values: [String: Any] = [:]
    public var completion: (() -> Void)?
    /// Names the transaction while animations hold its completion.
    public var id = Transactions.makeID()
    /// How many animations added in the transaction have yet to finish.
    public var holds = 0
}

/// When a transaction being committed calls a handler. The numbers are the system's; the order they come in is that of `order`.
public enum CommitPhase: Int, CaseIterable {
    case preLayout, postLayout, preCommit, postLayoutChanges, first, afterCommit

    /// The phases that come while the transaction is committed, first to last.
    public static let order: [CommitPhase] = [.first, .preLayout, .postLayoutChanges, .postLayout, .preCommit]
}

/// The stack of transactions and what is kept in the current one.
public enum Transactions {
    nonisolated(unsafe) private static var handlers: [CommitPhase: [() -> Void]] = [:]
    private static let afterCommits = DispatchQueue(label: "QuartzCore.afterCommit")

    /// Adds a handler that the outermost transaction calls once, when it is committed. One for a phase that has passed stays for the next commit.
    public static func addHandler(_ phase: CommitPhase, _ handler: @escaping () -> Void) {
        handlers[phase, default: []].append(handler)
        if stack.isEmpty { endImplicitSoon() }
    }

    /// Calls the handlers. Those of the last phase are called on a queue of their own.
    public static func callHandlers() {
        for phase in CommitPhase.order {
            for handler in handlers.removeValue(forKey: phase) ?? [] { handler() }
        }
        guard let last = handlers.removeValue(forKey: .afterCommit) else { return }
        nonisolated(unsafe) let work = last
        afterCommits.async { for handler in work { handler() } }
    }

    nonisolated(unsafe) fileprivate static var stack: [TransactionState] = []
    nonisolated(unsafe) fileprivate static var implicit = TransactionState()
    nonisolated(unsafe) private static var implicitPending = false
    /// Transactions that have ended but still wait for animations.
    nonisolated(unsafe) fileprivate static var held: [Int: TransactionState] = [:]
    nonisolated(unsafe) private static var lastID = 0

    fileprivate static func makeID() -> Int {
        lastID += 1
        return lastID
    }

    fileprivate static var current: TransactionState {
        get { stack.last ?? implicit }
        set {
            if stack.isEmpty {
                implicit = newValue
                endImplicitSoon()
            } else {
                stack[stack.count - 1] = newValue
            }
        }
    }

    private static func endImplicitSoon() {
        guard !implicitPending else { return }
        implicitPending = true
        DispatchQueue.main.async {
            implicitPending = false
            callHandlers()
            let done = implicit
            implicit = TransactionState()
            if done.holds > 0 {
                held[done.id] = done
            } else if let completion = done.completion {
                completion()
            }
        }
    }

    /// Runs the completion block of a transaction that has ended: now if no
    /// animation holds it, else when the last one lets go.
    private static func finish(_ done: TransactionState) {
        if done.holds > 0 {
            held[done.id] = done
        } else if let completion = done.completion {
            DispatchQueue.main.async(execute: completion)
        }
    }

    /// Starts a transaction inside the current one.
    public static func begin() { stack.append(TransactionState()) }

    /// Ends the innermost explicit transaction; its completion block runs on the main queue,
    /// once the animations added in it have finished.
    public static func commit() {
        if stack.count == 1 { callHandlers() }
        guard let done = stack.popLast() else { return }
        finish(done)
    }

    /// How many explicit transactions are open; 0 when only the implicit one is.
    public static var depth: Int { stack.count }

    /// A value stored in the current transaction.
    public static func value(forKey key: String) -> Any? { current.values[key] }

    /// Stores a value in the current transaction.
    public static func setValue(_ value: Any?, forKey key: String) { current.values[key] = value }

    /// The block to run when the current transaction is done.
    public static var completion: (() -> Void)? {
        get { current.completion }
        set { current.completion = newValue }
    }

    /// Holds the current transaction's completion; the number to give back to `release`.
    public static func hold() -> Int {
        current.holds += 1
        return current.id
    }

    /// Lets go of a hold, running the completion block of a transaction that has ended and is now free.
    public static func release(_ id: Int) {
        if let index = stack.lastIndex(where: { $0.id == id }) {
            stack[index].holds -= 1
        } else if implicit.id == id {
            implicit.holds -= 1
        } else if var waiting = held[id] {
            waiting.holds -= 1
            if waiting.holds > 0 {
                held[id] = waiting
            } else {
                held[id] = nil
                if let completion = waiting.completion { DispatchQueue.main.async(execute: completion) }
            }
        }
    }
}
