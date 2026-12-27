import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UICollectionViewLayoutInvalidationContext {
    @nonobjc final let record = InvalidationRecord()

    /// Gives the context whether everything and the counts are out of date.
    @objc(_compatSetEverything:dataSourceCounts:) func _compatSet(everything: Bool, dataSourceCounts counts: Bool) {
        record.everything = everything
        record.counts = counts
    }

    /// Gives the context the items being moved and where they are.
    @objc(_compatSetMovingTargets:previous:position:) func _compatSetMoving(targets: [IndexPath]?, previous: [IndexPath]?, position: CGPoint) {
        record.movingTargets = targets
        record.movingPrevious = previous
        record.movementTarget = position
    }

    /// Whether the whole layout is out of date; NO for a new context.
    @objc var invalidateEverything: Bool { record.everything }

    /// Whether the counts may have changed; NO for a new context.
    @objc var invalidateDataSourceCounts: Bool { record.counts }

    /// Adds items to those marked, each once, in the order they were first marked.
    @objc(invalidateItemsAtIndexPaths:) func invalidateItems(at indexPaths: [IndexPath]) {
        record.items = InvalidationRecord.adding(indexPaths, to: record.items)
    }

    /// Adds supplementary views of a kind to those marked.
    @objc(invalidateSupplementaryElementsOfKind:atIndexPaths:) func invalidateSupplementaryElements(ofKind elementKind: String, at indexPaths: [IndexPath]) {
        record.supplementaries[elementKind] = InvalidationRecord.adding(indexPaths, to: record.supplementaries[elementKind])
    }

    /// Adds decoration views of a kind to those marked.
    @objc(invalidateDecorationElementsOfKind:atIndexPaths:) func invalidateDecorationElements(ofKind elementKind: String, at indexPaths: [IndexPath]) {
        record.decorations[elementKind] = InvalidationRecord.adding(indexPaths, to: record.decorations[elementKind])
    }

    /// The items marked; nil when none are.
    @objc var invalidatedItemIndexPaths: [IndexPath]? { record.items }

    /// The supplementary views marked, by kind; nil when none are.
    @objc var invalidatedSupplementaryIndexPaths: [String: [IndexPath]]? { record.supplementaries.isEmpty ? nil : record.supplementaries }

    /// The decoration views marked, by kind; nil when none are.
    @objc var invalidatedDecorationIndexPaths: [String: [IndexPath]]? { record.decorations.isEmpty ? nil : record.decorations }

    /// How far the content offset moves; zero by default.
    @objc var contentOffsetAdjustment: CGPoint {
        get { record.offsetAdjustment }
        set { record.offsetAdjustment = newValue }
    }

    /// How much the content size grows; zero by default.
    @objc var contentSizeAdjustment: CGSize {
        get { record.sizeAdjustment }
        set { record.sizeAdjustment = newValue }
    }

    /// The places of the items being moved, before this change.
    @objc var previousIndexPathsForInteractivelyMovingItems: [IndexPath]? { record.movingPrevious }

    /// The places of the items being moved, after this change.
    @objc var targetIndexPathsForInteractivelyMovingItems: [IndexPath]? { record.movingTargets }

    /// Where the items being moved are; zero when none are.
    @objc var interactiveMovementTarget: CGPoint { record.movementTarget }
}

/// What an invalidation context has been told.
final class InvalidationRecord {
    var everything = false
    var counts = false
    var items: [IndexPath]?
    var supplementaries: [String: [IndexPath]] = [:]
    var decorations: [String: [IndexPath]] = [:]
    var offsetAdjustment = CGPoint.zero
    var sizeAdjustment = CGSize.zero
    var movingTargets: [IndexPath]?
    var movingPrevious: [IndexPath]?
    var movementTarget = CGPoint.zero

    static func adding(_ paths: [IndexPath], to existing: [IndexPath]?) -> [IndexPath] {
        var result = existing ?? []
        for path in paths where !result.contains(path) { result.append(path) }
        return result
    }
}

@objc @implementation
extension UICollectionViewFlowLayoutInvalidationContext {
    /// Whether the delegate is asked again; YES by default.
    @objc var invalidateFlowLayoutDelegateMetrics = true

