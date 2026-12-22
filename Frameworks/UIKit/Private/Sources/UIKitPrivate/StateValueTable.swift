/// Values a control keeps for each state, such as a button's titles or a
/// slider's thumb images, and the rules for which one a state shows.
public struct StateValueTable<Value> {
    private var values: [UInt: Value] = [:]
    /// What a state with nothing of its own falls back to.
    public enum Fallback {
        /// The normal state's value.
        case normal
        /// Nothing.
        case none
        /// The button's rule: highlighted without selected falls back to highlighted, then to normal.
        case button
    }
    /// The rule this table follows.
    public let fallback: Fallback

    /// Makes an empty table following a rule.
    public init(fallback: Fallback) {
        self.fallback = fallback
    }

    /// Sets, or with nil removes, the value of a state.
    public mutating func set(_ value: Value?, for state: UInt) {
        values[state] = value
    }

    /// The value set for exactly this state.
    public func exact(_ state: UInt) -> Value? { values[state] }

    /// The value a state shows: its own, or what the rule falls back to.
    /// QUIRK: a button's highlighted and disabled state shows the highlighted value, while highlighted and selected shows the normal one; observed on Mac Catalyst 27.0 through UIButton.titleForState:, pinned by runButtonTests.
    public func value(for state: UInt) -> Value? {
        if let own = values[state] { return own }
        switch fallback {
        case .none:
            return nil
        case .normal:
            return values[0]
        case .button:
            if state & ControlFlags.highlightedBit != 0, state & ControlFlags.selectedBit == 0, let highlighted = values[ControlFlags.highlightedBit] {
                return highlighted
            }
            return values[0]
        }
    }

    /// Whether no state has a value.
    public var isEmpty: Bool { values.isEmpty }
}
