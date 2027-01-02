import Foundation
import UIKit

// Sheets and popovers in a window: where they are, what is behind them, and what takes them away. The frames and the
// container were observed on Mac Catalyst 27.0.

/// Hears what sheets and popovers tell their delegates, and says whether they may go.
private final class SheetListener: NSObject, UISheetPresentationControllerDelegate, UIPopoverPresentationControllerDelegate {
    var heard: [String] = [], lets = true
    func presentationControllerShouldDismiss(_ presentationController: UIPresentationController) -> Bool { heard.append("should"); return lets }
    func presentationControllerWillDismiss(_ presentationController: UIPresentationController) { heard.append("will") }
    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) { heard.append("did") }
    func presentationControllerDidAttempt(toDismiss presentationController: UIPresentationController) { heard.append("attempt") }
    func sheetPresentationControllerDidChangeSelectedDetentIdentifier(_ controller: UISheetPresentationController) {
        heard.append(controller.selectedDetentIdentifier == .large ? "large" : "medium")
    }
    func prepareForPopoverPresentation(_ popover: UIPopoverPresentationController) { heard.append("prepare") }
}

private final class PopoverListener: NSObject, UIPopoverControllerDelegate {
    var heard: [String] = [], lets = false
    func popoverControllerShouldDismissPopover(_ popoverController: UIPopoverController) -> Bool { heard.append("should"); return lets }
    func popoverControllerDidDismissPopover(_ popoverController: UIPopoverController) { heard.append("did") }
}

/// A presentation controller of a program: it places the view itself and hears of the container's layout.
private final class DrawerPresentation: UIPresentationController {
    var log: [String] = []
    override var frameOfPresentedViewInContainerView: CGRect { CGRect(x: 10, y: 20, width: 300, height: 200) }
    override func presentationTransitionWillBegin() { log.append("begin \(containerView?.window != nil)") }
    override func containerViewWillLayoutSubviews() { log.append("willLayout") }
    override func containerViewDidLayoutSubviews() { log.append("didLayout") }
    override func preferredContentSizeDidChange(forChildContentContainer container: any UIContentContainer) { log.append("size") }
}

private final class DrawerDelegate: NSObject, UIViewControllerTransitioningDelegate {
    func presentationController(forPresented presented: UIViewController, presenting: UIViewController?, source: UIViewController) -> UIPresentationController? {
        DrawerPresentation(presentedViewController: presented, presenting: presenting)
    }
}

/// Puts the presented view where it is to be, and is done at once or when told.
private final class SheetAnimator: NSObject, UIViewControllerTransitioningDelegate, UIViewControllerAnimatedTransitioning {
    var context: (any UIViewControllerContextTransitioning)?, waits = false
    func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> (any UIViewControllerAnimatedTransitioning)? { self }
    func transitionDuration(using transitionContext: (any UIViewControllerContextTransitioning)?) -> TimeInterval { 0 }
    func animateTransition(using transitionContext: any UIViewControllerContextTransitioning) {
        context = transitionContext
        if let view = transitionContext.view(forKey: .to), let controller = transitionContext.viewController(forKey: .to) {
            transitionContext.containerView.addSubview(view)
            view.frame = transitionContext.finalFrame(for: controller)
        }
        if !waits { transitionContext.completeTransition(true) }
    }
}

@MainActor private func subviews(_ view: UIView) -> [UIView] { [view] + view.subviews.flatMap(subviews) }

/// The frame of a view in its window.
@MainActor private func place(_ view: UIView) -> CGRect { view.convert(view.bounds, to: nil) }

/// The time of the next touches, far enough from the last ones.
@MainActor private var clock: TimeInterval = 9000

@MainActor private func tap(_ window: UIWindow, _ point: CGPoint) {
    clock += 10
    Finger(window, point.x, point.y, at: clock).up(at: clock + 0.05)
    finishChanges(0.5)
}

/// Drags slowly, and lets go at rest.
@MainActor private func drag(_ window: UIWindow, from start: CGPoint, by distance: CGFloat) {
    clock += 10
    let finger = Finger(window, start.x, start.y, at: clock)
    for step in 1...10 { finger.move(start.x, start.y + distance * CGFloat(step) / 10, at: clock + Double(step) * 0.2) }
    finger.move(start.x, start.y + distance, at: clock + 3)
    finger.up(at: clock + 3.1)
    finishChanges(0.5)
}

