import struct Foundation.CGFloat

/// The arithmetic of autoresizing, along one axis.
public enum Autoresizing {
    /// Where a span starts, and how long it is, once its container grew by `delta`.
    ///
    /// The span has a margin before it and one after it. Whichever of the
    /// leading margin, the length and the trailing margin are flexible share
    /// the change in proportion to their current sizes, equally if all of the
    /// flexible ones are empty. With none flexible, nothing moves. A negative
    /// margin or length counts as zero for the share, and the length never
    /// goes below zero.
    public static func resize(leading: CGFloat, length: CGFloat, trailing: CGFloat, by delta: CGFloat,
                       leadingFlexible: Bool, lengthFlexible: Bool, trailingFlexible: Bool) -> (start: CGFloat, length: CGFloat) {
        guard delta != 0 else { return (leading, length) }
        let flexible = [leadingFlexible, lengthFlexible, trailingFlexible]
        let sizes = [max(leading, 0), max(length, 0), max(trailing, 0)]
        let count = flexible.filter { $0 }.count
        guard count > 0 else { return (leading, length) }
        let total = zip(flexible, sizes).reduce(0) { $0 + ($1.0 ? $1.1 : 0) }
        func share(_ index: Int) -> CGFloat {
            guard flexible[index] else { return 0 }
            return total > 0 ? delta * sizes[index] / total : delta / CGFloat(count)
        }
        return (leading + share(0), max(length + share(1), 0))
    }
}
