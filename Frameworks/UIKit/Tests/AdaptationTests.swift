import Foundation
import UIKit

// Presentations in another style than their own: a popover in a compact width, and what a delegate asks for. The order of
// the calls and what the controllers say are those of Mac Catalyst 27.0, "(system)"; that a popover without a delegate is
// a form sheet in a compact width is documented, and is not so on a Mac.

private var calls: [String] = []
private func take() -> [String] { defer { calls = [] }; return calls }

/// Has a style for a compact width and one for a regular one, and may put a navigation controller around the presented one.
private final class Adapter: NSObject, UIPopoverPresentationControllerDelegate, UISheetPresentationControllerDelegate {
    var compact = UIModalPresentationStyle.none, regular = UIModalPresentationStyle.none, wraps = false
    private func name(_ style: UIModalPresentationStyle) -> String {
        [.none: "none", .fullScreen: "full", .formSheet: "form", .overFullScreen: "over"][style] ?? "\(style.rawValue)"
    }
    func adaptivePresentationStyle(for controller: UIPresentationController, traitCollection: UITraitCollection) -> UIModalPresentationStyle {
        let style = traitCollection.horizontalSizeClass == .compact ? compact : regular
        if calls.last != "style" { calls.append("style") }
        return style
    }
    func presentationController(_ controller: UIPresentationController, prepareAdaptivePresentationController adaptive: UIPresentationController) {
        calls.append("prepare \(name(adaptive.presentationStyle))")
    }
    func presentationController(_ controller: UIPresentationController, viewControllerForAdaptivePresentationStyle style: UIModalPresentationStyle) -> UIViewController? {
        calls.append("controller \(name(style))")
        return wraps ? UINavigationController(rootViewController: controller.presentedViewController) : nil
    }
    func presentationController(_ presentationController: UIPresentationController, willPresentWithAdaptiveStyle style: UIModalPresentationStyle,
                                transitionCoordinator: (any UIViewControllerTransitionCoordinator)?) {
        calls.append("present \(name(style))")
    }
    func prepareForPopoverPresentation(_ popoverPresentationController: UIPopoverPresentationController) { calls.append("popover") }
    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) { calls.append("gone \(type(of: presentationController) == UIPopoverPresentationController.self)") }
}

/// Has only the older method, without traits.
private final class OldAdapter: NSObject, UIAdaptivePresentationControllerDelegate {
    func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle { .fullScreen }
}

private final class Content: UIViewController {
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); calls.append("will+") }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); calls.append("did+") }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); calls.append("will-") }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); calls.append("did-") }
}

@MainActor private func place(_ view: UIView) -> CGRect { view.convert(view.bounds, to: nil) }

