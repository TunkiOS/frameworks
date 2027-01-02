import Foundation
import UIKit

// Small programs as they are usually written, each step of which is compared with what the system did on Mac Catalyst
// 27.0: every call that the controllers, the delegates and the completions get, in order, and what the containers
// answer after it.

/// A step of a program, with no more than one pass of the run loop after it unless it waits: what it is, what it has the program hear, and how things are then.
@MainActor func step(_ name: String, _ heard: String, _ then: String, wait: TimeInterval = 0.1, line: Int = #line, _ state: () -> String, _ change: () -> Void) {
    change()
    let now = heardCalls()
    finishChanges(wait)
    let later = heardCalls(), calls = now + " / " + later, state = state()
    check(calls == heard, "\(name) (system): \(calls)", line: line)
    check(state == then, "after \(name) (system): \(state)", line: line)
}

@MainActor func named(_ controller: UIViewController?) -> String {
    guard let controller else { return "-" }
    return (controller as? HeardPage)?.name ?? controller.title ?? "?"
}
@MainActor func titles(_ controllers: [UIViewController]?) -> String { (controllers ?? []).map { named($0) }.joined(separator: ",") }

@MainActor private final class Hearing: NSObject, UITabBarControllerDelegate, UISearchControllerDelegate, UISearchResultsUpdating, UINavigationControllerDelegate,
    UISplitViewControllerDelegate, UIPageViewControllerDataSource, UIPageViewControllerDelegate, UIAdaptivePresentationControllerDelegate,
    UISheetPresentationControllerDelegate, UIPopoverPresentationControllerDelegate {
    var pages: [UIViewController] = []
    func tabBarController(_ tabs: UITabBarController, didSelect controller: UIViewController) { hear("tab(\(named(controller)))") }
    func willPresentSearchController(_ search: UISearchController) { hear("search+") }
    func didPresentSearchController(_ search: UISearchController) { hear("search") }
    func willDismissSearchController(_ search: UISearchController) { hear("search-") }
    func didDismissSearchController(_ search: UISearchController) { hear("searched") }
    // The system says it three times over as a search ends, and this once.
    func updateSearchResults(for search: UISearchController) { if search.isActive { hear("find(\(search.searchBar.text ?? ""))") } }
    func navigationController(_ nav: UINavigationController, willShow controller: UIViewController, animated: Bool) { hear("will(\(named(controller)))\(animated ? 1 : 0)") }
    func navigationController(_ nav: UINavigationController, didShow controller: UIViewController, animated: Bool) { hear("did(\(named(controller)))\(animated ? 1 : 0)") }
    func splitViewController(_ split: UISplitViewController, topColumnForCollapsingToProposedTopColumn column: UISplitViewController.Column) -> UISplitViewController.Column { hear("top\(column.rawValue)"); return column }
    func splitViewController(_ split: UISplitViewController, displayModeForExpandingToProposedDisplayMode mode: UISplitViewController.DisplayMode) -> UISplitViewController.DisplayMode { hear("mode\(mode.rawValue)"); return mode }
    func splitViewControllerDidCollapse(_ split: UISplitViewController) { hear("collapsed") }
    func splitViewControllerDidExpand(_ split: UISplitViewController) { hear("expanded") }
    private func beside(_ controller: UIViewController, _ by: Int) -> UIViewController? {
        pages.firstIndex { $0 === controller }.flatMap { pages.indices.contains($0 + by) ? pages[$0 + by] : nil }
    }
    func pageViewController(_ pages: UIPageViewController, viewControllerBefore controller: UIViewController) -> UIViewController? { beside(controller, -1) }
    func pageViewController(_ pages: UIPageViewController, viewControllerAfter controller: UIViewController) -> UIViewController? { beside(controller, 1) }
    func pageViewController(_ pages: UIPageViewController, didFinishAnimating finished: Bool, previousViewControllers: [UIViewController], transitionCompleted: Bool) { hear("turned") }
    func presentationControllerShouldDismiss(_ presentation: UIPresentationController) -> Bool { hear("may"); return true }
    func presentationControllerWillDismiss(_ presentation: UIPresentationController) { hear("leaves") }
    func presentationControllerDidDismiss(_ presentation: UIPresentationController) { hear("left") }
    func presentationController(_ presentation: UIPresentationController, willPresentWithAdaptiveStyle style: UIModalPresentationStyle, transitionCoordinator: (any UIViewControllerTransitionCoordinator)?) { hear("comes\(style.rawValue)") }
    func prepareForPopoverPresentation(_ popover: UIPopoverPresentationController) { hear("points") }
    func sheetPresentationControllerDidChangeSelectedDetentIdentifier(_ sheet: UISheetPresentationController) { hear("detent") }
}

