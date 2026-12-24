import Foundation
import UIKit

// A search bar's input traits, as properties of the bar and in its archive, and a search field's own
// archive keys. Every expectation was recorded from the system's UIKit on Mac Catalyst 27.0 by reading
// the traits of new, changed and unarchived bars and fields, and by archiving them into a coder that
// keeps what is written (ArchiveRecorder and ArchiveTable, in ContainerArchivingTests.swift). This file
// passes against the system's UIKit as well as ours.

private let traitKeys = ["UIKeyboardType", "UISpellCheckingType", "UIAutocorrectionType", "UIAutocapitalizationType", "UIKeyboardAppearance",
                         "UIReturnKeyType", "UIEnablesReturnKeyAutomatically", "UISecureTextEntry", "UITextContentType",
                         "UITextSmartInsertDeleteType", "UITextSmartQuotesType", "UITextSmartDashesType"]

/// The input traits an object writes, as text: numbers, and flags as true or false.
private func writtenTraits(_ object: NSCoding) -> [String: String] {
    let values = ArchiveRecorder.written(object)
    var traits: [String: String] = [:]
    for key in traitKeys {
        if let flag = values[key] as? Bool, key == "UIEnablesReturnKeyAutomatically" || key == "UISecureTextEntry" {
            traits[key] = flag ? "true" : "false"
        } else if let number = values[key] as? Int {
            traits[key] = String(number)
        } else if let text = values[key] as? String {
            traits[key] = text
        }
    }
    return traits
}

private func bar(_ change: (UISearchBar) -> Void = { _ in }) -> UISearchBar {
    let bar = UISearchBar()
    change(bar)
    return bar
}

/// What a new bar writes, with some keys changed or (nil) left out.
private func plainTraits(_ changes: [String: String?] = [:]) -> [String: String] {
    var traits = ["UIAutocorrectionType": "1", "UIAutocapitalizationType": "2", "UIReturnKeyType": "6",
                  "UIEnablesReturnKeyAutomatically": "true", "UISecureTextEntry": "false"]
    for (key, value) in changes { traits[key] = value }
    return traits
}

