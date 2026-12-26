import Foundation
import CoreGraphics
import UIKitPrivate

/// Moves focus: finds the item a key or a request leads to, asks the environments concerned, and tells them.
@MainActor
enum FocusMovement {
    /// An item focus could go to, or a guide that leads to one.
    private struct Place {
        let candidate: FocusCandidate<ObjectIdentifier>
        let item: any UIFocusItem
    }

    // MARK: Keys

    /// Moves focus in the window by a key. The arrows go to the nearest item that way in the same focus group and
    /// Tab to the next group. They go from a first responder that can have focus, even where an environment
    /// kept focus from following it, or else from the focused item; Tab with neither goes to the first group. False when there is nowhere to go, which observers are told when
    /// an item has focus.
    static func move(_ direction: FocusDirection, in window: UIWindow) -> Bool {
        guard let system = window.windowScene?.focusSystem else { return false }
        let focused = system.focusedItem.flatMap { FocusTree.window(of: $0) === window ? $0 : nil }
        let origin = window.windowRecord.firstResponder.flatMap { item(for: $0, besides: focused) } ?? focused
        let heading: UIFocusHeading = switch direction {
        case .up: .up; case .down: .down; case .left: .left; case .right: .right
        case .next: .next; case .previous: .previous; case .first: .first; case .last: .last
        }
        let root = KeyDelivery.topController(in: window)?.viewIfLoaded ?? window
        let isArrow = [.up, .down, .left, .right].contains(direction)
        var places = places(in: root, system: system, guidesFrom: isArrow ? origin : nil)
        let target: ObjectIdentifier?
        switch direction {
        case .up, .down, .left, .right:
            guard let origin, let frame = frame(of: origin) else { return false }
            let group = group(of: origin)
            let outside = Set(FocusTree.ancestors(of: origin).map { ObjectIdentifier($0) })
            places.removeAll { $0.candidate.group != group || outside.contains($0.candidate.id) }
            target = FocusSearch.nearest(from: frame, excluding: ObjectIdentifier(origin), direction: direction, among: places.map(\.candidate))
        default:
            let rightToLeft = root.effectiveUserInterfaceLayoutDirection == .rightToLeft
            let groups = places.map(\.candidate)
            target = origin.map { FocusSearch.acrossGroups(from: group(of: $0), forward: direction == .next, among: groups, rightToLeft: rightToLeft) }
                ?? FocusSearch.acrossGroups(from: nil, forward: direction == .next, among: groups, rightToLeft: rightToLeft)
        }
        guard let place = places.first(where: { $0.candidate.id == target }) else {
            if let focused {
                NotificationCenter.default.post(name: UIFocusSystem.movementDidFailNotification, object: system,
                                                userInfo: [UIFocusSystem.focusUpdateContextUserInfoKey: context(from: focused, to: nil, heading: heading)])
            }
            return false
        }
        // An environment that refuses the move has still dealt with the key.
        _ = focus(place.item, in: system, heading: heading)
        return true
    }

    // MARK: Requests

    /// The item an environment leads to: that of its first preferred environment that has one, else the environment
    /// itself when it can have focus, else the item inside it whose group asks for focus most, or that comes first.
    static func item(preferredBy environment: any UIFocusEnvironment) -> (any UIFocusItem)? {
        var seen: Set<ObjectIdentifier> = []
        return item(preferredBy: environment, seen: &seen)
    }

    private static func item(preferredBy environment: any UIFocusEnvironment, seen: inout Set<ObjectIdentifier>) -> (any UIFocusItem)? {
        guard seen.insert(ObjectIdentifier(environment)).inserted else { return nil }
        for preferred in environment.preferredFocusEnvironments {
            if let item = item(preferredBy: preferred, seen: &seen) { return item }
        }
        if let item = environment as? any UIFocusItem, isAvailable(item) { return item }
        guard let view = environment as? UIView ?? (environment as? UIViewController)?.viewIfLoaded else { return nil }
        let places = places(in: view, system: UIFocusSystem.__focusSystem(for: view))
        let first = FocusSearch.entry(of: places.map(\.candidate), rightToLeft: view.effectiveUserInterfaceLayoutDirection == .rightToLeft)
        return places.first { $0.candidate.id == first }?.item
    }

