import Foundation

/// Which way focus moves.
public enum FocusDirection: Sendable {
    case up, down, left, right, next, previous, first, last
}

/// Something focus can go to: where it is, and the focus group it belongs to.
public struct FocusCandidate<ID: Hashable> {
    /// What the candidate is known by.
    public var id: ID
    /// Where it is, in a space all candidates share.
    public var frame: CGRect
    /// The name of its focus group; empty for the group of the whole window.
    public var group: String
    /// How much its group prefers it when focus comes in from another group.
    public var priority: Int
    /// Whether it only leads somewhere else, as a focus guide does. The keys that go through items in order
    /// pass it over.
    public var isGuide: Bool

    /// Makes a candidate.
    public init(id: ID, frame: CGRect, group: String = "", priority: Int = 0, isGuide: Bool = false) {
        self.id = id
        self.frame = frame
        self.group = group
        self.priority = priority
        self.isGuide = isGuide
    }
}

/// How focus finds its next place among the candidates.
public enum FocusSearch {
    /// The candidate an arrow key moves to: of those past the current one's edge that way and in line with it (their
    /// extents across the direction overlap), the nearest, and of equally near ones the best aligned. Nil when
    /// nothing is that way, or the direction is not one of the four.
    public static func nearest<ID>(from frame: CGRect, excluding current: ID?, direction: FocusDirection, among candidates: [FocusCandidate<ID>]) -> ID? {
        var best: (id: ID, gap: CGFloat, offset: CGFloat)?
        for candidate in candidates where candidate.id != current {
            let other = candidate.frame
            let gap: CGFloat, overlap: CGFloat, offset: CGFloat, ahead: Bool
            switch direction {
            case .left, .right:
                ahead = direction == .right ? other.midX > frame.midX && other.maxX > frame.maxX : other.midX < frame.midX && other.minX < frame.minX
                gap = direction == .right ? other.minX - frame.maxX : frame.minX - other.maxX
                overlap = min(frame.maxY, other.maxY) - max(frame.minY, other.minY)
                offset = abs(other.midY - frame.midY)
            case .up, .down:
                ahead = direction == .down ? other.midY > frame.midY && other.maxY > frame.maxY : other.midY < frame.midY && other.minY < frame.minY
                gap = direction == .down ? other.minY - frame.maxY : frame.minY - other.maxY
                overlap = min(frame.maxX, other.maxX) - max(frame.minX, other.minX)
                offset = abs(other.midX - frame.midX)
            default:
                return nil
            }
            guard ahead, overlap > 0 else { continue }
            let near = max(gap, 0)
            if let found = best, (found.gap, found.offset) <= (near, offset) { continue }
            best = (candidate.id, near, offset)
        }
        return best?.id
    }

    /// The candidates in reading order: rows from the top, each from its leading side. Two are in one row when
    /// they share half the height of the lower one or more.
    public static func readingOrder<ID>(_ candidates: [FocusCandidate<ID>], rightToLeft: Bool = false) -> [FocusCandidate<ID>] {
        let byTop = candidates.enumerated().sorted { ($0.element.frame.minY, $0.offset) < ($1.element.frame.minY, $1.offset) }.map(\.element)
        var rows: [(frame: CGRect, items: [FocusCandidate<ID>])] = []
        for candidate in byTop {
            if let row = rows.last {
                let shared = min(row.frame.maxY, candidate.frame.maxY) - max(row.frame.minY, candidate.frame.minY)
                if shared > 0, shared * 2 >= min(row.frame.height, candidate.frame.height) {
                    rows[rows.count - 1].items.append(candidate)
                    continue
                }
            }
            rows.append((candidate.frame, [candidate]))
        }
        return rows.flatMap { row in
            row.items.enumerated().sorted { one, other in
                let (a, b) = (one.element.frame, other.element.frame)
                if a.minX == b.minX && a.maxX == b.maxX { return one.offset < other.offset }
                return rightToLeft ? a.maxX > b.maxX : a.minX < b.minX
            }.map(\.element)
        }
    }

    /// The candidate a group gives focus to when it comes in from outside: the one of the highest priority, and
    /// of those the first in reading order.
    public static func entry<ID>(of group: [FocusCandidate<ID>], rightToLeft: Bool = false) -> ID? {
        var best: FocusCandidate<ID>?
        for candidate in readingOrder(group.filter { !$0.isGuide }, rightToLeft: rightToLeft) where best.map({ candidate.priority > $0.priority }) ?? true {
            best = candidate
        }
        return best?.id
    }

    /// The candidate Tab, or Shift-Tab, moves to: the entry of the group after or before the current one's, the
    /// groups being in the reading order of their first candidates and going round at the ends. With no current
    /// group it is the first group, or the last. Nil when there is no other group.
    public static func acrossGroups<ID>(from current: String?, forward: Bool, among candidates: [FocusCandidate<ID>], rightToLeft: Bool = false) -> ID? {
        var names: [String] = []
        for candidate in readingOrder(candidates.filter { !$0.isGuide }, rightToLeft: rightToLeft) where !names.contains(candidate.group) {
            names.append(candidate.group)
        }
        guard let index = current.flatMap({ names.firstIndex(of: $0) }) else {
            guard let name = forward ? names.first : names.last else { return nil }
            return entry(of: candidates.filter { $0.group == name }, rightToLeft: rightToLeft)
        }
        guard names.count > 1 else { return nil }
        let name = names[(index + (forward ? 1 : names.count - 1)) % names.count]
        return entry(of: candidates.filter { $0.group == name }, rightToLeft: rightToLeft)
    }
}
