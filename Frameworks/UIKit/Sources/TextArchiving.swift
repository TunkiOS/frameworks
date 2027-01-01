import Foundation
import CoreGraphics
import UIKitPrivate

// Text fields, text views and their input traits in an archive, on top of a
// control's or a scroll view's own values. The keys, which values are written
// and when, and how a missing key is read, were recorded from the system's
// UIKit on Mac Catalyst 27.0: archiving each class with NSKeyedArchiver,
// decoding it from a coder that logs what it is asked for, and reading
// storyboards compiled by ibtool. Tests/TextArchivingTests.swift pins them.

/// The keys of the input traits in an archive.
private enum InputTraitKey {
    static let autocapitalization = "UIAutocapitalizationType"
    static let autocorrection = "UIAutocorrectionType"
    static let spellChecking = "UISpellCheckingType"
    static let appearance = "UIKeyboardAppearance"
    static let keyboard = "UIKeyboardType"
    static let returnKey = "UIReturnKeyType"
    static let enablesReturnKey = "UIEnablesReturnKeyAutomatically"
    static let secure = "UISecureTextEntry"
    static let contentType = "UITextContentType"
    static let smartInsertDelete = "UITextSmartInsertDeleteType"
    static let smartQuotes = "UITextSmartQuotesType"
    static let smartDashes = "UITextSmartDashesType"
    static let inlinePrediction = "UITextInlinePredictionType"
    static let grammarChecking = "UITextGrammarCheckingType"
    static let mathCompletion = "UITextMathExpressionCompletionType"
    static let passwordRules = "UITextInputPasswordRules"
}

extension InputTraitValues {
    /// What a missing key stands for in a text field's or a search bar's archive.
    /// QUIRK: a field read with no capitalization key capitalizes nothing, though a field made in code
    /// capitalizes sentences, so a field writes the key unless it is none; a text view reads the missing
    /// key as sentences. Observed by archiving and decoding fields and text views on Mac Catalyst 27.0,
    /// pinned by runTextArchivingTests.
    static var archiveDefaults: InputTraitValues {
        var values = InputTraitValues()
        values.autocapitalization = .none
        return values
    }

    /// Reads the traits; a missing key gives the default's value.
    /// QUIRK: an archive of a secure text gives none of its correction traits, even those it has: the text turns secure
    /// after they are read (`setSecure`). Observed by decoding fields, text views and search bars on Mac Catalyst 27.0,
    /// pinned by runSecureEntryTraitTests.
    mutating func decode(from coder: NSCoder, defaults: InputTraitValues) {
        typealias Key = InputTraitKey
        func integer(_ key: String) -> Int? { coder.containsValue(forKey: key) ? coder.decodeInteger(forKey: key) : nil }
        func flag(_ key: String, _ fallback: Bool) -> Bool { coder.containsValue(forKey: key) ? coder.decodeBool(forKey: key) : fallback }
        autocapitalization = integer(Key.autocapitalization).flatMap(UITextAutocapitalizationType.init(rawValue:)) ?? defaults.autocapitalization
        autocorrection = integer(Key.autocorrection).flatMap(UITextAutocorrectionType.init(rawValue:)) ?? defaults.autocorrection
        spellChecking = integer(Key.spellChecking).flatMap(UITextSpellCheckingType.init(rawValue:)) ?? defaults.spellChecking
        appearance = integer(Key.appearance).flatMap(UIKeyboardAppearance.init(rawValue:)) ?? defaults.appearance
        keyboard = integer(Key.keyboard).flatMap(UIKeyboardType.init(rawValue:)) ?? defaults.keyboard
        returnKey = integer(Key.returnKey).flatMap(UIReturnKeyType.init(rawValue:)) ?? defaults.returnKey
        enablesReturnKeyAutomatically = flag(Key.enablesReturnKey, defaults.enablesReturnKeyAutomatically)
        contentType = (coder.decodeObject(forKey: Key.contentType) as? String).map(UITextContentType.init(rawValue:)) ?? defaults.contentType
        smartInsertDelete = integer(Key.smartInsertDelete).flatMap(UITextSmartInsertDeleteType.init(rawValue:)) ?? defaults.smartInsertDelete
        smartQuotes = integer(Key.smartQuotes).flatMap(UITextSmartQuotesType.init(rawValue:)) ?? defaults.smartQuotes
        smartDashes = integer(Key.smartDashes).flatMap(UITextSmartDashesType.init(rawValue:)) ?? defaults.smartDashes
        secure = false
        setSecure(flag(Key.secure, defaults.secure))
    }

