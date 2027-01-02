import Foundation
import CoreGraphics
import ObjectiveC
import UIKitPrivate

// The members of a controller that answer the system: rotation, the status
// bar and the other system preferences, editing, the old presentation and
// layout members, unwind segues, archiving and saved state. The interface
// never rotates here and there is no status bar or home indicator, so the
// preferences are answered and kept, and the callbacks are never sent.

/// What a controller keeps for these members, in an object of its own.
final class ControllerPreferenceRecord {
    var editing = false
    var editButton: UIBarButtonItem?
    var modalInPopover = false
    var capturesStatusBar = false
    var preferredTransition: UIViewController.Transition?
    var extendedEdges = UIRectEdge.all
    var includesOpaqueBars = false
    var adjustsScrollViewInsets = true
    var contentScrollViews: [UInt: UIScrollView] = [:]
    var restorationIdentifier: String?
    var restorationClass: AnyClass?
    var topGuide: ControllerLayoutSupport?
    var bottomGuide: ControllerLayoutSupport?
}

private nonisolated(unsafe) var preferenceRecordKey: UInt8 = 0

extension UIViewController {
    @nonobjc var preferenceRecord: ControllerPreferenceRecord {
        if let record = objc_getAssociatedObject(self, &preferenceRecordKey) as? ControllerPreferenceRecord { return record }
        let record = ControllerPreferenceRecord()
        objc_setAssociatedObject(self, &preferenceRecordKey, record, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return record
    }

    /// The action of the Edit button: toggles editing, animated.
    @objc(_toggleEditing:) func toggleEditingFromButton(_ sender: Any?) {
        setEditing(!isEditing, animated: true)
    }
}

@objc(UIViewControllerRotation) @implementation
extension UIViewController {
    @objc class func attemptRotationToDeviceOrientation() {}

    @objc var shouldAutorotate: Bool { true }

    /// Every orientation, as on an iPad (Mac Catalyst answers so); an iPhone leaves out upside down. A navigation
    /// controller's delegate may have another answer for it.
    @objc var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        let nav = self as? UINavigationController
        return nav.flatMap { $0.delegate?.navigationControllerSupportedInterfaceOrientations?($0) } ?? .all
    }
    @objc var preferredInterfaceOrientationForPresentation: UIInterfaceOrientation {
        let nav = self as? UINavigationController
        return nav.flatMap { $0.delegate?.navigationControllerPreferredInterfaceOrientation?(forPresentation: $0) } ?? .portrait
    }
    @objc func setNeedsUpdateOfSupportedInterfaceOrientations() {}
    @objc func rotatingHeaderView() -> UIView? { nil }
    @objc func rotatingFooterView() -> UIView? { nil }
    @objc var interfaceOrientation: UIInterfaceOrientation { .portrait }

    @objc(willRotateToInterfaceOrientation:duration:)
    func willRotate(to toInterfaceOrientation: UIInterfaceOrientation, duration: TimeInterval) {}
    @objc(didRotateFromInterfaceOrientation:)
    func didRotate(from fromInterfaceOrientation: UIInterfaceOrientation) {}
    @objc(willAnimateRotationToInterfaceOrientation:duration:)
    func willAnimateRotation(to toInterfaceOrientation: UIInterfaceOrientation, duration: TimeInterval) {}
}

@objc(UIContainerViewControllerCallbacks) @implementation
extension UIViewController {
    @objc func shouldAutomaticallyForwardRotationMethods() -> Bool { true }
}

@objc(UIKitSystemPreferences) @implementation
extension UIViewController {
    @objc var preferredStatusBarStyle: UIStatusBarStyle { .default }
    @objc var prefersStatusBarHidden: Bool { false }
    @objc var preferredStatusBarUpdateAnimation: UIStatusBarAnimation { .fade }
    @objc func setNeedsStatusBarAppearanceUpdate() {}

    @objc var modalPresentationCapturesStatusBarAppearance: Bool {
        get { preferenceRecord.capturesStatusBar }
        set { preferenceRecord.capturesStatusBar = newValue }
    }

