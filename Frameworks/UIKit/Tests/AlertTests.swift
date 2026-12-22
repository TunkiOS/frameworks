import Foundation
import UIKit

// Alert controllers and actions, checked against the system's Mac Catalyst
// UIKit (macOS 27.0). The refusals raise exceptions, which Swift cannot
// catch; their rules are tested in UIKitPrivate.

func runAlertTests() {
    var chosen: [String] = []
    let ok = UIAlertAction(title: "OK", style: .default) { chosen.append($0.title ?? "") }
    check(ok.isEnabled && ok.title == "OK" && ok.style == .default, "an action is enabled, with its title and style")
    check(ok.description.hasSuffix("Title = \"OK\" Descriptive = \"(null)\" Image = 0x0>"), "an action describes its title")
    ok.isEnabled = false
    let copy = ok.copy() as! UIAlertAction
    check(copy !== ok && copy.title == "OK" && !copy.isEnabled, "a copy is a new action in the same state")
    ok.isEnabled = true

    let alert = UIAlertController(title: "T", message: "M", preferredStyle: .alert)
    check(alert.actions.isEmpty && alert.textFields == [] && alert.preferredAction == nil, "an alert starts with nothing in it")
    check(alert.preferredStyle == .alert && alert.severity == .default, "it keeps its style, at the default severity")
    check(alert.modalPresentationStyle == .custom, "it is presented in its own way")
    check(alert.title == "T" && alert.message == "M", "it keeps its title and message")
    check(UIAlertController().preferredStyle == .alert, "a plain alert controller is an alert")

    let cancel = UIAlertAction(title: "Cancel", style: .cancel)
    alert.addAction(cancel)
    alert.addAction(ok)
    alert.addAction(ok)
    check(alert.actions.map { $0.title ?? "" } == ["Cancel", "OK", "OK"], "actions are kept in order, the same one twice")
    alert.preferredAction = ok
    check(alert.preferredAction === ok, "one of its actions can be preferred")
    alert.preferredAction = nil
    check(alert.preferredAction == nil, "the preference can be cleared")

    var configured = 0
    alert.addTextField { _ in configured += 1 }
    alert.addTextField(configurationHandler: nil)
    check(configured == 1 && alert.textFields?.count == 2, "text fields are made and handed to the block")

    let sheet = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
    check(sheet.title == nil && sheet.textFields == [], "an action sheet has no title and no text fields")

    alert._compatChooseAction(ok)
    check(chosen == ["OK"], "choosing a button runs its block")
    ok.isEnabled = false
    alert._compatChooseAction(ok)
    check(chosen == ["OK"], "a disabled button cannot be chosen")
}
