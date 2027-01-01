import Foundation
import UIKit

// UIScrollView: the content's offset, size and insets, what the delegate hears, dragging with the
// pan recognizer, coasting and springing back as time advances, paging and zooming. The defaults and
// the behavior marked as observed were recorded from the system's UIKit on Mac Catalyst 27.0.

final class ScrollLog: NSObject, UIScrollViewDelegate {
    var log: [String] = []
    var zoomView: UIView?
    var target: CGPoint?
    var velocity = CGPoint.zero
    func scrollViewDidScroll(_ scrollView: UIScrollView) { log.append("scroll") }
    func scrollViewDidChangeAdjustedContentInset(_ scrollView: UIScrollView) { log.append("adjusted") }
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) { log.append("willBeginDragging") }
    func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint,
                                   targetContentOffset: UnsafeMutablePointer<CGPoint>) {
        log.append("willEndDragging")
        self.velocity = velocity
        if let target { targetContentOffset.pointee = target }
    }
    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        log.append("didEndDragging \(decelerate)")
    }
    func scrollViewWillBeginDecelerating(_ scrollView: UIScrollView) { log.append("willBeginDecelerating") }
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) { log.append("didEndDecelerating") }
    func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) { log.append("didEndAnimation") }
    func viewForZooming(in scrollView: UIScrollView) -> UIView? { zoomView }
    func scrollViewDidZoom(_ scrollView: UIScrollView) { log.append("zoom") }
    func scrollViewWillBeginZooming(_ scrollView: UIScrollView, with view: UIView?) { log.append("willBeginZooming") }
    func scrollViewDidEndZooming(_ scrollView: UIScrollView, with view: UIView?, atScale scale: CGFloat) {
        log.append("didEndZooming \(scale)")
    }
    /// The entries other than "scroll".
    var events: [String] { log.filter { $0 != "scroll" } }
}

final class LayoutCountingScrollView: UIScrollView {
    var layouts = 0
    override func layoutSubviews() {
        layouts += 1
        super.layoutSubviews()
    }
}

private func same(_ a: UIEdgeInsets, _ b: UIEdgeInsets) -> Bool {
    a.top == b.top && a.left == b.left && a.bottom == b.bottom && a.right == b.right
}

func runScrollViewTests() {
    runScrollDefaultsTests()
    runScrollOffsetTests()
    runScrollInsetTests()
    runScrollDragTests()
    runScrollPagingTests()
    runScrollZoomTests()
}

