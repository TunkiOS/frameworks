import Foundation
import CoreGraphics
import UIKit

// What controllers and bars answer before a program sets anything, and that setting it, and a subclass, still count.
// The values are those of the system's UIKit on Mac Catalyst 27.0, read in a program with an application and a window
// in the pad idiom, except where a check says otherwise.

private func reads(_ object: NSObject, _ key: String) -> Bool { !raisesInChild { _ = object.value(forKey: key) } }

private func onScreen(_ controller: UIViewController, _ size: CGSize = CGSize(width: 1330, height: 997)) -> UIWindow {
    let window = UIWindow(frame: CGRect(origin: .zero, size: size))
    window.rootViewController = controller
    window.makeKeyAndVisible()
    finishChanges()
    return window
}

private func readBack<T: NSObject>(_ object: T, setUp: (NSKeyedUnarchiver) -> Void = { _ in }) -> T? {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.encode(object, forKey: "root")
    archiver.finishEncoding()
    guard let reader = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else { return nil }
    reader.requiresSecureCoding = false
    setUp(reader)
    return reader.decodeObject(forKey: "root") as? T
}

/// A coder that has only the values given.
private final class ValueCoder: NSCoder {
    var values: [String: Any] = [:]
    override var allowsKeyedCoding: Bool { true }
    override func containsValue(forKey key: String) -> Bool { values[key] != nil }
    override func decodeObject(forKey key: String) -> Any? { values[key] }
    override func decodeInteger(forKey key: String) -> Int { values[key] as? Int ?? 0 }
    override func decodeBool(forKey key: String) -> Bool { values[key] as? Bool ?? false }
    override func decodeDouble(forKey key: String) -> Double { values[key] as? Double ?? 0 }
}

private final class HearingPage: UIViewController {
    var heard: [String] = []
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); heard.append("will") }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); heard.append("did") }
}

/// A page that writes what it hears, with the others of its log: whether the callback is animated ("a") and whether its
/// view is in a window ("+").
private final class LoggingPage: UIViewController {
    final class Log { var lines: [String] = [] }
    let name: String, log: Log
    init(_ name: String, _ log: Log) { (self.name, self.log) = (name, log); super.init(nibName: nil, bundle: nil) }
    required init?(coder: NSCoder) { nil }
    private func hear(_ what: String, _ animated: Bool) { log.lines.append(name + "." + what + (animated ? "a" : "") + (viewIfLoaded?.window == nil ? "" : "+")) }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); hear("will", animated) }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); hear("did", animated) }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); hear("leaves", animated) }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); hear("left", animated) }
    override func willMove(toParent parent: UIViewController?) { super.willMove(toParent: parent); log.lines.append(name + (parent == nil ? ".out" : ".in")) }
    override func didMove(toParent parent: UIViewController?) { super.didMove(toParent: parent); log.lines.append(name + (parent == nil ? ".isOut" : ".isIn")) }
}

/// The page after the one shown, for a turn by tap.
private final class NextPage: NSObject, UIPageViewControllerDataSource {
    let page: UIViewController
    init(_ page: UIViewController) { self.page = page }
    func pageViewController(_ controller: UIPageViewController, viewControllerBefore shown: UIViewController) -> UIViewController? { nil }
    func pageViewController(_ controller: UIPageViewController, viewControllerAfter shown: UIViewController) -> UIViewController? { page }
}

/// Writes nothing in an archive, for reading a class from one that has none of its keys.
@objc(ControllerDefaultBlank) private final class Blank: NSObject, NSCoding {
    override init() {}
    init?(coder: NSCoder) {}
    func encode(with coder: NSCoder) {}
}

private func archivedKeys(_ object: NSObject) -> [String: Any] {
    let archiver = NSKeyedArchiver(requiringSecureCoding: false)
    archiver.encode(object, forKey: "root")
    archiver.finishEncoding()
    let list = try? PropertyListSerialization.propertyList(from: archiver.encodedData, format: nil) as? [String: Any]
    return (list?["$objects"] as? [Any])?[1] as? [String: Any] ?? [:]
}

private final class HandForwarding: UIViewController {
    override var shouldAutomaticallyForwardAppearanceMethods: Bool { false }
}

private final class FullScreenPage: UIViewController {
    override var modalPresentationStyle: UIModalPresentationStyle { get { .fullScreen } set {} }
}

private final class LoadingTabs: UITabBarController {
    var loads = 0
    override func viewDidLoad() { super.viewDidLoad(); loads += 1 }
}

