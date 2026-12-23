#if os(macOS)
import AppKitPrivate
import Foundation

nonisolated(unsafe) private var rulerClass: AnyClass = NSRulerView.self

/// What a scroll view keeps.
final class ScrollState {
    var contentClip: NSClipView?
    var headerClip: NSClipView?
    var verticalScroller: NSScroller?
    var horizontalScroller: NSScroller?
    var hasVerticalScroller = false
    var hasHorizontalScroller = false
    // QUIRK: scrollers do not hide by default, and a scroll view takes the
    // preferred (overlay) scroller style. Observed on a new scroll view on
    // macOS 27.0.1; pinned by ScrollViewTests.
    var autohidesScrollers = false
    var borderType = NSBorderType.noBorder
    var verticalLineScroll: CGFloat = 10
    var horizontalLineScroll: CGFloat = 10
    var verticalPageScroll: CGFloat = 10
    var horizontalPageScroll: CGFloat = 10
    var scrollsDynamically = true
    var scrollerStyle = NSScroller.preferredScrollerStyle
    var scrollerKnobStyle = NSScroller.KnobStyle.default
    var contentInsets = NSEdgeInsets()
    var scrollerInsets = NSEdgeInsets()
    var automaticallyAdjustsContentInsets = true
    var magnification: CGFloat = 1
    var minMagnification: CGFloat = 0.25
    var maxMagnification: CGFloat = 4
    var allowsMagnification = false
    var verticalScrollElasticity = NSScrollView.Elasticity.automatic
    var horizontalScrollElasticity = NSScrollView.Elasticity.automatic
    var usesPredominantAxisScrolling = true
    var findBarPosition = NSScrollView.FindBarPosition.aboveContent
    var hasVerticalRuler = false
    var hasHorizontalRuler = false
    var rulersVisible = false
    var verticalRuler: NSRulerView?
    var horizontalRuler: NSRulerView?
    var touchScrollingEnabled = true
    /// Fingers it takes to scroll by touch; more than one leaves a finger's drag to the content.
    var minimumNumberOfTouches = 1
    var maximumNumberOfTouches = Int.max
    var findBarView: NSView?
    var findBarVisible = false
    var scrollGesture: NSPanGestureRecognizer?
    var refreshController: AnyObject?
}

@objc @implementation
extension NSScrollView {
    @nonobjc final let scrollState = ScrollState()

    /// Places the find bar again after its height changed.
    @objc func findBarViewDidChangeHeight() { placeFindBar() }