    /// Whether every frame is worked out again; YES by default.
    @objc var invalidateFlowLayoutAttributes = true
}

@objc @implementation
extension UICollectionViewUpdateItem {
    @nonobjc final var before: NSIndexPath?
    @nonobjc final var after: NSIndexPath?
    /// QUIRK: an item made with nothing inserts at no place; observed on Mac Catalyst 27.0, pinned by
    /// runValueArchivingTests.
    @nonobjc final var action = UICollectionViewUpdateItem.Action.insert

    /// Gives a new update item its places and action.
    @objc(_compatConfigureWithBefore:after:action:) func _compatConfigure(before: IndexPath?, after: IndexPath?, action: UICollectionViewUpdateItem.Action) {
        self.before = before.map { $0 as NSIndexPath }
        self.after = after.map { $0 as NSIndexPath }
        self.action = action
    }

    /// Where the item was; nil for an insertion.
    @objc var indexPathBeforeUpdate: IndexPath? { before.map { $0 as IndexPath } }

    /// Where the item is now; nil for a deletion.
    @objc var indexPathAfterUpdate: IndexPath? { after.map { $0 as IndexPath } }

    /// What happens to the item.
    @objc var updateAction: UICollectionViewUpdateItem.Action { action }

    /// Items are equal when their places and actions are.
    @objc(_compatIsEqual:) private func compatIsEqual(_ object: Any?) -> Bool {
        guard let other = object as? UICollectionViewUpdateItem else { return false }
        return other.before == before && other.after == after && other.action == action
    }

    /// The same for equal items.
    @objc(_compatHash) private func compatHash() -> Int { action.rawValue ^ (before?.hash ?? 0) ^ (after?.hash ?? 0) }
}

/// Copies, which the SDK does not declare and the system's class makes (UndeclaredConformances.m).
extension UICollectionViewUpdateItem {
    /// A new item of the same places and action.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = (type(of: self) as NSObject.Type).init() as! UICollectionViewUpdateItem
        made.before = before
        made.after = after
        made.action = action
        return made
    }
}

@objc @implementation
extension UICollectionViewTransitionLayout {
    @nonobjc final let transition: TransitionRecord

    /// Raises: the layout goes from one to another, which `init` has not got.
    /// QUIRK: NSInternalInconsistencyException; observed on Mac Catalyst 27.0, pinned by runMadeRaiseTests.
    @objc override init() {
        raiseForInit("UICollectionViewTransitionLayout", .internalInconsistencyException, use: "initWithCurrentLayout:nextLayout:")
        transition = TransitionRecord(current: UICollectionViewLayout(), next: UICollectionViewLayout())
        super.init()
    }

    /// A layout between two.
    @objc(initWithCurrentLayout:nextLayout:) init(currentLayout: UICollectionViewLayout, nextLayout newLayout: UICollectionViewLayout) {
        transition = TransitionRecord(current: currentLayout, next: newLayout)
        super.init()
    }

