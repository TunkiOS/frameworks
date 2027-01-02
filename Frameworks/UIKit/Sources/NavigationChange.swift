import Foundation
import CoreGraphics
import UIKitPrivate

// How what a navigation controller shows follows its stack.
//
// QUIRK: the stack changes in the call, and what is shown as the navigation controller's view is laid out next: several
// changes without an animation become one, and a push taken back shows nothing. An animated change has its animator and
// its coordinator from the call on. A call that comes before that one is laid out waits for it to be over, and so does an
// animated one after one that is not; one that comes while it runs ends it at once. Observed on Mac Catalyst 27.0, pinned
// by runNavigationChangeTests and runControllerCallbackTests.
//
// QUIRK: a change that is not laid out yet as the navigation controller leaves the window, or is covered, is not shown there:
// the controller that showed goes with it, and the one on top by now comes with it when it is back. An animation is given up
// with what waited for it, and only the delegate hears that it was one. Where a presentation covers this one, or uncovers it
// just now, the one on top is put in place at once, and the delegate hears nothing. Observed on Mac Catalyst 27.0, pinned by
// runInterruptedChangeTests. The system tells the one under an unfinished pop, which was never seen, that it disappears;
// here it is the one that was seen.

/// A change of the stack that is not shown yet.
final class NavigationChange {
    let old: [UIViewController]
    /// The controller that showed.
    let shown: UIViewController
    /// Where the bar was.
    let bar: CGRect
    var animated: Bool { transition != nil }
    var transition: ContainerTransition?
    var interaction: (any UIViewControllerInteractiveTransitioning)?
    /// The controller on top that an animated change of the whole stack takes out.
    var replaced: UIViewController?

    init(old: [UIViewController], shown: UIViewController, bar: CGRect) { (self.old, self.shown, self.bar) = (old, shown, bar) }
}

/// The delegate's method as it is called for an emptied stack, where its declaration allows no missing controller.
@objc private protocol NavigationDelegateShownNothing {
    @objc(navigationController:didShowViewController:animated:)
    optional func navigationController(_ navigationController: UINavigationController, didShow viewController: UIViewController?, animated: Bool)
}

extension UINavigationController {
    /// Whether a change is to wait for another one; if so it is made once that is over. One that runs is ended.
    @nonobjc func waits(_ animated: Bool, _ call: @escaping (UINavigationController) -> Void) -> Bool {
        if isAway { dropChange() }
        if nav.turning || nav.follows && animated || nav.transition == nil && nav.change.map({ $0.animated || animated }) == true {
            nav.waiting.append(call)
            return true
        }
        nav.transition?.settle()
        if animated, isShown, PresentationChange.isGoingOn {
            PresentationChange.whenFree { [weak self] in self.map(call) }
            return true
        }
        return false
    }

    /// Has the controllers that left the stack leave as children: those not shown at once, the shown one when it is gone.
    @nonobjc func letGo(_ leaving: [UIViewController]) {
        for controller in leaving {
            controller.willMove(toParent: nil)
            if controller !== nav.displayed { leave(controller) }
        }
    }

    /// Finishes the move of a controller that left the stack: out of the children, which tells it, and out of the view if it
    /// was still in it.
    @nonobjc fileprivate func leave(_ controller: UIViewController) {
        if nav.owedMove === controller { nav.owedMove = nil }
        if nav.displayed === controller {
            controller.viewIfLoaded?.removeFromSuperview()
            nav.displayed = nil
        }
        guard controller.parent === self || controller.parent == nil else { return }
        if controller.parent == nil { controller.didMove(toParent: nil) } else { controller.removeFromParent() }
        (controller as? UINavigationController)?.leftStack()
    }

    /// Tells a controller it did move here, if that is still owed.
    @nonobjc func settleMove(of controller: UIViewController) {
        guard nav.owedMove === controller else { return }
        nav.owedMove = nil
        controller.didMove(toParent: self)
    }