    /// Makes a scroll view from an archive; one without a clip view gets a new one.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        if !applyArchivedScrollState(coder) { setUpClip() }
    }

    @objc(initWithFrame:) override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setUpClip()
    }

    @objc override init() {
        super.init()
        setUpClip()
    }

    @nonobjc private final func setUpClip() {
        let clip = NSClipView(frame: NSRect(origin: .zero, size: frame.size))
        scrollState.contentClip = clip
        addSubview(clip)
        tile()
    }

    @objc(flipped) public override var isFlipped: Bool { @objc(isFlipped) get { true } }

    // MARK: Sizes

    @objc(frameSizeForContentSize:horizontalScrollerClass:verticalScrollerClass:borderType:controlSize:scrollerStyle:)
    class func frameSize(forContentSize cSize: NSSize, horizontalScrollerClass: AnyClass?, verticalScrollerClass: AnyClass?, borderType type: NSBorderType,
                         controlSize: NSControl.ControlSize, scrollerStyle: NSScroller.Style) -> NSSize {
        NSSize(ScrollTiling.frameSize(content: cSize.viewSize, horizontal: horizontalScrollerClass != nil, vertical: verticalScrollerClass != nil,
                               borderType: Int(type.rawValue), scrollerWidth: ScrollerWidth.width(controlSize: Int(controlSize.rawValue), style: scrollerStyle.rawValue),
                               legacy: scrollerStyle == .legacy))
    }

    @objc(contentSizeForFrameSize:horizontalScrollerClass:verticalScrollerClass:borderType:controlSize:scrollerStyle:)
    class func contentSize(forFrameSize fSize: NSSize, horizontalScrollerClass: AnyClass?, verticalScrollerClass: AnyClass?, borderType type: NSBorderType,
                           controlSize: NSControl.ControlSize, scrollerStyle: NSScroller.Style) -> NSSize {
        NSSize(ScrollTiling.contentSize(frame: fSize.viewSize, horizontal: horizontalScrollerClass != nil, vertical: verticalScrollerClass != nil,
                                 borderType: Int(type.rawValue), scrollerWidth: ScrollerWidth.width(controlSize: Int(controlSize.rawValue), style: scrollerStyle.rawValue),
                                 legacy: scrollerStyle == .legacy))
    }

    /// The frame size around a content size, counting the border only: scrollers lie over the content.
    /// QUIRK: the scroller flags change nothing, as the preferred scrollers overlay the content; observed with
    /// bezel and line borders on macOS 27.0.1, pinned by ClassAdditionTests.
    @objc(frameSizeForContentSize:hasHorizontalScroller:hasVerticalScroller:borderType:)
    class func frameSize(forContentSize cSize: NSSize, hasHorizontalScroller hFlag: Bool, hasVerticalScroller vFlag: Bool, borderType type: NSBorderType) -> NSSize {
        frameSize(forContentSize: cSize, horizontalScrollerClass: nil, verticalScrollerClass: nil, borderType: type, controlSize: .regular, scrollerStyle: .legacy)
    }

    /// The content size inside a frame size, counting the border only.
    @objc(contentSizeForFrameSize:hasHorizontalScroller:hasVerticalScroller:borderType:)
    class func contentSize(forFrameSize fSize: NSSize, hasHorizontalScroller hFlag: Bool, hasVerticalScroller vFlag: Bool, borderType type: NSBorderType) -> NSSize {
        contentSize(forFrameSize: fSize, horizontalScrollerClass: nil, verticalScrollerClass: nil, borderType: type, controlSize: .regular, scrollerStyle: .legacy)
    }

    // MARK: Parts

    @objc var contentView: NSClipView {
        get { scrollState.contentClip! }
        set {
            scrollState.contentClip?.removeFromSuperview()
            scrollState.contentClip = newValue
            addSubview(newValue, positioned: .below, relativeTo: nil)
            newValue.contentInsets = scrollState.contentInsets
            tile()
        }
    }

    @objc var documentView: NSView? {
        get { scrollState.contentClip?.documentView }
        set { scrollState.contentClip?.documentView = newValue; tile() }
    }

    @objc var documentVisibleRect: NSRect { scrollState.contentClip?.documentVisibleRect ?? .zero }
    @objc var contentSize: NSSize { scrollState.contentClip?.frame.size ?? .zero }

    @objc var documentCursor: NSCursor? {
        get { scrollState.contentClip?.documentCursor }
        set { scrollState.contentClip?.documentCursor = newValue }
    }

    @objc var borderType: NSBorderType {
        get { scrollState.borderType }
        set { scrollState.borderType = newValue; tile(); needsDisplay = true }
    }

    @objc var backgroundColor: NSColor {
        get { contentView.backgroundColor }
        set { contentView.backgroundColor = newValue }
    }

    @objc var drawsBackground: Bool {
        get { contentView.drawsBackground }
        set { contentView.drawsBackground = newValue }
    }

    @objc var hasVerticalScroller: Bool {
        get { scrollState.hasVerticalScroller }
        set {
            scrollState.hasVerticalScroller = newValue
            if newValue, scrollState.verticalScroller == nil { verticalScroller = NSScroller(frame: NSRect(x: 0, y: 0, width: 17, height: 100)) }
            tile()
        }
    }

    @objc var hasHorizontalScroller: Bool {
        get { scrollState.hasHorizontalScroller }
        set {
            scrollState.hasHorizontalScroller = newValue
            if newValue, scrollState.horizontalScroller == nil { horizontalScroller = NSScroller(frame: NSRect(x: 0, y: 0, width: 100, height: 17)) }
            tile()
        }
    }

    @objc var verticalScroller: NSScroller? {
        get { scrollState.verticalScroller }
        set {
            scrollState.verticalScroller?.removeFromSuperview()
            scrollState.verticalScroller = newValue
            if let newValue { adopt(newValue) }
            tile()
        }
    }

    @objc var horizontalScroller: NSScroller? {
        get { scrollState.horizontalScroller }
        set {
            scrollState.horizontalScroller?.removeFromSuperview()
            scrollState.horizontalScroller = newValue
            if let newValue { adopt(newValue) }
            tile()
        }
    }

    @nonobjc private final func adopt(_ scroller: NSScroller) {
        scroller.scrollerState.scrollView = self
        scroller.scrollerStyle = scrollState.scrollerStyle
        scroller.knobStyle = scrollState.scrollerKnobStyle
        addSubview(scroller)
    }

    @objc var autohidesScrollers: Bool {
        get { scrollState.autohidesScrollers }
        set { scrollState.autohidesScrollers = newValue; tile() }
    }

    @objc var horizontalLineScroll: CGFloat {
        get { scrollState.horizontalLineScroll }
        set { scrollState.horizontalLineScroll = newValue }
    }

    @objc var verticalLineScroll: CGFloat {
        get { scrollState.verticalLineScroll }
        set { scrollState.verticalLineScroll = newValue }
    }

    @objc var lineScroll: CGFloat {
        get { scrollState.verticalLineScroll }
        set { (scrollState.verticalLineScroll, scrollState.horizontalLineScroll) = (newValue, newValue) }
    }

    @objc var horizontalPageScroll: CGFloat {
        get { scrollState.horizontalPageScroll }
        set { scrollState.horizontalPageScroll = newValue }
    }

    @objc var verticalPageScroll: CGFloat {
        get { scrollState.verticalPageScroll }
        set { scrollState.verticalPageScroll = newValue }
    }

    @objc var pageScroll: CGFloat {
        get { scrollState.verticalPageScroll }
        set { (scrollState.verticalPageScroll, scrollState.horizontalPageScroll) = (newValue, newValue) }
    }

    @objc var scrollsDynamically: Bool {
        get { scrollState.scrollsDynamically }
        set { scrollState.scrollsDynamically = newValue }
    }

    @objc var scrollerStyle: NSScroller.Style {
        get { scrollState.scrollerStyle }
        set {
            scrollState.scrollerStyle = newValue
            for scroller in [scrollState.verticalScroller, scrollState.horizontalScroller] { scroller?.scrollerStyle = newValue }
            tile()
        }
    }

    @objc var scrollerKnobStyle: NSScroller.KnobStyle {
        get { scrollState.scrollerKnobStyle }
        set {
            scrollState.scrollerKnobStyle = newValue
            for scroller in [scrollState.verticalScroller, scrollState.horizontalScroller] { scroller?.knobStyle = newValue }
        }
    }

    @objc func flashScrollers() {}

    @objc var horizontalScrollElasticity: NSScrollView.Elasticity {
        get { scrollState.horizontalScrollElasticity }
        set { scrollState.horizontalScrollElasticity = newValue }
    }

    @objc var verticalScrollElasticity: NSScrollView.Elasticity {
        get { scrollState.verticalScrollElasticity }
        set { scrollState.verticalScrollElasticity = newValue }
    }

    @objc var usesPredominantAxisScrolling: Bool {
        get { scrollState.usesPredominantAxisScrolling }
        set { scrollState.usesPredominantAxisScrolling = newValue }
    }

    @objc var automaticallyAdjustsContentInsets: Bool {
        get { scrollState.automaticallyAdjustsContentInsets }
        set { scrollState.automaticallyAdjustsContentInsets = newValue }
    }

    @objc var contentInsets: NSEdgeInsets {
        get { scrollState.contentInsets }
        set { scrollState.contentInsets = newValue; tile() }
    }

    @objc var scrollerInsets: NSEdgeInsets {
        get { scrollState.scrollerInsets }
        set { scrollState.scrollerInsets = newValue }
    }

    @objc(touchScrollingEnabled) var isTouchScrollingEnabled: Bool {
        @objc(isTouchScrollingEnabled) get { scrollState.touchScrollingEnabled }
        set { scrollState.touchScrollingEnabled = newValue }
    }

    @objc var minimumNumberOfTouchesForScrolling: Int {
        get { scrollState.minimumNumberOfTouches }
        set { scrollState.minimumNumberOfTouches = max(1, newValue) }
    }

    @objc var maximumNumberOfTouchesForScrolling: Int {
        get { scrollState.maximumNumberOfTouches }
        set { scrollState.maximumNumberOfTouches = newValue }
    }

    @objc(addFloatingSubview:forAxis:) func addFloatingSubview(_ view: NSView, for axis: NSEvent.GestureAxis) { addSubview(view) }

    // MARK: Magnification

    @objc var allowsMagnification: Bool {
        get { scrollState.allowsMagnification }
        set { scrollState.allowsMagnification = newValue }
    }

    @objc var magnification: CGFloat {
        get { scrollState.magnification }
        set {
            let bounds = contentView.bounds
            setMagnification(newValue, centeredAt: NSPoint(x: bounds.midX, y: bounds.midY))
        }
    }

    @objc var maxMagnification: CGFloat {
        get { scrollState.maxMagnification }
        set { scrollState.maxMagnification = newValue }
    }

    @objc var minMagnification: CGFloat {
        get { scrollState.minMagnification }
        set { scrollState.minMagnification = newValue }
    }

    /// The clip view's bounds shrink by the magnification about the point,
    /// which stays where it is in the view; they are kept within the document.
    @objc(setMagnification:centeredAtPoint:) func setMagnification(_ magnification: CGFloat, centeredAt point: NSPoint) {
        let clip = contentView
        let new = min(max(magnification, scrollState.minMagnification), scrollState.maxMagnification)
        let bounds = NSRect(ClipGeometry.magnifiedBounds(clip.bounds.viewRect, frameSize: clip.frame.size.viewSize, from: Double(scrollState.magnification),
                                                         to: Double(new), about: point.viewPoint))
        scrollState.magnification = new
        clip.setBoundsSize(bounds.size)
        clip.setBoundsOrigin(clip.constrainBoundsRect(bounds).origin)
        reflectScrolledClipView(clip)
    }

    @objc(magnifyToFitRect:) func magnify(toFit rect: NSRect) {
        let clip = contentView
        let new = min(max(CGFloat(ClipGeometry.magnification(fitting: rect.size.viewSize, in: clip.frame.size.viewSize)), scrollState.minMagnification), scrollState.maxMagnification)
        scrollState.magnification = new
        let size = NSSize(width: clip.frame.width / new, height: clip.frame.height / new)
        clip.setBoundsSize(size)
        let centered = NSRect(x: rect.midX - size.width / 2, y: rect.midY - size.height / 2, width: size.width, height: size.height)
        clip.setBoundsOrigin(clip.constrainBoundsRect(centered).origin)
        reflectScrolledClipView(clip)
    }

    // MARK: Tiling

    @objc(setFrameSize:) public override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        tile()
    }

    /// Whether the document is longer than the clip view along an axis.
    @nonobjc private final func scrollable(vertical: Bool) -> Bool {
        guard let clip = scrollState.contentClip, let document = clip.documentView else { return false }
        return vertical ? document.frame.height > clip.bounds.height + 0.5 : document.frame.width > clip.bounds.width + 0.5
    }

    @objc func tile() {
        placeFindBar()
        guard let clip = scrollState.contentClip else { return }
        // A document with a header view (a table's) has it shown above it,
        // in a clip view of its own made for it.
        let headerSelector = Selector(("headerView"))
        if let document = clip.documentView, document.responds(to: headerSelector),
           let header = document.perform(headerSelector)?.takeUnretainedValue() as? NSView {
            if scrollState.headerClip == nil {
                let headerClip = NSClipView(frame: .zero)
                addSubview(headerClip)
                scrollState.headerClip = headerClip
            }
            if scrollState.headerClip?.documentView !== header { scrollState.headerClip?.documentView = header }
        }
        var input = ScrollTiling.Input(size: frame.size.viewSize)
        input.borderType = Int(scrollState.borderType.rawValue)
        input.legacy = scrollState.scrollerStyle == .legacy
        let controlSize = scrollState.verticalScroller?.controlSize ?? scrollState.horizontalScroller?.controlSize ?? .regular
        input.scrollerWidth = ScrollerWidth.width(controlSize: Int(controlSize.rawValue), style: scrollState.scrollerStyle.rawValue)
        // A legacy scroller that hides when there is nothing to scroll gives its room back.
        func shows(_ has: Bool, _ scroller: NSScroller?, vertical: Bool) -> Bool {
            has && scroller != nil && !(input.legacy && scrollState.autohidesScrollers && !scrollable(vertical: vertical))
        }
        input.verticalScroller = shows(scrollState.hasVerticalScroller, scrollState.verticalScroller, vertical: true)
        input.horizontalScroller = shows(scrollState.hasHorizontalScroller, scrollState.horizontalScroller, vertical: false)
        if let header = scrollState.headerClip?.documentView { input.headerHeight = header.frame.height > 0 ? Double(header.frame.height) : 23 }
        func shown(_ ruler: NSRulerView?, _ has: Bool) -> NSRulerView? {
            guard let ruler else { return nil }
            if has && scrollState.rulersVisible {
                if ruler.superview !== self { addSubview(ruler) }
                return ruler
            }
            if ruler.superview === self { ruler.removeFromSuperview() }
            return nil
        }
        let vertical = shown(scrollState.verticalRuler, scrollState.hasVerticalRuler)
        let horizontal = shown(scrollState.horizontalRuler, scrollState.hasHorizontalRuler)
        input.verticalRulerThickness = vertical.map { Double($0.requiredThickness) }
        input.horizontalRulerThickness = horizontal.map { Double($0.requiredThickness) }
        let tiling = ScrollTiling.tile(input)
        if let rect = tiling.header.map(NSRect.init), let headerClip = scrollState.headerClip, headerClip.frame != rect { headerClip.frame = rect }
        if let rect = tiling.verticalRuler.map(NSRect.init), let vertical, vertical.frame != rect { vertical.frame = rect }
        if let rect = tiling.horizontalRuler.map(NSRect.init), let horizontal, horizontal.frame != rect { horizontal.frame = rect }
        let insets = scrollState.contentInsets
        let clipInsets = NSEdgeInsets(top: insets.top + CGFloat(tiling.rulerInsets.top), left: insets.left + CGFloat(tiling.rulerInsets.left),
                                      bottom: insets.bottom, right: insets.right)
        if !NSEdgeInsetsEqual(clip.contentInsets, clipInsets) { clip.contentInsets = clipInsets }
        if clip.frame != NSRect(tiling.content) { clip.frame = NSRect(tiling.content) }
        if let rect = tiling.verticalScroller.map(NSRect.init), let scroller = scrollState.verticalScroller { scroller.frame = rect }
        if let rect = tiling.horizontalScroller.map(NSRect.init), let scroller = scrollState.horizontalScroller { scroller.frame = rect }
        reflectScrolledClipView(clip)
        needsDisplay = true
    }

    /// The scrollers show what part of the document the clip view shows.
    @objc(reflectScrolledClipView:) public override func reflectScrolledClipView(_ cView: NSClipView) {
        guard cView === scrollState.contentClip else { return }
        let document = cView.documentView
        let visible = cView.bounds, whole = document?.frame ?? .zero
        func update(_ scroller: NSScroller?, has: Bool, visible length: CGFloat, whole total: CGFloat, offset: CGFloat) {
            guard let scroller else { return }
            let reflected = ScrollerKnob.reflect(visible: Double(length), whole: document == nil ? 0 : Double(total), offset: Double(offset))
            // One that doesn't hide stays, an empty disabled track, when
            // there is nothing to scroll.
            // QUIRK: one that hides still shows while there is no document.
            // Observed with an overlay scroller before and after a 10 by 10
            // document was set, on macOS 27.0.1; pinned by ScrollViewTests.
            scroller.isHidden = !has || (document != nil && !reflected.scrollable && scrollState.autohidesScrollers)
            scroller.isEnabled = reflected.scrollable
            if reflected.scrollable { scroller.knobProportion = CGFloat(reflected.proportion) }
            scroller.doubleValue = Double(reflected.value)
        }
        let flipped = document?.isFlipped ?? false
        update(scrollState.verticalScroller, has: scrollState.hasVerticalScroller, visible: visible.height, whole: whole.height,
               offset: flipped ? visible.minY - whole.minY : whole.maxY - visible.maxY)
        update(scrollState.horizontalScroller, has: scrollState.hasHorizontalScroller, visible: visible.width, whole: whole.width,
               offset: visible.minX - whole.minX)
        // A table's header scrolls sideways with it; a ruler shows what is now in view.
        if let headerClip = scrollState.headerClip, headerClip.bounds.minX != visible.minX {
            headerClip.setBoundsOrigin(NSPoint(x: visible.minX, y: headerClip.bounds.minY))
        }
        if scrollState.rulersVisible {
            for ruler in [scrollState.verticalRuler, scrollState.horizontalRuler] where ruler?.superview === self { ruler?.needsDisplay = true }
        }
    }

    /// A scroller's knob moved to its value (0 to 1).
    @nonobjc final func scrollerMoved(_ scroller: NSScroller) {
        guard let clip = scrollState.contentClip, let document = clip.documentView else { return }
        var origin = clip.bounds.origin
        let whole = document.frame
        let value = scroller.doubleValue
        if scroller === scrollState.verticalScroller {
            origin.y = CGFloat(ScrollerKnob.origin(for: value, document: Double(whole.minY), length: Double(whole.height), visible: Double(clip.bounds.height),
                                                   reversed: !document.isFlipped))
        } else {
            origin.x = CGFloat(ScrollerKnob.origin(for: value, document: Double(whole.minX), length: Double(whole.width), visible: Double(clip.bounds.width),
                                                   reversed: false))
        }
        clip.scroll(to: clip.constrainBoundsRect(NSRect(origin: origin, size: clip.bounds.size)).origin)
    }

    // MARK: Scrolling

    /// Scrolls by a wheel turn: lines, or points for a trackpad's precise
    /// deltas; the momentum after a flick arrives as more such events.
    @objc(scrollWheel:) public override func scrollWheel(with event: NSEvent) {
        // Precise deltas are points; a wheel's are lines, each about four
        // of the view's line scrolls, as a notch scrolls.
        let precise = event.hasPreciseScrollingDeltas
        let delta = NSPoint(x: event.scrollingDeltaX * (precise ? 1 : scrollState.horizontalLineScroll * 4),
                            y: event.scrollingDeltaY * (precise ? 1 : scrollState.verticalLineScroll * 4))
        if !scroll(contentBy: delta) { super.scrollWheel(with: event) }
    }

    /// Moves the content by `delta` points (positive y: the content moves
    /// down, showing what is above); whether it moved.
    @nonobjc @discardableResult final func scroll(contentBy delta: NSPoint) -> Bool {
        guard let clip = scrollState.contentClip, let document = clip.documentView else { return false }
        let horizontal = scrollState.hasHorizontalScroller || document.frame.width > clip.bounds.width + 0.5
        guard let move = ClipGeometry.boundsDelta(for: delta.viewPoint, predominantAxis: scrollState.usesPredominantAxisScrolling,
                                                  horizontalScrolls: horizontal, documentFlipped: document.isFlipped) else { return false }
        let target = NSRect(origin: NSPoint(x: clip.bounds.minX + CGFloat(move.x), y: clip.bounds.minY + CGFloat(move.y)), size: clip.bounds.size)
        let constrained = clip.constrainBoundsRect(target)
        guard constrained.origin != clip.bounds.origin else { return false }
        clip.scroll(to: constrained.origin)
        return true
    }

    // MARK: Drawing

    @objc(drawRect:) public override func draw(_ dirtyRect: NSRect) {
        guard scrollState.borderType != .noBorder else { return }
        NSColor(white: 0.75, alpha: 1).setFill()
        bounds.frame()
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeScrollViewState(coder)
    }
}