func runScrollDefaultsTests() {
    let scroll = UIScrollView(frame: CGRect(x: 0, y: 0, width: 100, height: 200))
    check(scroll.subviews.isEmpty, "a new scroll view has no subviews")
    check(scroll.clipsToBounds, "a scroll view clips to its bounds")
    check(scroll.contentSize == .zero && scroll.contentOffset == .zero, "content starts empty at the origin")
    check(scroll.decelerationRate == .normal, "normal deceleration by default")
    check(UIScrollView.DecelerationRate.normal.rawValue == 0.998, "the normal rate")
    check(UIScrollView.DecelerationRate.fast.rawValue == 0.99, "the fast rate")
    check(scroll.delaysContentTouches && scroll.canCancelContentTouches, "touches delayed and cancellable by default")
    check(scroll.bounces && scroll.bouncesHorizontally && scroll.bouncesVertically, "bounces by default")
    check(scroll.scrollsToTop && scroll.showsVerticalScrollIndicator && scroll.showsHorizontalScrollIndicator, "flags on by default")
    check(scroll.isScrollEnabled && !scroll.isPagingEnabled, "scrolls, without paging, by default")
    check(scroll.minimumZoomScale == 1 && scroll.maximumZoomScale == 1 && scroll.zoomScale == 1, "zoom scales are 1")
    check(NSStringFromClass(type(of: scroll.panGestureRecognizer)) == "UIScrollViewPanGestureRecognizer", "the pan's class")
    check(scroll.gestureRecognizers?.contains { $0 === scroll.panGestureRecognizer } == true, "the pan is on the scroll view")
    check(scroll.panGestureRecognizer.cancelsTouchesInView, "the pan cancels the content's touches")
    check(scroll.pinchGestureRecognizer == nil, "no pinch without room to zoom")
    check(scroll.touchesShouldBegin([], with: nil, in: UIView()), "touches begin in the content")
    check(scroll.touchesShouldCancel(in: UIView()), "a drag takes over a plain view's touches")
    check(!scroll.isTracking && !scroll.isDragging && !scroll.isDecelerating, "at rest")

    // QUIRK: a rate set is replaced by the nearer of the two; observed on Mac Catalyst 27.0.
    scroll.decelerationRate = UIScrollView.DecelerationRate(rawValue: 0.5)
    check(scroll.decelerationRate == .fast, "a low rate becomes the fast one")
    scroll.decelerationRate = UIScrollView.DecelerationRate(rawValue: 0.995)
    check(scroll.decelerationRate == .normal, "a high rate becomes the normal one")

    scroll.scrollIndicatorInsets = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    check(same(scroll.verticalScrollIndicatorInsets, UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4))
          && same(scroll.horizontalScrollIndicatorInsets, scroll.verticalScrollIndicatorInsets), "the indicator insets set both")

    // scrollBouncesFollowsBothAxes. QUIRK: observed on Mac Catalyst 27.0.
    scroll.bouncesVertically = false
    check(!scroll.bounces && scroll.bouncesHorizontally, "one axis off reads as no bounce")
    scroll.bounces = true
    check(scroll.bouncesVertically && scroll.bouncesHorizontally, "bounces sets both axes")
    scroll.bounces = false
    check(!scroll.bouncesVertically && !scroll.bouncesHorizontally, "bounces clears both axes")

    scroll.isScrollEnabled = false
    check(!scroll.panGestureRecognizer.isEnabled, "turning scrolling off turns off the pan")
}