    /// Takes note of a new stack, which the next layout shows, or the finger that takes a pop along at once.
    @nonobjc func stackChanged(from old: [UIViewController], animated: Bool, dragged: Bool = false) {
        defer { tabBarController?.layoutTabs() }
        let shown = nav.displayed, top = nav.stack.last
        guard let container = viewIfLoaded, isShown, container.window != nil else {
            syncBars(animated: false)
            if isViewLoaded, animated, nav.displayed == nil { showStack() } else { viewIfLoaded?.setNeedsLayout() }
            settleUnshown()
            changeUnderCover(goes: true)
            // QUIRK: the one that is on top by then hears that it moved here as it appears again; observed on Mac Catalyst 27.0,
            // pinned by runNavigationChangeTests and runContainerProgramTests.
            nav.owedMove = top
            nav.stackChanged?()
            return
        }
        let change = nav.change ?? shown.map { NavigationChange(old: old, shown: $0, bar: shownBar?.frame ?? .zero) }
        nav.change = change
        container.setNeedsLayout()
        // It may just be coming back, with one that was seen before.
        if animated, state.appeared || shown?.isShown == true, let change, let top, shown !== top {
            prepare(change, to: top, in: container, dragged: dragged)
        } else {
            syncBars(animated: false)
            // One that left the stack is no child from now on, and hears so when it is gone.
            if let shown, shown.parent === self, !nav.stack.contains(where: { $0 === shown }) { dropChild(shown) }
            nav.stackChanged?()
        }
        // While a controller is presented or dismissed nothing waits.
        if dragged || PresentationChange.isGoingOn { followStack() } else { ChangeTurn.layOut(container) }
    }

    /// Asks the delegate for the animation of a change, or takes the slide, and makes the coordinator.
    @nonobjc private func prepare(_ change: NavigationChange, to top: UIViewController, in container: UIView, dragged: Bool) {
        let isPop = change.old.contains { $0 === top }
        let given = delegate?.navigationController?(self, animationControllerFor: isPop ? .pop : .push, from: change.shown, to: top)
        let slide = given == nil ? NavigationSlideAnimator(isPop: isPop, in: container) { [nav] in nav.following.contentFrame } : nil
        guard let animator: any UIViewControllerAnimatedTransitioning = given ?? slide else { return }
        change.interaction = if let slide { dragged ? slide : nil } else {
            delegate?.navigationController?(self, interactionControllerForAnimationController: animator)
        }
        nav.dragged = dragged ? slide : nil
        change.transition = ContainerTransition(from: change.shown, to: top, of: self, animator: animator, interaction: change.interaction)
    }

    /// Starts a pop that a finger takes along. A pop the delegate animates in its own way does not follow it.
    @nonobjc func dragPop() {
        guard nav.transition == nil, nav.change == nil, nav.stack.count > 1, isViewAppeared else { return }
        let old = nav.stack, top = nav.stack.removeLast()
        top.willMove(toParent: nil)
        stackChanged(from: old, animated: true, dragged: true)
    }

    /// Takes a controller out of the children without a word: it is told once it is gone.
    @nonobjc private func dropChild(_ controller: UIViewController) {
        state.children.removeAll { $0 === controller }
        controller.state.parent = nil
    }

    /// Lets the one that showed go when it is not in the stack and nobody sees it.
    @nonobjc func settleUnshown() {
        if let shown = nav.displayed, !shown.isShown, !shown.state.leaving, !nav.stack.contains(where: { $0 === shown }) { leave(shown) }
    }

    /// Whether this controller was seen and is not now.
    @nonobjc private var isAway: Bool { nav.wasShown && !isShown }

    /// Gives up the change that was to be shown, as the controller went off screen before. The stack is what the program made
    /// it.
    @nonobjc private func dropChange() {
        guard nav.transition == nil, let change = nav.change else { return }
        nav.change = nil
        guard let transition = change.transition else { return }
        (nav.dragged, nav.droppedAnimation) = (nil, true)
        nav.waiting = []
        transition.drop()
    }

    /// Puts the controller on top in place under the presentation that has just covered this one, or that goes.
    @nonobjc func changeUnderCover(goes: Bool) {
        var each: UIViewController? = self
        while let one = each, one.state.presented?.state.coversPresenter != true { each = one.state.parent }
        guard let cover = each?.state.presented, !goes || cover.state.beingDismissed, isAway, nav.transition == nil, nav.displayed !== nav.stack.last else { return }
        dropChange()
        nav.droppedAnimation = false
        showStack()
    }

