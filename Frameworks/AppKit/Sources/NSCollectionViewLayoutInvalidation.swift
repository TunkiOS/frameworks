#if os(macOS)
import AppKitPrivate
import Foundation

// What a layout is told when it must work things out again (an invalidation
// context), a change made to the items (an update item), and the layout that
// stands between two others while a collection view changes layout.

@objc @implementation
extension NSCollectionViewLayoutInvalidationContext {
    private final var everything = false
    private final var dataSourceCounts = false
    private final var items: Set<IndexPath>?
    private final var supplementaries: [String: Set<IndexPath>]?
    private final var decorations: [String: Set<IndexPath>]?
    private var offsetAdjustment = NSPoint.zero
    private var sizeAdjustment = NSSize.zero

    /// Makes a context that names nothing.
    /// QUIRK: a new context names no element and asks for neither everything nor the counts; observed on macOS 27.0.1 through NSCollectionViewLayoutInvalidationContext, pinned by CollectionTests.
    @objc override init() { super.init() }

    /// Whether everything needs working out again.
    @objc var invalidateEverything: Bool { everything }
    /// Whether the counts need asking for again.
    @objc var invalidateDataSourceCounts: Bool { dataSourceCounts }

    /// Adds the items to those named.
    @objc(invalidateItemsAtIndexPaths:) func invalidateItems(at indexPaths: Set<IndexPath>) {
        items = (items ?? []).union(indexPaths)
    }
    /// Adds supplementary views of a kind to those named.
    @objc(invalidateSupplementaryElementsOfKind:atIndexPaths:) func invalidateSupplementaryElements(ofKind elementKind: NSCollectionView.SupplementaryElementKind, at indexPaths: Set<IndexPath>) {
        var named = supplementaries ?? [:]
        named[elementKind, default: []].formUnion(indexPaths)
        supplementaries = named
    }
    /// Adds decoration views of a kind to those named.
    @objc(invalidateDecorationElementsOfKind:atIndexPaths:) func invalidateDecorationElements(ofKind elementKind: NSCollectionView.DecorationElementKind, at indexPaths: Set<IndexPath>) {
        var named = decorations ?? [:]
        named[elementKind, default: []].formUnion(indexPaths)
        decorations = named
    }

    /// The items named, or nil before any.
    @objc var invalidatedItemIndexPaths: Set<IndexPath>? { items }
    /// The supplementary views named, by kind, or nil before any.
    @objc var invalidatedSupplementaryIndexPaths: [NSCollectionView.SupplementaryElementKind: Set<IndexPath>]? { supplementaries }
    /// The decoration views named, by kind, or nil before any.
    @objc var invalidatedDecorationIndexPaths: [NSCollectionView.DecorationElementKind: Set<IndexPath>]? { decorations }

    /// How far to scroll the content with the change.
    @objc var contentOffsetAdjustment: NSPoint {
        get { offsetAdjustment }
        set { offsetAdjustment = newValue }
    }
    /// How much the content's size changes.
    @objc var contentSizeAdjustment: NSSize {
        get { sizeAdjustment }
        set { sizeAdjustment = newValue }
    }
}

extension NSCollectionViewLayoutInvalidationContext {
    /// A context of the class given that asks for everything, and the counts, to be worked out again, as reloading does.
    @nonobjc static func reloading(_ cls: AnyClass) -> NSCollectionViewLayoutInvalidationContext {
        let context = ((cls as? NSObject.Type) ?? NSCollectionViewLayoutInvalidationContext.self).init() as! NSCollectionViewLayoutInvalidationContext
        context.everything = true
        context.dataSourceCounts = true
        return context
    }
}

@objc @implementation
extension NSCollectionViewFlowLayoutInvalidationContext {
    private var delegateMetrics = true
    private var flowAttributes = true

    /// Makes a context that asks for both the delegate's metrics and the layout's own to be read again.
    /// QUIRK: a new flow context asks for both; one a flow layout makes for a change of bounds asks for neither; observed on macOS 27.0.1 through NSCollectionViewFlowLayoutInvalidationContext, pinned by CollectionTests.
    @objc override init() { super.init() }

