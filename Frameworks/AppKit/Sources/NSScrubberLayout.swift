#if os(macOS)
import AppKitPrivate
import Foundation

/// A new instance of an attributes class, made as Objective-C makes it.
private func newAttributes(of attributesClass: NSScrubberLayoutAttributes.Type) -> NSScrubberLayoutAttributes {
    (attributesClass as AnyObject).perform(NSSelectorFromString("new"))?.takeRetainedValue() as? NSScrubberLayoutAttributes
        ?? NSScrubberLayoutAttributes()
}

private final class ScrubberLayoutAttributesState {
    // QUIRK: on macOS 27.0.1 attributes made with init had the index -1 and
    // were opaque; pinned by TouchBarItemTests.
    var itemIndex = -1
    var frame = NSRect.zero
    var alpha: CGFloat = 1
}

@objc @implementation
extension NSScrubberLayoutAttributes {
    @nonobjc private var attributes = ScrubberLayoutAttributesState()

    /// The item's index; -1 unless set.
    @objc var itemIndex: Int {
        get { attributes.itemIndex }
        set { attributes.itemIndex = newValue }
    }

    /// The item's frame; empty unless set.
    @objc var frame: NSRect {
        get { attributes.frame }
        set { attributes.frame = newValue }
    }

    /// How opaque the item is; 1 unless set.
    @objc var alpha: CGFloat {
        get { attributes.alpha }
        set { attributes.alpha = newValue }
    }

    /// A copy of the same class with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let copy = newAttributes(of: type(of: self))
        copy.itemIndex = itemIndex
        copy.frame = frame
        copy.alpha = alpha
        return copy
    }

    /// Whether the other object is attributes with the same values.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSScrubberLayoutAttributes else { return false }
        return other.itemIndex == itemIndex && other.frame == frame && other.alpha == alpha
    }

    /// A hash that equal attributes share.
    @objc public override var hash: Int { itemIndex }
}

private final class ScrubberLayoutState {
    weak var scrubber: NSScrubber?
    var valid = false
}

@objc @implementation
extension NSScrubberLayout {
    @nonobjc private var layoutState = ScrubberLayoutState()

    /// Makes a layout, not yet worked out.
    @objc override init() { super.init() }

    /// Makes a layout from an archive; the base class keeps nothing there.
    @objc(initWithCoder:) public required init(coder: NSCoder) { super.init() }

    /// Writes nothing: the base class has nothing to keep.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}

    /// The attributes class.
    @objc class var layoutAttributesClass: AnyClass { NSScrubberLayoutAttributes.self }

    /// The scrubber the layout was given to; held weakly.
    @objc weak var scrubber: NSScrubber? { layoutState.scrubber }

    /// The part of the content the scrubber shows: its bounds, as nothing
    /// scrolls it without a Touch Bar; empty without a scrubber.
    @objc var visibleRect: NSRect { layoutState.scrubber?.bounds ?? .zero }

    /// Marks the layout to be worked out again before it is next used.
    @objc func invalidateLayout() { layoutState.valid = false }

    /// Nothing to work out in the base class.
    @objc(prepareLayout) func prepare() {}

    /// Empty in the base class.
    @objc var scrubberContentSize: NSSize { .zero }

    /// None in the base class.
    @objc(layoutAttributesForItemAtIndex:) func layoutAttributesForItem(at index: Int) -> NSScrubberLayoutAttributes? { nil }

    /// None in the base class.
    @objc(layoutAttributesForItemsInRect:) func layoutAttributesForItems(in rect: NSRect) -> Set<NSScrubberLayoutAttributes> { [] }

    /// No.
    @objc var shouldInvalidateLayoutForSelectionChange: Bool { false }

    /// No.
    @objc var shouldInvalidateLayoutForHighlightChange: Bool { false }

