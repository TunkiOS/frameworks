import Foundation
import ObjectiveC

private nonisolated(unsafe) var viewTraitKey: UInt8 = 0

@objc(UITraitEnvironment) @implementation
extension UIView {
    /// The traits as last brought up to date.
    @objc var traitCollection: UITraitCollection { TraitEnvironments.collection(of: self) }

    /// The values the view sets for itself and its subviews.
    @objc(traitOverrides) var __traitOverrides: any __UITraitOverrides { traitState.overrides }

    /// The interface style the view sets.
    @objc var overrideUserInterfaceStyle: UIUserInterfaceStyle {
        get { TraitEnvironments.overriddenStyle(of: self) }
        set { TraitEnvironments.setOverriddenStyle(newValue, of: self) }
    }

    /// Brings waiting trait changes of the view and its subviews up to date.
    @objc func updateTraitsIfNeeded() { TraitEnvironments.updateIfNeeded(self) }

    /// A plain view does nothing.
    @objc(traitCollectionDidChange:) func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {}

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

extension UIView: TraitNode {
    @nonobjc var traitState: TraitState {
        TraitEnvironments.state(of: self, key: &viewTraitKey) { [weak self] in self }
    }

    /// The owning controller's traits, else the superview's, else (for a
    /// window) its scene's or screen's, else the main screen's.
    @nonobjc var containerTraits: UITraitCollection {
        if let controller = record.owner as? UIViewController { return controller.traitCollection }
        if let superview { return superview.traitCollection }
        if let window = self as? UIWindow { return window.windowScene?.traitCollection ?? window.screen.traitCollection }
        return UIScreen.main.traitCollection
    }

    /// The main screen's traits, for a view no controller owns.
    @nonobjc var startingTraits: UITraitCollection? {
        record.owner is UIViewController ? nil : UIScreen.main.traitCollection
    }

    /// The subviews and the mask, or the controllers that own them.
    @nonobjc var traitChildren: [any TraitNode] {
        record.heldViews.map { subview in (subview.record.owner as? UIViewController).map { $0 as any TraitNode } ?? subview }
    }

    /// Tells the view, and redraws it when colors could look different.
    @nonobjc func traitsChanged(from previous: UITraitCollection) {
        traitCollectionDidChange(previous)
        TraitReads.changed(from: previous, in: self)
        (self as? UIVisualEffectView)?.effectTraitsChanged()
        if traitCollection.preferredContentSizeCategory != previous.preferredContentSizeCategory { imageSizeMayHaveChanged() }
        if traitCollection.hasDifferentColorAppearance(comparedTo: previous) {
            refreshBackgroundColor()
            setNeedsDisplay()
        }
        (self as? UITableView)?.textMayHaveChanged(from: previous)
        if semanticContentAttribute == .unspecified, traitCollection.layoutDirection != previous.layoutDirection { layoutDirectionChanged() }
    }

    /// Gives the layer the background color, as the view's own style shows it.
    /// QUIRK: the layer of a view that draws itself is opaque with an opaque color, which its drawing starts on, whatever the
    /// view says, and not with another one or a pattern; that of a view that draws nothing is not with any. Observed on Mac
    /// Catalyst 27.0, pinned by runOpaqueDrawingTests.
    @nonobjc func showBackgroundColor(_ color: UIColor?) {
        let shown = color.map { ($0.parts.provider == nil ? $0 : $0.resolvedColor(with: traitCollection)).cgColor }
        record.shownBackground = shown
        layer.backgroundColor = shown
        let isOpaque = shown.map { drawsItself && $0.pattern == nil && $0.alpha == 1 } ?? record.opaque
        if layer.isOpaque != isOpaque { layer.isOpaque = isOpaque }
    }

    /// Shows a dynamic background color in the view's new style.
    /// QUIRK: a color the program gave the layer itself stays, with a background of the view or without one; only a layer
    /// that has the view's color still, or none, takes the new one. Observed by changing the style of a view in a window on
    /// Mac Catalyst 27.0, pinned by runLayerColorTests.
    @nonobjc func refreshBackgroundColor() {
        guard record.background?.parts.provider != nil else { return }
        if let held = layer.backgroundColor, held != record.shownBackground { return }
        showBackgroundColor(record.background)
    }

    /// A view in a window is updated by the window's next layout pass, which asks every view; nothing is laid out for it alone.
    @nonobjc func traitsNeedUpdate() {}

    /// Brings the traits up to date after the view moved into a window.
    @nonobjc func traitsMovedToWindow() {
        guard window != nil else { return }
        TraitEnvironments.refresh(self)
    }
}
