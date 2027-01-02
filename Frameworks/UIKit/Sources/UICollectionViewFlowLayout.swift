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

    /// Reads a flow layout's sizes, spacing, insets and direction from an archive.
    ///
    /// QUIRK: the estimated size and whether headers and footers are pinned are neither written nor read; observed by
    /// archiving flow layouts on Mac Catalyst 27.0, pinned by runListArchivingTests.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        flow.decode(from: coder)
    }

    /// Writes the settings that are not the default ones.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        flow.encode(to: coder)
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

    /// A rough item size; when it is not zero, cells are asked for their own sizes as they come on show.
    @objc var estimatedItemSize: CGSize {
        get { flow.estimatedItemSize }
        set { flow.estimatedItemSize = newValue; flow.measured.removeAll(); invalidateLayout() }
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

    /// Whether section headers stay at the top of the visible part while their section is there.
    @objc var sectionHeadersPinToVisibleBounds: Bool {
        get { flow.sectionHeadersPinToVisibleBounds }
        set { flow.sectionHeadersPinToVisibleBounds = newValue; invalidateLayout() }
    }

    /// Whether section footers stay at the bottom of the visible part while their section is there.
    @objc var sectionFootersPinToVisibleBounds: Bool {
        get { flow.sectionFootersPinToVisibleBounds }
        set { flow.sectionFootersPinToVisibleBounds = newValue; invalidateLayout() }
    }

    /// Measures every section, asking the delegate for the sizes and spacing it gives.
    @objc(prepareLayout) open override func prepare() {
        super.prepare()
        guard let collectionView else {
            flow.frames = FlowLayout()
            return
        }
        // A scroll moves only the pinned headers and footers, which are placed as they are asked for.
        if flow.keepsMetrics, flow.frames.itemFrames.map(\.count) == (0..<collectionView.numberOfSections).map({ collectionView.numberOfItems(inSection: $0) }) {
            flow.keepsMetrics = false
            return
        }
        flow.keepsMetrics = false
        let delegate = collectionView.delegate as? any UICollectionViewDelegateFlowLayout
        let vertical = flow.scrollDirection == .vertical
        let inset = collectionView.adjustedContentInset
        let breadth = vertical ? collectionView.bounds.width - inset.left - inset.right
                               : collectionView.bounds.height - inset.top - inset.bottom
        var sections: [FlowSection] = []
        for section in 0..<collectionView.numberOfSections {
            let items = collectionView.numberOfItems(inSection: section)
            let sizes = (0..<items).map { item in
                (flow.estimates ? flow.measured[RowPath(section: section, row: item)] : nil) ?? delegate?.collectionView?(collectionView, layout: self, sizeForItemAt: IndexPath(indexes: [section, item]))
                    ?? flow.startingSize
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
        flow.mirrors = collectionView.runsRightToLeft && !layoutState.flips
        flow.margins = referenceMargins(in: collectionView)
        let frames = FlowLayout(sections: sections, breadth: max(breadth, 0), vertical: vertical, margins: flow.margins)
        flow.frames = flow.mirrors ? frames.mirrored : frames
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

    /// Whether the breadth across the scrolling direction changes, or a pinned header or footer has to follow.
    @objc(shouldInvalidateLayoutForBoundsChange:)
    open override func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool {
        // Observed on Mac Catalyst 27.0: a vertical flow layout invalidates for a new width, not a new
        // height or origin (runCollectionViewTests checks it).
        guard let collectionView else { return false }
        let inset = collectionView.adjustedContentInset
        let breadth = flow.scrollDirection == .vertical ? newBounds.width - inset.left - inset.right
                                                        : newBounds.height - inset.top - inset.bottom
        // QUIRK: with pinned headers or footers every change invalidates; observed on Mac Catalyst 27.0, pinned by
        // runCollectionSizingTests.
        return breadth != flow.breadth || flow.pins
    }

    /// A context that keeps the items' frames when only the pinned headers and footers move.
    @objc(invalidationContextForBoundsChange:)
    open override func invalidationContext(forBoundsChange newBounds: CGRect) -> UICollectionViewLayoutInvalidationContext {
        let context = super.invalidationContext(forBoundsChange: newBounds)
        if let context = context as? UICollectionViewFlowLayoutInvalidationContext, let collectionView {
            let inset = collectionView.adjustedContentInset
            let breadth = flow.scrollDirection == .vertical ? newBounds.width - inset.left - inset.right
                                                            : newBounds.height - inset.top - inset.bottom
            context.invalidateFlowLayoutDelegateMetrics = breadth != flow.breadth
        }
        return context
    }

    /// Takes up a context, keeping the items' frames when it says the delegate's sizes are the same.
    @objc(invalidateLayoutWithContext:) open override func invalidateLayout(with context: UICollectionViewLayoutInvalidationContext) {
        if layoutState.prepared, let given = context as? UICollectionViewFlowLayoutInvalidationContext {
            flow.keepsMetrics = !given.invalidateFlowLayoutDelegateMetrics && !given.invalidateEverything && !given.invalidateDataSourceCounts
        } else {
            flow.keepsMetrics = false
        }
        super.invalidateLayout(with: context)
    }

    /// Whether a cell's size replaces an estimated one.
    @objc(shouldInvalidateLayoutForPreferredLayoutAttributes:withOriginalAttributes:)
    open override func shouldInvalidateLayout(forPreferredLayoutAttributes preferredAttributes: UICollectionViewLayoutAttributes,
                                              withOriginalAttributes originalAttributes: UICollectionViewLayoutAttributes) -> Bool {
        guard flow.estimates, originalAttributes.representedElementCategory == .cell, preferredAttributes.size != originalAttributes.size
        else { return false }
        flow.measured[RowPath(originalAttributes.indexPath)] = preferredAttributes.size
        return true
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
        attributes.attributes.fitsWidth = flow.estimates
        attributes.attributes.fitsHeight = flow.estimates
        return attributes
    }

    @nonobjc func supplementary(_ kind: String, section: Int) -> UICollectionViewLayoutAttributes? {
        let frames = kind == UICollectionView.elementKindSectionHeader ? flow.frames.headerFrames
                   : kind == UICollectionView.elementKindSectionFooter ? flow.frames.footerFrames : []
        guard frames.indices.contains(section), frames[section].width > 0, frames[section].height > 0 else { return nil }
        let attributes = UICollectionViewLayoutAttributes.make(type(of: self).layoutAttributesClass, indexPath: IndexPath(indexes: [section, 0]),
                                                             category: .supplementaryView, kind: kind)
        attributes.frame = pinned(frames[section], header: kind == UICollectionView.elementKindSectionHeader, section: section)
        // QUIRK: with either pinned, headers and footers are at zIndex 10; observed on Mac Catalyst 27.0, pinned by
        // runCollectionSizingTests.
        if flow.pins { attributes.zIndex = 10 }
        return attributes
    }

    /// A header's or footer's frame, moved to stay in the visible part when it is pinned.
    @nonobjc private func pinned(_ natural: CGRect, header: Bool, section: Int) -> CGRect {
        guard header ? flow.sectionHeadersPinToVisibleBounds : flow.sectionFootersPinToVisibleBounds, let collectionView else { return natural }
        let inset = collectionView.adjustedContentInset, visible = collectionView.bounds
        let vertical = flow.scrollDirection == .vertical
        func start(_ rect: CGRect) -> CGFloat { vertical ? rect.minY : rect.minX }
        func depth(_ rect: CGRect) -> CGFloat { vertical ? rect.height : rect.width }
        let headerFrame = flow.frames.headerFrames[section], footerFrame = flow.frames.footerFrames[section]
        var frame = natural
        let place = header
            ? FlowLayout.pinnedHeader(start(natural), depth: depth(natural), visibleStart: vertical ? visible.minY + inset.top : visible.minX + inset.left,
                                      footerStart: start(footerFrame))
            : FlowLayout.pinnedFooter(start(natural), depth: depth(natural), visibleEnd: vertical ? visible.maxY - inset.bottom : visible.maxX - inset.right,
                                      headerEnd: start(headerFrame) + depth(headerFrame))
        if vertical { frame.origin.y = place } else { frame.origin.x = place }
        return frame
    }
}

/// The settings and measured frames of a flow layout.
extension UICollectionViewFlowLayout {
    /// What the safe area or the layout margins leave free beyond the content inset, where the sections' insets are measured from them.
    ///
    /// QUIRK: the left is where the lines begin, also where they run from right to left; observed on Mac Catalyst 27.0, pinned
    /// by runContentInsetsReferenceTests.
    @nonobjc func referenceMargins(in view: UICollectionView) -> ContentInsets {
        let whole: UIEdgeInsets
        switch flow.sectionInsetReference {
        case .fromSafeArea: whole = view.safeAreaInsets
        case .fromLayoutMargins: whole = view.layoutMargins
        default: return .zero
        }
        let adjusted = view.adjustedContentInset
        return ContentInsets(top: max(0, whole.top - adjusted.top), left: max(0, whole.left - adjusted.left),
                             bottom: max(0, whole.bottom - adjusted.bottom), right: max(0, whole.right - adjusted.right))
    }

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
    /// What the sections were last laid out inside of, for that reference.
    var margins = ContentInsets.zero
    var sectionInsetReference = UICollectionViewFlowLayout.SectionInsetReference.fromContentInset
    var sectionHeadersPinToVisibleBounds = false
    var sectionFootersPinToVisibleBounds = false

    var frames = FlowLayout()
    var breadth: CGFloat = -1
    /// The sizes cells asked for.
    var measured: [RowPath: CGSize] = [:]
    /// Whether the frames run from right to left.
    var mirrors = false
    /// Whether the next preparation can keep the items' frames.
    var keepsMetrics = false

    /// Whether cells are asked for their sizes.
    var estimates: Bool { estimatedItemSize != .zero }
    var pins: Bool { sectionHeadersPinToVisibleBounds || sectionFootersPinToVisibleBounds }
    /// The size of an item no one sized yet: the estimate, or the item size when that is the automatic one.
    var startingSize: CGSize {
        estimates && estimatedItemSize.width < 1e6 && estimatedItemSize.height < 1e6 ? estimatedItemSize : itemSize
    }

    // The keys and which values are written were observed by archiving flow layouts on Mac Catalyst 27.0, pinned by
    // runListArchivingTests.
    func decode(from coder: NSCoder) {
        if coder.containsValue(forKey: "UILineSpacing") { minimumLineSpacing = CGFloat(coder.decodeDouble(forKey: "UILineSpacing")) }
        if coder.containsValue(forKey: "UIInteritemSpacing") { minimumInteritemSpacing = CGFloat(coder.decodeDouble(forKey: "UIInteritemSpacing")) }
        if coder.containsValue(forKey: "UIItemSize") { itemSize = coder.decodeCGSize(forKey: "UIItemSize") }
        if coder.containsValue(forKey: "UIHeaderReferenceSize") { headerReferenceSize = coder.decodeCGSize(forKey: "UIHeaderReferenceSize") }
        if coder.containsValue(forKey: "UIFooterReferenceSize") { footerReferenceSize = coder.decodeCGSize(forKey: "UIFooterReferenceSize") }
        if coder.containsValue(forKey: "UISectionInset") { sectionInset = coder.decodeUIEdgeInsets(forKey: "UISectionInset") }
        if let reference = UICollectionViewFlowLayout.SectionInsetReference(rawValue: coder.decodeInteger(forKey: "UISectionInsetReference")) {
            sectionInsetReference = reference
        }
        if let direction = UICollectionView.ScrollDirection(rawValue: coder.decodeInteger(forKey: "UIScrollDirection")) { scrollDirection = direction }
    }

    func encode(to coder: NSCoder) {
        if minimumLineSpacing != 10 { coder.encode(Double(minimumLineSpacing), forKey: "UILineSpacing") }
        if minimumInteritemSpacing != 10 { coder.encode(Double(minimumInteritemSpacing), forKey: "UIInteritemSpacing") }
        for (size, standard, key) in [(itemSize, CGSize(width: 50, height: 50), "UIItemSize"),
                                      (headerReferenceSize, .zero, "UIHeaderReferenceSize"), (footerReferenceSize, .zero, "UIFooterReferenceSize")]
        where size != standard {
            coder.encode(__NSStringFromCGSize(size), forKey: key)
        }
        if sectionInset.top != 0 || sectionInset.left != 0 || sectionInset.bottom != 0 || sectionInset.right != 0 {
            coder.encode(__NSStringFromUIEdgeInsets(sectionInset), forKey: "UISectionInset")
        }
        if sectionInsetReference != .fromContentInset { coder.encode(sectionInsetReference.rawValue, forKey: "UISectionInsetReference") }
        if scrollDirection != .vertical { coder.encode(scrollDirection.rawValue, forKey: "UIScrollDirection") }
    }
}

