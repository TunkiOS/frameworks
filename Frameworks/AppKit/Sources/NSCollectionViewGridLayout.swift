#if os(macOS)
import AppKitPrivate
import Foundation

// A grid layout: equal cells that share the collection view's width, as
// many columns as items of the least width fit, in rows from the top.

@objc @implementation
extension NSCollectionViewGridLayout {
    private final var gridBox = LayoutModelBox(GridLayoutModel())
    private var gridColors: [NSColor]?

    /// Makes a grid layout.
    @objc override init() { super.init() }

    /// Makes a layout with the defaults; the archive is not read.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// The margins.
    /// QUIRK: a new grid layout has no margins, spacing, limits or background colors; observed on macOS 27.0.1 through NSCollectionViewGridLayout, pinned by CollectionTests.
    @objc var margins: NSEdgeInsets {
        get {
            let margins = gridBox.model.margins
            return NSEdgeInsets(top: margins.top, left: margins.left, bottom: margins.bottom, right: margins.right)
        }
        set {
            gridBox.model.margins = LayoutInsets(top: Double(newValue.top), left: Double(newValue.left), bottom: Double(newValue.bottom), right: Double(newValue.right))
            invalidateLayout()
        }
    }
    /// The item spacing.
    @objc var minimumInteritemSpacing: CGFloat {
        get { gridBox.model.interitemSpacing }
        set { gridBox.model.interitemSpacing = Double(newValue); invalidateLayout() }
    }
    /// The line spacing.
    @objc var minimumLineSpacing: CGFloat {
        get { gridBox.model.lineSpacing }
        set { gridBox.model.lineSpacing = Double(newValue); invalidateLayout() }
    }
    /// The most rows.
    @objc var maximumNumberOfRows: UInt {
        get { UInt(gridBox.model.maximumRows) }
        set { gridBox.model.maximumRows = Int(newValue); invalidateLayout() }
    }
    /// The most columns.
    @objc var maximumNumberOfColumns: UInt {
        get { UInt(gridBox.model.maximumColumns) }
        set { gridBox.model.maximumColumns = Int(newValue); invalidateLayout() }
    }
    /// The least item size.
    @objc var minimumItemSize: NSSize {
        get { gridBox.model.minimumItemSize.size }
        set { gridBox.model.minimumItemSize = LayoutSize(newValue); invalidateLayout() }
    }
    /// The greatest item size.
    @objc var maximumItemSize: NSSize {
        get { gridBox.model.maximumItemSize.size }
        set { gridBox.model.maximumItemSize = LayoutSize(newValue); invalidateLayout() }
    }
    /// The background colors.
    @objc var backgroundColors: [NSColor]! {
        get { gridColors }
        set { gridColors = newValue; owner?.needsDisplay = true }
    }

    /// Lays out every item of every section, one after another, in the grid.
    @objc(prepareLayout) public override func prepare() {
        let counts = sectionCounts
        let flat = gridBox.model.layout(count: counts.reduce(0, +), width: visibleSize.width, itemSize: gridBox.model.minimumItemSize, itemHeight: gridBox.model.itemHeight)
        var frames = CollectionFrames()
        var rest = flat.items.first ?? []
        for count in counts {
            frames.items.append(Array(rest.prefix(count)))
            rest.removeFirst(min(count, rest.count))
            frames.headers.append(nil)
            frames.footers.append(nil)
        }
        frames.contentSize = flat.contentSize
        gridBox.frames = frames
    }
    /// The items in a rectangle.
    @objc(layoutAttributesForElementsInRect:) public override func layoutAttributesForElements(in rect: NSRect) -> [NSCollectionViewLayoutAttributes] {
        attributes(from: gridBox.frames, in: rect)
    }
    /// An item's attributes.
    @objc(layoutAttributesForItemAtIndexPath:) public override func layoutAttributesForItem(at indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? {
        itemAttributes(from: gridBox.frames, at: indexPath)
    }
    /// A new width needs a new layout.
    @objc(shouldInvalidateLayoutForBoundsChange:) public override func shouldInvalidateLayout(forBoundsChange newBounds: NSRect) -> Bool { true }
    /// The content's size.
    @objc public override var collectionViewContentSize: NSSize { gridBox.frames.contentSize.size }

    /// The item, or the gap between items, a drop at a point lands on.
    @objc(layoutAttributesForDropTargetAtPoint:) public override func layoutAttributesForDropTarget(at pointInCollectionView: NSPoint) -> NSCollectionViewLayoutAttributes? {
        dropTargetAttributes(gridBox.frames, at: pointInCollectionView, interitemSpacing: minimumInteritemSpacing, lineSpacing: minimumLineSpacing)
    }
    /// The gap before an item, or after the last for the count of items.
    @objc(layoutAttributesForInterItemGapBeforeIndexPath:) public override func layoutAttributesForInterItemGap(before indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? {
        interItemGapAttributes(rowGaps(gridBox.frames, section: indexPath.first ?? 0, interitemSpacing: minimumInteritemSpacing, lineSpacing: minimumLineSpacing), at: indexPath)
    }
}
#endif
