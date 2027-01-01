import Foundation
import UIKitPrivate

// The undo manager a text view has, and a text field while it is edited, and
// what they tell it of.

/// A text whose changes can be taken back.
protocol UndoableText: AnyObject {
    /// The part of a span that is in the text, and what stands there.
    func undoContent(of span: TextSpan) -> (span: TextSpan, text: NSAttributedString)
    /// Whether the delegate lets a span be replaced.
    func mayChange(_ span: TextSpan, to text: String) -> Bool
    /// Replaces a span without recording it, selects another and tells whoever listens.
    func remake(_ span: TextSpan, with text: NSAttributedString, selecting selection: TextSpan)
}

/// Attributed text that a change took out.
struct UndoneText: TextUndoContent {
    let text: NSAttributedString
    var undoLength: Int { text.length }

    func undoAppending(_ other: UndoneText) -> UndoneText {
        let whole = NSMutableAttributedString(attributedString: text)
        whole.append(other.text)
        return UndoneText(text: whole)
    }
}

/// An undo manager whose changes are one group until they are taken back.
///
/// QUIRK: everything typed, deleted and replaced, and every action a program registers between, is taken back by one
/// undo, however many turns of the run loop it took; only undoing and redoing, or removing all actions, ends the group.
/// Observed on Mac Catalyst 27.0, pinned by runTextUndoTests.
final class TextUndoManager: UndoManager {
    /// What the actions of the text are registered with, so that they can be told from a program's.
    final class Target { weak var undo: TextUndo? }

    let target = Target()
    fileprivate var selection = TextUndoSelection()

    override init() {
        super.init()
        groupsByEvent = false
    }

    /// Begins the group an action is registered in; what is typed next is no part of a change typed before.
    private func willRegister() {
        target.undo?.endStep()
        if groupingLevel == 0, isUndoRegistrationEnabled, !isUndoing, !isRedoing { beginUndoGrouping() }
    }

    override func registerUndo(withTarget target: Any, selector: Selector, object anObject: Any?) {
        willRegister()
        super.registerUndo(withTarget: target, selector: selector, object: anObject)
    }

    override func __registerUndoWithTarget(_ target: Any, handler undoHandler: @escaping (Any) -> Void) {
        willRegister()
        super.__registerUndoWithTarget(target, handler: undoHandler)
    }

    override func prepare(withInvocationTarget target: Any) -> Any {
        willRegister()
        return super.prepare(withInvocationTarget: target)
    }

    override func beginUndoGrouping() {
        target.undo?.endStep()
        super.beginUndoGrouping()
    }

    override func undo() {
        if groupingLevel == 1 { endUndoGrouping() }
        target.undo?.endGroup()
        selection = TextUndoSelection()
        super.undo()
    }

    override func redo() {
        target.undo?.endGroup()
        selection = TextUndoSelection()
        super.redo()
    }

    override func removeAllActions() {
        target.undo?.endGroup()
        super.removeAllActions()
    }

    override func removeAllActions(withTarget target: Any) {
        self.target.undo?.endStep()
        super.removeAllActions(withTarget: target)
    }
}

/// The undo manager of a text and the changes it has been told of.
final class TextUndo {
    typealias Step = TextUndoStep<UndoneText>

    /// A change the manager has, which grows while it is the last one.
    private final class Change {
        var step: Step
        init(_ step: Step) { self.step = step }
    }

    /// A placeholder in the text, which is no change, and the changes made behind it since it was put there.
    private struct Gap {
        weak var placeholder: UITextPlaceholder?
        var location: Int
        var behind: [Change] = []
    }

    let manager = TextUndoManager()
    private weak var text: (any UndoableText)?
    private var last: Change?
    private var gaps: [Gap] = []

    init(_ text: any UndoableText) {
        self.text = text
        manager.target.undo = self
    }

    /// A program may keep the manager longer than the text; there is nothing left to take back then.
    deinit {
        guard !manager.isUndoing, !manager.isRedoing else { return }
        // An open group counts as something to undo, whether anything is left in it or not.
        if manager.groupingLevel == 1 { manager.endUndoGrouping() }
        manager.removeAllActions(withTarget: manager.target)
    }

    /// The next change is one of its own.
    fileprivate func endStep() { last = nil }

