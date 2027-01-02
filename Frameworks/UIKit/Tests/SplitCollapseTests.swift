import Foundation
import UIKit

// How a split view shows one column at a time in a compact width and goes back to several, by overriding its size class.
// "(system)" marks what was observed on Mac Catalyst 27.0. Showing the first column alone stops the program there, and so
// does a classic split view once it has collapsed: what those do here is what the documentation says.

private final class Chooser: NSObject, UISplitViewControllerDelegate {
    var log: [String] = [], top: UISplitViewController.Column?, mode: UISplitViewController.DisplayMode?, merges = false
    /// What the delegate does as it is asked something, or is told that a column hides.
    var work: ((UISplitViewController) -> Void)?
    func splitViewController(_ svc: UISplitViewController, topColumnForCollapsingToProposedTopColumn proposed: UISplitViewController.Column) -> UISplitViewController.Column {
        log.append("top \(proposed.rawValue)"); work?(svc); return top ?? proposed
    }
    func splitViewController(_ svc: UISplitViewController, displayModeForExpandingToProposedDisplayMode proposed: UISplitViewController.DisplayMode) -> UISplitViewController.DisplayMode {
        log.append("mode \(proposed.rawValue)"); work?(svc); return mode ?? proposed
    }
    func splitViewControllerDidCollapse(_ svc: UISplitViewController) { log.append("didCollapse") }
    func splitViewControllerDidExpand(_ svc: UISplitViewController) { log.append("didExpand") }
    func splitViewController(_ svc: UISplitViewController, willShow column: UISplitViewController.Column) { log.append("willShow \(column.rawValue)") }
    func splitViewController(_ svc: UISplitViewController, willHide column: UISplitViewController.Column) { log.append("willHide \(column.rawValue)"); work?(svc) }
    func splitViewController(_ split: UISplitViewController, collapseSecondary secondary: UIViewController, onto primary: UIViewController) -> Bool { log.append("collapse"); return merges }
    func splitViewController(_ split: UISplitViewController, separateSecondaryFrom primary: UIViewController) -> UIViewController? { log.append("separate"); return nil }
    func take() -> [String] { defer { log = [] }; return log }
}

@MainActor private func collapsible(_ title: String) -> UIViewController { let page = UIViewController(); page.title = title; return page }