    /// Writes the traits that differ from the defaults.
    func encode(to coder: NSCoder, defaults: InputTraitValues) {
        typealias Key = InputTraitKey
        func write(_ value: Int, _ fallback: Int, _ key: String) { if value != fallback { coder.encode(value, forKey: key) } }
        write(autocapitalization.rawValue, defaults.autocapitalization.rawValue, Key.autocapitalization)
        write(autocorrection.rawValue, defaults.autocorrection.rawValue, Key.autocorrection)
        write(spellChecking.rawValue, defaults.spellChecking.rawValue, Key.spellChecking)
        write(appearance.rawValue, defaults.appearance.rawValue, Key.appearance)
        write(keyboard.rawValue, defaults.keyboard.rawValue, Key.keyboard)
        write(returnKey.rawValue, defaults.returnKey.rawValue, Key.returnKey)
        if enablesReturnKeyAutomatically != defaults.enablesReturnKeyAutomatically { coder.encode(enablesReturnKeyAutomatically, forKey: Key.enablesReturnKey) }
        if secure != defaults.secure { coder.encode(secure, forKey: Key.secure) }
        if let contentType, contentType != defaults.contentType { coder.encode(contentType.rawValue, forKey: Key.contentType) }
        write(smartInsertDelete.rawValue, defaults.smartInsertDelete.rawValue, Key.smartInsertDelete)
        write(smartQuotes.rawValue, defaults.smartQuotes.rawValue, Key.smartQuotes)
        write(smartDashes.rawValue, defaults.smartDashes.rawValue, Key.smartDashes)
    }
}

/// The two classes whose archives have the newer traits, each with some of them.
enum TextInputKind { case field, view }

extension InputTraitValues {
    /// Reads the newer traits; a secure text has turned them off, whatever the archive says.
    /// QUIRK: both classes archive the inline prediction and the grammar checking, a field also its password rules, a
    /// text view its math completion; the rest reads back as a new object's. Observed on Mac Catalyst 27.0, pinned by
    /// runTextInputOptionTests.
    mutating func decodeNewer(from coder: NSCoder, of kind: TextInputKind) {
        typealias Key = InputTraitKey
        if kind == .field { passwordRules = coder.decoded(Key.passwordRules, as: UITextInputPasswordRules.self) }
        guard !secure else { return }
        inlinePrediction = coder.decodeInteger(forKey: Key.inlinePrediction)
        grammarChecking = coder.decodeInteger(forKey: Key.grammarChecking)
        if kind == .view { mathCompletion = coder.decodeInteger(forKey: Key.mathCompletion) }
    }

    /// Writes the newer traits a class archives, those that are not zero.
    func encodeNewer(to coder: NSCoder, of kind: TextInputKind) {
        typealias Key = InputTraitKey
        if inlinePrediction != 0 { coder.encode(inlinePrediction, forKey: Key.inlinePrediction) }
        if grammarChecking != 0 { coder.encode(grammarChecking, forKey: Key.grammarChecking) }
        if kind == .view, mathCompletion != 0 { coder.encode(mathCompletion, forKey: Key.mathCompletion) }
        if kind == .field { coder.encodeIfPresent(passwordRules, forKey: Key.passwordRules) }
    }
}