@MainActor func runContainerProgramTests() {
    tabProgram()
    splitProgram()
    onboardingProgram()
    sheetProgram()
    containerProgram()
    customPresentationProgram()
    storyboardProgram()
}

/// An application of two tabs with a stack each, whose lists have large titles and a search.
@MainActor private func tabProgram() {
    let hears = Hearing(), list = HeardPage("List"), detail = HeardPage("Detail"), more = HeardPage("More"), settings = HeardPage("Settings"), window = heardWindow(HeardPage("Start"))
    defer { window.isHidden = true; _ = heardCalls() }
    let first = UINavigationController(rootViewController: list), second = UINavigationController(rootViewController: settings), tabs = UITabBarController()
    (first.title, second.title) = ("First", "Second")
    (first.delegate, second.delegate, tabs.delegate) = (hears, hears, hears)
    first.navigationBar.prefersLargeTitles = true
    let search = UISearchController(searchResultsController: nil)
    (search.delegate, search.searchResultsUpdater, list.definesPresentationContext) = (hears, hears, true)
    list.navigationItem.searchController = search
    detail.navigationItem.largeTitleDisplayMode = .never
    detail.hidesBottomBarWhenPushed = true
    tabs.viewControllers = [first, second]
    func state() -> String {
        "\(tabs.selectedIndex) \(titles(first.viewControllers)) \(named(first.visibleViewController)) \(titles(second.viewControllers)) bar \(first.navigationBar.items?.count ?? 0) \(search.isActive ? "searching" : "")\(list.presentedViewController === search ? "+" : "")"
    }
    step("the start", "List.wM+ Settings.wM+ Start.wD0 / List.load List.wA0M will(List)0 did(List)0 List.iA0M Start.dD0 List.dA0M List.dM+", "0 List List Settings bar 1 ", state) { window.rootViewController = tabs }
    step("a detail", "Detail.wM+ / Detail.load List.wD1 Detail.wA1M will(Detail)1 Detail.iA1M List.dD1 Detail.dA1M Detail.dM+ did(Detail)1", "0 List,Detail Detail Settings bar 2 ", wait: 0.7, state) { first.pushViewController(detail, animated: true) }
    step("the other tab", "Detail.wD0 Settings.load Settings.wA0M will(Settings)0 did(Settings)0 Settings.iA0M / Detail.dD0 Settings.dA0M Settings.dM+ did(Settings)0", "1 List,Detail Detail Settings bar 2 ", state) { tabs.selectedIndex = 1 }
    step("a push there", "More.wM+ / More.load Settings.wD1 More.wA1M will(More)1 More.iA1M Settings.dD1 More.dA1M More.dM+ did(More)1", "1 List,Detail Detail Settings,More bar 2 ", wait: 0.7, state) { second.pushViewController(more, animated: true) }
    step("a pop in the tab that does not show", "Detail.wM- Detail.dM- / ", "1 List List Settings,More bar 1 ", state) { first.popViewController(animated: true) }
    step("back to the first tab", "More.wD0 / List.wA0 will(List)0 List.iA0 did(List)0 More.dD0 List.dA0 List.dM+ did(List)0", "0 List List Settings,More bar 1 ", state) { tabs.selectedViewController = first }
    step("a search", "search+ find() / search", "0 List List Settings,More bar 1 searching+", state) { search.isActive = true }
    step("its text", "find(a) / ", "0 List List Settings,More bar 1 searching+", state) { search.searchBar.text = "a" }
    step("a result", "Detail.wM+ / List.wD1 Detail.wA1M will(Detail)1 Detail.iA1M List.dD1 Detail.dA1M Detail.dM+ did(Detail)1", "0 List,Detail Detail Settings,More bar 2 searching+", wait: 0.7, state) { first.pushViewController(detail, animated: true) }
    step("back to the search", "Detail.wM- / Detail.wD1M List.wA1 will(List)1 List.iA1 Detail.dD1M Detail.dM- List.dA1 did(List)1", "0 List List Settings,More bar 1 searching+", wait: 0.7, state) { first.popViewController(animated: true) }
    step("the end of the search", "search- / searched", "0 List List Settings,More bar 1 ", wait: 0.7, state) { search.isActive = false }
    step("a link into the other tab", "More.wM- More.dM- List.wD0 More.wM+ / More.wA0M will(More)0 More.iA0M did(More)0 List.dD0 More.dA0M More.dM+ did(More)0", "1 List List Settings,More bar 1 ", state) {
        second.popToRootViewController(animated: false)
        tabs.selectedIndex = 1
        second.pushViewController(more, animated: false)
    }
    step("three tabs", "New.wM+ New.dM+ / ", "2 List List Settings,More bar 1 ", state) { tabs.setViewControllers([first, HeardPage("New"), second], animated: false) }
}

