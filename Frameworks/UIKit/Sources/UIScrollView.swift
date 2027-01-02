import UIKitPrivate
import Foundation
import CoreGraphics
import QuartzCore

@objc @implementation
extension UIScrollView {
    @nonobjc final let scroll = ScrollRecord()

    /// Reads the scroll view's values from an archive, on top of the view's own.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUpScrolling()
        decodeScroll(from: coder)
    }

    /// Writes the scroll view's values after the view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeScroll(to: coder)
    }

    /// Makes a scroll view at a frame; it clips to its bounds and drags its content with a pan recognizer.
    ///
    /// QUIRK: scroll views take several touches unless told not to, and so do text and collection views, but not tables;
    /// observed on Mac Catalyst 27.0, pinned by runTouchDefaultTests in Tests/ViewValueTests.swift.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        setUpScrolling()
        appearanceRecord.multipleTouch = true
    }

    // MARK: Content

    /// The bounds' origin.
    @objc var contentOffset: CGPoint {
        get { bounds.origin }
        set { moveContent(to: newValue) }
    }

    /// The size of the content. A new size brings the offset back inside the content.
    @objc var contentSize: CGSize {
        get { scroll.contentSize }
        set {
            guard newValue != scroll.contentSize else { return }
            scroll.contentSize = newValue
            setNeedsLayout()
            updateAdjustedInset()
            // QUIRK: a change of content size moves an offset outside the new range to its nearest edge;
            // observed on Mac Catalyst 27.0 by resizing the content with the offset before, inside and past
            // it, pinned by `scrollContentSizeClampsOffset` in Tests/ScrollViewTests.swift.
            keepOffsetInRange()
            layOutIndicators()
        }
    }

    /// Space around the content that can be scrolled to.
    @objc var contentInset: UIEdgeInsets {
        get { scroll.contentInset }
        set {
            guard !insetsEqual(newValue, scroll.contentInset) else { return }
            scroll.contentInset = newValue
            updateAdjustedInset(for: .contentInset)
        }
    }

    /// The content inset with the part of the safe area the adjustment behavior takes in.
    @objc var adjustedContentInset: UIEdgeInsets { UIEdgeInsets(scroll.adjustedInset) }

    /// Does nothing itself; subclasses override it to hear of a new adjusted inset.
    @objc func adjustedContentInsetDidChange() {}

    /// Which edges of the safe area the adjusted inset takes in.
    @objc var contentInsetAdjustmentBehavior: UIScrollView.ContentInsetAdjustmentBehavior {
        get { scroll.adjustment }
        set {
            scroll.adjustment = newValue
            updateAdjustedInset()
        }
    }

    /// Whether the indicator insets take in the safe area; YES by default.
    @objc var automaticallyAdjustsScrollIndicatorInsets: Bool {
        get { scroll.adjustsIndicatorInsets }
        set { scroll.adjustsIndicatorInsets = newValue }
    }

    /// The delegate, which is not retained.
    @objc weak var delegate: (any UIScrollViewDelegate)? {
        didSet { if let list = self as? any ContextMenuList { ListContextMenus.delegateChanged(list) } }
    }

    // MARK: Behavior

    /// Whether a drag keeps to the axis it starts along.
    @objc(directionalLockEnabled) var isDirectionalLockEnabled: Bool {
        @objc(isDirectionalLockEnabled) get { scroll.directionalLock }
        set { scroll.directionalLock = newValue }
    }

    /// Whether the content bounces along both axes; setting it sets both.
    ///
    /// QUIRK: reads NO once either axis is turned off, and setting it sets both axes; observed on
    /// Mac Catalyst 27.0, pinned by `scrollBouncesFollowsBothAxes`.
    @objc var bounces: Bool {
        get { scroll.bouncesHorizontally && scroll.bouncesVertically }
        set { (scroll.bouncesHorizontally, scroll.bouncesVertically) = (newValue, newValue) }
    }

    /// Whether the content bounces sideways.
    @objc var bouncesHorizontally: Bool {
        get { scroll.bouncesHorizontally }
        set { scroll.bouncesHorizontally = newValue }
    }

    /// Whether the content bounces up and down.
    @objc var bouncesVertically: Bool {
        get { scroll.bouncesVertically }
        set { scroll.bouncesVertically = newValue }
    }

    /// Whether a vertical drag bounces even when the content fits.
    @objc var alwaysBounceVertical: Bool {
        get { scroll.alwaysBounceVertical }
        set {
            scroll.alwaysBounceVertical = newValue
            scroll.bounceIsSet = true
            updateAdjustedInset()
        }
    }

    /// Whether a sideways drag bounces even when the content fits.
    @objc var alwaysBounceHorizontal: Bool {
        get { scroll.alwaysBounceHorizontal }
        set {
            scroll.alwaysBounceHorizontal = newValue
            scroll.bounceIsSet = true
            updateAdjustedInset()
        }
    }

    /// Whether drags settle on whole pages, a page being the size of the view.
    @objc(pagingEnabled) var isPagingEnabled: Bool {
        @objc(isPagingEnabled) get { scroll.paging }
        set { scroll.paging = newValue }
    }

    /// Whether the user can drag the content; turning it off turns off the pan recognizer.
    @objc(scrollEnabled) var isScrollEnabled: Bool {
        @objc(isScrollEnabled) get { scroll.enabled }
        set {
            let changed = scroll.enabled != newValue
            scroll.enabled = newValue
            panGestureRecognizer.isEnabled = newValue
            if changed, self is UITextView { invalidateIntrinsicContentSize() }
        }
    }

    /// Whether the vertical indicator shows while the content moves.
    @objc var showsVerticalScrollIndicator: Bool {
        get { scroll.showsVertical }
        set {
            scroll.showsVertical = newValue
            layOutIndicators()
        }
    }

    /// Whether the horizontal indicator shows while the content moves.
    @objc var showsHorizontalScrollIndicator: Bool {
        get { scroll.showsHorizontal }
        set {
            scroll.showsHorizontal = newValue
            layOutIndicators()
        }
    }

    /// The indicators' look.
    @objc var indicatorStyle: UIScrollView.IndicatorStyle {
        get { scroll.indicatorStyle }
        set {
            scroll.indicatorStyle = newValue
            layOutIndicators()
        }
    }

    /// Insets of the vertical indicator's track.
    @objc var verticalScrollIndicatorInsets: UIEdgeInsets {
        get { scroll.verticalIndicatorInsets }
        set { scroll.verticalIndicatorInsets = newValue }
    }

    /// Insets of the horizontal indicator's track.
    @objc var horizontalScrollIndicatorInsets: UIEdgeInsets {
        get { scroll.horizontalIndicatorInsets }
        set { scroll.horizontalIndicatorInsets = newValue }
    }

    /// Sets both indicators' insets; reads the vertical one's.
    @objc var scrollIndicatorInsets: UIEdgeInsets {
        get { scroll.verticalIndicatorInsets }
        set { (scroll.verticalIndicatorInsets, scroll.horizontalIndicatorInsets) = (newValue, newValue) }
    }

    /// How quickly the content slows after a flick: the normal or the fast rate, whichever is nearer to what is set.
    @objc var decelerationRate: UIScrollView.DecelerationRate {
        get { UIScrollView.DecelerationRate(rawValue: scroll.decelerationRate) }
        set { scroll.decelerationRate = ScrollMotion.decelerationRate(nearest: newValue.rawValue) }
    }

    /// Whether a table's section index shows; kept as given.
    @objc var indexDisplayMode: UIScrollView.IndexDisplayMode {
        get { scroll.indexDisplayMode }
        set { scroll.indexDisplayMode = newValue }
    }

    // MARK: Scrolling

    /// Moves the content to an offset. Animated, in a window, it eases there over a moment as time
    /// advances, and the delegate hears when it arrives; otherwise it moves at once.
    @objc(setContentOffset:animated:) func setContentOffset(_ contentOffset: CGPoint, animated: Bool) {
        guard animated, window != nil, contentOffset != self.contentOffset else {
            stopMotion()
            moveContent(to: contentOffset)
            return
        }
        scroll.motion.animate(from: self.contentOffset, to: contentOffset, time: ScrollClock.now)
        scroll.phase = .animating
        ScrollClock.track(self)
        showIndicators()
    }

    /// Scrolls as little as needed to show a rectangle of the content, within the content.
    @objc(scrollRectToVisible:animated:) func scrollRectToVisible(_ rect: CGRect, animated: Bool) {
        let target = geometry.offset(showing: rect, from: contentOffset)
        guard target != contentOffset else { return }
        setContentOffset(target, animated: animated)
    }

    /// Shows the indicators for a moment.
    @objc func flashScrollIndicators() { showIndicators() }

    /// Runs the block, with the indicators showing for the offset changes it makes.
    @objc(withScrollIndicatorsShownForContentOffsetChanges:) func withScrollIndicatorsShown(forContentOffsetChanges changes: () -> Void) {
        changes()
        showIndicators()
    }

    // MARK: Tracking

    /// Whether a finger is down on the content.
    @objc(tracking) var isTracking: Bool { @objc(isTracking) get { scroll.tracking } }

    /// Whether the user is dragging the content.
    @objc(dragging) var isDragging: Bool { @objc(isDragging) get { scroll.phase == .dragging } }

    /// Whether the content coasts after a drag.
    @objc(decelerating) var isDecelerating: Bool { @objc(isDecelerating) get { scroll.phase == .decelerating } }

    /// Whether an animated change of offset is under way.
    @objc(scrollAnimating) var isScrollAnimating: Bool { @objc(isScrollAnimating) get { scroll.phase == .animating } }

    /// Whether touches on the content wait a moment to see if they become a drag; kept as given.
    @objc var delaysContentTouches: Bool {
        get { scroll.delaysContentTouches }
        set { scroll.delaysContentTouches = newValue }
    }

    /// Whether a drag can take over touches the content has begun to handle: the pan recognizer then
    /// cancels the content's touches when it begins.
    @objc var canCancelContentTouches: Bool {
        get { panGestureRecognizer.cancelsTouchesInView }
        set { panGestureRecognizer.cancelsTouchesInView = newValue }
    }

    /// YES: every view of the content gets its touches.
    @objc(touchesShouldBegin:withEvent:inContentView:) func touchesShouldBegin(_ touches: Set<UITouch>, with event: UIEvent?, in view: UIView) -> Bool {
        true
    }

    /// The pan recognizer leaves a drag along an axis the content does not move on to a scroll view around this one that does:
    /// one that starts on a row of pictures in a list, and goes up, scrolls the list.
    @objc(gestureRecognizerShouldBegin:) public override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard gestureRecognizer === panGestureRecognizer else { return super.gestureRecognizerShouldBegin(gestureRecognizer) }
        let moved = panGestureRecognizer.translation(in: self), across = abs(moved.x) > abs(moved.y)
        func scrolls(_ view: UIScrollView) -> Bool {
            let options = view.dragOptions
            return across ? options.scrollsHorizontally : options.scrollsVertically
        }
        guard !scrolls(self) else { return true }
        var current = superview
        while let view = current {
            if let around = view as? UIScrollView, around.isScrollEnabled, scrolls(around) { return false }
            current = view.superview
        }
        return true
    }

    /// YES, except for a control, whose touches a drag does not take over.
    @objc(touchesShouldCancelInContentView:) func touchesShouldCancel(in view: UIView) -> Bool {
        guard let control: AnyClass = NSClassFromString("UIControl") else { return true }
        return !view.isKind(of: control)
    }

    // MARK: Zooming

    /// The smallest zoom scale. A pinch recognizer is there while the largest is above it.
    @objc var minimumZoomScale: CGFloat {
        get { scroll.minimumZoomScale }
        set {
            scroll.minimumZoomScale = newValue
            updatePinchRecognizer()
        }
    }

    /// The largest zoom scale.
    @objc var maximumZoomScale: CGFloat {
        get { scroll.maximumZoomScale }
        set {
            scroll.maximumZoomScale = newValue
            updatePinchRecognizer()
        }
    }

    /// The scale of the zoomed view; with no view to zoom it stays 1.
    @objc var zoomScale: CGFloat {
        get { scroll.zoomScale }
        set {
            guard zoomingView != nil else { return }
            applyZoom(ZoomGeometry.clamp(newValue, minimum: scroll.minimumZoomScale, maximum: scroll.maximumZoomScale),
                      keeping: CGPoint(x: bounds.width / 2, y: bounds.height / 2))
        }
    }

    /// Zooms to a scale about the middle of what shows. There is no animation: it happens at once.
    @objc(setZoomScale:animated:) func setZoomScale(_ scale: CGFloat, animated: Bool) {
        zoomScale = scale
    }

    /// Zooms so a rectangle of the zoomed view fills the view as far as the scales allow, centred.
    @objc(zoomToRect:animated:) func zoom(to rect: CGRect, animated: Bool) {
        guard let view = zoomingView,
              let fit = ZoomGeometry.zoom(to: rect, viewSize: bounds.size,
                                          minimum: scroll.minimumZoomScale, maximum: scroll.maximumZoomScale) else { return }
        delegate?.scrollViewWillBeginZooming?(self, with: view)
        applyZoom(fit.scale, keeping: nil)
        moveContent(to: geometry.clamp(fit.offset))
        delegate?.scrollViewDidEndZooming?(self, with: view, atScale: scroll.zoomScale)
    }

    /// Whether a pinch may go past the scales and spring back.
    @objc var bouncesZoom: Bool {
        get { scroll.bouncesZoom }
        set { scroll.bouncesZoom = newValue }
    }

    /// Whether the user is zooming.
    @objc(zooming) var isZooming: Bool { @objc(isZooming) get { scroll.zooming } }

    /// Never: the scale goes back inside its limits at once.
    @objc(zoomBouncing) var isZoomBouncing: Bool { @objc(isZoomBouncing) get { false } }

    /// Never: zooming is not animated.
    @objc(zoomAnimating) var isZoomAnimating: Bool { @objc(isZoomAnimating) get { false } }

    /// Whether a tap on the status bar scrolls to the top; kept as given, as there is no status bar.
    @objc var scrollsToTop: Bool {
        get { scroll.scrollsToTop }
        set { scroll.scrollsToTop = newValue }
    }

    /// Stops any scrolling where it is.
    @objc func stopScrollingAndZooming() {
        let wasMoving = scroll.phase
        stopMotion()
        if wasMoving == .decelerating { delegate?.scrollViewDidEndDecelerating?(self) }
    }

    /// The recognizer that drags the content.
    @objc var panGestureRecognizer: UIPanGestureRecognizer { scroll.pan }

    /// The recognizer that zooms, while the largest scale is above the smallest.
    @objc var pinchGestureRecognizer: UIPinchGestureRecognizer? { scroll.pinch }

    /// When dragging puts the keyboard away; kept as given.
    @objc var keyboardDismissMode: UIScrollView.KeyboardDismissMode {
        get { scroll.keyboardDismissMode }
        set { scroll.keyboardDismissMode = newValue }
    }

    /// Whether arrow keys scroll the content; kept as given.
    @objc var allowsKeyboardScrolling: Bool {
        get { scroll.allowsKeyboardScrolling }
        set { scroll.allowsKeyboardScrolling = newValue }
    }

    // MARK: Refreshing

    /// The control a pull past the top starts refreshing.
    /// QUIRK: the control goes in as the first subview, as wide as the scroll view and 60 points tall, or
    /// 82 with a title, hidden until the content is pulled; observed on Mac Catalyst 27.0, pinned by
    /// runRefreshControlTests.
    @objc var refreshControl: UIRefreshControl? {
        get { scroll.refreshControl }
        set {
            guard newValue !== scroll.refreshControl else { return }
            if let old = scroll.refreshControl, old.superview === self { old.removeFromSuperview() }
            scroll.refreshControl = newValue
            if let newValue {
                insertSubview(newValue, at: 0)
                newValue.frame.size = CGSize(width: bounds.width, height: newValue.refreshRecord.heightInScrollView)
            }
            refreshStateChanged()
        }
    }

    // MARK: Layout

    /// Keeps the indicators and the refresh control in place as the content moves.
    @objc open override func layoutSubviews() {
        super.layoutSubviews()
        layOutIndicators()
        layOutRefreshControl()
    }
}

