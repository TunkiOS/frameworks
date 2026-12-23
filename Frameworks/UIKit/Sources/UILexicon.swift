import Foundation

// Lexicons are handed to custom keyboards by
// UIInputViewController.requestSupplementaryLexicon; a bare one, as init
// makes it, is empty.

@objc @implementation
extension UILexiconEntry {
    @nonobjc final var document: String?
    @nonobjc final var input: String?

    @objc(documentText) final var documentString: String? { document }
    @objc(userInput) final var inputString: String? { input }

    /// QUIRK: a copy is a new entry; observed on Mac Catalyst 27.0, pinned by TextInputTests.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = UILexiconEntry()
        copy.document = document
        copy.input = input
        return copy
    }
}

@objc @implementation
extension UILexicon {
    @nonobjc final var lexiconEntries: [UILexiconEntry] = []

    /// QUIRK: a bare lexicon has no entries (an empty array, not nil); observed on Mac Catalyst 27.0, pinned by
    /// TextInputTests.
    @objc var entries: [UILexiconEntry] { lexiconEntries }

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = UILexicon()
        copy.lexiconEntries = lexiconEntries
        return copy
    }
}