    /// Shows the controller on top without a word to it, as nobody sees it yet.
    @nonobjc private func showStack() {
        let old = nav.displayed
        nav.stack.last?.loadViewIfNeeded()
        install(nav.stack.last)
        if let old, !nav.stack.contains(where: { $0 === old }) { leave(old) }
    }

    /// Makes what is shown follow the stack, as the view is laid out, or at once for what cannot wait.
    ///
    /// QUIRK: a controller that changes the stack as it is shown has the next one shown in the same layout; observed on Mac
    /// Catalyst 27.0, pinned by runNavigationChangeTests.
    @nonobjc func followStack() {
        guard nav.transition == nil, !nav.follows else { return }
        if isAway {
            dropChange()
            return resume()
        }
        nav.follows = true
        defer { nav.follows = false }
        while nav.transition == nil {
            if let change = nav.change, change.animated {
                // One that went and came back meanwhile has nothing to slide away.
                guard change.shown.isShown else { dropChange(); continue }
                nav.change = nil
                return animate(change)
            }
            // Loading its view may change the stack.
            nav.stack.last?.loadViewIfNeeded()
            if nav.change?.animated == true { continue }
            let top = nav.stack.last
            guard nav.displayed !== top else {
                nav.change = nil
                if let top, top.parent == nil { addChild(top) }
                break
            }
            guard isShown else { showStack(); break }
            nav.change = nil
            show(top)
        }
        resume()
    }

    /// Does what waited for a change that is over, in a later turn.
    @nonobjc private func resume() {
        guard !nav.waiting.isEmpty else { return }
        ChangeTurn.end { [weak self] in
            while let self, nav.change?.animated != true, nav.transition == nil, !nav.waiting.isEmpty {
                let call = nav.waiting.removeFirst(), left = nav.waiting.count
                call(self)
                // One that has to wait for the one before it stays the first.
                if nav.waiting.count > left { return nav.waiting.insert(nav.waiting.removeLast(), at: 0) }
            }
        }
    }

    /// Shows a controller, or none, in place of the one shown, with the callbacks of the delegate and the appearance of the
    /// two controllers.
    ///
    /// QUIRK: the old one hears that it will disappear first, then the new one that it will appear, then the delegate; the
    /// old one is gone, and out of the stack, before the new one has appeared. As the navigation controller itself appears,
    /// the delegate hears both before the new one has. An emptied stack has the delegate hear that none is shown. Observed on
    /// Mac Catalyst 27.0, pinned by runNavigationChangeTests and runControllerCallbackTests.
    @nonobjc private func show(_ top: UIViewController?) {
        let old = nav.displayed, stays = old?.state.stays == true, wasShown = old?.isShown == true && !stays, comes = !wasShown && !stays && !state.appeared
        let owed = nav.owedMove === top, isNew = top?.isShown != true, told = comes && (state.animatesChange || nav.droppedAnimation)
        nav.droppedAnimation = false
        if wasShown { old?.beginDisappearance(false) }
        if isNew { top?.beginAppearance(comes && state.animatesChange, with: comes ? self : nil) }
        if let top { delegate?.navigationController?(self, willShow: top, animated: told) }
        install(top)
        if !comes { top?.announceWhenPlaced() }
        // It may have gone with this controller, and not heard yet that it did.
        old?.endDisappearance(false)
        if let old, !nav.stack.contains(where: { $0 === old }) { leave(old) }
        if comes {
            // One that was laid out before says so first.
            top?.announceWhenPlaced()
            if let top { delegate?.navigationController?(self, didShow: top, animated: told) }
        } else if state.appeared {
            top?.announceAppearance(false)
            top?.endAppearance(false)
            // It may have put another one on top by now.
            if owed, let top, top.parent === self {
                if nav.owedMove === top { nav.owedMove = nil }
                top.didMove(toParent: self)
            }
            tellShown(top, false)
        } else {
            tellShown(top, false)
        }
        nav.stackChanged?()
    }

