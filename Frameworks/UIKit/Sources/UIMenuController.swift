import Foundation
import CoreGraphics

// The old, shared edit menu, built on an edit menu interaction that it adds
// to the target view while the menu shows. Its notifications are posted as
// the menu shows and hides. No menu is drawn here, so the menu's frame stays
// empty.

private let sharedController = UIMenuController()

@objc @implementation
extension UIMenuController {
    @nonobjc final let controllerRecord = MenuControllerRecord()

    @objc(sharedMenuController) class var shared: UIMenuController { sharedController }

    /// QUIRK: setting the menu visible with no target rectangle leaves it hidden; observed on Mac Catalyst 27.0,
    /// pinned by TextInputTests.
    @objc(isMenuVisible) final func menuVisibleGetter() -> Bool { controllerRecord.interaction != nil }
    @objc(menuVisible) var isMenuVisible: Bool {
        get { menuVisibleGetter() }
        set { setMenuVisible(newValue, animated: false) }
    }

    @objc(setMenuVisible:animated:) func setMenuVisible(_ menuVisible: Bool, animated: Bool) {
        if menuVisible {
            guard let view = controllerRecord.targetView else { return }
            showMenu(from: view, rect: controllerRecord.targetRect)
        } else {
            hideMenu()
        }
    }

    @objc(setTargetRect:inView:) func setTargetRect(_ targetRect: CGRect, in targetView: UIView) {
        controllerRecord.targetView = targetView
        controllerRecord.targetRect = targetRect
    }

    @objc(showMenuFromView:rect:) func showMenu(from targetView: UIView, rect targetRect: CGRect) {
        guard targetView.window != nil else { return }
        hideMenu()
        controllerRecord.targetView = targetView
        controllerRecord.targetRect = targetRect
        let center = NotificationCenter.default
        center.post(name: UIMenuController.willShowMenuNotification, object: self)
        let interaction = UIEditMenuInteraction(delegate: controllerRecord.delegate)
        controllerRecord.interaction = interaction
        targetView.addInteraction(interaction)
        let point = CGPoint(x: targetRect.midX, y: targetRect.midY)
        interaction.presentEditMenu(with: UIEditMenuConfiguration(_compatIdentifier: nil, sourcePoint: point))
        center.post(name: UIMenuController.didShowMenuNotification, object: self)
    }

    @objc(hideMenuFromView:) func hideMenu(from targetView: UIView) {
        guard controllerRecord.targetView === targetView else { return }
        hideMenu()
    }

    @objc func hideMenu() {
        guard let interaction = controllerRecord.interaction else { return }
        let center = NotificationCenter.default
        center.post(name: UIMenuController.willHideMenuNotification, object: self)
        interaction.dismissMenu()
        interaction.view?.removeInteraction(interaction)
        controllerRecord.interaction = nil
        center.post(name: UIMenuController.didHideMenuNotification, object: self)
    }

    @objc var arrowDirection: UIMenuController.ArrowDirection {
        get { controllerRecord.arrow }
        set { controllerRecord.arrow = newValue }
    }

    @objc var menuItems: [UIMenuItem]? {
        get { controllerRecord.items }
        set { controllerRecord.items = newValue }
    }

    @objc func update() {
        controllerRecord.interaction?.reloadVisibleMenu()
    }

    @objc var menuFrame: CGRect { .zero }

    /// The custom items whose actions the responder chain can perform, as commands.
    @nonobjc final func customCommands(from responder: UIResponder) -> [UIMenuElement] {
        (controllerRecord.items ?? []).compactMap { item in
            guard responder.target(forAction: item.action, withSender: nil) != nil else { return nil }
            return UICommand(_compatTitle: item.title, image: nil, action: item.action, propertyList: nil, alternates: [])
        }
    }

    /// The menu being shown, for a platform layer.
    @nonobjc final var visibleMenu: UIMenu? { controllerRecord.interaction?._compatVisibleMenu }
}

/// The controller's state, in an object of its own.
final class MenuControllerRecord {
    weak var targetView: UIView?
    var targetRect = CGRect.zero
    var arrow: UIMenuController.ArrowDirection = .default
    var items: [UIMenuItem]?
    var interaction: UIEditMenuInteraction?
    let delegate = MenuControllerDelegate()
}

/// Points the controller's menu at its target rectangle.
final class MenuControllerDelegate: NSObject, UIEditMenuInteractionDelegate {
    func editMenuInteraction(_ interaction: UIEditMenuInteraction, targetRectFor configuration: UIEditMenuConfiguration) -> CGRect {
        let record = UIMenuController.shared.controllerRecord
        return record.targetView === interaction.view ? record.targetRect : .null
    }
}

@objc @implementation
extension UIMenuItem {
    @nonobjc final var itemTitle: String?
    @nonobjc final var itemAction: Selector?

    @objc(initWithTitle:action:) init(title: String, action: Selector) {
        itemTitle = title
        itemAction = action
        super.init()
    }

    /// QUIRK: an item made without values has an empty title and the action `self`; observed on Mac Catalyst 27.0, pinned
    /// by runMadeMenuTests.
    @objc override convenience init() {
        self.init(title: "", action: NSSelectorFromString("self"))
    }

    @objc var title: String! {
        get { itemTitle }
        set { itemTitle = newValue }
    }

    @objc var action: Selector {
        get { itemAction ?? Selector(("")) }
        set { itemAction = newValue }
    }
}