@objc(NSRulerSupport) @implementation
extension NSScrollView {
    @objc class var rulerViewClass: AnyClass! {
        get { rulerClass }
        set { rulerClass = newValue ?? NSRulerView.self }
    }

    @objc var rulersVisible: Bool {
        get { scrollState.rulersVisible }
        set { scrollState.rulersVisible = newValue; tile() }
    }

    @objc var hasVerticalRuler: Bool {
        get { scrollState.hasVerticalRuler }
        set {
            scrollState.hasVerticalRuler = newValue
            if newValue, scrollState.verticalRuler == nil { verticalRulerView = makeRuler(.verticalRuler) }
            tile()
        }
    }

    @objc var hasHorizontalRuler: Bool {
        get { scrollState.hasHorizontalRuler }
        set {
            scrollState.hasHorizontalRuler = newValue
            if newValue, scrollState.horizontalRuler == nil { horizontalRulerView = makeRuler(.horizontalRuler) }
            tile()
        }
    }

    @nonobjc private final func makeRuler(_ orientation: NSRulerView.Orientation) -> NSRulerView {
        let ruler = (NSScrollView.rulerViewClass as? NSObject.Type)?.init() as? NSRulerView ?? NSRulerView()
        ruler.frame = NSRect(x: 0, y: 0, width: 10, height: 10)
        ruler.configure(scrollView: self, orientation: orientation)
        return ruler
    }