// MARK: - Internals

extension UIScrollView {
    /// The geometry of the content, the view's size and the adjusted inset.
    @nonobjc var geometry: ScrollGeometry {
        ScrollGeometry(contentSize: scroll.contentSize, viewSize: bounds.size, inset: scroll.adjustedInset)
    }

    @nonobjc fileprivate func setUpScrolling() {
        clipsToBounds = true
        let handler = ScrollGestureHandler(view: self)
        scroll.handler = handler
        let pan = ScrollViewPanGestureRecognizer(handler: handler)
        scroll.pan = pan
        addGestureRecognizer(pan)
    }

    /// Brings an offset outside the content's range to its nearest edge, unless a finger or an animation moves the content.
    /// QUIRK: a new size of the view does it at once as a new content size does, and an offset set out of the range stays there
    /// until either; observed on Mac Catalyst 27.0 with the frame and the bounds set, pinned by runScrolledConstraintTests.
    @nonobjc func keepOffsetInRange() {
        guard !scroll.motion.isDragging, scroll.motion.animation == nil else { return }
        moveContent(to: geometry.clamp(contentOffset))
    }

    /// Moves the bounds' origin, lays out again and tells the delegate; nothing when it is already there.
    @nonobjc func moveContent(to offset: CGPoint) {
        guard offset != bounds.origin else { return }
        var moved = bounds
        moved.origin = offset
        bounds = moved
        setNeedsLayout()
        layOutIndicators()
        layOutRefreshControl()
        // QUIRK: the delegate hears of the new offset before the bars, and the insets, follow it; observed on Mac Catalyst
        // 27.0, pinned by runLargeTitleShiftTests.
        delegate?.scrollViewDidScroll?(self)
        scroll.barsFollow?()
    }

