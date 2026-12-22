import Foundation
import UIKit

// Page and refresh controls. The values in runPageControlTests and runRefreshControlTests were
// observed on the system's UIKit on Mac Catalyst 27.0; the tests that need a window follow the
// documentation.

final class ControlHits: NSObject {
    var count = 0
    @objc func hit() { count += 1 }
}

func runPageControlTests() {
    let pc = UIPageControl()
    check(pc.frame == .zero && pc.intrinsicContentSize == .zero && pc.numberOfPages == 0 && pc.currentPage == 0,
          "a new page control is empty")
    check(!pc.hidesForSinglePage && pc.backgroundStyle == .automatic && pc.direction == .natural
          && pc.interactionState == .none && pc.allowsContinuousInteraction && !pc.isHidden,
          "page control defaults")
    check(pc.pageIndicatorTintColor == nil && pc.currentPageIndicatorTintColor == nil && pc.preferredIndicatorImage == nil,
          "no colors or images until set")
    check(pc.size(forNumberOfPages: 1) == CGSize(width: 38, height: 26) && pc.size(forNumberOfPages: 5) == CGSize(width: 110, height: 26)
          && pc.size(forNumberOfPages: 50) == CGSize(width: 920, height: 26), "sizes for numbers of pages")

    pc.numberOfPages = 5
    check(pc.intrinsicContentSize == CGSize(width: 110, height: 26) && pc.sizeThatFits(.zero) == CGSize(width: 110, height: 26)
          && pc.frame == .zero, "the dots' size, without changing the frame")
    pc.currentPage = 3
    check(pc.currentPage == 3, "a current page")
    pc.currentPage = 10
    check(pc.currentPage == 4, "a page past the end is the last")
    pc.currentPage = -2
    check(pc.currentPage == 0, "a negative page is the first")
    pc.currentPage = 4
    pc.numberOfPages = 2
    check(pc.currentPage == 1, "fewer pages keep the current page within them")
    pc.numberOfPages = -3
    check(pc.numberOfPages == 0 && pc.currentPage == 0, "a negative count is no pages")

    let hits = ControlHits()
    pc.addTarget(hits, action: #selector(ControlHits.hit), for: .valueChanged)
    pc.numberOfPages = 4
    pc.currentPage = 2
    check(hits.count == 0 && pc.interactionState == .none, "setting the page sends no action")

    let hiding = UIPageControl()
    hiding.hidesForSinglePage = true
    check(hiding.isHidden, "no pages hide")
    hiding.numberOfPages = 2
    check(!hiding.isHidden, "two pages show")
    hiding.numberOfPages = 1
    check(hiding.isHidden && hiding.intrinsicContentSize == CGSize(width: 38, height: 26), "one page hides")
    hiding.hidesForSinglePage = false
    check(!hiding.isHidden, "turning it off shows the control")
    hiding.hidesForSinglePage = true
    check(hiding.isHidden, "and on hides it again")
    hiding.isHidden = false
    hiding.numberOfPages = 1
    check(!hiding.isHidden, "an unchanged count leaves hidden alone")

    let images = UIPageControl()
    images.numberOfPages = 3
    let star = UIImage()
    check(images.indicatorImage(forPage: 0) == nil, "no image of a page's own")
    images.setIndicatorImage(star, forPage: 1)
    check(images.indicatorImage(forPage: 1) === star && images.indicatorImage(forPage: 0) == nil, "one page's image")
    images.numberOfPages = 1
    images.numberOfPages = 3
    check(images.indicatorImage(forPage: 1) == nil, "images of pages that went are gone")
    images.preferredIndicatorImage = star
    check(images.indicatorImage(forPage: 0) == nil && images.currentPageIndicatorImage(forPage: 0) == nil
          && images.preferredCurrentPageIndicatorImage == nil, "the preferred image is not a page's own")

    let framed = UIPageControl(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    framed.numberOfPages = 4
    check(framed.frame == CGRect(x: 0, y: 0, width: 10, height: 10), "the frame is kept")
    framed.direction = .topToBottom
    check(framed.size(forNumberOfPages: 4) == CGSize(width: 26, height: 92) && framed.intrinsicContentSize == CGSize(width: 26, height: 92),
          "vertical dots")
}

func runPageControlTapTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 100))
    let pc = UIPageControl(frame: CGRect(x: 50, y: 30, width: 200, height: 40))
    pc.numberOfPages = 3
    pc.currentPage = 1
    let hits = ControlHits()
    pc.addTarget(hits, action: #selector(ControlHits.hit), for: .valueChanged)
    window.addSubview(pc)
    window.makeKeyAndVisible()

    let right = Finger(window, 230, 50, at: 9500)
    right.up(at: 9500.05)
    check(pc.currentPage == 2 && hits.count == 1 && pc.interactionState == .discrete, "a tap right of the current dot goes on a page")
    let again = Finger(window, 240, 50, at: 9501)
    again.up(at: 9501.05)
    check(pc.currentPage == 2 && hits.count == 1, "not past the last page, and no action")
    let left = Finger(window, 60, 50, at: 9502)
    left.up(at: 9502.05)
    check(pc.currentPage == 1 && hits.count == 2, "a tap left of it goes back")
    pc.direction = .rightToLeft
    let reversed = Finger(window, 60, 50, at: 9503)
    reversed.up(at: 9503.05)
    check(pc.currentPage == 2, "right to left, the left side goes on")
    window.isHidden = true
}

