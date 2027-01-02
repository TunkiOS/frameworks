import Foundation
import CoreGraphics
import UIKitPrivate

// The optional members of UITextInput and UITextInputTraits that text fields
// and text views have: the newer traits, attributed text, placeholders and
// what a keyboard or dictation tells a text. What each does was observed on
// Mac Catalyst 27.0 and is pinned by Tests/TextInputOptionTests.swift.
//
// The methods that programs call are in TextInputOptions.m, and hand on to the
// bodies here: Swift sees the protocols' optional members as the classes' own
// once it looks one of them up, and takes a method with the same selector for a
// second one.

/// A placeholder in a field's or a view's text, which knows where its character is.
private final class PlacedTextPlaceholder: UITextPlaceholder {
    var find: (() -> [UITextSelectionRect])?
    /// What stands on the character in a text view. It is the placeholder's only mark in the text, which a program can
    /// copy and archive.
    var attachment: NSTextAttachment?

    init(attachment: NSTextAttachment?) {
        self.attachment = attachment
        super.init()
    }

    override var rects: [UITextSelectionRect] { find?() ?? [] }
}

/// A change that puts a placeholder in a text or takes one out.
enum TextPlaceholderChange {
    case putting(UITextPlaceholder), removing(UITextPlaceholder)
}

/// A field's placeholder and where its character is: a field keeps no attachments.
struct FieldPlaceholder {
    let placeholder: UITextPlaceholder
    var location: Int

    /// Where the character is after a change of the text, or nil when the change took it out.
    func after(replacing span: TextSpan, with length: Int) -> FieldPlaceholder? {
        if span.location > location { return self }
        guard span.end <= location else { return nil }
        return FieldPlaceholder(placeholder: placeholder, location: location + length - span.length)
    }
}

extension UITextField {
    // MARK: Traits

    /// Whether text is predicted in place as it is typed.
    @available(iOS 17.0, *)
    @objc(_compatInlinePredictionType) private var inlinePredictionType: UITextInlinePredictionType {
        get { UITextInlinePredictionType(rawValue: input.traits.inlinePrediction) ?? .default }
        set { input.traits.inlinePrediction = newValue.rawValue }
    }

    /// Whether expressions typed are completed with their results.
    @available(iOS 18.0, *)
    @objc(_compatMathExpressionCompletionType) private var mathExpressionCompletionType: UITextMathExpressionCompletionType {
        get { UITextMathExpressionCompletionType(rawValue: input.traits.mathCompletion) ?? .default }
        set { input.traits.mathCompletion = newValue.rawValue }
    }

    /// Whether grammar is checked.
    @available(iOS 27.0, *)
    @objc(_compatGrammarCheckingType) private var grammarCheckingType: UITextGrammarCheckingType {
        get { UITextGrammarCheckingType(rawValue: input.traits.grammarChecking) ?? .default }
        set { input.traits.grammarChecking = newValue.rawValue }
    }

    /// Whether a number pad may show as a popover on a large screen.
    @available(iOS 26.0, *)
    @objc(_compatAllowsNumberPadPopover) private var allowsNumberPadPopover: Bool {
        get { input.traits.numberPadPopover }
        set { input.traits.numberPadPopover = newValue }
    }

    /// What a suggested password must look like; a copy is kept.
    @objc(_compatPasswordRules) private var passwordRules: UITextInputPasswordRules? {
        get { input.traits.passwordRules }
        set { input.traits.passwordRules = newValue?.copy() as? UITextInputPasswordRules }
    }

    /// The conversation the text is a reply in, which suggested replies would be made from.
    @objc(_compatConversationContext) private var repliedConversation: NSObject? {
        get { extras.conversation }
        set { extras.conversation = newValue }
    }

    // MARK: Attributed text

    /// Whether adaptive image glyphs may be put in the text.
    @available(iOS 18.0, *)
    @objc(_compatSupportsAdaptiveImageGlyph) private var supportsAdaptiveImageGlyph: Bool {
        get { extras.takesImageGlyphs }
        set { extras.takesImageGlyphs = newValue }
    }

    /// The attributed text of a range.
    @objc(_compatAttributedTextInRange:) private func inputAttributedText(in range: UITextRange) -> NSAttributedString {
        guard let span = input.span(range) else { return NSAttributedString() }
        return wholeText.attributedSubstring(from: NSRange(location: span.location, length: span.length))
    }