@MainActor func runAdaptationTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 900, height: 700)), root = UIViewController()
    window.rootViewController = root
    window.makeKeyAndVisible()
    finishChanges()
    window.layoutIfNeeded()
    defer { window.isHidden = true }
    func width(_ compact: Bool) {
        window.traitOverrides.horizontalSizeClass = compact ? .compact : .regular
        window.layoutIfNeeded()
    }
    func show(_ style: UIModalPresentationStyle = .popover, _ delegate: (any UIAdaptivePresentationControllerDelegate)? = nil) -> Content {
        let content = Content()
        content.modalPresentationStyle = style
        content.preferredContentSize = CGSize(width: 200, height: 150)
        content.popoverPresentationController?.sourceView = root.view
        content.popoverPresentationController?.sourceRect = CGRect(x: 400, y: 200, width: 10, height: 10)
        content.presentationController?.delegate = delegate
        calls = []
        root.present(content, animated: false)
        finishChanges()
        window.layoutIfNeeded()
        return content
    }
    func close() { root.dismiss(animated: false); finishChanges() }

    // By itself.
    width(true)
    var shown = show()
    let popover = shown.popoverPresentationController!
    check(shown.presentationController === popover && popover.presentationStyle == .popover, "a popover in a compact width keeps its controller (system)")
    check(shown.activePresentationController === popover.adaptiveSheetPresentationController && shown.activePresentationController?.presentationStyle == .formSheet,
          "and is shown by the sheet it adapts to: \(String(describing: shown.activePresentationController))")
    check(popover.containerView == nil && popover.adaptiveSheetPresentationController.containerView?.superview === window, "which has the container")
    check(shown.presentingViewController === root && root.presentedViewController === shown, "the same controller is presented")
    check(place(shown.view).midX == 450, "in the middle, as a sheet is: \(place(shown.view))")
    check(shown.traitCollection.horizontalSizeClass == .compact, "in the traits of its place")
    width(false)
    check(shown.activePresentationController === popover && popover.containerView?.superview === window && popover.adaptiveSheetPresentationController.containerView == nil,
          "a wider place makes it a popover")
    check(shown.view.window === window && place(shown.view).size == CGSize(width: 200, height: 150), "of its size: \(place(shown.view))")
    check(take() == ["will+", "did+"], "of which the controller does not hear (system)")
    width(true)
    check(shown.activePresentationController is UISheetPresentationController && shown.view.window === window, "and a sheet again")
    close()
    check(take() == ["will-", "did-"] && shown.activePresentationController == nil && popover.adaptiveSheetPresentationController.containerView == nil, "the sheet goes")

    // With another presentation above it.
    let adapter = Adapter()
    for style in [UIModalPresentationStyle.formSheet, .fullScreen] {
        width(false)
        adapter.compact = style
        shown = show(.popover, adapter)
        let above = UIViewController()
        above.modalPresentationStyle = .formSheet
        above.preferredContentSize = CGSize(width: 300, height: 300)
        shown.present(above, animated: false)
        finishChanges()
        window.layoutIfNeeded()
        for compact in [true, false, true] {
            width(compact)
            let lower = shown.activePresentationController?.containerView, upper = above.activePresentationController?.containerView
            check((shown.activePresentationController is UIPopoverPresentationController) != compact, "the lower one is in the style for the width")
            if let lower, let upper, let first = window.subviews.firstIndex(of: lower), let second = window.subviews.firstIndex(of: upper) {
                check(first < second, "one that adapts stays under what it presents: \(first) \(second)")
            } else { check(false, "both are in the window") }
            let hit = window.hitTest(CGPoint(x: place(above.view).midX, y: place(above.view).midY), with: nil)
            check(hit?.isDescendant(of: above.view) == true, "which the touches reach: \(String(describing: hit))")
        }
        close()
    }
    adapter.compact = .none

    // A narrow window, whatever the size classes.
    window.traitOverrides.remove(UITraitHorizontalSizeClass.self)
    window.frame.size.width = 390
    window.layoutIfNeeded()
    shown = show()
    check(shown.activePresentationController is UISheetPresentationController, "a narrow window has it as a sheet")
    window.frame.size.width = 900
    window.layoutIfNeeded()
    check(shown.activePresentationController is UIPopoverPresentationController && shown.view.window === window, "until it is wider")
    close()

    // As the delegate says.
    width(true)
    shown = show(.popover, adapter)
    var heard = take()
    check(heard == ["style", "present none", "popover", "will+", "did+"], "a delegate may keep the popover (system): \(heard)")
    check(shown.activePresentationController is UIPopoverPresentationController, "which it is then (system)")
    close()
    adapter.compact = .fullScreen
    shown = show(.popover, adapter)
    heard = take()
    check(heard == ["style", "prepare full", "controller full", "present full", "will+", "did+"], "or have it cover the window (system): \(heard)")
    check(place(shown.view) == window.bounds && shown.activePresentationController?.presentationStyle == .fullScreen && shown.modalPresentationStyle == .popover,
          "which it does (system): \(place(shown.view))")
    check(root.view.superview == nil || !root.view.isDescendant(of: shown.view), "the presenter's view is not in it")
    width(false)
    heard = take()
    check(heard == ["style", "present none", "popover"] && shown.activePresentationController is UIPopoverPresentationController, "and is asked as the width changes (system): \(heard)")
    check(root.view.window === window && place(shown.view).size == CGSize(width: 200, height: 150), "the presenter's view is back: \(place(shown.view))")
    width(true)
    heard = take()
    check(heard == ["style", "prepare full", "controller full", "present full"] && place(shown.view) == window.bounds, "each time (system): \(heard)")
    close()

    // Another controller around it.
    adapter.compact = .formSheet
    adapter.wraps = true
    shown = show(.popover, adapter)
    heard = take()
    check(heard == ["style", "prepare form", "controller form", "present form", "will+", "did+"], "it may put a controller around it (system): \(heard)")
    let wrapper = shown.parent as? UINavigationController
    check(wrapper != nil && root.presentedViewController === wrapper && wrapper?.presentingViewController === root, "which is the one presented (system)")
    check(shown.activePresentationController is UISheetPresentationController && wrapper?.activePresentationController === shown.activePresentationController,
          "by the sheet (system)")
    width(false)
    check(shown.parent == nil && root.presentedViewController === shown && shown.view.window === window && shown.activePresentationController is UIPopoverPresentationController,
          "and not around a popover")
    width(true)
    check(shown.parent is UINavigationController && shown.parent !== wrapper, "and another one the next time")
    calls = []
    shown.dismiss(animated: false)
    finishChanges()
    check(take() == ["will-", "did-"] && root.presentedViewController == nil && shown.view.window == nil, "both are dismissed (system)")
    adapter.wraps = false

    // Answers that do not count, a regular width, sheets, and the older method.
    adapter.compact = .pageSheet
    shown = show(.popover, adapter)
    check(shown.activePresentationController?.presentationStyle == .formSheet, "a style a presentation cannot adapt to counts for nothing (documented)")
    close()
    width(false)
    adapter.regular = .overFullScreen
    shown = show(.popover, adapter)
    check(shown.activePresentationController?.presentationStyle == .overFullScreen && root.view.window === window, "a delegate is asked in a regular width too (system)")
    close()
    shown = show(.pageSheet, adapter)
    heard = take()
    check(heard.first == "style" && shown.activePresentationController?.presentationStyle == .overFullScreen
        && shown.presentationController is UISheetPresentationController, "and for a sheet (system): \(heard)")
    close()
    adapter.regular = .formSheet
    shown = show(.formSheet, adapter)
    check(shown.activePresentationController === shown.presentationController, "a form sheet has no need to become one (system)")
    close()
    let old = OldAdapter()
    shown = show(.popover, old)
    check(shown.activePresentationController is UIPopoverPresentationController, "the method without traits is not asked in a regular width (system)")
    width(true)
    check(shown.activePresentationController?.presentationStyle == .fullScreen, "and is in a compact one (system)")
    close()

    // The one the user takes away.
    shown = show(.popover, adapter)
    calls = []
    let outside = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    Finger(window, 20, 120, at: 40_000).up(at: 40_000.05)
    finishChanges()
    UIView.setAnimationsEnabled(outside)
    heard = take()
    check(heard == ["will-", "did-", "gone true"] && root.presentedViewController == nil, "the delegate hears of the popover's going, as what it was made for (system): \(heard)")
}
