import Foundation
import UIKit

// Paragraph styles, font descriptors and metrics, labels, text positions,
// the string tokenizer and the spell checker. Expected values were recorded
// by running the same calls against the system's UIKit on Mac Catalyst
// (Darwin 27.0), except where a comment says otherwise.

private let attributeName = UIFontDescriptor.AttributeName(rawValue: "NSFontNameAttribute")
private let attributeSize = UIFontDescriptor.AttributeName(rawValue: "NSFontSizeAttribute")
private let attributeUsage = UIFontDescriptor.AttributeName(rawValue: "NSCTFontUIUsageAttribute")
private let body = UIFont.TextStyle(rawValue: "UICTFontTextStyleBody")
private let headline = UIFont.TextStyle(rawValue: "UICTFontTextStyleHeadline")

// MARK: - A text input for the tokenizer

private final class Offset: UITextPosition {
    let value: Int
    init(_ value: Int) { self.value = value }
}

private final class Span: UITextRange {
    let from: Int, to: Int
    init(_ a: Int, _ b: Int) { from = min(a, b); to = max(a, b) }
    override var isEmpty: Bool { from == to }
    override var start: UITextPosition { Offset(from) }
    override var end: UITextPosition { Offset(to) }
}

/// A text input over a string, with just enough to tokenize it.
private final class Document: UIResponder, UITextInput {
    var string: NSString
    init(_ text: String) { string = text as NSString }

    var hasText: Bool { string.length > 0 }
    func insertText(_ text: String) {}
    func deleteBackward() {}
    func text(in range: UITextRange) -> String? {
        guard let span = range as? Span else { return nil }
        return string.substring(with: NSRange(location: span.from, length: span.to - span.from))
    }
    func replace(_ range: UITextRange, withText text: String) {}
    var selectedTextRange: UITextRange?
    var markedTextRange: UITextRange? { nil }
    var markedTextStyle: [NSAttributedString.Key: Any]?
    func setMarkedText(_ markedText: String?, selectedRange: NSRange) {}
    func unmarkText() {}
    var beginningOfDocument: UITextPosition { Offset(0) }
    var endOfDocument: UITextPosition { Offset(string.length) }
    func textRange(from fromPosition: UITextPosition, to toPosition: UITextPosition) -> UITextRange? {
        Span((fromPosition as! Offset).value, (toPosition as! Offset).value)
    }
    func position(from position: UITextPosition, offset: Int) -> UITextPosition? {
        let value = (position as! Offset).value + offset
        return value >= 0 && value <= string.length ? Offset(value) : nil
    }
    func position(from position: UITextPosition, in direction: UITextLayoutDirection, offset: Int) -> UITextPosition? { nil }
    func compare(_ position: UITextPosition, to other: UITextPosition) -> ComparisonResult {
        let a = (position as! Offset).value, b = (other as! Offset).value
        return a < b ? .orderedAscending : a > b ? .orderedDescending : .orderedSame
    }
    func offset(from: UITextPosition, to toPosition: UITextPosition) -> Int { (toPosition as! Offset).value - (from as! Offset).value }
    weak var inputDelegate: UITextInputDelegate?
    lazy var tokenizer: UITextInputTokenizer = UITextInputStringTokenizer(textInput: self)
    func position(within range: UITextRange, farthestIn direction: UITextLayoutDirection) -> UITextPosition? { nil }
    func characterRange(byExtending position: UITextPosition, in direction: UITextLayoutDirection) -> UITextRange? { nil }
    func baseWritingDirection(for position: UITextPosition, in direction: UITextStorageDirection) -> NSWritingDirection { .natural }
    func setBaseWritingDirection(_ writingDirection: NSWritingDirection, for range: UITextRange) {}
    func firstRect(for range: UITextRange) -> CGRect { .null }
    func caretRect(for position: UITextPosition) -> CGRect { .null }
    func selectionRects(for range: UITextRange) -> [UITextSelectionRect] { [] }
    func closestPosition(to point: CGPoint) -> UITextPosition? { nil }
    func closestPosition(to point: CGPoint, within range: UITextRange) -> UITextPosition? { nil }
    func characterRange(at point: CGPoint) -> UITextRange? { nil }
}

private func at(_ position: UITextPosition?) -> Int? { (position as? Offset)?.value }

