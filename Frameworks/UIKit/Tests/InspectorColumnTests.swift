import Foundation
import UIKit

// The inspector column of a split view controller, "(system)" as in a window on Mac Catalyst 27.0.

@available(iOS 26.0, macCatalyst 26.0, *)
private final class SplitLog: NSObject, UISplitViewControllerDelegate {
    var log: [String] = []
    func splitViewController(_ svc: UISplitViewController, willChangeTo displayMode: UISplitViewController.DisplayMode) { log.append("mode \(displayMode.rawValue)") }
    func splitViewController(_ svc: UISplitViewController, willShow column: UISplitViewController.Column) { log.append("willShow \(column.rawValue)") }
    func splitViewController(_ svc: UISplitViewController, didShow column: UISplitViewController.Column) { log.append("didShow \(column.rawValue)") }
    func splitViewController(_ svc: UISplitViewController, willHide column: UISplitViewController.Column) { log.append("willHide \(column.rawValue)") }
    func splitViewController(_ svc: UISplitViewController, didHide column: UISplitViewController.Column) { log.append("didHide \(column.rawValue)") }
    func take() -> [String] { defer { log = [] }; return log }
}

@MainActor func runInspectorColumnTests() {
    guard #available(iOS 26.0, macCatalyst 26.0, *) else { return }
    let split = UISplitViewController(style: .doubleColumn), log = SplitLog()
    let secondary = page("secondary"), inspector = page("inspector")
    split.setViewController(page("primary"), for: .primary)
    split.setViewController(secondary, for: .secondary)
    split.setViewController(inspector, for: .inspector)
    split.delegate = log
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 1400, height: 700))
    window.rootViewController = split
    window.makeKeyAndVisible()
    finishChanges()
    window.layoutIfNeeded()
    _ = log.take()
    var nav = inspector.navigationController
    let body = secondary.navigationController!
    check(nav != nil && nav?.parent === split && split.viewControllers.count == 3 && split.viewControllers.last === inspector, "the inspector is a child in a navigation controller (system)")
    check(!split.isShowing(.inspector) && nav?.viewIfLoaded?.window == nil, "hidden at first (system)")

    let full = body.view.frame
    split.show(.inspector)
    finishChanges()
    check(split.isShowing(.inspector) && log.take().isEmpty, "it shows, and the delegate does not hear (system)")
    check(nav!.view.frame == CGRect(x: 1036, y: 0, width: 364, height: 700), "364 points wide at the trailing edge (system): \(nav!.view.frame)")
    check(body.view.frame == full && body.view.safeAreaInsets.right == 364, "over the secondary column, out of its safe area (system)")
    check(inspector.log.contains("didAppear"), "its controller appears")
    let button = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 20))
    secondary.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: button)
    window.layoutIfNeeded()
    check(button.convert(button.bounds, to: window).maxX <= 1036 && button.convert(button.bounds, to: window).maxX > 1010,
          "the secondary column's trailing item is beside it (system): \(button.convert(button.bounds, to: window))")
    let other = page("other")
    split.setViewController(other, for: .inspector)
    check(split.isShowing(.inspector) && other.view.window === window && inspector.view.window == nil && other.navigationController?.view.frame.minX == 1036,
          "another controller takes its place on screen (system)")
    split.setViewController(inspector, for: .inspector)
    nav = inspector.navigationController
    check(nav?.view.window === window, "and it takes its own back")
    split.preferredInspectorColumnWidth = 300
    check(nav!.view.frame.width == 300, "a preferred width is taken (system)")
    split.maximumInspectorColumnWidth = 250
    check(nav!.view.frame.width == 250, "within the maximum (system)")
    split.maximumInspectorColumnWidth = UISplitViewController.automaticDimension
    split.preferredDisplayMode = .oneBesideSecondary
    check(split.isShowing(.inspector), "a display mode leaves it as it is (system)")
    split.hide(.inspector)
    check(!split.isShowing(.inspector) && nav!.view.superview == nil && body.view.safeAreaInsets.right == 0 && log.take().isEmpty, "it hides (system)")

    // Too little room beside the primary column.
    split.preferredInspectorColumnWidth = 600
    window.frame.size.width = 1000
    window.layoutIfNeeded()
    _ = log.take()
    split.show(.inspector)
    check(log.take() == ["mode 1", "willHide 0", "didHide 0"] && !split.isShowing(.primary), "the primary column makes room (system)")
    check(nav!.view.frame.width == 552, "and the secondary column keeps 448 points (system): \(nav!.view.frame.width)")
    split.hide(.inspector)
    check(log.take() == ["mode 2", "willShow 0", "didShow 0"] && split.isShowing(.primary), "it comes back after (system)")
    split.minimumInspectorColumnWidth = 580
    split.show(.inspector)
    check(nav!.view.frame.width == 600 && body.view.safeAreaInsets.right == 0, "one that cannot be that narrow covers the secondary column (system): \(nav!.view.frame)")
    _ = log.take()
    split.setViewController(nil, for: .inspector)
    check(log.take().filter { $0.hasSuffix("4") } == ["willHide 4", "didHide 4"] && inspector.navigationController?.parent == nil, "taking the controller away hides the column (system)")

    // A side column asked for while the inspector has its room.
    split.minimumInspectorColumnWidth = UISplitViewController.automaticDimension
    split.preferredInspectorColumnWidth = UISplitViewController.automaticDimension
    split.setViewController(inspector, for: .inspector)
    nav = inspector.navigationController
    let side = split.viewController(for: .primary)!.navigationController!
    func resize(_ width: CGFloat) { window.frame.size.width = width; window.layoutIfNeeded() }
    resize(800)
    check(split.displayMode == .oneBesideSecondary && side.view.frame.width == 352, "the primary column beside the secondary (system)")
    split.show(.inspector)
    _ = log.take()
    check(split.displayMode == .secondaryOnly && nav!.view.frame == CGRect(x: 448, y: 0, width: 352, height: 700), "no room for it with the inspector (system): \(nav!.view.frame)")
    split.hide(.primary)
    check(log.take().isEmpty, "hiding it then does nothing (system)")
    split.show(.primary)
    var heard = log.take()
    check(heard == ["mode 3", "willShow 0", "didShow 0"], "showing it tells of what happens: \(heard)")
    check(split.displayMode == .oneOverSecondary && split.splitBehavior == .overlay && split.isShowing(.primary) && split.isShowing(.inspector), "it is over the secondary one (system)")
    check(side.view.frame == CGRect(x: 0, y: 0, width: 416, height: 700) && nav!.view.frame.minX == 448, "with the inspector beside them (system): \(side.view.frame)")
    window.setNeedsLayout()
    split.view.setNeedsLayout()
    window.layoutIfNeeded()
    split.show(.primary)
    check(split.displayMode == .oneOverSecondary && log.take().isEmpty, "where it stays (system)")
    split.show(.secondary)
    check(log.take() == ["mode 1", "willHide 0", "didHide 0"] && split.displayMode == .secondaryOnly, "until the secondary one is asked for (system)")
    split.show(.primary)
    _ = log.take()
    split.show(.inspector)
    check(log.take() == ["mode 1", "willHide 0", "didHide 0"] && split.isShowing(.inspector) && !split.isShowing(.primary), "or the inspector (system)")
    split.show(.primary)
    _ = log.take()
    split.hide(.inspector)
    check(log.take() == ["mode 2"] && split.displayMode == .oneBesideSecondary && side.view.frame.width == 352, "without the inspector it is beside (system): \(side.view.frame)")
    split.show(.inspector)
    split.show(.primary)
    _ = log.take()
    resize(1400)
    check(log.take() == ["mode 2"] && split.displayMode == .oneBesideSecondary && nav!.view.frame.minX == 1036, "and with room for all (system)")
    resize(800)
    check(log.take() == ["mode 1", "willHide 0", "didHide 0"] && split.displayMode == .secondaryOnly, "and gone again without (system)")
    split.show(.primary)
    split.hide(.primary)
    split.hide(.inspector)
    check(split.displayMode == .secondaryOnly, "one hidden while it showed stays hidden (system)")
    split.show(.inspector)
    _ = log.take()
    split.show(.primary)
    check(split.displayMode == .oneOverSecondary && log.take() == ["mode 3", "willShow 0", "didShow 0"], "and shows over the secondary one: \(split.displayMode.rawValue)")
    split.preferredDisplayMode = .secondaryOnly
    _ = log.take()
    split.preferredDisplayMode = .oneBesideSecondary
    check(split.displayMode == .oneOverSecondary && log.take() == ["mode 3", "willShow 0", "didShow 0"], "a display mode puts it over the secondary one (system): \(split.displayMode.rawValue)")
    split.hide(.inspector)
    resize(720)
    split.show(.primary)
    _ = log.take()
    split.show(.inspector)
    heard = log.take()
    check(heard == ["mode 1", "willHide 0", "didHide 0"] && split.isShowing(.inspector), "the inspector takes away one that is over the secondary (system): \(heard)")
    split.hide(.inspector)
    check(split.displayMode == .secondaryOnly && log.take().isEmpty, "which does not come back (system)")

    // Three columns.
    let three = UISplitViewController(style: .tripleColumn)
    for column in [UISplitViewController.Column.primary, .supplementary, .secondary, .inspector] { three.setViewController(page("\(column.rawValue)"), for: column) }
    resize(800)
    window.rootViewController = three
    finishChanges()
    window.layoutIfNeeded()
    three.show(.inspector)
    three.show(.supplementary)
    check(three.displayMode == .oneOverSecondary && three.isShowing(.supplementary) && !three.isShowing(.primary), "the supplementary column alone is over the secondary (system)")
    three.hide(.inspector)
    check(three.displayMode == .oneBesideSecondary && three.isShowing(.supplementary), "and beside it after (system)")
    three.show(.inspector)
    three.show(.primary)
    check(three.displayMode == .twoOverSecondary && three.isShowing(.inspector), "the primary column brings the supplementary one (system): \(three.displayMode.rawValue)")
    three.show(.secondary)
    check(three.displayMode == .secondaryOnly && !three.isShowing(.supplementary), "and both go (system)")
    window.rootViewController = split
    finishChanges()
    split.setViewController(nil, for: .inspector)

    // Collapsed.
    window.frame.size.width = 400
    window.layoutIfNeeded()
    split.setViewController(inspector, for: .inspector)
    _ = log.take()
    split.show(.inspector)
    finishChanges(0.7)
    check(split.presentedViewController === inspector.navigationController && split.isShowing(.inspector), "a collapsed split view presents it")
    check(log.take().first == "willShow 4", "telling the delegate (system)")
    split.hide(.inspector)
    finishChanges(0.7)
    check(split.presentedViewController == nil && !split.isShowing(.inspector) && log.take() == ["willHide 4", "didHide 4"], "and dismisses it: \(split.presentedViewController as Any) \(split.isShowing(.inspector))")

    // Dismissed otherwise, and replaced while it is up.
    split.show(.inspector)
    finishChanges(0.7)
    _ = log.take()
    inspector.dismiss(animated: false, completion: nil)
    finishChanges(0.7)
    check(split.presentedViewController == nil && !split.isShowing(.inspector) && log.take() == ["willHide 4", "didHide 4"], "a sheet its controller dismisses is hidden")
    split.show(.inspector)
    finishChanges(0.7)
    check(split.isShowing(.inspector) && split.presentedViewController === inspector.navigationController, "and can be shown again")
    _ = log.take()
    split.setViewController(other, for: .inspector)
    finishChanges(0.7)
    check(split.isShowing(.inspector) && split.presentedViewController === other.navigationController && other.view.window === window
          && inspector.view.window == nil && log.take().isEmpty, "another controller takes its place in the sheet")
    split.setViewController(nil, for: .inspector)
    finishChanges(0.7)
    check(split.presentedViewController == nil && !split.isShowing(.inspector), "and none takes the sheet away")
    window.isHidden = true
}
