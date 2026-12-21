import Foundation
import CoreGraphics

@objc @implementation
extension UINavigationController {
    @nonobjc private let nav = NavigationRecord()

    /// Reading from an archive is not written yet; this stops the program with a message.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        fatalError("UIKit: UINavigationController initWithCoder: is declared but has no implementation yet")
    }

    /// A navigation controller with an empty stack.
    @objc override init() { super.init() }

    /// A navigation controller with an empty stack; the nib is not read.
    @objc(initWithNibName:bundle:) override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }

    /// A navigation controller whose stack is the root controller alone.
    @objc(initWithRootViewController:) init(rootViewController: UIViewController) {
        super.init()
        nav.stack = [rootViewController]
        addChild(rootViewController)
        nav.owedMove.append(rootViewController)
    }

    /// The delegate, which is not retained.
    @objc weak var delegate: (any UINavigationControllerDelegate)?

    // MARK: The stack

    /// A copy of the stack, root first.
    @objc var viewControllers: [UIViewController] {
        get { nav.stack }
        set { setViewControllers(newValue, animated: false) }
    }

    /// Replaces the stack. Controllers no longer in it leave as children; new ones join, and all but the
    /// last are done moving at once. The last is shown when the navigation controller is on screen.
    @objc(setViewControllers:animated:) func setViewControllers(_ viewControllers: [UIViewController], animated: Bool) {
        var wanted: [UIViewController] = []
        for controller in viewControllers where !wanted.contains(where: { $0 === controller }) { wanted.append(controller) }
        let old = nav.stack
        let leaving = old.filter { controller in !wanted.contains { $0 === controller } }
        for controller in leaving { controller.willMove(toParent: nil) }
        nav.stack = wanted
        for (index, controller) in wanted.enumerated() where !old.contains(where: { $0 === controller }) {
            addChild(controller)
            if index < wanted.count - 1 { controller.didMove(toParent: self) } else { nav.owedMove.append(controller) }
        }
        updateDisplay(animated: animated)
        finishLeaving(leaving)
    }

    /// The last controller of the stack.
    @objc var topViewController: UIViewController? { nav.stack.last }

    /// The top controller, or the last of the controllers presented from it.
    @objc var visibleViewController: UIViewController? {
        var current = nav.stack.last
        while let presented = current?.presentedViewController { current = presented }
        return current
    }

    /// Puts the controller on top. One that is in the stack already raises an exception.
    @objc(pushViewController:animated:) func pushViewController(_ viewController: UIViewController, animated: Bool) {
        if nav.stack.contains(where: { $0 === viewController }) {
            NSException(name: .invalidArgumentException,
                        reason: "Pushing the same view controller instance more than once is not supported",
                        userInfo: nil).raise()
        }
        nav.stack.append(viewController)
        addChild(viewController)
        nav.owedMove.append(viewController)
        updateDisplay(animated: animated)
    }

    /// Takes the top controller off the stack and returns it; the root stays, and the answer is then nil.
    @objc(popViewControllerAnimated:) func popViewController(animated: Bool) -> UIViewController? {
        guard nav.stack.count > 1 else { return nil }
        let top = nav.stack.removeLast()
        top.willMove(toParent: nil)
        updateDisplay(animated: animated)
        finishLeaving([top])
        return top
    }

    /// Takes off everything above the controller, returning it; nil when it is not in the stack or is the top.
    @objc(popToViewController:animated:) func popToViewController(_ viewController: UIViewController, animated: Bool) -> [UIViewController]? {
        guard let index = nav.stack.firstIndex(where: { $0 === viewController }), index < nav.stack.count - 1 else { return nil }
        let removed = Array(nav.stack[(index + 1)...])
        nav.stack.removeLast(removed.count)
        for controller in removed { controller.willMove(toParent: nil) }
        updateDisplay(animated: animated)
        finishLeaving(removed)
        return removed
    }

    /// Takes off everything above the root, returning it; nil with nothing to take off.
    @objc(popToRootViewControllerAnimated:) func popToRootViewController(animated: Bool) -> [UIViewController]? {
        guard let root = nav.stack.first else { return nil }
        return popToViewController(root, animated: animated)
    }

    // MARK: Bars, as state

    /// Whether the navigation bar is meant to be hidden; it is not at first.
    @objc(isNavigationBarHidden) final func navigationBarHiddenGetter() -> Bool { nav.barHidden }
    /// Whether the bar is hidden.
    @objc(navigationBarHidden) var isNavigationBarHidden: Bool {
        get { nav.barHidden }
        set { nav.barHidden = newValue }
    }
    /// Hides or shows the bar; nothing animates.
    @objc(setNavigationBarHidden:animated:) func setNavigationBarHidden(_ hidden: Bool, animated: Bool) { nav.barHidden = hidden }

    /// Whether the toolbar is meant to be hidden; it is at first.
    @objc(isToolbarHidden) final func toolbarHiddenGetter() -> Bool { nav.toolbarHidden }
    /// Whether the toolbar is hidden.
    @objc(toolbarHidden) var isToolbarHidden: Bool {
        get { nav.toolbarHidden }
        set { nav.toolbarHidden = newValue }
    }
    /// Hides or shows the toolbar; nothing animates.
    @objc(setToolbarHidden:animated:) func setToolbarHidden(_ hidden: Bool, animated: Bool) { nav.toolbarHidden = hidden }

    // MARK: Showing the top controller

    /// Only the controller being shown takes part in this one's appearance.
    @objc(_compatAppearingChildren) public override func _compatAppearingChildren() -> [UIViewController] {
        nav.displayed.map { [$0] } ?? []
    }

    /// As the navigation controller is about to appear, its top controller's view is put in place.
    @objc(viewWillAppear:) public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard let top = nav.stack.last, nav.displayed !== top else { return }
        delegate?.navigationController?(self, willShow: top, animated: animated)
        install(top)
        nav.owed = (top, animated)
    }

    /// Once it has appeared, the top controller is done moving in, and the delegate hears it was shown.
    @objc(viewDidAppear:) public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard let (top, shownAnimated) = nav.owed else { return }
        nav.owed = nil
        settleMove(of: top)
        delegate?.navigationController?(self, didShow: top, animated: shownAnimated)
    }
}