/// A list and its detail, in a window that becomes narrow and wide again.
@MainActor private func splitProgram() {
    let hears = Hearing(), list = HeardPage("List"), detail = HeardPage("Detail"), other = HeardPage("Other"), window = heardWindow(HeardPage("Start"), width: 1000, height: 700)
    defer { window.isHidden = true; _ = heardCalls() }
    let split = UISplitViewController(style: .doubleColumn)
    split.delegate = hears
    split.preferredDisplayMode = .oneBesideSecondary
    split.setViewController(list, for: .primary)
    split.setViewController(detail, for: .secondary)
    func state() -> String {
        "\(split.isCollapsed ? "narrow" : "wide") \(split.displayMode.rawValue) \(list.view.window != nil ? "L" : "")\(detail.view.window != nil ? "D" : "")\(other.viewIfLoaded?.window != nil ? "O" : "") \(named(split.viewController(for: .secondary)))"
    }
    window.traitOverrides.horizontalSizeClass = .regular
    // In a container of the program: as the window's root the system's fails on the Mac when it is narrow.
    let holder = HeardPage("Holder")
    step("the start", "Holder.load Start.wD0 Holder.wA0 List.load / Holder.iA0 List.wM+ Detail.wM+ Detail.load List.wA0M Detail.wA0M List.iA0M Detail.iA0M Start.dD0 Holder.dA0 List.dA0M List.dM+ Detail.dA0M Detail.dM+", "wide 2 LD Detail", state) {
        holder.addChild(split)
        split.view.frame = holder.view.bounds
        split.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        holder.view.addSubview(split.view)
        split.didMove(toParent: holder)
        window.rootViewController = holder
    }
    step("another detail", "Detail.wM- Detail.wD0M Detail.dD0M Detail.dM- Other.wM+ Other.load Other.wA0M Other.iA0M Other.dA0M Other.dM+ / ", "wide 2 LO Other", state) { split.setViewController(other, for: .secondary) }
    step("a narrow window", " / top2 List.wD0 List.dD0 collapsed", "narrow 2 O Other", state) { window.frame.size.width = 390; window.traitOverrides.horizontalSizeClass = .compact }
    step("the list", " / Other.wD1 List.wA1 List.iA1 Other.dD1 List.dA1", "narrow 2 L Other", wait: 0.7, state) { split.show(.primary) }
    step("a detail", "Other.wM- Other.dM- Detail.wM+ / List.wD1 Detail.wA1M Detail.iA0M List.dD1 Detail.dA1M Detail.dM+", "narrow 2 D Detail", wait: 0.7, state) { split.showDetailViewController(detail, sender: nil) }
    step("a wide window", " / mode2 List.wA0 List.iA0 List.dA0 expanded", "wide 2 LD Detail", state) { window.frame.size.width = 1000; window.traitOverrides.horizontalSizeClass = .regular }
}