    /// What an adjusted inset changed for.
    enum InsetChange { case contentInset, safeArea, refreshControl }

    /// Recomputes the adjusted inset; when it changed, the content is moved as it does for that change, and the view and the
    /// delegate are told.
    ///
    /// QUIRK: a content inset moves the content no further than its range asks, so that content at its top edge stays and is
    /// partly under a greater inset; observed on Mac Catalyst 27.0 with the offset at the edge, past it and away from it,
    /// pinned by runScrollInsetTests.
    @nonobjc func updateAdjustedInset(for change: InsetChange = .safeArea) {
        let axes = adjustedAxes
        let safeArea = (ContentInsetAdjustment(rawValue: scroll.adjustment.rawValue) ?? .automatic)
            .adjustment(safeArea: ContentInsets(safeAreaInsets), scrollsHorizontally: axes.horizontal, scrollsVertically: axes.vertical,
                        isMainContent: axes.isMainContent)
        let new = ContentInsets(scroll.contentInset) + safeArea + ContentInsets(top: scroll.refreshInset)
        let old = scroll.adjustedInset
        guard new != old else { return }
        scroll.adjustedInset = new
        switch change {
        case .contentInset where !scroll.motion.isDragging && scroll.motion.animation == nil:
            moveContent(to: geometry.clamp(contentOffset))
        case .safeArea where !scroll.motion.isDragging && scroll.motion.animation == nil && scroll.barsFollow == nil:
            moveContent(to: geometry.offset(contentOffset, afterSafeAreaChangeFrom: old))
        default:
            // The bars that follow the content, and a refresh control, leave content that is scrolled away alone.
            moveContent(to: ScrollGeometry.offset(contentOffset, afterInsetChangeFrom: old, to: new))
        }
        adjustedContentInsetDidChange()
        delegate?.scrollViewDidChangeAdjustedContentInset?(self)
    }

