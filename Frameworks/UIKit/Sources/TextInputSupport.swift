import Foundation
import CoreGraphics
import CoreText
import UIKitPrivate

// What text fields and text views share as text inputs: positions that are
// offsets in UTF-16 units from the start of the text, ranges of them, the
// rectangles of a selection, and the editing model from UIKitPrivate with
// the values UITextInput and UITextInputTraits keep. Each view keeps its own
// attributed text, and applies to it every change the editing model reports.

/// A place in an editable text: a number of UTF-16 units from its start.
final class TextOffsetPosition: UITextPosition {
    let offset: Int

    init(_ offset: Int) {
        self.offset = offset
        super.init()
    }

    override func isEqual(_ object: Any?) -> Bool { (object as? TextOffsetPosition)?.offset == offset }
    override var hash: Int { offset }
}

/// A run of an editable text between two offsets.
final class TextSpanRange: UITextRange {
    let span: TextSpan

    init(_ span: TextSpan) {
        self.span = span
        super.init()
    }

    override var start: UITextPosition { TextOffsetPosition(span.location) }
    override var end: UITextPosition { TextOffsetPosition(span.end) }
    override var isEmpty: Bool { span.isEmpty }
    override func isEqual(_ object: Any?) -> Bool { (object as? TextSpanRange)?.span == span }
    override var hash: Int { span.location &* 31 &+ span.length }
}

/// One rectangle of a selection.
final class TextSelectionBox: UITextSelectionRect {
    let box: CGRect
    let holdsStart: Bool
    let holdsEnd: Bool
    let direction: NSWritingDirection

    init(_ box: CGRect, holdsStart: Bool, holdsEnd: Bool, direction: NSWritingDirection = .leftToRight) {
        self.box = box
        self.direction = direction
        self.holdsStart = holdsStart
        self.holdsEnd = holdsEnd
        super.init()
    }

    override var rect: CGRect { box }
    override var writingDirection: NSWritingDirection { direction }
    override var containsStart: Bool { holdsStart }
    override var containsEnd: Bool { holdsEnd }
    override var isVertical: Bool { false }
}

/// The input traits a text field or view keeps.
struct InputTraitValues {
    var autocapitalization = UITextAutocapitalizationType.sentences
    var autocorrection = UITextAutocorrectionType.default
    var spellChecking = UITextSpellCheckingType.default
    var smartQuotes = UITextSmartQuotesType.default
    var smartDashes = UITextSmartDashesType.default
    var smartInsertDelete = UITextSmartInsertDeleteType.default
    var keyboard = UIKeyboardType.default
    var appearance = UIKeyboardAppearance.default
    var returnKey = UIReturnKeyType.default
    var enablesReturnKeyAutomatically = false
    var secure = false
    var contentType: UITextContentType?
    /// The numbers of the types newer than the system the module is built for: 0 leaves the choice to the system, 1 is no.
    var inlinePrediction = 0
    var mathCompletion = 0
    var grammarChecking = 0
    var numberPadPopover = true
    var passwordRules: UITextInputPasswordRules?

    /// Hides or shows the text. Hiding it turns off what would read or change the text as it is typed.
    /// QUIRK: once a text turns secure it capitalizes nothing and corrects, checks and rewrites nothing, whatever was
    /// set before, completes and predicts nothing, and keeps the number pad a keyboard; those traits can be set again afterwards, setting the flag a second time leaves them alone, and a
    /// text that is secure no longer keeps them as they are. The keyboard, the Return key and the content type stay.
    /// Observed by reading the traits of text fields, text views and search bars on Mac Catalyst 27.0, pinned by
    /// runSecureEntryTraitTests.
    mutating func setSecure(_ value: Bool) {
        defer { secure = value }
        guard value, !secure else { return }
        autocapitalization = .none
        autocorrection = .no
        spellChecking = .no
        smartQuotes = .no
        smartDashes = .no
        smartInsertDelete = .no
        inlinePrediction = 1
        mathCompletion = 1
        grammarChecking = 1
        numberPadPopover = false
    }
}