/// Pages that introduce an application, over all of it.
@MainActor private func onboardingProgram() {
    let hears = Hearing(), home = HeardPage("Home"), window = heardWindow(home), pages = ["1", "2", "3"].map { HeardPage($0) }
    defer { window.isHidden = true; _ = heardCalls() }
    hears.pages = pages
    let guide = UIPageViewController(transitionStyle: .scroll, navigationOrientation: .horizontal)
    (guide.dataSource, guide.delegate, guide.modalPresentationStyle, guide.title) = (hears, hears, .fullScreen, "Guide")
    func state() -> String { "\(named(home.presentedViewController)) \(titles(guide.viewControllers)) of \(titles(guide.children)) \(pages.filter { $0.viewIfLoaded?.window != nil }.map(\.name).joined())\(home.view.window != nil ? " home" : "")" }
    step("the first page", "1.wM+ 1.dM+ 1.load / ", "- 1 of 1  home", state) { guide.setViewControllers([pages[0]], direction: .forward, animated: false) { _ in hear("set") } }
    // On the system the page hears at the call that it will move, and its appearance then says that it does.
    step("the pages over all", " / Home.wD1 1.wA1 1.iA1 1.dA1 Home.dD1 shown", "Guide 1 of 1 1", wait: 0.7, state) { home.present(guide, animated: true) { hear("shown") } }
    step("the next page", "1.wM- 2.wM+ 2.dM+ 2.load / 2.wA1 1.wD1M 2.iA1 2.dA1 1.dD1M set1 1.wM- 1.dM-", "Guide 2 of 2 2", wait: 0.7, state) { guide.setViewControllers([pages[1]], direction: .forward, animated: true) { hear("set\($0 ? 1 : 0)") } }
    step("the last page", "2.wM- 3.wM+ 3.dM+ 3.load / 3.wA1 2.wD1M 3.iA1 3.dA1 2.dD1M set1 2.wM- 2.dM-", "Guide 3 of 3 3", wait: 0.7, state) { guide.setViewControllers([pages[2]], direction: .forward, animated: true) { hear("set\($0 ? 1 : 0)") } }
    step("the first again", "3.wM- 1.wM+ 1.dM+ / 1.wA1 3.wD1M 1.iA1 1.dA1 3.dD1M set1 3.wM- 3.dM-", "Guide 1 of 1 1", wait: 0.7, state) { guide.setViewControllers([pages[0]], direction: .reverse, animated: true) { hear("set\($0 ? 1 : 0)") } }
    step("the end", " / 1.wD1 Home.wA1 Home.iA1 Home.dA1 1.dD1 gone", "- 1 of 1  home", wait: 0.7, state) { guide.dismiss(animated: true) { hear("gone") } }
}

