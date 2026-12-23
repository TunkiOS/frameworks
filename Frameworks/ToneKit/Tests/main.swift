import AppKit
import ToneKit

func check(_ isTrue: Bool, _ what: String, line: Int = #line) {
    precondition(isTrue, "line \(line): \(what)")
}

final class Listener: NSObject, TKTonePickerViewControllerDelegate {
    var heard: [String?] = []
    func tonePickerViewController(_ picker: TKTonePickerViewController, selectedToneWithIdentifier identifier: String?) { heard.append(identifier) }
}

func picker(_ type: Int) -> (TKTonePickerViewController, NSPopUpButton) {
    let picker = TKTonePickerViewController(alertType: type, style: .popUpButton)
    return (picker, picker.tonePickerResponder as! NSPopUpButton)
}

func testNoType() {
    let (picker, button) = picker(0)
    check(picker.alertType == 0 && button.numberOfItems == 0, "no tones")
    check(!picker.showsNone && !picker.showsDefault && !picker.isNoneAtTop && picker.selectedToneIdentifier == nil, "no choice")
}

/// The titles are those of macOS 27.0 in English.
func testRingtones() {
    let (picker, button) = picker(13)
    check(picker.alertType == 13 && picker.style == .popUpButton, "what it was made with")
    check(picker.showsNone && !picker.showsDefault && !picker.isNoneAtTop && picker.defaultToneIdentifier == "system:Radial", "usual values")
    check(picker.selectedToneIdentifier == "<none>" && button.titleOfSelectedItem == "None", "nothing picked")
    check(button.item(at: 0)?.title == "Radial (Default)" && button.item(at: 1)?.title == "Arpeggio", "default first")
    let count = button.numberOfItems
    check(button.item(at: count - 3)?.title == "Classic" && button.item(at: count - 2)?.isSeparatorItem == true && button.item(at: count - 1)?.title == "None", "the end")

    picker.selectedToneIdentifier = "system:Radar"
    let classics = button.item(withTitle: "Classic")!.submenu!
    check(picker.selectedToneIdentifier == "system:Radar" && button.titleOfSelectedItem == "Classic", "a classic")
    check(classics.items.filter { $0.state == .on }.map(\.title) == ["Radar"], "the mark in the classics")
    picker.selectedToneIdentifier = "<default>"
    check(picker.selectedToneIdentifier == "<default>" && button.titleOfSelectedItem == "Reflection", "the default ringtone")
    check(!classics.items.contains { $0.state == .on }, "no mark in the classics")
    picker.selectedToneIdentifier = "bogus"
    check(picker.selectedToneIdentifier == "<none>", "unknown")

    picker.isNoneAtTop = true
    check(button.item(at: 0)?.title == "None" && button.item(at: 1)?.isSeparatorItem == true && button.titleOfSelectedItem == "Radial (Default)", "none at the top")
    check(picker.selectedToneIdentifier == nil, "none isn't picked any more")
    picker.showsNone = false
    check(button.item(withTitle: "None") == nil && button.numberOfItems == count - 2, "without none")
    picker.showsDefault = true
    check(button.itemTitles.prefix(2) == ["Default", "Radial"] && button.item(at: 2)?.isSeparatorItem == true && button.numberOfItems == count + 1, "default group")
}

func testAlerts() {
    let (picker, button) = picker(2)
    check(button.item(at: 0)?.title == "Note (Default)" && button.item(at: 1)?.title == "Antic", "default first")
    picker.selectedToneIdentifier = "texttone:Calendar Alert"
    check(button.titleOfSelectedItem == "Chord" && picker.selectedToneIdentifier == "texttone:Calendar Alert", "another name")
    picker.selectedToneIdentifier = "system:Radar"
    check(picker.selectedToneIdentifier == "<none>", "a ringtone")
}

/// Picks only silence, so nothing is heard.
func testPicking() {
    let (picker, button) = picker(14)
    let listener = Listener()
    picker.delegate = listener
    picker.selectedToneIdentifier = "system:Radial"
    check(listener.heard == [nil] && picker.selectedToneIdentifier == nil && button.titleOfSelectedItem == "Radial (Default)", "the default")
    picker.selectedToneIdentifier = "system:Arpeggio"
    check(listener.heard == [nil] && picker.selectedToneIdentifier == "system:Arpeggio", "the program's choice")
    picker.selectedToneIdentifier = "bogus"
    check(listener.heard == [nil, "<none>"] && picker.selectedToneIdentifier == "<none>", "unknown")
    picker.selectedToneIdentifier = "system:Arpeggio"
    button.menu!.performActionForItem(at: button.indexOfItem(withTitle: "None"))
    check(listener.heard == [nil, "<none>", "<none>"] && picker.selectedToneIdentifier == "<none>" && button.titleOfSelectedItem == "None", "the person's choice")
    picker.stopTonePreview()
}

func testView() {
    let (picker, button) = picker(14)
    check(button.isDescendant(of: picker.view) && picker.view.fittingSize.height == button.intrinsicContentSize.height, "view")
}

_ = NSApplication.shared
testNoType()
if FileManager.default.fileExists(atPath: "/System/Library/PrivateFrameworks/ToneLibrary.framework/Resources/Ringtones/Radial-EncoreInfinitum.m4r"),
   Locale.preferredLanguages.first?.hasPrefix("en") != false {
    testRingtones()
    testAlerts()
    testPicking()
} else {
    print("The system has no such tones: skipped")
}
testView()
print("ToneKit tests passed")