    /// A layout between two plain layouts; nothing is read from the archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        transition = TransitionRecord(current: UICollectionViewLayout(), next: UICollectionViewLayout())
        super.init(coder: coder)
    }

    /// How far along the change is, from 0 to 1; 0 at first.
    @objc var transitionProgress: CGFloat {
        get { transition.progress }
        set {
            transition.progress = newValue
            invalidateLayout()
        }
    }

    /// The layout being left.
    @objc var currentLayout: UICollectionViewLayout { transition.current }

    /// The layout being moved to.
    @objc var nextLayout: UICollectionViewLayout { transition.next }

    /// Keeps a value for a key while the layout is a collection view's.
    /// QUIRK: a layout no collection view uses keeps nothing, so `valueForAnimatedKey:` still answers 0;
    /// observed on Mac Catalyst 27, pinned by runCollectionLayoutHookTests.
    @objc(updateValue:forAnimatedKey:) func updateValue(_ value: CGFloat, forAnimatedKey key: String) {
        guard collectionView != nil else { return }
        transition.values[key] = value
    }

    /// A value kept for a key; 0 when there is none.
    @objc(valueForAnimatedKey:) func value(forAnimatedKey key: String) -> CGFloat { transition.values[key] ?? 0 }

    /// Prepares both layouts for the collection view and works out the frames in between.
    @objc(prepareLayout) open override func prepare() {
        super.prepare()
        guard let collectionView else { return }
        for layout in [transition.current, transition.next] {
            layout.layoutState.collectionView = collectionView
            layout.prepare()
        }
    }

    /// The larger of the two layouts' content sizes, in between by the progress.
    @objc open override var collectionViewContentSize: CGSize {
        let from = transition.current.collectionViewContentSize, to = transition.next.collectionViewContentSize
        let t = transition.progress
        return CGSize(width: from.width + (to.width - from.width) * t, height: from.height + (to.height - from.height) * t)
    }

    /// The attributes of the elements, each in between its place in the two layouts.
    @objc(layoutAttributesForElementsInRect:)
    open override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        let everything = CGRect(origin: .zero, size: CGSize(width: max(rect.maxX, collectionViewContentSize.width) + 1_000_000,
                                                             height: max(rect.maxY, collectionViewContentSize.height) + 1_000_000))
        let from = transition.current.layoutAttributesForElements(in: everything) ?? []
        let to = transition.next.layoutAttributesForElements(in: everything) ?? []
        return transition.blend(from: from, to: to).filter { $0.frame.intersects(rect) }
    }

    /// An item's attributes, in between its place in the two layouts.
    @objc(layoutAttributesForItemAtIndexPath:)
    open override func layoutAttributesForItem(at indexPath: IndexPath) -> UICollectionViewLayoutAttributes? {
        let from = transition.current.layoutAttributesForItem(at: indexPath)
        let to = transition.next.layoutAttributesForItem(at: indexPath)
        return transition.blend(from, to)
    }
}

/// The two layouts of a transition layout and how far along it is.
final class TransitionRecord {
    let current: UICollectionViewLayout
    let next: UICollectionViewLayout
    var progress: CGFloat = 0
    var values: [String: CGFloat] = [:]

    init(current: UICollectionViewLayout, next: UICollectionViewLayout) {
        self.current = current
        self.next = next
    }

    func blend(_ from: UICollectionViewLayoutAttributes?, _ to: UICollectionViewLayoutAttributes?) -> UICollectionViewLayoutAttributes? {
        guard let base = from ?? to else { return nil }
        let made = base.copy() as! UICollectionViewLayoutAttributes
        guard let from, let to else { return made }
        let t = progress
        made.center = CGPoint(x: from.center.x + (to.center.x - from.center.x) * t, y: from.center.y + (to.center.y - from.center.y) * t)
        made.size = CGSize(width: from.size.width + (to.size.width - from.size.width) * t,
                           height: from.size.height + (to.size.height - from.size.height) * t)
        made.alpha = from.alpha + (to.alpha - from.alpha) * t
        return made
    }

    func blend(from: [UICollectionViewLayoutAttributes], to: [UICollectionViewLayoutAttributes]) -> [UICollectionViewLayoutAttributes] {
        func key(_ a: UICollectionViewLayoutAttributes) -> String {
            "\(a.representedElementCategory.rawValue)/\(a.representedElementKind ?? "")/\(a.indexPath)"
        }
        var targets: [String: UICollectionViewLayoutAttributes] = [:]
        for attributes in to { targets[key(attributes)] = attributes }
        var seen = Set<String>()
        var result: [UICollectionViewLayoutAttributes] = []
        for attributes in from {
            let k = key(attributes)
            seen.insert(k)
            if let made = blend(attributes, targets[k]) { result.append(made) }
        }
        for attributes in to where !seen.contains(key(attributes)) {
            if let made = blend(nil, attributes) { result.append(made) }
        }
        return result
    }
}

