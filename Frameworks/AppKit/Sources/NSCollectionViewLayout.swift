#if os(macOS)
import AppKitPrivate
import Foundation

// The attributes of a collection view's elements, and the base layout,
// which places nothing: its subclasses give each element its attributes.

@objc @implementation
extension NSCollectionViewLayoutAttributes {
    private var attributesFrame = NSRect.zero
    private var attributesAlpha: CGFloat = 1
    private var attributesZIndex = 0
    private var attributesHidden = false
    private var attributesPath: NSIndexPath?
    private var attributesCategory = NSCollectionElementCategory.item
    private var attributesKind: String?

    /// Makes empty item attributes.
    @objc override init() { super.init() }

    /// The frame.
    /// QUIRK: new attributes have an empty frame, an alpha of 1, a z index of 0, and stand for an item with no kind; observed on macOS 27.0.1 through NSCollectionViewLayoutAttributes, pinned by CollectionTests.
    @objc var frame: NSRect {
        get { attributesFrame }
        set { attributesFrame = newValue }
    }
    /// The frame's size.
    @objc var size: NSSize {
        get { attributesFrame.size }
        set { attributesFrame.size = newValue }
    }
    /// The opacity.
    @objc var alpha: CGFloat {
        get { attributesAlpha }
        set { attributesAlpha = newValue }
    }
    /// The order front to back.
    @objc var zIndex: Int {
        get { attributesZIndex }
        set { attributesZIndex = newValue }
    }
    /// Whether the element is left out.
    @objc(hidden) var isHidden: Bool {
        @objc(isHidden) get { attributesHidden }
        set { attributesHidden = newValue }
    }
    /// The index path.
    @objc var indexPath: IndexPath? {
        get { attributesPath as IndexPath? }
        set { attributesPath = newValue as NSIndexPath? }
    }
    /// What the element is.
    @objc var representedElementCategory: NSCollectionElementCategory { attributesCategory }
    /// The kind of a supplementary or decoration view.
    @objc var representedElementKind: String? { attributesKind }

    /// Attributes for an item.
    @objc(layoutAttributesForItemWithIndexPath:) class func makeForItem(with indexPath: IndexPath) -> Self {
        make(indexPath, kind: nil, category: .item)
    }
    /// Attributes for the gap before an item.
    @objc(layoutAttributesForInterItemGapBeforeIndexPath:) class func makeForInterItemGap(before indexPath: IndexPath) -> Self {
        make(indexPath, kind: nil, category: .interItemGap)
    }
    /// Attributes for a supplementary view.
    /// QUIRK: attributes for a supplementary view keep its kind and stand for a supplementary view; observed on macOS 27.0.1 through NSCollectionViewLayoutAttributes(forSupplementaryViewOfKind:with:), pinned by CollectionTests.
    @objc(layoutAttributesForSupplementaryViewOfKind:withIndexPath:) class func makeForSupplementaryView(ofKind elementKind: NSCollectionView.SupplementaryElementKind, with indexPath: IndexPath) -> Self {
        make(indexPath, kind: elementKind, category: .supplementaryView)
    }
    /// Attributes for a decoration view.
    @objc(layoutAttributesForDecorationViewOfKind:withIndexPath:) class func makeForDecorationView(ofKind decorationViewKind: NSCollectionView.DecorationElementKind, with indexPath: IndexPath) -> Self {
        make(indexPath, kind: decorationViewKind, category: .decorationView)
    }

    /// A copy of the same class with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let copy = (Swift.type(of: self) as NSObject.Type).init() as! NSCollectionViewLayoutAttributes
        copy.attributesFrame = attributesFrame
        copy.attributesAlpha = attributesAlpha
        copy.attributesZIndex = attributesZIndex
        copy.attributesHidden = attributesHidden
        copy.attributesPath = attributesPath
        copy.attributesCategory = attributesCategory
        copy.attributesKind = attributesKind
        return copy
    }

    /// New attributes of this class for an element.
    @nonobjc private static func make(_ path: IndexPath, kind: String?, category: NSCollectionElementCategory) -> Self {
        let attributes = (self as NSObject.Type).init() as! Self
        attributes.attributesPath = path as NSIndexPath
        attributes.attributesKind = kind
        attributes.attributesCategory = category
        return attributes
    }
}

