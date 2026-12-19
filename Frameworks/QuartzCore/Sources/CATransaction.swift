import Foundation

// The settings of a transaction, kept as a stack. The implicit transaction
// is the one used when the stack is empty, and ends on the main queue after
// the turn in which it was first changed.
private struct TransactionState {
    var values: [String: Any] = [:]
    var completion: (() -> Void)?
}

private enum Transactions {
    nonisolated(unsafe) static var stack: [TransactionState] = []
    nonisolated(unsafe) static var implicit = TransactionState()
    nonisolated(unsafe) static var implicitPending = false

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
            if let completion = done.completion { completion() }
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
        if let completion = done.completion { DispatchQueue.main.async(execute: completion) }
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