extension UICollectionViewLayout {
    /// A new context of the layout's context class.
    @nonobjc func makeInvalidationContext() -> UICollectionViewLayoutInvalidationContext {
        let contextClass = (type(of: self).invalidationContextClass as? NSObject.Type) ?? UICollectionViewLayoutInvalidationContext.self
        return contextClass.init() as? UICollectionViewLayoutInvalidationContext ?? UICollectionViewLayoutInvalidationContext()
    }
}

@objc(UIUpdateSupportHooks) @implementation
extension UICollectionViewLayout {
    /// Does nothing; subclasses hear of the coming changes here.
    @objc(prepareForCollectionViewUpdates:) func prepare(forCollectionViewUpdates updateItems: [UICollectionViewUpdateItem]) {}

    /// Does nothing; subclasses hear that the changes are done here.
    @objc func finalizeCollectionViewUpdates() {}

    /// Does nothing; subclasses hear of an animated change of bounds here.
    @objc(prepareForAnimatedBoundsChange:) func prepare(forAnimatedBoundsChange oldBounds: CGRect) {}

    /// Does nothing; subclasses hear that an animated change of bounds is over here.
    @objc func finalizeAnimatedBoundsChange() {}

    /// Does nothing; subclasses hear the collection view is changing to this layout here.
    @objc(prepareForTransitionToLayout:) func prepareForTransition(to newLayout: UICollectionViewLayout) {}

    /// Does nothing; subclasses hear the collection view is changing from this layout here.
    @objc(prepareForTransitionFromLayout:) func prepareForTransition(from oldLayout: UICollectionViewLayout) {}

    /// Does nothing; subclasses hear that a change of layout is over here.
    @objc func finalizeLayoutTransition() {}

    /// Nil: the item takes its final attributes.
    @objc(initialLayoutAttributesForAppearingItemAtIndexPath:)
    func initialLayoutAttributesForAppearingItem(at itemIndexPath: IndexPath) -> UICollectionViewLayoutAttributes? { nil }

    /// Nil: the item keeps its attributes.
    @objc(finalLayoutAttributesForDisappearingItemAtIndexPath:)
    func finalLayoutAttributesForDisappearingItem(at itemIndexPath: IndexPath) -> UICollectionViewLayoutAttributes? { nil }

    /// Nil.
    @objc(initialLayoutAttributesForAppearingSupplementaryElementOfKind:atIndexPath:)
    func initialLayoutAttributesForAppearingSupplementaryElement(ofKind elementKind: String, at elementIndexPath: IndexPath) -> UICollectionViewLayoutAttributes? { nil }

    /// Nil.
    @objc(finalLayoutAttributesForDisappearingSupplementaryElementOfKind:atIndexPath:)
    func finalLayoutAttributesForDisappearingSupplementaryElement(ofKind elementKind: String, at elementIndexPath: IndexPath) -> UICollectionViewLayoutAttributes? { nil }

    /// Nil.
    @objc(initialLayoutAttributesForAppearingDecorationElementOfKind:atIndexPath:)
    func initialLayoutAttributesForAppearingDecorationElement(ofKind elementKind: String, at decorationIndexPath: IndexPath) -> UICollectionViewLayoutAttributes? { nil }

    /// Nil.
    @objc(finalLayoutAttributesForDisappearingDecorationElementOfKind:atIndexPath:)
    func finalLayoutAttributesForDisappearingDecorationElement(ofKind elementKind: String, at decorationIndexPath: IndexPath) -> UICollectionViewLayoutAttributes? { nil }

    /// None.
    @objc(indexPathsToDeleteForSupplementaryViewOfKind:) func indexPathsToDeleteForSupplementaryView(ofKind elementKind: String) -> [IndexPath] { [] }

    /// None.
    @objc(indexPathsToDeleteForDecorationViewOfKind:) func indexPathsToDeleteForDecorationView(ofKind elementKind: String) -> [IndexPath] { [] }

    /// None.
    @objc(indexPathsToInsertForSupplementaryViewOfKind:) func indexPathsToInsertForSupplementaryView(ofKind elementKind: String) -> [IndexPath] { [] }

    /// None.
    @objc(indexPathsToInsertForDecorationViewOfKind:) func indexPathsToInsertForDecorationView(ofKind elementKind: String) -> [IndexPath] { [] }
}
