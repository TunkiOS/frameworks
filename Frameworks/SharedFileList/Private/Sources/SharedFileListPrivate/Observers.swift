/// One registration to be told of a list's changes: where, with which function and what for it.
public struct Observer: Hashable, Sendable {
    /// The run loop the function is called on, as its address.
    public let runLoop: UInt
    /// The run loop mode it is called in.
    public let mode: String
    /// The function's address.
    public let callback: UInt
    /// What the function is handed back, as an address.
    public let context: UInt

    /// A registration from its four parts.
    public init(runLoop: UInt, mode: String, callback: UInt, context: UInt) {
        self.runLoop = runLoop
        self.mode = mode
        self.callback = callback
        self.context = context
    }
}

/// The registrations of one list, in the order they were made.
public struct Observers: Sendable {
    /// The registrations, oldest first.
    public private(set) var all: [Observer] = []

    /// No registrations.
    public init() {}

    /// Adds a registration. One that is already there is not added again.
    public mutating func add(_ observer: Observer) {
        if !all.contains(observer) { all.append(observer) }
    }

    /// Takes out the registration with the same four parts. False when there is none.
    public mutating func remove(_ observer: Observer) -> Bool {
        guard let at = all.firstIndex(of: observer) else { return false }
        all.remove(at: at)
        return true
    }
}
