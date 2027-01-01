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

    /// A group of a bar that one item can represent.
    public struct Group: Equatable, Sendable {
        /// The widths of its items, and of the one that represents it.
        public var items: [CGFloat], representative: CGFloat
        /// Groups of a lower priority leave first; of the same one, the last.
        public var priority: Double

        public init(items: [CGFloat], representative: CGFloat, priority: Double = 0) {
            (self.items, self.representative, self.priority) = (items, representative, priority)
        }
    }

    /// How groups show: as one item, or not at all. The others show their items.
    public struct Grouping: Equatable, Sendable {
        public var represented: Set<Int> = [], gone: Set<Int> = []
        /// Whether the overflow button shows.
        public var button = false
    }

    /// How the groups show in a bar that may have no room for all their items.
    ///
    /// QUIRK: the group that leaves first is its one item, and then nothing, before the next one changes; with no overflow
    /// button as long as the items that represent the groups would all fit without the title. They all show once a single
    /// group's items do not fit. Where not even they fit the button shows, beside the items of the groups that fit, or else
    /// beside the representing items that do. Observed on Mac Catalyst 27.0, pinned by `groupsOfANarrowBar` and
    /// runRepresentativeItemTests.
    ///
    /// - Parameter bare: the room when the title has none.
    public static func grouping(_ groups: [Group], room: CGFloat, bare: CGFloat, spacing: CGFloat, button: CGFloat,
                                always: Bool = false) -> Grouping {
        // The last of these leaves first.
        let order = groups.indices.sorted { (groups[$0].priority, -$0) > (groups[$1].priority, -$1) }
        func width(items: ArraySlice<Int>, single: ArraySlice<Int> = [], button shows: Bool) -> CGFloat {
            let widths = items.flatMap { groups[$0].items } + single.map { groups[$0].representative } + (shows ? [button] : [])
            return widths.reduce(0, +) + spacing * CGFloat(max(0, widths.count - 1))
        }
        if width(items: order[...], button: always) <= room { return Grouping(button: always) }
        let single = width(items: [], single: order[...], button: always) <= bare, shows = always || !single
        for count in order.indices.dropFirst().reversed() {
            if width(items: order[..<count], single: order[count...count], button: shows) <= (single ? room : bare) {
                return Grouping(represented: [order[count]], gone: Set(order[(count + 1)...]), button: shows)
            }
            if width(items: order[..<count], button: shows) <= (single ? room : bare) {
                return Grouping(gone: Set(order[count...]), button: shows)
            }
        }
        if single { return Grouping(represented: Set(order), button: always) }
        let count = order.indices.reversed().first { width(items: [], single: order[..<$0], button: true) <= bare } ?? 0
        return Grouping(represented: Set(order[..<count]), gone: Set(order[count...]), button: true)
    }
}
