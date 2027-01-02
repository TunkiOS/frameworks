import Foundation
import UIKit

// View controllers, container controllers, windows and image configurations
// written to and read from archives, and storyboards compiled by ibtool. The
// keys, which values are written, and what is read back were recorded from
// the system's UIKit on Mac Catalyst 27.0 by archiving each class with
// NSKeyedArchiver, decoding it from a coder that answers from a table, and
// loading the same storyboard. The coders below keep what is written, and
// answer from a table, so that what a class writes and reads can be checked
// key by key.

/// A keyed coder that keeps what is written to it; a conditional object is kept under `cond:` and its key.
final class ArchiveRecorder: NSCoder {
    var values: [String: Any] = [:]
    override var allowsKeyedCoding: Bool { true }
    override func encode(_ object: Any?, forKey key: String) { values[key] = object }
    override func encodeConditionalObject(_ object: Any?, forKey key: String) { values["cond:" + key] = object }
    override func encode(_ value: Bool, forKey key: String) { values[key] = value }
    override func encode(_ value: Int, forKey key: String) { values[key] = value }
    override func encode(_ value: Int32, forKey key: String) { values[key] = Int(value) }
    override func encode(_ value: Int64, forKey key: String) { values[key] = Int(value) }
    override func encode(_ value: Float, forKey key: String) { values[key] = Double(value) }
    override func encode(_ value: Double, forKey key: String) { values[key] = value }

    /// What an object writes.
    static func written(_ object: NSCoding) -> [String: Any] {
        let coder = ArchiveRecorder()
        object.encode(with: coder)
        return coder.values
    }
}

/// A keyed coder that answers from a table.
final class ArchiveTable: NSCoder {
    let values: [String: Any]
    init(_ values: [String: Any]) { self.values = values }
    override var allowsKeyedCoding: Bool { true }
    override func containsValue(forKey key: String) -> Bool { values[key] != nil }
    override func decodeObject(forKey key: String) -> Any? { values[key] }
    override func __decodeObject(ofClasses classes: Set<AnyHashable>?, forKey key: String) -> Any? { values[key] }
    override func decodeBool(forKey key: String) -> Bool { (values[key] as? Bool) ?? false }
    override func decodeInteger(forKey key: String) -> Int { (values[key] as? Int) ?? 0 }
    override func decodeInt32(forKey key: String) -> Int32 { Int32((values[key] as? Int) ?? 0) }
    override func decodeInt64(forKey key: String) -> Int64 { Int64((values[key] as? Int) ?? 0) }
    override func decodeFloat(forKey key: String) -> Float { Float((values[key] as? Double) ?? 0) }
    override func decodeDouble(forKey key: String) -> Double { (values[key] as? Double) ?? 0 }
    override func decodeBytes(forKey key: String, returnedLength lengthp: UnsafeMutablePointer<Int>?) -> UnsafePointer<UInt8>? {
        lengthp?.pointee = 0
        return nil
    }
    override var systemVersion: UInt32 { 2000 }
    override func version(forClassName className: String) -> Int { 0 }
}

/// An object archived with NSKeyedArchiver and read back.
func archivedRoundTrip<T: NSObject>(_ object: T) -> T? {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false),
          let unarchiver = try? NSKeyedUnarchiver(forReadingFrom: data) else { return nil }
    unarchiver.requiresSecureCoding = false
    return unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? T
}

private func integer(_ values: [String: Any], _ key: String) -> Int? { (values[key] as? NSNumber)?.intValue }

func runContainerArchivingTests() {
    runPlainControllerArchiveTests()
    runNavigationArchiveTests()
    runTabArchiveTests()
    runSplitSearchAlertArchiveTests()
    runWindowAndConfigurationArchiveTests()
    runStoryboardArchiveTests()
}

