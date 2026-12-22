#if os(macOS)
import AppKitPrivate
import Foundation

@objc @implementation
extension NSScrubber {
    @objc weak var dataSource: NSScrubberDataSource?
    @objc weak var delegate: NSScrubberDelegate?

    private var placer: NSScrubberLayout = NSScrubberFlowLayout()
    private var itemCount = 0
    private var selection = -1
    private var scrubberMode = NSScrubber.Mode.fixed
    private var alignment = NSScrubber.Alignment.none
    private var continuousSelection = false
    private var floatsSelection = false
    private var backgroundStyle: NSScrubberSelectionStyle?
    private var overlayStyle: NSScrubberSelectionStyle?
    private var arrowButtons = false
    private var backgroundFill: NSColor? = .controlBackgroundColor
    private var itemClasses: [NSUserInterfaceItemIdentifier: AnyClass] = [:]
    private var itemNibs: [NSUserInterfaceItemIdentifier: NSNib] = [:]
    private var highlight = -1
    private var additionalContentIndicators = false
    private var background: NSView?
    private var shownItems: [Int: NSScrubberItemView] = [:]
    private var batchDepth = 0

    /// Makes a scrubber from an archive.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init(coder: coder)!
        placer._attach(to: self)
    }

    /// Makes a scrubber with the frame given.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        placer._attach(to: self)
    }

    /// Makes a scrubber with an empty frame.
    @objc override init() {
        super.init()
        placer._attach(to: self)
    }

    /// The layout; a flow layout unless set. A layout given here places
    /// this scrubber's items from then on.
    @objc var scrubberLayout: NSScrubberLayout {
        get { placer }
        set {
            if placer !== newValue { placer._attach(to: nil) }
            placer = newValue
            placer._attach(to: self)
            needsLayout = true
        }
    }

    /// The count the data source gave at the last reload.
    @objc var numberOfItems: Int { itemCount }

    /// The item under the user's finger; -1 for none, as there is no
    /// finger without a Touch Bar.
    @objc var highlightedIndex: Int { highlight }

    /// Whether shadows at the ends show there is more; no unless set.
    @objc var showsAdditionalContentIndicators: Bool {
        get { additionalContentIndicators }
        set { additionalContentIndicators = newValue }
    }

    /// The view behind the items; none unless set. It fills the scrubber,
    /// behind the item views.
    @objc var backgroundView: NSView? {
        get { background }
        set {
            background?.removeFromSuperview()
            background = newValue
            if let newValue {
                newValue.frame = bounds
                addSubview(newValue, positioned: .below, relativeTo: nil)
            }
        }
    }

    /// The selected index; -1 for none. Setting it does not tell the
    /// delegate, which hears only of the user's choices.
    @objc var selectedIndex: Int {
        get { selection }
        set { selection = newValue }
    }

    /// How a pan acts; fixed unless set.
    @objc var mode: NSScrubber.Mode {
        get { scrubberMode }
        set { scrubberMode = newValue }
    }

    /// Where selected items rest; nowhere in particular unless set.
    @objc var itemAlignment: NSScrubber.Alignment {
        get { alignment }
        set { alignment = newValue }
    }

    /// Whether selection follows the finger; no unless set.
    @objc(continuous) var isContinuous: Bool {
        @objc(isContinuous) get { continuousSelection }
        @objc(setContinuous:) set { continuousSelection = newValue }
    }

    /// Whether selection views glide between items; no unless set.
    @objc var floatsSelectionViews: Bool {
        get { floatsSelection }
        set { floatsSelection = newValue }
    }

    /// The look behind the selected item; none unless set.
    @objc var selectionBackgroundStyle: NSScrubberSelectionStyle? {
        get { backgroundStyle }
        set { backgroundStyle = newValue }
    }

    /// The look over the selected item; none unless set.
    @objc var selectionOverlayStyle: NSScrubberSelectionStyle? {
        get { overlayStyle }
        set { overlayStyle = newValue }
    }

    /// Whether arrow buttons page through the items; no unless set.
    @objc var showsArrowButtons: Bool {
        get { arrowButtons }
        set { arrowButtons = newValue }
    }

    /// The colour behind the items; the control background colour unless set.
    @objc var backgroundColor: NSColor? {
        get { backgroundFill }
        set { backgroundFill = newValue?.copy() as? NSColor }
    }

    /// Reads the item count from the data source again and lays out anew,
    /// asking for every item's view again.
    @objc func reloadData() {
        for view in shownItems.values { view.removeFromSuperview() }
        shownItems = [:]
        refreshCount()
    }

    /// Reads the count from the data source and marks the layout out of
    /// date, unless a batch of updates is running.
    @nonobjc private final func refreshCount() {
        guard batchDepth == 0 else { return }
        itemCount = dataSource.map { $0.numberOfItems(for: self) } ?? 0
        placer.invalidateLayout()
        needsLayout = true
    }

    /// Runs the block, then reads the count once for all its changes.
    @objc(performSequentialBatchUpdates:) func performSequentialBatchUpdates(_ updateBlock: () -> Void) {
        batchDepth += 1
        updateBlock()
        batchDepth -= 1
        refreshCount()
    }

    /// Moves the selection and the shown views past the inserted items and
    /// reads the count again.
    /// QUIRK: on macOS 27.0.1 inserting, removing and moving items kept the
    /// selection on the same item; pinned by TouchBarItemTests.
    @objc(insertItemsAtIndexes:) func insertItems(at indexes: IndexSet) {
        let inserted = Array(indexes)
        selection = ScrubberIndexes.afterInserting(inserted, into: selection)
        shownItems = Dictionary(uniqueKeysWithValues: shownItems.map { (ScrubberIndexes.afterInserting(inserted, into: $0.key), $0.value) })
        refreshCount()
    }

    /// Drops the removed items' views, moves the selection and the other
    /// views back, and reads the count again. A removed selection is lost.
    @objc(removeItemsAtIndexes:) func removeItems(at indexes: IndexSet) {
        let removed = Array(indexes)
        selection = ScrubberIndexes.afterRemoving(removed, from: selection)
        var moved: [Int: NSScrubberItemView] = [:]
        for (index, view) in shownItems {
            let after = ScrubberIndexes.afterRemoving(removed, from: index)
            if after < 0 { view.removeFromSuperview() } else { moved[after] = view }
        }
        shownItems = moved
        refreshCount()
    }

    /// Asks the data source again for the views of the items, when they are
    /// shown.
    @objc(reloadItemsAtIndexes:) func reloadItems(at indexes: IndexSet) {
        for index in indexes {
            shownItems.removeValue(forKey: index)?.removeFromSuperview()
        }
        if let layout = placer as? NSScrubberFlowLayout { layout.invalidateLayoutForItems(at: indexes) } else { placer.invalidateLayout() }
        needsLayout = true
    }

    /// Moves an item, and the selection with it.
    @objc(moveItemAtIndex:toIndex:) func moveItem(at oldIndex: Int, to newIndex: Int) {
        selection = ScrubberIndexes.afterMoving(from: oldIndex, to: newIndex, index: selection)
        shownItems = Dictionary(uniqueKeysWithValues: shownItems.map {
            (ScrubberIndexes.afterMoving(from: oldIndex, to: newIndex, index: $0.key), $0.value)
        })
        placer.invalidateLayout()
        needsLayout = true
    }

    /// The view of the item, when a layout pass has shown it; nil otherwise.
    @objc(itemViewForItemAtIndex:) func itemViewForItem(at index: Int) -> NSScrubberItemView? { shownItems[index] }

    /// Shows the items the layout places in the visible part, asking the
    /// data source for the views of those not shown yet, and lets go of
    /// the views of items no longer visible.
    @objc public override func layout() {
        super.layout()
        background?.frame = bounds
        guard let dataSource else { return }
        let visible = placer.layoutAttributesForItems(in: placer.visibleRect).filter { $0.itemIndex >= 0 && $0.itemIndex < itemCount }
        let wanted = Set(visible.map(\.itemIndex))
        for (index, view) in shownItems where !wanted.contains(index) {
            view.removeFromSuperview()
            shownItems[index] = nil
        }
        for attributes in visible {
            let view = shownItems[attributes.itemIndex] ?? dataSource.scrubber(self, viewForItemAt: attributes.itemIndex)
            shownItems[attributes.itemIndex] = view
            if view.superview !== self { addSubview(view) }
            view.frame = attributes.frame
            view.alphaValue = attributes.alpha
            view.isSelected = attributes.itemIndex == selection
            view.isHighlighted = attributes.itemIndex == highlight
            view.apply(attributes)
        }
    }

    /// Nothing scrolls without a Touch Bar to show the items on, so there is
    /// nothing to move.
    @objc(scrollItemAtIndex:toAlignment:) func scrollItem(at index: Int, to alignment: NSScrubber.Alignment) {}

    /// Remembers the item view class for an identifier, or forgets it for nil.
    @objc(registerClass:forItemIdentifier:) func register(_ itemViewClass: AnyClass?, forItemIdentifier itemIdentifier: NSUserInterfaceItemIdentifier) {
        itemClasses[itemIdentifier] = itemViewClass
    }

    /// Remembers the nib to make item views from for an identifier, or
    /// forgets it for nil.
    @objc(registerNib:forItemIdentifier:) func register(_ nib: NSNib?, forItemIdentifier itemIdentifier: NSUserInterfaceItemIdentifier) {
        itemNibs[itemIdentifier] = nib
    }

    /// A new view of the class registered for the identifier, or else the
    /// first item view at the top of the nib registered for it, with the
    /// owner given; nil when neither is registered. The view is not yet
    /// given the identifier, as views do not keep identifiers here yet.
    @objc(makeItemWithIdentifier:owner:) func makeItem(withIdentifier itemIdentifier: NSUserInterfaceItemIdentifier, owner: Any?) -> NSScrubberItemView? {
        if let itemClass = itemClasses[itemIdentifier] as? NSScrubberItemView.Type,
           let view = (itemClass as AnyObject).perform(NSSelectorFromString("new"))?.takeRetainedValue() as? NSScrubberItemView {
            return view
        }
        guard let nib = itemNibs[itemIdentifier] else { return nil }
        var objects: NSArray?
        guard nib.instantiate(withOwner: owner, topLevelObjects: &objects) else { return nil }
        return objects?.compactMap { $0 as? NSScrubberItemView }.first
    }
}
#endif