    /// The attributes of the character after a position, or before it going backward; past the last character those
    /// typed text takes, and none before the first.
    /// QUIRK: only going backward from the end is there nothing to say, and at the start going backward gives the first
    /// character's; observed on Mac Catalyst 27.0, pinned by runTextInputOptionTests.
    @objc(_compatTextStylingAtPosition:inDirection:) private func textStyling(at position: UITextPosition, in direction: UITextStorageDirection) -> [NSAttributedString.Key: Any]? {
        guard let offset = input.offset(position) else { return nil }
        let text = wholeText
        guard text.length > 0 else { return attributesOfNewText }
        if offset == text.length { return direction == .backward ? nil : attributesOfNewText }
        return text.attributes(at: direction == .backward ? max(offset - 1, 0) : offset, effectiveRange: nil)
    }

    /// Puts attributed text in place of the selection, without asking the delegate.
    @objc(_compatInsertAttributedText:) private func insertAttributedText(_ string: NSAttributedString) {
        let text = accepted(string)
        apply(input.editing.insert(text.string), attributed: text)
    }

    /// Puts attributed text in place of a range, without asking the delegate.
    @objc(_compatReplaceRange:withAttributedText:) private func replace(_ range: UITextRange, withAttributedText attributedText: NSAttributedString) {
        guard let span = input.span(range) else { return }
        let text = accepted(attributedText)
        apply(input.editing.replaceRange(span, with: text.string), attributed: text, as: .replacing)
    }

    /// Puts an image glyph in place of a range, where the field takes them.
    /// QUIRK: a field that does not take them ignores it, and the delegate is not asked; observed on Mac Catalyst 27.0, pinned by
    /// runImageGlyphTests.
    @available(iOS 18.0, *)
    @objc(_compatInsertAdaptiveImageGlyph:replacementRange:) private func insert(_ glyph: NSAdaptiveImageGlyph, replacing range: UITextRange) {
        guard extras.takesImageGlyphs, let span = input.span(range) else { return }
        let text = NSAttributedString(adaptiveImageGlyph: glyph, attributes: attributesOfNewText)
        apply(input.editing.replaceRange(span, with: text.string), attributed: text, as: .replacing)
    }

    // MARK: Placeholders

    /// Puts one object replacement character in place of the selection, as wide and as tall as asked in a text view.
    @objc(_compatInsertTextPlaceholderWithSize:) private func insertTextPlaceholder(with size: CGSize) -> UITextPlaceholder {
        let placeholder = PlacedTextPlaceholder(attachment: nil)
        placeholder.find = { [weak self, weak placeholder] in
            guard let self, let placeholder, let span = self.span(of: placeholder) else { return [] }
            return self.selectionRects(for: TextSpanRange(span))
        }
        let text = NSAttributedString(string: "\u{FFFC}", attributes: attributesOfNewText)
        apply(input.editing.insert(text.string), attributed: text, placeholder: .putting(placeholder))
        return placeholder
    }

    /// Takes a placeholder's character away, if it is still there.
    /// QUIRK: an insertion point behind it stays where it is in the text; one before it, or a selection wherever it is,
    /// gives way to an insertion point in the placeholder's place. Observed on Mac Catalyst 27.0, pinned by
    /// runTextInputOptionTests.
    @objc(_compatRemoveTextPlaceholder:) private func remove(_ textPlaceholder: UITextPlaceholder) {
        guard let span = span(of: textPlaceholder) else { return }
        let selection = input.editing.selection
        let change = input.editing.replace(span, with: "")
        if !selection.isEmpty || selection.location < span.end { input.editing.select(TextSpan(location: span.location, length: 0)) }
        apply(change, placeholder: .removing(textPlaceholder))
    }

    @nonobjc private func span(of placeholder: UITextPlaceholder) -> TextSpan? {
        extras.placeholders.first { $0.placeholder === placeholder }.map { TextSpan(location: $0.location, length: 1) }
    }
}

extension UITextField {
    /// The field's text in the fonts it was given.
    @nonobjc private var wholeText: NSAttributedString { field.unshrunk ?? field.content }

    @nonobjc private var attributesOfNewText: [NSAttributedString.Key: Any] { typingAttributes ?? plainAttributes() }