@MainActor func runSheetTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 1330, height: 997)), root = UIViewController()
    root.additionalSafeAreaInsets = .zero
    window.rootViewController = root
    window.makeKeyAndVisible()
    finishChanges()
    window.layoutIfNeeded()
    let top = window.safeAreaInsets.top
    @MainActor func sheet(_ set: (UIViewController) -> Void = { _ in }) -> UIViewController {
        let shown = UIViewController()
        shown.view.backgroundColor = .red
        set(shown)
        root.present(shown, animated: false)
        finishChanges()
        window.layoutIfNeeded()
        return shown
    }
    func close() { root.dismiss(animated: false); finishChanges() }

    var shown = sheet()
    let container = shown.presentationController?.containerView
    check(container != nil && container?.superview === window && container?.frame == window.bounds && container !== window as UIView?, "a sheet has a container over the window (system)")
    check(place(shown.view) == CGRect(x: 355, y: 148.5, width: 620, height: 700), "a form sheet in the middle (system): \(place(shown.view))")
    check(shown.presentationController?.frameOfPresentedViewInContainerView == place(shown.view), "which its controller says")
    shown.preferredContentSize = CGSize(width: 300, height: 200)
    window.layoutIfNeeded()
    check(place(shown.view) == CGRect(x: 515, y: 398.5, width: 300, height: 200), "it takes the size its content prefers: \(place(shown.view))")
    close()
    check(container?.superview == nil && shown.presentationController?.containerView == nil && shown.view.superview == nil, "the container goes with it")
    shown = sheet { $0.modalPresentationStyle = .pageSheet }
    check(place(shown.view).width == 960 && place(shown.view).midY == 498.5, "a page sheet is wider and as high as there is room (system): \(place(shown.view))")
    close()

    // Detents.
    let listener = SheetListener()
    shown = sheet {
        $0.sheetPresentationController?.detents = [.medium(), .large()]
        $0.sheetPresentationController?.delegate = listener
    }
    let controller = shown.sheetPresentationController!, most = 997 - top
    let medium = (most * 0.56 * 2).rounded() / 2
    check(place(shown.view) == CGRect(x: 355, y: 997 - medium, width: 620, height: medium), "a sheet with several detents rests at the bottom, at the first (system): \(place(shown.view))")
    var inside = false
    controller.animateChanges {
        inside = UIView.inheritedAnimationDuration > 0
        controller.selectedDetentIdentifier = .large
    }
    window.layoutIfNeeded()
    check(inside && place(shown.view).height == most, "it moves to the selected one, animated by animateChanges: \(place(shown.view))")
    check(listener.heard.isEmpty, "of which the delegate does not hear")
    drag(window, from: CGPoint(x: 665, y: 997 - most + 30), by: most - medium)
    window.layoutIfNeeded()
    check(listener.heard == ["medium"] && controller.selectedDetentIdentifier == .medium && place(shown.view).height == medium,
          "a finger moves it between the detents, of which the delegate hears: \(listener.heard) \(place(shown.view))")
    listener.heard = []
    listener.lets = false
    drag(window, from: CGPoint(x: 665, y: 997 - medium + 30), by: medium * 0.8)
    window.layoutIfNeeded()
    check(listener.heard == ["should", "attempt"] && root.presentedViewController === shown && place(shown.view).height == medium,
          "a delegate that does not want it to go keeps it: \(listener.heard)")
    listener.lets = true
    listener.heard = []
    shown.isModalInPresentation = true
    drag(window, from: CGPoint(x: 665, y: 997 - medium + 30), by: medium * 0.8)
    check(listener.heard == ["attempt"] && root.presentedViewController === shown, "a modal one stays: \(listener.heard)")
    shown.isModalInPresentation = false
    listener.heard = []
    drag(window, from: CGPoint(x: 665, y: 997 - medium + 30), by: medium * 0.8)
    check(listener.heard == ["should", "will", "did"] && root.presentedViewController == nil, "dragged down it goes: \(listener.heard)")
    listener.heard = []
    shown = sheet { $0.presentationController?.delegate = listener }
    tap(window, CGPoint(x: 100, y: 500))
    check(listener.heard == ["should", "will", "did"] && root.presentedViewController == nil, "and with a tap beside it: \(listener.heard)")

    // Custom detents, of which one may be inactive.
    var asked: [CGFloat] = [], height: CGFloat = 200, halves: [CGFloat] = []
    shown = sheet {
        $0.sheetPresentationController?.detents = [
            .custom(identifier: .init("none")) { _ in nil },
            .custom(identifier: .init("low")) { context in
                asked.append(context.maximumDetentValue)
                halves.append(UISheetPresentationController.Detent.medium().resolvedValue(in: context) ?? -1)
                return height
            }]
    }
    let below = window.safeAreaInsets.bottom
    check(place(shown.view) == CGRect(x: 355, y: 797 - below, width: 620, height: 200 + below), "a custom detent's height: \(place(shown.view))")
    check(asked.last == most - below && abs((halves.last ?? 0) - (most - below) * 0.56) < 0.01, "is asked for with the most there is, of which medium is 0.56 (system): \(asked) \(halves)")
    height = 300
    window.layoutIfNeeded()
    check(place(shown.view).height == 200 + below, "it is not asked for by itself")
    shown.sheetPresentationController?.invalidateDetents()
    window.layoutIfNeeded()
    check(place(shown.view).height == 300 + below, "but after invalidateDetents")
    window.traitOverrides.verticalSizeClass = .compact
    window.layoutIfNeeded()
    shown.sheetPresentationController?.invalidateDetents()
    window.layoutIfNeeded()
    check(place(shown.view) == window.bounds && halves.last == -1, "in a compact height a sheet covers all, and medium is inactive (system): \(place(shown.view)) \(halves)")
    window.traitOverrides.remove(UITraitVerticalSizeClass.self)
    close()

    // What is behind is reached when the sheet does not dim it.
    let button = UIButton(frame: CGRect(x: 50, y: 300, width: 100, height: 50))
    var taps = 0
    button.addAction(UIAction { _ in taps += 1 }, for: .touchUpInside)
    root.view.addSubview(button)
    shown = sheet {
        $0.sheetPresentationController?.detents = [.medium(), .large()]
        $0.sheetPresentationController?.largestUndimmedDetentIdentifier = .medium
    }
    tap(window, CGPoint(x: 100, y: 325))
    check(taps == 1 && root.presentedViewController === shown, "behind an undimmed sheet things are touched: \(taps) \(root.presentedViewController === shown) \(place(shown.view))")
    shown.sheetPresentationController?.selectedDetentIdentifier = .large
    window.layoutIfNeeded()
    tap(window, CGPoint(x: 100, y: 325))
    check(taps == 1 && root.presentedViewController == nil, "behind a dimmed one they are not: \(taps) \(String(describing: root.presentedViewController))")

    // The looks.
    let blur = UIBlurEffect(style: .light), other = UIBlurEffect(style: .dark), detent = UISheetPresentationController.Detent.large()
    shown = sheet {
        $0.sheetPresentationController?.detents = [.medium(), detent]
        $0.sheetPresentationController?.preferredCornerRadius = 31
        $0.sheetPresentationController?.prefersGrabberVisible = true
        let key = $0.sheetPresentationController!
        check(key.value(forKey: "backgroundEffect") == nil && detent.value(forKey: "backgroundEffect") == nil, "no background effect by default (system)")
        key.setValue(blur, forKey: "backgroundEffect")
        detent.setValue(other, forKey: "backgroundEffect")
        check(key.value(forKey: "backgroundEffect") as? UIBlurEffect === blur, "it is kept as it is (system)")
    }
    let all = shown.presentationController!.containerView!
    @MainActor func effects() -> [UIVisualEffect] { subviews(all).compactMap { ($0 as? UIVisualEffectView)?.effect } }
    check(effects().count == 1 && effects()[0] === blur, "the presentation's effect is behind the sheet: \(effects())")
    check(shown.view.superview?.layer.cornerRadius == 31 && shown.view.superview?.clipsToBounds == true, "with the corners asked for")
    @MainActor func grabbers() -> Int { subviews(all).filter { $0.window != nil && $0.bounds.size == CGSize(width: 36, height: 5) }.count }
    check(grabbers() == 1, "and a grabber")
    shown.sheetPresentationController?.selectedDetentIdentifier = .large
    shown.sheetPresentationController?.prefersGrabberVisible = false
    window.layoutIfNeeded()
    check(effects().count == 1 && effects()[0] === other && grabbers() == 0, "a detent's own effect comes first, and the grabber goes")
    close()

    // A narrow window.
    window.frame = CGRect(x: 0, y: 0, width: 390, height: 760)
    window.layoutIfNeeded()
    shown = sheet { $0.preferredContentSize = CGSize(width: 300, height: 200) }
    check(place(shown.view) == CGRect(x: 0, y: top, width: 390, height: 760 - top), "in a compact width a sheet is as large as can be (system): \(place(shown.view))")
    close()

    // A program's presentation controller.
    let drawer = UIViewController(), drawers = DrawerDelegate()
    drawer.modalPresentationStyle = .custom
    drawer.transitioningDelegate = drawers
    root.present(drawer, animated: false)
    finishChanges()
    window.layoutIfNeeded()
    let presentation = drawer.presentationController as? DrawerPresentation
    check(presentation?.log.first == "begin true" && presentation?.log.suffix(2) == ["willLayout", "didLayout"], "it begins with a container and hears of its layout (system): \(presentation?.log ?? [])")
    check(drawer.view.superview === presentation?.containerView && drawer.view.frame == CGRect(x: 10, y: 20, width: 300, height: 200), "the view is where it says")
    check(window.hitTest(CGPoint(x: 350, y: 700), with: nil) === presentation?.containerView, "the container takes the touches beside it (system)")
    drawer.preferredContentSize = CGSize(width: 5, height: 5)
    check(presentation?.log.last == "size", "and it hears of a preferred size (system)")
    root.dismiss(animated: false)
    finishChanges()
    check(presentation?.containerView == nil && window.hitTest(CGPoint(x: 350, y: 700), with: nil) === root.view, "the container goes")
    window.isHidden = true
}

