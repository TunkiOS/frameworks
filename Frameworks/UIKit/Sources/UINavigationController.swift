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
        setUpAsContainer(from: coder)
        decodeNavigation(from: coder)
    }

    /// Writes the bar and the bar-hiding flags after a controller's own values; the stack is written as
    /// the children.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeNavigation(to: coder)
    }

    /// A navigation controller with an empty stack; the nib is not read.
    @objc(initWithNibName:bundle:) override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        setUpAsContainer()
    }

    /// A navigation controller with an empty stack whose bars are of the classes given.
    @objc(initWithNavigationBarClass:toolbarClass:) init(navigationBarClass: AnyClass?, toolbarClass: AnyClass?) {
        nav.barClass = navigationBarClass
        nav.toolbarClass = toolbarClass
        super.init(nibName: nil, bundle: nil)
        setUpAsContainer()
    }

    /// A navigation controller whose stack is the root controller alone.
    ///
    /// QUIRK: its view is loaded before this returns, as it is by a push; observed on Mac Catalyst 27.0, pinned by
    /// runNavigationChangeTests.
    @objc(initWithRootViewController:) init(rootViewController: UIViewController) {
        super.init(nibName: nil, bundle: nil)
        setUpAsContainer()
        loadViewIfNeeded()
        nav.stack = [rootViewController]
        addChild(rootViewController)
        nav.owedMove = rootViewController
        syncBars(animated: false)
    }

    /// The delegate, which is not retained.
    @objc weak var delegate: (any UINavigationControllerDelegate)?

    // MARK: The stack

    /// A copy of the stack, root first.
    ///
    /// QUIRK: one on top that leaves with an animated change of the whole stack is first in the list until that begins;
    /// observed on Mac Catalyst 27.0, pinned by runNavigationChangeTests.
    @objc var viewControllers: [UIViewController] {
        get { (nav.change?.replaced).map { [$0] + nav.stack } ?? nav.stack }
        set { setViewControllers(newValue, animated: false) }
    }

    /// Replaces the stack. Controllers no longer in it leave as children; new ones join, and all but the
    /// last are done moving at once. The last is shown when the navigation controller is on screen, as its view is laid out
    /// next (NavigationChange.swift).
    ///
    /// QUIRK: a controller given twice raises NSInternalInconsistencyException; observed on Mac Catalyst 27.0, pinned by
    /// runControllerCallbackTests.
    @objc(setViewControllers:animated:) func setViewControllers(_ viewControllers: [UIViewController], animated: Bool) {
        let wanted = viewControllers
        if Set(wanted.map(ObjectIdentifier.init)).count < wanted.count {
            NSException(name: .internalInconsistencyException, reason: "A view controller can be in the stack of \(self) only once", userInfo: nil).raise()
            return
        }
        guard !waits(animated, { _ = $0.setViewControllers(wanted, animated: animated) }) else { return }
        let old = nav.stack
        let leaving = old.filter { controller in !wanted.contains { $0 === controller } }
        letGo(leaving)
        nav.stack = wanted
        for (index, controller) in wanted.enumerated() where !old.contains(where: { $0 === controller }) {
            addChild(controller)
            if index < wanted.count - 1 { controller.didMove(toParent: self) } else { nav.owedMove = controller }
            (controller as? UINavigationController)?.syncBars(animated: false)
        }
        stackChanged(from: old, animated: animated)
        if let change = nav.change, change.animated, leaving.contains(where: { $0 === change.shown }) { change.replaced = change.shown }
    }

    /// The last controller of the stack.
    @objc var topViewController: UIViewController? { nav.stack.last }

    /// The top controller, or the last of the controllers presented from it. Of a navigation controller on top it is the one
    /// that is visible there.
    @objc var visibleViewController: UIViewController? {
        var current = nav.stack.last
        if let inner = current as? UINavigationController, let visible = inner.visibleViewController { current = visible }
        // QUIRK: a search that goes on is not; observed on Mac Catalyst 27.0, pinned by runContainerProgramTests.
        while let presented = current?.presentedViewController, !(presented is UISearchController) { current = presented }
        return current
    }

    /// Puts the controller on top. One that is in the stack already raises an exception, and so does a navigation controller.
    ///
    /// QUIRK: NSInvalidArgumentException for both; observed on Mac Catalyst 27.0, pinned by runControllerCallbackTests.
    @objc(pushViewController:animated:) func pushViewController(_ viewController: UIViewController, animated: Bool) {
        if nav.stack.contains(where: { $0 === viewController }) {
            NSException(name: .invalidArgumentException,
                        reason: "Pushing the same view controller instance more than once is not supported",
                        userInfo: nil).raise()
        }
        if viewController is UINavigationController {
            NSException(name: .invalidArgumentException, reason: "A navigation controller cannot be pushed on \(self)", userInfo: nil).raise()
            return
        }
        push(viewController, animated: animated)
    }

    /// Puts a controller of any kind on top: a collapsed split view and the More list have navigation controllers there.
    @nonobjc final func push(_ viewController: UIViewController, animated: Bool) {
        loadViewIfNeeded()
        guard !waits(animated, { $0.push(viewController, animated: animated) }) else { return }
        let old = nav.stack
        nav.stack.append(viewController)
        addChild(viewController)
        nav.owedMove = viewController
        (viewController as? UINavigationController)?.syncBars(animated: false)
        stackChanged(from: old, animated: animated)
    }

    /// Takes the top controller off the stack and returns it; the root stays, and the answer is then nil.
    @objc(popViewControllerAnimated:) func popViewController(animated: Bool) -> UIViewController? {
        // One that has to wait is for the controller on top by then.
        guard !waits(animated, { _ = $0.popViewController(animated: animated) }) else { return nav.stack.last }
        guard nav.stack.count > 1 else { return nil }
        let old = nav.stack
        let top = nav.stack.removeLast()
        letGo([top])
        stackChanged(from: old, animated: animated)
        return top
    }

    /// Takes off everything above the controller, returning it; nil when it is not in the stack or is the top.
    @objc(popToViewController:animated:) func popToViewController(_ viewController: UIViewController, animated: Bool) -> [UIViewController]? {
        guard !waits(animated, { _ = $0.popToViewController(viewController, animated: animated) }) else { return nil }
        guard let index = nav.stack.firstIndex(where: { $0 === viewController }), index < nav.stack.count - 1 else { return nil }
        let old = nav.stack
        let removed = Array(nav.stack[(index + 1)...])
        nav.stack.removeLast(removed.count)
        letGo(removed)
        stackChanged(from: old, animated: animated)
        return removed
    }

    /// Takes off everything above the root, returning it; nil with nothing to take off.
    @objc(popToRootViewControllerAnimated:) func popToRootViewController(animated: Bool) -> [UIViewController]? {
        guard let root = nav.stack.first else { return nil }
        return popToViewController(root, animated: animated)
    }

    // MARK: Bars

    /// Whether the bar is hidden.
    @objc(navigationBarHidden) var isNavigationBarHidden: Bool {
        @objc(isNavigationBarHidden) get { nav.barHidden }
        set { setNavigationBarHidden(newValue, animated: false) }
    }
    /// Hides or shows the bar, which slides over the top edge when it is to be animated.
    @objc(setNavigationBarHidden:animated:) func setNavigationBarHidden(_ hidden: Bool, animated: Bool) {
        let bar = navigationBar, slides = animated && hidden != nav.barHidden
        nav.barHidden = hidden
        if !hidden { forgetHiding(bar: true) }
        slideBar(bar, hidden: hidden, animated: slides, away: -(bar.frame.maxY > 0 ? bar.frame.maxY : BarSizes.toolbar))
    }

    /// Whether the toolbar is hidden.
    @objc(toolbarHidden) var isToolbarHidden: Bool {
        @objc(isToolbarHidden) get { nav.toolbarHidden }
        set { setToolbarHidden(newValue, animated: false) }
    }
    /// Hides or shows the toolbar, which slides over the bottom edge when it is to be animated.
    @objc(setToolbarHidden:animated:) func setToolbarHidden(_ hidden: Bool, animated: Bool) {
        let toolbar = self.toolbar!, slides = animated && hidden != nav.toolbarHidden
        nav.toolbarHidden = hidden
        if !hidden { forgetHiding(toolbar: true) }
        slideBar(toolbar, hidden: hidden, animated: slides, away: BarSizes.toolbar + (viewIfLoaded?.safeAreaInsets.bottom ?? 0))
    }

    /// The bar along the top, made on first use with this controller as its delegate.
    @objc var navigationBar: UINavigationBar {
        if let bar = nav.bar { return bar }
        let bar: UINavigationBar = makeView(of: nav.barClass, else: UINavigationBar.self)
        bar.autoresizingMask = [.flexibleWidth, .flexibleBottomMargin]
        bar.isHidden = nav.barHidden
        nav.bar = bar
        bar.delegate = self
        bar.setItems(itemsInBar, animated: false)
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

    /// The pan from the leading edge that pops the top controller, in the view from when that is loaded.
    ///
    /// QUIRK: there is none before, nor of the other pan; observed on Mac Catalyst 27.0, pinned by
    /// runControllerDefaultTests.
    @objc var interactivePopGestureRecognizer: UIGestureRecognizer? { isViewLoaded ? gestures.pop : nil }
    /// The pan over the content that pops the top controller, in the view from when that is loaded.
    @objc var interactiveContentPopGestureRecognizer: UIGestureRecognizer? { isViewLoaded ? gestures.contentPop : nil }

    /// Makes the view, with the pans that pop in it.
    @objc public override func loadView() {
        super.loadView()
        attachPops()
    }

    /// The bar's command to go back, Command-[, once the view is loaded, before those a program added.
    ///
    /// QUIRK: it is there whatever the stack holds; observed on Mac Catalyst 27.0, pinned by runControllerDefaultTests.
    /// There its action is private and was not seen to do anything when sent by hand; here it goes back.
    @objc public override var keyCommands: [UIKeyCommand]? {
        guard isViewLoaded else { return super.keyCommands }
        let back = nav.backCommand ?? UIKeyCommand(input: "[", modifierFlags: .command, action: #selector(goBack(_:)))
        nav.backCommand = back
        return [back] + (super.keyCommands ?? [])
    }

    /// Going back needs something to go back to, and renaming a delegate that lets it begin.
    @objc(canPerformAction:withSender:) public override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        if action == #selector(goBack(_:)) { return nav.stack.count > 1 }
        if action == #selector(rename(_:)) { return topViewController?.navigationItem.canBeRenamed ?? false }
        return super.canPerformAction(action, withSender: sender)
    }

    /// Has the user rename what the controller on top shows, in its title, for `rename:` (UINavigationControllerRenaming.m).
    @objc(_compatRenameTitle) private func renameTitle() {
        guard let item = topViewController?.navigationItem, item.__renameDelegate != nil, isViewLoaded else { return }
        navigationBar.rename(item)
    }

    /// The controller on top, the bar while it shows, then the view.
    ///
    /// QUIRK: before the view is loaded only the bar; observed on Mac Catalyst 27.0, pinned by runControllerDefaultTests.
    @objc public override var preferredFocusEnvironments: [any UIFocusEnvironment] {
        let bar: [any UIFocusEnvironment] = nav.barHidden ? [] : [navigationBar]
        guard let view = viewIfLoaded else { return bar }
        let top: [any UIFocusEnvironment] = topViewController.map { [$0] } ?? []
        return top + bar + [view]
    }

    /// The controllers in the stack get their appearance callbacks from this one, not from their parent's rule.
    @objc public override var shouldAutomaticallyForwardAppearanceMethods: Bool { false }

    // QUIRK: the top controller decides whether the status bar and the home indicator show and whether the pointer is
    // locked, but the status bar's style only while the navigation bar is hidden, and the screen edges never; observed on
    // Mac Catalyst 27.0, pinned by runControllerDefaultTests.

    /// The top controller while the bar is hidden: over a bar, its look decides.
    @objc(childViewControllerForStatusBarStyle) public override var childForStatusBarStyle: UIViewController? {
        nav.barHidden ? topViewController : nil
    }
    /// The top controller.
    @objc(childViewControllerForStatusBarHidden) public override var childForStatusBarHidden: UIViewController? { topViewController }
    /// The top controller.
    @objc(childViewControllerForHomeIndicatorAutoHidden) public override var childForHomeIndicatorAutoHidden: UIViewController? { topViewController }
    /// The top controller.
    @objc public override var childViewControllerForPointerLock: UIViewController? { topViewController }

    /// Pushes the controller.
    @objc(showViewController:sender:) public override func show(_ vc: UIViewController, sender: Any?) {
        pushViewController(vc, animated: true)
    }

    /// Whether the bars hide when the keyboard shows.
    @objc var hidesBarsWhenKeyboardAppears: Bool {
        get { nav.hiding.forKeyboard }
        set { nav.hiding.forKeyboard = newValue; watchKeyboard() }
    }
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
    @objc var hidesBarsWhenVerticallyCompact: Bool {
        get { nav.hiding.inCompactHeight }
        set {
            nav.hiding.inCompactHeight = newValue
            // The next layout looks at the height again.
            nav.hiding.wasCompact = false
            viewIfLoaded?.setNeedsLayout()
        }
    }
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

    // QUIRK: the controller shown hears of this one's appearance from inside these, so before what a subclass does after it
    // calls them; observed on Mac Catalyst 27.0, pinned by runNavigationChangeTests.

    /// The controller shown is about to appear with this one; another one on top by now is shown as the view is laid out.
    ///
    /// QUIRK: the delegate hears that it will be shown, unless it only comes back as what covered it goes; observed on Mac
    /// Catalyst 27.0, pinned by runNavigationChangeTests and runControllerCallbackTests.
    @objc(viewWillAppear:) public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        nav.wasShown = true
        guard let shown = nav.displayed, shown === nav.stack.last, !shown.isShown else { viewIfLoaded?.setNeedsLayout(); return }
        shown.beginAppearance(animated, with: self)
        if !comesBack { delegate?.navigationController?(self, willShow: shown, animated: animated) }
    }

    /// The controller shown is in place with this one.
    @objc(viewIsAppearing:) public override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)
        nav.displayed?.announceWhenPlaced()
    }

    /// The controller shown appeared with this one.
    ///
    /// QUIRK: when this one came by itself to another container, as the tab chosen in a tab bar controller does, the delegate
    /// hears once more what it shows; observed on Mac Catalyst 27.0, pinned by runNavigationChangeTests.
    @objc(viewDidAppear:) public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard nav.transition == nil, let shown = nav.displayed else { return }
        shown.endAppearance(animated)
        settleMove(of: shown)
        if state.isOrigin, state.parent != nil { delegate?.navigationController?(self, didShow: shown, animated: animated) }
    }

    /// The controller shown disappears with this one.
    @objc(viewWillDisappear:) public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if let shown = nav.displayed, shown.isShown { shown.beginDisappearance(animated) }
    }

    /// The controller shown disappeared with this one, and leaves if the stack has it no more.
    @objc(viewDidDisappear:) public override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        nav.displayed?.endDisappearance(animated)
        settleUnshown()
        changeUnderCover(goes: false)
    }

    /// The bars follow the view's size and safe area.
    @objc(viewDidLayoutSubviews) public override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        layoutBars()
    }
}