    /// QUIRK: text put in a field looks like the field's own, unless a person may change the attributes; observed on Mac
    /// Catalyst 27.0, pinned by runTextInputOptionTests.
    @nonobjc private func accepted(_ text: NSAttributedString) -> NSAttributedString {
        allowsEditingTextAttributes ? text : NSAttributedString(string: text.string, attributes: attributesOfNewText)
    }

    /// How much of the writing tools the field asks for. They are not available.
    @available(iOS 18.0, *)
    @objc(_compatWritingToolsBehavior) private var writingToolsBehavior: UIWritingToolsBehavior {
        get { extras.writingToolsBehavior }
        set { extras.writingToolsBehavior = newValue }
    }

    /// The kinds of text the writing tools may put in the field.
    @available(iOS 18.0, *)
    @objc(_compatAllowedWritingToolsResultOptions) private var allowedWritingToolsResultOptions: UIWritingToolsResultOptions {
        get { extras.writingToolsResults }
        set { extras.writingToolsResults = newValue }
    }
}

extension UITextView {
    // MARK: Traits

    /// Whether text is predicted in place as it is typed.
    @available(iOS 17.0, *)
    @objc(_compatInlinePredictionType) private var inlinePredictionType: UITextInlinePredictionType {
        get { UITextInlinePredictionType(rawValue: input.traits.inlinePrediction) ?? .default }
        set { input.traits.inlinePrediction = newValue.rawValue }
    }

    /// Whether expressions typed are completed with their results.
    @available(iOS 18.0, *)
    @objc(_compatMathExpressionCompletionType) private var mathExpressionCompletionType: UITextMathExpressionCompletionType {
        get { UITextMathExpressionCompletionType(rawValue: input.traits.mathCompletion) ?? .default }
        set { input.traits.mathCompletion = newValue.rawValue }
    }

    /// Whether grammar is checked.
    @available(iOS 27.0, *)
    @objc(_compatGrammarCheckingType) private var grammarCheckingType: UITextGrammarCheckingType {
        get { UITextGrammarCheckingType(rawValue: input.traits.grammarChecking) ?? .default }
        set { input.traits.grammarChecking = newValue.rawValue }
    }

    /// Whether a number pad may show as a popover on a large screen.
    @available(iOS 26.0, *)
    @objc(_compatAllowsNumberPadPopover) private var allowsNumberPadPopover: Bool {
        get { input.traits.numberPadPopover }
        set { input.traits.numberPadPopover = newValue }
    }

    /// What a suggested password must look like; a copy is kept.
    @objc(_compatPasswordRules) private var passwordRules: UITextInputPasswordRules? {
        get { input.traits.passwordRules }
        set { input.traits.passwordRules = newValue?.copy() as? UITextInputPasswordRules }
    }

    /// The conversation the text is a reply in, which suggested replies would be made from.
    @objc(_compatConversationContext) private var repliedConversation: NSObject? {
        get { extras.conversation }
        set { extras.conversation = newValue }
    }

    // MARK: Attributed text

    /// Whether adaptive image glyphs may be put in the text.
    @available(iOS 18.0, *)
    @objc(_compatSupportsAdaptiveImageGlyph) private var supportsAdaptiveImageGlyph: Bool {
        get { extras.takesImageGlyphs }
        set { extras.takesImageGlyphs = newValue }
    }

    /// The attributed text of a range.
    @objc(_compatAttributedTextInRange:) private func inputAttributedText(in range: UITextRange) -> NSAttributedString {
        guard let span = input.span(range) else { return NSAttributedString() }
        return wholeText.attributedSubstring(from: NSRange(location: span.location, length: span.length))
    }

    /// The attributes of the character after a position, or before it going backward; past the last character those
    /// typed text takes, and none before the first.
    /// QUIRK: only going backward from the end is there nothing to say, and at the start going backward gives the first
    /// character's; observed on Mac Catalyst 27.0, pinned by runTextInputOptionTests.
    @objc(_compatTextStylingAtPosition:inDirection:) private func textStyling(at position: UITextPosition, in direction: UITextStorageDirection) -> [NSAttributedString.Key: Any]? {
        guard let offset = input.offset(position) else { return nil }
        let text = wholeText
        guard text.length > 0 else { return attributesOfNewText }
        if offset == text.length { return direction == .backward ? nil : attributesOfNewText }
        return text.attributes(at: direction == .backward ? max(offset - 1, 0) : offset, effectiveRange: nil)
    }

