import Foundation
import UIKitPrivate

// A presentation in another style than its own: a popover that is a sheet in a compact width, or whatever its delegate
// asks for. The presentation controller that the presented controller has stays as it is, for the program to configure and
// for when there is room again, and another one stands in for it. PresentationAdaptation has the rule.
//
// QUIRK: the delegate hears, in this order, the traits it is to give a style for, the presentation controller that will
// stand in, which controller to show there, and that it is about to be; `presentationStyle` and `presentationController`
// stay what they were and `activePresentationController` is the other one. The delegate method without traits is asked in
// a compact width only. Observed on Mac Catalyst 27.0, pinned by runAdaptationTests.

extension UIPresentationController {
    /// The traits a presentation adapts to, with the width the window really has.
    ///
    /// A window here has the screen's size classes unless the program overrides them, so its own width counts while it has.
    @nonobjc private func environment(in window: UIView) -> UITraitCollection {
        let traits = window.traitCollection, screen = UIScreen.main.traitCollection
        guard traits.horizontalSizeClass == screen.horizontalSizeClass else { return traits }
        let width = UITraitCollection(horizontalSizeClass: BarSizes.isCompactWidth(window.bounds.width) ? .compact : .regular)
        return UITraitCollection(traitsFrom: [traits, width])
    }

    /// The style the delegate gives for an environment, nil when it has none to give.
    @nonobjc func delegateStyle(for traits: UITraitCollection) -> UIModalPresentationStyle? {
        if let style = delegate?.adaptivePresentationStyle?(for: self, traitCollection: traits) { return style }
        return traits.horizontalSizeClass == .compact ? delegate?.adaptivePresentationStyle?(for: self) : nil
    }

    /// What to show in a window, and by which presentation: this one, or one that stands in for it with the controller the
    /// delegate gives for that.
    @nonobjc func adapt(for window: UIView, _ coordinator: TransitionCoordinator?) -> (presentation: UIPresentationController, controller: UIViewController) {
        let traits = environment(in: window)
        return adapt(to: wantedStyle(in: traits), traits, coordinator)
    }

    /// The style to be shown in, or none for the presentation's own.
    @nonobjc private func wantedStyle(in traits: UITraitCollection) -> UIModalPresentationStyle {
        // The old popover controller is a popover at any size, and what covers the window has nothing to adapt to.
        if (self as? UIPopoverPresentationController)?.owner != nil || [.fullScreen, .overFullScreen].contains(presentationStyle) { return .none }
        let style = adaptivePresentationStyle(for: traits)
        return PresentationAdaptation.changes(own: presentationStyle.rawValue, to: style.rawValue) ? style : .none
    }

    @nonobjc private func adapt(to style: UIModalPresentationStyle, _ traits: UITraitCollection,
                                _ coordinator: TransitionCoordinator? = nil) -> (presentation: UIPresentationController, controller: UIViewController) {
        (adaptedStyle, adaptedIn, adapted) = (style, traits, nil)
        guard style != .none else {
            delegate?.presentationController?(self, willPresentWithAdaptiveStyle: .none, transitionCoordinator: coordinator)
            // One that is to come says so as it does.
            if coordinator == nil { (self as? UIPopoverPresentationController)?.aboutToShow() }
            return (self, presentedViewController)
        }
        let made = standIn(style)
        made.styleInstead = style
        made.origin = self
        delegate?.presentationController?(self, prepareAdaptivePresentationController: made)
        let controller = delegate?.presentationController?(self, viewControllerForAdaptivePresentationStyle: style) ?? presentedViewController
        made.adopt(controller)
        adapted = made
        if controller !== presentedViewController {
            controller.presentationRecord.presentationController = made
            presentedViewController.presentationRecord.wrapper = controller
        }
        delegate?.presentationController?(self, willPresentWithAdaptiveStyle: style, transitionCoordinator: coordinator)
        return (made, controller)
    }

    /// The presentation controller for another style. A popover keeps the sheet it adapts to, for the program to set up.
    @nonobjc private func standIn(_ style: UIModalPresentationStyle) -> UIPresentationController {
        guard style == .formSheet else { return UIPresentationController(presentedViewController: presentedViewController, presenting: nil) }
        if let popover = self as? UIPopoverPresentationController { return popover.adaptiveSheetPresentationController }
        return UISheetPresentationController(presentedViewController: presentedViewController, presenting: nil)
    }

    /// Whether the presenter's view is not to be seen behind the presented one.
    @nonobjc var covers: Bool { [.fullScreen, .currentContext].contains(presentationStyle) || shouldRemovePresentersView }

