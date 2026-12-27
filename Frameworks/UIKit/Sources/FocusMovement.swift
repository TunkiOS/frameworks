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
            // Tab leaves for another group.
            let rightToLeft = root.effectiveUserInterfaceLayoutDirection == .rightToLeft
            let groups = places.map(\.candidate)
            target = origin.map { FocusSearch.acrossGroups(from: group(of: $0), forward: direction == .next, among: groups, rightToLeft: rightToLeft) }
                ?? FocusSearch.acrossGroups(from: nil, forward: direction == .next, among: groups, rightToLeft: rightToLeft)
        }
        guard var destination = places.first(where: { $0.candidate.id == target })?.item else {
            if let focused {
                NotificationCenter.default.post(name: UIFocusSystem.movementDidFailNotification, object: system,
                                                userInfo: [UIFocusSystem.focusUpdateContextUserInfoKey: context(from: focused, to: nil, heading: heading)])
            }
            return false
        }
        // Tab into a list goes where the list prefers.
        if !isArrow, let list = FocusTree.ancestors(of: destination).lazy.compactMap({ $0 as? any ListFocusing }).first, group(of: list) == group(of: destination),
           origin.map({ !FocusTree.ancestors(of: $0).contains { $0 === list } }) ?? true {
            destination = item(preferredBy: list) ?? destination
        }
        // An environment that refuses the move has still dealt with the key.
        _ = focus(destination, in: system, heading: heading)
        return true
    }

    // MARK: Requests

    /// The item an environment leads to: that of its first preferred environment that has one, else the environment
    /// itself when it can have focus, else the item inside it whose group asks for focus most, or that comes first. When
    /// that item is in a controller or a list inside the environment, the controller or list says where in it focus goes.
    ///
    /// After a transition, or when the focused item went away, a controller that restores focus leads to the item it
    /// had focused last.
    static func item(preferredBy environment: any UIFocusEnvironment, restoring: Bool = false) -> (any UIFocusItem)? {
        var seen: Set<ObjectIdentifier> = []
        return item(preferredBy: environment, restoring: restoring, seen: &seen)
    }

    private static func item(preferredBy environment: any UIFocusEnvironment, restoring: Bool, seen: inout Set<ObjectIdentifier>) -> (any UIFocusItem)? {
        guard seen.insert(ObjectIdentifier(environment)).inserted else { return nil }
        if let window = environment as? UIWindow, let presented = presented(in: window) {
            return item(preferredBy: presented, restoring: restoring, seen: &seen)
        }
        if restoring, let controller = environment as? UIViewController, controller.restoresFocusAfterTransition,
           let last = controller.focusValues.last?.item, isAvailable(last) { return last }
        for preferred in environment.preferredFocusEnvironments {
            if let item = item(preferredBy: preferred, restoring: restoring, seen: &seen) { return item }
        }
        if let item = environment as? any UIFocusItem, isAvailable(item) { return item }
        guard let view = environment as? UIView ?? (environment as? UIViewController)?.viewIfLoaded else { return nil }
        let places = places(in: view, system: UIFocusSystem.__focusSystem(for: view))
        let first = FocusSearch.entry(of: places.map(\.candidate), rightToLeft: view.effectiveUserInterfaceLayoutDirection == .rightToLeft)
        guard let item = places.first(where: { $0.candidate.id == first })?.item else { return nil }
        let inside = FocusTree.ancestors(of: item).prefix { $0 !== environment }
        if let inner = inside.last(where: { $0 is UIViewController || $0 is any ListFocusing }) as? any UIFocusEnvironment,
           let better = self.item(preferredBy: inner, restoring: restoring, seen: &seen) { return better }
        return item
    }

    /// The controller presented last over a window's root controller.
    private static func presented(in window: UIWindow) -> UIViewController? {
        var last: UIViewController?
        while let next = (last ?? window.windowRecord.root)?.presentedViewController, next.viewIfLoaded?.window === window { last = next }
        return last
    }

    // MARK: Moving on

    /// Whether the focused item is a view or is inside it.
    static func isFocused(inside view: UIView) -> Bool {
        guard let focused = view.window?.windowScene?.focusSystem?.focusedItem else { return false }
        return FocusTree.ancestors(of: focused).contains { $0 === view }
    }

    /// Notes that a view is leaving its window, or is hidden. If the focused item is in it, focus moves on at the
    /// system's next update, to an item of the nearest environment around the view that has one.
    static func leaving(_ view: UIView) {
        guard let system = view.window?.windowScene?.focusSystem, let focused = system.focusedItem else { return }
        let environments = FocusTree.ancestors(of: focused)
        guard let index = environments.firstIndex(where: { $0 === view }) else { return }
        let around = environments.dropFirst(index + 1)
        if let list = around.first as? any ListFocusing, let path = list.focusPath(of: view) {
            list.listFocus.lost = path
            // The cell may come back at once for another row, which is not to have focus.
            system.focused = nil
        }
        system.moveOn(around.compactMap { ($0 as? any UIFocusEnvironment).map { WeakFocusEnvironment($0) } })
    }

    /// Notes that a view stays in place but is disabled, transparent or takes no interaction any more. If the focused
    /// item can no longer have focus for it, focus moves on as for one that left.
    static func becameUnavailable(_ view: UIView) {
        guard isFocused(inside: view), let focused = view.window?.windowScene?.focusSystem?.focusedItem, !isAvailable(focused) else { return }
        leaving(view)
    }

    /// Moves focus on from an item that went away. When there is nowhere to go, the next controller to appear is asked.
    static func moveOn(around environments: [WeakFocusEnvironment], in system: UIFocusSystem) {
        if let focused = system.focusedItem {
            guard !isAvailable(focused) else { return }
            system.focused = nil
        }
        let around = environments.compactMap(\.environment).filter { FocusTree.windowScene(of: $0) === system.scene }
        defer { for case let list as any ListFocusing in around { list.listFocus.lost = nil } }
        for environment in around {
            // The list has its new cells once it is laid out.
            if environment is any ListFocusing { (environment as? UIView)?.layoutIfNeeded() }
            if let item = item(preferredBy: environment, restoring: true), focus(item, in: system, heading: []) { return }
        }
        system.isWaiting = true
    }

    /// Lets focus come to a controller that appeared, if the focused item went away with nothing to go to, or if the
    /// controller covers it.
    static func appeared(_ controller: UIViewController) {
        guard let window = controller.viewIfLoaded?.window, let system = window.windowScene?.focusSystem,
              KeyDelivery.topController(in: window) === controller else { return }
        if system.focusedItem == nil {
            if system.isWaiting { system.moveOn([WeakFocusEnvironment(controller)]) }
        } else if let presented = presented(in: window), let view = presented.viewIfLoaded, !isFocused(inside: view) {
            system.requestFocusUpdate(to: presented)
        }
    }

    // MARK: Moving

    /// Gives an item focus, when every environment the item losing focus and the one gaining it are in lets it; the
    /// losing side is asked, and told, first. Then the item is scrolled into view and the first responder follows.
    /// Whether the item has focus.
    static func focus(_ item: any UIFocusItem, in system: UIFocusSystem, heading: UIFocusHeading) -> Bool {
        let previous = system.focusedItem
        guard previous !== item else { return true }
        // An item scrolled out of a list has a cell once the list scrolls to it.
        if let offscreen = item as? OffscreenCell {
            guard let cell = offscreen.cell else { return false }
            return focus(cell, in: system, heading: heading)
        }
        let context = context(from: previous, to: item, heading: heading)
        var environments: [any UIFocusEnvironment] = []
        for environment in (previous.map { FocusTree.ancestors(of: $0) } ?? []) + FocusTree.ancestors(of: item) {
            guard let environment = environment as? any UIFocusEnvironment, !environments.contains(where: { $0 === environment }) else { continue }
            environments.append(environment)
        }
        guard environments.allSatisfy({ $0.shouldUpdateFocus(in: context) }) else { return false }
        system.focused = item
        system.isWaiting = false
        system.latestInGroup[group(of: item)] = WeakFocusItem(item)
        let coordinator = UIFocusAnimationCoordinator()
        for environment in environments { environment.didUpdateFocus(in: context, with: coordinator) }
        for case let controller as UIViewController in FocusTree.ancestors(of: item) { controller.focusValues.last = WeakFocusItem(item) }
        for cell in [previous, item] {
            (cell as? UITableViewCell)?.setNeedsUpdate()
            (cell as? UICollectionViewCell)?.setNeedsUpdate()
        }
        for case let list as any ListFocusing in environments { list.focusMoved(context) }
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
        let context = UIFocusUpdateContext.blank()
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
            // The arrows go on to cells that are scrolled out of sight.
            if let list = view as? any ListFocusing, let origin, FocusTree.ancestors(of: origin).contains(where: { $0 === list }), let frame = frame(of: origin) {
                for cell in list.offscreenCells(around: list.convert(frame, from: nil)) where cell.canBecomeFocused {
                    add(cell, list.convert(cell.frame, to: nil))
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
