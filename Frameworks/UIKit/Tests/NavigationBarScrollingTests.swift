import Foundation
import UIKit

// Large titles, the search bar in a navigation bar and the search it starts. The heights, the insets and the order
// of the calls are those of the system's UIKit in a window on Mac Catalyst 27.0, "(system)"; the window there has a
// title bar over the content, which its safe area leaves out, and the tests' window has none.

/// A controller with a tall scroll view as its view, or as a subview of it.
private final class Scroller: UIViewController {
    let scroll = UIScrollView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    var nestedAt: Int?
    init(_ title: String, nestedAt: Int? = nil) {
        super.init(nibName: nil, bundle: nil)
        self.title = title
        self.nestedAt = nestedAt
    }
    required init?(coder: NSCoder) { nil }
    override func loadView() {
        scroll.contentSize = CGSize(width: 100, height: 3000)
        scroll.contentInsetAdjustmentBehavior = .always
        guard let nestedAt else { view = scroll; return }
        view = UIView(frame: CGRect(x: 0, y: 0, width: 800, height: 600))
        for _ in 0..<nestedAt { view.addSubview(UIView(frame: .zero)) }
        scroll.frame = view.bounds
        scroll.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(scroll)
    }
}

private func show(_ controller: UIViewController, width: CGFloat = 1000, prefersLarge: Bool = true) -> (UIWindow, UINavigationController) {
    let nav = UINavigationController(rootViewController: controller)
    nav.navigationBar.prefersLargeTitles = prefersLarge
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: width, height: 700))
    window.rootViewController = nav
    window.makeKeyAndVisible()
    finishChanges()
    return (window, nav)
}

@MainActor func runNavigationBarScrollingTests() {
    runLargeTitleTests()
    runLargeTitleItemTests()
    runNavigationContentTests()
    runNavigationSearchBarTests()
    runNavigationBarViewTests()
    runLateScrollViewTests()
}

/// Gives its scroll view a frame as it lays out, as programs without constraints do.
private final class Framer: UIViewController {
    let scroll = UIScrollView()
    var sees: [CGFloat] = []
    override func viewDidLoad() {
        super.viewDidLoad()
        scroll.contentSize = CGSize(width: 10, height: 3000)
        view.addSubview(scroll)
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        scroll.frame = view.bounds
        sees.append(scroll.adjustedContentInset.top)
    }
}

private final class SafeView: UIView {
    var told: [CGFloat] = []
    override func safeAreaInsetsDidChange() { super.safeAreaInsetsDidChange(); told.append(safeAreaInsets.top) }
}

@MainActor private func runLateScrollViewTests() {
    let root = Framer(), pushed = Framer()
    let (window, nav) = show(root, prefersLarge: false)
    check(root.scroll.adjustedContentInset.top == 54 && root.scroll.contentOffset.y == -54 && root.sees.last == 54,
          "a scroll view framed as its controller lays out starts under the bar (system): \(root.scroll.adjustedContentInset.top) \(root.scroll.contentOffset.y)")
    nav.pushViewController(pushed, animated: false)
    window.layoutIfNeeded()
    check(pushed.scroll.adjustedContentInset.top == 54 && pushed.scroll.contentOffset.y == -54, "as does that of a pushed one (system)")
    let plain = UIViewController(), late = UIScrollView()
    nav.setViewControllers([plain], animated: false)
    window.layoutIfNeeded()
    late.contentSize = CGSize(width: 10, height: 3000)
    plain.view.addSubview(late)
    late.frame = plain.view.bounds
    check(late.adjustedContentInset.top == 54 && late.contentOffset.y == -54, "and one added on screen, at once (system)")
    let safe = SafeView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    plain.view.addSubview(safe)
    check(safe.told == [54], "a view hears of its safe area as it is added (system): \(safe.told)")
    safe.frame.origin.y = 20
    check(safe.told == [54, 34], "as it is moved (system): \(safe.told)")
    safe.center.y += 5
    check(safe.told == [54, 34, 29], "by its center too (system): \(safe.told)")
    safe.frame.origin.x += 5
    check(safe.told.count == 3, "and not when it stays the same")
    safe.autoresizingMask = [.flexibleTopMargin]
    window.frame.size.height = 720
    check(safe.told == [54, 34, 29, 9], "once when its superview's size moves it: \(safe.told)")
    window.isHidden = true
}

