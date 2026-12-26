import Foundation
import UIKitPrivate

// Context menus of tables and collection views: the list has one interaction, made when its delegate gives menus, which
// asks the delegate about the row or items under the finger.

/// A view whose delegate gives menus for its rows or items.
@MainActor protocol ContextMenuList: UIView {
    /// Whether the delegate gives menus.
    var givesContextMenus: Bool { get }
    /// The delegate's configuration at a point, and the row or item there.
    func menuConfiguration(at point: CGPoint) -> (UIContextMenuConfiguration, IndexPath?)?
    /// The delegate's preview of a row or item.
    func menuPreview(_ configuration: UIContextMenuConfiguration, of path: IndexPath?, highlighting: Bool) -> UITargetedPreview?
    /// The cell of a row or item.
    func menuCell(_ path: IndexPath) -> UIView?
    func menuWillDisplay(_ configuration: UIContextMenuConfiguration, animator: (any UIContextMenuInteractionAnimating)?)
    func menuWillEnd(_ configuration: UIContextMenuConfiguration, animator: (any UIContextMenuInteractionAnimating)?)
    func menuWillPerformPreviewAction(_ configuration: UIContextMenuConfiguration, animator: any UIContextMenuInteractionCommitAnimating)
}

/// Stands between a list's interaction and the list's delegate.
final class ListContextMenus: NSObject, UIContextMenuInteractionDelegate {
    private weak var list: (any ContextMenuList)?
    private(set) var interaction: UIContextMenuInteraction!
    /// The row or item the menu is for.
    private var path: IndexPath?

    private static nonisolated(unsafe) var key: UInt8 = 0

    /// What serves a list, if its delegate gave menus at some time.
    static func of(_ list: any ContextMenuList) -> ListContextMenus? { objc_getAssociatedObject(list, &key) as? ListContextMenus }

    /// Makes the interaction of a list the first time its delegate is one that gives menus.
    ///
    /// QUIRK: a table has its interaction as soon as such a delegate is set, and it is among the table's interactions;
    /// observed through `contextMenuInteraction` on Mac Catalyst 27.0, pinned by runListContextMenuTests.
    static func delegateChanged(_ list: any ContextMenuList) {
        guard list.givesContextMenus, of(list) == nil else { return }
        objc_setAssociatedObject(list, &key, ListContextMenus(list), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    private init(_ list: any ContextMenuList) {
        self.list = list
        super.init()
        interaction = UIContextMenuInteraction(delegate: self)
        list.addInteraction(interaction)
    }

    private func preview(_ configuration: UIContextMenuConfiguration, _ identifier: any NSCopying, highlighting: Bool) -> UITargetedPreview? {
        guard let list, (identifier as AnyObject).isEqual(configuration.identifier) else { return nil }
        if let given = list.menuPreview(configuration, of: path, highlighting: highlighting) { return given }
        guard let cell = path.flatMap({ list.menuCell($0) }), cell.window != nil else { return nil }
        return UITargetedPreview(view: cell)
    }

    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configurationForMenuAtLocation location: CGPoint) -> UIContextMenuConfiguration? {
        guard let list, list.givesContextMenus, let (configuration, path) = list.menuConfiguration(at: location) else { return nil }
        self.path = path
        return configuration
    }

    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configuration: UIContextMenuConfiguration, highlightPreviewForItemWithIdentifier identifier: any NSCopying) -> UITargetedPreview? {
        preview(configuration, identifier, highlighting: true)
    }

    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configuration: UIContextMenuConfiguration, dismissalPreviewForItemWithIdentifier identifier: any NSCopying) -> UITargetedPreview? {
        preview(configuration, identifier, highlighting: false)
    }

    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, willDisplayMenuFor configuration: UIContextMenuConfiguration, animator: (any UIContextMenuInteractionAnimating)?) {
        list?.menuWillDisplay(configuration, animator: animator)
    }

    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, willEndFor configuration: UIContextMenuConfiguration, animator: (any UIContextMenuInteractionAnimating)?) {
        list?.menuWillEnd(configuration, animator: animator)
        path = nil
    }

    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, willPerformPreviewActionForMenuWith configuration: UIContextMenuConfiguration, animator: any UIContextMenuInteractionCommitAnimating) {
        list?.menuWillPerformPreviewAction(configuration, animator: animator)
    }
}

