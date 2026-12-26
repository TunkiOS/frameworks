import Foundation
import CoreGraphics
import ObjectiveC
import UIKitPrivate

@objc @implementation
extension UINavigationController {
    @nonobjc final let nav = NavigationRecord()

    /// A navigation controller read from an archive or a storyboard: its stack, bars and bar-hiding
    /// flags, on top of a controller's own values.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        decodeNavigation(from: coder)
    }

    /// Writes the bar and the bar-hiding flags after a controller's own values; the stack is written as
    /// the children.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeNavigation(to: coder)
    }

    /// A navigation controller with an empty stack.
    @objc override init() { super.init() }

    /// A navigation controller with an empty stack; the nib is not read.
    @objc(initWithNibName:bundle:) override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
    }

    /// A navigation controller with an empty stack whose bars are of the classes given.
    @objc(initWithNavigationBarClass:toolbarClass:) init(navigationBarClass: AnyClass?, toolbarClass: AnyClass?) {
        nav.barClass = navigationBarClass
        nav.toolbarClass = toolbarClass
        super.init()
    }

    /// A navigation controller whose stack is the root controller alone.
    @objc(initWithRootViewController:) init(rootViewController: UIViewController) {
        super.init()
        nav.stack = [rootViewController]
        addChild(rootViewController)
        nav.owedMove.append(rootViewController)
        syncBars(animated: false)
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
        nav.transition?.settle()
        let old = nav.stack
        let leaving = old.filter { controller in !wanted.contains { $0 === controller } }
        for controller in leaving { controller.willMove(toParent: nil) }
        nav.stack = wanted
        for (index, controller) in wanted.enumerated() where !old.contains(where: { $0 === controller }) {
            addChild(controller)
            if index < wanted.count - 1 { controller.didMove(toParent: self) } else { nav.owedMove.append(controller) }
        }
        stackChanged(from: old, leaving: leaving, animated: animated)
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
        nav.transition?.settle()
        let old = nav.stack
        nav.stack.append(viewController)
        addChild(viewController)
        nav.owedMove.append(viewController)
        stackChanged(from: old, leaving: [], animated: animated)
    }

    /// Takes the top controller off the stack and returns it; the root stays, and the answer is then nil.
    @objc(popViewControllerAnimated:) func popViewController(animated: Bool) -> UIViewController? {
        nav.transition?.settle()
        guard nav.stack.count > 1 else { return nil }
        let old = nav.stack
        let top = nav.stack.removeLast()
        top.willMove(toParent: nil)
        stackChanged(from: old, leaving: [top], animated: animated)
        return top
    }

    /// Takes off everything above the controller, returning it; nil when it is not in the stack or is the top.
    @objc(popToViewController:animated:) func popToViewController(_ viewController: UIViewController, animated: Bool) -> [UIViewController]? {
        nav.transition?.settle()
        guard let index = nav.stack.firstIndex(where: { $0 === viewController }), index < nav.stack.count - 1 else { return nil }
        let old = nav.stack
        let removed = Array(nav.stack[(index + 1)...])
        nav.stack.removeLast(removed.count)
        for controller in removed { controller.willMove(toParent: nil) }
        stackChanged(from: old, leaving: removed, animated: animated)
        return removed
    }

    /// Takes off everything above the root, returning it; nil with nothing to take off.
    @objc(popToRootViewControllerAnimated:) func popToRootViewController(animated: Bool) -> [UIViewController]? {
        guard let root = nav.stack.first else { return nil }
        return popToViewController(root, animated: animated)
    }

    // MARK: Bars

    /// Whether the navigation bar is hidden; it is not at first.
    @objc(isNavigationBarHidden) final func navigationBarHiddenGetter() -> Bool { nav.barHidden }
    /// Whether the bar is hidden.
    @objc(navigationBarHidden) var isNavigationBarHidden: Bool {
        get { nav.barHidden }
        set { setNavigationBarHidden(newValue, animated: false) }
    }
    /// Hides or shows the bar; nothing animates.
    @objc(setNavigationBarHidden:animated:) func setNavigationBarHidden(_ hidden: Bool, animated: Bool) {
        nav.barHidden = hidden
        navigationBar.isHidden = hidden
        layoutBars()
    }

    /// Whether the toolbar is meant to be hidden; it is at first.
    @objc(isToolbarHidden) final func toolbarHiddenGetter() -> Bool { nav.toolbarHidden }
    /// Whether the toolbar is hidden.
    @objc(toolbarHidden) var isToolbarHidden: Bool {
        get { nav.toolbarHidden }
        set { setToolbarHidden(newValue, animated: false) }
    }
    /// Hides or shows the toolbar; nothing animates.
    @objc(setToolbarHidden:animated:) func setToolbarHidden(_ hidden: Bool, animated: Bool) {
        nav.toolbarHidden = hidden
        toolbar.isHidden = hidden
        layoutBars()
    }

    /// The bar along the top, made on first use with this controller as its delegate.
    @objc var navigationBar: UINavigationBar {
        if let bar = nav.bar { return bar }
        let bar: UINavigationBar = makeView(of: nav.barClass, else: UINavigationBar.self)
        bar.autoresizingMask = [.flexibleWidth, .flexibleBottomMargin]
        bar.isHidden = nav.barHidden
        nav.bar = bar
        bar.delegate = self
        bar.setItems(nav.stack.map(\.navigationItem), animated: false)
        return bar
    }

    /// The bar along the bottom, made on first use.
    @objc var toolbar: UIToolbar! {
        if let toolbar = nav.toolbar { return toolbar }
        let toolbar: UIToolbar = makeView(of: nav.toolbarClass, else: UIToolbar.self)
        toolbar.autoresizingMask = [.flexibleWidth, .flexibleTopMargin]
        toolbar.isHidden = nav.toolbarHidden
        nav.toolbar = toolbar
        return toolbar
    }

    /// The pan from the leading edge that pops the top controller.
    @objc var interactivePopGestureRecognizer: UIGestureRecognizer? { gestures.pop }
    /// The pan over the content that pops the top controller.
    @objc var interactiveContentPopGestureRecognizer: UIGestureRecognizer? { gestures.contentPop }

    /// Pushes the controller.
    @objc(showViewController:sender:) public override func show(_ vc: UIViewController, sender: Any?) {
        pushViewController(vc, animated: true)
    }

    /// Whether the bars hide when the keyboard shows.
    @objc var hidesBarsWhenKeyboardAppears = false
    /// Whether a swipe hides and shows the bars; the swipe's pan is in the view only while it does.
    @objc var hidesBarsOnSwipe: Bool {
        get { nav.hidesOnSwipe }
        set {
            nav.hidesOnSwipe = newValue
            attach(gestures.swipe, newValue)
        }
    }
    /// The pan behind hiding on swipe.
    @objc var barHideOnSwipeGestureRecognizer: UIPanGestureRecognizer { gestures.swipe }
    /// Whether the bars hide in a compact height.
    @objc var hidesBarsWhenVerticallyCompact = false
    /// Whether a tap toggles the bars; the tap is in the view only while it does.
    @objc var hidesBarsOnTap: Bool {
        get { nav.hidesOnTap }
        set {
            nav.hidesOnTap = newValue
            attach(gestures.tap, newValue)
        }
    }
    /// The tap behind toggling the bars.
    @objc unowned(unsafe) var barHideOnTapGestureRecognizer: UITapGestureRecognizer { gestures.tap }

    /// Pops the top controller as the interactive pop would, if the gesture is enabled and the root is
    /// not on top.
    @objc func _compatInteractivePop() -> Bool {
        guard gestures.pop.isEnabled, nav.stack.count > 1 else { return false }
        return popViewController(animated: true) != nil
    }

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

    /// The bars follow the view's size and safe area.
    @objc(viewDidLayoutSubviews) public override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        layoutBars()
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

    /// Puts a controller's view in this one, in place of the view that was there, with the bars over it.
    @nonobjc fileprivate func install(_ top: UIViewController?) {
        if nav.transition == nil, let shown = nav.displayed, shown !== top { shown.viewIfLoaded?.removeFromSuperview() }
        nav.displayed = top
        toolbar.setItems(top?.toolbarItems, animated: false)
        guard let top else { return }
        let content = top.view!
        guard let container = viewIfLoaded else { return }
        content.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        layoutBars()
        if nav.transition == nil, content.superview !== container { container.addSubview(content) }
        container.addSubview(navigationBar)
        container.addSubview(toolbar)
        if gestures.pop.view !== container { container.addGestureRecognizer(gestures.pop) }
        if gestures.contentPop.view !== container { container.addGestureRecognizer(gestures.contentPop) }
        attach(gestures.swipe, nav.hidesOnSwipe)
        attach(gestures.tap, nav.hidesOnTap)
    }

    /// Makes the bar follow the stack's navigation items.
    @nonobjc fileprivate func syncBars(animated: Bool) {
        nav.bar?.setItems(nav.stack.map(\.navigationItem), animated: animated)
    }

    /// The gestures, made on first use.
    @nonobjc fileprivate var gestures: NavigationGestures {
        if let made = nav.gestures { return made }
        let made = NavigationGestures(owner: self)
        nav.gestures = made
        return made
    }

    /// Puts a gesture in the view, or takes it out.
    @nonobjc fileprivate func attach(_ gesture: UIGestureRecognizer, _ wanted: Bool) {
        if wanted, let container = viewIfLoaded, gesture.view !== container {
            container.addGestureRecognizer(gesture)
        } else if !wanted, let holder = gesture.view {
            holder.removeGestureRecognizer(gesture)
        }
    }

    /// Shows a new stack: with the animation the delegate gives, if any, for a change it is asked to animate on
    /// screen, else at once. Controllers that left the stack are let go once their views are.
    @nonobjc fileprivate func stackChanged(from old: [UIViewController], leaving: [UIViewController], animated: Bool) {
        syncBars(animated: animated)
        guard animated, isViewAppeared, let container = viewIfLoaded, let shown = nav.displayed, let top = nav.stack.last, shown !== top,
              let animator = delegate?.navigationController?(self, animationControllerFor: old.contains { $0 === top } ? .pop : .push,
                                                             from: shown, to: top) else {
            updateDisplay(animated: animated)
            finishLeaving(leaving)
            nav.stackChanged?()
            return
        }
        let interaction = delegate?.navigationController?(self, interactionControllerForAnimationController: animator)
        let transition = ContainerTransition(from: shown, to: top, in: container, animator: animator)
        nav.transition = transition
        shown.beginDisappearance(true)
        top.beginAppearance(true)
        delegate?.navigationController?(self, willShow: top, animated: true)
        install(top)
        transition.run(interaction) { [weak self] completed in
            self?.transitionEnded(from: shown, to: top, completed: completed, old: old, leaving: leaving)
        }
    }

    /// Finishes a change the delegate animated, or puts the stack back when it was cancelled.
    @nonobjc private func transitionEnded(from shown: UIViewController, to top: UIViewController, completed: Bool,
                                          old: [UIViewController], leaving: [UIViewController]) {
        nav.transition = nil
        if completed {
            install(top)
            shown.endDisappearance(true)
            top.endAppearance(true)
            settleMove(of: top)
            delegate?.navigationController?(self, didShow: top, animated: true)
            finishLeaving(leaving)
            nav.stackChanged?()
            return
        }
        top.beginDisappearance(true)
        top.endDisappearance(true)
        let joined = nav.stack.filter { controller in !old.contains { $0 === controller } }
        nav.stack = old
        syncBars(animated: false)
        nav.displayed = shown
        shown.beginAppearance(true)
        install(shown)
        shown.endAppearance(true)
        delegate?.navigationController?(self, willShow: shown, animated: true)
        delegate?.navigationController?(self, didShow: shown, animated: true)
        for controller in joined { controller.willMove(toParent: nil) }
        finishLeaving(joined)
        nav.stackChanged?()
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
    /// The controller's navigation item, made on first use with the controller's title.
    @objc var navigationItem: UINavigationItem {
        let bars = barItems
        if let item = bars.navigationItem { return item }
        let item = UINavigationItem()
        item.title = title
        bars.navigationItem = item
        return item
    }

    /// Whether the bottom bars hide while the controller is pushed.
    @objc var hidesBottomBarWhenPushed: Bool {
        get { barItems.hidesBottomBar }
        set { barItems.hidesBottomBar = newValue }
    }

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

@objc(UINavigationControllerContextualToolbarItems) @implementation
extension UIViewController {
    /// The toolbar items, nil at first.
    @objc var toolbarItems: [UIBarButtonItem]? {
        get { barItems.toolbarItems }
        set { setToolbarItems(newValue, animated: false) }
    }

    /// Sets the toolbar items, and the navigation controller's toolbar's if this controller is shown in it.
    @objc(setToolbarItems:animated:) func setToolbarItems(_ toolbarItems: [UIBarButtonItem]?, animated: Bool) {
        barItems.toolbarItems = toolbarItems
        if let navigation = parent as? UINavigationController, navigation.topViewController === self, navigation.viewIfLoaded != nil {
            navigation.toolbar.setItems(toolbarItems, animated: animated)
        }
    }
}

// A navigation controller in an archive. The keys, and which values are written and read, were
// recorded from the system's UIKit on Mac Catalyst 27.0 by archiving and decoding navigation
// controllers and by reading storyboards compiled by ibtool; Tests/ContainerArchivingTests.swift
// pins them.
extension UINavigationController {
    /// Reads the stack, the bars and the flags.
    @nonobjc fileprivate func decodeNavigation(from coder: NSCoder) {
        if let bar = coder.decodeObject(forKey: "UINavigationBar") as? UINavigationBar {
            nav.bar = bar
            bar.delegate = self
        }
        if let toolbar = coder.decodeObject(forKey: "UIToolbar") as? UIToolbar { nav.toolbar = toolbar }
        // QUIRK: with no list of controllers the stack is the children; observed by decoding navigation
        // controllers on Mac Catalyst 27.0, pinned by runContainerArchivingTests.
        let listed = coder.decodeObject(forKey: "UIViewControllers") as? [UIViewController] ?? children
        var stack: [UIViewController] = []
        for controller in listed where controller !== self && !stack.contains(where: { $0 === controller }) { stack.append(controller) }
        for controller in stack {
            if children.contains(where: { $0 === controller }) { controller.state.parent = self } else { addChild(controller) }
        }
        nav.stack = stack
        if let top = stack.last { nav.owedMove.append(top) }
        nav.barHidden = coder.decodeBool(forKey: "UINavigationBarHidden")
        nav.bar?.isHidden = nav.barHidden
        nav.toolbarHidden = !coder.decodeBool(forKey: "UIToolbarShown")
        nav.toolbar?.isHidden = nav.toolbarHidden
        hidesBarsWhenKeyboardAppears = coder.decodeBool(forKey: "UINavigationControllerCondensesBarsWhenKeyboardAppears")
        nav.hidesOnSwipe = coder.decodeBool(forKey: "UINavigationControllerCondensesBarsOnSwipe")
        hidesBarsWhenVerticallyCompact = coder.decodeBool(forKey: "UINavigationControllerHidesBarsWhenVerticallyCompact")
        nav.hidesOnTap = coder.decodeBool(forKey: "UINavigationControllerHidesBarsOnTap")
        syncBars(animated: false)
    }

    /// Writes the bar, once it is made, and the flags that are set.
    @nonobjc fileprivate func encodeNavigation(to coder: NSCoder) {
        coder.encode(true, forKey: "UIWantsFullScreenLayout")
        if let bar = nav.bar { coder.encode(bar, forKey: "UINavigationBar") }
        if nav.barHidden { coder.encode(true, forKey: "UINavigationBarHidden") }
        if !nav.toolbarHidden { coder.encode(true, forKey: "UIToolbarShown") }
        // QUIRK: the gap between pushed views is written, always 20 points; observed by archiving
        // navigation controllers on Mac Catalyst 27.0, pinned by runContainerArchivingTests.
        coder.encode(Float(20), forKey: "UINavigationControllerTransitionGap")
        if hidesBarsWhenKeyboardAppears { coder.encode(true, forKey: "UINavigationControllerCondensesBarsWhenKeyboardAppears") }
        if nav.hidesOnSwipe { coder.encode(true, forKey: "UINavigationControllerCondensesBarsOnSwipe") }
        if hidesBarsWhenVerticallyCompact { coder.encode(true, forKey: "UINavigationControllerHidesBarsWhenVerticallyCompact") }
        if nav.hidesOnTap { coder.encode(true, forKey: "UINavigationControllerHidesBarsOnTap") }
    }
}

/// The navigation bar's delegate is its navigation controller, which turns the back button's pop of the
/// top item into a pop of the top controller.
extension UINavigationController: UINavigationBarDelegate {
    /// Pops the top controller in place of the item, so that the bar follows the stack.
    @objc(navigationBar:shouldPopItem:) public func navigationBar(_ navigationBar: UINavigationBar, shouldPop item: UINavigationItem) -> Bool {
        guard viewControllers.count > 1, viewControllers.last?.navigationItem === item else { return true }
        _ = popViewController(animated: true)
        return false
    }
}

/// Makes a view of a class that may be nil, through its `-init`.
@MainActor func makeView<View: UIView>(of chosen: AnyClass?, else fallback: View.Type) -> View {
    guard let chosen, chosen is View.Type else { return fallback.init(frame: .zero) }
    let made = (chosen as AnyObject).perform(NSSelectorFromString("new"))?.takeRetainedValue()
    return made as? View ?? fallback.init(frame: .zero)
}

/// The gestures of a navigation controller and the object they call.
final class NavigationGestures: NSObject {
    weak var owner: UINavigationController?
    var pop: UIScreenEdgePanGestureRecognizer!
    var contentPop: UIPanGestureRecognizer!
    var swipe: UIPanGestureRecognizer!
    var tap: UITapGestureRecognizer!

    @MainActor init(owner: UINavigationController) {
        self.owner = owner
        super.init()
        pop = UIScreenEdgePanGestureRecognizer(target: self, action: #selector(popEnded(_:)))
        pop.edges = .left
        contentPop = UIPanGestureRecognizer(target: self, action: #selector(popEnded(_:)))
        swipe = UIPanGestureRecognizer(target: self, action: #selector(swiped(_:)))
        tap = UITapGestureRecognizer(target: self, action: #selector(tapped(_:)))
    }

    /// Pops when a pop gesture ends.
    @MainActor @objc func popEnded(_ gesture: UIGestureRecognizer) {
        guard gesture.state == .ended else { return }
        _ = owner?._compatInteractivePop()
    }

    /// Hides the bars on a swipe up and shows them on a swipe down.
    @MainActor @objc func swiped(_ gesture: UIPanGestureRecognizer) {
        guard gesture.state == .ended, let owner, let view = owner.viewIfLoaded else { return }
        let hide = gesture.translation(in: view).y < 0
        owner.setNavigationBarHidden(hide, animated: true)
    }

    /// Toggles the bars on a tap.
    @MainActor @objc func tapped(_ gesture: UITapGestureRecognizer) {
        guard let owner else { return }
        owner.setNavigationBarHidden(!owner.isNavigationBarHidden, animated: true)
    }
}

/// What a controller shows in bars, kept with the controller.
final class ControllerBarItems {
    var navigationItem: UINavigationItem?
    var tabBarItem: UITabBarItem?
    var toolbarItems: [UIBarButtonItem]?
    var hidesBottomBar = false
    /// The tab whose provider made the controller.
    weak var tab: UITab?
}

private nonisolated(unsafe) var barItemsKey: UInt8 = 0

extension UIViewController {
    /// The controller's bar items, made on first use.
    @nonobjc var barItems: ControllerBarItems {
        if let found = objc_getAssociatedObject(self, &barItemsKey) as? ControllerBarItems { return found }
        let made = ControllerBarItems()
        objc_setAssociatedObject(self, &barItemsKey, made, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return made
    }

    /// Gives a new title to the navigation and tab bar items that have been made.
    @nonobjc func titleDidChange(_ title: String?) {
        guard let bars = objc_getAssociatedObject(self, &barItemsKey) as? ControllerBarItems else { return }
        bars.navigationItem?.title = title
        bars.tabBarItem?.title = title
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
    var barClass: AnyClass?
    var toolbarClass: AnyClass?
    var bar: UINavigationBar?
    var toolbar: UIToolbar?
    var gestures: NavigationGestures?
    var hidesOnSwipe = false
    var hidesOnTap = false
    /// Hears that the stack changed and what it shows follows, for the tab bar controller whose More list this is.
    var stackChanged: (() -> Void)?
    /// The change the delegate is animating.
    var transition: ContainerTransition?
    /// How the bars follow the content (see NavigationBarFollowing.swift).
    let following = NavigationBarFollowing()
}