@MainActor private func runLargeTitleTests() {
    let page = Scroller("Large")
    let (window, nav) = show(page)
    let bar = nav.navigationBar, scroll = page.scroll
    check(bar.frame == CGRect(x: 0, y: 0, width: 1000, height: 106), "a large title adds 52 points to the bar (system): \(bar.frame)")
    check(bar.sizeThatFits(CGSize(width: 1000, height: 0)).height == 106, "which is the height it asks for in its controller (system)")
    check(scroll.frame == window.bounds && scroll.adjustedContentInset.top == 106 && scroll.contentOffset.y == -106,
          "the content is behind the bar, inset by it and at its top (system): \(scroll.adjustedContentInset.top) \(scroll.contentOffset.y)")

    scroll.contentOffset.y = -55
    check(bar.frame.height == 106, "the title stays until the content passes under the row (system)")
    scroll.contentOffset.y = -54
    check(bar.frame.height == 54 && scroll.adjustedContentInset.top == 54, "then the bar collapses (system)")
    scroll.contentOffset.y = 500
    check(bar.frame.height == 54, "and stays so")
    scroll.contentOffset.y = -200
    check(bar.frame.height == 106 && scroll.adjustedContentInset.top == 106, "it opens again as the content comes back (system)")

    // The appearance at the scroll edge.
    let edge = UINavigationBarAppearance(), standard = UINavigationBarAppearance()
    edge.backgroundColor = .red
    standard.backgroundColor = .blue
    bar.scrollEdgeAppearance = edge
    bar.standardAppearance = standard
    func background() -> [Int] {
        let image = UIGraphicsImageRenderer(size: bar.bounds.size).image { _ in bar.draw(bar.bounds) }
        return pixel(image, 500 * Int(image.scale), 20 * Int(image.scale))
    }
    let top = background()
    scroll.contentOffset.y = 400
    let scrolled = background()
    check(top[0] > 200 && top[2] < 100 && scrolled[2] > 200 && scrolled[0] < 100, "the scroll edge's look shows while the content is at its top: \(top) \(scrolled)")

    // A drag let go between the two states ends in one.
    func drag(_ distance: CGFloat, at start: TimeInterval) -> CGFloat {
        scroll.contentOffset.y = -106
        let finger = Finger(window, 500, 400, at: start)
        finger.move(500, 390, at: start + 0.1)
        finger.move(500, 400 - distance, at: start + 0.5)
        finger.move(500, 400 - distance, at: start + 1)
        finger.up(at: start + 1.5)
        UIApplication.shared._compatAdvanceTime(to: start + 5)
        return scroll.contentOffset.y
    }
    let near = drag(20, at: 900_000), far = drag(50, at: 900_100)
    check(near == -106, "content let go a little below the top goes back to it: \(near)")
    check(far == -54 && bar.frame.height == 54, "and further on it goes to where the title is gone: \(far)")
    scroll.contentOffset.y = -106

    bar.prefersLargeTitles = false
    check(bar.frame.height == 54, "a bar that does not prefer large titles has none (system)")
    bar.prefersLargeTitles = true
    window.isHidden = true
}