    /// The axes along which the safe area is taken into the inset of a view that scrolls, and whether the vertical one is
    /// whatever the content.
    ///
    /// QUIRK: a collection view counts as scrolling the way its flow or compositional layout does, however little there is in
    /// it, but one that scrolls sideways by a compositional layout takes nothing in with the automatic adjustment; observed on
    /// Mac Catalyst 27.0, pinned by runScrollableAxisTests.
    @nonobjc private var adjustedAxes: (horizontal: Bool, vertical: Bool, isMainContent: Bool) {
        let geometry = geometry
        let layout = (self as? UICollectionView)?.collectionViewLayout
        let compositional = (layout as? UICollectionViewCompositionalLayout)?.configuration.scrollDirection
        if let direction = compositional ?? (layout as? UICollectionViewFlowLayout)?.scrollDirection {
            if direction == .horizontal, compositional != nil, scroll.adjustment == .automatic { return (false, false, false) }
            let horizontal = direction == .horizontal
            return (horizontal, !horizontal, horizontal && isMainContentUnderBars)
        }
        let vertical = geometry.contentIsTaller || scroll.alwaysBounceVertical
        return (geometry.contentIsWider || scroll.alwaysBounceHorizontal, vertical, !vertical && isMainContentUnderBars)
    }

    /// Whether the view is the content of a controller in a navigation controller: its view or the first subview in that, and
    /// so on down.
    @nonobjc private var isMainContentUnderBars: Bool {
        guard scroll.adjustment == .automatic else { return false }
        var view: UIView = self
        while true {
            if let controller = view.next as? UIViewController {
                return controller.navigationController != nil && controller.automaticallyAdjustsScrollViewInsets
            }
            guard let above = view.superview, above.subviews.first === view else { return false }
            view = above
        }
    }

