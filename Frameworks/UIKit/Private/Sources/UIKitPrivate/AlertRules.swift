// The rules an alert controller holds its buttons and text fields to, as
// the messages of the exceptions it raises when one is broken.

/// What an alert refuses, and the reason it gives.
public enum AlertRules {
    /// Action styles in `UIAlertActionStyle` order.
    static let styleNames = ["UIAlertActionStyleDefault", "UIAlertActionStyleCancel", "UIAlertActionStyleDestructive"]

    /// Making an action with no title.
    ///
    /// QUIRK: where the interface idiom is the iPad's, every action needs a
    /// title, whatever its style; observed by making untitled actions on Mac
    /// Catalyst 27.0 (which runs as an iPad), pinned by `alertRuleMessages`.
    public static func untitledAction(style: Int, onPad: Bool) -> String? {
        guard onPad else { return nil }
        let name = styleNames.indices.contains(style) ? styleNames[style] : "UIAlertActionStyleDefault"
        return "Actions added to UIAlertController of style \(name) must have a title when running in UIUserInterfaceIdiomPad"
    }

    /// Adding an action. Only a second, different cancel action is refused.
    ///
    /// QUIRK: the same action can be added again, and is then listed twice;
    /// observed on Mac Catalyst 27.0, pinned by `alertRuleMessages`.
    public static func adding(cancel: Bool, alreadyHasOtherCancel: Bool) -> String? {
        cancel && alreadyHasOtherCancel ? "UIAlertController can only have one action with a style of UIAlertActionStyleCancel" : nil
    }

    /// Choosing a preferred action that is not one of the alert's.
    public static func preferring(isMember: Bool) -> String? {
        isMember ? nil : "The -preferredAction of an alert controller must be contained in the -actions array or be nil."
    }

    /// Adding a text field, which only alerts (not action sheets) take.
    public static func addingTextField(isAlert: Bool) -> String? {
        isAlert ? nil : "Text fields can only be added to an alert controller of style UIAlertControllerStyleAlert"
    }
}