/// A form in a sheet with detents, which shows an alert and a popover. On the Mac the system does not call the completion
/// of a sheet, and that of a popover late; here, as documented, they are called when the view is there.
@MainActor private func sheetProgram() {
    let hears = Hearing(), home = HeardPage("Home"), window = heardWindow(home, width: 1000, height: 900), form = HeardPage("Form"), choice = HeardPage("Choice", .popover)
    defer { window.isHidden = true; _ = heardCalls() }
    let nav = UINavigationController(rootViewController: form), sheet = nav.sheetPresentationController
    nav.title = "Nav"
    nav.modalPresentationStyle = .formSheet
    sheet?.detents = [.medium(), .large()]
    sheet?.delegate = hears
    _ = heardCalls()
    func state() -> String {
        "home>\(named(home.presentedViewController)) nav>\(nav.presentedViewController is UIAlertController ? "alert" : named(nav.presentedViewController)) \(sheet?.selectedDetentIdentifier?.rawValue.components(separatedBy: ".").last ?? "none") \(nav.isBeingPresented || nav.isBeingDismissed ? "moving" : "still")"
    }
    step("the sheet", "comes-1 / Form.load Form.wA0M Form.iA0M Form.dA0M Form.dM+", "home>Nav nav>- none still", wait: 0.6, state) { home.present(nav, animated: false) }
    step("the large detent", " / ", "home>Nav nav>- large still", wait: 0.6, state) { sheet?.animateChanges { sheet?.selectedDetentIdentifier = .large } }
    let alert = UIAlertController(title: "Sure?", message: nil, preferredStyle: .alert)
    alert.addAction(UIAlertAction(title: "Yes", style: .default))
    step("an alert", " / alert", "home>Nav nav>alert large still", wait: 0.6, state) { form.present(alert, animated: false) { hear("alert") } }
    step("without it", " / no alert", "home>Nav nav>- large still", wait: 0.6, state) { form.dismiss(animated: false) { hear("no alert") } }
    step("a popover", "Choice.load comes-1 / points Choice.wA0P Choice.iA0P Choice.dA0P", "home>Nav nav>Choice large still", wait: 0.6, state) {
        choice.popoverPresentationController?.sourceView = form.view
        choice.popoverPresentationController?.sourceRect = CGRect(x: 10, y: 100, width: 20, height: 20)
        choice.popoverPresentationController?.delegate = hears
        form.present(choice, animated: false)
    }
    step("without it again", " / Choice.wD0P Choice.dD0P no popover", "home>Nav nav>- large still", wait: 0.6, state) { form.dismiss(animated: false) { hear("no popover") } }
    step("the end", " / Form.wD0 Form.dD0 gone", "home>- nav>- large still", wait: 0.6, state) { home.dismiss(animated: false) { hear("gone") } }
}

/// A container of a program, which forwards the appearance itself.
@MainActor private final class Switcher: HeardPage {
    var shown: HeardPage?
    override var shouldAutomaticallyForwardAppearanceMethods: Bool { false }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); shown?.beginAppearanceTransition(true, animated: animated) }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); shown?.endAppearanceTransition() }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); shown?.beginAppearanceTransition(false, animated: animated) }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); shown?.endAppearanceTransition() }
    func show(_ page: HeardPage, animated: Bool) {
        let old = shown
        old?.willMove(toParent: nil)
        addChild(page)
        shown = page
        page.view.frame = view.bounds
        page.beginAppearanceTransition(true, animated: animated)
        old?.beginAppearanceTransition(false, animated: animated)
        view.addSubview(page.view)
        let end = {
            old?.view.removeFromSuperview()
            page.endAppearanceTransition()
            old?.endAppearanceTransition()
            old?.removeFromParent()
            page.didMove(toParent: self)
        }
        if animated { UIView.animate(withDuration: 0.2, animations: { page.view.alpha = 0.9 }, completion: { _ in end() }) } else { end() }
    }
}