extension UINavigationController {
    /// Hides or shows a bar and lays the content out for it. A bar that slides moves by a distance out of the view,
    /// or in from there; the content goes along.
    @nonobjc fileprivate func slideBar(_ bar: UIView, hidden: Bool, animated: Bool, away distance: CGFloat) {
        guard animated, isViewAppeared, UIView.areAnimationsEnabled else {
            bar.isHidden = hidden
            return layoutBars()
        }
        let duration = UINavigationController.hideShowBarDuration, away = CGPoint(x: 0, y: distance)
        if hidden { bar.slideOutPicture(by: away, duration: duration) }
        bar.isHidden = hidden
        UIView.animate(withDuration: duration) { self.layoutBars() }
        if !hidden { bar.slideIn(from: away, duration: duration) }
    }

    /// Puts a controller's view in this one, in place of the view that was there, with the bars over it.
    @nonobjc func install(_ top: UIViewController?) {
        if nav.transition == nil, let shown = nav.displayed, shown !== top { shown.viewIfLoaded?.removeFromSuperview() }
        nav.displayed = top
        syncToolbar(animated: false)
        guard let top else { return }
        let content = top.view!
        guard let container = viewIfLoaded else { return }
        content.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        layoutBars()
        if nav.transition == nil, content.superview !== container { container.addSubview(content) }
        container.addSubview(navigationBar)
        container.addSubview(toolbar)
        attachPops()
        attach(gestures.swipe, nav.hidesOnSwipe)
        attach(gestures.tap, nav.hidesOnTap)
        enclosing?.layoutBars()
    }