    /// Whether a drag moves the content along each axis.
    @nonobjc var dragOptions: DragOptions {
        let geometry = geometry
        return DragOptions(scrollsHorizontally: geometry.overflowsHorizontally || (scroll.alwaysBounceHorizontal && scroll.bouncesHorizontally),
                           scrollsVertically: geometry.overflowsVertically || (scroll.alwaysBounceVertical && scroll.bouncesVertically),
                           bouncesHorizontally: scroll.bouncesHorizontally, bouncesVertically: scroll.bouncesVertically,
                           directionalLock: scroll.directionalLock)
    }

    /// Ends any motion where the content is.
    @nonobjc func stopMotion() {
        scroll.motion.stop()
        if scroll.phase == .decelerating || scroll.phase == .animating { scroll.phase = .idle }
    }

    // MARK: Dragging

    @nonobjc func panChanged(_ pan: UIPanGestureRecognizer) {
        let time = (pan as? ScrollViewPanGestureRecognizer)?.latestTime ?? ScrollClock.now
        ScrollClock.see(time)
        switch pan.state {
        case .began:
            let wasDecelerating = scroll.phase == .decelerating
            scroll.motion.beginDrag(at: contentOffset, time: time)
            scroll.phase = .dragging
            scroll.tracking = true
            if wasDecelerating { delegate?.scrollViewDidEndDecelerating?(self) }
            delegate?.scrollViewWillBeginDragging?(self)
            showIndicators()
            fallthrough
        case .changed:
            let translation = pan.translation(in: self)
            moveContent(to: scroll.motion.dragOffset(translation: translation, time: time, geometry: geometry, options: dragOptions))
        case .ended, .cancelled:
            endDrag(at: time)
        default:
            break
        }
    }

    @nonobjc fileprivate func endDrag(at time: TimeInterval) {
        guard scroll.phase == .dragging else { return }
        scroll.tracking = false
        let startsRefreshing = pulledToRefresh
        if startsRefreshing, let control = scroll.refreshControl {
            control.refreshRecord.refreshing = true
            refreshStateChanged()
        }
        defer { if startsRefreshing { scroll.refreshControl?.sendActions(for: .valueChanged) } }
        let geometry = geometry, offset = contentOffset
        let end = scroll.motion.endDrag(at: offset, geometry: geometry, options: dragOptions,
                                        decelerationRate: scroll.decelerationRate, paging: scroll.paging)
        // The layout of a collection view is asked first, and hears the velocity in points a second.
        var target = (self as? UICollectionView)?.collectionViewLayout
            .targetContentOffset(forProposedContentOffset: end.target, withScrollingVelocity: end.velocity) ?? end.target
        // The delegate hears the velocity in points a millisecond.
        let velocity = CGPoint(x: end.velocity.x / 1000, y: end.velocity.y / 1000)
        delegate?.scrollViewWillEndDragging?(self, withVelocity: velocity, targetContentOffset: &target)
        if let settled = scroll.barsSettle?(target.y) { target.y = settled }
        let moves = scroll.motion.settle(from: offset, to: target, velocity: end.velocity, time: time,
                                         decelerationRate: scroll.decelerationRate, paging: scroll.paging, geometry: geometry)
        scroll.phase = moves ? .decelerating : .idle
        delegate?.scrollViewDidEndDragging?(self, willDecelerate: moves)
        if moves {
            delegate?.scrollViewWillBeginDecelerating?(self)
            ScrollClock.track(self)
        }
        showIndicators()
    }

