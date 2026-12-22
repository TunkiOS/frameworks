import Testing
@testable import UIKitPrivate

// The alert controller's rules. The messages are the system's, observed on
// Mac Catalyst 27.0.

@Test func alertRuleMessages() {
    #expect(AlertRules.untitledAction(style: 0, onPad: false) == nil)
    #expect(AlertRules.untitledAction(style: 1, onPad: true)
            == "Actions added to UIAlertController of style UIAlertActionStyleCancel must have a title when running in UIUserInterfaceIdiomPad")
    #expect(AlertRules.untitledAction(style: 2, onPad: true)?.contains("UIAlertActionStyleDestructive") == true)
    #expect(AlertRules.adding(cancel: true, alreadyHasOtherCancel: true)
            == "UIAlertController can only have one action with a style of UIAlertActionStyleCancel")
    #expect(AlertRules.adding(cancel: true, alreadyHasOtherCancel: false) == nil)
    #expect(AlertRules.adding(cancel: false, alreadyHasOtherCancel: true) == nil)
    #expect(AlertRules.preferring(isMember: false)
            == "The -preferredAction of an alert controller must be contained in the -actions array or be nil.")
    #expect(AlertRules.preferring(isMember: true) == nil)
    #expect(AlertRules.addingTextField(isAlert: false)
            == "Text fields can only be added to an alert controller of style UIAlertControllerStyleAlert")
    #expect(AlertRules.addingTextField(isAlert: true) == nil)
}