private func runPlainControllerArchiveTests() {
    let plain = ArchiveRecorder.written(UIViewController())
    check(plain["UIAutoresizesArchivedViewToFullSize"] as? Bool == false && plain["UIContentSizeForViewInPopover"] as? String == "{0, 0}"
          && integer(plain, "UIKeyAutomaticallyAdjustsScrollViewInsets") == 1, "a plain controller writes the three values it always writes")
    check(plain["UITitle"] == nil && plain["UIModalPresentationStyle"] == nil && plain["UIModalTransitionStyle"] == nil
          && plain["UIView"] == nil && plain["UITabBarItem"] == nil && plain["UINavigationItem"] == nil,
          "and leaves out what is at its default \(plain.keys.sorted())")

    let controller = UIViewController()
    controller.title = "T"
    controller.tabBarItem = UITabBarItem(title: "tab", image: nil, tag: 3)
    controller.navigationItem.title = "nav"
    controller.hidesBottomBarWhenPushed = true
    controller.edgesForExtendedLayout = []
    controller.extendedLayoutIncludesOpaqueBars = true
    controller.preferredContentSize = CGSize(width: 10, height: 20)
    controller.definesPresentationContext = true
    controller.providesPresentationContextTransitionStyle = true
    controller.modalPresentationStyle = .formSheet
    controller.restorationIdentifier = "r"
    controller.toolbarItems = [UIBarButtonItem(title: "b", style: .plain, target: nil, action: nil)]
    let child = UIViewController(nibName: "Nib", bundle: nil)
    controller.addChild(child)
    let set = ArchiveRecorder.written(controller)
    check(set["UITitle"] as? String == "T" && (set["UITabBarItem"] as? UITabBarItem)?.tag == 3
          && (set["UINavigationItem"] as? UINavigationItem)?.title == "nav", "a controller writes its title and bar items")
    check((set["UIToolbarItems"] as? [UIBarButtonItem])?.count == 1 && (set["UIChildViewControllers"] as? [UIViewController])?.first === child,
          "its toolbar items and children")
    check(set["UIDefinesPresentationContext"] as? Bool == true && set["UIProvidesPresentationContextTransitionStyle"] as? Bool == true
          && integer(set, "UIModalPresentationStyle") == 2 && set["UIHidesBottomBarWhenPushed"] as? Bool == true,
          "its presentation flags and style")
    check(set["UIPreferredContentSize"] as? String == "{10, 20}" && set["UIRestorationIdentifier"] as? String == "r"
          && integer(set, "UIKeyEdgesForExtendedLayout") == 0 && integer(set, "UIKeyExtendedLayoutIncludesOpaqueBars") == 1,
          "its size, restoration identifier and layout values")

    child.modalTransitionStyle = .flipHorizontal
    child.edgesForExtendedLayout = .top
    child.automaticallyAdjustsScrollViewInsets = false
    child.addKeyCommand(UIKeyCommand(input: "a", modifierFlags: .command, action: #selector(UIResponder.copy(_:))))
    let childValues = ArchiveRecorder.written(child)
    check(childValues["UINibName"] as? String == "Nib" && childValues["cond:UIParentViewController"] as AnyObject? === controller,
          "a child writes its nib name and its parent as a conditional object")
    check(integer(childValues, "UIModalTransitionStyle") == 1 && integer(childValues, "UIKeyEdgesForExtendedLayout") == 1
          && (childValues["UIAddedKeyCommands"] as? [UIKeyCommand])?.count == 1, "its transition style, edges and key commands")
    check(childValues["UIKeyAutomaticallyAdjustsScrollViewInsets"] == nil, "and no inset flag once that is cleared")

    // Reading.
    let item = UITabBarItem(title: "x", image: nil, tag: 4)
    let read = UIViewController(coder: ArchiveTable([
        "UITitle": "T", "UIModalPresentationStyle": 2, "UIModalTransitionStyle": 2, "UIKeyEdgesForExtendedLayout": 0,
        "UIKeyExtendedLayoutIncludesOpaqueBars": 1, "UIPreferredContentSize": "{10, 20}", "UIHidesBottomBarWhenPushed": true,
        "UIDefinesPresentationContext": true, "UIToolbarItems": [UIBarButtonItem()], "UIChildViewControllers": [UIViewController()],
        "UITabBarItem": item, "UINavigationItem": UINavigationItem(title: "n"), "UIRestorationIdentifier": "r",
        "UIKeyAutomaticallyAdjustsScrollViewInsets": 1,
    ]))
    if let read {
        check(read.title == "T" && read.modalPresentationStyle == .formSheet && read.modalTransitionStyle == .crossDissolve
              && read.edgesForExtendedLayout == [] && read.extendedLayoutIncludesOpaqueBars, "a controller reads its styles and layout values")
        check(read.preferredContentSize == CGSize(width: 10, height: 20) && read.hidesBottomBarWhenPushed && read.definesPresentationContext
              && read.restorationIdentifier == "r" && read.automaticallyAdjustsScrollViewInsets, "its size, flags and identifier")
        check(read.toolbarItems?.count == 1 && read.tabBarItem === item && read.navigationItem.title == "n", "its bar items")
        // QUIRK (UIViewController+Archiving.swift): the listed children do not get their parent from the list.
        check(read.children.count == 1 && read.children.first?.parent == nil, "its children, which keep no parent from the list")
        check(!read.isViewLoaded, "and no view")
    } else { check(false, "a controller from a table") }
    let bare = UIViewController(coder: ArchiveTable([:]))
    // QUIRK (UIViewController+Archiving.swift): a missing inset flag reads as set, so a cleared one is lost.
    check(bare?.automaticallyAdjustsScrollViewInsets == true && bare?.modalPresentationStyle == UIViewController().modalPresentationStyle
          && bare?.title == nil, "a controller read from an empty archive has a new controller's values")
    check(UIViewController(coder: ArchiveTable(["UIKeyAutomaticallyAdjustsScrollViewInsets": 0]))?.automaticallyAdjustsScrollViewInsets == false,
          "and the inset flag cleared when the archive says so")
    let cleared = UIViewController()
    cleared.automaticallyAdjustsScrollViewInsets = false
    check(archivedRoundTrip(cleared)?.automaticallyAdjustsScrollViewInsets == true, "a cleared inset flag comes back set")

    // Through NSKeyedArchiver, the parent comes back from the child's own archive.
    let parent = UIViewController()
    parent.title = "P"
    parent.addChild(UIViewController())
    if let back = archivedRoundTrip(parent) {
        check(back.title == "P" && back.children.count == 1 && back.children.first?.parent === back, "a parent and child come back together")
    } else { check(false, "a controller round trip") }
}

private func runNavigationArchiveTests() {
    let plain = ArchiveRecorder.written(UINavigationController())
    check(plain["UIWantsFullScreenLayout"] as? Bool == true && (plain["UINavigationControllerTransitionGap"] as? Double) == 20,
          "a navigation controller writes its full-screen flag and transition gap")
    check(plain["UINavigationBarHidden"] == nil && plain["UIToolbarShown"] == nil && plain["UIViewControllers"] == nil,
          "and leaves out the flags at their defaults and the stack")

    let navigation = UINavigationController(rootViewController: UIViewController())
    navigation.pushViewController(UIViewController(), animated: false)
    navigation.setNavigationBarHidden(true, animated: false)
    navigation.setToolbarHidden(false, animated: false)
    navigation.hidesBarsOnTap = true
    navigation.hidesBarsOnSwipe = true
    navigation.hidesBarsWhenKeyboardAppears = true
    navigation.hidesBarsWhenVerticallyCompact = true
    let set = ArchiveRecorder.written(navigation)
    check((set["UIChildViewControllers"] as? [UIViewController])?.count == 2 && set["UINavigationBar"] is UINavigationBar,
          "the stack is written as the children, with the bar")
    check(set["UINavigationBarHidden"] as? Bool == true && set["UIToolbarShown"] as? Bool == true
          && set["UINavigationControllerHidesBarsOnTap"] as? Bool == true && set["UINavigationControllerCondensesBarsOnSwipe"] as? Bool == true
          && set["UINavigationControllerCondensesBarsWhenKeyboardAppears"] as? Bool == true
          && set["UINavigationControllerHidesBarsWhenVerticallyCompact"] as? Bool == true, "and the flags that are set")

    let root = UIViewController(), second = UIViewController()
    if let read = UINavigationController(coder: ArchiveTable([
        "UIViewControllers": [root, second], "UIChildViewControllers": [root, second], "UINavigationBarHidden": true,
        "UIToolbarShown": true, "UINavigationControllerHidesBarsOnTap": true,
    ])) {
        check(read.viewControllers.count == 2 && read.children.count == 2 && read.topViewController === second,
              "a navigation controller reads its stack")
        check(read.isNavigationBarHidden && !read.isToolbarHidden && read.hidesBarsOnTap && !read.hidesBarsOnSwipe,
              "and its flags")
        check(read.navigationBar.items?.count == 2, "its bar shows the stack's items")
    } else { check(false, "a navigation controller from a table") }
    let onlyChildren = UINavigationController(coder: ArchiveTable(["UIChildViewControllers": [UIViewController()]]))
    check(onlyChildren?.viewControllers.count == 1 && onlyChildren?.children.count == 1, "with no list, the children are the stack")
    check(UINavigationController(coder: ArchiveTable([:]))?.isToolbarHidden == true, "the toolbar is hidden unless the archive shows it")

    if let back = archivedRoundTrip(navigation) {
        check(back.viewControllers.count == 2 && back.children.count == 2 && back.children.first?.parent === back,
              "a navigation controller comes back with its stack")
        check(back.navigationBar.items?.count == 2 && !back.isToolbarHidden && back.isNavigationBarHidden, "its bar items and flags")
    } else { check(false, "a navigation controller round trip") }
}

private func runTabArchiveTests() {
    let plain = ArchiveRecorder.written(UITabBarController())
    check(plain["UITabBar"] is UITabBar && plain["UIViewControllers"] == nil, "a tab bar controller always writes its bar")

    let tabs = UITabBarController()
    tabs.viewControllers = [UIViewController(), UIViewController()]
    tabs.selectedIndex = 1
    let set = ArchiveRecorder.written(tabs)
    check((set["UIViewControllers"] as? [UIViewController])?.count == 2 && (set["UICustomizableViewControllers"] as? [UIViewController])?.count == 2
          && set["UISelectedIndex"] == nil, "and its tabs, but not the selection")

    let a = UIViewController(), b = UIViewController()
    a.title = "A"
    if let read = UITabBarController(coder: ArchiveTable(["UIViewControllers": [a, b], "UIChildViewControllers": [a, b], "UISelectedIndex": 1])) {
        // QUIRK (UITabBarController.swift): the rearrangeable tabs and the bar's items are the archive's own.
        check(read.viewControllers?.count == 2 && read.children.count == 2 && read.customizableViewControllers == nil,
              "a tab bar controller reads its tabs, and no rearrangeable ones unless they are listed")
        check(read.selectedIndex == NSNotFound && read.selectedViewController == nil, "and selects none of them")
        check(read.tabBar.items == nil, "its bar has no items the archive did not give it")
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 300))
        window.rootViewController = read
        window.makeKeyAndVisible()
        check(read.selectedIndex == 0 && read.selectedViewController === a, "the first tab is selected as it appears")
        check(read.tabBar.items?.count == 2, "and the bar then shows the tabs' items")
        window.isHidden = true
    } else { check(false, "a tab bar controller from a table") }

    if let listed = UITabBarController(coder: ArchiveTable(["UIViewControllers": [a, b], "UICustomizableViewControllers": [a]])) {
        check(listed.customizableViewControllers?.count == 1, "the rearrangeable tabs are the ones the archive lists")
    } else { check(false, "a tab bar controller from a table listing rearrangeable tabs") }

    if let back = archivedRoundTrip(tabs) {
        check(back.viewControllers?.count == 2 && back.children.first?.parent === back && back.tabBar.items?.count == 2,
              "a tab bar controller comes back with its tabs")
    } else { check(false, "a tab bar controller round trip") }
}

