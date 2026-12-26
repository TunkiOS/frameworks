#if canImport(CoreGraphics)
import CoreGraphics
#else
import Foundation
#endif

/// Which items of a scrolling list a data source is told to prepare before they show, and which it is told are
/// no longer expected.
///
/// QUIRK: where the calls fall was observed on Mac Catalyst 27.0 with a flow layout of 100-point items in a
/// 440-point high collection view, by logging the prefetching data source while the offset moved: nothing is
/// asked at the first layout; a scroll asks for the lines that end within about three quarters of a view's
/// length past the visible ones, the nearest line first and each line in order; a turn first cancels what was
/// asked for and did not show, then asks the other way. Pinned by `PrefetchWindowTests`.
public struct PrefetchWindow: Equatable, Sendable {
    /// An item and the span it takes along the scrolling direction.
    public struct Item: Equatable, Sendable {
        public var path: RowPath
        public var low: CGFloat
        public var high: CGFloat

        public init(path: RowPath, low: CGFloat, high: CGFloat) {
            self.path = path
            self.low = low
            self.high = high
        }
    }

    /// The length asked for past the visible part, as a part of its length.
    public static let reach: CGFloat = 0.75

    /// What was asked for and has not shown.
    public private(set) var asked: Set<RowPath> = []
    private var offset: CGFloat?

    public init() {}

    /// Forgets everything, for new data.
    public mutating func reset() { self = PrefetchWindow() }

    /// The span past the visible one that a move to an offset asks for; nil when nothing moved.
    public func span(offset new: CGFloat, length: CGFloat) -> ClosedRange<CGFloat>? {
        guard let offset, offset != new, length > 0 else { return nil }
        return new > offset ? (new + length)...(new + length * (1 + Self.reach)) : (new - length * Self.reach)...new
    }

    /// Follows a move to an offset: what to cancel, then what to ask for.
    /// - Parameters:
    ///   - visible: The items on show.
    ///   - ahead: The items that meet the span `span(offset:length:)` gave.
    public mutating func move(to new: CGFloat, length: CGFloat, visible: Set<RowPath>, ahead: [Item]) -> (cancelled: [RowPath], fetched: [RowPath]) {
        let span = span(offset: new, length: length)
        let forward = new > (offset ?? new)
        offset = new
        asked.subtract(visible)
        guard let span else { return ([], []) }
        let wanted = ahead.filter { !visible.contains($0.path) && (forward ? $0.high <= span.upperBound : $0.low >= span.lowerBound) }
        let cancelled = asked.subtracting(wanted.map(\.path)).sorted()
        asked.subtract(cancelled)
        let fetched = wanted.filter { !asked.contains($0.path) }.sorted {
            $0.low == $1.low ? $0.path < $1.path : (forward ? $0.low < $1.low : $0.low > $1.low)
        }.map(\.path)
        asked.formUnion(fetched)
        return (cancelled, fetched)
    }
}
