// Where a toolbar's items go along its strip: each at its width with a gap
// between, flexible spaces and views that can grow sharing what is left, and
// the strip cut into sections where a separator follows a split view's
// divider.

/// The arrangement of a toolbar's items along its width.
public struct ToolbarLayout: Equatable, Sendable {
    /// One item, as the arrangement sees it.
    public enum Item: Equatable, Sendable {
        /// A button or a view: its width, the least it may shrink to and the most it may grow to.
        case fixed(width: Double, minimum: Double, maximum: Double)
        /// A gap of the standard size.
        case space
        /// A gap that takes the room left.
        case flexibleSpace
        /// The end of a section, at the position of a divider; nil when there is no divider to follow.
        case separator(at: Double?)
    }

    /// Where an item is.
    public struct Span: Equatable, Sendable {
        public var x: Double
        public var width: Double
        public init(x: Double, width: Double) { (self.x, self.width) = (x, width) }
    }

    /// The room between items, and at the ends.
    public static let gap = 8.0
    /// The width of a standard space.
    public static let spaceWidth = 8.0

    public var items: [Item]
    /// The items kept in the middle of the strip where they fit.
    public var centered: Set<Int>

    public init(items: [Item], centered: Set<Int> = []) {
        self.items = items
        self.centered = centered
    }

    /// The place of each item in a strip of the width; a separator has none.
    public func spans(width: Double) -> [Span?] {
        var spans = [Span?](repeating: nil, count: items.count)
        var start = Self.gap
        var section: [Int] = []
        for index in items.indices {
            guard case .separator(let position) = items[index] else { section.append(index); continue }
            guard let position else { continue }
            start = max(place(section, from: start, to: position, width: width, into: &spans), position + Self.gap)
            section = []
        }
        _ = place(section, from: start, to: width, width: width, into: &spans)
        return spans
    }

    /// Places a section's items and gives where they end.
    private func place(_ section: [Int], from start: Double, to end: Double, width: Double, into spans: inout [Span?]) -> Double {
        guard !section.isEmpty else { return start }
        var widths = section.map { index -> Double in
            switch items[index] {
            case .fixed(let width, _, _): return width
            case .space: return Self.spaceWidth
            case .flexibleSpace, .separator: return 0
            }
        }
        let gaps = Double(section.count - 1) * Self.gap
        var extra = end - Self.gap - start - gaps - widths.reduce(0, +)
        // Too wide: what can shrink does, the last first.
        for (place, index) in section.enumerated().reversed() where extra < 0 {
            guard case .fixed(_, let minimum, _) = items[index], minimum > 0 else { continue }
            let give = min(-extra, max(0, widths[place] - minimum))
            widths[place] -= give
            extra += give
        }
        // Room left: what can grow shares it, each to its most, then the flexible spaces.
        extra = max(0, extra)
        func room(_ place: Int) -> Double {
            guard case .fixed(_, let minimum, let maximum) = items[section[place]], minimum > 0 else { return 0 }
            return max(0, maximum - widths[place])
        }
        var growing = section.indices.filter { room($0) > 0 }
        while extra > 0.5, !growing.isEmpty {
            let each = extra / Double(growing.count)
            for place in growing {
                let give = min(each, room(place))
                widths[place] += give
                extra -= give
            }
            growing.removeAll { room($0) <= 0.5 }
        }
        let flexible = section.indices.filter { items[section[$0]] == .flexibleSpace }
        for place in flexible { widths[place] = extra / Double(flexible.count) }
        let middle = section.indices.filter { centered.contains(section[$0]) }
        var x = start
        for (place, index) in section.enumerated() {
            if place == middle.first, let last = middle.last {
                let group = widths[place...last].reduce(0, +) + Double(last - place) * Self.gap
                let rest = widths[place...].reduce(0, +) + Double(section.count - place - 1) * Self.gap
                x = max(x, min(width / 2 - group / 2, end - Self.gap - rest))
            }
            spans[index] = Span(x: x, width: widths[place])
            x += widths[place] + Self.gap
        }
        return x
    }
}
