import UIKitPrivate
import Foundation

// Spring loading of a table's rows and a collection view's items: a drag held over one highlights it and then selects
// it, as a tap would.

/// A view whose rows or items spring open under a drag.
protocol SpringLoadedList: UIView {
    /// The row or item at a point, when the delegate lets it spring open and be highlighted.
    func springLoads(at point: CGPoint, context: any UISpringLoadedInteractionContext) -> RowPath?
    /// The cell of the row or item.
    func springCell(_ path: RowPath) -> UIView?
    /// Highlights a cell, or no longer does.
    func springHighlight(_ highlighted: Bool, _ path: RowPath)
    /// Selects the row or item at a point.
    func springOpen(_ path: RowPath, at point: CGPoint)
}

/// The behavior and effect of a list's spring-loaded interaction.
///
/// QUIRK: turning spring loading on adds a spring-loaded interaction to the view, whose behavior asks the delegate
/// about spring loading, then about highlighting, and allows nothing where there is no row, and whose effect makes the
/// cell the target view and highlights it. Observed on Mac Catalyst 27.0 by calling the interaction's public behavior
/// and effect with a context of our own, pinned by runSpringLoadingTests. What activation does could not be
/// observed; here it selects the row as a tap does.
final class ListSpringLoading: NSObject, UISpringLoadedInteractionBehavior, UISpringLoadedInteractionEffect {
    private weak var list: (any SpringLoadedList)?
    /// The view keeps its interaction, and the interaction this object.
    private(set) weak var interaction: UISpringLoadedInteraction?
    /// The row the drag is held over, and the highlighted one.
    private var held: RowPath?
    private var highlighted: RowPath?

    init(_ list: any SpringLoadedList) {
        self.list = list
        super.init()
        let made = UISpringLoadedInteraction(interactionBehavior: self, interactionEffect: self) { [weak self] _, context in self?.open(context) }
        interaction = made
        list.addInteraction(made)
    }

    func remove() {
        if let interaction { list?.removeInteraction(interaction) }
        interaction = nil
    }

    func shouldAllow(_ interaction: UISpringLoadedInteraction, with context: any UISpringLoadedInteractionContext) -> Bool {
        guard let list, let path = list.springLoads(at: context.location(in: list), context: context) else { return false }
        // Another row starts a hover of its own.
        guard held == nil || held == path else { return false }
        held = path
        return true
    }

    func interactionDidFinish(_ interaction: UISpringLoadedInteraction) { held = nil }

    func interaction(_ interaction: UISpringLoadedInteraction, didChangeWith context: any UISpringLoadedInteractionContext) {
        guard let list else { return }
        let shows = context.state == .possible || context.state == .activating
        if let highlighted, !shows || highlighted != held {
            list.springHighlight(false, highlighted)
            self.highlighted = nil
        }
        guard shows, let held, highlighted == nil else { return }
        if context.targetView == nil || context.targetView === list { context.targetView = list.springCell(held) }
        list.springHighlight(true, held)
        highlighted = held
    }

    private func open(_ context: any UISpringLoadedInteractionContext) {
        guard let list, let held else { return }
        list.springOpen(held, at: context.location(in: list))
    }
}

extension UITableView: SpringLoadedList {
    @nonobjc func springLoads(at point: CGPoint, context: any UISpringLoadedInteractionContext) -> RowPath? {
        guard let row = tableLayout.row(at: point), tableDelegate?.tableView?(self, shouldSpringLoadRowAt: IndexPath(row), with: context) ?? true,
              tableDelegate?.tableView?(self, shouldHighlightRowAt: IndexPath(row)) ?? true else { return nil }
        return row
    }

    @nonobjc func springCell(_ path: RowPath) -> UIView? { table.visibleCells[path] }
    @nonobjc func springHighlight(_ highlighted: Bool, _ path: RowPath) { table.visibleCells[path]?.setHighlighted(highlighted, animated: false) }

    @nonobjc func springOpen(_ path: RowPath, at point: CGPoint) {
        // A tap on one of several selected rows would deselect it.
        if !(currentlyAllowsMultipleSelection && table.selection.contains(path)) { tapped(at: point) }
    }
}

extension UICollectionView: SpringLoadedList {
    @nonobjc func springLoads(at point: CGPoint, context: any UISpringLoadedInteractionContext) -> RowPath? {
        guard let path = indexPathForItem(at: point), collectionDelegate?.collectionView?(self, shouldSpringLoadItemAt: path, with: context) ?? true,
              collectionDelegate?.collectionView?(self, shouldHighlightItemAt: path) ?? true else { return nil }
        return RowPath(path)
    }

    @nonobjc func springCell(_ path: RowPath) -> UIView? { collection.visibleCells[path] }
    @nonobjc func springHighlight(_ highlighted: Bool, _ path: RowPath) { collection.visibleCells[path]?.isHighlighted = highlighted }

    @nonobjc func springOpen(_ path: RowPath, at point: CGPoint) {
        if !(currentlyAllowsMultipleSelection && collection.selection.contains(path)) { tapped(at: point) }
    }
}