extension InputTraitValues {
    /// What a search bar and its field have when the bar is made: no correction, a Return key that reads
    /// "search" and is off while the field is empty.
    /// QUIRK: observed by reading the traits of a new search bar and of its field on Mac Catalyst 27.0,
    /// where a search field made by itself has a text field's values; pinned by runSearchArchivingTests.
    static var searchBarDefaults: InputTraitValues {
        var values = InputTraitValues()
        values.autocorrection = .no
        values.returnKey = .search
        values.enablesReturnKeyAutomatically = true
        return values
    }

    /// Writes the traits the way a search bar does.
    /// QUIRK: a numbered trait is written when its number is not zero, whatever the bar's own default, so a
    /// new bar writes its correction (1), capitalization (2) and Return key (6) and a bar with the default
    /// Return key writes none; the two flags are always written; observed by archiving search bars with
    /// each trait set on Mac Catalyst 27.0, pinned by runSearchArchivingTests.
    func encodeForSearchBar(to coder: NSCoder) {
        typealias Key = InputTraitKey
        func write(_ value: Int, _ key: String) { if value != 0 { coder.encode(value, forKey: key) } }
        write(keyboard.rawValue, Key.keyboard)
        write(spellChecking.rawValue, Key.spellChecking)
        write(autocorrection.rawValue, Key.autocorrection)
        write(autocapitalization.rawValue, Key.autocapitalization)
        write(appearance.rawValue, Key.appearance)
        write(returnKey.rawValue, Key.returnKey)
        coder.encode(enablesReturnKeyAutomatically, forKey: Key.enablesReturnKey)
        coder.encode(secure, forKey: Key.secure)
        if let contentType { coder.encode(contentType.rawValue, forKey: Key.contentType) }
        write(smartInsertDelete.rawValue, Key.smartInsertDelete)
        write(smartQuotes.rawValue, Key.smartQuotes)
        write(smartDashes.rawValue, Key.smartDashes)
    }
}

// MARK: UITextField

extension UITextField {
    /// Reads the look first, so that the text takes it, then the text, the border, the side views and the
    /// traits; what is missing keeps a new field's value, but for the capitalization.
    @nonobjc func decodeTextField(from coder: NSCoder) {
        if let font = coder.decoded("UIFont", as: UIFont.self) { self.font = font }
        if let color = coder.decoded("UITextColor", as: UIColor.self) { textColor = color }
        // The archive numbers alignments in iOS order on every ABI; see AlignmentArchive.
        if coder.containsValue(forKey: "UITextAlignment") {
            textAlignment = NSTextAlignment(archived: AlignmentArchive.editableViewAlignment(coder.decodeInteger(forKey: "UITextAlignment")))
        }
        allowsEditingTextAttributes = coder.decodeBool(forKey: "UIAllowsEditingTextAttributes")
        // The attributed text wins over the plain text when both are there, as on the system.
        if let text = coder.decoded("UIAttributedText", as: NSAttributedString.self) {
            attributedText = text
        } else if let text = coder.decoded("UIText", as: String.self) {
            self.text = text
        }
        // QUIRK: a field read from an archive counts its text as given with attributes, plain or not, and
        // writes it back that way; observed by archiving decoded fields on Mac Catalyst 27.0, pinned by
        // runTextArchivingTests.
        field.givenAttributed = true
        clearsOnBeginEditing = coder.decodeBool(forKey: "UIClearsOnBeginEditing")
        adjustsFontSizeToFitWidth = coder.decodeBool(forKey: "UIAdjustsFontSizeToFit")
        if coder.containsValue(forKey: "UIMinimumFontSize") { minimumFontSize = CGFloat(coder.decodeFloat(forKey: "UIMinimumFontSize")) }
        borderStyle = UITextField.BorderStyle(rawValue: coder.decodeInteger(forKey: "UIBorderStyle")) ?? .none
        clearButtonMode = UITextField.ViewMode(rawValue: coder.decodeInteger(forKey: "UIClearButtonMode")) ?? .never
        placeholder = coder.decoded("UIPlaceholder")
        leftView = coder.decoded("UILeftView")
        rightView = coder.decoded("UIRightView")
        background = coder.decoded("UITextFieldBackground")
        disabledBackground = coder.decoded("UITextFieldDisabledBackground")
        input.traits.decode(from: coder, defaults: InputTraitValues.archiveDefaults)
        input.traits.decodeNewer(from: coder, of: .field)
        field.keepsTextColor = coder.decodeBool(forKey: "UIDisableTextColorUpdateOnTraitCollectionChange")
    }