func runControllerDefaultTests() {
    // The nib's bundle and the presentation style.
    let plain = UIViewController()
    check(plain.nibBundle === Bundle.main && UIViewController(nibName: "Name", bundle: nil).nibBundle === Bundle.main
          && UINavigationController().nibBundle === Bundle.main, "a controller given no bundle has the program's (system)")
    let given = Bundle(for: UIViewController.self)
    check(UIViewController(nibName: nil, bundle: given).nibBundle === given, "a bundle given is kept")
    check(plain.modalPresentationStyle == .formSheet && UINavigationController().modalPresentationStyle == .formSheet
          && UITabBarController().modalPresentationStyle == .formSheet && UITableViewController().modalPresentationStyle == .formSheet,
          "the automatic style reads as a form sheet (system)")
    check(plain.sheetPresentationController != nil && plain.disablesAutomaticKeyboardDismissal, "and is presented as one (system)")
    plain.modalPresentationStyle = .fullScreen
    check(plain.modalPresentationStyle == .fullScreen && plain.sheetPresentationController == nil && !plain.disablesAutomaticKeyboardDismissal,
          "a style set is kept")
    check(readBack(plain)?.modalPresentationStyle == .fullScreen, "and archived")
    plain.modalPresentationStyle = .automatic
    check(plain.modalPresentationStyle == .formSheet && plain.sheetPresentationController != nil, "the automatic style set reads as a form sheet too (system)")
    plain.modalPresentationStyle = .none
    check(plain.modalPresentationStyle == .none, "no style stays none (system)")
    check(FullScreenPage().sheetPresentationController == nil, "a subclass's own style counts")

    // The old layout guides.
    let guided = UIViewController()
    // The system's guides are nil here, though declared as never nil.
    let early = guided.topLayoutGuide
    check(early.length == 0 && guided.bottomLayoutGuide.length == 0 && !guided.isViewLoaded, "asking for a layout guide does not load the view (system)")
    let guidedWindow = onScreen(guided, CGSize(width: 400, height: 600))
    let safe = guided.view.safeAreaInsets
    guided.additionalSafeAreaInsets = UIEdgeInsets(top: 10, left: 0, bottom: 20, right: 0)
    let top = guided.value(forKey: "topLayoutGuide") as? UILayoutGuide, bottom = guided.value(forKey: "bottomLayoutGuide") as? UILayoutGuide
    guidedWindow.layoutIfNeeded()
    guided.view.layoutIfNeeded()
    check(early === top, "a guide asked for early is the view's one later")
    check(top?.identifier == "UIVC-topLayoutGuide" && bottom?.identifier == "UIVC-bottomLayoutGuide" && top?.owningView === guided.view
          && guided.value(forKey: "topLayoutGuide") as? UILayoutGuide === top, "then each is one guide of the view (system)")
    check(guided.topLayoutGuide.length == safe.top + 10 && guided.bottomLayoutGuide.length == safe.bottom + 20, "as long as the safe area is far from the edge (system)")
    check(top?.layoutFrame == CGRect(x: 0, y: 0, width: 0, height: safe.top + 10)
          && bottom?.layoutFrame == CGRect(x: 0, y: 580 - safe.bottom, width: 0, height: safe.bottom + 20), "and it is laid out there (system)")
    guided.additionalSafeAreaInsets.top = 30
    guidedWindow.layoutIfNeeded()
    guided.view.layoutIfNeeded()
    check(guided.topLayoutGuide.length == safe.top + 30 && top?.layoutFrame.height == safe.top + 30, "it follows the safe area (system)")
    guided.view = UIView(frame: guided.view.frame)
    check(guided.value(forKey: "topLayoutGuide") as? UILayoutGuide !== top, "a new view gets a new guide (system)")

    // Appearance forwarding.
    let hand = HandForwarding(), late = HearingPage()
    hand.addChild(late)
    hand.view.addSubview(late.view)
    let handWindow = onScreen(hand)
    check(hand.isViewAppeared && late.heard.isEmpty, "a parent that does not forward its appearance tells its children nothing (system)")
    late.beginAppearanceTransition(true, animated: false)
    late.endAppearanceTransition()
    check(late.heard == ["will", "did"], "what it forwards by hand arrives once (system)")
    let log = LoggingPage.Log(), animated = LoggingPage("p", log)
    animated.beginAppearanceTransition(true, animated: true)
    animated.endAppearanceTransition()
    animated.beginAppearanceTransition(false, animated: true)
    animated.endAppearanceTransition()
    check(log.lines == ["p.willa", "p.dida", "p.leavesa", "p.lefta"], "an animated transition is animated at its end too (system): \(log.lines)")
    handWindow.isHidden = true

    let viewport = ((NSTextViewportLayoutController.self as AnyObject) as! NSObject.Type).init()
    check(viewport.value(forKey: "textLayoutManager") == nil && viewport.value(forKey: "delegate") == nil && viewport.value(forKey: "viewportRange") == nil,
          "a viewport controller made with nothing has nothing (system)")
}