@MainActor private func containerProgram() {
    let a = HeardPage("A"), b = HeardPage("B"), c = HeardPage("C"), switcher = Switcher("S"), window = heardWindow(HeardPage("Start"))
    defer { window.isHidden = true; _ = heardCalls() }
    func state() -> String { "\(titles(switcher.children)) \([a, b, c].filter { $0.viewIfLoaded?.window != nil }.map(\.name).joined())" }
    step("a child off screen", "A.wM+ A.load S.load A.wA0M A.iA0M A.dA0M A.dM+ / ", "A ", state) { switcher.show(a, animated: false) }
    step("the container", "Start.wD0 S.wA0 A.wA0 / S.iA0 A.iA0 Start.dD0 S.dA0 A.dA0", "A A", state) { window.rootViewController = switcher }
    step("another child", "A.wM- B.wM+ B.load B.wA1M A.wD1M / B.iA1M B.dA1M A.dD1M A.dM- B.dM+", "B B", wait: 0.5, state) { switcher.show(b, animated: true) }
    step("a sheet over it", "C.load / C.wA0P C.iA0P C.dA0P", "B BC", wait: 0.6, state) { b.present(c, animated: false) }
    step("without it", " / C.wD0P C.dD0P gone", "B B", wait: 0.6, state) { switcher.dismiss(animated: false) { hear("gone") } }
    // The container's own method, with the appearance forwarded by the system.
    let plain = HeardPage("P"), d = HeardPage("D"), e = HeardPage("E")
    func children() -> String { "\(titles(plain.children)) \([d, e].filter { $0.viewIfLoaded?.window != nil }.map(\.name).joined())" }
    step("a plain container", "D.wM+ P.load D.load D.dM+ S.wD0 B.wD0 P.wA0 D.wA0 / P.iA0 D.iA0 S.dD0 B.dD0 P.dA0 D.dA0", "D D", children) {
        plain.addChild(d)
        plain.view.addSubview(d.view)
        d.didMove(toParent: plain)
        window.rootViewController = plain
    }
    step("a transition between children", "D.wM- E.wM+ E.load D.wD1M E.wA1M animations / E.iA1M E.dA1M D.dD1M over1 D.dM- E.dM+", "E E", wait: 0.5, children) {
        d.willMove(toParent: nil)
        plain.addChild(e)
        plain.transition(from: d, to: e, duration: 0.2, options: .transitionCrossDissolve, animations: { hear("animations") }) { done in
            hear("over\(done ? 1 : 0)")
            d.removeFromParent()
            e.didMove(toParent: plain)
        }
    }
    step("one at once", "E.wM- D.wM+ E.wD0M D.wA0M D.iA0M / D.dA0M E.dD0M over1 E.dM- D.dM+", "D D", wait: 0.5, children) {
        e.willMove(toParent: nil)
        plain.addChild(d)
        plain.transition(from: e, to: d, duration: 0, options: [], animations: nil) { done in
            hear("over\(done ? 1 : 0)")
            e.removeFromParent()
            d.didMove(toParent: plain)
        }
    }
}

