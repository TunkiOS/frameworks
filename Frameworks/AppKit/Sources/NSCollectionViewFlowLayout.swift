#if os(macOS)
import AppKitPrivate
import Foundation

// A flow layout: items in lines that wrap at the collection view's edge,
// spread so the lines are justified, each section after the last with its
// header and footer across.

@objc @implementation
extension NSCollectionViewFlowLayout {
    private final var flowBox = LayoutModelBox(FlowLayoutModel())
    private var flowEstimated = NSSize.zero
    private var flowPinHeaders = false
    private var flowPinFooters = false

    /// Makes a flow layout.
    @objc override init() { super.init() }

    /// Makes a layout with the defaults; the archive is not read.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// The least line spacing.
    /// QUIRK: a new flow layout has items 50 by 50, 10 points between lines and between items, no insets, headers or footers, and scrolls down; observed on macOS 27.0.1 through NSCollectionViewFlowLayout, pinned by CollectionTests.
    @objc var minimumLineSpacing: CGFloat {
        get { flowBox.model.lineSpacing }
        set { flowBox.model.lineSpacing = Double(newValue); invalidateLayout() }
    }
    /// The least item spacing.
    @objc var minimumInteritemSpacing: CGFloat {
        get { flowBox.model.interitemSpacing }
        set { flowBox.model.interitemSpacing = Double(newValue); invalidateLayout() }
    }
    /// The item size.
    @objc var itemSize: NSSize {
        get { flowBox.model.itemSize.size }
        set { flowBox.model.itemSize = LayoutSize(newValue); invalidateLayout() }
    }
    /// The estimated item size.
    @objc var estimatedItemSize: NSSize {
        get { flowEstimated }
        set { flowEstimated = newValue }
    }
    /// The direction.
    @objc var scrollDirection: NSCollectionView.ScrollDirection {
        get { flowBox.model.horizontal ? .horizontal : .vertical }
        set { flowBox.model.horizontal = newValue == .horizontal; invalidateLayout() }
    }
    /// The header size.
    @objc var headerReferenceSize: NSSize {
        get { flowBox.model.headerSize.size }
        set { flowBox.model.headerSize = LayoutSize(newValue); invalidateLayout() }
    }
    /// The footer size.
    @objc var footerReferenceSize: NSSize {
        get { flowBox.model.footerSize.size }
        set { flowBox.model.footerSize = LayoutSize(newValue); invalidateLayout() }
    }
    /// The section insets.
    @objc var sectionInset: NSEdgeInsets {
        get {
            let inset = flowBox.model.sectionInset
            return NSEdgeInsets(top: inset.top, left: inset.left, bottom: inset.bottom, right: inset.right)
        }
        set {
            flowBox.model.sectionInset = LayoutInsets(top: Double(newValue.top), left: Double(newValue.left), bottom: Double(newValue.bottom), right: Double(newValue.right))
            invalidateLayout()
        }
    }
    /// Whether headers pin.
    @objc var sectionHeadersPinToVisibleBounds: Bool {
        get { flowPinHeaders }
        set { flowPinHeaders = newValue }
    }
    /// Whether footers pin.
    @objc var sectionFootersPinToVisibleBounds: Bool {
        get { flowPinFooters }
        set { flowPinFooters = newValue }
    }
    /// No section is collapsed.
    @objc(sectionAtIndexIsCollapsed:) func section(atIndexIsCollapsed sectionIndex: UInt) -> Bool { false }
    /// Not kept.
    @objc(collapseSectionAtIndex:) func collapseSection(at sectionIndex: UInt) {}
    /// Nothing to expand.
    @objc(expandSectionAtIndex:) func expandSection(at sectionIndex: UInt) {}

    /// Lays out the collection view's sections.
    @objc(prepareLayout) public override func prepare() {
        flowBox.frames = flowBox.model.layout(counts: sectionCounts, bounds: visibleSize)
    }
    /// The elements in a rectangle.
    @objc(layoutAttributesForElementsInRect:) public override func layoutAttributesForElements(in rect: NSRect) -> [NSCollectionViewLayoutAttributes] {
        attributes(from: flowBox.frames, in: rect)
    }
    /// An item's attributes.
    @objc(layoutAttributesForItemAtIndexPath:) public override func layoutAttributesForItem(at indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? {
        itemAttributes(from: flowBox.frames, at: indexPath)
    }
    /// A section's header or footer.
    @objc(layoutAttributesForSupplementaryViewOfKind:atIndexPath:) public override func layoutAttributesForSupplementaryView(ofKind elementKind: NSCollectionView.SupplementaryElementKind, at indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? {
        guard let section = indexPath.first else { return nil }
        return attributes(from: flowBox.frames, in: nil).first { $0.representedElementKind == elementKind && $0.indexPath?.first == section }
    }
    /// A new width needs a new layout.
    @objc(shouldInvalidateLayoutForBoundsChange:) public override func shouldInvalidateLayout(forBoundsChange newBounds: NSRect) -> Bool { true }
    /// The content's size.
    @objc public override var collectionViewContentSize: NSSize { flowBox.frames.contentSize.size }

    /// NSCollectionViewFlowLayoutInvalidationContext.
    @objc public override class var invalidationContextClass: AnyClass { NSCollectionViewFlowLayoutInvalidationContext.self }
    /// A flow context that asks for neither the delegate's metrics nor the layout's own: only the bounds changed.
    @objc(invalidationContextForBoundsChange:) public override func invalidationContext(forBoundsChange newBounds: NSRect) -> NSCollectionViewLayoutInvalidationContext {
        let context = super.invalidationContext(forBoundsChange: newBounds)
        if let flow = context as? NSCollectionViewFlowLayoutInvalidationContext {
            flow.invalidateFlowLayoutDelegateMetrics = false
            flow.invalidateFlowLayoutAttributes = false
        }
        return context
    }
    /// The item, or the gap between items, a drop at a point lands on.
    @objc(layoutAttributesForDropTargetAtPoint:) public override func layoutAttributesForDropTarget(at pointInCollectionView: NSPoint) -> NSCollectionViewLayoutAttributes? {
        dropTargetAttributes(flowBox.frames, at: pointInCollectionView, interitemSpacing: minimumInteritemSpacing, lineSpacing: minimumLineSpacing)
    }
    /// The gap before an item, or after the last for the count of items.
    @objc(layoutAttributesForInterItemGapBeforeIndexPath:) public override func layoutAttributesForInterItemGap(before indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? {
        interItemGapAttributes(rowGaps(flowBox.frames, section: indexPath.first ?? 0, interitemSpacing: minimumInteritemSpacing, lineSpacing: minimumLineSpacing), at: indexPath)
    }
}
#endif
