import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// Where a section of a compositional layout that scrolls across the layout can be scrolled to, along that direction.
///
/// Offsets are where the part on show begins, in the coordinates the section's items are placed in, so that the section rests at
/// `start` before it is scrolled. The places a section stops at were observed on Mac Catalyst 27.0 by setting the offset of a
/// section of 12 groups and by scrolling to five of them in every direction, pinned by SectionScrollRoomTests.
public struct SectionScrollRoom: Equatable, Sendable {
    /// Where a group begins and ends.
    public struct Group: Equatable, Sendable {
        public var start, end: CGFloat

        public init(start: CGFloat, end: CGFloat) { (self.start, self.end) = (start, end) }
    }

    /// Where an item is wanted in the part on show.
    public enum Place: Sendable { case nearest, start, center, end }

    public var behavior: CompositionalOrthogonalScrolling
    /// Where the section's content begins, inside its insets, and how much of it is on show.
    public var start, length: CGFloat
    public var groups: [Group]

    public init(behavior: CompositionalOrthogonalScrolling, start: CGFloat, length: CGFloat, groups: [Group]) {
        (self.behavior, self.start, self.length, self.groups) = (behavior, start, length, groups)
    }

    /// The length of all groups with the space between them.
    public var contentLength: CGFloat { max(0, (groups.last?.end ?? start) - start) }

    /// The least and the greatest offset. Centered groups have the first and the last one in the middle there.
    public var range: ClosedRange<CGFloat> {
        if behavior == .groupPagingCentered, let first = groups.first, let last = groups.last {
            return centered(first)...max(centered(first), centered(last))
        }
        return start...max(start, start + contentLength - length)
    }

    /// The offset a section moves to when it is set to one: the nearest it stops at, which is any for continuous scrolling.
    public func settled(_ offset: CGFloat) -> CGFloat {
        let stop: CGFloat
        switch behavior {
        case .none, .continuous: stop = offset
        case .paging: stop = length > 0 ? start + ((offset - start) / length).rounded() * length : offset
        case .continuousGroupLeadingBoundary, .groupPaging: stop = nearest(to: offset) { $0.start } ?? offset
        case .groupPagingCentered: stop = nearest(to: offset, centered) ?? offset
        }
        return clamped(stop)
    }

    /// The offset that shows an item from `low` to `high` at a place. A section that turns pages turns to the one the edge is on.
    public func offset(showing low: CGFloat, _ high: CGFloat, at place: Place, from current: CGFloat) -> CGFloat {
        var place = place
        if behavior == .groupPagingCentered { place = .center }
        if place == .nearest {
            if low >= current, high <= current + length { return current }
            place = low < current ? .start : .end
        }
        func page(of edge: CGFloat) -> CGFloat { length > 0 ? clamped(start + ((edge - start) / length).rounded(.down) * length) : start }
        switch place {
        case .center: return settled(clamped((low + high - length) / 2))
        case .end: return behavior == .paging ? page(of: high - 0.5) : settled(clamped(high - length))
        case .start, .nearest: return behavior == .paging ? page(of: low) : settled(clamped(low))
        }
    }

    /// Where a drag that began at an offset ends, given where it would glide to and its speed there, in points a millisecond:
    /// one page or group on at most, except for continuous scrolling.
    public func end(ofDragFrom first: CGFloat, at offset: CGFloat, glidingTo target: CGFloat, velocity: CGFloat) -> CGFloat {
        switch behavior {
        case .none, .continuous: return target
        case .continuousGroupLeadingBoundary: return settled(target)
        case .paging, .groupPaging, .groupPagingCentered:
            let stops = self.stops
            guard let from = stops.indices.min(by: { abs(stops[$0] - first) < abs(stops[$1] - first) }) else { return target }
            var to = stops.indices.min { abs(stops[$0] - offset) < abs(stops[$1] - offset) } ?? from
            if abs(velocity) > 0.2, to == from { to += velocity > 0 ? 1 : -1 }
            return stops[min(max(to, from - 1, 0), from + 1, stops.count - 1)]
        }
    }

    /// The offsets a section that pages stops at, each once.
    private var stops: [CGFloat] {
        var found: [CGFloat] = []
        if behavior == .paging {
            guard length > 0 else { return [start] }
            found = stride(from: start, to: max(start + contentLength, start + 1), by: length).map(clamped)
        } else {
            found = groups.map { clamped(behavior == .groupPagingCentered ? centered($0) : $0.start) }
        }
        return found.reduce(into: []) { if $0.last != $1 { $0.append($1) } }
    }

    private func centered(_ group: Group) -> CGFloat { (group.start + group.end - length) / 2 }

    private func clamped(_ offset: CGFloat) -> CGFloat { min(max(offset, range.lowerBound), range.upperBound) }

    private func nearest(to offset: CGFloat, _ stop: (Group) -> CGFloat) -> CGFloat? {
        groups.map(stop).min { abs($0 - offset) < abs($1 - offset) }
    }
}
