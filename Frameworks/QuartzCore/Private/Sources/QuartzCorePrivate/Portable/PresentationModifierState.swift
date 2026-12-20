import class Foundation.NSLock

/// A value for a layer's key path that shows in place of the layer's own, or
/// added to it, while the modifier is on the layer: in how the layer
/// presents, not in its model. A value set shows at once, or, in a group,
/// when the group is flushed. Values are set from one thread while another
/// draws, so each modifier guards its own.
public final class PresentationModifierState {
    private let lock = NSLock()
    private var current: Any?
    private var presented: Any?
    private var isEnabled = true

    /// The key path of the layer the value is for.
    public let keyPath: String
    /// Whether the value is added to the layer's own instead of replacing it.
    public let additive: Bool
    /// The group whose flush shows the values set, if any.
    public let group: PresentationModifierGroupState?

    /// Makes a modifier that shows `value` at once, or at its group's first flush.
    public init(keyPath: String, value: Any?, additive: Bool, group: PresentationModifierGroupState? = nil) {
        self.keyPath = keyPath
        self.current = value
        self.additive = additive
        self.group = group
        group?.add(self)
    }

    /// The value last set.
    public var value: Any? { lock.withLock { current } }

    /// Whether the modifier takes part in presenting.
    public var enabled: Bool {
        get { lock.withLock { isEnabled } }
        set { lock.withLock { isEnabled = newValue } }
    }

    /// The value shown: the one last set, once the group is flushed; nil when it does not take part.
    public var shown: Any? { lock.withLock { isEnabled ? presented : nil } }

    /// Sets the value; without a group it shows at once. Whether what is shown changed.
    @discardableResult
    public func setValue(_ value: Any?) -> Bool {
        lock.withLock {
            current = value
            guard group == nil else { return false }
            presented = value
            return true
        }
    }

    /// Shows the value last set.
    public func show() { lock.withLock { presented = current } }

    /// Makes what is shown a value when the modifier goes onto a layer and has none yet.
    public func prepare() { lock.withLock { if group == nil || presented == nil { presented = current } } }
}

/// Modifiers whose values show together when the group is flushed.
public final class PresentationModifierGroupState {
    private let lock = NSLock()
    private var members: [PresentationModifierState] = []

    /// How many modifiers the group was made to hold.
    public var capacity: Int
    /// Whether flushing may wait for the next frame.
    public var updatesAsynchronously = true

    /// Makes an empty group.
    public init(capacity: Int = 0) { self.capacity = capacity }

    /// Puts a modifier in the group.
    public func add(_ modifier: PresentationModifierState) { lock.withLock { members.append(modifier) } }

    /// How many modifiers are in the group.
    public var count: Int { lock.withLock { members.count } }

    /// Shows the values last set on every modifier at once.
    public func flush() {
        let all = lock.withLock { members }
        for modifier in all { modifier.show() }
    }
}