    // MARK: Moving

    /// Gives an item focus, when every environment the item losing focus and the one gaining it are in lets it; the
    /// losing side is asked, and told, first. Then the item is scrolled into view and the first responder follows.
    /// Whether the item has focus.
    static func focus(_ item: any UIFocusItem, in system: UIFocusSystem, heading: UIFocusHeading) -> Bool {
        let previous = system.focusedItem
        guard previous !== item else { return true }
        let context = context(from: previous, to: item, heading: heading)
        var environments: [any UIFocusEnvironment] = []
        for environment in (previous.map { FocusTree.ancestors(of: $0) } ?? []) + FocusTree.ancestors(of: item) {
            guard let environment = environment as? any UIFocusEnvironment, !environments.contains(where: { $0 === environment }) else { continue }
            environments.append(environment)
        }
        guard environments.allSatisfy({ $0.shouldUpdateFocus(in: context) }) else { return false }
        system.focused = item
        system.latestInGroup[group(of: item)] = WeakFocusItem(item)
        let coordinator = UIFocusAnimationCoordinator()
        for environment in environments { environment.didUpdateFocus(in: context, with: coordinator) }
        NotificationCenter.default.post(name: UIFocusSystem.didUpdateNotification, object: system,
                                        userInfo: [UIFocusSystem.focusUpdateContextUserInfoKey: context, UIFocusSystem.animationCoordinatorUserInfoKey: coordinator])
        show(item)
        moveFirstResponder(to: item, from: previous)
        coordinator._compatRunAnimations(withDuration: UIView.inheritedAnimationDuration)
        return true
    }

    /// Lets focus follow a view that became first responder by itself, as a text field does that is tapped. While
    /// nothing has focus nothing gets it: the keys start from the first responder then.
    static func follow(_ responder: UIResponder) {
        guard let view = responder as? UIView, view.window != nil, let system = UIFocusSystem.__focusSystem(for: view),
              let focused = system.focusedItem, let item = item(for: view, besides: focused) else { return }
        _ = focus(item, in: system, heading: [])
    }

    /// A first responder as the item focus should be at. Nil when it cannot have focus, and when the focused item is
    /// it or inside it, since the first responder of an item that takes no keys is a responder around the item.
    private static func item(for responder: UIResponder, besides focused: (any UIFocusItem)?) -> (any UIFocusItem)? {
        guard let item = responder as? any UIFocusItem, isAvailable(item) else { return nil }
        if let focused, FocusTree.ancestors(of: focused).contains(where: { $0 === item }) { return nil }
        return item
    }

    private static func context(from previous: (any UIFocusItem)?, to next: (any UIFocusItem)?, heading: UIFocusHeading) -> UIFocusUpdateContext {
        let context = UIFocusUpdateContext()
        context.previous = previous
        context.next = next
        context.heading = heading
        return context
    }

    /// Scrolls the scroll views around an item so that it can be seen.
    private static func show(_ item: any UIFocusItem) {
        let environments = FocusTree.ancestors(of: item)
        guard let frame = frame(of: item) else { return }
        for case let scroll as UIScrollView in environments.dropFirst() where scroll.isScrollEnabled {
            scroll.scrollRectToVisible(scroll.convert(frame, from: nil), animated: true)
        }
    }

    /// Makes the focused item, or the nearest responder up from it that accepts, the first responder. When there is
    /// none, an item that lost focus gives up being it.
    private static func moveFirstResponder(to item: any UIFocusItem, from previous: (any UIFocusItem)?) {
        var current = item as? UIResponder ?? FocusTree.ancestors(of: item).lazy.compactMap { $0 as? UIResponder }.first
        while let responder = current {
            if responder.canBecomeFirstResponder {
                _ = responder.becomeFirstResponder()
                return
            }
            current = responder.next
        }
        if let window = FocusTree.window(of: item), let first = window.windowRecord.firstResponder,
           first === previous || first is any UIFocusItem && (first as? any UIFocusItem)?.canBecomeFocused == true {
            _ = first.resignFirstResponder()
        }
    }