@MainActor func runSheetAnimatorTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 800, height: 900)), root = UIViewController()
    window.rootViewController = root
    window.makeKeyAndVisible()
    finishChanges()
    window.layoutIfNeeded()
    for waits in [false, true] {
        let shown = UIViewController(), animator = SheetAnimator(), sheet = shown.sheetPresentationController!
        animator.waits = waits
        shown.transitioningDelegate = animator
        shown.modalPresentationStyle = .pageSheet
        sheet.detents = [.medium(), .large()]
        sheet.prefersGrabberVisible = true
        sheet.preferredCornerRadius = 31
        root.present(shown, animated: true)
        finishChanges()
        window.layoutIfNeeded()
        let medium = sheet.frameOfPresentedViewInContainerView, container = sheet.containerView!
        check(place(shown.view) == medium, "an animator puts the view where the sheet is: \(place(shown.view))")
        if waits {
            check(shown.view.superview === container, "in the container")
            animator.context?.completeTransition(true)
        }
        check(place(shown.view) == medium && shown.view.superview?.layer.cornerRadius == 31, "then the sheet has it, with its corners: \(place(shown.view))")
        check(subviews(container).contains { $0.bounds.size == CGSize(width: 36, height: 5) }, "and its grabber")
        sheet.selectedDetentIdentifier = .large
        window.layoutIfNeeded()
        let large = sheet.frameOfPresentedViewInContainerView
        check(large.height > medium.height && place(shown.view) == large, "and it follows the detent (system): \(place(shown.view)) \(large)")
        root.dismiss(animated: false)
        finishChanges()
    }

    // One that is cancelled leaves the view as the animator has it.
    let shown = UIViewController(), animator = SheetAnimator()
    animator.waits = true
    shown.transitioningDelegate = animator
    shown.modalPresentationStyle = .pageSheet
    root.present(shown, animated: true)
    finishChanges()
    animator.context?.completeTransition(false)
    check(shown.view.superview === shown.presentationController?.containerView, "a cancelled animator keeps it")
    root.dismiss(animated: false)
    finishChanges()
    window.isHidden = true
}