func runNavigationDefaultTests() {
    for container in [UINavigationController(), UITabBarController()] as [UIViewController] {
        let name = "\(type(of: container))"
        check(container.definesPresentationContext && container.value(forKey: "wantsFullScreenLayout") as? Bool == true
              && !container.shouldAutomaticallyForwardAppearanceMethods, "\(name) is set up as a container (system)")
        container.definesPresentationContext = false
        container.setValue(false, forKey: "wantsFullScreenLayout")
        check(!container.definesPresentationContext && container.value(forKey: "wantsFullScreenLayout") as? Bool == false, "\(name) can be told otherwise (system)")
        check(readBack(container)?.definesPresentationContext == false, "\(name) keeps that in an archive (system)")
        container.definesPresentationContext = true
        check(readBack(container)?.definesPresentationContext == true, "\(name) reads its default back")
    }
    check(!UIViewController().definesPresentationContext && UIViewController().shouldAutomaticallyForwardAppearanceMethods, "a plain controller is not (system)")

    let root = UIViewController(), second = UIViewController()
    let own = UIViewController(), made = UINavigationController(rootViewController: own)
    check(made.navigationController == nil && own.navigationController === made, "a navigation controller is not its own (system)")
    let outer = UINavigationController()
    outer.addChild(made)
    check(made.navigationController === outer, "but has the one above it (system)")
    made.removeFromParent()
    // Corrected to what was observed: made with a root, or given one by a push, it has its view at once (Mac Catalyst 27.0).
    let pushed = UINavigationController(), set = UINavigationController()
    pushed.pushViewController(UIViewController(), animated: false)
    set.viewControllers = [UIViewController()]
    check(made.isViewLoaded && made.interactivePopGestureRecognizer != nil && pushed.isViewLoaded && !set.isViewLoaded && !own.isViewLoaded,
          "a root at the start, or a push, loads the view, and a stack that is set does not (system)")
    let nav = UINavigationController()
    check(nav.interactivePopGestureRecognizer == nil && nav.value(forKey: "interactiveContentPopGestureRecognizer") == nil && nav.keyCommands == nil && !nav.isViewLoaded,
          "no pop gestures and no command before the view is loaded (system)")
    check(nav.preferredFocusEnvironments.count == 1 && nav.preferredFocusEnvironments[0] === nav.navigationBar && !nav.isViewLoaded, "the bar alone takes the focus (system)")
    let added = UIKeyCommand(input: "k", modifierFlags: .command, action: NSSelectorFromString("description"))
    nav.addKeyCommand(added)
    check(nav.keyCommands?.count == 1, "a command added is there before the view is")
    nav.loadViewIfNeeded()
    nav.viewControllers = [root]
    let pops = [nav.interactivePopGestureRecognizer, nav.value(forKey: "interactiveContentPopGestureRecognizer") as? UIGestureRecognizer]
    check(pops.allSatisfy { pop in pop?.isEnabled == true && pop?.view === nav.view && nav.view.gestureRecognizers?.contains { $0 === pop } == true },
          "with the view both gestures are in it (system)")
    let back = nav.keyCommands?.first
    check(nav.keyCommands?.count == 2 && back?.input == "[" && back?.modifierFlags == .command && nav.keyCommands?.last === added,
          "Command-[ goes back, before the commands added (system: the command)")
    let navBack = readBack(nav)
    check(navBack?.isViewLoaded == true && navBack?.keyCommands?.count == 2, "only a command added is archived, and the bar's is there once")
    check(navBack?.interactivePopGestureRecognizer?.view === navBack?.view, "a navigation controller read back pops with a finger")
    let envs = nav.preferredFocusEnvironments
    check(envs.count == 3 && envs[0] === root && envs[1] === nav.navigationBar && envs[2] === nav.view, "the top controller, the bar, the view (system)")
    nav.isNavigationBarHidden = true
    check(nav.preferredFocusEnvironments.count == 2 && nav.preferredFocusEnvironments[1] === nav.view, "no bar while it is hidden (system)")
    check(nav.childForStatusBarStyle === root, "without the bar the top controller has a say in the style (system)")
    nav.isNavigationBarHidden = false
    check(nav.childForStatusBarStyle == nil && nav.childForStatusBarHidden === root && nav.childForHomeIndicatorAutoHidden === root
          && nav.childViewControllerForPointerLock === root && nav.childForScreenEdgesDeferringSystemGestures == nil,
          "the controllers asked about the system's interface (system)")
    if let action = back?.action {
        check(!nav.canPerformAction(action, withSender: back), "at the root there is nothing to go back to (system)")
        nav.pushViewController(second, animated: false)
        finishChanges()
        check(nav.canPerformAction(action, withSender: back), "over it there is")
        _ = nav.perform(action, with: back)
        check(nav.topViewController === root, "and the command pops")
    }

    let tabs = LoadingTabs()
    check(tabs.isViewLoaded && tabs.loads == 1, "a tab bar controller's view is loaded as it is made (system)")
    let listed = LoadingTabs(tabs: [])
    check(listed.isViewLoaded && listed.loads == 1, "with tabs too (system)")
    let first = UIViewController(), other = UINavigationController(rootViewController: UIViewController())
    tabs.viewControllers = [first, other]
    check(tabs.tabBarController == nil && first.tabBarController === tabs && other.viewControllers[0].tabBarController === tabs
          && other.navigationController == nil, "a tab bar controller is not its own (system)")
    check(tabs.preferredFocusEnvironments.first === first && tabs.preferredFocusEnvironments.last === tabs.view, "the selected controller first for the focus, the view last (system)")
    tabs.selectedIndex = 1
    check([tabs.childForStatusBarStyle, tabs.childForStatusBarHidden, tabs.childForScreenEdgesDeferringSystemGestures, tabs.childForHomeIndicatorAutoHidden,
           tabs.childViewControllerForPointerLock].allSatisfy { $0 === other }, "the selected controller is asked about the system's interface (system)")

    // A container inside a program's own one still appears.
    let page = HearingPage(), inner = UINavigationController(rootViewController: page), holder = UIViewController()
    let window = onScreen(holder)
    holder.addChild(inner)
    inner.view.frame = holder.view.bounds
    holder.view.addSubview(inner.view)
    inner.didMove(toParent: holder)
    finishChanges()
    check(page.heard == ["will", "did"], "a navigation controller added on screen appears, with what it shows, once (system)")
    window.isHidden = true
}

