import UIKitPrivate
import Foundation
import CoreGraphics
import ObjectiveC

// What a list layout draws besides its rows: the lines between them, the sections' backgrounds and the collection
// view's, and the rows' swipe actions. Observed on Mac Catalyst 27.0, pinned by runListSeparatorTests.

private nonisolated(unsafe) var listConfigurationKey: UInt8 = 0

extension NSCollectionLayoutSection {
    /// The configuration that made the section a list; nil for any other.
    @nonobjc var listConfiguration: __UICollectionLayoutListConfiguration? {
        get { objc_getAssociatedObject(self, &listConfigurationKey) as? __UICollectionLayoutListConfiguration }
        set { objc_setAssociatedObject(self, &listConfigurationKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
}

extension __UICollectionLayoutListConfiguration {
    /// The color behind the rows: the configuration's, else the appearance's.
    @nonobjc var shownBackground: UIColor {
        if let background { return background }
        switch listAppearance {
        case .grouped, .insetGrouped: return .systemGroupedBackground
        case .sidebar: return .clear
        default: return .systemBackground
        }
    }
}

extension UICollectionViewCompositionalLayout {
    /// The background of a layout that is all one list, as `+layoutWithListConfiguration:` keeps it.
    @nonobjc var wholeListBackground: UIColor? {
        let key = unsafeBitCast(NSSelectorFromString("layoutWithListConfiguration:"), to: UnsafeRawPointer.self)
        return (objc_getAssociatedObject(self, key) as? __UICollectionLayoutListConfiguration)?.shownBackground
    }
}

/// A line between the rows of a list.
final class ListSeparatorView: UICollectionReusableView {
    override func apply(_ layoutAttributes: UICollectionViewLayoutAttributes) {
        super.apply(layoutAttributes)
        backgroundColor = layoutAttributes.attributes.color
        isUserInteractionEnabled = false
    }
}

/// The color behind a section of a list.
final class ListSectionBackgroundView: UICollectionReusableView {
    override func apply(_ layoutAttributes: UICollectionViewLayoutAttributes) {
        super.apply(layoutAttributes)
        backgroundColor = layoutAttributes.attributes.color
        isUserInteractionEnabled = false
    }
}

extension CompositionalRecord {
    static let topSeparatorKind = "UICollectionViewListLayoutElementKindTopSeparator"
    static let bottomSeparatorKind = "UICollectionViewListLayoutElementKindBottomSeparator"
    static let sectionBackgroundKind = "_UICollectionViewListLayoutSectionBackgroundColorDecorationElementKind"
    /// The places of a list's elements from back to front.
    static let rowZIndex = 10
    static let separatorZIndex = 100
    static let headerZIndex = 200

    /// The view a list's own decorations are drawn in.
    static func decorationView(of kind: String) -> UICollectionReusableView? {
        switch kind {
        case topSeparatorKind, bottomSeparatorKind: return ListSeparatorView(frame: .zero)
        case sectionBackgroundKind: return ListSectionBackgroundView(frame: .zero)
        default: return nil
        }
    }

    func list(_ section: Int) -> __UICollectionLayoutListConfiguration? {
        descriptions.indices.contains(section) ? descriptions[section]?.listConfiguration : nil
    }

    /// A row's separators as its section shows them, or as the item's handler changed them.
    private func separators(_ configuration: __UICollectionLayoutListConfiguration, at path: IndexPath) -> __UIListSeparatorConfiguration {
        guard let handler = configuration.separatorHandler else { return configuration.separatorStore }
        return handler(path, configuration.separatorStore.copy() as! __UIListSeparatorConfiguration)
    }

    /// How far lines are from the ends of a row without text to start at: its margins, beside the safe area it reaches into.
    private func separatorInsets(_ configuration: __UICollectionLayoutListConfiguration, in view: UICollectionView?) -> (leading: CGFloat, trailing: CGFloat) {
        guard let view else { return (ListSeparators.trailingInset, ListSeparators.trailingInset) }
        let appearance = configuration.listAppearance, margins = view.listMargins(appearance)
        let safe = appearance == .plain || appearance == .grouped ? view.safeAreaInsets : .zero
        let (left, right) = (margins.left + safe.left, margins.right + safe.right)
        return view.runsRightToLeft ? (right, left) : (left, right)
    }

    /// The line over a row's top or bottom, or nil when the list draws none there.
    func separatorAttributes(kind: String, at indexPath: IndexPath, layout: UICollectionViewLayout) -> UICollectionViewLayoutAttributes? {
        guard indexPath.count >= 2, let configuration = list(indexPath[0]), configuration.separators,
              solution.sections.indices.contains(indexPath[0]), solution.sections[indexPath[0]].items.indices.contains(indexPath[1])
        else { return nil }
        let rows = solution.sections[indexPath[0]].items
        let row = indexPath[1], atTop = kind == Self.topSeparatorKind
        let appearance = ListSectionMetrics.Appearance(rawValue: configuration.listAppearance.rawValue) ?? .plain
        let lines = ListSeparators.of(row: row, rows: rows.count, appearance: appearance, startsWithHeader: configuration.headers == .firstItemInSection,
                                      endsWithFooter: configuration.footers == .supplementary)
        let given = separators(configuration, at: indexPath)
        var line = atTop ? lines.top : lines.bottom
        switch atTop ? given.topVisibility : given.bottomVisibility {
        case .hidden: line = .none
        case .visible: if line == .none { line = .inset }
        default: break
        }
        let chosen = atTop ? given.topInsets : given.bottomInsets
        func end(_ value: CGFloat, _ automatic: CGFloat, _ standard: CGFloat) -> CGFloat { value == automatic ? standard : value }
        let automatic = __UIListSeparatorAutomaticInsets
        let path = RowPath(section: indexPath[0], row: row)
        // QUIRK: the line follows the text, and goes from edge to edge under a cell without a content configuration;
        // observed on Mac Catalyst 27.0, pinned by runListSeparatorTests.
        let sides = separatorInsets(configuration, in: layout.collectionView)
        let start = separatorStarts[path] ?? sides.leading
        let insets = (leading: end(chosen.leading, automatic.leading, start),
                      trailing: end(chosen.trailing, automatic.trailing, start == 0 ? 0 : sides.trailing))
        // Insets of the program's own apply to the lines that would run from edge to edge too.
        if line == .full, chosen.leading != automatic.leading || chosen.trailing != automatic.trailing { line = .inset }
        guard let frame = ListSeparators.frame(line, atTop: atTop, row: rows[row], insets: insets) else { return nil }
        let made = makeAttributes(layout, indexPath: indexPath, category: .decorationView, kind: kind, frame: frame, zIndex: Self.separatorZIndex)
        made.attributes.color = given.separatorColor
        // QUIRK: the lines over and under a selected row are there but hidden; observed on Mac Catalyst 27.0, pinned by
        // runListSeparatorTests.
        let selection = layout.collectionView?.collection.selection ?? []
        let beside = RowPath(section: path.section, row: atTop ? row - 1 : row + 1)
        made.isHidden = selection.contains(path) || selection.contains(beside)
        return made
    }

    /// The color behind a section, when it is not the collection view's own. The first section's goes on above it,
    /// and the last one's below, for as long as the list can be pulled.
    func sectionBackgroundAttributes(_ section: Int, layout: UICollectionViewLayout) -> UICollectionViewLayoutAttributes? {
        guard let configuration = list(section), (layout as? UICollectionViewCompositionalLayout)?.wholeListBackground == nil, solution.sections.indices.contains(section) else { return nil }
        let across = layout.collectionView?.bounds.width ?? solution.contentSize.width
        let placed = solution.sections[section].frame
        let beyond = 2 * (layout.collectionView?.bounds.height ?? 0)
        let top = section == 0 ? placed.minY - beyond : placed.minY
        let bottom = section == solution.sections.count - 1 ? placed.maxY + beyond : placed.maxY
        let made = makeAttributes(layout, indexPath: IndexPath(indexes: [section, 0]), category: .decorationView, kind: Self.sectionBackgroundKind,
                                  frame: CGRect(x: 0, y: top, width: across, height: bottom - top), zIndex: 0)
        made.attributes.color = configuration.shownBackground
        return made
    }

    /// The lists' own elements that meet a rectangle, for one section.
    func listAttributes(in rect: CGRect, section: Int, layout: UICollectionViewLayout) -> [UICollectionViewLayoutAttributes] {
        guard list(section) != nil else { return [] }
        var found: [UICollectionViewLayoutAttributes] = []
        if let background = sectionBackgroundAttributes(section, layout: layout), background.frame.intersects(rect) { found.append(background) }
        for (item, frame) in solution.sections[section].items.enumerated() where frame.intersects(rect) {
            for kind in [Self.topSeparatorKind, Self.bottomSeparatorKind] {
                if let line = separatorAttributes(kind: kind, at: IndexPath(indexes: [section, item]), layout: layout) { found.append(line) }
            }
        }
        return found
    }
}

// MARK: Swipe actions

extension UICollectionView: SwipeActionsHost {
    /// The controller of the rows' swipe actions, made when first needed.
    @nonobjc var swipeController: SwipeActionsController {
        if let made = collection.swipes { return made }
        let made = SwipeActionsController(host: self)
        collection.swipes = made
        return made
    }

    /// The list a section is.
    @nonobjc func listConfiguration(section: Int) -> __UICollectionLayoutListConfiguration? {
        (collectionViewLayout as? UICollectionViewCompositionalLayout)?.compositional.list(section)
    }

    func swipeRow(at point: CGPoint) -> (path: IndexPath, cell: UIView)? {
        guard !collection.editing, let path = indexPathForItem(at: point), listConfiguration(section: path[0]) != nil,
              let cell = cellForItem(at: path) else { return nil }
        return (path, cell)
    }

    func swipeActions(for path: IndexPath, edge: SwipeActionsLayout.Edge) -> UISwipeActionsConfiguration? {
        guard let configuration = listConfiguration(section: path[0]) else { return nil }
        return (edge == .leading ? configuration.leadingProvider : configuration.trailingProvider)?(path)
    }

    func swipeWillBegin(at path: IndexPath) { listConfiguration(section: path[0])?.willBeginSwiping?() }
    func swipeDidEnd(at path: IndexPath) { listConfiguration(section: path[0])?.didEndSwiping?() }
}
