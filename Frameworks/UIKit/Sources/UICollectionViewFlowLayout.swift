import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UICollectionViewFlowLayout {
    @nonobjc final let flow = FlowLayoutRecord()

    /// Makes a vertical flow layout of 50 by 50 point items, 10 points apart.
    @objc override init() {
        super.init()
    }

    /// Makes a flow layout with its default settings; nothing is read from the archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    /// The least space between lines.
    @objc var minimumLineSpacing: CGFloat {
        get { flow.minimumLineSpacing }
        set { flow.minimumLineSpacing = newValue; invalidateLayout() }
    }

    /// The least space between items in a line.
    @objc var minimumInteritemSpacing: CGFloat {
        get { flow.minimumInteritemSpacing }
        set { flow.minimumInteritemSpacing = newValue; invalidateLayout() }
    }

    /// The size of items the delegate does not size.
    @objc var itemSize: CGSize {
        get { flow.itemSize }
        set { flow.itemSize = newValue; invalidateLayout() }
    }

    /// A rough item size; kept, as cells are not asked for their own size.
    @objc var estimatedItemSize: CGSize {
        get { flow.estimatedItemSize }
        set { flow.estimatedItemSize = newValue; invalidateLayout() }
    }

    /// Which way the layout scrolls.
    @objc var scrollDirection: UICollectionView.ScrollDirection {
        get { flow.scrollDirection }
        set { flow.scrollDirection = newValue; invalidateLayout() }
    }

    /// The size of section headers the delegate does not size; only the depth along the scrolling direction counts.
    @objc var headerReferenceSize: CGSize {
        get { flow.headerReferenceSize }
        set { flow.headerReferenceSize = newValue; invalidateLayout() }
    }

    /// The size of section footers the delegate does not size; only the depth along the scrolling direction counts.
    @objc var footerReferenceSize: CGSize {
        get { flow.footerReferenceSize }
        set { flow.footerReferenceSize = newValue; invalidateLayout() }
    }

    /// The insets of sections the delegate does not give.
    @objc var sectionInset: UIEdgeInsets {
        get { flow.sectionInset }
        set { flow.sectionInset = newValue; invalidateLayout() }
    }

    /// What the section insets are measured from; kept, as they are measured from the content inset.
    @objc var sectionInsetReference: UICollectionViewFlowLayout.SectionInsetReference {
        get { flow.sectionInsetReference }
        set { flow.sectionInsetReference = newValue; invalidateLayout() }
    }

    /// Whether section headers stay in view; kept, as headers scroll with their section.
    @objc var sectionHeadersPinToVisibleBounds: Bool {
        get { flow.sectionHeadersPinToVisibleBounds }
        set { flow.sectionHeadersPinToVisibleBounds = newValue }
    }

    /// Whether section footers stay in view; kept, as footers scroll with their section.
    @objc var sectionFootersPinToVisibleBounds: Bool {
        get { flow.sectionFootersPinToVisibleBounds }
        set { flow.sectionFootersPinToVisibleBounds = newValue }
    }

    /// Measures every section, asking the delegate for the sizes and spacing it gives.
    @objc(prepareLayout) open override func prepare() {
        super.prepare()
        guard let collectionView else {
            flow.frames = FlowLayout()
            return
        }
        let delegate = collectionView.delegate as? any UICollectionViewDelegateFlowLayout
        let vertical = flow.scrollDirection == .vertical
        let inset = collectionView.adjustedContentInset
        let breadth = vertical ? collectionView.bounds.width - inset.left - inset.right
                               : collectionView.bounds.height - inset.top - inset.bottom
        var sections: [FlowSection] = []
        for section in 0..<collectionView.numberOfSections {
            let items = collectionView.numberOfItems(inSection: section)
            let sizes = (0..<items).map { item in
                delegate?.collectionView?(collectionView, layout: self, sizeForItemAt: IndexPath(indexes: [section, item]))
                    ?? flow.itemSize
            }
            let given = delegate?.collectionView?(collectionView, layout: self, insetForSectionAt: section) ?? flow.sectionInset
            sections.append(FlowSection(
                itemSizes: sizes,
                inset: ContentInsets(top: given.top, left: given.left, bottom: given.bottom, right: given.right),
                lineSpacing: delegate?.collectionView?(collectionView, layout: self, minimumLineSpacingForSectionAt: section)
                    ?? flow.minimumLineSpacing,
                interitemSpacing: delegate?.collectionView?(collectionView, layout: self, minimumInteritemSpacingForSectionAt: section)
                    ?? flow.minimumInteritemSpacing,
                headerSize: delegate?.collectionView?(collectionView, layout: self, referenceSizeForHeaderInSection: section)
                    ?? flow.headerReferenceSize,
                footerSize: delegate?.collectionView?(collectionView, layout: self, referenceSizeForFooterInSection: section)
                    ?? flow.footerReferenceSize))
        }
        flow.breadth = breadth
        flow.frames = FlowLayout(sections: sections, breadth: max(breadth, 0), vertical: vertical)
    }

    /// The attributes of the items, headers and footers that meet a rectangle, section by section.
    @objc(layoutAttributesForElementsInRect:)
    open override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        let frames = flow.frames
        var found: [UICollectionViewLayoutAttributes] = []
        for section in frames.itemFrames.indices {
            if let header = supplementary(UICollectionView.elementKindSectionHeader, section: section), header.frame.intersects(rect) {
                found.append(header)
            }
            for (item, frame) in frames.itemFrames[section].enumerated() where frame.intersects(rect) {
                found.append(cellAttributes(section: section, item: item, frame: frame))
            }
            if let footer = supplementary(UICollectionView.elementKindSectionFooter, section: section), footer.frame.intersects(rect) {
                found.append(footer)
            }
        }
        return found
    }

    /// The attributes of an item.
    @objc(layoutAttributesForItemAtIndexPath:)
    open override func layoutAttributesForItem(at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        guard indexPath.count == 2 else { return nil }
        let frames = flow.frames.itemFrames
        guard frames.indices.contains(indexPath[0]), frames[indexPath[0]].indices.contains(indexPath[1]) else { return nil }
        return cellAttributes(section: indexPath[0], item: indexPath[1], frame: frames[indexPath[0]][indexPath[1]])
    }

    /// The attributes of a section's header or footer, when it has a size.
    @objc(layoutAttributesForSupplementaryViewOfKind:atIndexPath:)
    open override func layoutAttributesForSupplementaryView(ofKind elementKind: String, at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        guard indexPath.count > 0 else { return nil }
        return supplementary(elementKind, section: indexPath[0])
    }

    /// Whether the breadth across the scrolling direction changes.
    @objc(shouldInvalidateLayoutForBoundsChange:)
    open override func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool {
        // Observed on Mac Catalyst 27.0: a vertical flow layout invalidates for a new width, not a new
        // height or origin (runCollectionViewTests checks it).
        guard let collectionView else { return false }
        let inset = collectionView.adjustedContentInset
        let breadth = flow.scrollDirection == .vertical ? newBounds.width - inset.left - inset.right
                                                        : newBounds.height - inset.top - inset.bottom
        return breadth != flow.breadth
    }

    /// The size of every section laid out.
    @objc open override var collectionViewContentSize: CGSize { flow.frames.contentSize }

    /// UICollectionViewFlowLayoutInvalidationContext.
    @objc open override class var invalidationContextClass: AnyClass { UICollectionViewFlowLayoutInvalidationContext.self }

    /// The item's attributes, transparent, so that an inserted item fades in.
    /// Observed on Mac Catalyst 27: the frame is the item's own and the alpha 0 (runCollectionLayoutHookTests).
    @objc(initialLayoutAttributesForAppearingItemAtIndexPath:)
    open override func initialLayoutAttributesForAppearingItem(at itemIndexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        faded(layoutAttributesForItem(at: itemIndexPath))
    }

    /// The item's attributes, transparent, so that a deleted item fades out.
    @objc(finalLayoutAttributesForDisappearingItemAtIndexPath:)
    open override func finalLayoutAttributesForDisappearingItem(at itemIndexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        faded(layoutAttributesForItem(at: itemIndexPath))
    }
}