@MainActor func runSplitCollapseTests() {
    guard #available(iOS 26.0, macCatalyst 26.0, *) else { return }
    let animates = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer { UIView.setAnimationsEnabled(animates) }
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 1000, height: 700)), chooser = Chooser()
    window.makeKeyAndVisible()
    finishChanges()
    defer { window.isHidden = true }
    func split(_ columns: [(UISplitViewController.Column, UIViewController)], triple: Bool = false) -> UISplitViewController {
        let split = UISplitViewController(style: triple ? .tripleColumn : .doubleColumn)
        for (column, page) in columns { split.setViewController(page, for: column) }
        split.delegate = chooser
        window.rootViewController = split
        finishChanges()
        window.layoutIfNeeded()
        _ = chooser.take()
        return split
    }
    func set(_ split: UIViewController, _ sizeClass: UIUserInterfaceSizeClass) { split.traitOverrides.horizontalSizeClass = sizeClass; window.layoutIfNeeded() }
    /// The titles of the stack that has the columns.
    func stack(_ split: UISplitViewController) -> String {
        ((split.children.first as? UINavigationController)?.viewControllers ?? []).map { ($0 as? UINavigationController)?.viewControllers.first?.title ?? $0.title ?? "-" }.joined()
    }

    var primary = collapsible("P"), secondary = collapsible("S")
    let nav = UINavigationController(rootViewController: secondary)
    nav.pushViewController(collapsible("T"), animated: false)
    finishChanges()
    let two = split([(.primary, primary), (.secondary, nav)])
    set(two, .compact)
    var log = chooser.take()
    check(log.first == "top 2" && log.last == "didCollapse" && log.contains("willHide 0") && log.contains("willShow 2"), "the delegate is asked which column is on top, and told (system): \(log)")
    check(two.isCollapsed && two.children.count == 1 && two.viewControllers.count == 1 && stack(two) == "PS", "the columns are on the first one's navigation controller (system): \(stack(two))")
    check(nav.parent === primary.navigationController && nav.viewControllers.count == 2, "as the navigation controllers they have (system)")
    check(two.isShowing(.secondary) && !two.isShowing(.primary) && two.displayMode == .oneBesideSecondary, "only that on top shows (system)")
    guard let outer = primary.navigationController else { return check(false, "the first column has a navigation controller") }
    check(outer.navigationBar.items?.map { $0.title ?? "-" } == ["P", "S", "T"] && nav.navigationBar.isHidden && !outer.navigationBar.isHidden, "one bar has the items of all (system): \(outer.navigationBar.items?.map { $0.title ?? "-" } ?? [])")
    two.view.setNeedsLayout()
    window.layoutIfNeeded()
    check(outer.visibleViewController === nav.topViewController, "what is visible is in the column (system)")
    check(nav.topViewController?.view.window != nil && nav.topViewController?.view.safeAreaInsets.top == outer.navigationBar.frame.maxY, "the content starts under it (system)")
    finishChanges()
    check(outer.navigationBar._compatTapBackButton() && nav.viewControllers.count == 1 && stack(two) == "PS", "its back button goes back in the column")
    finishChanges(0.7)
    check(outer.navigationBar._compatTapBackButton() && stack(two) == "P" && two.isShowing(.primary), "and then to the column before")
    finishChanges(0.7)
    two.show(.secondary)
    check(stack(two) == "PS", "showing a column puts it back (system)")
    finishChanges(0.7)
    two.hide(.secondary)
    check(stack(two) == "P", "and hiding one goes back from it (system)")
    finishChanges(0.7)
    _ = chooser.take()
    set(two, .regular)
    log = chooser.take()
    check(log.first == "mode 2" && log.last == "didExpand", "the delegate is asked for the display mode (system): \(log)")
    check(!two.isCollapsed && two.children.count == 2 && stack(two) == "P" && nav.parent === two && !nav.navigationBar.isHidden && nav.navigationBar.items?.count == 1, "each column is beside the others again (system)")

    // The delegate's choices.
    chooser.mode = .secondaryOnly
    set(two, .compact)
    set(two, .regular)
    check(two.displayMode == .secondaryOnly && !two.isShowing(.primary), "in the display mode it chooses (system)")
    chooser.mode = nil
    chooser.top = .supplementary
    primary = collapsible("P"); secondary = collapsible("S")
    let three = split([(.primary, primary), (.supplementary, collapsible("U")), (.secondary, secondary)], triple: true)
    set(three, .compact)
    check(stack(three) == "PU" && three.isShowing(.supplementary) && three.viewController(for: .secondary) === secondary, "with the top column it chooses (system): \(stack(three))")
    three.showDetailViewController(collapsible("D"), sender: nil)
    finishChanges()
    check(stack(three) == "PUD" && three.viewController(for: .secondary)?.title == "D", "a detail is the secondary column, and shows (system): \(stack(three))")
    three.setViewController(collapsible("E"), for: .secondary)
    finishChanges()
    check(stack(three) == "PUE", "another one takes its place (system): \(stack(three))")
    three.show(.primary)
    finishChanges()
    check(stack(three) == "P", "the first column alone")
    chooser.top = nil
    set(three, .regular)
    check(three.children.count == 3, "all are back")

    // A compact column shows in place of them.
    let four = split([(.primary, collapsible("P")), (.secondary, collapsible("S")), (.compact, collapsible("C"))])
    set(four, .compact)
    log = chooser.take()
    check(log.first == "top 3" && log.contains("willShow 3") && four.children.count == 1 && four.children.first?.title == "C" && four.isShowing(.compact), "the compact column alone (system): \(log)")
    set(four, .regular)
    log = chooser.take()
    check(log.contains("willHide 3") && four.children.count == 2 && !four.isShowing(.compact), "which goes as the others come (system): \(log)")

    // A delegate that changes the split view as it is asked. The system asks once too.
    for (name, work) in [("a column", { $0.setViewController(collapsible("N"), for: .secondary) }), ("the display mode", { $0.preferredDisplayMode = .secondaryOnly }),
                         ("nothing but a layout", { $0.view.setNeedsLayout(); $0.view.layoutIfNeeded() })] as [(String, (UISplitViewController) -> Void)] {
        let five = split([(.primary, collapsible("P")), (.secondary, collapsible("S"))])
        chooser.work = work
        set(five, .compact)
        chooser.work = nil
        log = chooser.take()
        let replaces = name == "a column"
        check(log.filter { $0.hasPrefix("top") } == ["top 2"] && log.filter { $0 == "didCollapse" }.count == 1 && log.filter { $0 == "willHide 0" }.count == 1,
              "asked for the top column a delegate sets \(name), and is asked once (system): \(log)")
        check(five.isCollapsed && five.children.count == 1 && stack(five) == (replaces ? "PN" : "PS") && five.viewController(for: .secondary)?.title == (replaces ? "N" : "S"),
              "what it set is on the stack (system): \(stack(five))")
        set(five, .regular)
        check(five.displayMode == (name == "the display mode" ? .secondaryOnly : .oneBesideSecondary), "and counts as the columns come back (system)")
        set(five, .compact)
        _ = chooser.take()
        chooser.work = work
        set(five, .regular)
        chooser.work = nil
        log = chooser.take()
        check(log.filter { $0.hasPrefix("mode") }.count == 1 && log.last == "didExpand" && !five.isCollapsed && five.children.count == 2
              && five.viewController(for: .secondary)?.navigationController?.parent === five && five.viewController(for: .secondary)?.title == (replaces ? "N" : "S")
              && five.viewController(for: .secondary)?.viewIfLoaded?.window != nil, "as it does when it is asked for the display mode (system): \(log)")
    }

    // The classic style.
    let left = UINavigationController(rootViewController: collapsible("P")), right = UINavigationController(rootViewController: collapsible("S"))
    let classic = UISplitViewController()
    classic.viewControllers = [left, right]
    classic.delegate = chooser
    window.rootViewController = classic
    finishChanges()
    window.layoutIfNeeded()
    _ = chooser.take()
    set(classic, .compact)
    check(chooser.take() == ["collapse", "didCollapse"] && left.viewControllers.count == 2 && left.topViewController === right && classic.viewControllers.count == 1,
          "the primary controller takes the secondary one unless the delegate does")
    set(classic, .regular)
    check(chooser.take() == ["separate", "didExpand"] && left.viewControllers.count == 1 && classic.viewControllers.count == 2 && classic.viewControllers.last === right, "and gives it up again")
    chooser.merges = true
    set(classic, .compact)
    check(left.viewControllers.count == 1 && classic.viewControllers.count == 1, "one the delegate took care of is not pushed")
    set(classic, .regular)
    check(classic.viewControllers.last === right, "and is there again")
}
