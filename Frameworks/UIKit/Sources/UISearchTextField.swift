import Foundation
import UIKitPrivate

// UISearchTextField keeps each token as one object replacement character at
// the start of the field's text, carrying the token as an attribute; the
// text the field reports leaves those characters out. SearchTokenChips.swift
// draws the tokens.

extension NSAttributedString.Key {
    /// The attribute that carries a search token on its character.
    static let compatSearchToken = NSAttributedString.Key("UIKitCompatSearchToken")
}

/// How far a search field's parts are moved from their places.
struct SearchFieldOffsets {
    var text = UIOffset(horizontal: 0, vertical: 0)
    var left = UIOffset(horizontal: 0, vertical: 0)
    var right = UIOffset(horizontal: 0, vertical: 0)
    var clear = UIOffset(horizontal: 0, vertical: 0)
}

@objc @implementation
extension UISearchTextField {
    @nonobjc final var tokenColor: UIColor?
    @nonobjc final var deletesTokens = true
    @nonobjc final var copiesTokens = true
    /// How far the field's parts are moved, as a search bar asks.
    @nonobjc final var partOffsets = SearchFieldOffsets()
    @nonobjc final var suggestions: [any UISearchSuggestion]? = []

    /// QUIRK: a search field starts with a rounded border, a magnifying glass on the left, and a clear button while
    /// editing; observed on Mac Catalyst 27.0, pinned by TextInputTests.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        borderStyle = .roundedRect
        clearButtonMode = .whileEditing
        leftView = UIImageView(image: UIImage(systemName: "magnifyingglass"))
        leftViewMode = .always
        // QUIRK: its font is the body text style's, where a text field's is the plain system font of that size; observed on
        // Mac Catalyst 27.0, pinned by runSearchFieldHeightTests.
        font = .preferredFont(forTextStyle: .body)
        adjustsFontForContentSizeCategory = true
    }

    /// As high as its font asks (`TextFieldLayout.searchHeight`), and as wide as it is given.
    /// QUIRK: a search field has no width of its own, whatever it holds; observed on Mac Catalyst 27.0, pinned by
    /// runControlDefaultTests.
    @objc public override var intrinsicContentSize: CGSize {
        // The usual size of a text style is the one at the default text size, so that the field grows with the text
        // a person chooses, as Dynamic Type documents for iOS; on the Mac the styles have one size.
        let font = self.font ?? .systemFont(ofSize: 17), usual: CGFloat?
        if let style = font.record.textStyle {
            usual = UIFont.preferredFont(forTextStyle: UIFont.TextStyle(rawValue: style.rawValue), compatibleWith: UITraitCollection(preferredContentSizeCategory: .large)).lineHeight
        } else {
            usual = LineMetrics.isSystemFont(fontName: font.record.name) ? font.withSize(12).lineHeight : nil
        }
        return CGSize(width: UIView.noIntrinsicMetric,
                      height: TextFieldLayout.searchHeight(lineHeight: Double(font.lineHeight), usualLineHeight: usual.map(Double.init)))
    }

    /// A field read from an archive: a text field's values, then whether tokens may be copied and
    /// deleted and the color behind them. Tokens are not archived.
    /// QUIRK: a flag the archive leaves out reads as false, though a new field allows both; a missing
    /// color keeps the system gray. Observed by decoding search fields from coders with and without each
    /// key on Mac Catalyst 27.0, pinned by runSearchArchivingTests.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        copiesTokens = coder.containsValue(forKey: "UIAllowsCopyingTokens") && coder.decodeBool(forKey: "UIAllowsCopyingTokens")
        deletesTokens = coder.containsValue(forKey: "UIAllowsDeletingTokens") && coder.decodeBool(forKey: "UIAllowsDeletingTokens")
        if coder.containsValue(forKey: "UITokenBackgroundColor") { tokenColor = coder.decoded("UITokenBackgroundColor", as: UIColor.self) }
    }

    /// Writes a text field's values, with one object replacement character in the text for each token,
    /// then the two token flags, and the color behind the tokens when the program set one.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(copiesTokens, forKey: "UIAllowsCopyingTokens")
        coder.encode(deletesTokens, forKey: "UIAllowsDeletingTokens")
        coder.encodeIfPresent(tokenColor, forKey: "UITokenBackgroundColor")
    }

    // MARK: Where the parts go

    /// The text's place, moved as the search bar asks.
    @objc(textRectForBounds:) public override func textRect(forBounds bounds: CGRect) -> CGRect {
        super.textRect(forBounds: bounds).offsetBy(dx: partOffsets.text.horizontal, dy: partOffsets.text.vertical)
    }

    /// The search icon's place, moved as the search bar asks.
    @objc(leftViewRectForBounds:) public override func leftViewRect(forBounds bounds: CGRect) -> CGRect {
        super.leftViewRect(forBounds: bounds).offsetBy(dx: partOffsets.left.horizontal, dy: partOffsets.left.vertical)
    }

    /// The bookmark or results list button's place, moved as the search bar asks.
    @objc(rightViewRectForBounds:) public override func rightViewRect(forBounds bounds: CGRect) -> CGRect {
        super.rightViewRect(forBounds: bounds).offsetBy(dx: partOffsets.right.horizontal, dy: partOffsets.right.vertical)
    }

    /// The clear button's place, moved as the search bar asks.
    @objc(clearButtonRectForBounds:) public override func clearButtonRect(forBounds bounds: CGRect) -> CGRect {
        super.clearButtonRect(forBounds: bounds).offsetBy(dx: partOffsets.clear.horizontal, dy: partOffsets.clear.vertical)
    }

    // MARK: Text without the tokens

    /// The typed text, after the tokens.
    @objc public override var text: String? {
        get { textualContent.string }
        set { setTextualContent(NSAttributedString(string: Self.withoutTokenCharacters(newValue ?? ""), attributes: plainAttributes())) }
    }

    /// The typed text with its attributes, after the tokens.
    @objc public override var attributedText: NSAttributedString? {
        get { textualContent }
        set {
            let given = NSMutableAttributedString(attributedString: newValue ?? NSAttributedString())
            var search = NSRange(location: 0, length: given.length)
            while search.length > 0 {
                let found = (given.string as NSString).range(of: "\u{FFFC}", options: .backwards, range: search)
                guard found.location != NSNotFound else { break }
                given.deleteCharacters(in: found)
                search = NSRange(location: 0, length: found.location)
            }
            setTextualContent(given)
        }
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

    /// A text without object replacement characters.
    /// QUIRK: the characters that stand for tokens are dropped from any text the field is given, so an
    /// archived field, whose text has one for each token, comes back with its typed text and no tokens;
    /// observed by setting and unarchiving such texts on Mac Catalyst 27.0, pinned by runSearchArchivingTests.
    @nonobjc static func withoutTokenCharacters(_ text: String) -> String {
        text.replacingOccurrences(of: "\u{FFFC}", with: "")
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

    /// A token with no icon and no text.
    @objc override init() {
        icon = nil
        text = ""
        super.init()
    }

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

    @objc(lookToDictateEnabled) var isLookToDictateEnabled: Bool {
        @objc(isLookToDictateEnabled) get { lookToDictate }
        set { lookToDictate = newValue }
    }
}