    /// No: the base class's placing does not depend on what is visible.
    @objc(shouldInvalidateLayoutForChangeFromVisibleRect:toVisibleRect:) func shouldInvalidateLayoutForChange(fromVisibleRect: NSRect, toVisibleRect: NSRect) -> Bool { false }

    /// Yes.
    @objc var automaticallyMirrorsInRightToLeftLayout: Bool { true }
}

extension NSScrubberLayout {
    /// Gives the layout to a scrubber, or takes it away, and marks it out of
    /// date.
    @nonobjc func _attach(to scrubber: NSScrubber?) {
        layoutState.scrubber = scrubber
        invalidateLayout()
    }

    /// Works the layout out when it was marked out of date, before it is
    /// read.
    @nonobjc func _prepareIfNeeded() {
        guard !layoutState.valid else { return }
        layoutState.valid = true
        prepare()
    }

    /// The height of the content: the scrubber's, or the fallback without
    /// one.
    @nonobjc func _contentHeight(fallback: CGFloat) -> CGFloat {
        layoutState.scrubber.map { $0.bounds.height } ?? fallback
    }
}

/// Turns worked-out frames into attributes of a layout's class.
private func makeAttributes(_ layoutClass: NSScrubberLayout.Type, index: Int, frame: ScrubberGeometry.Frame) -> NSScrubberLayoutAttributes {
    let attributesClass = (layoutClass.layoutAttributesClass as? NSScrubberLayoutAttributes.Type) ?? NSScrubberLayoutAttributes.self
    let attributes = newAttributes(of: attributesClass)
    attributes.itemIndex = index
    attributes.frame = NSRect(x: frame.x, y: frame.y, width: frame.width, height: frame.height)
    return attributes
}

private final class ScrubberFlowLayoutState {
    var spacing: CGFloat = 0
    var size = NSSize(width: 50, height: 30)
    var frames: [ScrubberGeometry.Frame] = []
}

@objc @implementation
extension NSScrubberFlowLayout {
    @nonobjc private var flow = ScrubberFlowLayoutState()

    /// The gap between items; none unless set.
    @objc var itemSpacing: CGFloat {
        get { flow.spacing }
        set {
            flow.spacing = newValue
            invalidateLayout()
        }
    }

    /// The size of each item, unless the delegate gives one; 50 by 30 unless
    /// set.
    @objc var itemSize: NSSize {
        get { flow.size }
        set {
            flow.size = newValue
            invalidateLayout()
        }
    }

    /// Marks the placing out of date: the items after a changed one move
    /// with it.
    @objc(invalidateLayoutForItemsAtIndexes:) func invalidateLayoutForItems(at invalidItemIndexes: IndexSet) {
        invalidateLayout()
    }

    /// Places the scrubber's items in a row, asking the delegate for the
    /// size of each when it answers.
    @objc(prepareLayout) public override func prepare() {
        super.prepare()
        guard let scrubber else {
            flow.frames = []
            return
        }
        let sizer = scrubber.delegate as? NSScrubberFlowLayoutDelegate
        let sizes = (0..<scrubber.numberOfItems).map { index -> (width: Double, height: Double) in
            let size = sizer?.scrubber?(scrubber, layout: self, sizeForItemAt: index) ?? flow.size
            return (Double(size.width), Double(size.height))
        }
        flow.frames = ScrubberGeometry.flowFrames(sizes: sizes, spacing: Double(flow.spacing),
                                                  contentHeight: Double(_contentHeight(fallback: flow.size.height)))
    }

    /// The row's width and the scrubber's height.
    @objc public override var scrubberContentSize: NSSize {
        _prepareIfNeeded()
        return NSSize(width: ScrubberGeometry.contentWidth(of: flow.frames), height: _contentHeight(fallback: flow.size.height))
    }