private func runSplitSearchAlertArchiveTests() {
    let plain = ArchiveRecorder.written(UISplitViewController())
    check(integer(plain, "UISplitViewControllerPrimaryEdge") == 0 && plain["UISplitViewControllerPresentsWithGesture"] as? Bool == true
          && plain["UISplitViewControllerShowsSecondaryOnlyButton"] as? Bool == false && integer(plain, "UISplitViewControllerStyle") == 0
          && integer(plain, "UISplitViewControllerPrimaryBackgroundStyle") == 1
          && plain["UISplitViewControllerUsesExtraWidePrimaryColumn"] as? Bool == false,
          "a split view controller always writes its edge, flags, style and background")
    check(plain["UISplitViewControllerPreferredDisplayMode"] == nil && plain["UISplitViewControllerMaximumPrimaryColumnWidth"] == nil,
          "and leaves out what is automatic")
    let split = UISplitViewController(style: .doubleColumn)
    split.preferredDisplayMode = .oneBesideSecondary
    split.presentsWithGesture = false
    split.preferredPrimaryColumnWidthFraction = 0.4
    split.maximumPrimaryColumnWidth = 300
    split.minimumPrimaryColumnWidth = 100
    split.primaryEdge = .trailing
    split.showsSecondaryOnlyButton = true
    let set = ArchiveRecorder.written(split)
    check(integer(set, "UISplitViewControllerPreferredDisplayMode") == 2 && (set["UISplitViewControllerPreferredPrimaryColumnWidthFraction"] as? Double) == 0.4
          && (set["UISplitViewControllerMaximumPrimaryColumnWidth"] as? Double) == 300 && (set["UISplitViewControllerMinimumPrimaryColumnWidth"] as? Double) == 100,
          "a split view controller writes its display mode and widths")
    check(integer(set, "UISplitViewControllerPrimaryEdge") == 1 && set["UISplitViewControllerPresentsWithGesture"] as? Bool == false
          && integer(set, "UISplitViewControllerStyle") == 1, "its edge, flag and style")
    if let read = UISplitViewController(coder: ArchiveTable(["UIChildViewControllers": [UIViewController(), UIViewController()],
                                                            "UISplitViewControllerStyle": 1, "UISplitViewControllerPrimaryEdge": 1,
                                                            "UISplitViewControllerMaximumPrimaryColumnWidth": 250.0])) {
        check(read.style == .doubleColumn && read.viewControllers.count == 2 && read.children.count == 2, "a split view controller reads its style and columns")
        check(read.primaryEdge == .trailing && read.maximumPrimaryColumnWidth == 250 && read.preferredDisplayMode == .automatic, "and its values")
    } else { check(false, "a split view controller from a table") }

    let search = ArchiveRecorder.written(UISearchController(searchResultsController: nil))
    check(search["UISearchControllerSearchBar"] is UISearchBar && integer(search, "UISearchControllerModalPresentationStyle") == 4
          && search["UISearchControllerObscuresBackgroundDuringPresentation"] as? Bool == false
          && search["UISearchControllerAutomaticallyShowsSearchResultsController"] as? Bool == true
          && integer(search, "UISearchControllerScopeBarActivation") == 1 && search["UISearchControllerResultsController"] == nil,
          "a search controller writes its bar, style and flags")
    let results = UIViewController()
    let configured = UISearchController(searchResultsController: results)
    configured.automaticallyShowsSearchResultsController = false
    configured.showsSearchResultsController = true
    let configuredValues = ArchiveRecorder.written(configured)
    check(configuredValues["UISearchControllerResultsController"] as AnyObject? === results
          && configuredValues["UISearchControllerShowsSearchResultsController"] as? Bool == true, "and its results controller")
    let bar = UISearchBar()
    if let read = UISearchController(coder: ArchiveTable(["UISearchControllerSearchBar": bar, "UISearchControllerResultsController": results,
                                                         "UISearchControllerObscuresBackgroundDuringPresentation": true,
                                                         "UISearchControllerHidesNavigationBarDuringPresentation": true])) {
        check(read.searchBar === bar && read.searchResultsController === results && read.obscuresBackgroundDuringPresentation
              && read.hidesNavigationBarDuringPresentation && read.modalPresentationStyle == .custom, "a search controller reads its bar and flags")
    } else { check(false, "a search controller from a table") }
    // QUIRK (UISearchController.swift): showing the scope buttons by itself is the activation being anything
    // but manual, and that is how an archive keeps it.
    let scoped = UISearchController(searchResultsController: nil)
    scoped.automaticallyShowsScopeBar = true
    check(scoped.scopeBarActivation == .automatic && integer(ArchiveRecorder.written(scoped), "UISearchControllerScopeBarActivation") == 0
          && ArchiveRecorder.written(scoped)["UISearchControllerAutomaticallyShowsScopeBar"] == nil,
          "a search controller showing its scope bar by itself writes the automatic activation, and no flag")
    if let back = archivedRoundTrip(scoped) {
        check(back.automaticallyShowsScopeBar && back.scopeBarActivation == .automatic, "and comes back showing it by itself")
    } else { check(false, "a search controller round trip") }
    scoped.automaticallyShowsScopeBar = false
    check(scoped.scopeBarActivation == .manual && archivedRoundTrip(scoped)?.automaticallyShowsScopeBar == false,
          "turned off, the activation is manual, and it comes back off")
    for (activation, automatic) in [(UISearchController.ScopeBarActivation.automatic, true), (.manual, false), (.onTextEntry, true), (.onSearchActivation, true)] {
        scoped.scopeBarActivation = activation
        let back = archivedRoundTrip(scoped)
        check(scoped.automaticallyShowsScopeBar == automatic && back?.scopeBarActivation == activation && back?.automaticallyShowsScopeBar == automatic,
              "activation \(activation.rawValue) shows the scope bar by itself: \(automatic), in an archive too")
    }
    check(UISearchController(coder: ArchiveTable(["UISearchControllerAutomaticallyShowsScopeBar": true]))?.automaticallyShowsScopeBar == false
          && UISearchController(coder: ArchiveTable(["UISearchControllerScopeBarActivation": 2]))?.automaticallyShowsScopeBar == true,
          "only the activation is read")

    let alert = UIAlertController(title: "t", message: "m", preferredStyle: .alert)
    alert.addAction(UIAlertAction(title: "x", style: .default))
    let alertValues = ArchiveRecorder.written(alert)
    check(alertValues["UITitle"] as? String == "t" && integer(alertValues, "UIModalPresentationStyle") == 4 && alertValues["UIMessage"] == nil,
          "an alert writes only a controller's values")
    if let back = archivedRoundTrip(alert) {
        // QUIRK (UIAlertController.swift): an alert read back is an action sheet, with no message or actions.
        check(back.title == "t" && back.message == nil && back.preferredStyle == .actionSheet && back.actions.isEmpty,
              "an alert comes back with its title only, as an action sheet")
    } else { check(false, "an alert round trip") }
}