/// The view, the bar button item, the item and the rectangle a popover points at.
@MainActor func runPopoverSourceTests() {
    let view = UIView(), other = UIView(), item = UIBarButtonItem(title: "a", style: .plain, target: nil, action: nil)
    let content = UIViewController()
    content.modalPresentationStyle = .popover
    let popover = content.popoverPresentationController!
    popover.sourceView = view
    check(popover.sourceItem == nil && popover.barButtonItem == nil, "a source view is no source item (system)")
    popover.barButtonItem = item
    check(popover.sourceItem === item && popover.sourceView === view, "a bar button item is one, beside the view (system)")
    popover.sourceView = other
    check(popover.sourceItem === item && popover.barButtonItem === item, "also with a view set later (system)")
    popover.barButtonItem = nil
    check(popover.sourceItem == nil && popover.sourceView === other, "without it the view is left (system)")
    popover.sourceItem = item
    check(popover.barButtonItem === item, "a source item can be the bar button item (system)")
    popover.sourceItem = view
    check(popover.barButtonItem == nil && popover.sourceItem === view && popover.sourceView === other, "a view as the source item takes its place (system)")
    popover.barButtonItem = nil
    check(popover.sourceItem == nil, "and no bar button item takes away any source item (system)")

    // Where it points with both.
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 800, height: 900)), root = UIViewController()
    window.rootViewController = root
    window.makeKeyAndVisible()
    finishChanges()
    let bar = UIToolbar(frame: CGRect(x: 0, y: 800, width: 800, height: 44)), mark = UIView(frame: CGRect(x: 600, y: 100, width: 40, height: 40))
    bar.items = [item]
    root.view.addSubview(bar)
    root.view.addSubview(mark)
    window.layoutIfNeeded()
    content.preferredContentSize = CGSize(width: 200, height: 100)
    popover.sourceView = root.view
    popover.sourceRect = CGRect(x: 380, y: 300, width: 40, height: 30)
    popover.barButtonItem = item
    root.present(content, animated: false)
    finishChanges()
    window.layoutIfNeeded()
    check(popover.arrowDirection == .down && place(content.view).maxY > 770, "a popover points at the bar's item, not the view: \(place(content.view))")
    popover.sourceItem = mark
    window.layoutIfNeeded()
    check(popover.arrowDirection == .up && place(content.view).midX == 620, "or at another source item: \(place(content.view))")
    popover.sourceItem = nil
    window.layoutIfNeeded()
    check(place(content.view) == CGRect(x: 300, y: 343, width: 200, height: 100), "at the rectangle with neither: \(place(content.view))")
    root.dismiss(animated: false)
    finishChanges()

    // The old popover controller points at what it was last given.
    let old = UIPopoverController(contentViewController: UIViewController())
    old.contentSize = CGSize(width: 100, height: 100)
    old.present(from: item, permittedArrowDirections: .any, animated: false)
    finishChanges()
    old.dismiss(animated: false)
    finishChanges()
    old.present(from: CGRect(x: 380, y: 300, width: 40, height: 30), in: root.view, permittedArrowDirections: .left, animated: false)
    finishChanges()
    window.layoutIfNeeded()
    check(place(old.contentViewController.view).minX == 433, "a rectangle after a bar's item: \(place(old.contentViewController.view))")
    old.dismiss(animated: false)
    finishChanges()
    window.isHidden = true
}