func runScrollOffsetTests() {
    let scroll = LayoutCountingScrollView(frame: CGRect(x: 0, y: 0, width: 100, height: 200))
    let delegate = ScrollLog()
    scroll.delegate = delegate
    check(scroll.delegate === delegate, "the delegate")
    scroll.layoutIfNeeded()
    let before = scroll.layouts
    scroll.contentSize = CGSize(width: 100, height: 1000)
    scroll.layoutIfNeeded()
    check(scroll.layouts == before + 1, "a new content size lays the scroll view out")
    scroll.contentOffset = CGPoint(x: 0, y: 50)
    check(scroll.bounds.origin == CGPoint(x: 0, y: 50), "the offset is the bounds' origin")
    check(delegate.log == ["scroll"], "the delegate hears of a new offset")
    scroll.layoutIfNeeded()
    check(scroll.layouts == before + 2, "a new offset lays the scroll view out")
    scroll.contentOffset = CGPoint(x: 0, y: 50)
    check(delegate.log.count == 1, "the same offset says nothing")
    scroll.bounds = CGRect(x: 0, y: 12, width: 100, height: 200)
    check(scroll.contentOffset == CGPoint(x: 0, y: 12) && delegate.log.count == 1, "moving the bounds moves the offset quietly")

    scroll.contentOffset = CGPoint(x: 0, y: 5000)
    check(scroll.contentOffset == CGPoint(x: 0, y: 5000), "setting the offset is not limited to the content")

    // scrollContentSizeClampsOffset. QUIRK: observed on Mac Catalyst 27.0.
    scroll.contentOffset = CGPoint(x: 0, y: 950)
    scroll.contentSize = CGSize(width: 100, height: 1001)
    check(scroll.contentOffset == CGPoint(x: 0, y: 801), "a new size brings the offset back to the end")
    scroll.contentOffset = CGPoint(x: 0, y: -50)
    scroll.contentSize = CGSize(width: 100, height: 900)
    check(scroll.contentOffset == .zero, "and back to the start")
    scroll.contentOffset = CGPoint(x: 0, y: 950)
    scroll.contentSize = CGSize(width: 100, height: 900)
    check(scroll.contentOffset == CGPoint(x: 0, y: 950), "the same size changes nothing")

    scroll.contentSize = CGSize(width: 100, height: 1000)
    scroll.contentOffset = .zero
    delegate.log = []
    scroll.scrollRectToVisible(CGRect(x: 0, y: 400, width: 10, height: 50), animated: false)
    check(scroll.contentOffset == CGPoint(x: 0, y: 250), "a rectangle below scrolls into view at the bottom")
    check(delegate.log == ["scroll"], "and the delegate hears of it")
    scroll.scrollRectToVisible(CGRect(x: 0, y: 300, width: 10, height: 50), animated: false)
    check(scroll.contentOffset == CGPoint(x: 0, y: 250), "a visible rectangle does not scroll")
    scroll.scrollRectToVisible(CGRect(x: 0, y: -100, width: 10, height: 50), animated: false)
    check(scroll.contentOffset == .zero, "never before the content")

    // Outside a window an animated offset applies at once, as observed on Mac Catalyst 27.0.
    scroll.setContentOffset(CGPoint(x: 0, y: 10), animated: true)
    check(scroll.contentOffset == CGPoint(x: 0, y: 10) && !scroll.isScrollAnimating, "no animation outside a window")

    // In a window it eases there as time advances.
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 200))
    window.addSubview(scroll)
    delegate.log = []
    UIApplication.shared._compatAdvanceTime(to: 5000)
    scroll.setContentOffset(CGPoint(x: 0, y: 310), animated: true)
    check(scroll.isScrollAnimating && scroll.contentOffset.y == 10, "an animation starts where the content is")
    UIApplication.shared._compatAdvanceTime(to: 5000.1)
    check(scroll.contentOffset.y > 10 && scroll.contentOffset.y < 310, "partway there")
    UIApplication.shared._compatAdvanceTime(to: 5001)
    check(scroll.contentOffset.y == 310 && !scroll.isScrollAnimating, "there in the end")
    check(delegate.events == ["didEndAnimation"], "the delegate hears the animation ended: \(delegate.events)")
    scroll.removeFromSuperview()
}

func runScrollInsetTests() {
    let scroll = UIScrollView(frame: CGRect(x: 0, y: 0, width: 100, height: 200))
    let delegate = ScrollLog()
    scroll.delegate = delegate
    scroll.contentSize = CGSize(width: 100, height: 1000)
    scroll.contentOffset = CGPoint(x: 0, y: 50)
    delegate.log = []
    scroll.contentInset = UIEdgeInsets(top: 30, left: 0, bottom: 0, right: 0)
    check(same(scroll.adjustedContentInset, scroll.contentInset), "no safe area: the adjusted inset is the content inset")
    check(scroll.contentOffset == CGPoint(x: 0, y: 50) && delegate.log == ["adjusted"], "away from the edge, the offset stays")

    // insetChangeKeepsContentAtTheEdge. QUIRK: observed on Mac Catalyst 27.0.
    scroll.contentInset = UIEdgeInsets(top: 60, left: 0, bottom: 0, right: 0)
    scroll.contentOffset = CGPoint(x: 0, y: -60)
    delegate.log = []
    scroll.contentInset = UIEdgeInsets(top: 10, left: 0, bottom: 0, right: 0)
    check(scroll.contentOffset == CGPoint(x: 0, y: -10), "content at the top edge stays at it")
    check(delegate.log == ["scroll", "adjusted"], "the delegate hears the scroll, then the inset: \(delegate.log)")
    scroll.contentInset = UIEdgeInsets(top: 10, left: 0, bottom: 0, right: 0)
    check(delegate.log.count == 2, "the same inset says nothing")

    scroll.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 20, right: 0)
    scroll.scrollRectToVisible(CGRect(x: 0, y: 990, width: 10, height: 10), animated: false)
    check(scroll.contentOffset == CGPoint(x: 0, y: 820), "the bottom inset can be scrolled to")
}

func runScrollDragTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 200))
    let scroll = UIScrollView(frame: window.bounds)
    let delegate = ScrollLog()
    scroll.delegate = delegate
    scroll.contentSize = CGSize(width: 100, height: 2000)
    window.addSubview(scroll)
    window.makeKeyAndVisible()

    // A flick upward.
    let finger = Finger(window, 50, 150, at: 6000)
    check(scroll.isTracking == false, "a touch alone does not drag")
    finger.move(50, 140, at: 6000.016)
    finger.move(50, 120, at: 6000.032)
    check(scroll.isDragging && scroll.isTracking, "moving the finger drags")
    check(delegate.events == ["willBeginDragging"], "the delegate hears the drag begin: \(delegate.events)")
    let dragged = scroll.contentOffset.y
    check(dragged > 0, "the content follows the finger up: \(dragged)")
    finger.move(50, 90, at: 6000.048)
    finger.move(50, 60, at: 6000.064)
    check(scroll.contentOffset.y > dragged, "and on")
    delegate.log = []
    finger.up(at: 6000.064)
    check(!scroll.isDragging && !scroll.isTracking && scroll.isDecelerating, "a flick coasts")
    check(delegate.events == ["willEndDragging", "didEndDragging true", "willBeginDecelerating"], "release: \(delegate.events)")
    check(delegate.velocity.y > 1, "the velocity is in points a millisecond: \(delegate.velocity)")
    let released = scroll.contentOffset.y
    UIApplication.shared._compatAdvanceTime(to: 6000.2)
    check(scroll.contentOffset.y > released, "coasting goes on")
    UIApplication.shared._compatAdvanceTime(to: 6010)
    check(!scroll.isDecelerating, "and stops")
    check(delegate.events.last == "didEndDecelerating", "the delegate hears it stopped")
    check(scroll.contentOffset.y <= 1800, "within the content")

    // A drag past the top springs back.
    scroll.setContentOffset(.zero, animated: false)
    delegate.log = []
    let pull = Finger(window, 50, 20, at: 6100)
    pull.move(50, 40, at: 6100.1)
    pull.move(50, 120, at: 6100.5)
    check(scroll.contentOffset.y < 0 && scroll.contentOffset.y > -100, "pulled past the edge, the content resists")
    pull.up(at: 6101)
    check(scroll.isDecelerating, "it moves back")
    UIApplication.shared._compatAdvanceTime(to: 6103)
    check(scroll.contentOffset == .zero, "back at the top")

    // The delegate can choose where the content stops.
    delegate.target = CGPoint(x: 0, y: 700)
    let flick = Finger(window, 50, 150, at: 6200)
    flick.move(50, 130, at: 6200.016)
    flick.move(50, 100, at: 6200.032)
    flick.up(at: 6200.048)
    UIApplication.shared._compatAdvanceTime(to: 6210)
    check(scroll.contentOffset == CGPoint(x: 0, y: 700), "the target the delegate chose: \(scroll.contentOffset)")
    delegate.target = nil

    // Without bounce the content stops at the edge.
    scroll.bounces = false
    scroll.setContentOffset(.zero, animated: false)
    let stiff = Finger(window, 50, 20, at: 6300)
    stiff.move(50, 40, at: 6300.1)
    stiff.move(50, 120, at: 6300.5)
    check(scroll.contentOffset == .zero, "no bounce, no overscroll")
    stiff.up(at: 6301)

    // A row that scrolls across, in a list that scrolls up and down.
    scroll.bounces = true
    scroll.delegate = nil
    let row = UIScrollView(frame: CGRect(x: 0, y: 0, width: 100, height: 200))
    row.contentSize = CGSize(width: 1000, height: 200)
    scroll.addSubview(row)
    func drag(_ x: CGFloat, _ y: CGFloat, _ time: TimeInterval) {
        let finger = Finger(window, 90, 190, at: time)
        for step in 1...5 { finger.move(90 + x * CGFloat(step) / 5, 190 + y * CGFloat(step) / 5, at: time + Double(step) * 0.2) }
        finger.move(90 + x, 190 + y, at: time + 2)
        finger.up(at: time + 2.1)
    }
    drag(0, -100, 6400)
    check(row.contentOffset == .zero && scroll.contentOffset.y > 50, "a drag up on the row scrolls the list: \(row.contentOffset) \(scroll.contentOffset)")
    scroll.contentOffset = .zero
    drag(-80, 0, 6500)
    check(row.contentOffset.x > 50 && scroll.contentOffset == .zero, "one across scrolls the row: \(row.contentOffset) \(scroll.contentOffset)")
    row.contentOffset = .zero
    row.contentSize = CGSize(width: 100, height: 2000)
    drag(0, -100, 6600)
    check(row.contentOffset.y > 50 && scroll.contentOffset == .zero, "a row that scrolls up and down too has the drag itself: \(row.contentOffset) \(scroll.contentOffset)")
    scroll.removeFromSuperview()
    window.isHidden = true
}

func runScrollPagingTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let scroll = UIScrollView(frame: window.bounds)
    scroll.contentSize = CGSize(width: 500, height: 100)
    scroll.isPagingEnabled = true
    window.addSubview(scroll)
    window.makeKeyAndVisible()
    let finger = Finger(window, 80, 50, at: 7000)
    finger.move(70, 50, at: 7000.5)
    finger.move(50, 50, at: 7001)
    finger.up(at: 7001.5)
    UIApplication.shared._compatAdvanceTime(to: 7003)
    check(scroll.contentOffset == .zero, "a short slow drag stays on the page")
    let flick = Finger(window, 80, 50, at: 7100)
    flick.move(70, 50, at: 7100.016)
    flick.move(50, 50, at: 7100.032)
    flick.up(at: 7100.048)
    UIApplication.shared._compatAdvanceTime(to: 7103)
    check(scroll.contentOffset == CGPoint(x: 100, y: 0), "a flick turns the page: \(scroll.contentOffset)")
    scroll.removeFromSuperview()
    window.isHidden = true
}

func runScrollZoomTests() {
    let scroll = UIScrollView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let delegate = ScrollLog()
    scroll.delegate = delegate
    scroll.zoomScale = 2
    check(scroll.zoomScale == 1 && delegate.log.isEmpty, "without a view to zoom, the scale stays")
    scroll.minimumZoomScale = 1
    scroll.maximumZoomScale = 3
    check(scroll.pinchGestureRecognizer != nil, "room to zoom brings a pinch")
    check(NSStringFromClass(type(of: scroll.pinchGestureRecognizer!)) == "UIScrollViewPinchGestureRecognizer", "the pinch's class")
    let content = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    scroll.addSubview(content)
    delegate.zoomView = content
    scroll.zoomScale = 2
    check(scroll.zoomScale == 2, "the scale")
    check(scroll.contentSize == CGSize(width: 200, height: 200), "the content is the zoomed view's size")
    check(content.frame == CGRect(x: 0, y: 0, width: 200, height: 200), "the view is scaled from the top left")
    check(scroll.contentOffset == CGPoint(x: 50, y: 50), "about the middle")
    check(delegate.log.contains("zoom"), "the delegate hears of the zoom")
    scroll.zoomScale = 10
    check(scroll.zoomScale == 3, "held at the maximum")
    delegate.log = []
    scroll.zoom(to: CGRect(x: 0, y: 0, width: 50, height: 50), animated: false)
    check(scroll.zoomScale == 2 && scroll.contentOffset == .zero, "zooming to a rectangle: \(scroll.contentOffset)")
    check(delegate.events.first == "willBeginZooming" && delegate.events.last == "didEndZooming 2.0", "\(delegate.events)")
    scroll.maximumZoomScale = 1
    check(scroll.pinchGestureRecognizer == nil, "no room to zoom takes the pinch away")
}
