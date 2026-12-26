import Foundation
import CoreGraphics
import UIKitPrivate

/// A table or collection view as the focus engine sees it: cells at paths, some of them scrolled out of sight.
@MainActor
protocol ListFocusing: UIScrollView {
    /// What the list keeps about focus.
    var listFocus: ListFocusRecord { get }
    /// The rows or items of each section.
    var focusCounts: [Int] { get }
    /// The selected paths, in the order they were selected.
    var focusSelection: [RowPath] { get }
    /// The cells on show.
    var focusCells: [RowPath: UIView] { get }
    /// Whether focusing a cell remembers its path for the next time focus comes in.
    var remembersLastFocusedIndexPath: Bool { get }
    /// Whether a cell can have focus: what the delegate says, else what the list allows.
    func mayFocus(_ path: RowPath) -> Bool
    /// Where the cell of a path is, or would be, in the list.
    func focusFrame(at path: RowPath) -> CGRect?
    /// The paths whose cells meet a rectangle, whether on show or not.
    func focusPaths(in rect: CGRect) -> [RowPath]
    /// The path the delegate wants focused first.
    var delegatePreferredPath: RowPath? { get }
    /// Whether the delegate lets focus move.
    func delegateAllows(_ context: UIFocusUpdateContext, from previous: RowPath?, to next: RowPath?) -> Bool
    /// Tells the delegate that focus moved.
    func tellDelegate(_ context: UIFocusUpdateContext, from previous: RowPath?, to next: RowPath?, with coordinator: UIFocusAnimationCoordinator)
    /// Whether focusing a cell selects it.
    func selectionFollows(focusAt path: RowPath) -> Bool
    /// Selects a cell alone, as a tap does.
    func selectForFocus(_ path: RowPath)
    /// Scrolls at once to a path that has no cell, which gives it one.
    func bringIn(_ path: RowPath)
    /// Takes a cell that is no longer shown off the list, to be used again.
    func putAway(_ cell: UIView)
}

/// What a list keeps about focus.
final class ListFocusRecord {
    /// The path that had focus last.
    var last: RowPath?
    /// The path of a focused cell that went away, near which focus is to go on.
    var lost: RowPath?
    /// The cell with focus, or with the focused item in it, while it is scrolled out of sight. It stays in the list so
    /// that focus stays with it, but does not count as on show.
    var held: (path: RowPath, cell: UIView)?
}

extension ListFocusing {
    /// The path of one of the list's cells.
    func focusPath(of cell: UIView) -> RowPath? {
        if let held = listFocus.held, held.cell === cell { return held.path }
        return focusCells.first { $0.value === cell }?.key
    }

    /// The path of the cell an item is, or is in.
    func focusPath(around item: (any UIFocusItem)?) -> RowPath? {
        guard let item else { return nil }
        for view in FocusTree.ancestors(of: item).lazy.compactMap({ $0 as? UIView }) {
            if view === self { return nil }
            if view.superview === self { return focusPath(of: view) }
        }
        return nil
    }

    /// The item at a path: its cell, or something that stands for it while it has none.
    func focusItem(at path: RowPath) -> any UIFocusItem {
        focusCells[path] ?? (listFocus.held?.path == path ? listFocus.held?.cell : nil) ?? OffscreenCell(self, path)
    }

    /// Where focus goes when the list gets it: near the cell that went away with it; to the last focused path, when
    /// the list remembers it; where the delegate says; to the selection; or to the first cell on show. A cell that
    /// cannot have focus is passed over.
    ///
    /// QUIRK: without a delegate that says, the selected cell comes first even when it is not on show, and otherwise
    /// the first cell on show; observed through preferredFocusEnvironments on Mac Catalyst 27.0, pinned by
    /// runListFocusValueTests.
    var preferredFocusItem: (any UIFocusItem)? {
        let counts = focusCounts
        func exists(_ path: RowPath) -> Bool { counts.indices.contains(path.section) && (0..<counts[path.section]).contains(path.row) }
        var paths: [RowPath?] = []
        if let lost = listFocus.lost { paths.append(lost.nearest(in: counts)) }
        if remembersLastFocusedIndexPath { paths.append(listFocus.last) }
        if let path = paths.lazy.compactMap({ $0 }).first(where: { exists($0) && mayFocus($0) }) { return focusItem(at: path) }
        if let path = delegatePreferredPath, exists(path), mayFocus(path) { return focusItem(at: path) }
        let rest = focusSelection.prefix(1) + focusCells.keys.sorted()
        return rest.first { exists($0) && mayFocus($0) }.map(focusItem(at:))
    }