    /// Moves the content to where its motion is at `time`, and tells the delegate when it ends.
    @nonobjc func advanceMotion(to time: TimeInterval) -> Bool {
        if let step = scroll.motion.step(at: time) {
            moveContent(to: step.offset)
            if step.finished {
                let phase = scroll.phase
                scroll.phase = .idle
                if phase == .decelerating { delegate?.scrollViewDidEndDecelerating?(self) }
                if phase == .animating { delegate?.scrollViewDidEndScrollingAnimation?(self) }
            }
        }
        let fading = scroll.indicatorsShown && scroll.phase == .idle && !scroll.tracking
        if fading, time >= scroll.indicatorsHideTime { hideIndicators() }
        return scroll.motion.animation != nil || scroll.indicatorsShown
    }

    // MARK: Refreshing

    /// Whether the content is pulled down far enough, past its resting place by the refresh control's
    /// height, for letting go to start refreshing.
    @nonobjc var pulledToRefresh: Bool {
        guard let control = scroll.refreshControl, control.superview === self, control.window != nil,
              !control.isRefreshing, control.isEnabled else { return false }
        return contentOffset.y < -scroll.adjustedInset.top - control.refreshRecord.heightInScrollView
    }

    /// Holds the content below the refresh control while it refreshes, and lets it go when it ends.
    @nonobjc func refreshStateChanged() {
        let refreshing = scroll.refreshControl.map { $0.superview === self && $0.isRefreshing } ?? false
        scroll.refreshInset = refreshing ? scroll.refreshControl?.refreshRecord.heightInScrollView ?? 0 : 0
        updateAdjustedInset(for: .refreshControl)
        layOutRefreshControl()
    }

    /// Puts the refresh control across the top of what shows, above content pulled down; it shows only
    /// while the content is pulled or it refreshes.
    @nonobjc func layOutRefreshControl() {
        guard let control = scroll.refreshControl, control.superview === self else { return }
        let height = control.refreshRecord.heightInScrollView
        control.frame = CGRect(x: 0, y: min(0, contentOffset.y), width: bounds.width, height: height)
        control.isHidden = !control.isRefreshing && contentOffset.y >= -scroll.adjustedInset.top
    }

    // MARK: Zooming

    /// The delegate's view to zoom.
    @nonobjc var zoomingView: UIView? { delegate?.viewForZooming?(in: self) }

    /// A pinch recognizer while the scales leave room to zoom, none otherwise.
    @nonobjc fileprivate func updatePinchRecognizer() {
        let zooms = scroll.maximumZoomScale > scroll.minimumZoomScale
        if zooms, scroll.pinch == nil {
            let pinch = ScrollViewPinchGestureRecognizer(handler: scroll.handler!)
            scroll.pinch = pinch
            addGestureRecognizer(pinch)
        } else if !zooms, let pinch = scroll.pinch {
            removeGestureRecognizer(pinch)
            scroll.pinch = nil
        }
    }

    /// Scales the zooming view to `scale` about its top left corner, makes the content its size and, with
    /// an anchor (a point of the visible part), keeps the content under it in place.
    @nonobjc func applyZoom(_ scale: CGFloat, keeping anchor: CGPoint?) {
        guard scale > 0, let view = zoomingView else { return }
        let old = scroll.zoomScale
        scroll.zoomScale = scale
        view.transform = CGAffineTransform(scaleX: scale, y: scale)
        let size = CGSize(width: view.bounds.width * scale, height: view.bounds.height * scale)
        view.center = CGPoint(x: size.width / 2, y: size.height / 2)
        scroll.contentSize = size
        updateAdjustedInset()
        if let anchor {
            let local = CGPoint(x: anchor.x, y: anchor.y)
            moveContent(to: ZoomGeometry.offset(contentOffset, keeping: local, from: old, to: scale))
        }
        delegate?.scrollViewDidZoom?(self)
        layOutIndicators()
    }

    @nonobjc func pinchChanged(_ pinch: UIPinchGestureRecognizer) {
        guard let view = zoomingView else { return }
        let anchor = pinch.location(in: self)
        let visible = CGPoint(x: anchor.x - contentOffset.x, y: anchor.y - contentOffset.y)
        switch pinch.state {
        case .began:
            scroll.zooming = true
            scroll.pinchStartScale = scroll.zoomScale
            delegate?.scrollViewWillBeginZooming?(self, with: view)
            fallthrough
        case .changed:
            let wanted = scroll.pinchStartScale * pinch.scale
            applyZoom(ZoomGeometry.banded(wanted, minimum: scroll.minimumZoomScale, maximum: scroll.maximumZoomScale,
                                          bounces: scroll.bouncesZoom), keeping: visible)
        case .ended, .cancelled:
            let settled = ZoomGeometry.clamp(scroll.zoomScale, minimum: scroll.minimumZoomScale, maximum: scroll.maximumZoomScale)
            if settled != scroll.zoomScale { applyZoom(settled, keeping: visible) }
            moveContent(to: geometry.clamp(contentOffset))
            scroll.zooming = false
            delegate?.scrollViewDidEndZooming?(self, with: view, atScale: scroll.zoomScale)
        default:
            break
        }
    }