extension UICollectionViewFlowLayout {
    @nonobjc func cellAttributes(section: Int, item: Int, frame: CGRect) -> UICollectionViewLayoutAttributes {
        let attributes = UICollectionViewLayoutAttributes.make(type(of: self).layoutAttributesClass, indexPath: IndexPath(indexes: [section, item]),
                                                             category: .cell, kind: nil)
        attributes.frame = frame
        return attributes
    }

    @nonobjc func supplementary(_ kind: String, section: Int) -> UICollectionViewLayoutAttributes? {
        let frames = kind == UICollectionView.elementKindSectionHeader ? flow.frames.headerFrames
                   : kind == UICollectionView.elementKindSectionFooter ? flow.frames.footerFrames : []
        guard frames.indices.contains(section), frames[section].width > 0, frames[section].height > 0 else { return nil }
        let attributes = UICollectionViewLayoutAttributes.make(type(of: self).layoutAttributesClass, indexPath: IndexPath(indexes: [section, 0]),
                                                             category: .supplementaryView, kind: kind)
        attributes.frame = frames[section]
        return attributes
    }
}

/// The settings and measured frames of a flow layout.
extension UICollectionViewFlowLayout {
    @nonobjc func faded(_ attributes: UICollectionViewLayoutAttributes?) -> UICollectionViewLayoutAttributes? {
        guard let made = attributes?.copy() as? UICollectionViewLayoutAttributes else { return nil }
        made.alpha = 0
        return made
    }
}

final class FlowLayoutRecord {
    var minimumLineSpacing: CGFloat = 10
    var minimumInteritemSpacing: CGFloat = 10
    var itemSize = CGSize(width: 50, height: 50)
    var estimatedItemSize = CGSize.zero
    var scrollDirection = UICollectionView.ScrollDirection.vertical
    var headerReferenceSize = CGSize.zero
    var footerReferenceSize = CGSize.zero
    var sectionInset = UIEdgeInsets.zero
    var sectionInsetReference = UICollectionViewFlowLayout.SectionInsetReference.fromContentInset
    var sectionHeadersPinToVisibleBounds = false
    var sectionFootersPinToVisibleBounds = false

    var frames = FlowLayout()
    var breadth: CGFloat = -1
}

