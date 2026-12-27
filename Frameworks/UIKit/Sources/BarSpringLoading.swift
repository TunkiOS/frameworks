import Foundation
import CoreGraphics
import UIKitPrivate

// Spring loading of the items in bars: an in-app drag held over one does what a tap on it does.
//
// QUIRK: `interactions` of a bar lists no spring-loaded interaction, whatever its items say, unlike a table's; observed
// on Mac Catalyst 27.0, pinned by runBarSpringLoadingTests. The bar gives a drag its interaction itself.

/// A bar with items that spring open under a drag.
protocol SpringLoadedBar: UIView {
    /// The item at a point that a drag held there opens.
    func springItem(at point: CGPoint) -> UIBarItem?
    /// Does what a tap on the item does.
    func springOpen(_ item: UIBarItem)
    /// The bar's interaction with drags, made when one first is over such an item.
    var barSpring: BarSpringLoading? { get set }
}

extension SpringLoadedBar {
    /// The interaction for a drag at a point of the bar, when an item there springs open.
    func springInteraction(at point: CGPoint) -> UISpringLoadedInteraction? {
        guard springItem(at: point) != nil else { return nil }
        if let barSpring { return barSpring.interaction }
        let made = BarSpringLoading(self)
        barSpring = made
        return made.interaction
    }
}

/// The interaction a bar gives to drags over its items.
final class BarSpringLoading {
    let interaction: UISpringLoadedInteraction

    init(_ bar: any SpringLoadedBar) {
        let choice = BarSpringChoice(bar)
        // The interaction keeps the choice, which keeps neither it nor the bar.
        interaction = UISpringLoadedInteraction(interactionBehavior: choice, interactionEffect: nil) { [weak choice] _, _ in choice?.open() }
        interaction.didMove(to: bar)
    }
}

/// Lets a drag held over one item of a bar open it, and starts over on another.
private final class BarSpringChoice: NSObject, UISpringLoadedInteractionBehavior {
    private weak var bar: (any SpringLoadedBar)?
    private weak var held: UIBarItem?

    init(_ bar: any SpringLoadedBar) { self.bar = bar }

    func open() { if let held { bar?.springOpen(held) } }

    func shouldAllow(_ interaction: UISpringLoadedInteraction, with context: any UISpringLoadedInteractionContext) -> Bool {
        guard let bar, let item = bar.springItem(at: context.location(in: bar)), held == nil || held === item else { return false }
        held = item
        return true
    }

    func interactionDidFinish(_ interaction: UISpringLoadedInteraction) { held = nil }
}

extension UITabBar: SpringLoadedBar, ItemPlacingBar {
    @nonobjc func springItem(at point: CGPoint) -> UIBarItem? {
        guard let item = item(at: point), item.isEnabled, item.springLoadedValue else { return nil }
        return item
    }

    @nonobjc func springOpen(_ item: UIBarItem) {
        if let item = item as? UITabBarItem { _ = _compatSelectItem(item) }
    }

    @nonobjc func frame(of item: UIBarItem) -> CGRect? {
        zip(list ?? [], itemFrames(standard)).first { $0.0 === item }.flatMap { $0.1.isEmpty ? nil : $0.1 }
    }
}

extension UIToolbar: SpringLoadedBar, ItemPlacingBar {
    @nonobjc func springItem(at point: CGPoint) -> UIBarItem? { drawnItem(at: point).flatMap { $0.item.springs ? $0.item : nil } }
    @nonobjc func springOpen(_ item: UIBarItem) { _ = (item as? UIBarButtonItem)?._compatPerformFromSender(self) }
    @nonobjc func frame(of item: UIBarItem) -> CGRect? { contentFrames(standard).first { $0.item === item }?.frame }
}

extension UINavigationBar: SpringLoadedBar, ItemPlacingBar {
    @nonobjc var barSpring: BarSpringLoading? {
        get { hosted.spring }
        set { hosted.spring = newValue }
    }
    @nonobjc func springItem(at point: CGPoint) -> UIBarItem? { drawnItem(at: point).flatMap { $0.item.springs ? $0.item : nil } }
    @nonobjc func springOpen(_ item: UIBarItem) { _ = (item as? UIBarButtonItem)?._compatPerformFromSender(self) }
    /// An item behind the overflow button is where that button is, as on Mac Catalyst 27.0.
    @nonobjc func frame(of item: UIBarItem) -> CGRect? {
        guard let row = rowLayout() else { return nil }
        let shown = row.overflowed.contains { $0 === item } ? ownItems.overflow : item
        return row.items.first { $0.item === shown }?.frame
    }
}

extension UIBarButtonItem {
    /// Whether a drag held over the item opens it.
    @nonobjc fileprivate var springs: Bool { springLoadedValue && isEnabled }
}