    /// The changes so far are being taken back or removed.
    fileprivate func endGroup() {
        last = nil
        gaps = []
    }

    /// Records a change before it is made.
    ///
    /// QUIRK: typing is recorded while a field is not edited too, though it has no undo manager to show then; putting a
    /// placeholder in the text and taking it out is not. Observed on Mac Catalyst 27.0, pinned by runTextUndoTests. The
    /// system's undo raises once a placeholder before typed text is taken out; here the typed text is found where it is.
    /// - Parameter old: the part of the text that is replaced, and what stands there.
    func record(_ change: TextChange, of old: (span: TextSpan, text: NSAttributedString), insertedLength: Int, as kind: Step.Kind,
                placeholder: TextPlaceholderChange?) {
        switch placeholder {
        case nil:
            record(Step(location: old.span.location, removed: UndoneText(text: old.text), insertedLength: insertedLength, kind: kind), continues: change.atInsertionPoint)
        case .putting(let placeholder):
            record(Step(location: old.span.location, removed: UndoneText(text: old.text), insertedLength: 0, kind: kind), continues: change.atInsertionPoint)
            gaps.append(Gap(placeholder: placeholder, location: old.span.location))
        case .removing(let placeholder):
            guard let index = gaps.firstIndex(where: { $0.placeholder === placeholder }) else { return }
            for change in gaps.remove(at: index).behind { change.step.location -= 1 }
        }
    }

    private func record(_ step: Step, continues: Bool) {
        let removed = step.removed.undoLength
        guard removed + step.insertedLength > 0 else { return }
        guard manager.isUndoRegistrationEnabled else { return last = nil }
        let change: Change
        if let last, last.step.absorb(step, continues: continues) {
            change = last
        } else {
            change = Change(step)
            register(change)
        }
        for index in gaps.indices.reversed() {
            if step.location > gaps[index].location {
                if !gaps[index].behind.contains(where: { $0 === change }) { gaps[index].behind.append(change) }
            } else if step.location + removed <= gaps[index].location {
                gaps[index].location += step.insertedLength - removed
            } else {
                gaps.remove(at: index)
            }
        }
    }

    /// Forgets the changes that were taken back or put back, as another text is set; those still being made stay.
    ///
    /// QUIRK: setting a text does not touch what was typed since the last undo or redo, nor anything while a change is
    /// being taken back, so a program can set the text again as it is typed: taking back gives up the place the typed text
    /// had, whatever stands there. Observed on Mac Catalyst 27.0, pinned by runTextUndoTests. The system's undo raises where
    /// the text set is too short to have that place; here what there is of it is replaced.
    func textWasSet() {
        guard manager.groupingLevel == 0, !manager.isUndoing, !manager.isRedoing else { return }
        manager.removeAllActions(withTarget: manager.target)
    }

    /// QUIRK: the undo action of a change is named "Typing", and that of a replaced range "Replace"; observed on Mac
    /// Catalyst 27.0, pinned by runTextUndoTests.
    private func register(_ change: Change) {
        manager.registerUndo(withTarget: manager.target) { $0.undo?.takeBack(change.step) }
        manager.setActionName(change.step.kind == .typing ? "Typing" : "Replace")
        last = manager.isUndoing || manager.isRedoing ? nil : change
    }

    /// Takes a change back, and registers what takes that back in turn.
    /// QUIRK: the delegate is asked about each change, and one it refuses is left alone and not asked about again; observed
    /// on Mac Catalyst 27.0, pinned by runTextUndoTests.
    private func takeBack(_ step: Step) {
        guard let text else { return }
        let (span, standing) = text.undoContent(of: step.span)
        guard text.mayChange(span, to: step.removed.text.string) else { return }
        let length = step.removed.undoLength
        register(Change(Step(location: span.location, removed: UndoneText(text: standing), insertedLength: length, kind: step.kind)))
        var selected = manager.selection.made(at: span.location, removing: span.length, inserting: length, replacing: step.kind == .replacing)
        // Redoing leaves the insertion point after what comes back.
        if manager.isRedoing { selected = TextSpan(location: selected.end, length: 0) }
        text.remake(span, with: step.removed.text, selecting: selected)
    }
}