    /// Writes the look, which is always written, then the values that differ from their defaults. Text that
    /// was given with attributes is written both plain and with them, filled in from the field's look; text
    /// given as a string is written plain only.
    /// QUIRK: the side views' modes are not written; observed by archiving fields on Mac Catalyst 27.0,
    /// pinned by runTextArchivingTests.
    @nonobjc func encodeTextField(to coder: NSCoder) {
        coder.encode(field.font, forKey: "UIFont")
        coder.encodeIfPresent(placeholder, forKey: "UIPlaceholder")
        coder.encode(field.alignment.viewArchiveNumber, forKey: "UITextAlignment")
        if field.content.length > 0 {
            coder.encode(field.content.string, forKey: "UIText")
            if field.givenAttributed {
                // A search field's tokens ride on a private attribute, which stays out of the archive.
                let content = NSMutableAttributedString(attributedString: field.content)
                content.removeAttribute(.compatSearchToken, range: NSRange(location: 0, length: content.length))
                coder.encode(NSAttributedString(attributedString: content), forKey: "UIAttributedText")
            }
        }
        coder.encode(field.textColor ?? LabelValues.defaultColor, forKey: "UITextColor")
        coder.encodeIfPresent(field.leftView, forKey: "UILeftView")
        coder.encodeIfPresent(field.rightView, forKey: "UIRightView")
        coder.encodeIfPresent(field.background, forKey: "UITextFieldBackground")
        coder.encodeIfPresent(field.disabledBackground, forKey: "UITextFieldDisabledBackground")
        if field.borderStyle != .none { coder.encode(field.borderStyle.rawValue, forKey: "UIBorderStyle") }
        coder.encodeFlag(field.clearsOnBeginEditing, forKey: "UIClearsOnBeginEditing")
        coder.encodeFlag(field.adjustsFontSize, forKey: "UIAdjustsFontSizeToFit")
        coder.encode(Float(field.minimumFontSize), forKey: "UIMinimumFontSize")
        if field.clearButtonMode != .never { coder.encode(field.clearButtonMode.rawValue, forKey: "UIClearButtonMode") }
        // QUIRK: the clear button's offset is written, always {3, 1}; observed by archiving fields on Mac
        // Catalyst 27.0, pinned by runTextArchivingTests.
        coder.encode("{3, 1}", forKey: "UIClearButtonOffset")
        input.traits.encode(to: coder, defaults: InputTraitValues.archiveDefaults)
        input.traits.encodeNewer(to: coder, of: .field)
        // QUIRK: the flag says whether the program set a color, the label color included, and setting nil
        // clears it; a field from an archive has the archive's flag whatever its color. Observed by archiving
        // and decoding fields on Mac Catalyst 27.0, pinned by runTextArchivingTests.
        coder.encode(field.keepsTextColor, forKey: "UIDisableTextColorUpdateOnTraitCollectionChange")
    }
}

// MARK: UITextView