/// A controller that keeps the appearance messages it gets, in order.
private final class AppearanceRecordingController: UIViewController {
    var events: [String] = []
    override func viewDidLoad() {
        super.viewDidLoad()
        events.append("load")
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        events.append("willAppear")
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        events.append("didAppear")
    }
}

private func runWindowAndConfigurationArchiveTests() {
    // The system's windows need a running application; these values were recorded inside one.
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 50, height: 60))
    let plain = ArchiveRecorder.written(window)
    check(plain["UIHidden"] as? Bool == true && plain["UIResizesToFullScreen"] == nil && plain["cond:UIRootViewController"] == nil,
          "a hidden window writes a view's values")
    let root = UIViewController()
    window.rootViewController = root
    check(ArchiveRecorder.written(window)["cond:UIRootViewController"] as AnyObject? === root, "and its root controller as a conditional object")
    window.rootViewController = nil
    // A controller whose view no window has loaded yet.
    let archivedRoot = UIViewController()
    if let read = UIWindow(coder: ArchiveTable(["UIResizesToFullScreen": true, "UIRootViewController": archivedRoot,
                                                "UIBounds": "{{0, 0}, {50, 60}}", "UICenter": "{25, 30}"])) {
        check(!read.isHidden && read.rootViewController === archivedRoot && read.windowLevel == .normal && read.frame == CGRect(x: 0, y: 0, width: 50, height: 60),
              "a window read from an archive is shown, keeps its frame and has its root controller")
        check(ArchiveRecorder.written(read)["UIResizesToFullScreen"] as? Bool == true, "and writes the full-screen flag back")
        check(!archivedRoot.isViewLoaded, "the root's view waits for the window to be shown")
        read.makeKeyAndVisible()
        check(archivedRoot.viewIfLoaded?.superview === read, "then goes in")
        read.isHidden = true
    } else { check(false, "a window from a table") }
    // The root controller of a window read from an archive appears when its view goes in: when the window is
    // made key and visible, hidden in the archive or not, when a hidden one is shown, and when a shown one is
    // laid out. The system's windows need a running application, so this part checks our windows only.
    let appearance = ["load", "willAppear", "didAppear"]
    func archivedWindow(hidden: Bool, _ show: (UIWindow) -> Void) -> (UIWindow, AppearanceRecordingController)? {
        let controller = AppearanceRecordingController()
        var table: [String: Any] = ["UIRootViewController": controller, "UIBounds": "{{0, 0}, {50, 60}}", "UICenter": "{25, 30}"]
        if hidden { table["UIHidden"] = true }
        guard let window = UIWindow(coder: ArchiveTable(table)) else { return nil }
        guard window.isHidden == hidden, controller.events.isEmpty, !controller.isViewLoaded else { return nil }
        show(window)
        finishChanges()
        return (window, controller)
    }
    let shows: [(String, Bool, (UIWindow) -> Void)] = [
        ("a shown archived window made key and visible", false, { $0.makeKeyAndVisible() }),
        ("a hidden archived window made key and visible", true, { $0.makeKeyAndVisible() }),
        ("a hidden archived window shown", true, { $0.isHidden = false }),
        ("a shown archived window laid out", false, { $0.setNeedsLayout(); $0.layoutIfNeeded() }),
    ]
    for (name, hidden, show) in shows {
        guard let (shown, controller) = archivedWindow(hidden: hidden, show) else { check(false, "\(name): the window from a table"); continue }
        check(controller.events == appearance && controller.viewIfLoaded?.superview === shown && controller.viewIfLoaded?.frame == shown.bounds,
              "\(name): its root's view goes in and the root appears \(controller.events)")
        shown.makeKeyAndVisible()
        shown.isHidden = true
        shown.isHidden = false
        shown.layoutIfNeeded()
        check(controller.events.filter { $0 == "willAppear" }.count == 1 && controller.events.filter { $0 == "load" }.count == 1,
              "\(name): and appears once only")
        shown.isHidden = true
    }
    if let (hiddenWindow, controller) = archivedWindow(hidden: true, { $0.setNeedsLayout(); $0.layoutIfNeeded() }) {
        check(controller.events.isEmpty && !controller.isViewLoaded, "a hidden archived window laid out leaves its root's view out")
        hiddenWindow.rootViewController = nil
    } else { check(false, "a hidden window from a table") }
    // A tab bar controller read from an archive selects its first tab when it appears, so in a shown window too.
    let firstTab = UIViewController(), tabRoot = UITabBarController()
    tabRoot.viewControllers = [firstTab, UIViewController()]
    if let tabs = archivedRoundTrip(tabRoot),
       let tabWindow = UIWindow(coder: ArchiveTable(["UIRootViewController": tabs, "UIBounds": "{{0, 0}, {50, 60}}", "UICenter": "{25, 30}"])) {
        tabWindow.makeKeyAndVisible()
        check(tabs.selectedIndex == 0 && tabs.selectedViewController === tabs.viewControllers?.first,
              "an archived tab bar controller in a shown archived window selects its first tab")
        tabWindow.isHidden = true
    } else { check(false, "a tab bar controller in a window from a table") }

    let traits = UITraitCollection(userInterfaceStyle: .dark)
    let configuration = UIImage.SymbolConfiguration(pointSize: 20).withTraitCollection(traits)
    let values = ArchiveRecorder.written(configuration)
    check((values["UITraitCollection"] as? UITraitCollection)?.userInterfaceStyle == .dark && (values["UIPointSize"] as? Double) == 20,
          "a configuration writes its traits")
    let localized = ArchiveRecorder.written(UIImage.Configuration(locale: Locale(identifier: "fr")))
    check((localized["NSLocale"] as? Locale)?.identifier == "fr", "and its locale")
    if let data = try? NSKeyedArchiver.archivedData(withRootObject: UIImage.Configuration(traitCollection: traits), requiringSecureCoding: true),
       let back = try? NSKeyedUnarchiver.unarchivedObject(ofClass: UIImage.Configuration.self, from: data) {
        check(back.traitCollection?.userInterfaceStyle == .dark, "a configuration's traits come back from a secure archive")
    } else { check(false, "a configuration round trip") }
}

