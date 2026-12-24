/// The life of an assertion: it is taken at most once, and once it has ended it stays ended.
public struct Hold: Equatable, Sendable {
    public enum Phase: Equatable, Sendable {
        /// Made, and not taken yet.
        case fresh
        /// Taken.
        case held
        /// Ended or refused.
        case ended
    }
    /// Why an assertion wasn't taken. The codes are those of the assertion error domain.
    public enum Refusal: Equatable, Sendable {
        /// It has ended before.
        case ended
        /// It asks for nothing.
        case empty
        /// Its target isn't the process that asks, the only one that can be held here.
        case foreign

        public var code: Int { self == .ended ? 1 : 2 }
        public var reason: String {
            switch self {
            case .ended: "Assertion has already been invalidated"
            case .empty: "Cannot acquire an assertion with no attributes"
            case .foreign: "Only the process that asks can be the target here"
            }
        }
    }

    public private(set) var phase = Phase.fresh

    public init() {}

    /// Takes the assertion, or says why not. A refusal ends it; taking one that is held changes nothing.
    public mutating func acquire(attributeCount: Int, targetIsThisProcess: Bool) -> Refusal? {
        guard phase != .ended else { return .ended }
        let refusal: Refusal? = attributeCount == 0 ? .empty : targetIsThisProcess ? nil : .foreign
        phase = refusal == nil ? .held : .ended
        return refusal
    }
    /// Ends it.
    public mutating func end() { phase = .ended }
}
