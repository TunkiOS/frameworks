import Foundation

/// The arithmetic of autoresizing, along one axis.
public enum Autoresizing {
    /// A span in a container: where it starts, and how long it is.
    public struct Span: Equatable, Sendable {
        public var start, length: CGFloat

        public init(start: CGFloat, length: CGFloat) { (self.start, self.length) = (start, length) }

        /// The span as a view has it, its two ends moved back to whole pixels.
        ///
        /// QUIRK: both ends are rounded down, and the length is what is between them; observed on Mac Catalyst 27.0 with
        /// every mask over containers of 65 to 79 points at one, two and three pixels a point, pinned by `wholePixels` and
        /// runAutoresizedPixelTests.
        public func onPixels(scale: CGFloat) -> Span {
            guard scale > 0 else { return self }
            // A hair more, for an end that a sum of fractions leaves just short of its pixel.
            func down(_ value: CGFloat) -> CGFloat { (value * scale + 1e-6).rounded(.down) / scale }
            let first = down(start)
            return Span(start: first, length: down(start + length) - first)
        }
    }

    /// Where a span goes as its container changes from one length to another.
    ///
    /// Whichever of the margin before the span, its length and the margin after it are flexible divide what the others leave
    /// of the new container in proportion to their sizes, equally where those add up to nothing. With none flexible the span
    /// stays. Its length never goes below zero.
    ///
    /// QUIRK: a margin that is negative counts as such, and where two parts are flexible, the last one among them, the first
    /// takes everything when it was empty and the other was not: a view at the left edge whose two margins are flexible jumps
    /// to the right edge. Observed on Mac Catalyst 27.0, pinned by `emptyPartBesideAFullOne` and runAutoresizedPixelTests.
    public static func resize(_ span: Span, from old: CGFloat, to new: CGFloat, leadingFlexible: Bool, lengthFlexible: Bool,
                              trailingFlexible: Bool) -> Span {
        let parts: [(size: CGFloat, flexible: Bool)] = [(span.start, leadingFlexible), (span.length, lengthFlexible),
                                                        (old - span.start - span.length, trailingFlexible)]
        let flexible = parts.filter(\.flexible).map(\.size)
        guard let first = flexible.first else { return span }
        let total = flexible.reduce(0, +), room = total + new - old
        func share(_ index: Int) -> CGFloat {
            guard parts[index].flexible else { return parts[index].size }
            if trailingFlexible, flexible.count == 2, first == 0, total != 0 { return index == 2 ? 0 : room }
            return total == 0 ? room / CGFloat(flexible.count) : room * (parts[index].size / total)
        }
        return Span(start: share(0), length: max(0, share(1)))
    }
}