// MARK: A storyboard compiled by ibtool

// The document uses safe areas, so its views hold no layout guide objects: those are of a private class,
// which this test program would take from the system's UIKit, loaded beside ours by the system's frameworks.

private let storyboardText = """
<?xml version="1.0" encoding="UTF-8"?>
<document type="com.apple.InterfaceBuilder3.CocoaTouch.Storyboard.XIB" version="3.0" toolsVersion="23504" targetRuntime="iOS.CocoaTouch" propertyAccessControl="none" useAutolayout="YES" useTraitCollections="YES" useSafeAreas="YES" colorMatched="YES" initialViewController="nav">
    <dependencies>
        <plugIn identifier="com.apple.InterfaceBuilder.IBCocoaTouchPlugin" version="23506"/>
    </dependencies>
    <scenes>
        <scene sceneID="s1">
            <objects>
                <navigationController storyboardIdentifier="nav" id="nav" sceneMemberID="viewController" toolbarHidden="NO" hidesBarsOnSwipe="YES">
                    <navigationBar key="navigationBar" contentMode="scaleToFill" id="nb1" barStyle="black">
                        <rect key="frame" x="0.0" y="0.0" width="320" height="44"/>
                        <autoresizingMask key="autoresizingMask"/>
                    </navigationBar>
                    <toolbar key="toolbar" opaque="NO" clearsContextBeforeDrawing="NO" contentMode="scaleToFill" id="tb1">
                        <rect key="frame" x="0.0" y="436" width="320" height="44"/>
                        <autoresizingMask key="autoresizingMask"/>
                    </toolbar>
                    <connections>
                        <segue destination="root" kind="relationship" relationship="rootViewController" id="r1"/>
                    </connections>
                </navigationController>
                <placeholder placeholderIdentifier="IBFirstResponder" id="fr1" sceneMemberID="firstResponder"/>
            </objects>
        </scene>
        <scene sceneID="s2">
            <objects>
                <viewController storyboardIdentifier="root" title="RootTitle" id="root" sceneMemberID="viewController" hidesBottomBarWhenPushed="YES">
                    <view key="view" contentMode="scaleToFill" id="rv">
                        <rect key="frame" x="0.0" y="0.0" width="320" height="480"/>
                        <subviews>
                            <textField opaque="NO" contentMode="scaleToFill" contentHorizontalAlignment="left" contentVerticalAlignment="center" text="Hello" placeholder="Place" textAlignment="center" borderStyle="roundedRect" clearButtonMode="always" minimumFontSize="11" adjustsFontSizeToFit="YES" id="tf">
                                <rect key="frame" x="10" y="10" width="200" height="34"/>
                                <fontDescription key="fontDescription" type="system" pointSize="14"/>
                                <textInputTraits key="textInputTraits" autocorrectionType="no" keyboardType="emailAddress" returnKeyType="done" secureTextEntry="YES"/>
                            </textField>
                            <textView clipsSubviews="YES" multipleTouchEnabled="YES" contentMode="scaleToFill" editable="NO" text="Body" textAlignment="natural" id="tv">
                                <rect key="frame" x="10" y="50" width="200" height="100"/>
                                <fontDescription key="fontDescription" type="system" pointSize="15"/>
                                <textInputTraits key="textInputTraits" autocapitalizationType="sentences"/>
                                <dataDetectorType key="dataDetectorTypes" link="YES"/>
                            </textView>
                            <searchBar contentMode="redraw" text="Find" placeholder="Search here" prompt="Prompt" showsCancelButton="YES" id="sbar">
                                <rect key="frame" x="0.0" y="160" width="320" height="56"/>
                                <textInputTraits key="textInputTraits" keyboardType="webSearch"/>
                                <scopeButtonTitles>
                                    <string>One</string>
                                    <string>Two</string>
                                </scopeButtonTitles>
                            </searchBar>
                            <toolbar opaque="NO" clearsContextBeforeDrawing="NO" contentMode="scaleToFill" barStyle="black" id="tb2">
                                <rect key="frame" x="0.0" y="220" width="320" height="44"/>
                                <items>
                                    <barButtonItem title="Item" id="bbi"/>
                                </items>
                            </toolbar>
                            <navigationBar contentMode="scaleToFill" id="nb2">
                                <rect key="frame" x="0.0" y="270" width="320" height="44"/>
                                <items>
                                    <navigationItem title="BarTitle" id="ni2"/>
                                </items>
                            </navigationBar>
                            <tabBar contentMode="scaleToFill" itemPositioning="centered" id="tabb">
                                <rect key="frame" x="0.0" y="320" width="320" height="49"/>
                                <items>
                                    <tabBarItem title="A" id="tbi1"/>
                                    <tabBarItem tag="2" title="B" id="tbi2"/>
                                </items>
                            </tabBar>
                        </subviews>
                    </view>
                    <navigationItem key="navigationItem" title="NavTitle" id="ni"/>
                </viewController>
                <placeholder placeholderIdentifier="IBFirstResponder" id="fr2" sceneMemberID="firstResponder"/>
            </objects>
        </scene>
        <scene sceneID="s3">
            <objects>
                <tabBarController storyboardIdentifier="tabs" id="tabs" sceneMemberID="viewController">
                    <tabBar key="tabBar" contentMode="scaleToFill" id="tbar">
                        <rect key="frame" x="0.0" y="431" width="320" height="49"/>
                        <autoresizingMask key="autoresizingMask"/>
                    </tabBar>
                    <connections>
                        <segue destination="c1" kind="relationship" relationship="viewControllers" id="r2"/>
                        <segue destination="c2" kind="relationship" relationship="viewControllers" id="r3"/>
                    </connections>
                </tabBarController>
                <placeholder placeholderIdentifier="IBFirstResponder" id="fr3" sceneMemberID="firstResponder"/>
            </objects>
        </scene>
        <scene sceneID="s4">
            <objects>
                <viewController id="c1" sceneMemberID="viewController">
                    <view key="view" contentMode="scaleToFill" id="c1v">
                        <rect key="frame" x="0.0" y="0.0" width="320" height="480"/>
                    </view>
                    <tabBarItem key="tabBarItem" title="First" id="c1t"/>
                </viewController>
                <placeholder placeholderIdentifier="IBFirstResponder" id="fr4" sceneMemberID="firstResponder"/>
            </objects>
        </scene>
        <scene sceneID="s5">
            <objects>
                <viewController id="c2" sceneMemberID="viewController">
                    <view key="view" contentMode="scaleToFill" id="c2v">
                        <rect key="frame" x="0.0" y="0.0" width="320" height="480"/>
                    </view>
                    <tabBarItem key="tabBarItem" title="Second" tag="5" id="c2t"/>
                </viewController>
                <placeholder placeholderIdentifier="IBFirstResponder" id="fr5" sceneMemberID="firstResponder"/>
            </objects>
        </scene>
        <scene sceneID="s6">
            <objects>
                <splitViewController storyboardIdentifier="split" id="split" sceneMemberID="viewController">
                    <connections>
                        <segue destination="c1" kind="relationship" relationship="masterViewController" id="r4"/>
                        <segue destination="c2" kind="relationship" relationship="detailViewController" id="r5"/>
                    </connections>
                </splitViewController>
                <placeholder placeholderIdentifier="IBFirstResponder" id="fr6" sceneMemberID="firstResponder"/>
            </objects>
        </scene>
    </scenes>
</document>
"""

