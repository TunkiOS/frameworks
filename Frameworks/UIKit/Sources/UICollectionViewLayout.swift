import UIKitPrivate
import Foundation
import CoreGraphics
import QuartzCore

@objc @implementation
extension UICollectionViewLayoutAttributes {
    @nonobjc final let attributes = AttributesRecord()

    /// The untransformed frame: the size, around the center.
    @objc var frame: CGRect {
        get {
            let record = attributes
            return CGRect(x: record.center.x - record.size.width / 2, y: record.center.y - record.size.height / 2,
                          width: record.size.width, height: record.size.height)
        }
        set {
            attributes.size = newValue.size
            attributes.center = CGPoint(x: newValue.midX, y: newValue.midY)
        }
    }

    /// The center.
    @objc var center: CGPoint {
        get { attributes.center }
        set { attributes.center = newValue }
    }

    /// The size; changing it keeps the center.
    @objc var size: CGSize {
        get { attributes.size }
        set { attributes.size = newValue }
    }

    /// The 3D transform; the identity by default.
    @objc var transform3D: CATransform3D {
        get { attributes.transform3D }
        set { attributes.transform3D = newValue }
    }

    /// The bounds: the size at the origin.
    @objc var bounds: CGRect {
        get { CGRect(origin: .zero, size: attributes.size) }
        set { attributes.size = newValue.size }
    }

    /// The affine part of the transform.
    @objc var transform: CGAffineTransform {
        get { CATransform3DGetAffineTransform(attributes.transform3D) }
        set { attributes.transform3D = CATransform3DMakeAffineTransform(newValue) }
    }

    /// The opacity; 1 by default.
    @objc var alpha: CGFloat {
        get { attributes.alpha }
        set { attributes.alpha = newValue }
    }

    /// The place among overlapping elements; 0 by default.
    @objc var zIndex: Int {
        get { attributes.zIndex }
        set { attributes.zIndex = newValue }
    }


    /// Whether the element is hidden.
    @objc(hidden) var isHidden: Bool {
        @objc(isHidden) get { attributes.hidden }
        set { attributes.hidden = newValue }
    }

    /// The element's section and item.
    @objc var indexPath: IndexPath {
        get { attributes.indexPath }
        set { attributes.indexPath = newValue }
    }

    /// What the attributes describe.
    @objc var representedElementCategory: UICollectionView.ElementCategory { attributes.category }

    /// The kind of a supplementary or decoration view.
    @objc var representedElementKind: String? { attributes.kind }

    /// The element and where it is, and whatever else differs from new attributes.
    ///
    /// QUIRK: the words and their order; observed on Mac Catalyst 27.0, pinned by runObjectDescriptionTests.
    @objc(_compatDescription) private func compatDescription() -> String { LayoutAttributesText.line(of: self) }

    /// A copy of the same class with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = (type(of: self) as NSObject.Type).init() as! UICollectionViewLayoutAttributes
        copy.attributes.take(attributes)
        return copy
    }

    /// Whether another object is attributes of the same element with the same values.
    @objc(isEqual:) open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UICollectionViewLayoutAttributes else { return false }
        return other === self || other.attributes.matches(attributes)
    }

    /// A hash of the index path and kind.
    @objc open override var hash: Int {
        var hasher = Hasher()
        hasher.combine(attributes.indexPath)
        hasher.combine(attributes.kind)
        return hasher.finalize()
    }
}

extension UICollectionViewLayoutAttributes {
    /// Names the element the attributes describe; the factories, written in Objective-C, call it.
    @objc(_describeElementOfCategory:kind:) func describeElement(category: UInt, kind: String?) {
        attributes.category = UICollectionView.ElementCategory(rawValue: category) ?? .cell
        attributes.kind = kind
    }

    /// Attributes of a class (a subclass a layout names) for an element.
    @nonobjc static func make(_ attributesClass: AnyClass, indexPath: IndexPath, category: UICollectionView.ElementCategory,
                              kind: String?) -> UICollectionViewLayoutAttributes {
        let made = ((attributesClass as? UICollectionViewLayoutAttributes.Type ?? UICollectionViewLayoutAttributes.self) as NSObject.Type).init()
            as! UICollectionViewLayoutAttributes
        made.attributes.describe(indexPath: indexPath, category: category, kind: kind)
        return made
    }
}

/// The values of a set of layout attributes.
final class AttributesRecord {
    var center = CGPoint.zero
    var size = CGSize.zero
    var transform3D = CATransform3DIdentity
    var alpha: CGFloat = 1
    var zIndex = 0
    var hidden = false
    var indexPath = IndexPath()
    var category = UICollectionView.ElementCategory.cell
    var kind: String?
    /// Whether the layout leaves the width, and the height, to the view.
    var fitsWidth = false
    var fitsHeight = false
    /// The color of a list's own decoration.
    var color: UIColor?

    func describe(indexPath: IndexPath, category: UICollectionView.ElementCategory, kind: String?) {
        self.indexPath = indexPath
        self.category = category
        self.kind = kind
    }

