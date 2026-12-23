import Foundation
import UIKitPrivate

// UISearchTextField keeps each token as one object replacement character at
// the start of the field's text, carrying the token as an attribute; the
// text the field reports leaves those characters out. Tokens are not drawn
// as chips.

extension NSAttributedString.Key {
    /// The attribute that carries a search token on its character.
    static let compatSearchToken = NSAttributedString.Key("UIKitCompatSearchToken")
}

@objc @implementation
extension UISearchTextField {
    @nonobjc final var tokenColor: UIColor?
    @nonobjc final var deletesTokens = true
    @nonobjc final var copiesTokens = true
    @nonobjc final var suggestions: [any UISearchSuggestion]? = []

    /// QUIRK: a search field starts with a rounded border, a magnifying glass on the left, and a clear button while
    /// editing; observed on Mac Catalyst 27.0, pinned by TextInputTests.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        borderStyle = .roundedRect
        clearButtonMode = .whileEditing
        leftView = UIImageView(image: UIImage(systemName: "magnifyingglass"))
        leftViewMode = .always
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(frame: .zero)
    }

    // MARK: Text without the tokens

    /// The typed text, after the tokens.
    @objc public override var text: String? {
        get { textualContent.string }
        set { setTextualContent(NSAttributedString(string: newValue ?? "", attributes: plainAttributes())) }
    }

    /// The typed text with its attributes, after the tokens.
    @objc public override var attributedText: NSAttributedString? {
        get { textualContent }
        set { setTextualContent(newValue ?? NSAttributedString()) }
    }

    // MARK: Tokens

    @objc var tokens: [UISearchToken] {
        get { tokenList }
        set {
            let content = NSMutableAttributedString(attributedString: textualContent)
            content.insert(Self.tokenCharacters(newValue), at: 0)
            replaceContent(content)
        }
    }

    @objc(insertToken:atIndex:) func insertToken(_ token: UISearchToken, at tokenIndex: Int) {
        let content = NSMutableAttributedString(attributedString: field.content)
        content.insert(Self.tokenCharacters([token]), at: layout.offset(ofToken: tokenIndex))
        replaceContent(content)
    }

    @objc(removeTokenAtIndex:) func removeToken(at tokenIndex: Int) {
        guard tokenIndex >= 0, tokenIndex < layout.tokenCount else { return }
        let content = NSMutableAttributedString(attributedString: field.content)
        content.deleteCharacters(in: NSRange(location: tokenIndex, length: 1))
        replaceContent(content)
    }

    @objc(positionOfTokenAtIndex:) func positionOfToken(at tokenIndex: Int) -> UITextPosition {
        TextOffsetPosition(layout.offset(ofToken: tokenIndex))
    }

    @objc(tokensInRange:) func tokens(in textRange: UITextRange) -> [UISearchToken] {
        guard let span = input.span(textRange) else { return [] }
        return Array(tokenList[layout.tokens(in: span)])
    }

    @objc var textualRange: UITextRange { TextSpanRange(layout.textualSpan) }

    /// QUIRK: the token goes in at the index among the tokens, and only the text part of the range is removed;
    /// observed on Mac Catalyst 27.0, pinned by TextInputTests.
    @objc(replaceTextualPortionOfRange:withToken:atIndex:) func replaceTextualPortion(of textRange: UITextRange, with token: UISearchToken, at tokenIndex: UInt) {
        guard let span = input.span(textRange) else { return }
        let textual = layout.textualPart(of: span)
        let content = NSMutableAttributedString(attributedString: field.content)
        content.deleteCharacters(in: NSRange(location: textual.location, length: textual.length))
        content.insert(Self.tokenCharacters([token]), at: layout.offset(ofToken: Int(clamping: tokenIndex)))
        replaceContent(content)
    }

    @objc var tokenBackgroundColor: UIColor! {
        get { tokenColor ?? UIColor.systemGray }
        set { tokenColor = newValue; setNeedsDisplay() }
    }

    @objc var allowsDeletingTokens: Bool {
        get { deletesTokens }
        set { deletesTokens = newValue }
    }

    @objc var allowsCopyingTokens: Bool {
        get { copiesTokens }
        set { copiesTokens = newValue }
    }

    @objc var searchSuggestions: [any UISearchSuggestion]? {
        get { suggestions }
        set { suggestions = newValue }
    }

    /// Deletes backward, except over a token when tokens may not be deleted.
    @objc public override func deleteBackward() {
        let selection = input.editing.selection
        let reachesToken = selection.length == 0 ? selection.location > 0 && selection.location <= layout.tokenCount
                                                 : selection.location < layout.tokenCount
        if reachesToken && !deletesTokens { return }
        super.deleteBackward()
    }

    // MARK: Helpers

    @nonobjc final var layout: SearchTokenText {
        var count = 0
        let string = field.content.string as NSString
        while count < string.length, field.content.attribute(.compatSearchToken, at: count, effectiveRange: nil) != nil { count += 1 }
        return SearchTokenText(tokenCount: count, length: string.length)
    }

    @nonobjc final var tokenList: [UISearchToken] {
        (0..<layout.tokenCount).compactMap { field.content.attribute(.compatSearchToken, at: $0, effectiveRange: nil) as? UISearchToken }
    }

    @nonobjc final var textualContent: NSAttributedString {
        let span = layout.textualSpan
        return field.content.attributedSubstring(from: NSRange(location: span.location, length: span.length))
    }

    @nonobjc final func setTextualContent(_ text: NSAttributedString) {
        let content = NSMutableAttributedString(attributedString: text)
        content.insert(Self.tokenCharacters(tokenList), at: 0)
        replaceContent(content)
    }

    @nonobjc static func tokenCharacters(_ tokens: [UISearchToken]) -> NSAttributedString {
        let result = NSMutableAttributedString()
        for token in tokens {
            result.append(NSAttributedString(string: "\u{FFFC}", attributes: [.compatSearchToken: token]))
        }
        return result
    }
}

@objc @implementation
extension UISearchToken {
    @nonobjc final let icon: UIImage?
    @nonobjc final let text: String
    @nonobjc final var represented: Any?

    @objc(initWithCompatIcon:text:) init(_compatIcon icon: UIImage?, text: String) {
        self.icon = icon
        self.text = text
        super.init()
    }

    @objc var representedObject: Any? {
        get { represented }
        set { represented = newValue }
    }
}

private nonisolated(unsafe) var lookToDictateKey: UInt8 = 0

@objc(UISearchBarTextField) @implementation
extension UISearchBar {
    /// QUIRK: the bar's text and placeholder are the field's; observed on Mac Catalyst 27.0, pinned by TextInputTests.
    @objc var searchTextField: UISearchTextField { searchField }

    @objc(isLookToDictateEnabled) final func lookToDictateGetter() -> Bool { lookToDictate }
    @objc(lookToDictateEnabled) var isLookToDictateEnabled: Bool {
        get { lookToDictate }
        set { lookToDictate = newValue }
    }
}
