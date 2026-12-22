/// The transactions of a payment queue, each with a number of its own. They stay until the app finishes them.
public struct PaymentList: Sendable {
    /// With the values of SKPaymentTransactionState.
    @frozen public enum State: Int, Sendable {
        case purchasing, purchased, failed, restored, deferred
    }

    private var states: [(number: Int, state: State)] = []
    private var last = 0

    public init() {}

    /// The numbers from the oldest transaction on.
    public var transactions: [Int] { states.map(\.number) }

    public mutating func add() -> Int {
        last += 1
        states.append((last, .purchasing))
        return last
    }

    public func state(_ number: Int) -> State? { states.first { $0.number == number }?.state }

    /// Says how a purchase ended. It is false for a transaction that isn't there or that ended before.
    public mutating func end(_ number: Int, _ state: State) -> Bool {
        guard let index = states.firstIndex(where: { $0.number == number }), [.purchasing, .deferred].contains(states[index].state) else { return false }
        states[index].state = state
        return true
    }

    @frozen public enum Finish: Int, Sendable {
        case finished, notThere, purchasing
    }

    /// Removes a transaction, which must have ended.
    public mutating func finish(_ number: Int) -> Finish {
        guard let state = state(number) else { return .notThere }
        guard state != .purchasing else { return .purchasing }
        states.removeAll { $0.number == number }
        return .finished
    }
}
