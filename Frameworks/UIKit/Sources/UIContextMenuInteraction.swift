import Foundation
import CoreGraphics

@objc @implementation
extension UIContextMenuInteraction {
    @nonobjc final let interactionRecord = ContextMenuInteractionRecord()

    /// Makes an interaction for the delegate, which is not retained.
    @objc(initWithDelegate:) init(delegate: any UIContextMenuInteractionDelegate) {
        heldDelegate = delegate
        super.init()
    }

    /// An interaction with no delegate, which shows no menu.
    @objc override init() {
        super.init()
    }

    /// The object that gives the configurations.
    @objc weak var delegate: (any UIContextMenuInteractionDelegate)? { heldDelegate }
    @nonobjc private final weak var heldDelegate: (any UIContextMenuInteractionDelegate)?

    /// QUIRK: the appearance is rich, before any menu is shown as well;
    /// observed on Mac Catalyst 27.0 through
    /// -[UIContextMenuInteraction menuAppearance], pinned by runMenuTests.
    @objc var menuAppearance: UIContextMenuInteraction.appearance { .rich }

    /// The view the interaction was added to, held weakly; read through view
    /// (UnretainedReferences.m).
    @objc(_compatInteractionView) private var compatInteractionView: UIView? { interactionRecord.view }

    /// A view losing the interaction puts its menu away; called by
    /// willMoveToView: (UnretainedReferences.m).
    @objc(_compatWillMoveToView:) private func compatWillMove(to view: UIView?) {
        if view == nil { dismissMenu() }
    }

    /// Remembers the view and listens for what opens the menu on it; called by
    /// didMoveToView: (UnretainedReferences.m).
    @objc(_compatDidMoveToView:) private func compatDidMove(to view: UIView?) {
        if let recognizer = interactionRecord.recognizer { recognizer.view?.removeGestureRecognizer(recognizer) }
        interactionRecord.recognizer = nil
        interactionRecord.view = view
        guard let view else { return }
        let recognizer = ContextMenuRecognizer(self)
        view.addGestureRecognizer(recognizer)
        interactionRecord.recognizer = recognizer
    }

    /// QUIRK: with no menu shown the location is the largest CGFloat in both
    /// directions; observed on Mac Catalyst 27.0 through
    /// -[UIContextMenuInteraction locationInView:], pinned by runMenuTests.
    @objc(locationInView:) func location(in view: UIView?) -> CGPoint {
        guard let shown = interactionRecord.shown else {
            return CGPoint(x: CGFloat.greatestFiniteMagnitude, y: CGFloat.greatestFiniteMagnitude)
        }
        guard let own = interactionRecord.view else { return shown.location }
        return own.convert(shown.location, to: view)
    }

    /// Replaces the menu being shown.
    @objc(updateVisibleMenuWithBlock:) func updateVisibleMenu(_ block: (UIMenu) -> UIMenu) {
        guard let shown = interactionRecord.shown else { return }
        shown.menu = block(shown.menu)
        interactionRecord.presentation?.list.show(shown.menu)
    }

    /// Puts the menu away, telling the delegate.
    @objc func dismissMenu() { endMenu(fillsWindow: false, animator: nil) }

    /// Asks the delegate for a configuration and, given one, makes its menu
    /// from the action provider (an empty menu without one), tells the
    /// delegate it will be shown, and shows it over the view's window with a
    /// preview of what it is for.
    @objc(_compatPresentMenuAtLocation:) func _compatPresentMenu(atLocation location: CGPoint) -> Bool {
        dismissMenu()
        guard let delegate, let configuration = delegate.contextMenuInteraction(self, configurationForMenuAtLocation: location) else {
            return false
        }
        let made = configuration.configurationRecord.actionProvider.flatMap { provider in
            provider(interactionRecord.view.map { UIMenuSystem.suggestedActions(from: firstResponder(in: $0)) } ?? [])
        }
        let menu = made ?? UIMenu(_compatTitle: "", image: nil, identifier: nil, options: [], children: [])
        let shown = ContextMenuInteractionRecord.Shown(configuration: configuration, location: location, menu: menu)
        interactionRecord.shown = shown
        guard let view = interactionRecord.view, let window = view.window else {
            let animator = ContextMenuAnimator(previewViewController: nil)
            delegate.contextMenuInteraction?(self, willDisplayMenuFor: configuration, animator: animator)
            animator.run(animated: false)
            return true
        }
        let control = view as? UIControl
        let own = control?.contextMenuInteraction === self ? control : nil
        var setting = MenuPresentation.Setting(source: own == nil ? CGRect(origin: view.convert(location, to: nil), size: .zero) : view.convert(view.bounds, to: nil))
        switch configuration.preferredMenuElementOrder {
        case .priority: setting.startsAtSource = true
        case .fixed: setting.startsAtSource = false
        default: setting.startsAtSource = own != nil
        }
        // A control's menu goes beside it, over the window as it is, unless the control gives a preview.
        let controller = configuration.configurationRecord.previewProvider?()
        if let controller {
            setting.previews = [MenuPreviewView(controller, over: view.convert(view.bounds, to: nil), in: window)]
        } else {
            let previews = targetedPreviews(for: configuration, highlighting: true)
            if !previews.isEmpty { setting.previews = previews.compactMap { MenuPreviewView($0, in: window) } }
            else if own == nil { setting.previews = [MenuPreviewView(UITargetedPreview(view: view), in: window)].compactMap { $0 } }
        }
        let others = max(configuration.secondaryItemIdentifiers.count, (delegate as? ListContextMenus).map { $0.itemCount - 1 } ?? 0)
        if #available(iOS 27.0, macCatalyst 27.0, *) { setting.allowsTypeSelect = configuration.allowsTypeSelect }
        setting.badge = configuration.badgeCount != Int.max ? configuration.badgeCount : others > 0 ? others + 1 : nil
        let presentation = MenuPresentation(menu: menu, setting: setting, responder: firstResponder(in: view), sender: own ?? view)
        presentation.dismiss = { [weak self] in self?.dismissMenu() }
        presentation.openPreview = { [weak self] in self?.commitPreview() }
        shown.controller = controller
        // A control's menu with nothing in it has nothing to put over the window.
        interactionRecord.presentation = presentation.list.isEmpty && setting.previews.isEmpty ? nil : presentation
        let animator = ContextMenuAnimator(previewViewController: controller)
        delegate.contextMenuInteraction?(self, willDisplayMenuFor: configuration, animator: animator)
        // The delegate may have ended the menu.
        if interactionRecord.shown === shown, interactionRecord.presentation != nil { presentation.show(in: window, animator: animator) } else { animator.run(animated: false) }
        return true
    }