    @objc var verticalRulerView: NSRulerView? {
        get { scrollState.verticalRuler }
        set {
            scrollState.verticalRuler?.removeFromSuperview()
            scrollState.verticalRuler = newValue
            newValue?.scrollView = self
            tile()
        }
    }

    @objc var horizontalRulerView: NSRulerView? {
        get { scrollState.horizontalRuler }
        set {
            scrollState.horizontalRuler?.removeFromSuperview()
            scrollState.horizontalRuler = newValue
            newValue?.scrollView = self
            tile()
        }
    }
}

@objc(NSFindBarSupport) @implementation
extension NSScrollView {
    @objc var findBarView: NSView? {
        get { scrollState.findBarView }
        set {
            guard newValue !== scrollState.findBarView else { return }
            if scrollState.findBarView?.superview === self { scrollState.findBarView?.removeFromSuperview() }
            scrollState.findBarView = newValue
            placeFindBar()
        }
    }

    @objc(findBarVisible) var isFindBarVisible: Bool {
        @objc(isFindBarVisible) get { scrollState.findBarVisible }
        set {
            scrollState.findBarVisible = newValue
            placeFindBar()
        }
    }

    /// Puts a visible find bar along the top of the view, the view's width and its own height; takes a hidden one out.
    /// QUIRK: the document's clip view keeps its frame under the bar (observed on macOS 27.0.1); pinned by ViewControllerAdditionTests.
    @nonobjc final func placeFindBar() {
        guard let bar = scrollState.findBarView else { return }
        guard scrollState.findBarVisible else {
            if bar.superview === self { bar.removeFromSuperview() }
            return
        }
        if bar.superview !== self { addSubview(bar) }
        let height = bar.frame.height
        bar.frame = NSRect(x: 0, y: isFlipped ? 0 : bounds.height - height, width: bounds.width, height: height)
    }