    // MARK: Indicators

    /// Shows the indicators, to fade half a second after the content stops.
    @nonobjc func showIndicators() {
        scroll.indicatorsShown = true
        scroll.indicatorsHideTime = ScrollClock.now + 0.5
        layOutIndicators()
        ScrollClock.track(self)
    }

    @nonobjc func hideIndicators() {
        scroll.indicatorsShown = false
        scroll.verticalIndicator?.isHidden = true
        scroll.horizontalIndicator?.isHidden = true
    }

    /// Places the indicators, which are sublayers and not subviews, along the visible part of the content.
    @nonobjc func layOutIndicators() {
        if scroll.phase != .idle || scroll.tracking { scroll.indicatorsHideTime = ScrollClock.now + 0.5 }
        guard scroll.indicatorsShown else { return }
        let bounds = bounds, geometry = geometry, low = geometry.minimumOffset, high = geometry.maximumOffset
        let size = scroll.contentSize, inset = scroll.adjustedInset
        let thickness = ScrollIndicatorGeometry.thickness, margin = ScrollIndicatorGeometry.margin
        let showsVertical = scroll.showsVertical && geometry.overflowsVertically
        let showsHorizontal = scroll.showsHorizontal && geometry.overflowsHorizontally
        let color = indicatorColor
        if showsVertical {
            let layer = indicatorLayer(vertical: true)
            let insets = scroll.verticalIndicatorInsets
            let top = bounds.minY + insets.top + margin
            var bottom = bounds.maxY - insets.bottom - margin
            if showsHorizontal { bottom -= thickness + margin }
            let bar = ScrollIndicatorGeometry.bar(offset: bounds.minY, minimum: low.y, maximum: high.y,
                                                  visible: bounds.height - inset.top - inset.bottom, total: size.height, low: top, high: bottom)
            layer.frame = CGRect(x: bounds.maxX - insets.right - margin - thickness, y: bar.start, width: thickness, height: bar.length)
            layer.backgroundColor = color
            layer.isHidden = false
        } else {
            scroll.verticalIndicator?.isHidden = true
        }
        if showsHorizontal {
            let layer = indicatorLayer(vertical: false)
            let insets = scroll.horizontalIndicatorInsets
            let left = bounds.minX + insets.left + margin
            var right = bounds.maxX - insets.right - margin
            if showsVertical { right -= thickness + margin }
            let bar = ScrollIndicatorGeometry.bar(offset: bounds.minX, minimum: low.x, maximum: high.x,
                                                  visible: bounds.width - inset.left - inset.right, total: size.width, low: left, high: right)
            layer.frame = CGRect(x: bar.start, y: bounds.maxY - insets.bottom - margin - thickness, width: bar.length, height: thickness)
            layer.backgroundColor = color
            layer.isHidden = false
        } else {
            scroll.horizontalIndicator?.isHidden = true
        }
    }

    @nonobjc fileprivate var indicatorColor: CGColor {
        switch scroll.indicatorStyle {
        case .white: return CGColor(gray: 1, alpha: 0.5)
        default: return CGColor(gray: 0, alpha: 0.35)
        }
    }

    /// The layer of one indicator, made and put above the content on first use.
    @nonobjc fileprivate func indicatorLayer(vertical: Bool) -> CALayer {
        if let existing = vertical ? scroll.verticalIndicator : scroll.horizontalIndicator {
            if existing.superlayer !== layer || layer.sublayers?.last !== existing { layer.addSublayer(existing) }
            return existing
        }
        let made = CALayer()
        made.delegate = ScrollIndicatorActions.shared
        made.cornerRadius = ScrollIndicatorGeometry.thickness / 2
        layer.addSublayer(made)
        if vertical { scroll.verticalIndicator = made } else { scroll.horizontalIndicator = made }
        return made
    }
}

extension UIEdgeInsets {
    init(_ insets: ContentInsets) { self.init(top: insets.top, left: insets.left, bottom: insets.bottom, right: insets.right) }
}

extension ContentInsets {
    init(_ insets: UIEdgeInsets) { self.init(top: insets.top, left: insets.left, bottom: insets.bottom, right: insets.right) }
}

/// What a scroll view is doing with its content.
enum ScrollPhase {
    case idle, dragging, decelerating, animating
}