func runSplitDefaultTests() {
    let split = UISplitViewController()
    check(split.modalPresentationStyle == .custom && !split.disablesAutomaticKeyboardDismissal, "a classic split view's style (system)")
    split.modalPresentationStyle = .automatic
    check(split.modalPresentationStyle == .custom, "it is what the automatic one reads as (system)")
    split.modalPresentationStyle = .fullScreen
    check(split.modalPresentationStyle == .fullScreen, "a style set is kept (system)")
    let columns = UISplitViewController(style: .doubleColumn)
    check(columns.modalPresentationStyle == .formSheet, "the column styles are form sheets (system)")
    check(raisesInChild { _ = UISplitViewController(style: .unspecified) }, "the classic style is not one to ask for (system)")

    let keys = ["preferredSplitBehavior", "splitBehavior", "displayModeButtonVisibility", "showsSecondaryOnlyButton", "supplementaryColumnWidth",
                "preferredSupplementaryColumnWidthFraction", "preferredSupplementaryColumnWidth", "minimumSupplementaryColumnWidth",
                "maximumSupplementaryColumnWidth", "preferredSecondaryColumnWidthFraction", "preferredSecondaryColumnWidth", "minimumSecondaryColumnWidth",
                "preferredInspectorColumnWidthFraction", "preferredInspectorColumnWidth", "minimumInspectorColumnWidth", "maximumInspectorColumnWidth"]
    for key in keys {
        check(!reads(split, key), "the classic style raises for \(key) (system)")
        check(reads(columns, key), "a column style has \(key) (system)")
        guard !["splitBehavior", "supplementaryColumnWidth"].contains(key) else { continue }
        check(raisesInChild { split.setValue(1, forKey: key) }, "the classic style raises for setting \(key) (system)")
        columns.setValue(1, forKey: key)
        check(columns.value(forKey: key) as? Double == 1, "a column style keeps \(key)")
    }
    check(reads(split, "preferredPrimaryColumnWidth") && reads(split, "minimumPrimaryColumnWidth"), "the primary column is the classic style's too (system)")
    check(raisesInChild { _ = split.viewController(for: .primary) } && raisesInChild { split.setViewController(UIViewController(), for: .primary) }
          && raisesInChild { split.show(.primary) } && raisesInChild { split.hide(.primary) }, "it has no columns by name (system)")
    if #available(iOS 26.0, macCatalyst 26.0, *) { check(raisesInChild { _ = split.isShowing(.primary) }, "nor any showing (system)") }

    // The size wanted, which is that of the columns that have a controller until one is set.
    func wants(_ width: CGFloat, _ what: String, _ style: UISplitViewController.Style = .doubleColumn,
               _ columns: [UISplitViewController.Column] = [.primary, .secondary], _ change: (UISplitViewController) -> Void = { _ in }) {
        let made = UISplitViewController(style: style)
        for column in columns { made.setViewController(UIViewController(), for: column) }
        change(made)
        check(made.preferredContentSize == CGSize(width: width, height: 680), "\(what) (system): \(made.preferredContentSize)")
    }
    wants(620, "the size a split view with no columns wants", .doubleColumn, [])
    wants(1036, "with two columns")
    wants(1036, "with the primary one alone", .doubleColumn, [.primary])
    wants(620, "with the secondary one alone", .doubleColumn, [.secondary])
    wants(1247, "with three", .tripleColumn, [.primary, .supplementary, .secondary])
    wants(961, "with the supplementary one alone", .tripleColumn, [.supplementary])
    wants(1107, "with a supplementary width set", .tripleColumn, [.primary, .supplementary, .secondary]) { $0.preferredSupplementaryColumnWidth = 200 }
    wants(920, "with a primary width set") { $0.preferredPrimaryColumnWidth = 300 }
    wants(1120, "with a primary minimum") { $0.minimumPrimaryColumnWidth = 500 }
    wants(820, "with a primary maximum") { $0.maximumPrimaryColumnWidth = 200 }
    wants(1036, "with a column hidden") { $0.preferredDisplayMode = .secondaryOnly }
    if #available(iOS 26.0, macCatalyst 26.0, *) {
        wants(716, "with a secondary width set") { $0.preferredSecondaryColumnWidth = 300 }
        wants(1216, "with a secondary minimum") { $0.minimumSecondaryColumnWidth = 800 }
        wants(1400, "with an inspector", .doubleColumn, [.primary, .secondary, .inspector])
    }
    wants(1036, "whatever the controllers prefer") { $0.viewController(for: .secondary)?.preferredContentSize = CGSize(width: 50, height: 60) }
    wants(1036, "with zero set after another size") {
        $0.preferredContentSize = CGSize(width: 9, height: 8)
        check($0.preferredContentSize == CGSize(width: 9, height: 8), "a size set is kept (system)")
        $0.preferredContentSize = .zero
    }
    let listed = UISplitViewController()
    check(listed.preferredContentSize == CGSize(width: 620, height: 680), "the classic style's size with nothing in it (system)")
    listed.viewControllers = [UIViewController()]
    check(listed.preferredContentSize == CGSize(width: 1036, height: 680), "and with a list (system)")

    // Widths.
    func shown(_ style: UISplitViewController.Style, _ width: CGFloat) -> UISplitViewController {
        let made = UISplitViewController(style: style)
        made.setViewController(UIViewController(), for: .primary)
        if style == .tripleColumn { made.setViewController(UIViewController(), for: .supplementary) }
        made.setViewController(UIViewController(), for: .secondary)
        made.loadViewIfNeeded()
        made.view.frame = CGRect(x: 0, y: 0, width: width, height: 900)
        return made
    }
    for (width, expected) in [(1330, 416), (1194, 416), (1024, 416), (834, 386), (820, 372)] as [(CGFloat, CGFloat)] {
        check(shown(.doubleColumn, width).primaryColumnWidth == expected, "the primary column in \(width) points (system)")
    }
    let triple = shown(.tripleColumn, 1330)
    check(triple.primaryColumnWidth == 286 && triple.supplementaryColumnWidth == 340, "three columns' side columns (system: before they show)")
    let set = shown(.doubleColumn, 1330)
    for (wanted, expected) in [(300, 300), (1000, 882), (10, 10)] as [(CGFloat, CGFloat)] {
        set.preferredPrimaryColumnWidth = wanted
        check(set.primaryColumnWidth == expected, "a width of \(wanted) wanted (system)")
    }
    set.preferredPrimaryColumnWidth = UISplitViewController.automaticDimension
    set.preferredPrimaryColumnWidthFraction = 0.4
    check(set.primaryColumnWidth == 532, "a fraction wanted (system)")
    set.maximumPrimaryColumnWidth = 500
    check(set.primaryColumnWidth == 500, "within the maximum")

    let primary = UIViewController(), secondary = UIViewController(), classic = UISplitViewController()
    classic.viewControllers = [primary, secondary]
    check(classic.preferredFocusEnvironments.isEmpty, "nothing for the focus before the view is loaded")
    let window = onScreen(classic)
    check(classic.preferredFocusEnvironments.count == 3 && classic.preferredFocusEnvironments.last === classic.view, "the columns, then the view, for the focus (system): \(classic.preferredFocusEnvironments)")
    window.isHidden = true
}

func runPageControllerDefaultTests() {
    let page = UIPageViewController()
    check(page.transitionStyle == .pageCurl && page.spineLocation == .min && page.gestureRecognizers.count == 2 && page.navigationOrientation == .horizontal
          && !page.shouldAutomaticallyForwardAppearanceMethods, "a page view controller made with nothing curls (system)")
    let empty = UIPageViewController(coder: ValueCoder())
    check(empty?.transitionStyle == .pageCurl && empty?.spineLocation == .min, "and so does one read from an archive that says nothing (system)")
    let scroll = UIPageViewController(transitionStyle: .scroll, navigationOrientation: .vertical, options: nil)
    let scrollBack = readBack(scroll)
    check(scrollBack?.transitionStyle == .scroll && scrollBack?.navigationOrientation == .vertical && scrollBack?.spineLocation == UIPageViewController.SpineLocation.none
          && scrollBack?.gestureRecognizers.isEmpty == true, "the style and the orientation are archived (system)")
    let mid = readBack(UIPageViewController(transitionStyle: .pageCurl, navigationOrientation: .horizontal,
                                            options: [.spineLocation: UIPageViewController.SpineLocation.mid.rawValue]))
    check(mid?.spineLocation == .mid && mid?.isDoubleSided == true, "and the spine (system)")
    let heard = HearingPage()
    scroll.setViewControllers([heard], direction: .forward, animated: false)
    let window = onScreen(scroll)
    check(heard.heard == ["will", "did"], "the page shown hears that it appears, once: \(heard.heard)")
    window.isHidden = true
    runPageTurnTests()
}

