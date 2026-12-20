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
        AnimationClock.tick()
        LayerCommits.commit()
    }
    /// Does nothing: the tree has one owner.
    @objc class func lock() {}
    /// Does nothing.
    @objc class func unlock() {}

    /// Whether implicit animations are off in the current transaction.
    @objc class var disableActions: Bool {
        get { Transactions.value(forKey: "disableActions") as? Bool ?? false }
        set { Transactions.setValue(newValue, forKey: "disableActions") }
    }

    /// The duration of implicit animations in the current transaction.
    @objc class var animationDuration: TimeInterval {
        get { Transactions.value(forKey: "animationDuration") as? TimeInterval ?? 0.25 }
        set { Transactions.setValue(newValue, forKey: "animationDuration") }
    }

    /// The block to run when the current transaction is done.
    @objc class var completionBlock: (() -> Void)? {
        get { Transactions.completion }
        set { Transactions.completion = newValue }
    }

    /// A value stored in the current transaction.
    @objc(valueForKey:) public override class func value(forKey key: String) -> Any? { Transactions.value(forKey: key) }
    /// Stores a value in the current transaction.
    @objc(setValue:forKey:) public override class func setValue(_ value: Any?, forKey key: String) { Transactions.setValue(value, forKey: key) }
}