private func runParagraphTests() {
    let style = NSParagraphStyle.default
    check(style.alignment == .natural && style.baseWritingDirection == .natural, "a default paragraph is aligned naturally")
    check(style.tabStops.count == 12 && style.tabStops.map(\.location) == (1...12).map { CGFloat($0 * 28) }, "twelve stops 28 points apart")
    check(style.tabStops.allSatisfy { $0.alignment == .left }, "the default stops are left stops")
    check(style.defaultTabInterval == 0 && style.lineBreakStrategy == [], "no default interval or strategy")
    check(style.allowsDefaultTighteningForTruncation, "tightening is allowed by default")
    check(style.isEqual(NSMutableParagraphStyle()), "a new mutable style equals the default")
    let mutable = NSMutableParagraphStyle()
    mutable.addTabStop(NSTextTab(textAlignment: .right, location: 50, options: [:]))
    check(mutable.tabStops.count == 13 && mutable.tabStops[1].location == 50 && mutable.tabStops[1].alignment == .right, "an added stop is sorted in")
    check(NSTextTab(textAlignment: .center, location: 10, options: [:]).isEqual(NSTextTab(textAlignment: .center, location: 10, options: [:])),
          "equal stops are equal")
    let emptied = NSMutableParagraphStyle()
    emptied.tabStops = []
    check(emptied.tabStops.isEmpty, "stops can be cleared")
    let copy = mutable.copy() as! NSParagraphStyle
    check(copy.isEqual(mutable) && !copy.isEqual(style), "a copy keeps the stops")
}

private func runFontTests() {
    let system = UIFont.systemFont(ofSize: 17)
    check(system.fontDescriptor.fontAttributes[attributeUsage] as? String == "CTFontRegularUsage", "the system font's usage")
    check(system.fontDescriptor.fontAttributes[attributeSize] as? NSNumber == 17, "the system font's size")
    check(UIFont.boldSystemFont(ofSize: 12).fontDescriptor.fontAttributes[attributeUsage] as? String == "CTFontEmphasizedUsage", "the bold usage")
    check(UIFont.systemFont(ofSize: 12, weight: .light).fontDescriptor.fontAttributes[attributeUsage] as? String == "CTFontLightUsage",
          "the light usage")

    // QUIRK pinned here: Mac Catalyst keeps the large content size whatever the trait collection says.
    check(UIFont.preferredFont(forTextStyle: body).pointSize == 17, "the body style is 17 points")
    check(UIFont.preferredFont(forTextStyle: headline).pointSize == 17, "the headline style is 17 points")
    let preferred = UIFontDescriptor.preferredFontDescriptor(withTextStyle: body).fontAttributes
    check(preferred[attributeName] as? String == ".AppleSystemUIFaceBody", "the body descriptor's face")
    check(preferred[attributeUsage] as? String == "UICTFontTextStyleBody", "the body descriptor's usage")
    check(preferred[attributeSize] as? NSNumber == 17, "the body descriptor's size")

    check(UIFontDescriptor().fontAttributes.isEmpty, "an empty descriptor has no attributes")
    let unknown = UIFont(descriptor: UIFontDescriptor(fontAttributes: [attributeName: "NoSuchFont-Anywhere"]), size: 0)
    check(unknown.fontName == "Helvetica" && unknown.pointSize == 12, "an unknown name with no size is 12-point Helvetica")
    let helvetica = UIFontDescriptor(fontAttributes: [attributeName: "Helvetica", attributeSize: 20])
    check(helvetica.withSymbolicTraits(.traitItalic)?.postscriptName == "Helvetica-Oblique", "Helvetica's italic form")
    check(helvetica.withDesign(UIFontDescriptor.SystemDesign(rawValue: "NSCTFontUIFontDesignMonospaced")) == nil, "a named font has no designs")
    check(helvetica.withFamily("Courier").fontAttributes[attributeName] == nil, "a family replaces the name")
    check(UIFont(descriptor: helvetica, size: 0).pointSize == 20, "the descriptor's size is used when none is given")

    let metrics = UIFontMetrics(forTextStyle: body)
    check(metrics.scaledValue(for: 20) == 20, "values keep their size at the large category")
    let twenty = UIFont.systemFont(ofSize: 20)
    check(metrics.scaledFont(for: twenty).pointSize == 20, "fonts keep their size at the large category")
    check(metrics.scaledFont(for: twenty, maximumPointSize: 15).pointSize == 15, "a maximum size clamps")
}