    func take(_ other: AttributesRecord) {
        center = other.center
        size = other.size
        transform3D = other.transform3D
        alpha = other.alpha
        zIndex = other.zIndex
        hidden = other.hidden
        indexPath = other.indexPath
        category = other.category
        kind = other.kind
        fitsWidth = other.fitsWidth
        fitsHeight = other.fitsHeight
        color = other.color
    }

    func matches(_ other: AttributesRecord) -> Bool {
        center == other.center && size == other.size && CATransform3DEqualToTransform(transform3D, other.transform3D)
            && alpha == other.alpha && zIndex == other.zIndex && hidden == other.hidden && indexPath == other.indexPath
            && category == other.category && kind == other.kind
    }
}

@objc @implementation
extension UICollectionViewLayout {
    @nonobjc final let layoutState = LayoutRecord()

    /// Makes a layout that no collection view uses yet.
    @objc override init() {
        super.init()
        readDirection()
    }

    /// Makes a layout with its default settings; a flow layout reads its own from the archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        readDirection()
    }

    /// Writes nothing: only a flow layout has settings to archive.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}

    /// The collection view the layout places views for.
    @objc var collectionView: UICollectionView? { layoutState.collectionView }

    /// Marks the layout for preparing again before the collection view next lays out.
    @objc func invalidateLayout() {
        let context = makeInvalidationContext()
        context._compatSet(everything: true, dataSourceCounts: false)
        invalidateLayout(with: context)
    }

    /// Registers the class decoration views of a kind are made of; nil takes it away.
    @objc(registerClass:forDecorationViewOfKind:) func register(_ viewClass: AnyClass?, forDecorationViewOfKind elementKind: String) {
        layoutState.decorationClasses[elementKind] = viewClass
    }

    /// Registers the nib decoration views of a kind are loaded from; nil takes it away.
    @objc(registerNib:forDecorationViewOfKind:) func register(_ nib: UINib?, forDecorationViewOfKind elementKind: String) {
        layoutState.decorationNibs[elementKind] = nib
        if nib != nil { layoutState.decorationClasses[elementKind] = nil }
    }

    /// Marks the layout for preparing again and moves the collection view's content by the context's
    /// offset adjustment.
    @objc(invalidateLayoutWithContext:) func invalidateLayout(with context: UICollectionViewLayoutInvalidationContext) {
        layoutState.prepared = false
        guard let collectionView else { return }
        let offset = context.contentOffsetAdjustment
        if offset != .zero {
            collectionView.contentOffset = CGPoint(x: collectionView.contentOffset.x + offset.x, y: collectionView.contentOffset.y + offset.y)
        }
        collectionView.setNeedsLayout()
    }
}

/// The members the SDK declares in its `UISubclassingHooks` category.
@objc(UISubclassingHooks) @implementation
extension UICollectionViewLayout {
    /// The class of the attributes the layout makes: UICollectionViewLayoutAttributes.
    @objc class var layoutAttributesClass: AnyClass { UICollectionViewLayoutAttributes.self }

    /// Does nothing; subclasses work out their layout here.
    @objc(prepareLayout) func prepare() {}

    /// No attributes; subclasses give those of the elements that meet the rectangle.
    @objc(layoutAttributesForElementsInRect:)
    func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? { nil }

