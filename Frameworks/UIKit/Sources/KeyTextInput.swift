import Foundation
import UIKitPrivate

/// What a key does to a text input that takes the keyboard: types, deletes, or moves the insertion point or the
/// end of the selection.
@MainActor
enum KeyTextInput {
    /// The end of a selection that stays in place while Shift and the arrows move the other.
    private static weak var anchored: UIResponder?
    private static var anchor = 0

    /// Whether the edit that begins is a key's, which the delegate is asked about, and not the program's.
    private static var typing = false

    /// Says so once, so that what the delegate itself changes meanwhile counts as the program's.
    static func takeTyping() -> Bool {
        defer { typing = false }
        return typing
    }

    /// Does the edit.
    static func perform(_ edit: KeyStroke.Edit, in input: UIResponder & UITextInput) {
        typing = true
        defer { typing = false }
        switch edit {
        case let .insert(text): input.insertText(text)
        case .deleteBackward: input.deleteBackward()
        case let .move(arrow, step, extending): move(arrow, by: step, extending: extending, in: input)
        }
    }

    private static func move(_ arrow: KeyStroke.Arrow, by step: KeyStroke.Step, extending: Bool, in input: UIResponder & UITextInput) {
        guard let selection = input.selectedTextRange else { return }
        let forward = arrow == .right || arrow == .down
        let sideways = arrow == .left || arrow == .right
        let start = input.offset(from: input.beginningOfDocument, to: selection.start)
        let end = input.offset(from: input.beginningOfDocument, to: selection.end)
        guard extending else {
            anchored = nil
            // An arrow without Shift puts the insertion point at the selection's end it points to.
            let from = forward ? selection.end : selection.start
            let to = start != end && sideways && step == .character ? from : target(from, arrow, step, in: input)
            input.selectedTextRange = input.textRange(from: to, to: to)
            return
        }
        if anchored !== input || (anchor != start && anchor != end) {
            anchored = input
            anchor = forward ? start : end
        }
        let moving = target(anchor == start ? selection.end : selection.start, arrow, step, in: input)
        guard let fixed = input.position(from: input.beginningOfDocument, offset: anchor) else { return }
        let ordered = input.compare(fixed, to: moving) != .orderedDescending
        input.selectedTextRange = input.textRange(from: ordered ? fixed : moving, to: ordered ? moving : fixed)
    }

    /// Where the arrow leads from a position. Up from the first line leads to the start of the text, down from the
    /// last to its end.
    private static func target(_ position: UITextPosition, _ arrow: KeyStroke.Arrow, _ step: KeyStroke.Step,
                               in input: UIResponder & UITextInput) -> UITextPosition {
        let forward = arrow == .right || arrow == .down
        let edge = forward ? input.endOfDocument : input.beginningOfDocument
        let toward = UITextDirection(rawValue: (forward ? UITextStorageDirection.forward : .backward).rawValue)
        let sideways = arrow == .left || arrow == .right
        switch step {
        case .character:
            let direction: UITextLayoutDirection = switch arrow { case .up: .up; case .down: .down; case .left: .left; case .right: .right }
            return input.position(from: position, in: direction, offset: 1) ?? edge
        case .line:
            guard sideways else { return edge }
            // Lines end at a break of the text; where a long one is wrapped is not known here.
            guard forward else {
                return input.tokenizer.isPosition(position, atBoundary: .paragraph, inDirection: toward) ? position
                    : input.tokenizer.position(from: position, toBoundary: .paragraph, inDirection: toward) ?? edge
            }
            // A paragraph's end is after its line break, and the line's before it.
            let end = input.tokenizer.position(from: position, toBoundary: .paragraph, inDirection: toward) ?? edge
            guard let last = input.position(from: end, offset: -1), input.compare(position, to: last) != .orderedDescending,
                  let mark = input.textRange(from: last, to: end).flatMap({ input.text(in: $0) }), mark.allSatisfy(\.isNewline), !mark.isEmpty else { return end }
            return last
        case .word:
            var here = position
            while let next = input.tokenizer.position(from: here, toBoundary: sideways ? .word : .paragraph, inDirection: toward),
                  input.compare(here, to: next) == (forward ? .orderedAscending : .orderedDescending) {
                let passed = forward ? input.textRange(from: here, to: next) : input.textRange(from: next, to: here)
                here = next
                // What lies between words is passed over along with the word that follows.
                if passed.flatMap({ input.text(in: $0) })?.contains(where: { $0.isLetter || $0.isNumber }) ?? true { return here }
            }
            return edge
        }
    }
}