extension UINavigationController {
    /// Finishes the move of controllers that left the stack: out of the children, which tells them, and
    /// out of the view if they were still in it.
    @nonobjc fileprivate func finishLeaving(_ leaving: [UIViewController]) {
        for controller in leaving {
            nav.owedMove.removeAll { $0 === controller }
            if nav.displayed === controller {
                controller.viewIfLoaded?.removeFromSuperview()
                nav.displayed = nil
            }
            controller.removeFromParent()
        }
    }

    /// Tells a controller it did move here, if that is still owed.
    @nonobjc fileprivate func settleMove(of controller: UIViewController) {
        guard nav.owedMove.contains(where: { $0 === controller }) else { return }
        nav.owedMove.removeAll { $0 === controller }
        controller.didMove(toParent: self)
    }

    /// Puts a controller's view in this one, in place of the view that was there.
    @nonobjc fileprivate func install(_ top: UIViewController?) {
        if let shown = nav.displayed, shown !== top { shown.viewIfLoaded?.removeFromSuperview() }
        nav.displayed = top
        guard let top else { return }
        let content = top.view!
        guard let container = viewIfLoaded else { return }
        content.frame = container.bounds
        content.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        if content.superview !== container { container.addSubview(content) }
    }

    /// Makes what is shown follow the top of the stack: only while the navigation controller is on
    /// screen, with the callbacks of the delegate and the appearance of the two controllers.
    @nonobjc fileprivate func updateDisplay(animated: Bool) {
        let top = nav.stack.last
        guard isViewAppeared, nav.displayed !== top else { return }
        let old = nav.displayed
        if let top { delegate?.navigationController?(self, willShow: top, animated: animated) }
        old?._compatDisappear(animated: animated)
        install(top)
        top?._compatAppear(animated: animated)
        if let top { settleMove(of: top) }
        if let top { delegate?.navigationController?(self, didShow: top, animated: animated) }
    }
}

@objc(UINavigationControllerItem) @implementation
extension UIViewController {
    /// The nearest navigation controller above this one, itself if it is one.
    @objc var navigationController: UINavigationController? {
        var current: UIViewController? = self
        while let controller = current {
            if let found = controller as? UINavigationController { return found }
            current = controller.parent
        }
        return nil
    }
}

/// A navigation controller's values, in an object of their own.
final class NavigationRecord {
    var stack: [UIViewController] = []
    /// The controller whose view is in the navigation controller's view.
    var displayed: UIViewController?
    var barHidden = false
    var toolbarHidden = true
    /// The controller shown as the navigation controller began to appear, whose end of moving is owed.
    var owed: (UIViewController, Bool)?
    /// Controllers that joined the stack and have not been told yet that they did move to it.
    var owedMove: [UIViewController] = []
}