private func runLabelTests() {
    let screen = UIScreen.main
    let oldBounds = screen.bounds, oldScale = screen.scale
    screen._compatConfigure(withBounds: CGRect(x: 0, y: 0, width: 1024, height: 768), scale: 2)
    defer { screen._compatConfigure(withBounds: oldBounds, scale: oldScale) }

    let label = UILabel(frame: .zero)
    check(label.numberOfLines == 1 && label.lineBreakMode == .byTruncatingTail && label.textAlignment == .natural, "a label's line defaults")
    check(label.font.pointSize == 17 && label.text == nil && label.attributedText == nil, "a label starts with no text and a 17-point font")
    check(!label.isUserInteractionEnabled && label.isEnabled && !label.isHighlighted, "a label takes no touches")
    check(label.shadowOffset == CGSize(width: 0, height: -1) && label.minimumScaleFactor == 0 && label.allowsDefaultTighteningForTruncation,
          "a label's shrinking and shadow defaults")
    check(label.intrinsicContentSize == .zero && label.sizeThatFits(CGSize(width: 50, height: 50)) == .zero, "an empty label has no size")

    label.text = ""
    check(label.text == "" && label.attributedText?.length == 0, "empty text is kept")

    label.font = UIFont(name: "Helvetica", size: 12)
    label.text = "Hello world, this is a long label"
    check(label.intrinsicContentSize == CGSize(width: 161.5, height: 14), "one line's size, rounded to the pixel")
    check(label.sizeThatFits(CGSize(width: 60, height: 100)) == CGSize(width: 161.5, height: 14), "one line ignores the width offered")
    let attributes = label.attributedText!.attributes(at: 0, effectiveRange: nil)
    check((attributes[.font] as? UIFont)?.fontName == "Helvetica", "the attributed text carries the label's font")
    check((attributes[.paragraphStyle] as? NSParagraphStyle)?.alignment == .natural, "and a paragraph style with its alignment")

    check(label.textRect(forBounds: CGRect(x: 5, y: 7, width: 500, height: 200), limitedToNumberOfLines: 1) == CGRect(x: 5, y: 7, width: 161.5, height: 14),
          "one line in a wide rectangle")

    // Wrapping at a width is left out: the system squeezes lines a little to fit them, which is not written yet.
    label.text = "Alpha\nBeta\nGamma"
    label.numberOfLines = 0
    check(label.sizeThatFits(CGSize(width: 500, height: 100)) == CGSize(width: 43, height: 42), "every paragraph")
    check(label.sizeThatFits(.zero) == CGSize(width: 43, height: 42) && label.intrinsicContentSize == CGSize(width: 43, height: 42),
          "with no width offered")
    check(label.textRect(forBounds: CGRect(x: 5, y: 7, width: 300, height: 200), limitedToNumberOfLines: 0) == CGRect(x: 5, y: 7, width: 43, height: 42),
          "any number of lines in a rectangle")
    check(label.textRect(forBounds: CGRect(x: 5, y: 7, width: 300, height: 200), limitedToNumberOfLines: 2) == CGRect(x: 5, y: 7, width: 37, height: 28),
          "two lines, the second ending in an ellipsis")
    label.numberOfLines = 2
    check(label.sizeThatFits(CGSize(width: 500, height: 100)) == CGSize(width: 37, height: 28), "at most two lines")

    let big = UIFont.systemFont(ofSize: 30)
    label.attributedText = NSAttributedString(string: "Abc", attributes: [.font: big])
    check(label.text == "Abc" && label.font.pointSize == 30, "attributed text gives the label its font")
    label.font = UIFont(name: "Helvetica", size: 12)
    check((label.attributedText?.attribute(.font, at: 0, effectiveRange: nil) as? UIFont)?.pointSize == 12, "a font set later wins")
    label.textColor = nil
    label.font = nil
    check(label.textColor != nil && label.font.pointSize == 17, "nil resets the color and the font")
}