    // MARK: Places

    /// Whether an item can have focus now: it says so and, a view, it is in a window, seen, and takes touches, as
    /// is every view around it.
    static func isAvailable(_ item: any UIFocusItem) -> Bool {
        guard item.canBecomeFocused else { return false }
        let views = FocusTree.ancestors(of: item).compactMap { $0 as? UIView }
        return views.last is UIWindow && views.allSatisfy(takesPart)
    }

    private static func takesPart(_ view: UIView) -> Bool { !view.isHidden && view.alpha > 0.01 && view.isUserInteractionEnabled }

    /// Where an item is, in its window.
    private static func frame(of item: any UIFocusItem) -> CGRect? {
        if let view = item as? UIView { return view.window.map { _ in view.convert(view.bounds, to: nil) } }
        for environment in FocusTree.ancestors(of: item).dropFirst() {
            if let container = (environment as? any UIFocusEnvironment)?.focusItemContainer { return windowFrame(item.frame, in: container.coordinateSpace, near: item) }
        }
        return nil
    }

    private static func windowFrame(_ frame: CGRect, in space: any UICoordinateSpace, near item: any UIFocusEnvironment) -> CGRect {
        if let view = space as? UIView { return view.convert(frame, to: nil) }
        return FocusTree.window(of: item).map { space.convert(frame, to: $0) } ?? frame
    }

    /// The name of the nearest focus group around an item; empty for the window's own.
    private static func group(of item: any UIFocusEnvironment) -> String {
        for environment in FocusTree.ancestors(of: item) {
            if let name = (environment as? any UIFocusEnvironment)?.focusGroupIdentifier ?? nil { return name }
        }
        return ""
    }

    /// The items inside a view that can have focus and, with an origin, the focus guides that lead from it to one. An
    /// item's priority counts, and being the last its group had focused. Only the arrows go by guides, so a guide's
    /// own target is looked for without them, and guides that lead to each other come to an end.
    private static func places(in root: UIView, system: UIFocusSystem?, guidesFrom origin: (any UIFocusItem)? = nil) -> [Place] {
        var found: [Place] = []
        func add(_ item: any UIFocusItem, _ frame: CGRect) {
            let group = group(of: item)
            var priority = item.focusGroupPriority?.rawValue ?? 0
            if system?.latestInGroup[group]?.item === item { priority = max(priority, UIFocusGroupPriority.previouslyFocused.rawValue) }
            found.append(Place(candidate: FocusCandidate(id: ObjectIdentifier(item), frame: frame, group: group, priority: priority), item: item))
        }
        func visit(_ view: UIView) {
            for case let guide as UIFocusGuide in view.layoutGuides where origin != nil && guide.isEnabled {
                for case let target? in guide.preferredFocusEnvironments.map({ item(preferredBy: $0) }) where target !== origin {
                    let candidate = FocusCandidate(id: ObjectIdentifier(guide), frame: view.convert(guide.layoutFrame, to: nil),
                                                   group: group(of: view), isGuide: true)
                    found.append(Place(candidate: candidate, item: target))
                    break
                }
            }
            guard let container = view.focusItemContainer else { return }
            // Content outside a view that clips cannot be seen, except where scrolling brings it in.
            let area = view.clipsToBounds && !(view is UIScrollView) ? view.bounds : CGRect.infinite
            for item in container.focusItems(in: area) {
                if let inner = item as? UIView {
                    guard takesPart(inner) else { continue }
                    if inner.canBecomeFocused { add(inner, inner.convert(inner.bounds, to: nil)) }
                    visit(inner)
                } else if item.canBecomeFocused {
                    add(item, windowFrame(item.frame, in: container.coordinateSpace, near: item))
                }
            }
        }
        if takesPart(root) { visit(root) }
        return found
    }
}

extension FocusTree {
    /// The window an environment is in.
    static func window(of environment: any UIFocusEnvironment) -> UIWindow? {
        for item in ancestors(of: environment) {
            if let window = item as? UIWindow { return window }
            if let window = (item as? UIView)?.window ?? (item as? UIViewController)?.viewIfLoaded?.window { return window }
        }
        return nil
    }
}