@objc @implementation
extension NSCollectionViewLayout {
    final weak var owner: NSCollectionView?

    /// Makes a layout.
    @objc override init() { super.init() }

    /// Makes a layout with the defaults; the archive is not read.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }

    /// The collection view.
    @objc weak var collectionView: NSCollectionView? { owner }

    /// The collection view places its items again.
    @objc func invalidateLayout() { owner?.layOutItems() }

    /// NSCollectionViewLayoutAttributes.
    @objc class var layoutAttributesClass: AnyClass { NSCollectionViewLayoutAttributes.self }

    /// Nothing to work out.
    @objc(prepareLayout) func prepare() {}

    /// No elements.
    @objc(layoutAttributesForElementsInRect:) func layoutAttributesForElements(in rect: NSRect) -> [NSCollectionViewLayoutAttributes] { [] }

    /// No item attributes.
    @objc(layoutAttributesForItemAtIndexPath:) func layoutAttributesForItem(at indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { nil }

    /// No supplementary attributes.
    @objc(layoutAttributesForSupplementaryViewOfKind:atIndexPath:) func layoutAttributesForSupplementaryView(ofKind elementKind: NSCollectionView.SupplementaryElementKind, at indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { nil }

    /// A new size needs no new layout.
    @objc(shouldInvalidateLayoutForBoundsChange:) func shouldInvalidateLayout(forBoundsChange newBounds: NSRect) -> Bool { false }

    /// No content.
    @objc var collectionViewContentSize: NSSize { .zero }
}

/// What a layout model worked out: its settings and the frames from them.
final class LayoutModelBox<Model> {
    var model: Model
    var frames = CollectionFrames()
    init(_ model: Model) { self.model = model }
}

extension NSCollectionViewLayout {
    /// The section counts of the collection view.
    @nonobjc var sectionCounts: [Int] {
        guard let owner else { return [] }
        return (0..<owner.numberOfSections).map { owner.numberOfItems(inSection: $0) }
    }

    /// The size the layout fills: the clip view's the collection view scrolls in, else the collection view's own.
    @nonobjc var visibleSize: LayoutSize {
        guard let owner else { return .zero }
        return LayoutSize((owner.superview as? NSClipView)?.bounds.size ?? owner.bounds.size)
    }

    /// Attributes for the frames a model worked out: the items, then each section's header and footer.
    @nonobjc func attributes(from frames: CollectionFrames, in rect: NSRect?) -> [NSCollectionViewLayoutAttributes] {
        let cls = (Swift.type(of: self).layoutAttributesClass as? NSCollectionViewLayoutAttributes.Type) ?? NSCollectionViewLayoutAttributes.self
        var result: [NSCollectionViewLayoutAttributes] = []
        for (section, items) in frames.items.enumerated() {
            for (index, frame) in items.enumerated() where rect.map({ $0.intersects(frame.rect) }) ?? true {
                let attributes = cls.makeForItem(with: IndexPath(indexes: [section, index]))
                attributes.frame = frame.rect
                result.append(attributes)
            }
            let bands: [(String, LayoutRect?)] = [(NSCollectionElementKindSectionHeader, frames.headers.indices.contains(section) ? frames.headers[section] : nil),
                                                   (NSCollectionElementKindSectionFooter, frames.footers.indices.contains(section) ? frames.footers[section] : nil)]
            for (kind, band) in bands {
                guard let band, rect.map({ $0.intersects(band.rect) }) ?? true else { continue }
                let attributes = cls.makeForSupplementaryView(ofKind: kind, with: IndexPath(indexes: [section, 0]))
                attributes.frame = band.rect
                result.append(attributes)
            }
        }
        return result
    }

    /// The attributes of one item from a model's frames.
    @nonobjc func itemAttributes(from frames: CollectionFrames, at indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? {
        guard indexPath.count == 2, frames.items.indices.contains(indexPath[0]), frames.items[indexPath[0]].indices.contains(indexPath[1]) else { return nil }
        let cls = (Swift.type(of: self).layoutAttributesClass as? NSCollectionViewLayoutAttributes.Type) ?? NSCollectionViewLayoutAttributes.self
        let attributes = cls.makeForItem(with: indexPath)
        attributes.frame = frames.items[indexPath[0]][indexPath[1]].rect
        return attributes
    }
}
#endif
