import Foundation
import CoreGraphics
import UIKitPrivate

nonisolated(unsafe) private var interactionKey: UInt8 = 0

// A control's menu is shown through a context menu interaction the control
// makes and delegates. Only a button has a menu of its own; other controls
// give no configuration, as a subclass that wants one overrides
// `contextMenuInteraction:configurationForMenuAtLocation:`.
@objc(UIControlMenus) @implementation
extension UIControl {
    /// The interaction, made when a button first asks or the interaction is first turned on.
    ///
    /// QUIRK: a button has its interaction from the start, before it has a
    /// menu, while another control has none until it is turned on; observed by
    /// reading the property on Mac Catalyst 27.0, pinned by `testControlMenus`.
    @objc var contextMenuInteraction: UIContextMenuInteraction? {
        if let made = objc_getAssociatedObject(self, &interactionKey) as? UIContextMenuInteraction { return made }
        return self is UIButton ? makeContextMenuInteraction() : nil
    }

    /// For a button, a configuration whose actions are the button's menu at
    /// the time it is shown; for other controls none.
    ///
    /// QUIRK: a button gives a configuration even while it has no menu;
    /// observed on Mac Catalyst 27.0, pinned by `testControlMenus`.
    @objc(contextMenuInteraction:configurationForMenuAtLocation:)
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configurationForMenuAtLocation location: CGPoint) -> UIContextMenuConfiguration? {
        guard self is UIButton else { return nil }
        let configuration = UIContextMenuConfiguration(_compatIdentifier: nil, previewProvider: nil) { [weak self] _ in (self as? UIButton)?.menu }
        configuration.preferredMenuElementOrder = (self as? UIButton)?.preferredMenuElementOrder ?? .automatic
        return configuration
    }

    /// No preview is drawn here.
    @objc(contextMenuInteraction:previewForHighlightingMenuWithConfiguration:)
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, previewForHighlightingMenuWithConfiguration configuration: UIContextMenuConfiguration) -> UITargetedPreview? { nil }

    /// No preview is drawn here.
    @objc(contextMenuInteraction:previewForDismissingMenuWithConfiguration:)
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, previewForDismissingMenuWithConfiguration configuration: UIContextMenuConfiguration) -> UITargetedPreview? { nil }

    /// Sends the menu event before the menu shows.
    @objc(contextMenuInteraction:willDisplayMenuForConfiguration:animator:)
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, willDisplayMenuFor configuration: UIContextMenuConfiguration, animator: (any UIContextMenuInteractionAnimating)?) {
        sendActions(for: .menuActionTriggered)
    }

    /// Nothing is left to undo when the menu goes.
    @objc(contextMenuInteraction:willEndForConfiguration:animator:)
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, willEndFor configuration: UIContextMenuConfiguration, animator: (any UIContextMenuInteractionAnimating)?) {}

    /// The bounds' origin.
    ///
    /// QUIRK: a button with a menu answers the zero point; observed outside a
    /// window on Mac Catalyst 27.0, pinned by `testControlMenus`.
    @objc(menuAttachmentPointForConfiguration:) func menuAttachmentPoint(for configuration: UIContextMenuConfiguration) -> CGPoint {
        bounds.origin
    }

    /// Adds the interaction the first time it is turned on.
    @objc(_compatSetContextMenuInteractionEnabled:) func _compatSetContextMenuInteractionEnabled(_ enabled: Bool) {
        guard enabled else { return }
        let interaction = contextMenuInteraction ?? makeContextMenuInteraction()
        if !interactions.contains(where: { $0 === interaction }) { addInteraction(interaction) }
    }

    /// Asks the interaction to show the menu at the middle of the bounds.
    @objc func _compatShowMenu() -> Bool {
        guard isContextMenuInteractionEnabled, let interaction = contextMenuInteraction else { return false }
        return interaction._compatPresentMenu(atLocation: CGPoint(x: bounds.midX, y: bounds.midY))
    }
}

extension UIControl {
    /// Makes and keeps the interaction this control delegates.
    @nonobjc final func makeContextMenuInteraction() -> UIContextMenuInteraction {
        let made = UIContextMenuInteraction(delegate: self)
        objc_setAssociatedObject(self, &interactionKey, made, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return made
    }

    /// The events of a finished touch, after the menu has had its turn.
    @nonobjc final func eventsAfterMenu(_ events: UInt) -> UInt {
        let hasMenu = isContextMenuInteractionEnabled && contextMenuInteraction != nil
        let outcome = ControlMenus.outcome(events: events, showsMenuAsPrimaryAction: showsMenuAsPrimaryAction, hasMenu: hasMenu)
        if outcome.showsMenu, !_compatShowMenu() {
            return events
        }
        return outcome.showsMenu ? outcome.events & ~ControlEventMask.menuActionTriggered : outcome.events
    }
}
