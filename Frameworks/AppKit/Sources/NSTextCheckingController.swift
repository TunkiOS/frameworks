#if os(macOS)
import Foundation

// The checking controller of a text client. Nothing in a client's text is
// annotated here, so the checking commands change nothing; the controller
// keeps its client, unretained, and the tag of its spelling document.

@objc @implementation
extension NSTextCheckingController {
    private weak var heldClient: (any NSTextCheckingClient)?
    private var documentTag = 0

    /// A controller for the client.
    @objc(initWithClient:) init(client: any NSTextCheckingClient) {
        heldClient = client
        super.init()
    }

    /// The client.
    @objc var client: any NSTextCheckingClient { heldClient! }

    /// Closes the spelling document, if one was made.
    @objc func invalidate() {
        if documentTag != 0 { NSSpellChecker.shared.closeSpellDocument(withTag: documentTag) }
    }

    /// Nothing is checked again here.
    @objc(didChangeTextInRange:) func didChangeText(in range: NSRange) {}
    /// Nothing is checked again here.
    @objc(insertedTextInRange:) func insertedText(in range: NSRange) {}
    /// Nothing changes here.
    @objc func didChangeSelectedRange() {}
    /// Nothing is checked here.
    @objc(considerTextCheckingForRange:) func considerTextChecking(for range: NSRange) {}
    /// Nothing is annotated here.
    @objc(checkTextInRange:types:options:) func checkText(in range: NSRange, types checkingTypes: NSTextCheckingTypes, options: [NSSpellChecker.OptionKey: Any] = [:]) {}
    /// Nothing is annotated here.
    @objc(checkTextInSelection:) func checkTextInSelection(_ sender: Any?) {}
    /// Nothing is annotated here.
    @objc(checkTextInDocument:) func checkTextInDocument(_ sender: Any?) {}
    /// There is no substitutions panel to show.
    @objc(orderFrontSubstitutionsPanel:) func orderFrontSubstitutionsPanel(_ sender: Any?) {}
    /// No misspelled word is found.
    @objc(checkSpelling:) func checkSpelling(_ sender: Any?) {}
    /// There is no spelling panel to show.
    @objc(showGuessPanel:) func showGuessPanel(_ sender: Any?) {}
    /// There is no panel choice to take.
    @objc(changeSpelling:) func changeSpelling(_ sender: Any?) {}
    /// There is no misspelled word to ignore.
    @objc(ignoreSpelling:) func ignoreSpelling(_ sender: Any?) {}
    /// There are no candidates.
    @objc func updateCandidates() {}
    /// None.
    @objc func validAnnotations() -> [NSAttributedString.Key] { [] }
    /// No suggestions, so no menu.
    @objc(menuAtIndex:clickedOnSelection:effectiveRange:) func menu(at location: UInt, clickedOnSelection: Bool, effectiveRange: NSRangePointer) -> NSMenu? { nil }

    /// The document tag, made the first time it is asked for.
    @objc var spellCheckerDocumentTag: Int {
        get {
            if documentTag == 0 { documentTag = NSSpellChecker.uniqueSpellDocumentTag() }
            return documentTag
        }
        set { documentTag = newValue }
    }
}
#endif