/// What pages hear as they are turned on screen.
private func runPageTurnTests() {
    func turned(_ style: UIPageViewController.TransitionStyle, _ spine: UIPageViewController.SpineLocation?, _ first: [String], _ then: [String], animated: Bool = false) -> [String] {
        let log = LoggingPage.Log()
        var pages: [String: LoggingPage] = [:]
        func named(_ names: [String]) -> [LoggingPage] {
            names.map { name in
                if let made = pages[name] { return made }
                let made = LoggingPage(name, log)
                pages[name] = made
                return made
            }
        }
        let controller = UIPageViewController(transitionStyle: style, navigationOrientation: .horizontal, options: spine.map { [.spineLocation: $0.rawValue] })
        controller.setViewControllers(named(first), direction: .forward, animated: false)
        let window = onScreen(controller)
        check(first.allSatisfy { name in log.lines.filter { $0.hasPrefix(name + ".will") || $0.hasPrefix(name + ".did") }.count == 2 }, "the first pages appear once: \(log.lines)")
        log.lines = []
        controller.setViewControllers(named(then), direction: .forward, animated: animated) { _ in log.lines.append("done") }
        log.lines.append("|")
        finishChanges(animated ? 1 : 0.06)
        let heard = log.lines
        check(controller.viewControllers == named(then) && controller.children.count == then.count
              && then.allSatisfy { pages[$0]!.isViewAppeared && pages[$0]!.view.window === window }
              && first.allSatisfy { then.contains($0) || (!pages[$0]!.isViewAppeared && pages[$0]!.parent == nil && pages[$0]!.view.superview == nil) },
              "the new pages are shown and the old ones are not")
        log.lines = []
        window.rootViewController = UIViewController()
        finishChanges()
        check(then.allSatisfy { name in log.lines.filter { $0.hasPrefix(name + ".lea") || $0.hasPrefix(name + ".left") }.count == 2 }
              && !log.lines.contains { line in first.contains { !then.contains($0) && line.hasPrefix($0 + ".") } }, "only the pages shown then disappear with their controller: \(log.lines)")
        window.isHidden = true
        return heard
    }
    let scrolled = turned(.scroll, nil, ["a"], ["b"])
    check(scrolled == ["a.out", "b.in", "b.isIn", "b.will", "a.leaves+", "a.left", "a.out", "a.isOut", "b.did+", "done", "|"], "a page scrolled in and one out (system): \(scrolled)")
    let curled = turned(.pageCurl, nil, ["a"], ["b"])
    check(curled == ["a.out", "a.leaves+", "a.left", "a.isOut", "b.in", "b.will", "b.did+", "b.isIn", "done", "|"], "a page curled (system): \(curled)")
    let kept = turned(.pageCurl, .mid, ["a", "b"], ["b", "c"])
    check(kept == ["a.out", "a.leaves+", "a.left", "a.isOut", "c.in", "c.will", "c.did+", "c.isIn", "done", "|"], "a page that stays hears nothing (system): \(kept)")
    check(turned(.pageCurl, nil, ["a"], ["a"]) == ["done", "|"], "nor does one set again (system)")
    let animated = turned(.scroll, nil, ["a"], ["b"], animated: true)
    check(animated == ["a.out", "b.in", "b.isIn", "|", "b.willa", "a.leavesa+", "b.dida+", "a.lefta+", "done", "a.out", "a.isOut"], "an animated turn says so, as the run loop goes on (system): \(animated)")

    // The first page set on screen, and a page turned through the data source.
    let log = LoggingPage.Log(), first = LoggingPage("a", log), next = LoggingPage("b", log)
    let controller = UIPageViewController(), window = onScreen(controller)
    controller.setViewControllers([first], direction: .forward, animated: false)
    check(log.lines == ["a.in", "a.will", "a.did+", "a.isIn"], "the first page set on screen appears then (system): \(log.lines)")
    log.lines = []
    let source = NextPage(next)
    controller.dataSource = source
    _ = controller.perform(NSSelectorFromString("turnPage:"), with: nil)
    finishChanges(1)
    check(controller.viewControllers == [next] && log.lines.filter { $0.hasPrefix("a.le") }.count == 2 && log.lines.filter { $0.hasPrefix("b.will") || $0.hasPrefix("b.did") }.count == 2,
          "a page turned by hand hears the same: \(log.lines)")
    window.isHidden = true
}

func runCollectionControllerDefaultTests() {
    let bare = UICollectionViewController()
    // The system's layout is nil, though declared as never nil.
    check(!bare.isViewLoaded && bare.collectionViewLayout === bare.collectionViewLayout && !bare.clearsSelectionOnViewWillAppear && !bare.installsStandardGestureForInteractiveMovement,
          "a collection view controller made with nothing neither clears the selection nor moves items (system)")
    check(raisesInChild { _ = bare.view } && raisesInChild { _ = bare.collectionView }, "and raises for its view (system)")
    let collection = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
    bare.collectionView = collection
    check(bare.isViewLoaded && bare.view === collection && collection.dataSource === bare && bare.collectionViewLayout === collection.collectionViewLayout,
          "until it is given a collection view (system)")
    let first = UICollectionViewFlowLayout(), laidOut = UICollectionViewController(collectionViewLayout: first)
    check(laidOut.clearsSelectionOnViewWillAppear && laidOut.installsStandardGestureForInteractiveMovement, "with a layout it does both (system)")
    laidOut.collectionView.collectionViewLayout = UICollectionViewFlowLayout()
    check(laidOut.collectionViewLayout === first, "the layout it was made with stays its own (system)")

    let coder = ValueCoder()
    let read = UICollectionViewController(coder: coder)
    check(read?.clearsSelectionOnViewWillAppear == true && read?.installsStandardGestureForInteractiveMovement == true, "an archive that says nothing means both (system)")
    let archived = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
    coder.values = ["UIView": archived, "UIClearsSelectionOnViewWillAppear": false, "UIInstallsStandardReorderingGesture": false]
    let whole = UICollectionViewController(coder: coder)
    check(whole?.clearsSelectionOnViewWillAppear == false && whole?.installsStandardGestureForInteractiveMovement == false
          && whole?.collectionView === archived && archived.dataSource == nil, "what an archive says is read (system)")
    laidOut.clearsSelectionOnViewWillAppear = false
    check(readBack(laidOut)?.clearsSelectionOnViewWillAppear == false && readBack(laidOut)?.installsStandardGestureForInteractiveMovement == true, "and written")
}