    /// No attributes; subclasses give an item's.
    @objc(layoutAttributesForItemAtIndexPath:)
    func layoutAttributesForItem(at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? { nil }

    /// No attributes; subclasses give a supplementary view's.
    @objc(layoutAttributesForSupplementaryViewOfKind:atIndexPath:)
    func layoutAttributesForSupplementaryView(ofKind elementKind: String, at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? { nil }

    /// No attributes; subclasses give a decoration view's.
    @objc(layoutAttributesForDecorationViewOfKind:atIndexPath:)
    func layoutAttributesForDecorationView(ofKind elementKind: String, at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? { nil }

    /// NO: a new bounds keeps the layout.
    @objc(shouldInvalidateLayoutForBoundsChange:) func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool { false }

    /// The proposed offset.
    @objc(targetContentOffsetForProposedContentOffset:withScrollingVelocity:)
    func targetContentOffset(forProposedContentOffset proposedContentOffset: CGPoint, withScrollingVelocity velocity: CGPoint) -> CGPoint {
        proposedContentOffset
    }

    /// The proposed offset.
    @objc(targetContentOffsetForProposedContentOffset:)
    func targetContentOffset(forProposedContentOffset proposedContentOffset: CGPoint) -> CGPoint {
        proposedContentOffset
    }

    /// Zero; subclasses give the size of everything they place.
    @objc var collectionViewContentSize: CGSize { .zero }

    /// The class of the invalidation contexts the layout makes: UICollectionViewLayoutInvalidationContext.
    @objc class var invalidationContextClass: AnyClass { UICollectionViewLayoutInvalidationContext.self }

    /// NO: a preferred size changes nothing here.
    @objc(shouldInvalidateLayoutForPreferredLayoutAttributes:withOriginalAttributes:)
    func shouldInvalidateLayout(forPreferredLayoutAttributes preferredAttributes: UICollectionViewLayoutAttributes,
                                withOriginalAttributes originalAttributes: UICollectionViewLayoutAttributes) -> Bool { false }

    /// A new context of the layout's context class that marks nothing.
    @objc(invalidationContextForPreferredLayoutAttributes:withOriginalAttributes:)
    func invalidationContext(forPreferredLayoutAttributes preferredAttributes: UICollectionViewLayoutAttributes,
                             withOriginalAttributes originalAttributes: UICollectionViewLayoutAttributes) -> UICollectionViewLayoutInvalidationContext {
        makeInvalidationContext()
    }

    /// A new context of the layout's context class that marks nothing.
    @objc(invalidationContextForBoundsChange:) func invalidationContext(forBoundsChange newBounds: CGRect) -> UICollectionViewLayoutInvalidationContext {
        makeInvalidationContext()
    }

    /// Left to right.
    @objc var developmentLayoutDirection: UIUserInterfaceLayoutDirection { .leftToRight }

    /// NO: the layout is not mirrored.
    @objc var flipsHorizontallyInOppositeLayoutDirection: Bool { false }
}

extension UICollectionViewLayout {
    /// Takes the layout's direction, and whether its places are turned around, from the getters a subclass overrides.
    ///
    /// QUIRK: they are asked while the layout is made and never again: a layout that answers from a property set later is not
    /// turned around. Observed on Mac Catalyst 27.0, pinned by runMirroredCollectionTests.
    @nonobjc func readDirection() {
        layoutState.flips = flipsHorizontallyInOppositeLayoutDirection
        layoutState.direction = developmentLayoutDirection
    }
}

/// The members the SDK declares in its `UIReorderingSupportHooks` category.
@objc(UIReorderingSupportHooks) @implementation
extension UICollectionViewLayout {
    /// The item under a point while items are being moved; the item's own place otherwise.
    @objc(targetIndexPathForInteractivelyMovingItem:withPosition:)
    func targetIndexPath(forInteractivelyMovingItem previousIndexPath: IndexPath, withPosition position: CGPoint) -> IndexPath? {
        guard let collectionView, collectionView.collection.movement != nil else { return previousIndexPath }
        let hit = CGRect(origin: position, size: CGSize(width: 1, height: 1))
        let under = (layoutAttributesForElements(in: hit) ?? []).first {
            $0.representedElementCategory == .cell && $0.frame.contains(position)
        }
        return under?.indexPath ?? previousIndexPath
    }

    /// A copy of the item's attributes centered on the point, above every other element.
    @objc(layoutAttributesForInteractivelyMovingItemAtIndexPath:withTargetPosition:)
    func layoutAttributesForInteractivelyMovingItem(at indexPath: IndexPath, withTargetPosition position: CGPoint) -> UICollectionViewLayoutAttributes {
        let made = (layoutAttributesForItem(at: indexPath)?.copy() as? UICollectionViewLayoutAttributes)
            ?? UICollectionViewLayoutAttributes.make(type(of: self).layoutAttributesClass, indexPath: indexPath, category: .cell, kind: nil)
        made.center = position
        // Observed on Mac Catalyst 27: the moving item's zIndex is NSIntegerMax (runCollectionLayoutHookTests).
        made.zIndex = Int.max
        return made
    }

    /// A context with the items being moved, their places before and the point they are at.
    @objc(invalidationContextForInteractivelyMovingItems:withTargetPosition:previousIndexPaths:previousPosition:)
    func invalidationContext(forInteractivelyMovingItems targetIndexPaths: [IndexPath], withTargetPosition targetPosition: CGPoint,
                             previousIndexPaths: [IndexPath], previousPosition: CGPoint) -> UICollectionViewLayoutInvalidationContext {
        let context = makeInvalidationContext()
        context._compatSetMoving(targets: targetIndexPaths, previous: previousIndexPaths, position: targetPosition)
        return context
    }

    /// A context with the items' final and previous places.
    @objc(invalidationContextForEndingInteractiveMovementOfItemsToFinalIndexPaths:previousIndexPaths:movementCancelled:)
    func invalidationContextForEndingInteractiveMovementOfItems(toFinalIndexPaths indexPaths: [IndexPath], previousIndexPaths: [IndexPath],
                                                                movementCancelled: Bool) -> UICollectionViewLayoutInvalidationContext {
        let context = makeInvalidationContext()
        context._compatSetMoving(targets: indexPaths, previous: previousIndexPaths, position: .zero)
        return context
    }
}

/// The state a layout keeps for its collection view.
final class LayoutRecord {
    weak var collectionView: UICollectionView?
    /// Whether `prepareLayout` has run since the layout was last invalidated.
    var prepared = false
    /// What its `flipsHorizontallyInOppositeLayoutDirection` and `developmentLayoutDirection` were when it was made.
    var flips = false
    var direction = UIUserInterfaceLayoutDirection.leftToRight
    var decorationClasses: [String: AnyClass] = [:]
    var decorationNibs: [String: UINib] = [:]
}