    /// Whether the delegate's sizes and spacing need asking for again.
    @objc var invalidateFlowLayoutDelegateMetrics: Bool {
        get { delegateMetrics }
        set { delegateMetrics = newValue }
    }
    /// Whether the layout's own sizes and spacing need reading again.
    @objc var invalidateFlowLayoutAttributes: Bool {
        get { flowAttributes }
        set { flowAttributes = newValue }
    }
}

@objc @implementation
extension NSCollectionViewUpdateItem {
    private final var before: NSIndexPath?
    private final var after: NSIndexPath?
    private final var action = NSCollectionView.UpdateAction.insert

    /// Makes an insertion with no index paths.
    /// QUIRK: a new update item has neither index path and stands for an insertion; observed on macOS 27.0.1 through NSCollectionViewUpdateItem, pinned by CollectionTests.
    @objc override init() { super.init() }

    /// Where the item was, or nil for an insertion.
    @objc var indexPathBeforeUpdate: IndexPath? { before as IndexPath? }
    /// Where the item is now, or nil for a deletion.
    @objc var indexPathAfterUpdate: IndexPath? { after as IndexPath? }
    /// The kind of change.
    @objc var updateAction: NSCollectionView.UpdateAction { action }
}

extension NSCollectionViewUpdateItem {
    /// An update item for a change.
    @nonobjc static func change(_ action: NSCollectionView.UpdateAction, before: IndexPath?, after: IndexPath?) -> NSCollectionViewUpdateItem {
        let item = NSCollectionViewUpdateItem()
        item.action = action
        item.before = before as NSIndexPath?
        item.after = after as NSIndexPath?
        return item
    }
}

@objc @implementation
extension NSCollectionViewTransitionLayout {
    private final var fromLayout: NSCollectionViewLayout?
    private final var toLayout: NSCollectionViewLayout?
    private var progress: CGFloat = 0

    /// Not a way to make a transition layout: it raises, as the two layouts are needed.
    /// QUIRK: init raises an internal inconsistency exception instead of making a layout without its two layouts; observed on macOS 27.0.1 through NSCollectionViewTransitionLayout(), pinned by CollectionTests.
    @objc override init() {
        super.init()
        NSException(name: .internalInconsistencyException, reason: "a transition layout is made with initWithCurrentLayout:nextLayout:").raise()
    }

    /// Makes a layout without its two layouts; the archive is not read.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Makes a layout between two, at the start.
    @objc(initWithCurrentLayout:nextLayout:) init(currentLayout: NSCollectionViewLayout, nextLayout newLayout: NSCollectionViewLayout) {
        fromLayout = currentLayout
        toLayout = newLayout
        super.init()
    }

    /// How far along the change is; any value is kept as given.
    /// QUIRK: the progress is not held between 0 and 1; observed on macOS 27.0.1 through NSCollectionViewTransitionLayout.transitionProgress, pinned by CollectionTests.
    @objc var transitionProgress: CGFloat {
        get { progress }
        set { progress = newValue; invalidateLayout() }
    }
    /// The layout the change starts from.
    @objc var currentLayout: NSCollectionViewLayout { fromLayout ?? NSCollectionViewLayout() }
    /// The layout the change ends at.
    @objc var nextLayout: NSCollectionViewLayout { toLayout ?? NSCollectionViewLayout() }

    /// Does nothing that can be read back.
    /// QUIRK: a value given here is not given back by valueForAnimatedKey:, which stays 0, inside a collection view or not; observed on macOS 27.0.1 through NSCollectionViewTransitionLayout, pinned by CollectionTests.
    @objc(updateValue:forAnimatedKey:) func updateValue(_ value: CGFloat, forAnimatedKey key: NSCollectionViewTransitionLayout.AnimatedKey) {}
    /// 0.
    @objc(valueForAnimatedKey:) func value(forAnimatedKey key: NSCollectionViewTransitionLayout.AnimatedKey) -> CGFloat { 0 }
}
#endif