    /// Where the item goes; an index outside the items continues the row
    /// with items of the standard size.
    @objc(layoutAttributesForItemAtIndex:) public override func layoutAttributesForItem(at index: Int) -> NSScrubberLayoutAttributes? {
        _prepareIfNeeded()
        let frame = index >= 0 && index < flow.frames.count ? flow.frames[index]
            : ScrubberGeometry.flowFrame(beyond: index, frames: flow.frames,
                                         standard: (Double(flow.size.width), Double(flow.size.height)),
                                         spacing: Double(flow.spacing),
                                         contentHeight: Double(_contentHeight(fallback: flow.size.height)))
        return makeAttributes(type(of: self), index: index, frame: frame)
    }

    /// The items across the rectangle's width.
    @objc(layoutAttributesForItemsInRect:) public override func layoutAttributesForItems(in rect: NSRect) -> Set<NSScrubberLayoutAttributes> {
        _prepareIfNeeded()
        let indexes = ScrubberGeometry.indexes(in: flow.frames, fromX: Double(rect.minX), toX: Double(rect.maxX))
        return Set(indexes.map { makeAttributes(type(of: self), index: $0, frame: flow.frames[$0]) })
    }
}

private final class ScrubberProportionalLayoutState {
    var numberOfVisibleItems = 5
    var frames: [ScrubberGeometry.Frame] = []
}

@objc @implementation
extension NSScrubberProportionalLayout {
    @nonobjc private var proportional = ScrubberProportionalLayoutState()

    /// A layout showing five items at once.
    @objc override init() { super.init() }

    /// A layout showing that many items at once.
    @objc(initWithNumberOfVisibleItems:) init(numberOfVisibleItems: Int) {
        super.init()
        proportional.numberOfVisibleItems = numberOfVisibleItems
    }

    /// A layout read from an archive: the number of items shown at once.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init(coder: coder)
        if coder.containsValue(forKey: "NSNumberOfVisibleItems") {
            proportional.numberOfVisibleItems = coder.decodeInteger(forKey: "NSNumberOfVisibleItems")
        }
    }

    /// Writes the number of items shown at once.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(proportional.numberOfVisibleItems, forKey: "NSNumberOfVisibleItems")
    }

    /// How many items fill the width; 5 unless set.
    @objc var numberOfVisibleItems: Int {
        get { proportional.numberOfVisibleItems }
        set {
            proportional.numberOfVisibleItems = newValue
            invalidateLayout()
        }
    }

    /// Gives each item an equal share of the scrubber's width.
    @objc(prepareLayout) public override func prepare() {
        super.prepare()
        guard let scrubber else {
            proportional.frames = []
            return
        }
        proportional.frames = ScrubberGeometry.proportionalFrames(count: scrubber.numberOfItems,
                                                                  visibleItems: proportional.numberOfVisibleItems,
                                                                  width: Double(scrubber.bounds.width),
                                                                  height: Double(scrubber.bounds.height))
    }

    /// The items' shares side by side, as high as the scrubber.
    @objc public override var scrubberContentSize: NSSize {
        _prepareIfNeeded()
        return NSSize(width: ScrubberGeometry.contentWidth(of: proportional.frames), height: scrubber?.bounds.height ?? 0)
    }

    /// Where the item goes; nil for an index outside the items.
    @objc(layoutAttributesForItemAtIndex:) public override func layoutAttributesForItem(at index: Int) -> NSScrubberLayoutAttributes? {
        _prepareIfNeeded()
        guard index >= 0, index < proportional.frames.count else { return nil }
        return makeAttributes(type(of: self), index: index, frame: proportional.frames[index])
    }

    /// The items across the rectangle's width.
    @objc(layoutAttributesForItemsInRect:) public override func layoutAttributesForItems(in rect: NSRect) -> Set<NSScrubberLayoutAttributes> {
        _prepareIfNeeded()
        let indexes = ScrubberGeometry.indexes(in: proportional.frames, fromX: Double(rect.minX), toX: Double(rect.maxX))
        return Set(indexes.map { makeAttributes(type(of: self), index: $0, frame: proportional.frames[$0]) })
    }
}
#endif