@MainActor private func runLargeTitleItemTests() {
    let root = Scroller("Root")
    let (window, nav) = show(root)
    let bar = nav.navigationBar
    func push(_ mode: UINavigationItem.LargeTitleDisplayMode) -> CGFloat {
        let next = Scroller("Next")
        next.navigationItem.largeTitleDisplayMode = mode
        nav.pushViewController(next, animated: false)
        window.layoutIfNeeded()
        return bar.frame.height
    }
    check(push(.automatic) == 106, "an automatic title is as the one before: large over a large one (system)")
    check(push(.never) == 54 && push(.automatic) == 54, "small when never large, and over such a one (system)")
    check(push(.always) == 106, "and large when always so (system)")
    if #available(iOS 17.0, macCatalyst 17.0, *) {
        check(push(.inline) == 54 && push(.automatic) == 106, "an inline title does not count for the next (system)")
    }
    nav.popToRootViewController(animated: false)
    window.layoutIfNeeded()
    check(bar.frame.height == 106, "back at the root it is large again (system)")

    root.navigationItem.prompt = "Prompt"
    check(bar.frame.height == 140, "a prompt adds 34 points (system)")
    root.navigationItem.prompt = nil
    bar.largeTitleTextAttributes = [.font: UIFont.systemFont(ofSize: 60)]
    check(bar.frame.height == 128, "a larger font makes room for itself (system): \(bar.frame.height)")
    bar.largeTitleTextAttributes = nil
    if #available(iOS 26.0, macCatalyst 26.0, *) {
        root.navigationItem.subtitle = "Subtitle"
        check(bar.frame.height == 126, "a subtitle adds 20 points under a large title (system)")
        root.navigationItem.subtitle = nil
    }

    // What is drawn: ink under the row for a large title and none in the row's middle.
    bar.standardAppearance.configureWithTransparentBackground()
    bar.scrollEdgeAppearance = nil
    func ink(_ area: CGRect) -> Int {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: bar.bounds.size, format: format).image { _ in bar.draw(bar.bounds) }
        var count = 0
        for y in Int(area.minY)..<Int(min(area.maxY, bar.bounds.maxY)) { for x in Int(area.minX)..<Int(area.maxX) where pixel(image, x, y)[3] > 100 { count += 1 } }
        return count
    }
    bar.largeTitleTextAttributes = [.foregroundColor: UIColor.red]
    check(ink(CGRect(x: 15, y: 54, width: 100, height: 52)) > 50, "the large title is drawn under the row")
    check(ink(CGRect(x: 400, y: 0, width: 200, height: 54)) == 0, "and not in it")
    root.scroll.contentOffset.y = 300
    check(ink(CGRect(x: 400, y: 0, width: 200, height: 54)) > 20, "until it collapses")
    window.isHidden = true
}

@MainActor private func runNavigationContentTests() {
    let first = Scroller("First", nestedAt: 0)
    let (window, nav) = show(first)
    first.scroll.contentOffset.y = 200
    check(nav.navigationBar.frame.height == 54, "a scroll view that is the first subview moves the title (system)")
    let second = Scroller("Second", nestedAt: 1)
    nav.setViewControllers([second], animated: false)
    window.layoutIfNeeded()
    second.scroll.contentOffset.y = 200
    check(nav.navigationBar.frame.height == 106, "one after another view is not found (system)")
    second.setContentScrollView(second.scroll, for: .top)
    second.scroll.contentOffset.y = 210
    window.setNeedsLayout()
    nav.view.setNeedsLayout()
    window.layoutIfNeeded()
    check(nav.navigationBar.frame.height == 54, "unless the program names it")

    let plain = UIViewController()
    nav.setViewControllers([plain], animated: false)
    window.layoutIfNeeded()
    check(nav.navigationBar.frame.height == 106, "over content that does not scroll the title is large (system)")
    check(plain.view.frame == window.bounds && plain.view.safeAreaInsets.top == 106, "whose safe area is under the bar (system): \(plain.view.safeAreaInsets)")
    nav.isToolbarHidden = false
    check(plain.view.safeAreaInsets.bottom == nav.toolbar.frame.height, "and over the toolbar")
    nav.isToolbarHidden = true
    nav.setNavigationBarHidden(true, animated: false)
    check(plain.view.safeAreaInsets == .zero, "with the bars hidden it is the whole view (system)")
    nav.setNavigationBarHidden(false, animated: false)
    plain.edgesForExtendedLayout = []
    nav.view.setNeedsLayout()
    window.layoutIfNeeded()
    check(plain.view.frame == CGRect(x: 0, y: 106, width: 1000, height: 594) && plain.view.safeAreaInsets.top == 0,
          "content that extends under no edge is placed below the bar (system): \(plain.view.frame)")
    plain.edgesForExtendedLayout = .all
    nav.navigationBar.isTranslucent = false
    nav.view.setNeedsLayout()
    window.layoutIfNeeded()
    check(plain.view.frame.minY == 106, "as it is under an opaque bar (system)")
    plain.extendedLayoutIncludesOpaqueBars = true
    nav.view.setNeedsLayout()
    window.layoutIfNeeded()
    check(plain.view.frame.minY == 0 && plain.view.safeAreaInsets.top == 106, "unless it extends under those too (system)")
    window.isHidden = true
}

