import Foundation
import UIKitPrivate

// The string tokenizer reads the whole text of its text input and finds
// units with UIKitPrivate's TextBoundaries. Positions are turned into
// offsets from the beginning of the document and back through the text
// input's own methods, so any kind of position works.

/// The tokenizer's text input, in an object of its own.
final class TokenizerValues {
    weak var input: (UIResponder & UITextInput)?
}

@objc @implementation
extension UITextInputStringTokenizer {
    @nonobjc private let tokenizer = TokenizerValues()

    @objc(initWithTextInput:) init(textInput: UIResponder & UITextInput) {
        super.init()
        tokenizer.input = textInput
    }

    /// A tokenizer of no text, which finds nothing.
    @objc override init() {
        super.init()
    }

    @objc(rangeEnclosingPosition:withGranularity:inDirection:)
    func rangeEnclosingPosition(_ position: UITextPosition, with granularity: UITextGranularity, inDirection direction: UITextDirection) -> UITextRange? {
        guard let (input, boundaries, offset) = context(position), let kind = TextGranularity(rawValue: granularity.rawValue),
              let unit = boundaries.rangeEnclosing(offset, granularity: kind, forward: isForward(direction)),
              let start = input.position(from: input.beginningOfDocument, offset: unit.start),
              let end = input.position(from: input.beginningOfDocument, offset: unit.end) else { return nil }
        return input.textRange(from: start, to: end)
    }

    @objc(isPosition:atBoundary:inDirection:)
    func isPosition(_ position: UITextPosition, atBoundary granularity: UITextGranularity, inDirection direction: UITextDirection) -> Bool {
        guard let (_, boundaries, offset) = context(position), let kind = TextGranularity(rawValue: granularity.rawValue) else { return false }
        return boundaries.isPosition(offset, atBoundary: kind, forward: isForward(direction))
    }

    @objc(positionFromPosition:toBoundary:inDirection:)
    func position(from position: UITextPosition, toBoundary granularity: UITextGranularity, inDirection direction: UITextDirection) -> UITextPosition? {
        guard let (input, boundaries, offset) = context(position), let kind = TextGranularity(rawValue: granularity.rawValue),
              let target = boundaries.position(from: offset, toBoundary: kind, forward: isForward(direction)) else { return nil }
        return input.position(from: input.beginningOfDocument, offset: target)
    }

    @objc(isPosition:withinTextUnit:inDirection:)
    func isPosition(_ position: UITextPosition, withinTextUnit granularity: UITextGranularity, inDirection direction: UITextDirection) -> Bool {
        guard let (_, boundaries, offset) = context(position), let kind = TextGranularity(rawValue: granularity.rawValue) else { return false }
        return boundaries.isPosition(offset, withinUnit: kind, forward: isForward(direction))
    }
}

extension UITextInputStringTokenizer {
    /// The text input, its text's boundaries and the offset of a position.
    @nonobjc private func context(_ position: UITextPosition) -> ((UIResponder & UITextInput), TextBoundaries, Int)? {
        guard let input = tokenizer.input,
              let all = input.textRange(from: input.beginningOfDocument, to: input.endOfDocument) else { return nil }
        let text = input.text(in: all) ?? ""
        return (input, TextBoundaries(text), input.offset(from: input.beginningOfDocument, to: position))
    }

    /// Forward, right and down go toward the end of the text; backward, left and up toward its start.
    @nonobjc private func isForward(_ direction: UITextDirection) -> Bool {
        switch direction.rawValue {
        case UITextStorageDirection.backward.rawValue, UITextLayoutDirection.left.rawValue, UITextLayoutDirection.up.rawValue: return false
        default: return true
        }
    }
}