    /// Tells the delegate what is shown, which may be nothing.
    @nonobjc private func tellShown(_ top: UIViewController?, _ animated: Bool) {
        if let top {
            delegate?.navigationController?(self, didShow: top, animated: animated)
        } else if let delegate {
            unsafeBitCast(delegate, to: (any NavigationDelegateShownNothing).self).navigationController?(self, didShow: nil, animated: animated)
        }
    }

    /// Shows the controller on top with the animation the delegate gave, or else by sliding, on its own or as a finger takes
    /// it along. Controllers that left the stack are let go once their views are.
    @nonobjc private func animate(_ change: NavigationChange) {
        guard let transition = change.transition, let container = viewIfLoaded, let top = nav.stack.last else { return }
        let shown = change.shown
        nav.transition = transition
        nav.turning = true
        defer { nav.turning = false }
        top.loadViewIfNeeded()
        if change.replaced != nil { shown.didMove(toParent: self) }
        syncBars(animated: true)
        transition.enter(container)
        shown.beginDisappearance(true)
        if !nav.stack.contains(where: { $0 === shown }) { dropChild(shown) }
        top.beginAppearance(true)
        delegate?.navigationController?(self, willShow: top, animated: true)
        install(top)
        resizeBar(from: change.bar)
        transition.run(change.interaction) { [weak self] completed in
            self?.transitionEnded(change, to: top, completed: completed)
        }
    }

    /// Has the bar, which is as high as it should be, grow or shrink to that from where it was, along with the slide.
    @nonobjc private func resizeBar(from old: CGRect) {
        guard let bar = shownBar, old.height > 0, old != bar.frame else { return }
        let new = bar.frame
        ViewAnimation.apart {
            UIView.performWithoutAnimation { bar.frame = old }
            UIView.animate(withDuration: NavigationSlide.duration) { bar.frame = new }
        }
    }

    /// Finishes a change that was animated, or puts the stack back when it was cancelled.
    @nonobjc private func transitionEnded(_ change: NavigationChange, to top: UIViewController, completed: Bool) {
        let shown = change.shown, old = change.old
        nav.transition = nil
        nav.turning = true
        defer { nav.turning = false; resume() }
        if completed {
            install(top)
            shown.endDisappearance(true)
            if !nav.stack.contains(where: { $0 === shown }) { leave(shown) }
            top.endAppearance(true)
            settleMove(of: top)
            delegate?.navigationController?(self, didShow: top, animated: true)
            nav.stackChanged?()
            return
        }
        // QUIRK: where this controller went off screen meanwhile, the one that was to come has only disappeared, and the one
        // that stays appears as this one is back. Observed with a push, and then another tab or a full-screen presentation, on
        // Mac Catalyst 27.0, pinned by runInterruptedChangeTests. After a pop, and with another root controller, the system
        // says here that the one that stays appeared, which nobody saw.
        let isSeen = isShown
        if top.isShown { top.beginDisappearance(true) }
        top.endDisappearance(true)
        for controller in old where controller.parent !== self {
            if controller === shown {
                controller.state.parent = self
                state.children.append(controller)
                continue
            }
            addChild(controller)
            controller.didMove(toParent: self)
        }
        let joined = nav.stack.filter { controller in !old.contains { $0 === controller } }
        nav.stack = old
        syncBars(animated: false)
        tabBarController?.layoutTabs()
        nav.displayed = shown
        // It was told that it would leave, and stays.
        shown.state.changesParent = false
        if isSeen { shown.beginAppearance(true) }
        install(shown)
        if isSeen {
            shown.endAppearance(true)
            delegate?.navigationController?(self, willShow: shown, animated: true)
            delegate?.navigationController?(self, didShow: shown, animated: true)
        } else {
            shown.endDisappearance(true)
        }
        for controller in joined {
            controller.willMove(toParent: nil)
            leave(controller)
        }
        nav.stackChanged?()
    }

    /// Shows at once what the stack has become, for a change that other parts of the library go on from.
    @nonobjc func settleStack() {
        followStack()
        nav.transition?.settle()
    }
}