@MainActor private func runNavigationSearchBarTests() {
    let page = Scroller("Search")
    let search = UISearchController(searchResultsController: nil)
    page.navigationItem.searchController = search
    page.navigationItem.preferredSearchBarPlacement = .stacked
    page.navigationItem.hidesSearchBarWhenScrolling = false
    let (window, nav) = show(page)
    let bar = nav.navigationBar
    func place() -> CGRect { search.searchBar.convert(search.searchBar.bounds, to: bar) }
    window.layoutIfNeeded()
    check(bar.frame.height == 160 && place() == CGRect(x: 0, y: 106, width: 1000, height: 54), "a stacked search bar is under the large title (system): \(bar.frame) \(place())")
    check(page.navigationItem.searchBarPlacement == .stacked && search.searchBarPlacement == .stacked, "both say so (system)")
    page.scroll.contentOffset.y = 300
    window.layoutIfNeeded()
    check(bar.frame.height == 108 && place().minY == 54, "it stays when the title collapses (system)")

    page.navigationItem.hidesSearchBarWhenScrolling = true
    check(bar.frame.height == 54, "one that scrolling hides is gone in the middle of the content (system)")
    page.scroll.contentOffset.y = -126
    check(bar.frame.height == 126, "and comes with the content pulled down (system): \(bar.frame.height)")
    page.scroll.contentOffset.y = -300
    check(bar.frame.height == 160, "up to its height (system)")
    page.navigationItem.searchController = nil
    window.layoutIfNeeded()
    check(search.searchBar.window == nil && bar.frame.height == 106, "an item without a search controller has no search bar")

    page.navigationItem.searchController = search
    page.navigationItem.preferredSearchBarPlacement = .automatic
    window.layoutIfNeeded()
    check(bar.frame.height == 106 && place() == CGRect(x: 750, y: 5, width: 240, height: 44), "in a wide bar it goes in the row (system): \(place())")
    check(page.navigationItem.searchBarPlacement.rawValue == 1, "which is the integrated placement (system)")
    window.isHidden = true

    let narrowPage = Scroller("Narrow")
    let narrowSearch = UISearchController(searchResultsController: nil)
    narrowPage.navigationItem.searchController = narrowSearch
    let (narrow, narrowNav) = show(narrowPage, width: 400)
    check(narrowPage.navigationItem.searchBarPlacement == .stacked && narrowNav.navigationBar.frame.height == 106, "in a narrow one it is under the title")
    narrow.isHidden = true
}

@MainActor private func runNavigationBarViewTests() {
    let page = UIViewController()
    let (window, nav) = show(page, prefersLarge: false)
    let title = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 30)), button = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 20))
    page.navigationItem.titleView = title
    page.navigationItem.leftBarButtonItem = UIBarButtonItem(customView: button)
    window.layoutIfNeeded()
    check(title.superview === nav.navigationBar && title.frame.size == CGSize(width: 100, height: 30) && title.center.y == 27, "a title view is in the middle of the row: \(title.frame)")
    check(button.superview === nav.navigationBar && button.frame.minX < 60, "a custom view is at the item's place: \(button.frame)")
    nav.navigationBar.prefersLargeTitles = true
    window.layoutIfNeeded()
    check(nav.navigationBar.frame.height == 106 && title.window === window && title.center.y == 27, "over a large title as well (system): \(title.frame)")
    nav.navigationBar.prefersLargeTitles = false
    page.navigationItem.titleView = nil
    page.navigationItem.leftBarButtonItem = nil
    window.layoutIfNeeded()
    check(title.superview == nil && button.superview == nil, "and both leave with the item's")

    // Touches of what the bars draw.
    var done: [String] = []
    func item(_ name: String) -> UIBarButtonItem { UIBarButtonItem(title: name, image: nil, primaryAction: UIAction(title: name) { _ in done.append(name) }, menu: nil) }
    func tap(_ x: CGFloat, _ y: CGFloat, at time: TimeInterval) { Finger(window, x, y, at: time).up(at: time + 0.05) }
    page.navigationItem.rightBarButtonItem = item("Right button")
    window.layoutIfNeeded()
    tap(960, 27, at: 910_000)
    check(done == ["Right button"], "a touch on a button of the navigation bar does its action: \(done)")
    tap(500, 27, at: 910_001)
    check(done.count == 1, "one beside it does nothing")
    let own = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 20))
    page.toolbarItems = [item("Tool button"), UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil), UIBarButtonItem(customView: own)]
    nav.isToolbarHidden = false
    window.layoutIfNeeded()
    tap(30, 680, at: 910_002)
    check(done.last == "Tool button", "nor is a toolbar's button deaf: \(done)")
    check(own.superview === nav.toolbar && own.frame.maxX > 900, "a toolbar shows its items' own views: \(own.frame)")
    let next = UIViewController()
    nav.pushViewController(next, animated: false)
    window.layoutIfNeeded()
    tap(25, 27, at: 910_003)
    check(nav.topViewController === page, "the back button goes back")
    window.isHidden = true

    let tabs = UITabBarController()
    tabs.viewControllers = [UIViewController(), UIViewController()]
    let tabWindow = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 700))
    tabWindow.rootViewController = tabs
    tabWindow.makeKeyAndVisible()
    tabWindow.layoutIfNeeded()
    Finger(tabWindow, 300, 680, at: 910_010).up(at: 910_010.05)
    check(tabs.selectedIndex == 1, "and a touch on a tab selects it")
    tabWindow.isHidden = true
}