/// Runs a tool with its output discarded; whether it succeeded. Foundation's Process is not in Mac Catalyst.
private func runQuietly(_ arguments: [String]) -> Bool {
    var actions: posix_spawn_file_actions_t?
    posix_spawn_file_actions_init(&actions)
    defer { posix_spawn_file_actions_destroy(&actions) }
    posix_spawn_file_actions_addopen(&actions, 1, "/dev/null", O_WRONLY, 0)
    posix_spawn_file_actions_addopen(&actions, 2, "/dev/null", O_WRONLY, 0)
    var argv = arguments.map { strdup($0) } + [nil]
    defer { argv.forEach { free($0) } }
    var pid: pid_t = 0
    guard posix_spawnp(&pid, arguments[0], &actions, nil, &argv, environ) == 0 else { return false }
    var status: Int32 = 0
    waitpid(pid, &status, 0)
    return status == 0
}

/// The storyboard compiled into a bundle in a temporary directory; nil when ibtool cannot.
private func compiledArchiveStoryboard() -> UIStoryboard? {
    let root = NSTemporaryDirectory() + "UIKitArchiveTests-\(getpid())"
    try? FileManager.default.createDirectory(atPath: root, withIntermediateDirectories: true)
    let source = root + "/Archives.storyboard"
    guard (try? storyboardText.write(toFile: source, atomically: true, encoding: .utf8)) != nil,
          runQuietly(["xcrun", "ibtool", "--compile", root + "/Archives.storyboardc", source, "--target-device", "ipad",
                      "--minimum-deployment-target", "18.0"]),
          let bundle = Bundle(path: root) else { return nil }
    return UIStoryboard(name: "Archives", bundle: bundle)
}