private func runTextInputTests() {
    let bare = UITextRange()
    check(!bare.isEmpty, "a bare range is not empty")
    let rect = UITextSelectionRect()
    check(rect.rect.isNull && rect.writingDirection == .leftToRight && !rect.containsStart && !rect.containsEnd && !rect.isVertical,
          "a bare selection rectangle")
    check(rect.transform == .identity, "with the identity transform")

    let document = Document("Hello, world. Second sentence here!\nNew para  two words.")
    let tokenizer = document.tokenizer
    let forward = UITextDirection(rawValue: UITextStorageDirection.forward.rawValue)
    let backward = UITextDirection(rawValue: UITextStorageDirection.backward.rawValue)
    check(at(tokenizer.position(from: Offset(2), toBoundary: .word, inDirection: forward)) == 5, "inside a word, forward goes to its end")
    check(at(tokenizer.position(from: Offset(5), toBoundary: .word, inDirection: forward)) == 7, "between words, to the next word's start")
    check(at(tokenizer.position(from: Offset(2), toBoundary: .word, inDirection: backward)) == 0, "backward goes to the word's start")
    check(tokenizer.isPosition(Offset(5), atBoundary: .word, inDirection: forward), "a word ends at 5")
    check(tokenizer.isPosition(Offset(7), atBoundary: .word, inDirection: backward), "a word starts at 7")
    check(tokenizer.isPosition(Offset(3), withinTextUnit: .word, inDirection: forward), "3 is inside a word")
    let sentence = tokenizer.rangeEnclosingPosition(Offset(16), with: .sentence, inDirection: forward) as? Span
    check(sentence?.from == 14 && sentence?.to == 36, "the second sentence")
    let paragraph = tokenizer.rangeEnclosingPosition(Offset(40), with: .paragraph, inDirection: forward) as? Span
    check(paragraph?.from == 36 && paragraph?.to == 56, "the second paragraph")
    check(tokenizer.position(from: Offset(3), toBoundary: .document, inDirection: forward) == nil, "a document step goes nowhere")
    check(!tokenizer.isPosition(Offset(5), atBoundary: .document, inDirection: backward), "the middle is not at a document boundary")
    check(at(tokenizer.position(from: Offset(3), toBoundary: .character, inDirection: forward)) == 4, "a character step")
    check(!tokenizer.isPosition(Offset(3), atBoundary: .character, inDirection: forward), "no position is at a character boundary")
}

private func runCheckerTests() {
    guard !UITextChecker.availableLanguages.isEmpty else { return }
    let checker = UITextChecker()
    let text = "Thsi is a tset of teh checker"
    let all = NSRange(location: 0, length: (text as NSString).length)
    let first = checker.rangeOfMisspelledWord(in: text, range: all, startingAt: 0, wrap: false, language: "en_US")
    check(first == NSRange(location: 0, length: 4), "the first misspelled word")
    check(checker.rangeOfMisspelledWord(in: text, range: all, startingAt: 1, wrap: false, language: "en_US") == NSRange(location: 10, length: 4),
          "starting inside a word skips it")
    check(checker.rangeOfMisspelledWord(in: text, range: all, startingAt: 20, wrap: false, language: "en_US").location == NSNotFound, "nothing after the last")
    check(checker.rangeOfMisspelledWord(in: text, range: all, startingAt: 20, wrap: true, language: "en_US") == first, "wrapping finds the first")
    check(checker.rangeOfMisspelledWord(in: text, range: all, startingAt: 0, wrap: false, language: "xx_XX").location == NSNotFound,
          "an unknown language finds nothing")
    check(checker.guesses(forWordRange: NSRange(location: 10, length: 4), in: text, language: "en_US")?.contains("test") == true, "a guess")
    check(checker.ignoredWords == nil, "no words are ignored at first")
    checker.ignoreWord("Thsi")
    check(checker.ignoredWords == ["Thsi"], "an ignored word is listed")
    check(checker.rangeOfMisspelledWord(in: text, range: all, startingAt: 0, wrap: false, language: "en_US") == NSRange(location: 10, length: 4),
          "an ignored word is skipped")
    UITextChecker.learnWord("tset")
    check(UITextChecker.hasLearnedWord("tset"), "a learned word")
    UITextChecker.unlearnWord("tset")
    check(!UITextChecker.hasLearnedWord("tset"), "an unlearned word")
}

func runTextTests() {
    runParagraphTests()
    runFontTests()
    runLabelTests()
    runTextInputTests()
    runCheckerTests()
}
