import UIKitPrivate
import Foundation
import CoreGraphics

// Cells and supplementary views that size themselves, and prefetching in collection views. The rules marked as
// observed were recorded from the system's UIKit on Mac Catalyst 27.0 and are pinned by runCollectionSizingTests
// and runCollectionPrefetchTests.

extension UICollectionReusableView {
    /// The attributes a view asks for: its own size along the ways its layout left to it, when it has constraints
    /// or a content configuration to measure; else the attributes given.
    @nonobjc func fittedAttributes(_ given: UICollectionViewLayoutAttributes) -> UICollectionViewLayoutAttributes {
        let record = given.attributes
        guard record.fitsWidth || record.fitsHeight, hasFittingContent else { return given }
        // QUIRK: the cell itself is asked, with a priority of 50 both ways when its size is estimated; observed on
        // Mac Catalyst 27.0 by overriding systemLayoutSizeFitting, pinned by runCollectionSizingTests.
        let size = systemLayoutSizeFitting(given.size, withHorizontalFittingPriority: record.fitsWidth ? .fittingSizeLevel : .required,
                                           verticalFittingPriority: record.fitsHeight ? .fittingSizeLevel : .required)
        // The frame grows from its origin.
        given.frame = CGRect(origin: given.frame.origin, size: CGSize(width: record.fitsWidth ? size.width : given.size.width,
                                                                      height: record.fitsHeight ? size.height : given.size.height))
        return given
    }

    @nonobjc private var hasFittingContent: Bool {
        guard let cell = self as? UICollectionViewCell else { return hasConstrainedContent }
        cell.updateConfigurationIfWaiting()
        return cell.showsContentConfiguration || cell.contentView.hasConstrainedContent || cell.hasConstrainedContent
    }
}

extension UICollectionViewCell {
    /// The collection view the cell is in, itself or in the scroll view of a section.
    @nonobjc var collectionView: UICollectionView? { superview as? UICollectionView ?? superview?.superview as? UICollectionView }

    /// The width of the content in a cell of a width; a list cell's accessories take some.
    @objc func _compatContentWidth(inWidth width: CGFloat) -> CGFloat { width }

    /// The size the content view asks for, and what is beside it.
    @nonobjc func fittingCellSize(_ target: CGSize, fitsWidth: Bool, fitsHeight: Bool) -> CGSize {
        updateConfigurationIfWaiting()
        let beside = target.width - _compatContentWidth(inWidth: target.width)
        if !fitsWidth {
            let height = fitsHeight ? contentView.fittingHeight(width: max(0, target.width - beside)) : target.height
            return CGSize(width: target.width, height: height)
        }
        if contentView.hasConstrainedContent, !showsContentConfiguration {
            let size = contentView.systemLayoutSizeFitting(CGSize(width: max(0, target.width - beside), height: target.height),
                                                           withHorizontalFittingPriority: .fittingSizeLevel,
                                                           verticalFittingPriority: fitsHeight ? .fittingSizeLevel : .required)
            return CGSize(width: size.width + beside, height: size.height)
        }
        let size = contentView.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: target.height))
        return CGSize(width: size.width + beside, height: fitsHeight ? size.height : target.height)
    }

    /// Has the collection view measure the cell again, as its content changed.
    @nonobjc func contentChanged() {
        guard let list = collectionView, list.selfSizingInvalidation != .disabled else { return }
        list.remeasure(self)
    }
}

extension UICollectionViewLayout {
    /// Whether the layout takes sizes from its cells.
    @nonobjc var measuresItems: Bool {
        if let flow = self as? UICollectionViewFlowLayout { return flow.flow.estimates }
        if let compositional = self as? UICollectionViewCompositionalLayout { return compositional.compositional.measuresItems }
        return false
    }

    /// Moves the sizes taken from cells to their items' new places; nil drops an item's.
    @nonobjc func moveMeasurements(_ place: (RowPath) -> RowPath?) {
        func moved(_ sizes: [RowPath: CGSize]) -> [RowPath: CGSize] {
            Dictionary(sizes.compactMap { path, size in place(path).map { ($0, size) } }, uniquingKeysWith: { first, _ in first })
        }
        if let flow = self as? UICollectionViewFlowLayout { flow.flow.measured = moved(flow.flow.measured) }
        if let compositional = self as? UICollectionViewCompositionalLayout {
            compositional.compositional.measured.items = moved(compositional.compositional.measured.items)
            compositional.compositional.separatorStarts.removeAll()
        }
    }
}

extension UICollectionView {
    /// Asks a visible cell for its size again at the next layout.
    @nonobjc func remeasure(_ view: UICollectionReusableView) {
        guard !collection.layingOut else { return }
        collection.remeasured.insert(ObjectIdentifier(view))
        setNeedsLayout()
    }

