import Foundation
import UIKit

// Text fields and text views written to and read from archives. The keys,
// which values are written, and what a missing key reads as were recorded
// from the system's UIKit on Mac Catalyst 27.0 by archiving each class with
// NSKeyedArchiver and decoding it from a coder that answers from a table
// (ArchiveRecorder and ArchiveTable, in ContainerArchivingTests.swift).

private func integer(_ values: [String: Any], _ key: String) -> Int? { (values[key] as? NSNumber)?.intValue }

func runTextArchivingTests() {
    // Text fields.
    let plain = ArchiveRecorder.written(UITextField())
    check(plain["UIFont"] is UIFont && plain["UITextColor"] is UIColor && integer(plain, "UITextAlignment") == 4,
          "a plain text field writes its font, color and alignment")
    // QUIRK (TextArchiving.swift): the clear button offset is always written; capitalizing sentences is written.
    check(plain["UIClearButtonOffset"] as? String == "{3, 1}" && integer(plain, "UIAutocapitalizationType") == 2
          && plain["UIDisableTextColorUpdateOnTraitCollectionChange"] as? Bool == false,
          "the clear button offset, the capitalization and the color flag")
    let labelColored = UITextField()
    labelColored.textColor = .label
    let cleared = UITextField()
    cleared.textColor = .red
    cleared.textColor = nil
    let flag = "UIDisableTextColorUpdateOnTraitCollectionChange"
    check(ArchiveRecorder.written(labelColored)[flag] as? Bool == true && ArchiveRecorder.written(cleared)[flag] as? Bool == false,
          "the color flag is set by any color the program gives, and cleared by nil")
    let attributed = UITextField()
    attributed.defaultTextAttributes = [.foregroundColor: UIColor.red]
    check(ArchiveRecorder.written(attributed)[flag] as? Bool == false, "a color in the default attributes does not set it")
    if let colored = UITextField(coder: ArchiveTable(["UITextColor": UIColor.red])), let flagged = UITextField(coder: ArchiveTable([flag: true])) {
        check(ArchiveRecorder.written(colored)[flag] as? Bool == false && ArchiveRecorder.written(flagged)[flag] as? Bool == true,
              "and a field from an archive has the archive's flag, whatever its color")
    } else { check(false, "text fields from tables with a color and a flag") }
    check(plain["UIText"] == nil && plain["UIPlaceholder"] == nil && plain["UIBorderStyle"] == nil && plain["UIClearButtonMode"] == nil
          && plain["UISecureTextEntry"] == nil && plain["UIKeyboardType"] == nil, "and leaves out what is at its default")

    let field = UITextField()
    field.text = "abc"
    field.placeholder = "ph"
    field.textAlignment = .center
    field.textColor = .red
    field.font = UIFont.systemFont(ofSize: 21)
    field.borderStyle = .bezel
    field.clearButtonMode = .whileEditing
    field.clearsOnBeginEditing = true
    field.adjustsFontSizeToFitWidth = true
    field.minimumFontSize = 9
    field.leftView = UIView()
    field.leftViewMode = .always
    field.keyboardType = .numberPad
    field.returnKeyType = .go
    field.isSecureTextEntry = true
    field.autocapitalizationType = .none
    field.autocorrectionType = .no
    field.enablesReturnKeyAutomatically = true
    field.textContentType = .username
    let set = ArchiveRecorder.written(field)
    check(set["UIText"] as? String == "abc" && set["UIPlaceholder"] as? String == "ph" && integer(set, "UITextAlignment") == 1
          && (set["UIFont"] as? UIFont)?.pointSize == 21 && set["UIDisableTextColorUpdateOnTraitCollectionChange"] as? Bool == true,
          "a text field writes its text, placeholder, alignment, font and color flag")
    check(integer(set, "UIBorderStyle") == 2 && integer(set, "UIClearButtonMode") == 1 && set["UIClearsOnBeginEditing"] as? Bool == true
          && set["UIAdjustsFontSizeToFit"] as? Bool == true && (set["UIMinimumFontSize"] as? Double) == 9 && set["UILeftView"] is UIView,
          "its border, clear button, font sizing and side view")
    // QUIRK (TextArchiving.swift): the side views' modes are not written.
    check(set["UILeftViewMode"] == nil, "but not the side view's mode")
    check(integer(set, "UIKeyboardType") == 4 && integer(set, "UIReturnKeyType") == 1 && set["UISecureTextEntry"] as? Bool == true
          && set["UIAutocapitalizationType"] == nil && integer(set, "UIAutocorrectionType") == 1
          && set["UIEnablesReturnKeyAutomatically"] as? Bool == true && set["UITextContentType"] as? String == "username",
          "and its input traits")

    if let read = UITextField(coder: ArchiveTable([
        "UIText": "plain", "UIAttributedText": NSAttributedString(string: "rich"), "UIPlaceholder": "p", "UITextAlignment": 2,
        "UIFont": UIFont.systemFont(ofSize: 12), "UIBorderStyle": 3, "UIClearButtonMode": 3, "UIAdjustsFontSizeToFit": true,
        "UIMinimumFontSize": 8.0, "UIKeyboardType": 7, "UISecureTextEntry": true, "UIReturnKeyType": 9,
    ])) {
        check(read.text == "rich", "attributed text is read in place of plain text")
        check(read.placeholder == "p" && read.textAlignment == .right && read.font?.pointSize == 12 && read.borderStyle == .roundedRect
              && read.clearButtonMode == .always && read.adjustsFontSizeToFitWidth && read.minimumFontSize == 8,
              "a text field reads its placeholder, alignment, font, border and sizing")
        check(read.keyboardType == .emailAddress && read.isSecureTextEntry && read.returnKeyType == .done, "and its input traits")
    } else { check(false, "a text field from a table") }
    if let bare = UITextField(coder: ArchiveTable([:])) {
        check(bare.text == "" && bare.font?.pointSize == 17 && bare.textAlignment == .natural && bare.minimumFontSize == 14
              && bare.borderStyle == .none, "a text field read from an empty archive has the plain values")
        check(bare.autocapitalizationType == .none && bare.contentVerticalAlignment == .center,
              "and capitalizes nothing")
    } else { check(false, "a text field from an empty table") }
    if let back = archivedRoundTrip(field) {
        check(back.text == "abc" && back.placeholder == "ph" && back.textAlignment == .center && back.borderStyle == .bezel
              && back.isSecureTextEntry && back.keyboardType == .numberPad && back.autocapitalizationType == .none
              && back.textContentType == .username, "a text field comes back with its values")
    } else { check(false, "a text field round trip") }
    if let back = archivedRoundTrip(UITextField()) {
        check(back.autocapitalizationType == .sentences, "a plain text field comes back capitalizing sentences")
    } else { check(false, "a plain text field round trip") }

    // Text given with attributes is written with them as well; text given as a string is written plain only.
    check(set["UIAttributedText"] == nil, "a text field given a string writes no attributed text")
    let rich = UITextField()
    rich.attributedText = NSAttributedString(string: "red", attributes: [.foregroundColor: UIColor.red])
    let richValues = ArchiveRecorder.written(rich)
    let richWritten = richValues["UIAttributedText"] as? NSAttributedString
    check(richValues["UIText"] as? String == "red" && richWritten?.string == "red"
          && richWritten?.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? UIColor == .red
          && richWritten?.attribute(.font, at: 0, effectiveRange: nil) is UIFont,
          "a text field given attributed text writes it plain and with its attributes, the field's font filled in")
    if let back = archivedRoundTrip(rich) {
        check(back.text == "red" && back.attributedText?.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? UIColor == .red,
              "and its attributes come back")
        // QUIRK (TextArchiving.swift): a field from an archive writes its text with attributes.
        check((ArchiveRecorder.written(back)["UIAttributedText"] as? NSAttributedString)?.string == "red", "and are written again")
    } else { check(false, "an attributed text field round trip") }
    let unadorned = UITextField()
    unadorned.attributedText = NSAttributedString(string: "bare")
    check((ArchiveRecorder.written(unadorned)["UIAttributedText"] as? NSAttributedString)?.string == "bare",
          "attributed text with no attributes of its own is written as attributed text too")
    rich.text = "plain again"
    let replaced = ArchiveRecorder.written(rich)
    check(replaced["UIText"] as? String == "plain again" && replaced["UIAttributedText"] == nil, "a string given afterwards is written plain only")
    let emptied = UITextField()
    emptied.attributedText = NSAttributedString(string: "x", attributes: [.foregroundColor: UIColor.red])
    emptied.attributedText = nil
    let emptiedValues = ArchiveRecorder.written(emptied)
    check(emptiedValues["UIText"] == nil && emptiedValues["UIAttributedText"] == nil, "and no text writes neither")
    if let back = archivedRoundTrip(field) {
        // QUIRK (TextArchiving.swift): so does a field whose archive held a string only.
        check((ArchiveRecorder.written(back)["UIAttributedText"] as? NSAttributedString)?.string == "abc",
              "a text field read from an archive with plain text writes it with attributes")
    } else { check(false, "a text field round trip, written again") }

    // Text views.
    let plainView = ArchiveRecorder.written(UITextView())
    check(plainView["UITextColor"] is UIColor && integer(plainView, "UITextAlignment") == 4 && plainView["UIText"] == nil
          && plainView["UIEditable"] == nil && plainView["UISelectable"] == nil && plainView["UIAutocapitalizationType"] == nil,
          "a plain text view writes its color and alignment only")
    check(plainView["UITextAllowsNumberPadPopover"] as? Bool == true, "and the number pad flag")
    let textView = UITextView()
    textView.text = "body"
    textView.font = UIFont.systemFont(ofSize: 13)
    textView.isEditable = false
    textView.isSelectable = false
    textView.dataDetectorTypes = [.link, .phoneNumber]
    textView.allowsEditingTextAttributes = true
    textView.autocapitalizationType = .words
    textView.keyboardType = .emailAddress
    let viewValues = ArchiveRecorder.written(textView)
    check(viewValues["UIText"] as? String == "body" && (viewValues["UIAttributedText"] as? NSAttributedString)?.string == "body"
          && (viewValues["UIFont"] as? UIFont)?.pointSize == 13, "a text view writes its text twice and its font")
    check(viewValues["UIEditable"] as? Bool == false && viewValues["UISelectable"] as? Bool == false
          && integer(viewValues, "UIDataDetectorTypes") == 3 && viewValues["UIAllowsEditingTextAttributes"] as? Bool == true,
          "its flags and data detectors")
    check(integer(viewValues, "UIAutocapitalizationType") == 1 && integer(viewValues, "UIKeyboardType") == 7, "and its input traits")
    if let read = UITextView(coder: ArchiveTable(["UIText": "x", "UIEditable": false, "UIDataDetectorTypes": 2,
                                                  "UIFont": UIFont.systemFont(ofSize: 11), "UITextAlignment": 1])) {
        check(read.text == "x" && !read.isEditable && read.isSelectable && read.dataDetectorTypes == .link
              && read.font?.pointSize == 11 && read.textAlignment == .center, "a text view reads its text, flags and look")
        check(read.autocapitalizationType == .sentences && read.backgroundColor == nil, "and capitalizes sentences with no background")
        read.text = "typed"
        check(read.text == "typed" && read.textStorage.string == "typed", "a text view read from an archive edits its text")
    } else { check(false, "a text view from a table") }
    if let back = archivedRoundTrip(textView) {
        check(back.text == "body" && !back.isEditable && !back.isSelectable && back.dataDetectorTypes == [.link, .phoneNumber]
              && back.autocapitalizationType == .words && back.keyboardType == .emailAddress, "a text view comes back with its values")
    } else { check(false, "a text view round trip") }
}