    /// Whether the delegate lets focus move, given what moves in the list.
    func allowsFocusUpdate(_ context: UIFocusUpdateContext) -> Bool {
        delegateAllows(context, from: focusPath(around: context.previous), to: focusPath(around: context.next))
    }

    /// Tells the delegate what moved.
    func tellFocusUpdate(_ context: UIFocusUpdateContext, with coordinator: UIFocusAnimationCoordinator) {
        tellDelegate(context, from: focusPath(around: context.previous), to: focusPath(around: context.next), with: coordinator)
    }

    /// Follows a move of focus: remembers the path, lets go of a cell held out of sight, and selects.
    func focusMoved(_ context: UIFocusUpdateContext) {
        if let held = listFocus.held, !FocusMovement.isFocused(inside: held.cell) { letGoOfHeldCell() }
        guard let path = focusPath(around: context.next) else { return }
        listFocus.last = path
        listFocus.lost = nil
        if context.next is UITableViewCell || context.next is UICollectionViewCell, selectionFollows(focusAt: path) { selectForFocus(path) }
    }

    /// Keeps a cell that leaves the bounds when focus is in it. False when it is not.
    func holdForFocus(_ cell: UIView, at path: RowPath) -> Bool {
        guard FocusMovement.isFocused(inside: cell) else { return false }
        letGoOfHeldCell()
        listFocus.held = (path, cell)
        return true
    }

    /// The held cell of a path that comes back on show.
    func takeHeldCell(at path: RowPath) -> UIView? {
        guard let held = listFocus.held, held.path == path else { return nil }
        listFocus.held = nil
        return held.cell
    }

    /// Puts the held cell away.
    func letGoOfHeldCell() {
        guard let held = listFocus.held else { return }
        putAway(held.cell)
        listFocus.held = nil
    }

    /// Follows the paths through an update, or to nowhere when the list is loaded again.
    func moveFocusPaths(_ map: (RowPath) -> RowPath?) {
        if let held = listFocus.held {
            if let path = map(held.path) { listFocus.held = (path, held.cell) } else { letGoOfHeldCell() }
        }
        listFocus.last = listFocus.last.flatMap(map)
    }

    /// Stand-ins for the cells a page around the bounds, or around the cell focus moves from, that have no cell.
    func offscreenCells(around origin: CGRect) -> [OffscreenCell] {
        let page = bounds.insetBy(dx: -bounds.width, dy: -bounds.height)
        let near = origin.insetBy(dx: -bounds.width, dy: -bounds.height)
        var seen: Set<RowPath> = Set(focusCells.keys)
        if let held = listFocus.held { seen.insert(held.path) }
        return (focusPaths(in: page) + focusPaths(in: near)).filter { seen.insert($0).inserted }.map { OffscreenCell(self, $0) }
    }
}

/// Stands for a cell that is scrolled out of sight while it is asked whether it can have focus. When focus goes to it
/// the list scrolls and the cell takes its place.
final class OffscreenCell: NSObject, UIFocusItem {
    weak var list: (any ListFocusing)?
    let path: RowPath
    init(_ list: any ListFocusing, _ path: RowPath) {
        self.list = list
        self.path = path
    }

    /// The cell, after scrolling to it.
    var cell: UIView? {
        list?.bringIn(path)
        return list?.focusCells[path]
    }

    var canBecomeFocused: Bool { list?.mayFocus(path) ?? false }
    var frame: CGRect { list?.focusFrame(at: path) ?? .null }
    var preferredFocusEnvironments: [any UIFocusEnvironment] { [] }
    var parentFocusEnvironment: (any UIFocusEnvironment)? { list }
    var focusItemContainer: (any UIFocusItemContainer)? { nil }
    func setNeedsFocusUpdate() {}
    func updateFocusIfNeeded() {}
    func shouldUpdateFocus(in context: UIFocusUpdateContext) -> Bool { true }
    func didUpdateFocus(in context: UIFocusUpdateContext, with coordinator: UIFocusAnimationCoordinator) {}
}