    @objc(childViewControllerForStatusBarStyle) var childForStatusBarStyle: UIViewController? { nil }
    @objc(childViewControllerForStatusBarHidden) var childForStatusBarHidden: UIViewController? { nil }
    @objc(childViewControllerForScreenEdgesDeferringSystemGestures) var childForScreenEdgesDeferringSystemGestures: UIViewController? { nil }
    @objc var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { [] }
    @objc func setNeedsUpdateOfScreenEdgesDeferringSystemGestures() {}
    @objc(childViewControllerForHomeIndicatorAutoHidden) var childForHomeIndicatorAutoHidden: UIViewController? { nil }
    @objc var prefersHomeIndicatorAutoHidden: Bool { false }
    @objc func setNeedsUpdateOfHomeIndicatorAutoHidden() {}
    @objc var childViewControllerForPointerLock: UIViewController? { nil }
    @objc var prefersPointerLocked: Bool { false }
    @objc func setNeedsUpdateOfPrefersPointerLocked() {}
    @objc var childViewControllerForDirectTouchSystemGesturesDisabled: UIViewController? { nil }
    @objc var prefersDirectTouchSystemGesturesDisabled: Bool { false }
    @objc func setNeedsUpdateOfDirectTouchSystemGesturesDisabled() {}
    @objc(childViewControllerForInterfaceOrientationLock) var childForInterfaceOrientationLock: UIViewController? { nil }
    @objc var prefersInterfaceOrientationLocked: Bool { false }
    @objc func setNeedsUpdateOfPrefersInterfaceOrientationLocked() {}
    @available(iOS 27.1, macCatalyst 27.1, tvOS 27.1, visionOS 27.1, *)
    @objc var preferredVerticalBarBehavior: UIVerticalBarBehavior { .automatic }
    @available(iOS 27.1, macCatalyst 27.1, tvOS 27.1, visionOS 27.1, *)
    @objc(childViewControllerForPreferredVerticalBarBehavior) var childForPreferredVerticalBarBehavior: UIViewController? { nil }
    @available(iOS 27.1, macCatalyst 27.1, tvOS 27.1, visionOS 27.1, *)
    @objc func setNeedsUpdateOfVerticalBarConfiguration() {}
}

@objc(UIViewControllerEditing) @implementation
extension UIViewController {
    @objc(editing) var isEditing: Bool {
        @objc(isEditing) get { preferenceRecord.editing }
        set { setEditing(newValue, animated: false) }
    }

    @objc(setEditing:animated:) func setEditing(_ editing: Bool, animated: Bool) {
        preferenceRecord.editing = editing
        guard let button = preferenceRecord.editButton else { return }
        button.systemItem = editing ? UIBarButtonItem.SystemItem.done.rawValue : UIBarButtonItem.SystemItem.edit.rawValue
        button.style = editing ? .done : .plain
    }

    /// QUIRK: the button has no title, only the Edit or Done system item; observed on Mac Catalyst 27.0, pinned
    /// by testControllerPreferences.
    @objc var editButtonItem: UIBarButtonItem {
        if let button = preferenceRecord.editButton { return button }
        let button = UIBarButtonItem(barButtonSystemItem: isEditing ? .done : .edit, target: self,
                                     action: #selector(UIViewController.toggleEditingFromButton(_:)))
        preferenceRecord.editButton = button
        return button
    }
}

@objc(UIKitPresentationMembers) @implementation
extension UIViewController {
    /// QUIRK: asking makes the presentation controller of a popover style at once, before any presentation,
    /// and it is the controller's presentation controller; observed on Mac Catalyst 27.0, pinned by
    /// testControllerPreferences.
    @objc var popoverPresentationController: UIPopoverPresentationController? {
        guard modalPresentationStyle == .popover else { return nil }
        return presentationController as? UIPopoverPresentationController
    }

    /// QUIRK: an automatic style is a form sheet, so it has a sheet presentation controller too; observed on Mac
    /// Catalyst 27.0, pinned by testControllerPreferences.
    @objc var sheetPresentationController: UISheetPresentationController? {
        switch presentedStyle {
        case .formSheet, .pageSheet: return presentationController as? UISheetPresentationController
        default: return nil
        }
    }

    @objc var transitionCoordinator: (any UIViewControllerTransitionCoordinator)? { TransitionCoordinator.current(for: self) }