    /// The first responder when it is in the view, else the view.
    @nonobjc final func firstResponder(in view: UIView) -> UIResponder {
        if let first = FirstResponder.current(in: FirstResponder.scope(of: view)) as? UIView, first.isDescendant(of: view) { return first }
        return view
    }

    /// The delegate's previews of the items the menu is for: for each, by its identifier, else by the older method
    /// that names the configuration only.
    @nonobjc final func targetedPreviews(for configuration: UIContextMenuConfiguration, highlighting: Bool) -> [UITargetedPreview] {
        guard let delegate else { return [] }
        if let list = delegate as? ListContextMenus { return list.previews(configuration, highlighting: highlighting) }
        let others = configuration.secondaryItemIdentifiers.compactMap { $0.base as? any NSCopying }
        let newer = highlighting ? #selector(UIContextMenuInteractionDelegate.contextMenuInteraction(_:configuration:highlightPreviewForItemWithIdentifier:))
                                 : #selector(UIContextMenuInteractionDelegate.contextMenuInteraction(_:configuration:dismissalPreviewForItemWithIdentifier:))
        if delegate.responds(to: newer) {
            return ([configuration.identifier] + others).compactMap { identifier in
                (highlighting ? delegate.contextMenuInteraction?(self, configuration: configuration, highlightPreviewForItemWithIdentifier: identifier)
                              : delegate.contextMenuInteraction?(self, configuration: configuration, dismissalPreviewForItemWithIdentifier: identifier)) ?? nil
            }
        }
        let older = highlighting ? delegate.contextMenuInteraction?(self, previewForHighlightingMenuWithConfiguration: configuration)
                                 : delegate.contextMenuInteraction?(self, previewForDismissingMenuWithConfiguration: configuration)
        return [older ?? nil].compactMap { $0 }
    }

    /// A tap on the preview: the delegate is told, and the menu goes in the way the delegate prefers. Without a delegate
    /// that answers, it only goes.
    @nonobjc final func commitPreview() {
        guard let shown = interactionRecord.shown else { return }
        let animator = ContextMenuAnimator(previewViewController: shown.controller)
        delegate?.contextMenuInteraction?(self, willPerformPreviewActionForMenuWith: shown.configuration, animator: animator)
        endMenu(fillsWindow: animator.preferredCommitStyle == .pop, animator: animator)
    }

    /// Ends the menu: the delegate is asked where the previews go and told that the menu ends. `committing` is the
    /// animator the delegate got for a tap on the preview.
    @nonobjc final func endMenu(fillsWindow: Bool, animator committing: ContextMenuAnimator?) {
        guard let shown = interactionRecord.shown else {
            committing?.run(animated: false)
            return
        }
        interactionRecord.shown = nil
        let presentation = interactionRecord.presentation
        interactionRecord.presentation = nil
        var ends: [CGRect] = []
        if let window = presentation?.window, interactionRecord.view?.window === window, shown.controller == nil {
            ends = targetedPreviews(for: shown.configuration, highlighting: false).compactMap { MenuPreviewView($0, in: window)?.resting }
        }
        let animator = ContextMenuAnimator(previewViewController: shown.controller)
        delegate?.contextMenuInteraction?(self, willEndFor: shown.configuration, animator: animator)
        if let committing {
            animator.addAnimations { committing.animate() }
            animator.addCompletion { committing.complete() }
        }
        guard let presentation else { return animator.run(animated: false) }
        presentation.hide(animator: animator, fillsWindow: fillsWindow, ends: ends)
    }

    /// The menu being shown.
    @objc var _compatVisibleMenu: UIMenu? { interactionRecord.shown?.menu }
}

/// An interaction's state, in an object of its own.
final class ContextMenuInteractionRecord {
    final class Shown {
        let configuration: UIContextMenuConfiguration
        let location: CGPoint
        var menu: UIMenu
        /// The controller whose view is the preview.
        var controller: UIViewController?

        init(configuration: UIContextMenuConfiguration, location: CGPoint, menu: UIMenu) {
            self.configuration = configuration
            self.location = location
            self.menu = menu
        }
    }

    weak var view: UIView?
    var shown: Shown?
    /// What shows the menu, in the view's window.
    var presentation: MenuPresentation?
    var recognizer: ContextMenuRecognizer?
}