/// A scroll view's values, in an object of their own.
final class ScrollRecord {
    /// The values of the `UIScrollViewLayoutAdditions` category.
    lazy var additions = ScrollAdditionsRecord()
    var contentSize = CGSize.zero
    var contentInset = UIEdgeInsets.zero
    var adjustedInset = ContentInsets.zero
    var refreshControl: UIRefreshControl?
    /// Lets the bars of the controller around the scroll view follow its content.
    var barsFollow: (() -> Void)?
    /// Where content that would come to rest at an offset does, so that those bars are not left half open.
    var barsSettle: ((CGFloat) -> CGFloat)?
    /// What the refresh control adds to the top inset while it refreshes.
    var refreshInset: CGFloat = 0
    var adjustment = UIScrollView.ContentInsetAdjustmentBehavior.automatic
    var adjustsIndicatorInsets = true
    var directionalLock = false
    var bouncesHorizontally = true
    var bouncesVertically = true
    var alwaysBounceVertical = false
    var alwaysBounceHorizontal = false
    /// Whether the program chose how content that fits bounces, which the layout of a collection view then leaves alone.
    var bounceIsSet = false
    var paging = false
    var enabled = true
    var showsVertical = true
    var showsHorizontal = true
    var indicatorStyle = UIScrollView.IndicatorStyle.default
    var verticalIndicatorInsets = UIEdgeInsets.zero
    var horizontalIndicatorInsets = UIEdgeInsets.zero
    var decelerationRate = ScrollMotion.normalDecelerationRate
    var indexDisplayMode = UIScrollView.IndexDisplayMode.automatic
    var delaysContentTouches = true
    var minimumZoomScale: CGFloat = 1
    var maximumZoomScale: CGFloat = 1
    var zoomScale: CGFloat = 1
    var pinchStartScale: CGFloat = 1
    var bouncesZoom = true
    var zooming = false
    var scrollsToTop = true
    var keyboardDismissMode = UIScrollView.KeyboardDismissMode.none
    var allowsKeyboardScrolling = true
    var tracking = false
    var phase = ScrollPhase.idle
    var motion = ScrollMotion()
    var handler: ScrollGestureHandler?
    var pan: UIPanGestureRecognizer!
    var pinch: UIPinchGestureRecognizer?
    var indicatorsShown = false
    var indicatorsHideTime: TimeInterval = 0
    var verticalIndicator: CALayer?
    var horizontalIndicator: CALayer?
}

/// The target of a scroll view's recognizers; it holds the scroll view weakly.
final class ScrollGestureHandler: NSObject {
    weak var view: UIScrollView?

    init(view: UIScrollView) {
        self.view = view
        super.init()
    }

    @objc func pan(_ recognizer: UIPanGestureRecognizer) { view?.panChanged(recognizer) }

    @objc func pinch(_ recognizer: UIPinchGestureRecognizer) { view?.pinchChanged(recognizer) }
}

/// The pan recognizer of a scroll view, which remembers when its touches last moved.
///
/// QUIRK: this and the pinch recognizer do not hold back the end of a touch from the view; observed on Mac Catalyst 27.0,
/// pinned by runGestureDescriptionTests.
@objc(UIScrollViewPanGestureRecognizer)
final class ScrollViewPanGestureRecognizer: UIPanGestureRecognizer {
    var latestTime: TimeInterval = 0

    init(handler: ScrollGestureHandler) {
        super.init(target: handler, action: #selector(ScrollGestureHandler.pan(_:)))
        allowedScrollTypesMask = .all
        delaysTouchesEnded = false
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        note(touches)
        super.touchesBegan(touches, with: event)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        note(touches)
        super.touchesMoved(touches, with: event)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        note(touches)
        super.touchesEnded(touches, with: event)
    }

    private func note(_ touches: Set<UITouch>) {
        if let time = touches.map(\.timestamp).max() {
            latestTime = time
            ScrollClock.see(time)
        }
    }
}

/// The pinch recognizer of a scroll view that can zoom.
@objc(UIScrollViewPinchGestureRecognizer)
final class ScrollViewPinchGestureRecognizer: UIPinchGestureRecognizer {
    init(handler: ScrollGestureHandler) {
        super.init(target: handler, action: #selector(ScrollGestureHandler.pinch(_:)))
        delaysTouchesEnded = false
    }
}

/// The delegate of the indicator layers: no implicit animations.
final class ScrollIndicatorActions: NSObject, CALayerDelegate {
    static let shared = ScrollIndicatorActions()

    func action(for layer: CALayer, forKey event: String) -> (any CAAction)? { NSNull() }
}

/// The time scroll views move by, and the scroll views whose content or indicators are in motion.
/// Time comes from touches and from `_compatAdvanceTimeTo:`.
@MainActor
enum ScrollClock {
    private(set) static var now: TimeInterval = 0
    private static var moving: [WeakScrollView] = []

    /// Notes a moment seen; time never goes back.
    static func see(_ time: TimeInterval) { now = max(now, time) }

    /// Steps the scroll views in motion as time reaches a moment.
    static func advance(to time: TimeInterval) {
        see(time)
        let views = moving.compactMap(\.value)
        moving.removeAll()
        for view in views where view.advanceMotion(to: now) { track(view) }
    }

    /// Keeps a scroll view stepping as time advances.
    static func track(_ view: UIScrollView) {
        moving.removeAll { $0.value == nil }
        if !moving.contains(where: { $0.value === view }) { moving.append(WeakScrollView(value: view)) }
    }
}

struct WeakScrollView {
    weak var value: UIScrollView?
}