/// The environment variable that says the machine has no working ibtool, and lets the storyboard tests be skipped.
private let withoutInterfaceBuilderVariable = "UIKIT_TESTS_WITHOUT_IBTOOL"

private func runStoryboardArchiveTests() {
    guard let storyboard = compiledArchiveStoryboard() else {
        // Reading archives ibtool made is checked nowhere else, so a machine without it fails, unless it says
        // that it has none.
        if getenv(withoutInterfaceBuilderVariable) != nil {
            print("skip: storyboard archive tests need ibtool, and \(withoutInterfaceBuilderVariable) is set")
        } else {
            check(false, "ibtool could not compile the storyboard; set \(withoutInterfaceBuilderVariable) to leave the storyboard archive tests out")
        }
        return
    }
    guard let navigation = storyboard.instantiateViewController(withIdentifier: "nav") as? UINavigationController else {
        return check(false, "a navigation controller from a storyboard")
    }
    check(navigation.viewControllers.count == 1 && navigation.topViewController?.title == "RootTitle"
          && navigation.topViewController?.parent === navigation, "a storyboard's navigation controller has its root controller")
    check(navigation.navigationBar.barStyle == .black && !navigation.isToolbarHidden && navigation.hidesBarsOnSwipe && navigation.hidesBarsOnTap,
          "its bars and flags, swiping also turning on the tap")
    check(navigation.navigationBar.items?.map(\.title) == ["NavTitle"] && navigation.topViewController?.hidesBottomBarWhenPushed == true,
          "its bar shows the root's item")

    guard let root = navigation.topViewController, let content = root.view else { return check(false, "the root's view") }
    let views = content.subviews
    if let field = views.compactMap({ $0 as? UITextField }).first {
        check(field.text == "Hello" && field.placeholder == "Place" && field.textAlignment == .center && field.borderStyle == .roundedRect
              && field.clearButtonMode == .always, "a storyboard's text field has its text, placeholder and border")
        check(field.minimumFontSize == 11 && field.adjustsFontSizeToFitWidth && field.font?.pointSize == 14
              && field.frame == CGRect(x: 10, y: 10, width: 200, height: 34), "its font sizes and frame")
        check(field.autocorrectionType == .no && field.keyboardType == .emailAddress && field.returnKeyType == .done
              && field.isSecureTextEntry && field.autocapitalizationType == .none, "and its input traits")
    } else { check(false, "a storyboard's text field") }
    if let text = views.compactMap({ $0 as? UITextView }).first {
        check(text.text == "Body" && !text.isEditable && text.isSelectable && text.font?.pointSize == 15
              && text.dataDetectorTypes == .link && text.autocapitalizationType == .sentences, "a storyboard's text view")
    } else { check(false, "a storyboard's text view") }
    if let search = views.compactMap({ $0 as? UISearchBar }).first {
        check(search.text == "Find" && search.placeholder == "Search here" && search.prompt == "Prompt" && search.showsCancelButton
              && search.scopeButtonTitles == ["One", "Two"] && !search.showsScopeBar && search.isTranslucent, "a storyboard's search bar")
    } else { check(false, "a storyboard's search bar") }
    if let toolbar = views.compactMap({ $0 as? UIToolbar }).first {
        check(toolbar.barStyle == .black && toolbar.items?.map(\.title) == ["Item"] && toolbar.isTranslucent, "a storyboard's toolbar")
    } else { check(false, "a storyboard's toolbar") }
    if let bar = views.compactMap({ $0 as? UINavigationBar }).first {
        check(bar.items?.map(\.title) == ["BarTitle"] && bar.isTranslucent, "a storyboard's navigation bar")
    } else { check(false, "a storyboard's navigation bar") }
    if let bar = views.compactMap({ $0 as? UITabBar }).first {
        check(bar.items?.map(\.title) == ["A", "B"] && bar.items?.map(\.tag) == [0, 2] && bar.itemPositioning == .centered
              && bar.isTranslucent && bar.selectedItem == nil, "a storyboard's tab bar")
    } else { check(false, "a storyboard's tab bar") }

    guard let tabs = storyboard.instantiateViewController(withIdentifier: "tabs") as? UITabBarController else {
        return check(false, "a tab bar controller from a storyboard")
    }
    check(tabs.viewControllers?.map { $0.tabBarItem.title } == ["First", "Second"] && tabs.children.allSatisfy { $0.parent === tabs }
          && tabs.selectedIndex == NSNotFound && tabs.tabBar.items?.count == 2, "a storyboard's tab bar controller")
    if let split = storyboard.instantiateViewController(withIdentifier: "split") as? UISplitViewController {
        check(split.viewControllers.count == 2 && split.children.count == 2 && split.style == .unspecified, "a storyboard's split view controller")
    } else { check(false, "a split view controller from a storyboard") }
}