extension UITableView: ContextMenuList {
    @nonobjc var givesContextMenus: Bool { tableDelegate?.responds(to: #selector(UITableViewDelegate.tableView(_:contextMenuConfigurationForRowAt:point:))) ?? false }

    @nonobjc func menuConfiguration(at point: CGPoint) -> (UIContextMenuConfiguration, IndexPath?)? {
        guard let path = indexPathForRow(at: point), let made = tableDelegate?.tableView?(self, contextMenuConfigurationForRowAt: path, point: point) ?? nil else { return nil }
        return (made, path)
    }

    @nonobjc func menuPreview(_ configuration: UIContextMenuConfiguration, of path: IndexPath?, highlighting: Bool) -> UITargetedPreview? {
        (highlighting ? tableDelegate?.tableView?(self, previewForHighlightingContextMenuWithConfiguration: configuration)
                      : tableDelegate?.tableView?(self, previewForDismissingContextMenuWithConfiguration: configuration)) ?? nil
    }

    @nonobjc func menuCell(_ path: IndexPath) -> UIView? { cellForRow(at: path) }

    @nonobjc func menuWillDisplay(_ configuration: UIContextMenuConfiguration, animator: (any UIContextMenuInteractionAnimating)?) {
        tableDelegate?.tableView?(self, willDisplayContextMenu: configuration, animator: animator)
    }

    @nonobjc func menuWillEnd(_ configuration: UIContextMenuConfiguration, animator: (any UIContextMenuInteractionAnimating)?) {
        tableDelegate?.tableView?(self, willEndContextMenuInteraction: configuration, animator: animator)
    }

    @nonobjc func menuWillPerformPreviewAction(_ configuration: UIContextMenuConfiguration, animator: any UIContextMenuInteractionCommitAnimating) {
        tableDelegate?.tableView?(self, willPerformPreviewActionForMenuWith: configuration, animator: animator)
    }
}

extension UICollectionView: ContextMenuList {
    private static let forItems = #selector(UICollectionViewDelegate.collectionView(_:contextMenuConfigurationForItemsAt:point:))
    private static let forItem = #selector(UICollectionViewDelegate.collectionView(_:contextMenuConfigurationForItemAt:point:))

    @nonobjc var givesContextMenus: Bool {
        guard let delegate = collectionDelegate else { return false }
        return delegate.responds(to: Self.forItems) || delegate.responds(to: Self.forItem)
    }

    /// The menu is for every selected item when the one under the finger is one of several, and for none where there is
    /// no item. A delegate with the older method only is asked about the one item.
    @nonobjc func menuConfiguration(at point: CGPoint) -> (UIContextMenuConfiguration, IndexPath?)? {
        guard let delegate = collectionDelegate else { return nil }
        let path = indexPathForItem(at: point)
        let made: UIContextMenuConfiguration?
        if delegate.responds(to: Self.forItems) {
            let selected = indexPathsForSelectedItems ?? []
            let paths = path.map { selected.count > 1 && selected.contains($0) ? selected.sorted() : [$0] } ?? []
            made = delegate.collectionView?(self, contextMenuConfigurationForItemsAt: paths, point: point) ?? nil
        } else {
            made = path.flatMap { delegate.collectionView?(self, contextMenuConfigurationForItemAt: $0, point: point) ?? nil }
        }
        return made.map { ($0, path) }
    }

    @nonobjc func menuPreview(_ configuration: UIContextMenuConfiguration, of path: IndexPath?, highlighting: Bool) -> UITargetedPreview? {
        guard let delegate = collectionDelegate else { return nil }
        if let path, let newer = highlighting ? delegate.collectionView?(self, contextMenuConfiguration: configuration, highlightPreviewForItemAt: path)
                                              : delegate.collectionView?(self, contextMenuConfiguration: configuration, dismissalPreviewForItemAt: path) { return newer }
        return (highlighting ? delegate.collectionView?(self, previewForHighlightingContextMenuWithConfiguration: configuration)
                             : delegate.collectionView?(self, previewForDismissingContextMenuWithConfiguration: configuration)) ?? nil
    }

    @nonobjc func menuCell(_ path: IndexPath) -> UIView? { cellForItem(at: path) }

    @nonobjc func menuWillDisplay(_ configuration: UIContextMenuConfiguration, animator: (any UIContextMenuInteractionAnimating)?) {
        collectionDelegate?.collectionView?(self, willDisplayContextMenu: configuration, animator: animator)
    }

    @nonobjc func menuWillEnd(_ configuration: UIContextMenuConfiguration, animator: (any UIContextMenuInteractionAnimating)?) {
        collectionDelegate?.collectionView?(self, willEndContextMenuInteraction: configuration, animator: animator)
    }

    @nonobjc func menuWillPerformPreviewAction(_ configuration: UIContextMenuConfiguration, animator: any UIContextMenuInteractionCommitAnimating) {
        collectionDelegate?.collectionView?(self, willPerformPreviewActionForMenuWith: configuration, animator: animator)
    }
}