func runSearchArchivingTests() {
    // The bar has the input traits, and starts with a search bar's own values.
    let plain = UISearchBar()
    check((plain as AnyObject) is UITextInputTraits, "a search bar has input traits")
    check(["autocapitalizationType", "autocorrectionType", "spellCheckingType", "smartQuotesType", "smartDashesType", "smartInsertDeleteType",
           "keyboardType", "keyboardAppearance", "returnKeyType", "enablesReturnKeyAutomatically", "isSecureTextEntry", "textContentType",
           "setAutocapitalizationType:", "setReturnKeyType:", "setSecureTextEntry:", "setTextContentType:"]
        .allSatisfy { plain.responds(to: NSSelectorFromString($0)) }, "and answers their messages")
    check(plain.autocapitalizationType == .sentences && plain.autocorrectionType == .no && plain.spellCheckingType == .default
          && plain.keyboardType == .default && plain.keyboardAppearance == .default, "QUIRK: a new bar corrects nothing")
    check(plain.returnKeyType == .search && plain.enablesReturnKeyAutomatically && !plain.isSecureTextEntry && plain.textContentType == nil
          && plain.smartQuotesType == .default && plain.smartDashesType == .default && plain.smartInsertDeleteType == .default,
          "QUIRK: its Return key reads search and is off while the field is empty")
    let plainField = plain.searchTextField
    check(plainField.autocorrectionType == .no && plainField.returnKeyType == .search && plainField.enablesReturnKeyAutomatically
          && plainField.autocapitalizationType == .sentences, "the bar's field has the bar's traits")
    let alone = UISearchTextField()
    check(alone.autocorrectionType == .default && alone.returnKeyType == .default && !alone.enablesReturnKeyAutomatically,
          "a search field made by itself has a text field's")

    // The bar and its field share them.
    let onBar = bar {
        $0.autocapitalizationType = .words; $0.autocorrectionType = .yes; $0.spellCheckingType = .no; $0.keyboardType = .emailAddress
        $0.keyboardAppearance = .dark; $0.returnKeyType = .go; $0.enablesReturnKeyAutomatically = false; $0.textContentType = .username
        $0.smartQuotesType = .no; $0.smartDashesType = .yes; $0.smartInsertDeleteType = .no
    }
    let itsField = onBar.searchTextField
    check(itsField.autocapitalizationType == .words && itsField.autocorrectionType == .yes && itsField.spellCheckingType == .no
          && itsField.keyboardType == .emailAddress && itsField.keyboardAppearance == .dark && itsField.returnKeyType == .go,
          "traits set on the bar show on its field")
    check(!itsField.enablesReturnKeyAutomatically && itsField.textContentType == .username && itsField.smartQuotesType == .no
          && itsField.smartDashesType == .yes && itsField.smartInsertDeleteType == .no, "the flags, content type and smart traits too")
    let onField = UISearchBar()
    onField.searchTextField.autocapitalizationType = .allCharacters
    onField.searchTextField.returnKeyType = .done
    onField.searchTextField.keyboardType = .URL
    onField.searchTextField.isSecureTextEntry = true
    check(onField.autocapitalizationType != .sentences && onField.returnKeyType == .done && onField.keyboardType == .URL && onField.isSecureTextEntry,
          "traits set on the field show on the bar")
    let secure = bar { $0.isSecureTextEntry = true }
    check(secure.isSecureTextEntry && secure.searchTextField.isSecureTextEntry, "a secure bar has a secure field")

    // QUIRK: a numbered trait is written when it is not zero; the two flags always are.
    check(writtenTraits(plain) == plainTraits(), "a new bar writes its correction, capitalization, Return key and flags: \(writtenTraits(plain))")
    check(writtenTraits(bar { $0.autocapitalizationType = .none }) == plainTraits(["UIAutocapitalizationType": nil]), "no capitalization is left out")
    check(writtenTraits(bar { $0.autocapitalizationType = .words }) == plainTraits(["UIAutocapitalizationType": "1"]), "capitalized words")
    check(writtenTraits(bar { $0.autocorrectionType = .default }) == plainTraits(["UIAutocorrectionType": nil]), "the default correction is left out")
    check(writtenTraits(bar { $0.autocorrectionType = .yes }) == plainTraits(["UIAutocorrectionType": "2"]), "correction on")
    check(writtenTraits(bar { $0.returnKeyType = .default }) == plainTraits(["UIReturnKeyType": nil]), "the default Return key is left out")
    check(writtenTraits(bar { $0.returnKeyType = .go }) == plainTraits(["UIReturnKeyType": "1"]), "another Return key")
    check(writtenTraits(bar { $0.enablesReturnKeyAutomatically = false }) == plainTraits(["UIEnablesReturnKeyAutomatically": "false"]),
          "the Return key flag is written when off")
    check(writtenTraits(bar { $0.spellCheckingType = .yes }) == plainTraits(["UISpellCheckingType": "2"]), "spell checking")
    check(writtenTraits(bar { $0.keyboardType = .URL }) == plainTraits(["UIKeyboardType": "3"]), "the keyboard")
    check(writtenTraits(bar { $0.keyboardAppearance = .light }) == plainTraits(["UIKeyboardAppearance": "2"]), "the keyboard's look")
    check(writtenTraits(bar { $0.textContentType = .emailAddress }) == plainTraits(["UITextContentType": "email"]), "the content type")
    check(writtenTraits(bar { $0.smartQuotesType = .yes; $0.smartDashesType = .yes; $0.smartInsertDeleteType = .yes })
          == plainTraits(["UITextSmartQuotesType": "2", "UITextSmartDashesType": "2", "UITextSmartInsertDeleteType": "2"]), "the smart traits")
    check(writtenTraits(bar { $0.searchTextField.keyboardType = .numberPad }) == plainTraits(["UIKeyboardType": "4"]), "a trait set on the field is the bar's")

    // A trait the archive leaves out keeps a new bar's value; one it has is read, zero included.
    func read(_ values: [String: Any]) -> UISearchBar? { UISearchBar(coder: ArchiveTable(values)) }
    if let empty = read([:]) {
        check(empty.autocapitalizationType == .sentences && empty.autocorrectionType == .no && empty.returnKeyType == .search
              && empty.enablesReturnKeyAutomatically && !empty.isSecureTextEntry && empty.keyboardType == .default,
              "a bar from an archive without traits has a new bar's")
        check(empty.searchTextField.autocorrectionType == .no && empty.searchTextField.returnKeyType == .search, "and so has its field")
        check(writtenTraits(empty) == plainTraits(), "and writes them as a new bar does")
    } else { check(false, "a search bar from an empty table") }
    check(read(["UIAutocorrectionType": 0])?.autocorrectionType == .default && read(["UIAutocorrectionType": 2])?.autocorrectionType == .yes, "the correction is read")
    check(read(["UIReturnKeyType": 0])?.returnKeyType == .default && read(["UIReturnKeyType": 1])?.returnKeyType == .go, "the Return key is read")
    check(read(["UIAutocapitalizationType": 0])?.autocapitalizationType == UITextAutocapitalizationType.none
          && read(["UIAutocapitalizationType": 1])?.autocapitalizationType == .words, "the capitalization is read")
    check(read(["UIEnablesReturnKeyAutomatically": false])?.enablesReturnKeyAutomatically == false, "the Return key flag is read")
    check(read(["UIReturnKeyType": 0]).map(writtenTraits) == plainTraits(["UIReturnKeyType": nil]), "a default Return key read is not written back")
    if let full = read(["UIAutocapitalizationType": 1, "UIAutocorrectionType": 2, "UISpellCheckingType": 1, "UIKeyboardAppearance": 1, "UIKeyboardType": 7,
                        "UIReturnKeyType": 1, "UITextContentType": "username", "UITextSmartInsertDeleteType": 1, "UITextSmartQuotesType": 1,
                        "UITextSmartDashesType": 1]) {
        check(full.autocapitalizationType == .words && full.autocorrectionType == .yes && full.spellCheckingType == .no && full.keyboardAppearance == .dark
              && full.keyboardType == .emailAddress && full.returnKeyType == .go && full.textContentType == .username && full.smartInsertDeleteType == .no
              && full.smartQuotesType == .no && full.smartDashesType == .no, "every trait is read")
        check(full.searchTextField.keyboardType == .emailAddress && full.searchTextField.returnKeyType == .go, "and reaches the field")
    } else { check(false, "a search bar from a table with traits") }
    if let back = archivedRoundTrip(bar { $0.returnKeyType = .go; $0.autocorrectionType = .yes; $0.keyboardType = .URL; $0.text = "q" }) {
        check(back.returnKeyType == .go && back.autocorrectionType == .yes && back.keyboardType == .URL && back.enablesReturnKeyAutomatically
              && back.text == "q", "a bar comes back from a keyed archive with its traits")
    } else { check(false, "a search bar round trip") }
    // QUIRK: a trait set to zero is not written, so it comes back as a new bar's value.
    if let back = archivedRoundTrip(bar { $0.returnKeyType = .default; $0.autocorrectionType = .default; $0.autocapitalizationType = .none }) {
        check(back.returnKeyType == .search && back.autocorrectionType == .no && back.autocapitalizationType == .sentences,
              "a bar's default Return key, default correction and no capitalization do not survive a keyed archive")
    } else { check(false, "a search bar round trip with zero traits") }

    // A search field's own keys come after a text field's.
    let fieldValues = ArchiveRecorder.written(UISearchTextField())
    check(fieldValues["UIAllowsCopyingTokens"] as? Bool == true && fieldValues["UIAllowsDeletingTokens"] as? Bool == true,
          "a search field writes that tokens may be copied and deleted")
    check(fieldValues["UITokenBackgroundColor"] == nil, "and no token color of its own")
    check((fieldValues["UIBorderStyle"] as? NSNumber)?.intValue == 3 && (fieldValues["UIClearButtonMode"] as? NSNumber)?.intValue == 1
          && fieldValues["UILeftView"] is UIImageView, "with a text field's keys for its border, clear button and magnifying glass")
    let tokens = UISearchTextField()
    tokens.text = "abc"
    tokens.tokens = [UISearchToken(icon: nil, text: "one"), UISearchToken(icon: nil, text: "two")]
    tokens.tokenBackgroundColor = .red
    tokens.allowsDeletingTokens = false
    tokens.allowsCopyingTokens = false
    let tokenValues = ArchiveRecorder.written(tokens)
    check(tokenValues["UIAllowsCopyingTokens"] as? Bool == false && tokenValues["UIAllowsDeletingTokens"] as? Bool == false
          && tokenValues["UITokenBackgroundColor"] as? UIColor == .red, "the flags turned off and the color set are written")
    check(tokenValues["UIText"] as? String == "\u{FFFC}\u{FFFC}abc", "QUIRK: the text has one object replacement character for each token")
    let gray = UISearchTextField()
    gray.tokenBackgroundColor = .systemGray
    let reset = UISearchTextField()
    reset.tokenBackgroundColor = .red
    reset.tokenBackgroundColor = nil
    check(ArchiveRecorder.written(gray)["UITokenBackgroundColor"] is UIColor && ArchiveRecorder.written(reset)["UITokenBackgroundColor"] == nil,
          "the default color is written when the program set it, and not after nil")

    // QUIRK: a flag the archive leaves out reads as false; a missing color is the system gray.
    if let empty = UISearchTextField(coder: ArchiveTable([:])) {
        check(!empty.allowsCopyingTokens && !empty.allowsDeletingTokens && empty.tokenBackgroundColor == .systemGray && empty.tokens.isEmpty,
              "a search field from an archive without its keys allows neither")
        check(empty.borderStyle == .none && empty.clearButtonMode == .never && empty.leftView == nil, "and has what a text field reads, not a new search field's look")
        let again = ArchiveRecorder.written(empty)
        check(again["UIAllowsCopyingTokens"] as? Bool == false && again["UIAllowsDeletingTokens"] as? Bool == false && again["UITokenBackgroundColor"] == nil,
              "and writes the flags back off")
    } else { check(false, "a search field from an empty table") }
    if let read = UISearchTextField(coder: ArchiveTable(["UIAllowsCopyingTokens": true, "UIAllowsDeletingTokens": true, "UITokenBackgroundColor": UIColor.green])) {
        check(read.allowsCopyingTokens && read.allowsDeletingTokens && read.tokenBackgroundColor == .green, "a search field reads its three keys")
    } else { check(false, "a search field from a table") }
    if let one = UISearchTextField(coder: ArchiveTable(["UIAllowsCopyingTokens": true])) {
        check(one.allowsCopyingTokens && !one.allowsDeletingTokens, "each flag is read by itself")
    } else { check(false, "a search field from a table with one flag") }

    // QUIRK: tokens are not archived, and the characters that stood for them are dropped from the text.
    if let read = UISearchTextField(coder: ArchiveTable(["UIText": "\u{FFFC}abc"])) {
        check(read.text == "abc" && read.tokens.isEmpty && read.attributedText?.string == "abc", "the token character is dropped when read")
    } else { check(false, "a search field from a table with text") }
    if let back = archivedRoundTrip(tokens) {
        check(back.text == "abc" && back.tokens.isEmpty, "a field with tokens comes back with its text and no tokens")
        check(!back.allowsCopyingTokens && !back.allowsDeletingTokens && back.tokenBackgroundColor == .red, "and with its flags and color")
    } else { check(false, "a search field round trip") }
    if let back = archivedRoundTrip(UISearchTextField()) {
        check(back.allowsCopyingTokens && back.allowsDeletingTokens && back.borderStyle == .roundedRect && back.clearButtonMode == .whileEditing
              && back.leftView is UIImageView, "a new search field comes back as it was")
    } else { check(false, "a plain search field round trip") }
    let typed = UISearchTextField()
    typed.text = "\u{FFFC}abc"
    check(typed.text == "abc" && typed.tokens.isEmpty, "the token character is dropped from text the program sets")
    typed.attributedText = NSAttributedString(string: "a\u{FFFC}b")
    check(typed.text == "ab" && typed.tokens.isEmpty, "and from attributed text")
}