// MARK: - The search presentation

private final class SearchLog: NSObject, UISearchControllerDelegate, UISearchResultsUpdating {
    var log: [String] = []
    func willPresentSearchController(_ searchController: UISearchController) { log.append("willPresent \(searchController.isActive)") }
    func didPresentSearchController(_ searchController: UISearchController) { log.append("didPresent") }
    func willDismissSearchController(_ searchController: UISearchController) { log.append("willDismiss \(searchController.isActive)") }
    func didDismissSearchController(_ searchController: UISearchController) { log.append("didDismiss") }
    func updateSearchResults(for searchController: UISearchController) { log.append("update \(searchController.searchBar.text ?? "nil")") }
    func take() -> [String] { defer { log = [] }; return log }
}

@MainActor func runSearchPresentationTests() {
    let found = page("Results"), content = Scroller("Content"), log = SearchLog()
    let search = UISearchController(searchResultsController: found)
    search.delegate = log
    search.searchResultsUpdater = log
    content.navigationItem.searchController = search
    content.navigationItem.preferredSearchBarPlacement = .stacked
    let (window, nav) = show(content)
    window.layoutIfNeeded()

    search.isActive = true
    finishChanges(0.5)
    check(log.take() == ["willPresent false", "update ", "didPresent"], "a search starts (system)")
    check(content.presentedViewController === search && search.presentingViewController === content, "the item's controller presents it (system)")
    check(search.view.window === window && search.view.frame == window.bounds && search.view.safeAreaInsets.top == nav.navigationBar.frame.height,
          "over the content, its safe area under the bar (system): \(search.view.safeAreaInsets)")
    check(found.parent === search && found.log.contains("didAppear") && found.view.isHidden, "the results are its child, out of sight (system): \(found.log)")
    check(nav.navigationBar.frame.height == 160, "the search bar shows during the search: \(nav.navigationBar.frame.height)")
    search.searchBar.text = "a"
    check(!found.view.isHidden && search.showsSearchResultsController && log.take() == ["update a"], "text shows them (system)")
    search.searchBar.text = ""
    check(found.view.isHidden && !search.showsSearchResultsController, "and no text hides them (system)")
    search.showsSearchResultsController = true
    check(!found.view.isHidden, "the program shows them itself")
    search.searchBar.text = "b"
    search.searchBar.text = ""
    check(!found.view.isHidden && search.showsSearchResultsController, "and then they stay without text (system)")
    _ = log.take()

    search.isActive = false
    finishChanges(0.5)
    check(log.take() == ["willDismiss false", "update ", "didDismiss"], "a search ends (system)")
    check(content.presentedViewController == nil && search.viewIfLoaded?.window == nil && found.parent == nil, "with nothing left of it")
    check(nav.navigationBar.frame.height == 106, "nor of the search bar scrolling hides")

    search.hidesNavigationBarDuringPresentation = true
    search.isActive = true
    finishChanges(0.5)
    check(nav.navigationBar.frame.height == 54 && !nav.isNavigationBarHidden, "a search may leave only the search bar of the bar (system)")
    window.layoutIfNeeded()
    check(search.searchBar.convert(search.searchBar.bounds, to: nav.navigationBar).minY == 0, "at its top (system)")
    _ = log.take()
    content.dismiss(animated: false, completion: nil)
    finishChanges(0.5)
    check(!search.isActive && log.take() == ["willDismiss false", "update ", "didDismiss"], "dismissing it by its presenter ends the search")
    check(nav.navigationBar.frame.height == 106, "and the bar is whole again")

    search.obscuresBackgroundDuringPresentation = true
    search.isActive = true
    finishChanges(0.5)
    let point = CGPoint(x: 500, y: 400)
    check(window.hitTest(point, with: nil) === search.view, "a search that obscures the content takes its touches")
    search.obscuresBackgroundDuringPresentation = false
    check(window.hitTest(point, with: nil) === content.scroll, "and else they go to the content")
    search.isActive = false
    finishChanges(0.5)
    window.isHidden = true
}

