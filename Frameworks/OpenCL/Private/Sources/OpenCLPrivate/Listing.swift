/// A program's call for a list: how much room it has, and where it wants the list and the count.
public struct Listing: Equatable, Sendable {
    let capacity: UInt32
    let hasList: Bool, hasCount: Bool

    public init(capacity: UInt32, hasList: Bool, hasCount: Bool) {
        (self.capacity, self.hasList, self.hasCount) = (capacity, hasList, hasCount)
    }

    /// What is wrong with the call, or the failure that says there is nothing to list.
    public func failure(orNone none: Failure) -> Failure {
        let asksNothing = !hasList && !hasCount, hasNoRoom = hasList && capacity == 0
        return asksNothing || hasNoRoom ? .invalidValue : none
    }
}