extension UITextView {
    /// Reads the editing flags and the look first, so that the text takes it, then the text and the traits;
    /// what is missing keeps a new view's value.
    @nonobjc func decodeTextView(from coder: NSCoder) {
        if coder.containsValue(forKey: "UIEditable") { isEditable = coder.decodeBool(forKey: "UIEditable") }
        if coder.containsValue(forKey: "UISelectable") { isSelectable = coder.decodeBool(forKey: "UISelectable") }
        allowsEditingTextAttributes = coder.decodeBool(forKey: "UIAllowsEditingTextAttributes")
        if let font = coder.decoded("UIFont", as: UIFont.self) { self.font = font }
        if let color = coder.decoded("UITextColor", as: UIColor.self) { textColor = color }
        // The archive numbers alignments in iOS order on every ABI; see AlignmentArchive.
        if coder.containsValue(forKey: "UITextAlignment") {
            textAlignment = NSTextAlignment(archived: AlignmentArchive.editableViewAlignment(coder.decodeInteger(forKey: "UITextAlignment")))
        }
        // The attributed text wins over the plain text when both are there, as on the system.
        if let text = coder.decoded("UIAttributedText", as: NSAttributedString.self) {
            attributedText = text
        } else if let text = coder.decoded("UIText", as: String.self) {
            self.text = text
            // Plain text takes the alignment read, as a paragraph style over all of it; observed on Mac
            // Catalyst 27.0, pinned by runAlignmentNumberingTests.
            if coder.containsValue(forKey: "UITextAlignment") { textAlignment = textView.alignment }
        }
        dataDetectorTypes = UIDataDetectorTypes(rawValue: UInt(truncatingIfNeeded: coder.decodeInteger(forKey: "UIDataDetectorTypes")))
        input.traits.decode(from: coder, defaults: InputTraitValues())
        input.traits.decodeNewer(from: coder, of: .view)
        extras.writingToolsBehavior = UIWritingToolsBehavior(rawValue: coder.decodeInteger(forKey: "UIWritingToolsBehavior")) ?? .default
        extras.writingToolsResults = UIWritingToolsResultOptions(rawValue: UInt(truncatingIfNeeded: coder.decodeInteger(forKey: "UIAllowedWritingToolsResultOptions")))
        usesStandardTextScaling = coder.decodeBool(forKey: "UITextViewUsesStandardTextScaling")
    }

    /// Writes the text and the look, then the values that differ from their defaults.
    @nonobjc func encodeTextView(to coder: NSCoder) {
        if textView.storage.length > 0 {
            coder.encode(textView.storage.string, forKey: "UIText")
            coder.encode(NSAttributedString(attributedString: textView.storage), forKey: "UIAttributedText")
        }
        coder.encodeFlag(textView.allowsEditingTextAttributes, forKey: "UIAllowsEditingTextAttributes")
        coder.encodeIfPresent(textView.font, forKey: "UIFont")
        coder.encode(textView.textColor ?? LabelValues.defaultColor, forKey: "UITextColor")
        coder.encode(textView.alignment.viewArchiveNumber, forKey: "UITextAlignment")
        if !textView.editable { coder.encode(false, forKey: "UIEditable") }
        if !dataDetectorTypes.isEmpty { coder.encode(Int(dataDetectorTypes.rawValue), forKey: "UIDataDetectorTypes") }
        if !textView.selectable { coder.encode(false, forKey: "UISelectable") }
        input.traits.encode(to: coder, defaults: InputTraitValues())
        input.traits.encodeNewer(to: coder, of: .view)
        if extras.writingToolsBehavior != .default { coder.encode(extras.writingToolsBehavior.rawValue, forKey: "UIWritingToolsBehavior") }
        if extras.writingToolsResults != [] { coder.encode(Int(extras.writingToolsResults.rawValue), forKey: "UIAllowedWritingToolsResultOptions") }
        coder.encodeFlag(textView.standardScaling, forKey: "UITextViewUsesStandardTextScaling")
        // QUIRK: the number pad popover flag is written, always set; observed by archiving text views on Mac
        // Catalyst 27.0, pinned by runTextArchivingTests.
        coder.encode(true, forKey: "UITextAllowsNumberPadPopover")
    }
}
