import Foundation
import QuartzCorePrivate

// The settings of a transaction, kept as a stack. The implicit transaction
// is the one used when the stack is empty, and ends on the main queue after
// the turn in which it was first changed.
private struct TransactionState {
    var values: [String: Any] = [:]
    var completion: (() -> Void)?
    /// Names the transaction while animations hold its completion.
    var id = Transactions.makeID()
    /// How many animations added in the transaction have yet to finish.
    var holds = 0
}

private enum Transactions {
    nonisolated(unsafe) static var stack: [TransactionState] = []
    nonisolated(unsafe) static var implicit = TransactionState()
    nonisolated(unsafe) static var implicitPending = false
    /// Transactions that have ended but still wait for animations.
    nonisolated(unsafe) static var held: [Int: TransactionState] = [:]
    nonisolated(unsafe) private static var lastID = 0

    static func makeID() -> Int {
        lastID += 1
        return lastID
    }

    /// Runs the completion block of a transaction that has ended: now if no
    /// animation holds it, else when the last one lets go.
    static func finish(_ done: TransactionState) {
        if done.holds > 0 {
            held[done.id] = done
        } else if let completion = done.completion {
            DispatchQueue.main.async(execute: completion)
        }
    }

    static var current: TransactionState {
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

    static func endImplicitSoon() {
        guard !implicitPending else { return }
        implicitPending = true
        DispatchQueue.main.async {
            implicitPending = false
            let done = implicit
            implicit = TransactionState()
            if done.holds > 0 {
                held[done.id] = done
            } else if let completion = done.completion {
                completion()
            }
        }
    }
}

@objc @implementation
extension CATransaction {
    /// Starts a transaction inside the current one.
    @objc class func begin() { Transactions.stack.append(TransactionState()) }

    /// Ends the innermost explicit transaction; its completion block runs on the main queue.
    @objc class func commit() {
        guard let done = Transactions.stack.popLast() else { return }
        Transactions.finish(done)
    }

    /// Does nothing: nothing is deferred.
    /// Handles the animation events that are due now, which are otherwise handled on the main queue's next turn.
    @objc class func flush() { AnimationClock.tick() }
    /// Does nothing: the tree has one owner.
    @objc class func lock() {}
    /// Does nothing.
    @objc class func unlock() {}

    /// Whether implicit animations are off in the current transaction.
    @objc class var disableActions: Bool {
        get { Transactions.current.values["disableActions"] as? Bool ?? false }
        set { Transactions.current.values["disableActions"] = newValue }
    }

    /// The duration of implicit animations in the current transaction.
    @objc class var animationDuration: TimeInterval {
        get { Transactions.current.values["animationDuration"] as? TimeInterval ?? 0.25 }
        set { Transactions.current.values["animationDuration"] = newValue }
    }

    /// The block to run when the current transaction is done.
    @objc class var completionBlock: (() -> Void)? {
        get { Transactions.current.completion }
        set { Transactions.current.completion = newValue }
    }

    /// A value stored in the current transaction.
    @objc(valueForKey:) public override class func value(forKey key: String) -> Any? { Transactions.current.values[key] }
    /// Stores a value in the current transaction.
    @objc(setValue:forKey:) public override class func setValue(_ value: Any?, forKey key: String) { Transactions.current.values[key] = value }
}

/// How animations make the transaction they were added in wait: its
/// completion block runs after the last of them has finished or been removed.
enum TransactionHolds {
    /// Holds the current transaction's completion; the number to give back to `release`.
    static func take() -> Int {
        Transactions.current.holds += 1
        return Transactions.current.id
    }

    /// Lets go of a hold, running the completion block of a transaction that has ended and is now free.
    static func release(_ id: Int) {
        if let index = Transactions.stack.lastIndex(where: { $0.id == id }) {
            Transactions.stack[index].holds -= 1
        } else if Transactions.implicit.id == id {
            Transactions.implicit.holds -= 1
        } else if var waiting = Transactions.held[id] {
            waiting.holds -= 1
            if waiting.holds > 0 {
                Transactions.held[id] = waiting
            } else {
                Transactions.held[id] = nil
                if let completion = waiting.completion { DispatchQueue.main.async(execute: completion) }
            }
        }
    }
}