// MARK: Tables

extension UITableView: ListFocusing {
    @nonobjc var listFocus: ListFocusRecord { table.listFocus }
    @nonobjc var focusCounts: [Int] { tableLayout.sections.map(\.rowHeights.count) }
    @nonobjc var focusSelection: [RowPath] { table.selection }
    @nonobjc var focusCells: [RowPath: UIView] { table.visibleCells }

    @nonobjc func mayFocus(_ path: RowPath) -> Bool {
        tableDelegate?.tableView?(self, canFocusRowAt: IndexPath(path)) ?? (allowsFocus && (!table.editing || allowsFocusDuringEditing))
    }

    @nonobjc func focusFrame(at path: RowPath) -> CGRect? { tableLayout.rect(forRow: path) }
    @nonobjc func focusPaths(in rect: CGRect) -> [RowPath] { Array(tableLayout.rows(in: rect)) }

    @nonobjc var delegatePreferredPath: RowPath? {
        (tableDelegate?.indexPathForPreferredFocusedView?(in: self) ?? nil).map { RowPath($0) }
    }

    @nonobjc func delegateAllows(_ context: UIFocusUpdateContext, from previous: RowPath?, to next: RowPath?) -> Bool {
        guard let delegate = tableDelegate else { return true }
        return delegate.tableView?(self, shouldUpdateFocusIn: listContext(context, previous, next)) ?? true
    }

    @nonobjc func tellDelegate(_ context: UIFocusUpdateContext, from previous: RowPath?, to next: RowPath?, with coordinator: UIFocusAnimationCoordinator) {
        tableDelegate?.tableView?(self, didUpdateFocusIn: listContext(context, previous, next), with: coordinator)
    }

    @nonobjc private func listContext(_ context: UIFocusUpdateContext, _ previous: RowPath?, _ next: RowPath?) -> UITableViewFocusUpdateContext {
        let list = (UITableViewFocusUpdateContext.self as NSObject.Type).init() as! UITableViewFocusUpdateContext
        (list.previous, list.next, list.heading) = (context.previous, context.next, context.heading)
        list.previousPath = previous.map { IndexPath($0) as NSIndexPath }
        list.nextPath = next.map { IndexPath($0) as NSIndexPath }
        return list
    }

    @nonobjc func selectionFollows(focusAt path: RowPath) -> Bool {
        tableDelegate?.tableView?(self, selectionFollowsFocusForRowAt: IndexPath(path)) ?? selectionFollowsFocus
    }

    @nonobjc func selectForFocus(_ path: RowPath) {
        guard table.selection != [path] else { return }
        choose(path, by: .focus)
    }

    @nonobjc func bringIn(_ path: RowPath) {
        scrollToRow(at: IndexPath(path), at: .none, animated: false)
        layoutIfNeeded()
    }

    @nonobjc func putAway(_ cell: UIView) {
        guard let cell = cell as? UITableViewCell else { return }
        cell.setDragState(0)
        cell.removeFromSuperview()
        if let identifier = cell.reuseIdentifier { table.reusableCells[identifier, default: []].append(cell) }
    }
}

extension UITableViewCell: KeyEventHandling {
    /// Return and Space choose the focused row.
    @nonobjc func handleKey(_ stroke: KeyStroke) -> Bool {
        guard let table = superview as? UITableView, let choice = ListChoice(stroke, at: self), let path = table.focusPath(of: self) else { return false }
        table.choose(path, by: choice)
        return true
    }
}

// MARK: Collection views

extension UICollectionView: ListFocusing {
    @nonobjc var listFocus: ListFocusRecord { collection.listFocus }
    /// The data source's items; `numberOfItems(inSection:)` counts placeholders too, which no path here does.
    @nonobjc var focusCounts: [Int] { counts }
    @nonobjc var focusSelection: [RowPath] { collection.selection }
    @nonobjc var focusCells: [RowPath: UIView] { collection.visibleCells }

