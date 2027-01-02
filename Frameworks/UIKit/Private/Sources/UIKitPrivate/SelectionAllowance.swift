/// How many rows of a list can be selected, as set by two switches: one for selecting at all and one for several.
///
/// Turning several on allows selecting too, and turning selecting off turns several off.
public struct SelectionAllowance: Equatable, Sendable {
    public enum Amount: Equatable, Sendable {
        case none, one, several
    }

    /// Whether one was allowed by its own switch.
    private var allowsOne: Bool
    public private(set) var several = false

    public init(allowsOne: Bool) {
        self.allowsOne = allowsOne
    }

    public var amount: Amount { several ? .several : allowsOne ? .one : .none }

    /// Whether anything can be selected.
    public var any: Bool { amount != .none }

    public mutating func allowAny(_ allowed: Bool) {
        allowsOne = allowed
        if !allowed { several = false }
    }

    /// - Parameter leavesOne: whether one can be selected where several could, also if that was never allowed by itself.
    public mutating func allowSeveral(_ allowed: Bool, leavesOne: Bool = false) {
        if several && !allowed && leavesOne { allowsOne = true }
        several = allowed
    }

    /// Whether a table drops its selection as what it allows goes from one amount to another.
    public static func tableForgets(from old: Amount, to new: Amount, editing: Bool) -> Bool {
        old == .several && (new == .one || new == .none && editing)
    }

    /// Whether the selection stays as editing begins or ends, which it does only where several can be selected both before and in editing.
    public static func keepsSelection(beginning: Bool, normally: Amount, editing: Amount) -> Bool {
        beginning && normally == .several && editing == .several
    }
}