    /// Makes the bar follow the stack's navigation items.
    @nonobjc func syncBars(animated: Bool) {
        nav.bar?.setItems(itemsInBar, animated: animated)
        enclosing?.syncBars(animated: animated)
    }

    /// The gestures, made on first use.
    @nonobjc var gestures: NavigationGestures {
        if let made = nav.gestures { return made }
        let made = NavigationGestures(owner: self)
        nav.gestures = made
        return made
    }

    /// Puts the pans that pop in the view.
    @nonobjc fileprivate func attachPops() {
        attach(gestures.pop, true)
        attach(gestures.contentPop, true)
    }

    /// Goes back as the bar's button does.
    @objc(_compatGoBack:) fileprivate func goBack(_ sender: Any?) {
        guard nav.stack.count > 1 else { return }
        if nav.bar?._compatTapBackButton() != true { _ = popViewController(animated: true) }
    }

    /// Puts a gesture in the view, or takes it out.
    @nonobjc func attach(_ gesture: UIGestureRecognizer, _ wanted: Bool) {
        if wanted, let container = viewIfLoaded, gesture.view !== container {
            container.addGestureRecognizer(gesture)
        } else if !wanted, let holder = gesture.view {
            holder.removeGestureRecognizer(gesture)
        }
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

    /// The nearest navigation controller above this one; a navigation controller is not its own.
    @objc var navigationController: UINavigationController? {
        var current = parent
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
            navigation.syncToolbar(animated: animated)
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
        nav.owedMove = stack.last
        nav.barHidden = coder.decodeBool(forKey: "UINavigationBarHidden")
        nav.bar?.isHidden = nav.barHidden
        nav.toolbarHidden = !coder.decodeBool(forKey: "UIToolbarShown")
        nav.toolbar?.isHidden = nav.toolbarHidden
        hidesBarsWhenKeyboardAppears = coder.decodeBool(forKey: "UINavigationControllerCondensesBarsWhenKeyboardAppears")
        nav.hidesOnSwipe = coder.decodeBool(forKey: "UINavigationControllerCondensesBarsOnSwipe")
        hidesBarsWhenVerticallyCompact = coder.decodeBool(forKey: "UINavigationControllerHidesBarsWhenVerticallyCompact")
        nav.hidesOnTap = coder.decodeBool(forKey: "UINavigationControllerHidesBarsOnTap")
        if isViewLoaded { attachPops() }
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
        // One of the controllers that a navigation controller on top of the stack has.
        if let top = nav.stack.last as? UINavigationController, top.nav.stack.count > 1, top.topViewController?.navigationItem === item {
            _ = top.popViewController(animated: true)
            return false
        }
        guard viewControllers.count > 1, viewControllers.last.map({ ($0 as? UINavigationController)?.topViewController ?? $0 })?.navigationItem === item else { return true }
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

/// A pan from the edge its view's layout starts at, unless a program chooses other edges. The direction is asked for
/// at each touch, as it can change while the view is on screen.
final class LeadingEdgePanGestureRecognizer: UIScreenEdgePanGestureRecognizer {
    override var edges: UIRectEdge {
        get {
            let chosen = super.edges
            guard chosen.isEmpty else { return chosen }
            return view?.effectiveUserInterfaceLayoutDirection == .rightToLeft ? .right : .left
        }
        set { super.edges = newValue }
    }
}

/// The gestures of a navigation controller and the object they call.
final class NavigationGestures: NSObject, UIGestureRecognizerDelegate {
    weak var owner: UINavigationController?
    var pop: UIScreenEdgePanGestureRecognizer!
    var contentPop: UIPanGestureRecognizer!
    var swipe: UIPanGestureRecognizer!
    var tap: UITapGestureRecognizer!

    @MainActor init(owner: UINavigationController) {
        self.owner = owner
        super.init()
        pop = LeadingEdgePanGestureRecognizer(target: self, action: #selector(popped(_:)))
        contentPop = UIPanGestureRecognizer(target: self, action: #selector(popped(_:)))
        contentPop.delegate = self
        swipe = UIPanGestureRecognizer(target: self, action: #selector(swiped(_:)))
        tap = UITapGestureRecognizer(target: self, action: #selector(tapped(_:)))
    }

    /// A pan over the content pops only when it goes towards the trailing edge, and with something to pop.
    @MainActor func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let owner, let view = owner.viewIfLoaded, owner.nav.stack.count > 1, owner.nav.transition == nil else { return false }
        let way = contentPop.translation(in: view), forwards = view.effectiveUserInterfaceLayoutDirection == .rightToLeft ? -way.x : way.x
        return forwards > abs(way.y)
    }

    /// Takes a pop along with the finger, and lets it go on or back where that lifts.
    @MainActor @objc func popped(_ gesture: UIPanGestureRecognizer) {
        guard let owner, let view = owner.viewIfLoaded else { return }
        let moved = gesture.translation(in: view).x
        switch gesture.state {
        case .began:
            owner.dragPop()
            owner.nav.dragged?.update(moved: moved)
        case .changed: owner.nav.dragged?.update(moved: moved)
        case .ended, .cancelled:
            owner.nav.dragged?.end(moved: moved, velocity: gesture.velocity(in: view).x, cancelled: gesture.state == .cancelled)
            owner.nav.dragged = nil
        default: break
        }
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
        if !owner.showBarsAgain() { owner.setNavigationBarHidden(!owner.isNavigationBarHidden, animated: true) }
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
    /// The `UIBarContainerBehavior` given.
    var barContainer = 0
    var stack: [UIViewController] = []
    /// The controller whose view is in the navigation controller's view.
    var displayed: UIViewController?
    var barHidden = false
    var toolbarHidden = true
    /// The controller last put on top, until it was told that it did move here.
    var owedMove: UIViewController?
    /// The item that has the search bar in the toolbar.
    var toolbarSearch: UIBarButtonItem?
    var barClass: AnyClass?
    var toolbarClass: AnyClass?
    var bar: UINavigationBar?
    var toolbar: UIToolbar?
    var gestures: NavigationGestures?
    /// The command to go back, once it is made.
    var backCommand: UIKeyCommand?
    var hidesOnSwipe = false
    var hidesOnTap = false
    /// What hides the bars by itself.
    let hiding = BarHiding()
    /// Hears that the stack changed and what it shows follows, for the tab bar controller whose More list this is.
    var stackChanged: (() -> Void)?
    /// The change of the stack that the next layout shows.
    var change: NavigationChange?
    /// The calls that wait for it.
    var waiting: [(UINavigationController) -> Void] = []
    /// Whether the controller ever appeared. What it shows then stays as it is while it is off screen.
    var wasShown = false
    /// Whether an animated change was given up as the controller went, which the delegate hears as it is back.
    var droppedAnimation = false
    /// Whether what is shown is just being made to follow the stack, and whether an animated change is just starting or ending.
    var follows = false
    var turning = false
    /// The change that is being animated.
    var transition: ContainerTransition?
    /// The pop a finger takes along.
    var dragged: NavigationSlideAnimator?
    /// How the bars follow the content (see NavigationBarFollowing.swift).
    let following = NavigationBarFollowing()
}
