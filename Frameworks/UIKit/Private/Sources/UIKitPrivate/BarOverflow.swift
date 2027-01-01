import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// Which items of a crowded bar leave it for the overflow button's menu.
public enum BarOverflow {
    /// An item that takes room in a bar.
    public struct Item: Equatable, Sendable {
        public var width: CGFloat
        /// Items of a lower priority leave first; of the same one, the last.
        public var priority: Double
        /// Whether it stays however crowded the bar is.
        public var stays: Bool

        public init(width: CGFloat, priority: Double = 0, stays: Bool = false) {
            self.width = width
            self.priority = priority
            self.stays = stays
        }
    }

    /// Which groups, each given as the indexes of its items and the width of the item that can represent it, are to be shown
    /// by that one so that all fits. The group whose items have the lowest priority goes first; of the same one, the last.
    ///
    /// All of them are when it is still not enough; `leaving` then says what goes behind the overflow button.
    public static func represented(_ items: [Item], groups: [(items: [Int], width: CGFloat)], room: CGFloat, spacing: CGFloat, button: CGFloat,
                                   always: Bool = false) -> Set<Int> {
        var chosen: Set<Int> = []
        func used() -> CGFloat {
            let gone = Set(chosen.flatMap { groups[$0].items })
            let widths = items.indices.filter { !gone.contains($0) }.map { items[$0].width } + chosen.map { groups[$0].width } + (always ? [button] : [])
            return widths.reduce(0, +) + spacing * CGFloat(max(0, widths.count - 1))
        }
        func priority(_ group: Int) -> Double { groups[group].items.map { items[$0].priority }.max() ?? 0 }
        let order = groups.indices.filter { !groups[$0].items.isEmpty }.sorted { (priority($0), -$0) < (priority($1), -$1) }
        for index in order {
            if used() <= room { break }
            chosen.insert(index)
        }
        return chosen
    }

    /// The indexes of the items that leave so that the others, and the overflow button, fit in the room there is.
    ///
    /// - Parameters:
    ///   - always: whether the button is there anyway, for a menu of its own.
    public static func leaving(_ items: [Item], room: CGFloat, spacing: CGFloat, button: CGFloat, always: Bool = false) -> Set<Int> {
        var left: Set<Int> = []
        func used() -> CGFloat {
            let kept = items.indices.filter { !left.contains($0) }.map { items[$0].width } + (always || !left.isEmpty ? [button] : [])
            return kept.reduce(0, +) + spacing * CGFloat(max(0, kept.count - 1))
        }
        let order = items.indices.filter { !items[$0].stays }.sorted { (items[$0].priority, -$0) < (items[$1].priority, -$1) }
        for index in order {
            if used() <= room { break }
            left.insert(index)
        }
        return left
    }
}