func runSearchDefaultTests() {
    let search = UISearchController(searchResultsController: nil)
    check(search.modalPresentationStyle == .custom && search.modalTransitionStyle == .crossDissolve && search.transitioningDelegate === search,
          "a search controller runs its own transition (system)")
    check(search.searchSuggestions?.isEmpty == true && search.searchBarPlacement == .stacked, "no suggestions, and stacked (system)")
    search.searchSuggestions = nil
    check(search.searchSuggestions?.isEmpty == true, "nil leaves an empty list (system)")
    search.searchSuggestions = [UISearchSuggestionItem(localizedSuggestion: "a")]
    check(search.searchSuggestions?.count == 1, "suggestions set are kept")
    check(search.preferredFocusEnvironments.count == 1 && search.preferredFocusEnvironments[0] === search.searchBar, "the search bar takes the focus (system)")
    search.transitioningDelegate = nil
    check(search.transitioningDelegate == nil, "the delegate can be taken away (system)")
}

func runBarAppearanceDefaultTests() {
    let light = UITraitCollection(userInterfaceStyle: .light), dark = UITraitCollection(userInterfaceStyle: .dark)
    func shade(_ color: UIColor?, _ traits: UITraitCollection) -> [CGFloat] {
        var white: CGFloat = -1, alpha: CGFloat = -1
        color?.resolvedColor(with: traits).getWhite(&white, alpha: &alpha)
        return [white, (alpha * 100).rounded() / 100]
    }
    for look in [UIBarAppearance(), UIToolbarAppearance(), UITabBarAppearance(), UIBarAppearance(idiom: .phone), UIToolbar().standardAppearance, UITabBar().standardAppearance] {
        check(look.backgroundEffect != nil && look.backgroundColor == nil && shade(look.shadowColor, light) == [0, 0.3] && shade(look.shadowColor, dark) == [1, 0.15],
              "\(type(of: look)) starts with a blur and a hairline (system)")
        look.configureWithTransparentBackground()
        check(look.backgroundEffect == nil && look.shadowColor == nil && look.backgroundColor == nil, "a transparent one has neither (system)")
        look.configureWithOpaqueBackground()
        check(look.backgroundEffect == nil && look.backgroundColor == .systemBackground && shade(look.shadowColor, light) == [0, 0.3], "an opaque one has the system's background (system)")
        look.configureWithDefaultBackground()
        check(look.backgroundEffect != nil && look.shadowColor != nil && look.backgroundColor == nil, "and the default is that of the start (system)")
        look.shadowColor = nil
        look.backgroundEffect = nil
        check((look.copy() as! UIBarAppearance).backgroundEffect == nil, "what is taken away stays away in a copy")
    }
    for look in [UINavigationBarAppearance(), UINavigationBar().standardAppearance] {
        check(look.backgroundEffect == nil && look.shadowColor == nil, "a navigation bar's starts with neither (system)")
        look.configureWithDefaultBackground()
        check(look.backgroundEffect == nil && look.shadowColor == nil, "nor does its default background have them (system)")
    }
    let made = UIToolbarAppearance()
    check(readBack(made)?.backgroundEffect != nil && readBack(made)?.shadowColor != nil, "an archive reads back the start")
    runBarAppearanceArchiveTests()
}

