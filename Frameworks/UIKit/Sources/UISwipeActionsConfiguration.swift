import Foundation

@objc @implementation
extension UIContextualAction {
    /// The action's style; set once, by the class factory.
    @nonobjc final var actionStyle = UIContextualAction.Style.normal
    @nonobjc final var actionHandler: UIContextualAction.Handler = { _, _, completion in completion(false) }
    @nonobjc final var customBackground: UIColor?

    /// Gives a new action its style, title and handler.
    @objc(_compatConfigureWithStyle:title:handler:)
    func _compatConfigure(style: UIContextualAction.Style, title: String?, handler: @escaping UIContextualAction.Handler) {
        actionStyle = style
        self.title = title
        actionHandler = handler
    }

    /// The action's style.
    @objc var style: UIContextualAction.Style { actionStyle }

    /// The block the action runs.
    @objc var handler: UIContextualAction.Handler { actionHandler }

    /// The title shown on the action's button.
    @objc var title: String?

    /// The image shown on the action's button.
    @objc var image: UIImage?

    /// The button's background: the one set, or system red for a destructive action and system gray 3
    /// for a normal one, as observed.
    @objc var backgroundColor: UIColor! {
        get { customBackground ?? (actionStyle == .destructive ? UIColor.systemRed : UIColor.systemGray3) }
        set { customBackground = newValue }
    }

    /// The style, title, color and image; the words were observed on Mac Catalyst 27.0, and runObjectDescriptionTests pins them.
    @objc(_compatDescription) private func compatDescription() -> String {
        var parts = ["style=\(actionStyle.rawValue)"]
        if let title { parts.append("title=\(title)") }
        parts.append("backgroundColor=\(backgroundColor.description)")
        if let image { parts.append("image=\(image.description)") }
        return "\(briefly(self).dropLast()): \(parts.joined(separator: ", "))>"
    }
}

@objc @implementation
extension UISwipeActionsConfiguration {
    @nonobjc final var actionList: [UIContextualAction] = []

    /// Gives a new configuration its actions.
    @objc(_compatConfigureWithActions:) func _compatConfigure(actions: [UIContextualAction]) {
        actionList = actions
    }

    /// The actions, the first nearest the edge.
    @objc var actions: [UIContextualAction] { actionList }

    /// Whether swiping all the way across carries out the first action; YES by default.
    @objc var performsFirstActionWithFullSwipe = true

    /// The list of actions and whether the first is done by a full swipe; the words were observed on Mac Catalyst 27.0, and runObjectDescriptionTests pins them.
    @objc(_compatDescription) private func compatDescription() -> String {
        "\(briefly(self).dropLast()): actions=\((actionList as NSArray).description), performsFirstActionWithFullSwipe=\(performsFirstActionWithFullSwipe ? 1 : 0)>"
    }
}

@objc @implementation
extension UITableViewRowAction {
    @nonobjc final var actionStyle = UITableViewRowAction.Style.default
    @nonobjc final var actionHandler: (UITableViewRowAction, IndexPath) -> Void = { _, _ in }
    @nonobjc final var customBackground: UIColor?
    @nonobjc final var backgroundSet = false
    /// Whether the action was made with a style.
    @nonobjc final var configured = false

    /// Gives a new action its style, title and handler.
    @objc(_compatConfigureWithStyle:title:handler:)
    func _compatConfigure(style: UITableViewRowAction.Style, title: String?, handler: @escaping (UITableViewRowAction, IndexPath) -> Void) {
        actionStyle = style
        configured = true
        self.title = title
        actionHandler = handler
    }

    /// Runs the handler for a row.
    @objc(_compatPerformForRowAtIndexPath:) func _compatPerformForRow(at indexPath: IndexPath) {
        actionHandler(self, indexPath)
    }

    /// The action's style.
    @objc var style: UITableViewRowAction.Style { actionStyle }

    /// The title shown on the action's button.
    @objc var title: String?

    /// A visual effect behind the button; nil by default.
    @objc var backgroundEffect: UIVisualEffect?

    /// The button's background: the one set, or system red for the default style and system gray 3
    /// for the normal one, and none for an action made without a style.
    /// QUIRK: observed on Mac Catalyst 27.0, pinned by runControlDefaultTests.
    @objc var backgroundColor: UIColor? {
        get { backgroundSet || !configured ? customBackground : (actionStyle == .normal ? UIColor.systemGray3 : UIColor.systemRed) }
        set {
            customBackground = newValue
            backgroundSet = true
        }
    }

    /// A new action with the same style, title, colors and handler.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = UITableViewRowAction()
        copy._compatConfigure(style: actionStyle, title: title, handler: actionHandler)
        copy.configured = configured
        copy.customBackground = customBackground
        copy.backgroundSet = backgroundSet
        copy.backgroundEffect = backgroundEffect
        return copy
    }
}
