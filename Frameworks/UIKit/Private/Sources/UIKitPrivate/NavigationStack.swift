/// What a navigation transition does. The raw values are those of
/// `UINavigationControllerOperation`.
public enum NavigationOperation: Int, Sendable {
    case none = 0
    case push = 1
    case pop = 2
}

/// A change from one stack of objects to another, compared by identity.
public struct NavigationStackChange<Element: AnyObject> {
    /// The new stack, with later repeats of an object dropped.
    public var stack: [Element]
    /// Objects of the old stack that are not in the new one, in old order.
    public var leaving: [Element]
    /// Objects of the new stack that were not in the old one, in new order.
    public var joining: [Element]
    /// Push when the new top was not in the old stack, pop when it was below
    /// the old top, none when the top stays.
    public var operation: NavigationOperation

    /// Compares two stacks.
    public init(from old: [Element], to new: [Element]) {
        var unique: [Element] = []
        for element in new where !unique.contains(where: { $0 === element }) { unique.append(element) }
        stack = unique
        leaving = old.filter { element in !unique.contains { $0 === element } }
        joining = unique.filter { element in !old.contains { $0 === element } }
        switch (old.last, unique.last) {
        case let (oldTop?, newTop?) where oldTop === newTop: operation = .none
        case (_, nil): operation = old.isEmpty ? .none : .pop
        case let (_, newTop?): operation = old.contains { $0 === newTop } ? .pop : .push
        }
    }

    /// What `popToViewController:` takes off: everything above the element,
    /// or nil when it is not in the stack.
    public static func above(_ element: Element, in stack: [Element]) -> [Element]? {
        guard let index = stack.firstIndex(where: { $0 === element }) else { return nil }
        return Array(stack[(index + 1)...])
    }
}

/// The navigation items a bar shows for a stack: one per controller, root
/// first, the top one last.
public enum NavigationItems {
    /// The item before the top one, which the back button returns to.
    public static func backItem<Item>(of items: [Item]) -> Item? {
        items.count >= 2 ? items[items.count - 2] : nil
    }
}
