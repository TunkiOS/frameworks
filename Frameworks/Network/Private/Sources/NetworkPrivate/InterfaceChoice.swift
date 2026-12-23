/// The kinds of interfaces, with the numbers of the C interface.
@frozen public enum InterfaceKind: UInt32, Sendable { case other, wifi, cellular, wired, loopback }

/// The interfaces that something may use.
public struct InterfaceRules: Equatable, Sendable {
    /// `other` if any will do.
    public var requiredKind = InterfaceKind.other
    public var requiredName: String?
    public private(set) var prohibitedKinds: [InterfaceKind] = []
    public var prohibitedNames: [String] = []
    /// Whether the interfaces with cellular links are out of the question.
    public var prohibitsExpensive = false

    public init() {}

    /// Each kind is there once.
    public mutating func prohibit(_ kind: InterfaceKind) { if !prohibitedKinds.contains(kind) { prohibitedKinds.append(kind) } }
    public mutating func clearProhibitedKinds() { prohibitedKinds = [] }

    /// Whether any interface does.
    public var isEmpty: Bool { self == InterfaceRules() }

    public func allow(_ name: String, _ kind: InterfaceKind) -> Bool {
        (requiredKind == .other || kind == requiredKind) && (requiredName == nil || name == requiredName) &&
            !prohibitedKinds.contains(kind) && !prohibitedNames.contains(name) && !(prohibitsExpensive && kind == .cellular)
    }
}

/// The addresses of a name in the order they are tried: the families take turns, and IPv6 has the first one (RFC 8305, section 4).
public func inTurns<Address>(_ six: [Address], _ four: [Address]) -> [Address] {
    (0..<max(six.count, four.count)).flatMap { index in [six, four].compactMap { $0.indices.contains(index) ? $0[index] : nil } }
}
