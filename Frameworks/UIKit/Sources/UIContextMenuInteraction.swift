import Foundation
import CoreGraphics

@objc @implementation
extension UIContextMenuInteraction {
    @nonobjc final let interactionRecord = ContextMenuInteractionRecord()

    /// Makes an interaction for the delegate, which is not retained.
    @objc(initWithDelegate:) init(delegate: any UIContextMenuInteractionDelegate) {
        self.delegate = delegate
        super.init()
    }

    /// The object that gives the configurations.
    @objc private(set) weak var delegate: (any UIContextMenuInteractionDelegate)?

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

    /// Remembers the view; called by didMoveToView: (UnretainedReferences.m).
    @objc(_compatDidMoveToView:) private func compatDidMove(to view: UIView?) {
        interactionRecord.view = view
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
    }

    /// Puts the menu away, telling the delegate.
    @objc func dismissMenu() {
        guard let shown = interactionRecord.shown else { return }
        interactionRecord.shown = nil
        delegate?.contextMenuInteraction?(self, willEndFor: shown.configuration, animator: nil)
    }

    /// Asks the delegate for a configuration and, given one, makes its menu
    /// from the action provider (an empty menu without one) and tells the
    /// delegate it will be shown.
    @objc(_compatPresentMenuAtLocation:) func _compatPresentMenu(atLocation location: CGPoint) -> Bool {
        dismissMenu()
        guard let delegate, let configuration = delegate.contextMenuInteraction(self, configurationForMenuAtLocation: location) else {
            return false
        }
        let made = configuration.configurationRecord.actionProvider?([])
        let menu = made ?? UIMenu(_compatTitle: "", image: nil, identifier: nil, options: [], children: [])
        interactionRecord.shown = ContextMenuInteractionRecord.Shown(configuration: configuration, location: location, menu: menu)
        delegate.contextMenuInteraction?(self, willDisplayMenuFor: configuration, animator: nil)
        return true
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

        init(configuration: UIContextMenuConfiguration, location: CGPoint, menu: UIMenu) {
            self.configuration = configuration
            self.location = location
            self.menu = menu
        }
    }

    weak var view: UIView?
    var shown: Shown?
}