/// What an archive keeps of a background. Each expected list is what the system writes of `Background.` keys.
private func runBarAppearanceArchiveTests() {
    func keys(_ look: UIBarAppearance) -> [String] {
        archivedKeys(look).filter { $0.key.hasPrefix("Background.") }.map { key, value in
            value is NSNumber ? "\(key.dropFirst(11))=\(value)" : String(key.dropFirst(11))
        }.sorted()
    }
    func parts(_ look: UIBarAppearance?) -> [Bool] {
        [look?.backgroundColor != nil, look?.backgroundEffect != nil, look?.backgroundImage != nil, look?.shadowColor != nil, look?.shadowImage != nil]
    }
    func expect(_ look: UIBarAppearance, _ expected: [String], _ message: String) {
        check(keys(look) == expected, "\(message) writes \(expected) (system): \(keys(look))")
        let back = readBack(look)
        check(parts(back) == parts(look) && back?.backgroundImageContentMode == look.backgroundImageContentMode, "\(message) reads back what it had (system): \(parts(back))")
        check(back.map(keys) == expected, "\(message) read back writes the same (system)")
        check(keys(look.copy() as! UIBarAppearance) == expected, "and so does a copy (system)")
    }
    let picture = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).image { _ in }
    for look in [UIBarAppearance(), UIToolbarAppearance(), UITabBarAppearance()] {
        let name = "\(type(of: look))"
        expect(look, ["Style=1"], name)
        look.backgroundEffect = UIBlurEffect(style: .systemChromeMaterial)
        expect(look, ["Style=1"], name + " given the effect it has")
        look.backgroundEffect = nil
        expect(look, ["ShadowColor"], name + " without its effect")
        look.shadowColor = nil
        expect(look, [], name + " without its effect and shadow")
        look.configureWithDefaultBackground()
        look.shadowColor = nil
        expect(look, ["Effect"], name + " without its shadow")
        look.configureWithDefaultBackground()
        look.backgroundImage = picture
        expect(look, ["Effect", "Image", "ShadowColor"], name + " with an image")
        look.shadowImage = picture
        look.backgroundImageContentMode = .center
        look.configureWithDefaultBackground()
        check(parts(look) == [false, true, false, true, false] && look.backgroundImageContentMode == .scaleToFill, "the default background takes the images away (system)")
        let color = look.shadowColor
        look.shadowColor = nil
        look.shadowColor = color
        expect(look, ["Effect", "ShadowColor"], name + " given back its shadow")
    }
    for look in [UIToolbarAppearance(), UINavigationBarAppearance()] as [UIBarAppearance] {
        let name = "\(type(of: look))"
        look.configureWithOpaqueBackground()
        expect(look, ["Style=2"], "opaque " + name)
        look.shadowColor = nil
        expect(look, ["Color", "Visibility=2"], "opaque \(name) without its shadow")
        look.backgroundColor = nil
        expect(look, ["Visibility=2"], "opaque \(name) without its shadow and color")
        look.configureWithTransparentBackground()
        expect(look, ["Style=3"], "transparent " + name)
        look.backgroundImageContentMode = .center
        expect(look, ["ImageContentMode=4", "Visibility=1"], "transparent \(name) with its image in the middle")
    }
    let nav = UINavigationBarAppearance()
    expect(nav, ["Style=3"], "a navigation bar's appearance")
    expect(UIToolbarAppearance(barAppearance: nav), ["Style=3"], "a toolbar's made from it")
    nav.backgroundColor = .red
    expect(nav, ["Color", "Visibility=1"], "a navigation bar's with a color")
    let blurred = UINavigationBarAppearance(barAppearance: UIToolbarAppearance())
    expect(blurred, ["Style=1"], "a navigation bar's made from a toolbar's")
    check(blurred.backgroundEffect != nil && blurred.shadowColor != nil, "which keeps the toolbar's blur and hairline (system)")
}

func runBarDefaultTests() {
    let nav = UINavigationBar(), tool = UIToolbar(), tab = UITabBar(), search = UISearchBar()
    for (bar, height) in [(nav, 54), (tool, 44), (tab, 64), (search, 54)] as [(UIView, CGFloat)] {
        check(bar.intrinsicContentSize == CGSize(width: UIView.noIntrinsicMetric, height: height) && bar.contentHuggingPriority(for: .vertical) == .defaultHigh
              && bar.contentHuggingPriority(for: .horizontal) == .defaultLow && bar.contentCompressionResistancePriority(for: .vertical) == .defaultHigh,
              "\(type(of: bar)) has a height of its own (system)")
        let host = UIView(frame: CGRect(x: 0, y: 0, width: 390, height: 600))
        bar.translatesAutoresizingMaskIntoConstraints = false
        host.addSubview(bar)
        NSLayoutConstraint.activate([bar.topAnchor.constraint(equalTo: host.topAnchor), bar.leadingAnchor.constraint(equalTo: host.leadingAnchor),
                                     bar.trailingAnchor.constraint(equalTo: host.trailingAnchor)])
        host.layoutIfNeeded()
        check(bar.frame == CGRect(x: 0, y: 0, width: 390, height: height), "Auto Layout gives \(type(of: bar)) that height (system)")
        guard bar === search else { continue }
        search.scopeButtonTitles = ["a", "b"]
        search.showsScopeBar = true
        host.layoutIfNeeded()
        check(search.frame.height == 101, "and a search bar room for its scope buttons (system)")
    }
    let item = UINavigationItem(title: "a")
    item.prompt = "p"
    nav.items = [item]
    check(nav.intrinsicContentSize.height == 88, "a prompt makes a navigation bar higher (system)")
    let fresh = UINavigationBar()
    check(fresh.layoutMargins == .zero && fresh.preservesSuperviewLayoutMargins && !fresh.isOpaque, "a navigation bar's margins are its superview's (system)")
    check(!fresh.isTransparentFocusItem && tool.isTransparentFocusItem && tab.isTransparentFocusItem && search.isTransparentFocusItem, "nor is it transparent for the focus (system)")
    check(tab.minimumContentSizeCategory == .large && tab.maximumContentSizeCategory == .extraExtraLarge, "a tab bar limits its text sizes (system)")
    tab.maximumContentSizeCategory = nil
    check(tab.maximumContentSizeCategory == nil, "until told otherwise")
    runBarDecodingDefaultTests()
}