    @objc var preferredTransition: UIViewController.Transition? {
        get { preferenceRecord.preferredTransition }
        set {
            preferenceRecord.preferredTransition = newValue
            // QUIRK: a transition made from a transition style sets the controller's transition
            // style too; observed on Mac Catalyst 27.0, pinned by runViewControllerOverlayTests.
            if case .style(let style)? = newValue?.kind { modalTransitionStyle = style }
        }
    }

    @objc(modalInPopover) var isModalInPopover: Bool {
        @objc(isModalInPopover) get { preferenceRecord.modalInPopover }
        @objc(setModalInPopover:) set { preferenceRecord.modalInPopover = newValue }
    }

    /// QUIRK: YES for a form sheet (and so for the automatic style) and NO for the others; observed on Mac
    /// Catalyst 27.0, pinned by testControllerPreferences.
    @objc var disablesAutomaticKeyboardDismissal: Bool {
        modalPresentationStyle == .formSheet
    }

    @objc var performsActionsWhilePresentingModally: Bool { true }
    /// Nothing to do here: a subclass overrides it.
    @objc(viewIsAppearing:) func viewIsAppearing(_ animated: Bool) {}

    /// Puts the second child's view where the first's is and runs the animations, for as long and with the options given;
    /// then takes the first's view away and runs the completion. Both must be children of this controller, which when it
    /// is on screen tells them that one disappears and the other appears.
    ///
    /// QUIRK: the animations run at once, while the old view is still in place, and the completion comes later, after the new
    /// one appeared and the old one disappeared; observed on Mac Catalyst 27.0, pinned by testControllerTransitions and
    /// runControllerCallbackTests.
    @objc(transitionFromViewController:toViewController:duration:options:animations:completion:)
    func transition(from fromViewController: UIViewController, to toViewController: UIViewController, duration: TimeInterval,
                    options: UIView.AnimationOptions, animations: (() -> Void)?, completion: ((Bool) -> Void)?) {
        guard fromViewController.parent === self, toViewController.parent === self else {
            NSException(name: .invalidArgumentException,
                        reason: "Children view controllers \(fromViewController) and \(toViewController) must have a common parent view controller when calling -[UIViewController transitionFromViewController:toViewController:duration:options:animations:completion:]",
                        userInfo: nil).raise()
            return
        }
        let old = fromViewController.view!
        let new = toViewController.view!
        let tells = isViewAppeared && shouldAutomaticallyForwardAppearanceMethods && fromViewController.isViewAppeared && !toViewController.isViewAppeared
        let animated = duration > 0
        if tells {
            for child in [fromViewController, toViewController] { child.presentationRecord.containerSendsAppearance = true }
            fromViewController.beginDisappearance(animated)
            toViewController.beginAppearance(animated)
        }
        if let host = old.superview {
            new.frame = old.frame
            host.insertSubview(new, aboveSubview: old)
        }
        if tells { toViewController.announceWhenPlaced() }
        UIView.animate(withDuration: duration, delay: 0, options: options, animations: { animations?() }) { _ in
            old.removeFromSuperview()
            if tells {
                toViewController.announceAppearance(animated)
                toViewController.endAppearance(animated)
                fromViewController.endDisappearance(animated)
                for child in [fromViewController, toViewController] { child.presentationRecord.containerSendsAppearance = false }
            }
            completion?(true)
        }
    }
}

@objc(UIKitExtendedLayout) @implementation
extension UIViewController {
    @objc var edgesForExtendedLayout: UIRectEdge {
        get { preferenceRecord.extendedEdges }
        set { preferenceRecord.extendedEdges = newValue }
    }

    @objc var extendedLayoutIncludesOpaqueBars: Bool {
        get { preferenceRecord.includesOpaqueBars }
        set { preferenceRecord.includesOpaqueBars = newValue }
    }

    @objc var automaticallyAdjustsScrollViewInsets: Bool {
        get { preferenceRecord.adjustsScrollViewInsets }
        set { preferenceRecord.adjustsScrollViewInsets = newValue }
    }

    /// The scroll view set for the edge; for several edges, the one set for the first of them.
    @objc(contentScrollViewForEdge:) func contentScrollView(for edge: NSDirectionalRectEdge) -> UIScrollView? {
        for bit in [NSDirectionalRectEdge.top, .leading, .bottom, .trailing] where edge.contains(bit) {
            if let view = preferenceRecord.contentScrollViews[bit.rawValue] { return view }
        }
        return nil
    }