    /// Asks a view shown for the first time, or whose content changed, for its attributes. Returns whether the
    /// layout changed for them.
    @nonobjc func measure(_ view: UICollectionReusableView, _ attributes: UICollectionViewLayoutAttributes) -> Bool {
        collection.remeasured.remove(ObjectIdentifier(view))
        let fitting = view.preferredLayoutAttributesFitting(attributes.copy() as! UICollectionViewLayoutAttributes)
        let layout = collectionViewLayout
        guard !fitting.frame.equalTo(attributes.frame),
              layout.shouldInvalidateLayout(forPreferredLayoutAttributes: fitting, withOriginalAttributes: attributes) else { return false }
        layout.invalidateLayout(with: layout.invalidationContext(forPreferredLayoutAttributes: fitting, withOriginalAttributes: attributes))
        return true
    }

    /// Moves the content so that an item is where it was in the view before sizes above it changed. An update names the offset
    /// the content had then, and leaves none beyond the ends of the content.
    @nonobjc func keepInPlace(_ path: RowPath, from old: CGPoint, at offset: CGPoint? = nil) {
        guard let new = collectionViewLayout.layoutAttributesForItem(at: placeInLayout(IndexPath(path)))?.frame.origin, new != old else { return }
        let vertical = contentSize.height > bounds.height || contentSize.width <= bounds.width
        let change = vertical ? CGPoint(x: 0, y: new.y - old.y) : CGPoint(x: new.x - old.x, y: 0)
        guard change != .zero else { return }
        scroll.motion.shift(by: change)
        let from = offset ?? contentOffset, target = CGPoint(x: from.x + change.x, y: from.y + change.y)
        moveContent(to: offset == nil ? target : geometry.clamp(target))
    }

    // MARK: Prefetching

    /// Tells the prefetching data source which items a scroll brings near, and which it leaves behind.
    @nonobjc func prefetch() {
        guard collection.prefetchingEnabled, let source = prefetchDataSource else {
            collection.prefetch.reset()
            return
        }
        let vertical = contentSize.height > bounds.height || contentSize.width <= bounds.width
        let offset = vertical ? bounds.minY : bounds.minX, length = vertical ? bounds.height : bounds.width
        var ahead: [PrefetchWindow.Item] = []
        if let span = collection.prefetch.span(offset: offset, length: length) {
            let depth = span.upperBound - span.lowerBound
            let area = vertical ? CGRect(x: bounds.minX, y: span.lowerBound, width: bounds.width, height: depth)
                                : CGRect(x: span.lowerBound, y: bounds.minY, width: depth, height: bounds.height)
            // A section's handler is told of the items on show only.
            let compositional = (collectionViewLayout as? UICollectionViewCompositionalLayout)?.compositional
            compositional?.looksAhead = true
            defer { compositional?.looksAhead = false }
            ahead = (collectionViewLayout.layoutAttributesForElements(in: area) ?? []).filter { $0.representedElementCategory == .cell }.map {
                PrefetchWindow.Item(path: RowPath($0.indexPath), low: vertical ? $0.frame.minY : $0.frame.minX,
                                    high: vertical ? $0.frame.maxY : $0.frame.maxX)
            }
        }
        let (cancelled, fetched) = collection.prefetch.move(to: offset, length: length, visible: Set(collection.visibleCells.keys), ahead: ahead)
        if !cancelled.isEmpty { source.collectionView?(self, cancelPrefetchingForItemsAt: cancelled.map(IndexPath.init)) }
        if !fetched.isEmpty { source.collectionView(self, prefetchItemsAt: fetched.map(IndexPath.init)) }
    }
}

extension UITableView {
    /// Tells the prefetching data source which rows a scroll brings near, and which it leaves behind, as a collection
    /// view does.
    ///
    /// The system's tables make no such calls on Mac Catalyst 27.0, whatever moves them; the documentation has them
    /// made wherever a table scrolls, and this follows it.
    @nonobjc func prefetch() {
        guard table.prefetchingEnabled, let source = prefetchDataSource else {
            table.prefetch.reset()
            return
        }
        let layout = tableLayout
        var ahead: [PrefetchWindow.Item] = []
        if let span = table.prefetch.span(offset: bounds.minY, length: bounds.height) {
            ahead = layout.rows(in: CGRect(x: 0, y: span.lowerBound, width: bounds.width, height: span.upperBound - span.lowerBound)).map {
                let rect = layout.rect(forRow: $0)
                return PrefetchWindow.Item(path: $0, low: rect.minY, high: rect.maxY)
            }
        }
        let (cancelled, fetched) = table.prefetch.move(to: bounds.minY, length: bounds.height, visible: Set(table.visibleCells.keys), ahead: ahead)
        if !cancelled.isEmpty { source.tableView?(self, cancelPrefetchingForRowsAt: cancelled.map(IndexPath.init)) }
        if !fetched.isEmpty { source.tableView(self, prefetchRowsAt: fetched.map(IndexPath.init)) }
    }
}