private final class SuggestionLog: NSObject, UISearchResultsUpdating {
    var chosen: [String] = []
    func updateSearchResults(for searchController: UISearchController) {}
    func updateSearchResults(for searchController: UISearchController, selecting searchSuggestion: any UISearchSuggestion) {
        chosen.append(searchSuggestion.localizedSuggestion ?? "-")
    }
}

/// The suggestions of a search, as documented: a list under the search bar, whose choice the updater hears.
@MainActor func runSearchSuggestionTests() {
    let content = Scroller("Content"), log = SuggestionLog(), search = UISearchController(searchResultsController: page("Results"))
    search.searchResultsUpdater = log
    content.navigationItem.searchController = search
    content.navigationItem.preferredSearchBarPlacement = .stacked
    let (window, nav) = show(content)
    window.layoutIfNeeded()
    defer { window.isHidden = true }
    func lists() -> [UITableView] { search.viewIfLoaded?.subviews.compactMap { $0 as? UITableView } ?? [] }
    search.searchSuggestions = [UISearchSuggestionItem(localizedSuggestion: "One"), UISearchSuggestionItem(localizedSuggestion: "Two")]
    check(lists().isEmpty, "suggestions wait for the search")
    search.isActive = true
    finishChanges()
    check(search.view.layer.animation(forKey: "opacity") != nil && search.view.alpha == 1, "what a search shows fades in")
    window.layoutIfNeeded()
    guard let list = lists().first else { return check(false, "a search shows its suggestions") }
    let first = list.cellForRow(at: [0, 0])
    check((first?.contentConfiguration as? UIListContentConfiguration)?.text == "One" && list.numberOfRows(inSection: 0) == 2, "a search shows its suggestions")
    check((first?.convert(first?.bounds ?? .zero, to: nil).minY ?? 0) >= nav.navigationBar.frame.maxY, "under the bar")
    if let second = list.cellForRow(at: [0, 1]) {
        let point = second.convert(CGPoint(x: 50, y: 10), to: nil)
        Finger(window, point.x, point.y, at: 120_000).up(at: 120_000.1)
    }
    check(log.chosen == ["Two"], "a tap on one tells the updater: \(log.chosen)")
    search.searchSuggestions = [UISearchSuggestionItem(localizedSuggestion: "Three")]
    check(lists().first === list && list.numberOfRows(inSection: 0) == 1, "they can change")
    search.searchSuggestions = nil
    check(lists().isEmpty, "and go")
    search.searchSuggestions = [UISearchSuggestionItem(localizedSuggestion: "Four")]
    if search.searchBarPlacement == .stacked {
        search.ignoresSearchSuggestionsForSearchBarPlacementStacked = true
        check(lists().isEmpty, "a stacked search bar can do without")
        search.ignoresSearchSuggestionsForSearchBarPlacementStacked = false
    }
    check(lists().count == 1, "they are back")
    search.isActive = false
    finishChanges(0.5)
    check(lists().isEmpty, "they go with the search")
}