@MainActor func runPopoverTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 800, height: 900)), root = UIViewController()
    window.rootViewController = root
    window.makeKeyAndVisible()
    finishChanges()
    window.layoutIfNeeded()
    let listener = SheetListener(), shown = UIViewController(), popover: UIPopoverPresentationController
    shown.modalPresentationStyle = .popover
    shown.preferredContentSize = CGSize(width: 200, height: 150)
    popover = shown.popoverPresentationController!
    popover.delegate = listener
    popover.sourceView = root.view
    popover.sourceRect = CGRect(x: 380, y: 300, width: 40, height: 30)
    root.present(shown, animated: false)
    finishChanges()
    window.layoutIfNeeded()
    check(listener.heard == ["prepare"], "the delegate prepares it")
    check(popover.arrowDirection == .up && place(shown.view) == CGRect(x: 300, y: 343, width: 200, height: 150), "it is below what it points at: \(place(shown.view))")
    check(popover.frameOfPresentedViewInContainerView == CGRect(x: 300, y: 330, width: 200, height: 163), "with its arrow")
    popover.permittedArrowDirections = .down
    window.layoutIfNeeded()
    check(popover.arrowDirection == .down && place(shown.view) == CGRect(x: 300, y: 137, width: 200, height: 150), "or above, as permitted: \(place(shown.view))")
    popover.sourceRect = CGRect(x: 380, y: 600, width: 40, height: 30)
    window.layoutIfNeeded()
    check(place(shown.view).maxY == 587, "it follows a new source")
    popover.permittedArrowDirections = .any
    popover.sourceRect = CGRect(x: 0, y: 300, width: 10, height: 10)
    popover.popoverLayoutMargins = UIEdgeInsets(top: 0, left: 60, bottom: 0, right: 0)
    window.layoutIfNeeded()
    check(place(shown.view).minX == 60, "and keeps off the margins")

    // Taps beside it.
    let button = UIButton(frame: CGRect(x: 600, y: 300, width: 100, height: 50))
    var taps = 0
    button.addAction(UIAction { _ in taps += 1 }, for: .touchUpInside)
    root.view.addSubview(button)
    popover.passthroughViews = [button]
    tap(window, CGPoint(x: 650, y: 325))
    check(taps == 1 && root.presentedViewController === shown, "a passthrough view is touched")
    popover.passthroughViews = nil
    listener.heard = []
    tap(window, CGPoint(x: 650, y: 325))
    check(taps == 1 && listener.heard == ["should", "will", "did"] && root.presentedViewController == nil, "a tap elsewhere takes the popover away: \(taps) \(listener.heard)")
    check(popover.arrowDirection == .unknown, "and it points nowhere again")

    // With no size and nothing to point at.
    let plain = UIViewController()
    plain.modalPresentationStyle = .popover
    root.present(plain, animated: false)
    finishChanges()
    window.layoutIfNeeded()
    check(place(plain.view).size == CGSize(width: 320, height: 480) && plain.popoverPresentationController?.arrowDirection == .unknown, "the standard size (system), with no arrow: \(place(plain.view))")
    root.dismiss(animated: false)
    finishChanges()

    // From an item of a toolbar.
    let bar = UIToolbar(frame: CGRect(x: 0, y: 800, width: 800, height: 44)), item = UIBarButtonItem(title: "More", style: .plain, target: nil, action: nil)
    bar.items = [item]
    root.view.addSubview(bar)
    let from = UIViewController()
    from.modalPresentationStyle = .popover
    from.preferredContentSize = CGSize(width: 200, height: 100)
    from.popoverPresentationController?.sourceItem = item
    root.present(from, animated: false)
    finishChanges()
    window.layoutIfNeeded()
    check(from.popoverPresentationController?.arrowDirection == .down && place(from.view).maxY <= 800 && place(from.view).maxY > 770, "a popover points at a bar's item: \(place(from.view))")
    root.dismiss(animated: false)
    finishChanges()

    // The old popover controller.
    let content = UIViewController(), old = UIPopoverController(contentViewController: content), hears = PopoverListener()
    old.delegate = hears
    old.contentSize = CGSize(width: 100, height: 100)
    old.present(from: CGRect(x: 380, y: 300, width: 40, height: 30), in: root.view, permittedArrowDirections: .left, animated: false)
    finishChanges()
    window.layoutIfNeeded()
    check(old.arrowDirection == .left && place(content.view).minX == 433, "it points as permitted: \(place(content.view))")
    tap(window, CGPoint(x: 50, y: 50))
    check(hears.heard == ["should"] && old.isVisible, "its delegate keeps it")
    hears.lets = true
    tap(window, CGPoint(x: 50, y: 50))
    check(hears.heard == ["should", "should", "did"] && !old.isVisible, "or lets it go")
    window.isHidden = true
}