/// What bars read from an archive answer, as from a nib, for what it has and for what it has not.
private func runBarDecodingDefaultTests() {
    func blank<Bar: UIView>(_ type: Bar.Type) -> Bar? {
        let archiver = NSKeyedArchiver(requiringSecureCoding: false)
        archiver.encode(Blank(), forKey: "root")
        archiver.finishEncoding()
        guard let reader = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData) else { return nil }
        reader.requiresSecureCoding = false
        reader.setClass(type, forClassName: "ControllerDefaultBlank")
        return reader.decodeObject(forKey: "root") as? Bar
    }
    func priorities(_ bar: UIView?) -> [Float] {
        guard let bar else { return [] }
        return [bar.contentHuggingPriority(for: .horizontal), bar.contentHuggingPriority(for: .vertical),
                bar.contentCompressionResistancePriority(for: .horizontal), bar.contentCompressionResistancePriority(for: .vertical)].map(\.rawValue)
    }
    func limits(_ bar: UIView?) -> [UIContentSizeCategory?] { [bar?.minimumContentSizeCategory, bar?.maximumContentSizeCategory] }
    let eight = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8), odd = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)
    let bars: [(UIView, UIView?, CGFloat)] = [(UITabBar(), blank(UITabBar.self), 64), (UIToolbar(), blank(UIToolbar.self), 44),
                                            (UINavigationBar(), blank(UINavigationBar.self), 54), (UISearchBar(), blank(UISearchBar.self), 54)]
    for (bar, empty, height) in bars {
        let name = "\(type(of: bar))", isTab = bar is UITabBar, isNavigation = bar is UINavigationBar
        check(archivedKeys(bar)["UIViewContentHuggingPriority"] == nil, "a new \(name) does not write its priorities (system)")
        for (read, what) in [(empty, "an empty archive"), (readBack(bar), "a new one's archive")] {
            check(priorities(read) == [250, 750, 750, 750] && read?.intrinsicContentSize.height == height, "\(name) from \(what) has a height of its own (system): \(priorities(read))")
            check(limits(read) == (isTab ? [.large, .extraExtraLarge] : [nil, nil]), "\(name) from \(what): the limits of its text sizes (system)")
            check(read?.layoutMargins == (isNavigation ? .zero : eight) && read?.preservesSuperviewLayoutMargins == isNavigation, "\(name) from \(what): its margins (system)")
        }
        check(empty?.isOpaque == (bar is UISearchBar), "only a search bar is opaque where the archive does not say (system)")
        bar.setContentHuggingPriority(UILayoutPriority(310), for: .horizontal)
        bar.setContentHuggingPriority(UILayoutPriority(300), for: .vertical)
        bar.setContentCompressionResistancePriority(UILayoutPriority(330), for: .horizontal)
        bar.setContentCompressionResistancePriority(UILayoutPriority(320), for: .vertical)
        bar.minimumContentSizeCategory = .small
        bar.maximumContentSizeCategory = .accessibilityLarge
        bar.layoutMargins = odd
        bar.preservesSuperviewLayoutMargins = false
        let set = readBack(bar)
        check(priorities(set) == (isNavigation ? [310, 750, 330, 750] : [310, 300, 330, 320]), "\(name)'s priorities in an archive count, but a navigation bar's for its height (system): \(priorities(set))")
        check(set?.layoutMargins == (isNavigation ? .zero : odd) && set?.preservesSuperviewLayoutMargins == isNavigation, "and so its margins (system)")
        check(limits(set) == (isTab ? [.large, .extraExtraLarge] : [nil, nil]), "but not the limits of its text sizes (system)")
        bar.setContentHuggingPriority(.defaultLow, for: .horizontal)
        bar.setContentHuggingPriority(.defaultLow, for: .vertical)
        check(priorities(readBack(bar)).dropFirst().first == (isNavigation ? 750 : 250), "a \(name) told to hug as other views do still does when read back (system)")
    }
}

func runTabDefaultTests() {
    func bare(_ name: String) -> UITab { (NSClassFromString(name) as! NSObject.Type).init() as! UITab }
    check(!springs(bare("UITab")) && !springs(bare("UITabGroup")) && !springs(bare("UISearchTab")), "a tab made with nothing is not spring-loaded (system)")
    check(springs(UITab(title: "a", image: nil, identifier: "a", viewControllerProvider: nil)) && springs(UISearchTab(viewControllerProvider: nil)),
          "one made with a title is (system)")
    let tab = bare("UITab")
    tab.setValue(true, forKey: "springLoaded")
    check(springs(tab), "and it can be set")
}

private func springs(_ tab: UITab) -> Bool { tab.value(forKey: "springLoaded") as? Bool ?? false }

func runSystemControllerDefaultTests() {
    let picker = UIImagePickerController()
    for key in ["showsCameraControls", "cameraOverlayView", "cameraViewTransform", "cameraDevice", "cameraCaptureMode", "cameraFlashMode"] {
        check(!reads(picker, key), "with no camera chosen \(key) raises (system)")
    }
    check(raisesInChild { picker.cameraOverlayView = UIView() } && raisesInChild { picker.cameraViewTransform = .identity }
          && raisesInChild { picker.cameraDevice = .front } && raisesInChild { picker.cameraCaptureMode = .video } && raisesInChild { picker.cameraFlashMode = .on },
          "and so does setting them (system)")
    check(raisesInChild { picker.takePicture() } && raisesInChild { _ = picker.startVideoCapture() } && raisesInChild { picker.stopVideoCapture() },
          "and using the camera (system)")
    check(raisesInChild { picker.mediaTypes = [] } && picker.mediaTypes == ["public.image"], "an empty list of media is refused (system)")
    picker.mediaTypes = ["public.movie"]
    check(picker.mediaTypes == ["public.movie"], "a list is kept")
    check(picker.preferredContentSize == CGSize(width: 320, height: 480) && UIVideoEditorController().preferredContentSize == .zero, "the size a picker prefers (system)")
    picker.preferredContentSize = CGSize(width: 1, height: 2)
    check(picker.preferredContentSize == CGSize(width: 1, height: 2), "which can be set (system)")
    check(UIFontPickerViewController().preferredContentSize == CGSize(width: 480, height: 640), "and a font picker (system)")
    let fonts = UIFontPickerViewController()
    check(fonts.description == String(format: "<UIFontPickerViewController: %p; configuration: \"%@\">", fonts, fonts.configuration),
          "it describes its configuration too (system): \(fonts)")
    check(UIAlertController(title: nil, message: nil, preferredStyle: .alert).canBecomeFirstResponder, "an alert can be the first responder (system)")

    let browser = (NSClassFromString("UIDocumentBrowserViewController") as! NSObject.Type).init() as! UIDocumentBrowserViewController
    check(browser.allowsDocumentCreation && browser.defaultDocumentAspectRatio == 0.75 && browser.customActions.isEmpty && browser.canBecomeFirstResponder
          && browser.additionalLeadingNavigationBarButtonItems.isEmpty && browser.additionalTrailingNavigationBarButtonItems.isEmpty
          && browser.contentTypesForRecentDocuments.map(\.identifier) == ["public.content"], "a document browser made with nothing (system, in the Mac idiom)")
    let sharing = (NSClassFromString("UICloudSharingController") as! NSObject.Type).init() as! UICloudSharingController
    check(sharing.modalPresentationStyle == .overFullScreen && sharing.sheetPresentationController == nil && !sharing.disablesAutomaticKeyboardDismissal,
          "a sharing controller made with nothing covers the screen (system)")
}
