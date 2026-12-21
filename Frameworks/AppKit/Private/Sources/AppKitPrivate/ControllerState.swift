// What view controllers keep about each other: the children in order, the
// controllers one has presented and how, the defaults of split view items by
// behavior, and a page controller's place among its objects.

/// How a view controller was presented.
public enum PresentationKind: Equatable {
    case sheet
    case modalWindow
    /// Against a rectangle of a view: the `NSRectEdge` preferred and the `NSPopover.Behavior`.
    case popover(edge: Int, behavior: Int)
    /// By an animator object of the program's.
    case animator
}

/// The controllers one controller presented, in order, with how each was presented.
public struct PresentationList<Controller: AnyObject> {
    public private(set) var entries: [(controller: Controller, kind: PresentationKind)] = []

    public init() {}

    public var controllers: [Controller] { entries.map(\.controller) }

    /// Adds a presentation; a controller that is presented already is not presented again.
    public mutating func present(_ controller: Controller, as kind: PresentationKind) -> Bool {
        guard !entries.contains(where: { $0.controller === controller }) else { return false }
        entries.append((controller, kind))
        return true
    }

    /// Takes a presentation away and says how it was made, if it was.
    public mutating func dismiss(_ controller: Controller) -> PresentationKind? {
        guard let index = entries.firstIndex(where: { $0.controller === controller }) else { return nil }
        return entries.remove(at: index).kind
    }

    public func kind(of controller: Controller) -> PresentationKind? { entries.first { $0.controller === controller }?.kind }
}

/// Where an inserted child goes: the index kept inside the list.
public func clampedInsertionIndex(_ index: Int, count: Int) -> Int { max(0, min(index, count)) }

/// What a split view item starts with for its behavior: default 0, sidebar 1, content list 2, inspector 3.
/// QUIRK: the values are those the system's items report from their factory methods: a sidebar collapses, is at
/// least 144 thick, holds at 260, prefers 15% and springs open; a content list is at least 200, holds at 255 and
/// prefers 33%; an inspector collapses, is 270 thick at least and at most and holds at 261; only a sidebar collapses
/// when the window shrinks. Observed with NSSplitViewItem's factories on macOS 27.0.1; pinned by ControllerStateTests.
public struct SplitItemDefaults: Equatable {
    public var canCollapse = false
    public var minimumThickness = -1.0
    public var maximumThickness = -1.0
    public var holdingPriority: Float = 250
    public var preferredThicknessFraction = -1.0
    public var automaticMaximumThickness = -1.0
    public var isSpringLoaded = false
    public var canCollapseFromWindowResize = false
    public var revealsOnEdgeHoverInFullScreen = false

    public init() {}

    public static func behavior(_ behavior: Int) -> SplitItemDefaults {
        var item = SplitItemDefaults()
        switch behavior {
        case 1:
            (item.canCollapse, item.minimumThickness, item.holdingPriority, item.preferredThicknessFraction) = (true, 144, 260, 0.15)
            (item.automaticMaximumThickness, item.isSpringLoaded, item.canCollapseFromWindowResize) = (250, true, true)
            item.revealsOnEdgeHoverInFullScreen = true
        case 2:
            (item.minimumThickness, item.holdingPriority, item.preferredThicknessFraction, item.automaticMaximumThickness) = (200, 255, 0.33, 576)
        case 3:
            (item.canCollapse, item.minimumThickness, item.maximumThickness, item.holdingPriority) = (true, 270, 270, 261)
        default:
            break
        }
        return item
    }

    /// The item a sidebar toggle acts on: the first sidebar, or else the first item that can collapse.
    public static func sidebarIndex(behaviors: [Int], canCollapse: [Bool]) -> Int? {
        behaviors.firstIndex(of: 1) ?? canCollapse.firstIndex(of: true)
    }

    /// The item an inspector toggle acts on: the last inspector.
    public static func inspectorIndex(behaviors: [Int]) -> Int? { behaviors.lastIndex(of: 3) }
}

/// A page controller's objects and the selected one. In the history style, navigating to a new object drops the
/// objects after the selected one before adding it, as a browser's history does; the book and strip styles keep
/// the objects they were given.
public struct PageNavigation {
    /// `NSPageController.TransitionStyle`: stack history 0, stack book 1, horizontal strip 2.
    public var transitionStyle = 0
    public private(set) var count = 0
    public private(set) var selectedIndex = 0

    public init() {}

    /// The objects were replaced: the selection is kept inside them.
    public mutating func setCount(_ count: Int) {
        self.count = max(0, count)
        selectedIndex = self.count == 0 ? 0 : min(selectedIndex, self.count - 1)
    }

    /// Selects an index if it is one of the objects'; whether it changed.
    public mutating func select(_ index: Int) -> Bool {
        guard index >= 0, index < count, index != selectedIndex else { return false }
        selectedIndex = index
        return true
    }

    public var canGoBack: Bool { selectedIndex > 0 }
    public var canGoForward: Bool { selectedIndex + 1 < count }

    /// Where a new object goes when navigated to, and how many objects stay before it.
    public mutating func pushNew() -> (kept: Int, index: Int) {
        let kept = count == 0 ? 0 : selectedIndex + 1
        count = kept + 1
        selectedIndex = kept
        return (kept, kept)
    }
}