    @objc(setContentScrollView:forEdge:) func setContentScrollView(_ scrollView: UIScrollView?, for edge: NSDirectionalRectEdge) {
        for bit in [NSDirectionalRectEdge.top, .leading, .bottom, .trailing] where edge.contains(bit) {
            preferenceRecord.contentScrollViews[bit.rawValue] = scrollView
        }
    }

    /// The part of the view its safe area leaves out at the top, as a guide of the view.
    ///
    /// QUIRK: asking does not load the view, and a new view gets a new guide; observed on Mac Catalyst 27.0, pinned by
    /// runControllerDefaultTests. The system's is nil until the view is loaded, though declared as never nil; here it is a
    /// guide of no length, which joins the view once that is loaded and the guide is asked for again.
    @objc var topLayoutGuide: any UILayoutSupport { layoutSupport(top: true) }

    /// The part of the view its safe area leaves out at the bottom, as a guide of the view.
    @objc var bottomLayoutGuide: any UILayoutSupport { layoutSupport(top: false) }
}

/// The old top and bottom layout guides: from an edge of the view to its safe area.
final class ControllerLayoutSupport: UILayoutGuide, UILayoutSupport {
    fileprivate var isTop = true

    /// How far the safe area is from the edge.
    @objc var length: CGFloat {
        guard let insets = owningView?.safeAreaInsets else { return 0 }
        return isTop ? insets.top : insets.bottom
    }
}

extension UIViewController {
    /// The top or bottom guide, made the first time it is asked for and in the view once that is loaded.
    @nonobjc func layoutSupport(top: Bool) -> any UILayoutSupport {
        let record = preferenceRecord, kept = top ? record.topGuide : record.bottomGuide
        if let kept, kept.owningView === viewIfLoaded { return kept }
        // One made before the view was loaded joins it; one of another view stays with that.
        let guide = kept?.owningView == nil ? kept ?? ControllerLayoutSupport() : ControllerLayoutSupport()
        guide.isTop = top
        guide.identifier = top ? "UIVC-topLayoutGuide" : "UIVC-bottomLayoutGuide"
        if top { record.topGuide = guide } else { record.bottomGuide = guide }
        guard let view = viewIfLoaded else { return guide }
        view.addLayoutGuide(guide)
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            guide.topAnchor.constraint(equalTo: top ? view.topAnchor : safe.bottomAnchor),
            guide.bottomAnchor.constraint(equalTo: top ? safe.topAnchor : view.bottomAnchor),
            guide.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            guide.widthAnchor.constraint(equalToConstant: 0),
        ])
        return guide
    }
}

@objc(UIKitUnwindSegues) @implementation
extension UIViewController {
    /// QUIRK: a controller is never the end of an unwind that starts from itself; observed on Mac Catalyst
    /// 27.0, pinned by testControllerUnwinding.
    @objc(canPerformUnwindSegueAction:fromViewController:sender:)
    func canPerformUnwindSegueAction(_ action: Selector, from fromViewController: UIViewController, sender: Any?) -> Bool {
        fromViewController !== self && responds(to: action)
    }

    @objc(canPerformUnwindSegueAction:fromViewController:withSender:)
    func canPerformUnwindSegueAction(_ action: Selector, from fromViewController: UIViewController, withSender sender: Any) -> Bool {
        canPerformUnwindSegueAction(action, from: fromViewController, sender: sender)
    }

    @objc(allowedChildViewControllersForUnwindingFromSource:)
    func allowedChildrenForUnwinding(from source: UIStoryboardUnwindSegueSource) -> [UIViewController] {
        let containing = childContaining(source)
        // QUIRK: a navigation controller's are asked from the top down; observed on Mac Catalyst 27.0, pinned by
        // runContainerProgramTests.
        let children = self is UINavigationController ? children.reversed() : children
        return children.filter { $0 !== containing }
    }

    @objc(childViewControllerContainingSegueSource:)
    func childContaining(_ source: UIStoryboardUnwindSegueSource) -> UIViewController? {
        var current: UIViewController? = source.sourceViewController
        while let each = current {
            if each.parent === self { return each }
            current = each.parent ?? each.state.presentedFrom ?? each.presentingViewController
        }
        return nil
    }