func runRefreshControlTests() {
    let rc = UIRefreshControl()
    check(rc.frame == CGRect(x: 0, y: 0, width: 320, height: 60) && !rc.isRefreshing && rc.attributedTitle == nil,
          "a new refresh control")
    check((rc.tintColor as UIColor?) == nil, "the tint reads nil until set")
    rc.tintColor = .red
    check(rc.tintColor == .red, "a tint")
    rc.tintColor = nil
    check((rc.tintColor as UIColor?) == nil, "and reset")
    rc.attributedTitle = NSAttributedString(string: "Pull")
    check(rc.attributedTitle?.string == "Pull", "a title")
    check(UIRefreshControl(frame: CGRect(x: 5, y: 5, width: 100, height: 100)).frame == CGRect(x: 5, y: 5, width: 100, height: 100),
          "a frame of its own")

    let hits = ControlHits()
    rc.addTarget(hits, action: #selector(ControlHits.hit), for: .valueChanged)
    rc.beginRefreshing()
    check(!rc.isRefreshing, "outside a window it does not begin")
    rc.endRefreshing()
    check(hits.count == 0, "and sends nothing")

    let scroll = UIScrollView(frame: CGRect(x: 0, y: 0, width: 500, height: 400))
    scroll.contentSize = CGSize(width: 500, height: 2000)
    scroll.addSubview(UIView())
    scroll.refreshControl = rc
    check(rc.superview === scroll && scroll.subviews.first === rc, "the control goes in first")
    // Observed: a control with a title is 82 points tall in a scroll view, one without 60.
    check(rc.frame == CGRect(x: 0, y: 0, width: 500, height: 82) && rc.isHidden, "as wide as the scroll view, hidden")
    scroll.contentOffset = CGPoint(x: 0, y: -100)
    scroll.layoutIfNeeded()
    check(rc.frame == CGRect(x: 0, y: -100, width: 500, height: 82) && !rc.isHidden, "pulled, it shows at the top of what shows")
    let plain = UIScrollView(frame: CGRect(x: 0, y: 0, width: 300, height: 400))
    let untitled = UIRefreshControl()
    plain.refreshControl = untitled
    check(untitled.frame == CGRect(x: 0, y: 0, width: 300, height: 60), "without a title it is 60 points tall")
    let other = UIScrollView()
    other.refreshControl = rc
    check(scroll.refreshControl === rc && rc.superview === other, "given to another scroll view, the first still reads it")
    other.refreshControl = nil
    check(rc.superview == nil, "taking it away removes it")

    let controller = UITableViewController(style: .plain)
    let control = UIRefreshControl()
    controller.refreshControl = control
    check(controller.isViewLoaded && controller.tableView.refreshControl === control && controller.refreshControl === control,
          "a table view controller gives its control to its table")
    let table = UITableView()
    controller.tableView = table
    check(controller.refreshControl === control && table.refreshControl === control && control.superview === table,
          "and to a new table")
    let second = UITableViewController(style: .plain)
    _ = second.view
    let direct = UIRefreshControl()
    second.tableView.refreshControl = direct
    check(second.refreshControl === direct, "the controller reads its table's control")
}

func runRefreshControlPullTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 600))
    let scroll = UIScrollView(frame: window.bounds)
    scroll.contentSize = CGSize(width: 200, height: 2000)
    let rc = UIRefreshControl()
    let hits = ControlHits()
    rc.addTarget(hits, action: #selector(ControlHits.hit), for: .valueChanged)
    scroll.refreshControl = rc
    window.addSubview(scroll)
    window.makeKeyAndVisible()

    rc.beginRefreshing()
    check(rc.isRefreshing && hits.count == 0, "in a window it begins, without an action")
    check(scroll.adjustedContentInset.top == 60 && scroll.contentOffset.y == -60 && !rc.isHidden, "the content moves down to show it")
    rc.endRefreshing()
    check(!rc.isRefreshing && scroll.adjustedContentInset.top == 0 && scroll.contentOffset.y == 0 && rc.isHidden,
          "ending lets the content back")

    let short = Finger(window, 100, 20, at: 9600)
    short.move(100, 40, at: 9600.1)
    short.move(100, 80, at: 9600.3)
    short.up(at: 9600.6)
    UIApplication.shared._compatAdvanceTime(to: 9603)
    check(!rc.isRefreshing && hits.count == 0 && scroll.contentOffset.y == 0, "a short pull does not refresh")

    let pull = Finger(window, 100, 20, at: 9610)
    pull.move(100, 100, at: 9610.1)
    pull.move(100, 580, at: 9610.5)
    check(!rc.isHidden && scroll.contentOffset.y < -60, "pulled far, the control shows")
    pull.up(at: 9611)
    check(rc.isRefreshing && hits.count == 1, "letting go starts refreshing and sends value changed")
    UIApplication.shared._compatAdvanceTime(to: 9614)
    check(scroll.contentOffset.y == -60, "the content rests below the control: \(scroll.contentOffset)")
    rc.endRefreshing()
    check(scroll.contentOffset.y == 0, "and returns when it ends")
    window.isHidden = true
}