    /// A pan recognizer on the view that scrolls it, made when first asked for.
    @objc var scrollGestureForRelationships: NSGestureRecognizer {
        if let gesture = scrollState.scrollGesture { return gesture }
        let gesture = NSPanGestureRecognizer(target: self, action: nil)
        gesture.buttonMask = 0
        addGestureRecognizer(gesture)
        scrollState.scrollGesture = gesture
        return gesture
    }

    @available(macOS 27.0, *)
    @objc var refreshController: NSRefreshController? {
        get { scrollState.refreshController as? NSRefreshController }
        set {
            let old = scrollState.refreshController as? NSRefreshController
            guard newValue !== old else { return }
            old?.endRefreshing()
            old?.scrollView = nil
            scrollState.refreshController = newValue
            newValue?.scrollView = self
        }
    }

    @objc var findBarPosition: NSScrollView.FindBarPosition {
        get { scrollState.findBarPosition }
        set { scrollState.findBarPosition = newValue }
    }
}

@objc(NSScrollViewSupport) @implementation
extension NSView {
    @objc var enclosingScrollView: NSScrollView? {
        var view = superview
        while let current = view {
            if let scrollView = current as? NSScrollView { return scrollView }
            view = current.superview
        }
        return nil
    }

    /// The nearest clip view the view is in.
    @nonobjc final var enclosingClipView: NSClipView? {
        var view = superview
        while let current = view {
            if let clip = current as? NSClipView { return clip }
            view = current.superview
        }
        return nil
    }

    @objc(scrollPoint:) func scroll(_ point: NSPoint) {
        guard let clip = enclosingClipView else { return }
        clip.scroll(to: clip.constrainBoundsRect(NSRect(origin: convert(point, to: clip), size: clip.bounds.size)).origin)
    }

    @objc(scrollRectToVisible:) func scrollToVisible(_ rect: NSRect) -> Bool {
        guard let clip = enclosingClipView, let origin = ClipGeometry.originShowing(convert(rect, to: clip).viewRect, in: clip.bounds.viewRect) else { return false }
        let constrained = clip.constrainBoundsRect(NSRect(origin: NSPoint(origin), size: clip.bounds.size)).origin
        guard constrained != clip.bounds.origin else { return false }
        clip.scroll(to: constrained)
        return true
    }

    @objc(autoscroll:) func autoscroll(with event: NSEvent) -> Bool { false }
    @objc(adjustScroll:) func adjustScroll(_ newVisible: NSRect) -> NSRect { newVisible }
    @objc(scrollRect:by:) func scroll(_ rect: NSRect, by delta: NSSize) { needsDisplay = true }
}
#endif