/// The text input state of a text field or view.
final class TextInputValues {
    var editing = TextEditingState()
    var markedTextStyle: [NSAttributedString.Key: Any]?
    weak var inputDelegate: (any UITextInputDelegate)?
    var tokenizer: UITextInputStringTokenizer?
    var traits = InputTraitValues()

    /// The offset of a position of this kind, cut to the text.
    func offset(_ position: UITextPosition) -> Int? {
        guard let position = position as? TextOffsetPosition else { return nil }
        return min(max(position.offset, 0), editing.length)
    }

    /// The span of a range of this kind, cut to the text.
    func span(_ range: UITextRange) -> TextSpan? {
        guard let range = range as? TextSpanRange else { return nil }
        return editing.clamp(range.span)
    }

    /// A range between two positions, in either order.
    func range(from: UITextPosition, to: UITextPosition) -> UITextRange? {
        guard let a = offset(from), let b = offset(to) else { return nil }
        return TextSpanRange(TextSpan(from: min(a, b), to: max(a, b)))
    }

    /// The position an offset away, or nil when it is outside the text.
    func position(_ position: UITextPosition, offsetBy delta: Int) -> UITextPosition? {
        guard let start = offset(position), let moved = editing.position(start, offsetBy: delta) else { return nil }
        return TextOffsetPosition(moved)
    }

    /// The position a number of characters away in a direction; up and down count as left and right on one line.
    func position(_ position: UITextPosition, in direction: UITextLayoutDirection, offset delta: Int) -> UITextPosition? {
        switch direction {
        case .left, .up: return self.position(position, offsetBy: -delta)
        default: return self.position(position, offsetBy: delta)
        }
    }

    /// The order of two positions.
    func compare(_ a: UITextPosition, _ b: UITextPosition) -> ComparisonResult {
        let x = offset(a) ?? 0, y = offset(b) ?? 0
        return x < y ? .orderedAscending : x > y ? .orderedDescending : .orderedSame
    }

    /// The end of a range in a direction: its start toward the left or up, its end otherwise.
    func farthest(in range: UITextRange, direction: UITextLayoutDirection) -> UITextPosition? {
        guard let span = span(range) else { return nil }
        switch direction {
        case .left, .up: return TextOffsetPosition(span.location)
        default: return TextOffsetPosition(span.end)
        }
    }

    /// The composed character next to a position in a direction.
    func characterRange(extending position: UITextPosition, direction: UITextLayoutDirection) -> UITextRange? {
        guard let at = offset(position) else { return nil }
        let forward = direction == .right || direction == .down
        return editing.characterSpan(extending: at, forward: forward).map(TextSpanRange.init)
    }

    /// The tokenizer, made the first time it is asked for.
    func tokenizer(for input: UIResponder & UITextInput) -> UITextInputStringTokenizer {
        if let tokenizer { return tokenizer }
        let made = UITextInputStringTokenizer(textInput: input)
        tokenizer = made
        return made
    }
}

/// One line of attributed text measured by Core Text, for the single line of a text field.
struct SingleLineText {
    let line: CTLine
    let width: CGFloat
    let ascent: CGFloat
    let descent: CGFloat
    let leading: CGFloat

    init(_ text: NSAttributedString) {
        line = CTLineCreateWithAttributedString(textKitPrepared(text) as CFAttributedString)
        var a: CGFloat = 0, d: CGFloat = 0, l: CGFloat = 0
        width = CGFloat(CTLineGetTypographicBounds(line, &a, &d, &l))
        ascent = a
        descent = d
        leading = l
    }

    /// The distance from the line's start to the edge before a UTF-16 offset.
    func x(at offset: Int) -> CGFloat { CTLineGetOffsetForStringIndex(line, offset, nil) }

    /// The UTF-16 offset of the edge between characters nearest a distance from the line's start.
    func offset(at x: CGFloat) -> Int { max(CTLineGetStringIndexForPosition(line, CGPoint(x: x, y: 0)), 0) }
}
