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
    window.layoutIfNeeded()
    _ = log.take()
    var nav = inspector.navigationController
    let body = secondary.navigationController!
    check(nav != nil && nav?.parent === split && split.viewControllers.count == 3, "the inspector is a child in a navigation controller (system)")
    check(!split.isShowing(.inspector) && nav?.viewIfLoaded?.window == nil, "hidden at first (system)")

    let full = body.view.frame
    split.show(.inspector)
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

    // Collapsed.
    window.frame.size.width = 400
    window.layoutIfNeeded()
    split.setViewController(inspector, for: .inspector)
    _ = log.take()
    split.show(.inspector)
    check(split.presentedViewController === inspector.navigationController && split.isShowing(.inspector), "a collapsed split view presents it")
    check(log.take().first == "willShow 4", "telling the delegate (system)")
    split.hide(.inspector)
    check(split.presentedViewController == nil && !split.isShowing(.inspector) && log.take() == ["willHide 4", "didHide 4"], "and dismisses it")

    // Dismissed otherwise, and replaced while it is up.
    split.show(.inspector)
    _ = log.take()
    inspector.dismiss(animated: false, completion: nil)
    check(split.presentedViewController == nil && !split.isShowing(.inspector) && log.take() == ["willHide 4", "didHide 4"], "a sheet its controller dismisses is hidden")
    split.show(.inspector)
    check(split.isShowing(.inspector) && split.presentedViewController === inspector.navigationController, "and can be shown again")
    _ = log.take()
    split.setViewController(other, for: .inspector)
    check(split.isShowing(.inspector) && split.presentedViewController === other.navigationController && other.view.window === window
          && inspector.view.window == nil && log.take().isEmpty, "another controller takes its place in the sheet")
    split.setViewController(nil, for: .inspector)
    check(split.presentedViewController == nil && !split.isShowing(.inspector), "and none takes the sheet away")
    window.isHidden = true
}