    /// This controller, if it can perform the action, else nil.
    @objc(viewControllerForUnwindSegueAction:fromViewController:withSender:)
    func forUnwindSegueAction(_ action: Selector, from fromViewController: UIViewController, withSender sender: Any?) -> UIViewController? {
        canPerformUnwindSegueAction(action, from: fromViewController, sender: sender) ? self : nil
    }

    @objc(unwindForSegue:towardsViewController:)
    func unwind(for unwindSegue: UIStoryboardSegue, towards subsequentVC: UIViewController) {
        if let nav = self as? UINavigationController, nav.viewControllers.contains(subsequentVC) {
            _ = nav.popToViewController(subsequentVC, animated: true)
        } else if let tabs = self as? UITabBarController, tabs.viewControllers?.contains(subsequentVC) == true {
            tabs.selectedViewController = subsequentVC
        }
    }

    /// A plain segue from the controller the unwind starts at to this one, whose performing dismisses what this
    /// controller presented.
    @objc(segueForUnwindingToViewController:fromViewController:identifier:)
    func segueForUnwinding(to toViewController: UIViewController, from fromViewController: UIViewController,
                           identifier: String?) -> UIStoryboardSegue? {
        UIStoryboardSegue(identifier: identifier, source: fromViewController, destination: toViewController) { [weak toViewController] in
            guard let toViewController, toViewController.presentedViewController != nil else { return }
            toViewController.dismiss(animated: true, completion: nil)
        }
    }
}

@objc(UIKitArchivingAndState) @implementation
extension UIViewController {
    @objc var restorationIdentifier: String? {
        get { preferenceRecord.restorationIdentifier }
        set { preferenceRecord.restorationIdentifier = newValue }
    }

    @objc var restorationClass: (any UIViewControllerRestoration.Type)? {
        get { preferenceRecord.restorationClass as? any UIViewControllerRestoration.Type }
        set { preferenceRecord.restorationClass = newValue }
    }

    @objc(encodeRestorableStateWithCoder:) func encodeRestorableState(with coder: NSCoder) {}
    @objc(decodeRestorableStateWithCoder:) func decodeRestorableState(with coder: NSCoder) {}
    @objc func didReceiveMemoryWarning() {}
}

extension UIViewController {
    /// Loads the view from the nib of the controller's storyboard, the nib it was given, or the nib named after
    /// its class; whether a nib was found.
    @nonobjc func loadViewFromNib() -> Bool {
        var found: (archive: NibArchive, directory: String, bundle: Bundle?, external: [String: AnyObject])?
        let name = nibName
        if let name, let storyboard = StoryboardLinks.existing(self)?.storyboard,
           let archive = NibFiles.load(named: name, in: storyboard.record.directory) {
            found = (archive, storyboard.record.directory, storyboard.record.bundle, StoryboardLinks.of(self).viewObjects.merging([NibPlaceholder.storyboard: storyboard]) { $1 })
        } else if let name {
            if let nib = NibLoader.find(name, bundle: nibBundle) { found = (nib.archive, nib.directory, nibBundle, [:]) }
        } else if type(of: self) != UIViewController.self {
            for candidate in UIViewController.defaultNibNames(for: type(of: self)) {
                if let nib = NibLoader.find(candidate, bundle: nibBundle) {
                    found = (nib.archive, nib.directory, nibBundle, [:])
                    break
                }
            }
        }
        guard let found else { return false }
        _ = NibLoader.instantiate(found.archive, owner: self, external: found.external, bundle: found.bundle, directory: found.directory)
        if viewIfLoaded == nil {
            NSException(name: .internalInconsistencyException,
                        reason: "-[\(type(of: self)) _loadViewFromNibNamed:bundle:] loaded the \"\(name ?? "")\" nib but the view outlet was not set.",
                        userInfo: nil).raise()
        }
        return true
    }

    /// The nibs a controller with no nib name looks for: its class's name without "Controller", then the whole
    /// name, as the documentation describes.
    @nonobjc static func defaultNibNames(for cls: AnyClass) -> [String] {
        let full = NSStringFromClass(cls)
        let name = full.split(separator: ".").last.map(String.init) ?? full
        var names: [String] = []
        if name.hasSuffix("Controller") { names.append(String(name.dropLast("Controller".count))) }
        names.append(name)
        return names
    }
}
