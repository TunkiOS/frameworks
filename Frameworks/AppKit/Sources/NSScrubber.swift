#if os(macOS)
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
    private var background: NSColor? = .controlBackgroundColor
    private var itemClasses: [NSUserInterfaceItemIdentifier: AnyClass] = [:]

    /// Makes a scrubber from an archive.
    @objc(initWithCoder:) public required init(coder: NSCoder) { super.init(coder: coder)! }

    /// Makes a scrubber with the frame given.
    @objc(initWithFrame:) override init(frame frameRect: NSRect) { super.init(frame: frameRect) }

    /// Makes a scrubber with an empty frame.
    @objc override init() { super.init() }

    /// The layout; a flow layout unless set.
    @objc var scrubberLayout: NSScrubberLayout {
        get { placer }
        set {
            placer = newValue
            placer.invalidateLayout()
        }
    }

    /// The count the data source gave at the last reload.
    @objc var numberOfItems: Int { itemCount }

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
        get { background }
        set { background = newValue?.copy() as? NSColor }
    }

    /// Reads the item count from the data source again and lays out anew.
    @objc func reloadData() {
        itemCount = dataSource.map { $0.numberOfItems(for: self) } ?? 0
        placer.invalidateLayout()
    }

    /// Nothing scrolls without a Touch Bar to show the items on, so there is
    /// nothing to move.
    @objc(scrollItemAtIndex:toAlignment:) func scrollItem(at index: Int, to alignment: NSScrubber.Alignment) {}

    /// Remembers the item view class for an identifier, or forgets it for nil.
    @objc(registerClass:forItemIdentifier:) func register(_ itemViewClass: AnyClass?, forItemIdentifier itemIdentifier: NSUserInterfaceItemIdentifier) {
        itemClasses[itemIdentifier] = itemViewClass
    }

    /// A new view of the class registered for the identifier; nil when no
    /// class is registered. The view is not yet given the identifier, as
    /// views do not keep identifiers here yet.
    @objc(makeItemWithIdentifier:owner:) func makeItem(withIdentifier itemIdentifier: NSUserInterfaceItemIdentifier, owner: Any?) -> NSScrubberItemView? {
        guard let itemClass = itemClasses[itemIdentifier] as? NSScrubberItemView.Type,
              let view = (itemClass as AnyObject).perform(NSSelectorFromString("new"))?.takeRetainedValue() as? NSScrubberItemView
        else { return nil }
        return view
    }
}
#endif
