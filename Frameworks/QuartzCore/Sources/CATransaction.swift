import Foundation
import QuartzCorePrivate

@objc @implementation
extension CATransaction {
    /// Starts a transaction inside the current one.
    @objc class func begin() { Transactions.begin() }

    /// Ends the innermost explicit transaction; its completion block runs on the main queue.
    @objc class func commit() {
        Transactions.commit()
        if Transactions.depth == 0 { LayerCommits.commit() }
    }

    /// Handles the animation events that are due now, which are otherwise handled on the main queue's next turn.
    @objc class func flush() {
        if Transactions.depth == 0 { Transactions.callHandlers() }
        AnimationClock.tick()
        LayerCommits.commit()
    }
    /// Does nothing: the tree has one owner.
    @objc class func lock() {}
    /// Does nothing.
    @objc class func unlock() {}

    /// Whether implicit animations are off in the current transaction.
    @objc class func disableActions() -> Bool { Transactions.value(forKey: "disableActions") as? Bool ?? false }
    /// Sets whether implicit animations are disabled.
    @objc(setDisableActions:) class func setDisableActions(_ value: Bool) { Transactions.setValue(value, forKey: "disableActions") }

    /// The duration of implicit animations in the current transaction.
    @objc class func animationDuration() -> CFTimeInterval { Transactions.value(forKey: "animationDuration") as? TimeInterval ?? 0.25 }
    /// Sets the default animation duration.
    @objc(setAnimationDuration:) class func setAnimationDuration(_ value: CFTimeInterval) { Transactions.setValue(value, forKey: "animationDuration") }

    /// The timing function of animations in the current transaction.
    @objc class func animationTimingFunction() -> CAMediaTimingFunction? { Transactions.value(forKey: "animationTimingFunction") as? CAMediaTimingFunction }
    /// Sets the default timing function.
    @objc(setAnimationTimingFunction:) class func setAnimationTimingFunction(_ value: CAMediaTimingFunction?) { Transactions.setValue(value, forKey: "animationTimingFunction") }

    /// The block to run when the current transaction is done.
    @objc class func completionBlock() -> (() -> Void)? { Transactions.completion }
    /// Sets the transaction completion block.
    @objc(setCompletionBlock:) class func setCompletionBlock(_ value: (() -> Void)?) { Transactions.completion = value }

    /// A value stored in the current transaction.
    @objc(valueForKey:) public override class func value(forKey key: String) -> Any? { Transactions.value(forKey: key) }
    /// Stores a value in the current transaction.
    @objc(setValue:forKey:) public override class func setValue(_ value: Any?, forKey key: String) { Transactions.setValue(value, forKey: key) }
}

// What CATransactionPrivate.m calls.

@_cdecl("CATransactionAddHandler")
func addTransactionHandler(_ phase: Int32, _ handler: @escaping @convention(block) () -> Void) -> Bool {
    guard let phase = CommitPhase(rawValue: Int(phase)) else { return false }
    Transactions.addHandler(phase, handler)
    return true
}

@_cdecl("CATransactionHold")
func holdTransaction() -> Int { Transactions.hold() }

@_cdecl("CATransactionRelease")
func releaseTransaction(_ transaction: Int) { Transactions.release(transaction) }
