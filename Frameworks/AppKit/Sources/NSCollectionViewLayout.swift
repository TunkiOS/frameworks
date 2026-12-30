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
    /// QUIRK: gap attributes name the gap indicator as their kind; observed on macOS 27.0.1 through NSCollectionViewLayoutAttributes(forInterItemGapBefore:), pinned by CollectionTests.
    @objc(layoutAttributesForInterItemGapBeforeIndexPath:) class func makeForInterItemGap(before indexPath: IndexPath) -> Self {
        make(indexPath, kind: NSCollectionView.elementKindInterItemGapIndicator, category: .interItemGap)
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
    final var decorationClasses: [String: AnyClass] = [:]
    final var decorationNibs: [String: NSNib] = [:]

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

    /// Keeps nothing: a layout is made again from its settings.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}

    // MARK: Invalidation

    /// The collection view places its elements again, whatever the context names.
    @objc(invalidateLayoutWithContext:) func invalidateLayout(with context: NSCollectionViewLayoutInvalidationContext) { invalidateLayout() }

    /// NSCollectionViewLayoutInvalidationContext.
    @objc class var invalidationContextClass: AnyClass { NSCollectionViewLayoutInvalidationContext.self }

    /// A new context of the layout's context class.
    @objc(invalidationContextForBoundsChange:) func invalidationContext(forBoundsChange newBounds: NSRect) -> NSCollectionViewLayoutInvalidationContext {
        newInvalidationContext()
    }

    /// No: the base layout does not size its elements by their content.
    @objc(shouldInvalidateLayoutForPreferredLayoutAttributes:withOriginalAttributes:) func shouldInvalidateLayout(forPreferredLayoutAttributes preferredAttributes: NSCollectionViewLayoutAttributes, withOriginalAttributes originalAttributes: NSCollectionViewLayoutAttributes) -> Bool { false }

    /// A new context of the layout's context class, naming nothing.
    /// QUIRK: the context names no element, not even the one whose attributes changed; observed on macOS 27.0.1 through NSCollectionViewLayout, pinned by CollectionTests.
    @objc(invalidationContextForPreferredLayoutAttributes:withOriginalAttributes:) func invalidationContext(forPreferredLayoutAttributes preferredAttributes: NSCollectionViewLayoutAttributes, withOriginalAttributes originalAttributes: NSCollectionViewLayoutAttributes) -> NSCollectionViewLayoutInvalidationContext {
        newInvalidationContext()
    }

    /// The proposed offset.
    @objc(targetContentOffsetForProposedContentOffset:withScrollingVelocity:) func targetContentOffset(forProposedContentOffset proposedContentOffset: NSPoint, withScrollingVelocity velocity: NSPoint) -> NSPoint { proposedContentOffset }

    /// The proposed offset.
    @objc(targetContentOffsetForProposedContentOffset:) func targetContentOffset(forProposedContentOffset proposedContentOffset: NSPoint) -> NSPoint { proposedContentOffset }

    // MARK: Decorations and drops

    /// Keeps the class views of a decoration kind are made of.
    @objc(registerClass:forDecorationViewOfKind:) func register(_ viewClass: AnyClass?, forDecorationViewOfKind elementKind: NSCollectionView.DecorationElementKind) {
        decorationClasses[elementKind] = viewClass
        decorationNibs[elementKind] = nil
    }

    /// Keeps the nib views of a decoration kind are loaded from.
    @objc(registerNib:forDecorationViewOfKind:) func register(_ nib: NSNib?, forDecorationViewOfKind elementKind: NSCollectionView.DecorationElementKind) {
        decorationNibs[elementKind] = nib
        decorationClasses[elementKind] = nil
    }

    /// No decorations.
    @objc(layoutAttributesForDecorationViewOfKind:atIndexPath:) func layoutAttributesForDecorationView(ofKind elementKind: NSCollectionView.DecorationElementKind, at indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { nil }

    /// No drop target.
    @objc(layoutAttributesForDropTargetAtPoint:) func layoutAttributesForDropTarget(at pointInCollectionView: NSPoint) -> NSCollectionViewLayoutAttributes? { nil }

    /// No gaps.
    @objc(layoutAttributesForInterItemGapBeforeIndexPath:) func layoutAttributesForInterItemGap(before indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { nil }

    // MARK: Changes and transitions

    /// Nothing to get ready.
    @objc(prepareForCollectionViewUpdates:) func prepare(forCollectionViewUpdates updateItems: [NSCollectionViewUpdateItem]) {}
    /// Nothing to finish.
    @objc func finalizeCollectionViewUpdates() {}
    /// Nothing to get ready.
    @objc(prepareForAnimatedBoundsChange:) func prepare(forAnimatedBoundsChange oldBounds: NSRect) {}
    /// Nothing to finish.
    @objc func finalizeAnimatedBoundsChange() {}
    /// Nothing to get ready.
    @objc(prepareForTransitionToLayout:) func prepareForTransition(to newLayout: NSCollectionViewLayout) {}
    /// Nothing to get ready.
    @objc(prepareForTransitionFromLayout:) func prepareForTransition(from oldLayout: NSCollectionViewLayout) {}
    /// Nothing to finish.
    @objc func finalizeLayoutTransition() {}

    /// Nil: an appearing item starts at its final place.
    @objc(initialLayoutAttributesForAppearingItemAtIndexPath:) func initialLayoutAttributesForAppearingItem(at itemIndexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { nil }
    /// Nil: a disappearing item stays where it was.
    @objc(finalLayoutAttributesForDisappearingItemAtIndexPath:) func finalLayoutAttributesForDisappearingItem(at itemIndexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { nil }
    /// Nil.
    @objc(initialLayoutAttributesForAppearingSupplementaryElementOfKind:atIndexPath:) func initialLayoutAttributesForAppearingSupplementaryElement(ofKind elementKind: NSCollectionView.SupplementaryElementKind, at elementIndexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { nil }
    /// Nil.
    @objc(finalLayoutAttributesForDisappearingSupplementaryElementOfKind:atIndexPath:) func finalLayoutAttributesForDisappearingSupplementaryElement(ofKind elementKind: NSCollectionView.SupplementaryElementKind, at elementIndexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { nil }
    /// Nil.
    @objc(initialLayoutAttributesForAppearingDecorationElementOfKind:atIndexPath:) func initialLayoutAttributesForAppearingDecorationElement(ofKind elementKind: NSCollectionView.DecorationElementKind, at decorationIndexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { nil }
    /// Nil.
    @objc(finalLayoutAttributesForDisappearingDecorationElementOfKind:atIndexPath:) func finalLayoutAttributesForDisappearingDecorationElement(ofKind elementKind: NSCollectionView.DecorationElementKind, at decorationIndexPath: IndexPath) -> NSCollectionViewLayoutAttributes? { nil }

    /// None.
    @objc(indexPathsToDeleteForSupplementaryViewOfKind:) func indexPathsToDeleteForSupplementaryView(ofKind elementKind: NSCollectionView.SupplementaryElementKind) -> Set<IndexPath> { [] }
    /// None.
    @objc(indexPathsToDeleteForDecorationViewOfKind:) func indexPathsToDeleteForDecorationView(ofKind elementKind: NSCollectionView.DecorationElementKind) -> Set<IndexPath> { [] }
    /// None.
    @objc(indexPathsToInsertForSupplementaryViewOfKind:) func indexPathsToInsertForSupplementaryView(ofKind elementKind: NSCollectionView.SupplementaryElementKind) -> Set<IndexPath> { [] }
    /// None.
    @objc(indexPathsToInsertForDecorationViewOfKind:) func indexPathsToInsertForDecorationView(ofKind elementKind: NSCollectionView.DecorationElementKind) -> Set<IndexPath> { [] }
}

/// What a layout model worked out: its settings and the frames from them.
final class LayoutModelBox<Model> {
    var model: Model
    var frames = CollectionFrames()
    init(_ model: Model) { self.model = model }
}

extension NSCollectionViewLayout {
    /// A new context of the class the layout's class names.
    @nonobjc func newInvalidationContext() -> NSCollectionViewLayoutInvalidationContext {
        let cls = (Swift.type(of: self).invalidationContextClass as? NSObject.Type) ?? NSCollectionViewLayoutInvalidationContext.self
        return cls.init() as! NSCollectionViewLayoutInvalidationContext
    }

    /// A view for a decoration kind: of the registered class, or the first view of the registered nib.
    @nonobjc func makeDecorationView(ofKind kind: String) -> NSView? {
        if let cls = decorationClasses[kind] as? NSView.Type { return cls.init(frame: .zero) }
        if let nib = decorationNibs[kind] {
            var objects: NSArray?
            if nib.instantiate(withOwner: nil, topLevelObjects: &objects) { return objects?.compactMap { $0 as? NSView }.first }
        }
        return nil
    }

    /// The drop target and gaps of a layout whose items sit in rows, from the frames it worked out.
    @nonobjc func rowGaps(_ frames: CollectionFrames, section: Int, interitemSpacing: CGFloat, lineSpacing: CGFloat) -> InterItemGaps {
        InterItemGaps(frames: frames.items.indices.contains(section) ? frames.items[section] : [],
                      interitemSpacing: Double(interitemSpacing), lineSpacing: Double(lineSpacing))
    }

    /// Attributes for the gap before an item, from the gaps of its section.
    @nonobjc func interItemGapAttributes(_ gaps: InterItemGaps, at indexPath: IndexPath) -> NSCollectionViewLayoutAttributes? {
        guard indexPath.count == 2, let frame = gaps.gap(before: indexPath[1]) else { return nil }
        let cls = (Swift.type(of: self).layoutAttributesClass as? NSCollectionViewLayoutAttributes.Type) ?? NSCollectionViewLayoutAttributes.self
        let attributes = cls.makeForInterItemGap(before: indexPath)
        attributes.frame = frame.rect
        return attributes
    }

    /// The drop target at a point, from the frames a layout of rows worked out: an item, or the gap before one.
    /// QUIRK: a point on an item drops on the item; one between items of a row on the gap spanning them; one beside a row's first item on a gap as wide as the item spacing; one past the end on a gap below the last item, one line spacing high; with no items, on an empty gap before the first. Observed on macOS 27.0.1 through NSCollectionViewFlowLayout.layoutAttributesForDropTarget(at:), pinned by CollectionTests.
    @nonobjc func dropTargetAttributes(_ frames: CollectionFrames, at point: NSPoint, interitemSpacing: CGFloat, lineSpacing: CGFloat) -> NSCollectionViewLayoutAttributes? {
        let section = frames.items.lastIndex { !$0.isEmpty }.map { last in
            frames.items.indices.first { s in !frames.items[s].isEmpty && (frames.items[s].last!.maxY > Double(point.y)) } ?? last
        } ?? 0
        let gaps = rowGaps(frames, section: section, interitemSpacing: interitemSpacing, lineSpacing: lineSpacing)
        let cls = (Swift.type(of: self).layoutAttributesClass as? NSCollectionViewLayoutAttributes.Type) ?? NSCollectionViewLayoutAttributes.self
        switch gaps.placement(x: Double(point.x), y: Double(point.y)) {
        case .item(let index):
            let attributes = cls.makeForItem(with: IndexPath(indexes: [section, index]))
            attributes.frame = gaps.frames[index].rect
            return attributes
        case .gap(let index, let frame):
            let attributes = cls.makeForInterItemGap(before: IndexPath(indexes: [section, index]))
            attributes.frame = frame.rect
            return attributes
        }
    }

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
            let bands: [(String, LayoutRect?)] = [(NSCollectionView.elementKindSectionHeader, frames.headers.indices.contains(section) ? frames.headers[section] : nil),
                                                   (NSCollectionView.elementKindSectionFooter, frames.footers.indices.contains(section) ? frames.footers[section] : nil)]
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
