import Foundation
import UIKitPrivate

// Alert controllers and their buttons, as values: what an alert says, its
// buttons and text fields, and the rules for adding them. A platform layer
// draws the alert and reports the button chosen.

/// An alert action's values.
final class AlertActionRecord {
    var title: String?
    var style = UIAlertAction.Style.default
    /// QUIRK: an action made with `init` is disabled, and one made with a title is not; observed on Mac Catalyst 27.0,
    /// pinned by runObjectDefaultTests.
    var enabled = false
    var handler: ((UIAlertAction) -> Void)?
}

@objc @implementation
extension UIAlertAction {
    @nonobjc final let record = AlertActionRecord()

    @objc(actionWithTitle:style:handler:)
    class func action(title: String?, style: UIAlertAction.Style, handler: ((UIAlertAction) -> Void)?) -> Self {
        if title == nil, let reason = AlertRules.untitledAction(style: style.rawValue, onPad: UIDevice.current.userInterfaceIdiom == .pad) {
            refuse(reason)
        }
        let action = (self as NSObject.Type).init() as! Self
        action.record.title = title
        action.record.style = style
        action.record.enabled = true
        action.record.handler = handler
        return action
    }

    @objc var title: String? { record.title }

    @objc var style: UIAlertAction.Style { record.style }

    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { record.enabled }
        set { record.enabled = newValue }
    }

    /// A new action with the same title, style, state and block.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let other = UIAlertAction()
        other.record.title = record.title
        other.record.style = record.style
        other.record.enabled = record.enabled
        other.record.handler = record.handler
        return other
    }

    /// The title, as the system writes it.
    @objc public override var description: String {
        let title = "\"\(record.title ?? "(null)")\""
        return "<UIAlertAction: \(String(format: "%p", unsafeBitCast(self, to: Int.self))) Title = \(title) Descriptive = \"(null)\" Image = 0x0>"
    }
}

/// Raises the exception an alert raises when a rule is broken.
private func refuse(_ reason: String) {
    NSException(name: .internalInconsistencyException, reason: reason, userInfo: nil).raise()
}

/// An alert controller's values.
final class AlertRecord {
    var message: String?
    var style = UIAlertController.Style.alert
    var severity = UIAlertController.Severity.default
    var actions: [UIAlertAction] = []
    var preferred: UIAlertAction?
    var textFields: [UITextField] = []
}

@objc @implementation
extension UIAlertController {
    @nonobjc final let alertRecord = AlertRecord()

    /// An alert read from an archive: only a controller's own values are read, so it has no message or
    /// actions.
    /// QUIRK: an alert read from an archive has the action sheet style, where one made in code is an alert;
    /// observed by archiving and decoding alerts on Mac Catalyst 27.0, pinned by runContainerArchivingTests.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        alertRecord.style = .actionSheet
        if !coder.containsValue(forKey: ControllerArchiveKey.presentationStyle) { modalPresentationStyle = .custom }
    }

    @objc(initWithNibName:bundle:) override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        modalPresentationStyle = .custom
    }

    /// An alert can be the first responder.
    /// QUIRK: observed on Mac Catalyst 27.0, pinned by runSystemControllerDefaultTests.
    @objc public override var canBecomeFirstResponder: Bool { true }

    @objc(alertControllerWithTitle:message:preferredStyle:)
    class func alertController(title: String?, message: String?, preferredStyle: UIAlertController.Style) -> Self {
        let controller = (self as NSObject.Type).init() as! Self
        controller.title = title
        controller.alertRecord.message = message
        controller.alertRecord.style = preferredStyle
        return controller
    }

    @objc(addAction:) func addAction(_ action: UIAlertAction) {
        let otherCancel = alertRecord.actions.contains { $0.style == .cancel && $0 !== action }
        if let reason = AlertRules.adding(cancel: action.style == .cancel, alreadyHasOtherCancel: otherCancel) {
            refuse(reason)
        }
        alertRecord.actions.append(action)
    }

    @objc var actions: [UIAlertAction] { alertRecord.actions }

    @objc var preferredAction: UIAlertAction? {
        get { alertRecord.preferred }
        set {
            if let newValue, let reason = AlertRules.preferring(isMember: alertRecord.actions.contains { $0 === newValue }) {
                refuse(reason)
            }
            alertRecord.preferred = newValue
        }
    }

    @objc(addTextFieldWithConfigurationHandler:)
    func addTextField(configurationHandler: ((UITextField) -> Void)?) {
        if let reason = AlertRules.addingTextField(isAlert: alertRecord.style == .alert) {
            refuse(reason)
            return
        }
        // initWithFrame: of text fields is not written yet; init makes one with no frame.
        let field = UITextField()
        alertRecord.textFields.append(field)
        configurationHandler?(field)
    }

    @objc var textFields: [UITextField]? { alertRecord.textFields }

    @objc public override var title: String? {
        get { super.title }
        set { super.title = newValue }
    }

    @objc var message: String? {
        get { alertRecord.message }
        set { alertRecord.message = newValue }
    }

    @objc var preferredStyle: UIAlertController.Style { alertRecord.style }

    @objc var severity: UIAlertController.Severity {
        get { alertRecord.severity }
        set { alertRecord.severity = newValue }
    }

    @objc(_compatChooseAction:) func _compatChooseAction(_ action: UIAlertAction) {
        guard action.isEnabled, alertRecord.actions.contains(where: { $0 === action }) else { return }
        let handler = action.record.handler
        if presentingViewController != nil {
            dismiss(animated: false) { handler?(action) }
        } else {
            handler?(action)
        }
    }
}

extension UIAlertAction {
    /// The Swift initializer for the class method `+actionWithTitle:style:handler:`.
    public convenience init(title: String?, style: UIAlertAction.Style, handler: ((UIAlertAction) -> Void)? = nil) {
        self.init()
        let made = UIAlertAction.action(title: title, style: style, handler: handler)
        record.title = made.record.title
        record.style = made.record.style
        record.enabled = true
        record.handler = made.record.handler
    }
}

extension UIAlertController {
    /// The Swift initializer for the class method `+alertControllerWithTitle:message:preferredStyle:`.
    public convenience init(title: String?, message: String?, preferredStyle: UIAlertController.Style) {
        self.init()
        self.title = title
        alertRecord.message = message
        alertRecord.style = preferredStyle
    }
}