/// A panel with a presentation controller and an animator of the program, which a finger takes away.
@MainActor private final class Panel: NSObject, UIViewControllerTransitioningDelegate, UIViewControllerAnimatedTransitioning {
    final class Presentation: UIPresentationController {
        let dim = UIView()
        override var frameOfPresentedViewInContainerView: CGRect { CGRect(x: 0, y: 400, width: 390, height: 400) }
        override func presentationTransitionWillBegin() {
            super.presentationTransitionWillBegin()
            containerView?.addSubview(dim)
            let moves = presentedViewController.transitionCoordinator?.animate(alongsideTransition: { _ in hear("dims") }, completion: { hear("dimmed\($0.isCancelled ? 0 : 1)") })
            hear("begin\(moves == true ? 1 : 0)")
        }
        override func presentationTransitionDidEnd(_ completed: Bool) { super.presentationTransitionDidEnd(completed); hear("end\(completed ? 1 : 0)") }
        override func dismissalTransitionWillBegin() {
            super.dismissalTransitionWillBegin()
            let moves = presentedViewController.transitionCoordinator?.animate(alongsideTransition: { _ in hear("clears") }, completion: { hear("cleared\($0.isCancelled ? 0 : 1)") })
            hear("leave\(moves == true ? 1 : 0)")
        }
        override func dismissalTransitionDidEnd(_ completed: Bool) { super.dismissalTransitionDidEnd(completed); hear("left\(completed ? 1 : 0)") }
        override func containerViewWillLayoutSubviews() {
            super.containerViewWillLayoutSubviews()
            dim.frame = containerView?.bounds ?? .zero
            presentedView?.frame = frameOfPresentedViewInContainerView
        }
    }
    var interaction: UIPercentDrivenInteractiveTransition?
    func presentationController(forPresented presented: UIViewController, presenting: UIViewController?, source: UIViewController) -> UIPresentationController? {
        Presentation(presentedViewController: presented, presenting: presenting)
    }
    func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? { self }
    func animationController(forDismissed dismissed: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? { self }
    func interactionControllerForDismissal(using animator: any UIViewControllerAnimatedTransitioning) -> (any UIViewControllerInteractiveTransitioning)? { interaction }
    func transitionDuration(using context: (any UIViewControllerContextTransitioning)?) -> TimeInterval { 0.2 }
    func animateTransition(using context: any UIViewControllerContextTransitioning) {
        hear("animate")
        let view = context.view(forKey: .to) ?? context.view(forKey: .from)
        if let view, let to = context.viewController(forKey: .to), context.view(forKey: .to) != nil {
            view.frame = context.finalFrame(for: to)
            context.containerView.addSubview(view)
        }
        UIView.animate(withDuration: 0.2, animations: { view?.alpha = 0.5 }, completion: { _ in
            view?.alpha = 1
            context.completeTransition(!context.transitionWasCancelled)
        })
    }
    func animationEnded(_ completed: Bool) { hear("over\(completed ? 1 : 0)") }
}

@MainActor private func customPresentationProgram() {
    let home = HeardPage("Home"), window = heardWindow(home), content = HeardPage("Panel", .custom), panel = Panel()
    defer { window.isHidden = true; _ = heardCalls() }
    content.transitioningDelegate = panel
    func state() -> String { "\(named(home.presentedViewController)) \(NSCoder.string(for: content.view.frame)) \(content.view.window != nil ? "seen" : "away") \(content.isBeingDismissed ? "going" : "still")" }
    step("the panel", "Panel.load / begin1 Panel.wA1P animate dims Panel.iA1P end1 Panel.dA1P shown dimmed1 over1", "Panel {{0, 400}, {390, 400}} seen still", wait: 0.6, state) { home.present(content, animated: true) { hear("shown") } }
    let drive = UIPercentDrivenInteractiveTransition()
    panel.interaction = drive
    step("a finger that takes it", " / leave1 Panel.wD1P animate clears", "Panel {{0, 400}, {390, 400}} seen going", state) { content.dismiss(animated: true) { hear("gone") } }
    step("the finger on its way", " / ", "Panel {{0, 400}, {390, 400}} seen going", state) { drive.update(0.3) }
    step("the finger that gives up", " / left0 Panel.wA1P Panel.iA1P Panel.dA1P gone cleared0 over0", "Panel {{0, 400}, {390, 400}} seen still", wait: 0.6, state) { drive.cancel() }
    let again = UIPercentDrivenInteractiveTransition()
    panel.interaction = again
    step("another finger", "leave1 Panel.wD1P animate clears / left1 Panel.dD1P gone cleared1 over1", "- {{0, 400}, {390, 400}} away still", wait: 0.6, state) {
        content.dismiss(animated: true) { hear("gone") }
        finishChanges()
        again.update(0.6)
        again.finish()
    }
    panel.interaction = nil
    step("the panel at once", " / begin1 Panel.wA0P Panel.iA0P dims end1 Panel.dA0P shown dimmed1", "Panel {{0, 400}, {390, 400}} seen still", state) { home.present(content, animated: false) { hear("shown") } }
    step("and away", " / leave1 Panel.wD1P animate clears left1 Panel.dD1P gone cleared1 over1", "- {{0, 400}, {390, 400}} away still", wait: 0.6, state) { home.dismiss(animated: true) { hear("gone") } }
}
