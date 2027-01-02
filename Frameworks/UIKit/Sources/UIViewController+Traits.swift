import Foundation
import ObjectiveC

private nonisolated(unsafe) var controllerTraitKey: UInt8 = 0

@objc(UITraitEnvironment) @implementation
extension UIViewController {
    /// The traits as last brought up to date.
    @objc var traitCollection: UITraitCollection { TraitEnvironments.collection(of: self) }

    /// The values the controller sets for itself and what it contains.
    @objc(traitOverrides) var __traitOverrides: any __UITraitOverrides { traitState.overrides }

    /// The interface style the controller sets.
    @objc var overrideUserInterfaceStyle: UIUserInterfaceStyle {
        get { TraitEnvironments.overriddenStyle(of: self) }
        set { TraitEnvironments.setOverriddenStyle(newValue, of: self) }
    }

    /// Brings waiting trait changes of the controller and what it holds up to date.
    @objc func updateTraitsIfNeeded() { TraitEnvironments.updateIfNeeded(self) }

    /// A plain controller does nothing.
    @objc(traitCollectionDidChange:) func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {}

    /// Sets the traits laid over a child's, applied while it is a child.
    ///
    /// QUIRK: an override for a controller that is not a child is kept as
    /// well; observed on Mac Catalyst 27.0, pinned by `testControllerTraits`.
    @objc(setOverrideTraitCollection:forChildViewController:)
    func setOverrideTraitCollection(_ collection: UITraitCollection?, forChild childViewController: UIViewController) {
        childViewController.traitState.parentOverride = collection
        childViewController.traitState.parentOverrideOwner = collection == nil ? nil : self
        TraitEnvironments.invalidate(childViewController)
    }

    /// The traits set for a child.
    @objc(overrideTraitCollectionForChildViewController:)
    func overrideTraitCollection(forChild childViewController: UIViewController) -> UITraitCollection? {
        guard childViewController.traitState.parentOverrideOwner === self else { return nil }
        return childViewController.traitState.parentOverride
    }

    @objc(registerForTraitChanges:withHandler:)
    func __registerForTraitChanges(_ traits: [any __UITraitDefinition.Type], withHandler handler: @escaping UITraitChangeHandler) -> any UITraitChangeRegistration {
        TraitEnvironments.register(traits, on: self, callback: .handler(handler))
    }

    @objc(registerForTraitChanges:withTarget:action:)
    func __registerForTraitChanges(_ traits: [any __UITraitDefinition.Type], withTarget target: Any, action: Selector) -> any UITraitChangeRegistration {
        TraitEnvironments.register(traits, on: self, callback: .target(target as AnyObject, action))
    }

    @objc(registerForTraitChanges:withAction:)
    func __registerForTraitChanges(_ traits: [any __UITraitDefinition.Type], withAction action: Selector) -> any UITraitChangeRegistration {
        TraitEnvironments.register(traits, on: self, callback: .selfAction(action))
    }

    @objc(unregisterForTraitChanges:)
    func __unregisterForTraitChanges(_ registration: any UITraitChangeRegistration) {
        TraitEnvironments.unregister(registration, on: self)
    }
}

extension UIViewController: TraitNode {
    @nonobjc var traitState: TraitState {
        TraitEnvironments.state(of: self, key: &controllerTraitKey) { [weak self] in self }
    }

    /// The parent's traits, else the presentation's, else those of where the
    /// view is, else the main screen's.
    @nonobjc var containerTraits: UITraitCollection {
        if let parent = state.parent { return parent.traitCollection }
        if state.presenting != nil, let presentation = ownActivePresentation ?? presentationRecord.presentationController {
            return presentation.traitCollection
        }
        if let superview = state.view?.superview { return superview.traitCollection }
        return UIScreen.main.traitCollection
    }

    /// Worked out when first asked.
    @nonobjc var startingTraits: UITraitCollection? { nil }

    /// The view, the children, and what the controller presents.
    @nonobjc var traitChildren: [any TraitNode] {
        var children: [any TraitNode] = []
        if let view = state.view { children.append(view) }
        children += state.children.map { $0 as any TraitNode }
        if let presented = state.presented {
            children.append((presented.ownActivePresentation ?? presented.presentationRecord.presentationController).map { $0 as any TraitNode } ?? presented)
        }
        return children
    }

    /// Tells the controller. A split view controller collapses and expands by the size class, in the next layout.
    @nonobjc func traitsChanged(from previous: UITraitCollection) {
        if self is UISplitViewController, previous.horizontalSizeClass != traitCollection.horizontalSizeClass { viewIfLoaded?.setNeedsLayout() }
        traitCollectionDidChange(previous)
    }

    /// A controller whose view is in a window is updated in the view's next layout pass.
    @nonobjc func traitsNeedUpdate() {
        if let view = state.view, view.window != nil { view.setNeedsLayout() }
    }
}