    /// Puts attributed text in place of the selection, without asking the delegate.
    @objc(_compatInsertAttributedText:) private func insertAttributedText(_ string: NSAttributedString) {
        let text = accepted(string)
        apply(input.editing.insert(text.string), attributed: text)
    }

    /// Puts attributed text in place of a range, without asking the delegate.
    @objc(_compatReplaceRange:withAttributedText:) private func replace(_ range: UITextRange, withAttributedText attributedText: NSAttributedString) {
        guard let span = input.span(range) else { return }
        let text = accepted(attributedText)
        apply(input.editing.replaceRange(span, with: text.string), attributed: text, as: .replacing)
    }

    /// Puts an image glyph in place of a range, where the view takes them.
    /// QUIRK: a view that does not take them ignores it; the delegate is not asked, but told, also while the view is not edited or can't
    /// be. Observed on Mac Catalyst 27.0, pinned by runImageGlyphTests.
    @available(iOS 18.0, *)
    @objc(_compatInsertAdaptiveImageGlyph:replacementRange:) private func insert(_ glyph: NSAdaptiveImageGlyph, replacing range: UITextRange) {
        guard extras.takesImageGlyphs, let span = input.span(range) else { return }
        let text = NSAttributedString(adaptiveImageGlyph: glyph, attributes: attributesOfNewText)
        apply(input.editing.replaceRange(span, with: text.string), attributed: text, as: .replacing)
    }

    // MARK: Placeholders

    /// Puts one object replacement character in place of the selection, as wide and as tall as asked in a text view.
    @objc(_compatInsertTextPlaceholderWithSize:) private func insertTextPlaceholder(with size: CGSize) -> UITextPlaceholder {
        let placeholder = PlacedTextPlaceholder(attachment: nil)
        placeholder.find = { [weak self, weak placeholder] in
            guard let self, let placeholder, let span = self.span(of: placeholder) else { return [] }
            return self.selectionRects(for: TextSpanRange(span))
        }
        let room = NSTextAttachment()
        room.bounds = CGRect(origin: .zero, size: size)
        placeholder.attachment = room
        let text = NSMutableAttributedString(string: "\u{FFFC}", attributes: attributesOfNewText)
        text.addAttribute(TextKeys.attachment, value: room, range: NSRange(location: 0, length: 1))
        apply(input.editing.insert(text.string), attributed: text, placeholder: .putting(placeholder))
        return placeholder
    }

    /// Takes a placeholder's character away, if it is still there.
    /// QUIRK: an insertion point behind it stays where it is in the text; one before it, or a selection wherever it is,
    /// gives way to an insertion point in the placeholder's place. Observed on Mac Catalyst 27.0, pinned by
    /// runTextInputOptionTests.
    @objc(_compatRemoveTextPlaceholder:) private func remove(_ textPlaceholder: UITextPlaceholder) {
        guard let span = span(of: textPlaceholder) else { return }
        let selection = input.editing.selection
        let change = input.editing.replace(span, with: "")
        if !selection.isEmpty || selection.location < span.end { input.editing.select(TextSpan(location: span.location, length: 0)) }
        (textPlaceholder as? PlacedTextPlaceholder)?.attachment = nil
        apply(change, placeholder: .removing(textPlaceholder))
    }

    @nonobjc private func span(of placeholder: UITextPlaceholder) -> TextSpan? {
        guard let attachment = (placeholder as? PlacedTextPlaceholder)?.attachment else { return nil }
        let text = wholeText
        var found: TextSpan?
        text.enumerateAttribute(TextKeys.attachment, in: NSRange(location: 0, length: text.length), options: []) { value, range, stop in
            guard value as AnyObject === attachment else { return }
            found = TextSpan(location: range.location, length: 1)
            stop.pointee = true
        }
        return found
    }
}

extension UITextView {
    @nonobjc private var wholeText: NSAttributedString { textView.storage }

    @nonobjc private var attributesOfNewText: [NSAttributedString.Key: Any] { typingAttributes }

    /// A text view keeps the attributes text put in it has.
    @nonobjc private func accepted(_ text: NSAttributedString) -> NSAttributedString { text }
}