    @nonobjc func mayFocus(_ path: RowPath) -> Bool {
        collectionDelegate?.collectionView?(self, canFocusItemAt: IndexPath(path)) ?? (allowsFocus && (!collection.editing || allowsFocusDuringEditing))
    }

    @nonobjc func focusFrame(at path: RowPath) -> CGRect? { layoutAttributesForItem(at: IndexPath(path))?.frame }

    @nonobjc func focusPaths(in rect: CGRect) -> [RowPath] {
        (collectionViewLayout.layoutAttributesForElements(in: rect) ?? []).lazy.filter { $0.representedElementCategory == .cell }
            .compactMap { self.itemPath(at: RowPath($0.indexPath)) }.sorted()
    }

    @nonobjc var delegatePreferredPath: RowPath? {
        (collectionDelegate?.indexPathForPreferredFocusedView?(in: self) ?? nil).map { RowPath($0) }
    }

    @nonobjc func delegateAllows(_ context: UIFocusUpdateContext, from previous: RowPath?, to next: RowPath?) -> Bool {
        guard let delegate = collectionDelegate else { return true }
        return delegate.collectionView?(self, shouldUpdateFocusIn: listContext(context, previous, next)) ?? true
    }

    @nonobjc func tellDelegate(_ context: UIFocusUpdateContext, from previous: RowPath?, to next: RowPath?, with coordinator: UIFocusAnimationCoordinator) {
        collectionDelegate?.collectionView?(self, didUpdateFocusIn: listContext(context, previous, next), with: coordinator)
    }

    @nonobjc private func listContext(_ context: UIFocusUpdateContext, _ previous: RowPath?, _ next: RowPath?) -> UICollectionViewFocusUpdateContext {
        let list = (UICollectionViewFocusUpdateContext.self as NSObject.Type).init() as! UICollectionViewFocusUpdateContext
        (list.previous, list.next, list.heading) = (context.previous, context.next, context.heading)
        list.previousPath = previous.map { IndexPath($0) as NSIndexPath }
        list.nextPath = next.map { IndexPath($0) as NSIndexPath }
        return list
    }

    @nonobjc func selectionFollows(focusAt path: RowPath) -> Bool {
        collectionDelegate?.collectionView?(self, selectionFollowsFocusForItemAt: IndexPath(path)) ?? selectionFollowsFocus
    }

    @nonobjc func selectForFocus(_ path: RowPath) {
        guard collection.selection != [path] else { return }
        choose(path, by: .focus)
    }

    @nonobjc func bringIn(_ path: RowPath) {
        scrollToItem(at: IndexPath(path), at: [], animated: false)
        layoutIfNeeded()
    }

    @nonobjc func putAway(_ cell: UIView) {
        guard let cell = cell as? UICollectionViewCell else { return }
        cell.setDragState(0)
        enqueue(cell)
    }
}

extension UICollectionViewCell: KeyEventHandling {
    /// Return and Space choose the focused item.
    @nonobjc func handleKey(_ stroke: KeyStroke) -> Bool {
        guard let collection = superview as? UICollectionView, let choice = ListChoice(stroke, at: self), let path = collection.focusPath(of: self) else { return false }
        collection.choose(path, by: choice)
        return true
    }
}

/// How the user chose a row or item.
///
/// Apple documents that the Return key performs the primary action of the focused cell as a tap does. That Space only
/// selects or deselects follows from the same description; neither was observed, as the system moves focus only in
/// the program in front.
enum ListChoice {
    /// A tap or the Return key: selects, or deselects one of several, and performs the primary action.
    case action
    /// The Space key: selects, or deselects one of several.
    case selection
    /// Focus moving to it, which selects it alone.
    case focus

    /// The choice a key makes at a focused cell: none with modifier keys held, for other keys, and while a responder
    /// in the window takes the typing.
    @MainActor init?(_ stroke: KeyStroke, at cell: UIView) {
        guard stroke.isPlain, cell.isFocused, !(cell.window?.windowRecord.firstResponder is any UIKeyInput) else { return nil }
        if stroke.isReturn { self = .action } else if stroke.isSpace { self = .selection } else { return nil }
    }
}
