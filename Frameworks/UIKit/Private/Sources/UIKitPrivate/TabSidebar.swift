import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

/// What a tab bar controller's sidebar lists, and when it shows.
public enum TabSidebar {
    /// The sidebar's width, as the system's on Mac Catalyst 27.0.
    public static let width: CGFloat = 286

    /// A tab or a group of tabs, by its place in the program's list.
    public struct Node: Equatable, Sendable {
        public var id: Int
        /// The tabs in a group, nil for a tab.
        public var children: [Node]?
        /// How many actions a group lists after its tabs.
        public var actions: Int
        /// Whether a group shows only its header.
        public var collapsed: Bool

        public init(id: Int, children: [Node]? = nil, actions: Int = 0, collapsed: Bool = false) {
            self.id = id
            self.children = children
            self.actions = actions
            self.collapsed = collapsed
        }
    }

    public enum Row: Equatable, Sendable {
        case tab(Int, level: Int)
        case group(Int, level: Int)
        /// An action of a group, by its place among them.
        case action(Int, group: Int, level: Int)
    }

    /// The rows for the tabs.
    ///
    /// QUIRK: the tabs outside groups come first, whatever their place, then each group with its tabs and its
    /// actions; observed on Mac Catalyst 27.0, pinned by `tabsComeBeforeGroups`.
    public static func rows(_ nodes: [Node], level: Int = 0) -> [Row] {
        var rows: [Row] = nodes.filter { $0.children == nil }.map { .tab($0.id, level: level) }
        for node in nodes {
            guard let children = node.children else { continue }
            rows.append(.group(node.id, level: level))
            guard !node.collapsed else { continue }
            rows += self.rows(children, level: level + 1)
            rows += (0..<node.actions).map { .action($0, group: node.id, level: level + 1) }
        }
        return rows
    }

    /// The order of a group's tabs after the user moved one of those shown to the place of another; the others stay where
    /// they are.
    public static func order(_ all: [String], shown: [String], from: Int, to: Int) -> [String] {
        guard shown.indices.contains(from), shown.indices.contains(to) else { return all }
        var moved = shown
        moved.insert(moved.remove(at: from), at: to)
        var next = moved.makeIterator()
        return all.map { shown.contains($0) ? next.next() ?? $0 : $0 }
    }

    /// Whether a controller can show its tabs in a sidebar: one made of tabs, on screen, in a regular width, whose
    /// mode does not ask for the tab bar alone.
    public static func isAvailable(hasTabs: Bool, onScreen: Bool, compact: Bool, tabBarOnly: Bool) -> Bool {
        hasTabs && onScreen && !compact && !tabBarOnly
    }
}
