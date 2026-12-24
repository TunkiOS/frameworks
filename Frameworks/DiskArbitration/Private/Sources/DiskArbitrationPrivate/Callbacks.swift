// What a session's program has asked to be told, kept in the order it is told in.

/// What a registered callback is for.
public enum CallbackKind: Sendable, Equatable {
    case appeared, disappeared, descriptionChanged, peek, mountApproval, unmountApproval, ejectApproval

    /// Whether it answers if something may happen, rather than being told that it did.
    public var isApproval: Bool { self == .mountApproval || self == .unmountApproval || self == .ejectApproval }
}

/// One registered callback: the function's address and the context given with it, and what it is to be told.
public struct Registration: Sendable, Equatable {
    public var kind: CallbackKind
    public var function: UInt, context: UInt
    /// The description a disk must have, or nil for every disk.
    public var pattern: [String: DescriptionValue]?
    /// The keys whose changes are to be told, for a description callback; nil for all.
    public var watched: [String]?
    /// Where a peek callback stands among the others: lower numbers are told first.
    public var order: Int

    /// A registration.
    public init(kind: CallbackKind, function: UInt, context: UInt, pattern: [String: DescriptionValue]? = nil, watched: [String]? = nil,
                order: Int = 0) {
        self.kind = kind
        self.function = function
        self.context = context
        self.pattern = pattern
        self.watched = watched
        self.order = order
    }
}

/// The callbacks of one session.
public struct Registry: Sendable {
    public private(set) var registrations: [Registration] = []

    /// A registry with nothing in it.
    public init() {}

    /// Adds a callback. Registering a function with a context a second time changes nothing.
    @discardableResult
    public mutating func register(_ registration: Registration) -> Bool {
        guard !registrations.contains(where: { $0.function == registration.function && $0.context == registration.context && $0.kind == registration.kind })
        else { return false }
        registrations.append(registration)
        return true
    }

    /// Takes a function with a context out, whatever it was registered for: approval callbacks when asked for
    /// those, the others otherwise.
    public mutating func unregister(function: UInt, context: UInt, approvals: Bool = false) {
        registrations.removeAll { $0.function == function && $0.context == context && $0.kind.isApproval == approvals }
    }

    /// The callbacks to tell of a disk that is there, in order: the peek callbacks by their order, then those
    /// for disks that appear, each in the order it was registered.
    public func arrivals(for description: [(key: String, value: DescriptionValue)]?) -> [Registration] {
        let fitting = registrations.filter { matches(description, $0.pattern) }
        let peeks = fitting.enumerated().filter { $0.element.kind == .peek }
            .sorted { ($0.element.order, $0.offset) < ($1.element.order, $1.offset) }.map(\.element)
        return peeks + fitting.filter { $0.kind == .appeared }
    }
}