    /// Makes this the presentation of the controller it shows, which has no container yet.
    @nonobjc func activate(showing controller: UIViewController, from presenter: UIViewController) {
        if let origin, origin.presentedViewController !== controller { origin.presentedViewController.presentationRecord.active = false }
        // One that was around the controller for another style is done with it.
        if origin == nil { controller.leaveWrapper() }
        controller.presentationRecord.active = true
        hold()
        origin?.hold()
        attach(presenting: presenter, container: nil)
    }

    /// Starts the presentation in a window, with the view of the controller that is shown.
    @nonobjc func begin(showing controller: UIViewController, from presenter: UIViewController, in window: UIView) {
        let inContext = [.currentContext, .overCurrentContext].contains(presentationStyle) && presenter.state.parent != nil
        attach(presenting: presenter, container: makeContainer(in: inContext ? presenter.view : window))
        presentationTransitionWillBegin()
        showContent(presentedView ?? controller.view!)
    }

    /// Takes the container away.
    @nonobjc func leaveContainer() {
        if let made = container as? PresentationContainer { made.removeFromSuperview() }
        container = nil
    }

    /// Asks for the style again when the size classes around a presentation that is shown have changed, and shows the
    /// controller in the new one.
    @nonobjc func adaptAgain() {
        let first = origin ?? self, now = first.adapted ?? first
        guard now === self, let window = container?.superview, let before = first.adaptedIn else { return }
        let presenter = presentingViewController
        guard let shown = presenter.state.presented, shown.ownActivePresentation === self, !shown.state.beingDismissed, !shown.state.beingPresented else { return }
        let traits = first.environment(in: window)
        guard traits.horizontalSizeClass != before.horizontalSizeClass || traits.verticalSizeClass != before.verticalSizeClass else { return }
        first.adaptedIn = traits
        let style = first.wantedStyle(in: traits)
        guard style != first.adaptedStyle else { return }
        UIView.performWithoutAnimation { first.swap(self, shown, by: presenter, for: style, traits, in: window) }
    }

    /// Shows the controller in another style, in place of the presentation that shows it now.
    ///
    /// QUIRK: a controller shown in both styles hears nothing of it in its appearance callbacks; observed on Mac Catalyst
    /// 27.0, pinned by runAdaptationTests.
    @nonobjc private func swap(_ old: UIPresentationController, _ shown: UIViewController, by presenter: UIViewController,
                               for style: UIModalPresentationStyle, _ traits: UITraitCollection, in window: UIView) {
        let appeared = shown.state.appeared, covered = shown.state.coversPresenter
        // Out of its panel, the view stays in the window until the other one takes it.
        if let view = shown.viewIfLoaded { old.container?.addSubview(view) }
        let (presentation, controller) = adapt(to: style, traits)
        let same = controller === shown
        if !same {
            shown._compatDisappear(animated: false)
            shown.viewIfLoaded?.removeFromSuperview()
            shown.presentationRecord.active = false
            // One the delegate put around the controller is done with.
            if shown !== presented { shown.presentationRecord.presentationController = nil }
            (shown.state.presenting, shown.state.coversPresenter) = (nil, false)
            presenter.state.presented = controller
            controller.state.presenting = presenter
        }
        let previous = old.container
        presentation.activate(showing: controller, from: presenter)
        presentation.begin(showing: controller, from: presenter, in: window)
        // What the controller itself presents, or anything else above it, stays above.
        if let previous, previous.superview === window, let made = presentation.container as? PresentationContainer {
            window.insertSubview(made, aboveSubview: previous)
        }
        old.leaveContainer()
        if appeared, !same { controller._compatAppear(animated: false) }
        let covers = presentation.covers && (presenter.state.appeared || covered)
        controller.state.coversPresenter = covers
        if covers, !covered {
            presenter._compatDisappear(animated: false)
            if presentation.container?.isDescendant(of: presenter.view) != true { presenter.leaveWindow() }
        }
        if covered, !covers {
            presenter.returnToWindow()
            presenter._compatAppear(animated: false)
        }
        presentation.presentationTransitionDidEnd(true)
        presentation.container?.layoutIfNeeded()
    }
}

extension UIViewController {
    /// Takes the controller out of one that the delegate put around it for another style.
    @nonobjc fileprivate func leaveWrapper() {
        guard let wrapper = presentationRecord.wrapper else { return }
        presentationRecord.wrapper = nil
        guard let parent = state.parent, parent === wrapper else { return }
        if let navigation = parent as? UINavigationController {
            navigation.setViewControllers(navigation.viewControllers.filter { $0 !== self }, animated: false)
            navigation.settleStack()
        }
        if state.parent === parent {
            willMove(toParent: nil)
            viewIfLoaded?.removeFromSuperview()
            removeFromParent()
        }
    }
}
