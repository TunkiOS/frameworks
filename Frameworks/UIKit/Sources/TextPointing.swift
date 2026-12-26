import Foundation
import CoreGraphics
import UIKitPrivate

// What fingers and a pointer do to editable text, for text fields, text
// views and the custom views a UITextInteraction is added to: placing the
// insertion point, selecting words and paragraphs, dragging a selection or
// one of its ends, and showing the edit menu. One recognizer follows the
// touch; what it selects is worked out by UIKitPrivate's TextPointing.swift
// and set through UITextInput alone.
//
// What a mouse does was observed by sending events to the system's fields and
// views on Mac Catalyst 27.0. What a finger does follows Apple's description
// of text gestures (Human Interface Guidelines, "Editing" and "Gestures"),
// as there is no touch screen to observe there: a tap puts the insertion
// point at the edge between characters nearest it.

/// The gestures, the edit menu and the selection's views of one text.
final class TextPointing: NSObject {
    /// The text the gestures select in, not retained.
    weak var input: (UIResponder & UITextInput)?
    /// The view the touches come to.
    weak var host: UIView?
    /// Whether typing can change the text, which decides what a hold does.
    var isEditable: () -> Bool = { true }
    /// Whether the gestures may go on at a point, asked as one starts.
    var shouldBegin: ((CGPoint) -> Bool)?
    var willBegin: (() -> Void)?
    var didEnd: (() -> Void)?
    /// Something at a point, such as a link, that takes a tap or a hold in the text's place.
    var takesTap: ((CGPoint) -> Bool)?
    var takesHold: ((CGPoint) -> Bool)?
    /// Whether a drag from a point drags the selected text, rather than selecting other text.
    var startsDrag: ((CGPoint) -> Bool)?
    /// The menu to show for the selected ranges in place of the suggested actions; nil shows those.
    var menuForRanges: (([NSRange], [UIMenuElement]) -> UIMenu?)?
    var menuWillShow: ((any UIEditMenuInteractionAnimating) -> Void)?
    var menuWillHide: ((any UIEditMenuInteractionAnimating) -> Void)?

    private(set) var series = TapSeries()
    private(set) var recognizer: TextPointingRecognizer?
    private(set) var menu: UIEditMenuInteraction?
    private(set) var display: UITextSelectionDisplayInteraction?
    private var handles: [UIView & UITextSelectionHandleView] = []
    /// Whether a pointer was the last to touch the text; a selection made with one shows no handles.
    private var usesPointer = false

    init(input: UIResponder & UITextInput, host: UIView) {
        self.input = input
        self.host = host
        super.init()
    }

    // MARK: Coming and going

    /// Adds the recognizer to the view.
    func install() {
        guard recognizer == nil, let host else { return }
        let made = TextPointingRecognizer(owner: self)
        recognizer = made
        host.addGestureRecognizer(made)
    }

    /// Takes the recognizer, the menu and the selection's views away.
    func uninstall() {
        if let recognizer { host?.removeGestureRecognizer(recognizer) }
        recognizer = nil
        endDisplay()
        dismissMenu()
        if let menu { host?.removeInteraction(menu) }
        menu = nil
    }

    // MARK: The text

    /// The view whose coordinates the text input answers in.
    var space: UIView? { input?.textInputView ?? (input as? UIView) ?? host }

    /// The text as the rules of selecting see it.
    /// QUIRK: secure text counts as one word, so a double click in it selects all of it. Observed in a text field on Mac
    /// Catalyst 27.0, pinned by TextPointingTests.
    var boundaries: TextBoundaries {
        guard let input, let all = input.textRange(from: input.beginningOfDocument, to: input.endOfDocument) else { return TextBoundaries("") }
        let text = input.text(in: all) ?? ""
        return TextBoundaries(input.isSecureTextEntry ?? false ? String(repeating: "x", count: text.utf16.count) : text)
    }

    /// The offset of the edge between characters nearest a point.
    func offset(at point: CGPoint) -> Int {
        guard let input, let position = input.closestPosition(to: point) else { return 0 }
        return input.offset(from: input.beginningOfDocument, to: position)
    }

    /// The selection, as offsets from the start of the text.
    var selection: TextSpan? {
        guard let input, let range = input.selectedTextRange else { return nil }
        let start = input.offset(from: input.beginningOfDocument, to: range.start)
        return TextSpan(location: start, length: max(input.offset(from: range.start, to: range.end), 0))
    }

    /// The text input's range for a span.
    func range(_ span: TextSpan) -> UITextRange? {
        guard let input, let start = input.position(from: input.beginningOfDocument, offset: span.location),
              let end = input.position(from: input.beginningOfDocument, offset: span.end) else { return nil }
        return input.textRange(from: start, to: end)
    }

    /// Selects a span, unless it is selected already.
    func select(_ span: TextSpan) {
        guard let input, span != selection, let range = range(span) else { return }
        input.selectedTextRange = range
        updateDisplay()
    }

    // MARK: Taps

    /// Notes a touch that landed and gives its number in its series; a platform that counts taps itself may know better.
    func land(_ touch: UITouch, at point: CGPoint) -> Int {
        usesPointer = touch.type == .indirectPointer
        return max(series.land(time: touch.timestamp, x: Double(point.x), y: Double(point.y)), Int(touch.tapCount))
    }

    func lift(_ touch: UITouch) { series.lift(time: touch.timestamp) }
    func endSeries() { series.end() }

    /// A tap that is over: the first begins editing and puts the insertion point there, the second selects a word, the
    /// third a paragraph. A finger's tap on the insertion point, or inside the selection, shows or hides the edit menu.
    /// `endedMenu` says that the menu showed until this touch landed, so that the tap was for hiding it.
    func tap(at point: CGPoint, count: Int, byPointer: Bool, endedMenu: Bool = false) {
        guard let input else { return }
        if count == 1, takesTap?(point) ?? false { return }
        let step = TextSelectionStep(pressCount: count)
        let before = selection
        let wasFirst = input.isFirstResponder
        // QUIRK: a field whose delegate refuses to begin editing has its insertion point moved to the click all the
        // same. Observed on Mac Catalyst 27.0, pinned by TextPointingTests.
        if !wasFirst { _ = input.becomeFirstResponder() }
        let position = offset(at: point)
        if step == .character, wasFirst, !byPointer, let before, isInside(position, before) {
            if menu?._compatVisibleMenu != nil { dismissMenu() } else if !endedMenu { showMenu() }
            return
        }
        dismissMenu()
        select(boundaries.span(at: position, by: step))
        if step != .character, !byPointer { showMenu() }
    }

    /// A click of the secondary button, which begins editing and asks for the menu there: of what is selected where it is
    /// inside the selection, else of the word it is on.
    func secondaryClick(at point: CGPoint) {
        guard let input else { return }
        let position = offset(at: point)
        if !input.isFirstResponder { _ = input.becomeFirstResponder() }
        if let selection, selection.isEmpty || !isInside(position, selection) { select(boundaries.span(at: position, by: .word)) }
        showMenu(at: point)
    }

    /// Whether a position is the insertion point, or within the selection.
    private func isInside(_ position: Int, _ span: TextSpan) -> Bool { position >= span.location && position <= span.end }

    /// Which end of the selection is within a finger's reach of a point: false the start, true the end, nil neither.
    func grabbedEnd(at point: CGPoint) -> Bool? {
        guard let input, input.isFirstResponder, let span = selection, !span.isEmpty, let range = range(span) else { return nil }
        let reach: CGFloat = 22
        func distance(_ position: UITextPosition) -> CGFloat? {
            let caret = input.caretRect(for: position)
            guard caret.insetBy(dx: -reach, dy: -reach).contains(point) else { return nil }
            return abs(caret.midX - point.x)
        }
        switch (distance(range.start), distance(range.end)) {
        case let (start?, end?): return end <= start
        case (_?, nil): return false
        case (nil, _?): return true
        default: return nil
        }
    }

    /// The length of the character at an end of a span, the least a dragged end leaves selected.
    func leastLength(of span: TextSpan, movingEnd: Bool) -> Int {
        guard let input, let range = range(span) else { return 1 }
        let kept = movingEnd ? input.characterRange(byExtending: range.start, in: .right) : input.characterRange(byExtending: range.end, in: .left)
        return kept.map { max(input.offset(from: $0.start, to: $0.end), 1) } ?? 1
    }

    // MARK: Edit menu

    /// Shows the edit menu for the selection, from the view the touches come to.
    func showMenu(at point: CGPoint? = nil) {
        guard let host, let space else { return }
        let interaction: UIEditMenuInteraction
        if let menu { interaction = menu } else {
            interaction = UIEditMenuInteraction(delegate: self)
            host.addInteraction(interaction)
            menu = interaction
        }
        let target = selectionRect()
        let source = point ?? CGPoint(x: target.midX, y: target.minY)
        interaction.presentEditMenu(with: UIEditMenuConfiguration(_compatIdentifier: nil, sourcePoint: space.convert(source, to: host)))
    }

    func dismissMenu() { menu?.dismissMenu() }

    /// The rectangle around the selection, or the insertion point's bar, in the text input's coordinates.
    func selectionRect() -> CGRect {
        guard let input, let range = input.selectedTextRange else { return .zero }
        if range.isEmpty { return input.caretRect(for: range.start) }
        return input.selectionRects(for: range).map(\.rect).filter { !$0.isNull && !$0.isEmpty }.reduce(CGRect.null) { $0.union($1) }
    }

    // MARK: Selection views

    /// Shows the insertion point and the selection, while the text is first responder.
    func beginDisplay() {
        guard display == nil, let host, let input else { return }
        let made = UITextSelectionDisplayInteraction(textInput: input, delegate: self)
        display = made
        handles = made.handleViews
        host.addInteraction(made)
        updateDisplay()
    }

    func endDisplay() {
        if let display { host?.removeInteraction(display) }
        display = nil
    }

    /// Places the selection's views again; a text that cannot be typed into shows no insertion point.
    func updateDisplay() {
        guard let display else { return }
        display.isActivated = isEditable() || !(selection?.isEmpty ?? true)
        if usesPointer != display.handleViews.isEmpty { display.handleViews = usesPointer ? [] : handles }
        display.setNeedsSelectionUpdate()
    }

    /// The text or the selection changed by other means than a gesture: the menu for the old one goes.
    func changed() {
        dismissMenu()
        updateDisplay()
    }
}

extension TextPointing: UITextSelectionDisplayInteractionDelegate {}

extension TextPointing: UIEditMenuInteractionDelegate {
    func editMenuInteraction(_ interaction: UIEditMenuInteraction, menuFor configuration: UIEditMenuConfiguration, suggestedActions: [UIMenuElement]) -> UIMenu? {
        guard let input, let selection, let range = range(selection) else { return nil }
        return menuForRanges?([NSRange(location: selection.location, length: selection.length)], suggestedActions)
            ?? input.editMenu?(for: range, suggestedActions: suggestedActions)
    }

    func editMenuInteraction(_ interaction: UIEditMenuInteraction, targetRectFor configuration: UIEditMenuConfiguration) -> CGRect {
        guard let host, let space else { return .null }
        return space.convert(selectionRect(), to: host)
    }

    func editMenuInteraction(_ interaction: UIEditMenuInteraction, willPresentMenuFor configuration: UIEditMenuConfiguration, animator: any UIEditMenuInteractionAnimating) {
        menuWillShow?(animator)
        input?.willPresentEditMenu?(animator: animator)
    }

    func editMenuInteraction(_ interaction: UIEditMenuInteraction, willDismissMenuFor configuration: UIEditMenuConfiguration, animator: any UIEditMenuInteractionAnimating) {
        menuWillHide?(animator)
        input?.willDismissEditMenu?(animator: animator)
    }
}

/// Follows one touch over a text. A tap ends without being recognized as far as other recognizers can tell, so that
/// it takes nothing from them; a hold and a drag begin a gesture, which takes the touch from a scroll view.
final class TextPointingRecognizer: UIGestureRecognizer {
    /// What the touch is doing.
    private enum Course {
        case none
        /// Down since a time, not moved: a tap or a hold to be, the `count`th in a row. A finger may have an end of the selection.
        case resting(since: TimeInterval, count: Int, end: Bool?)
        /// A pointer that selected `anchor` as it was pressed.
        case dragging(anchor: TextSpan, step: TextSelectionStep)
        /// A pointer pressed with Shift, which moves an end of what was selected.
        case extending(TextSpan)
        /// A finger that has hold of an end of the selection.
        case moving(end: Bool)
        /// A finger that was held still: it moves the insertion point, or selects by words where nothing can be typed.
        case holding(anchor: TextSpan?)
    }

    private weak var owner: TextPointing?
    private var course = Course.none
    private var start = CGPoint.zero
    private var place = CGPoint.zero
    private var began = false

    /// How long a finger is held for the insertion point to follow it.
    static let holdTime: TimeInterval = 0.5
    static let fingerSlop: CGFloat = 10
    static let pointerSlop: CGFloat = 2

    init(owner: TextPointing) {
        self.owner = owner
        super.init(target: nil, action: nil)
        name = "UIKitTextPointing"
    }

    private var dragging: Bool { state == .began || state == .changed }

    override func canPrevent(_ preventedGestureRecognizer: UIGestureRecognizer) -> Bool { dragging }

    /// A pointer's drag selects, so a scroll view waits to see that it does not before it scrolls with one.
    override func shouldBeRequiredToFail(by otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        otherGestureRecognizer is UIPanGestureRecognizer && record.touches.first?.type == .indirectPointer
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        guard let owner, let input = owner.input, let space = owner.space, let touch = touches.first, numberOfTouches == 1 else { return giveUp() }
        // A control in the text, a side view or the clear button keeps its touches.
        var view = touch.view
        while let current = view, current !== owner.host {
            if current is UIControl { return giveUp() }
            view = current.superview
        }
        start = touch.location(in: space)
        place = start
        guard owner.shouldBegin?(start) ?? true else { return giveUp() }
        owner.willBegin?()
        began = true
        let count = owner.land(touch, at: start)
        let pointer = touch.type == .indirectPointer
        if pointer, event.buttonMask.contains(.secondary) {
            owner.secondaryClick(at: start)
            return giveUp()
        }
        guard pointer, input.isFirstResponder else {
            course = .resting(since: touch.timestamp, count: count, end: pointer ? nil : owner.grabbedEnd(at: start))
            return
        }
        // QUIRK: in a text being edited a click acts as the button goes down, and in one that is not as it comes up,
        // when editing begins. Observed with mouse events in a text field on Mac Catalyst 27.0, pinned by TextPointingTests.
        owner.dismissMenu()
        let position = owner.offset(at: start)
        if event.modifierFlags.contains(.shift), let selection = owner.selection {
            course = .extending(selection)
            owner.select(selection.extended(to: position))
        } else if count == 1, (owner.takesTap != nil && !owner.isEditable()) || owner.startsDrag?(start) ?? false {
            course = .resting(since: touch.timestamp, count: count, end: nil)
        } else {
            let step = TextSelectionStep(pressCount: count)
            let anchor = owner.boundaries.span(at: position, by: step)
            course = .dragging(anchor: anchor, step: step)
            owner.select(anchor)
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        guard let owner, let space = owner.space, let touch = touches.first else { return }
        place = touch.location(in: space)
        let distance = hypot(place.x - start.x, place.y - start.y)
        let pointer = touch.type == .indirectPointer
        if !dragging {
            guard distance > (pointer ? Self.pointerSlop : Self.fingerSlop) || (isGrabbing && distance > Self.pointerSlop) else { return }
            if case let .resting(_, count, end) = course {
                if pointer, owner.startsDrag?(start) ?? false {
                    return giveUp()
                } else if let end, !pointer {
                    course = .moving(end: end)
                } else if pointer, owner.input?.isFirstResponder ?? false {
                    let step = TextSelectionStep(pressCount: count)
                    course = .dragging(anchor: owner.boundaries.span(at: owner.offset(at: start), by: step), step: step)
                } else {
                    owner.endSeries()
                    return giveUp()
                }
            }
            state = .began
            guard dragging else { return }
            owner.dismissMenu()
        } else {
            state = .changed
        }
        follow()
    }

    private var isGrabbing: Bool {
        if case .resting(_, _, _?) = course { return true }
        return false
    }

    /// Selects what the touch reaches.
    private func follow() {
        guard let owner else { return }
        let position = owner.offset(at: place)
        switch course {
        case let .dragging(anchor, step): owner.select(owner.boundaries.dragSpan(from: anchor, to: position, by: step))
        case let .extending(selection): owner.select(selection.extended(to: position))
        case let .moving(end):
            guard let selection = owner.selection else { return }
            let length = owner.boundaries.units.count
            owner.select(selection.moving(end: end, to: position, least: owner.leastLength(of: selection, movingEnd: end), length: length))
        case let .holding(anchor):
            if let anchor { owner.select(owner.boundaries.dragSpan(from: anchor, to: position, by: .word)) }
            else { owner.select(TextSpan(location: position, length: 0)) }
        case .none, .resting: break
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        guard let owner, let touch = touches.first else { return giveUp() }
        reachHold(at: touch.timestamp)
        owner.lift(touch)
        let pointer = touch.type == .indirectPointer
        if dragging {
            state = .ended
            owner.endSeries()
            if !pointer { owner.showMenu() }
        } else {
            if case let .resting(_, count, _) = course { owner.tap(at: start, count: count, byPointer: pointer, endedMenu: owner.menu?.menuRecord.endingTouch === touch) }
            state = .failed
        }
        finish()
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        owner?.endSeries()
        state = dragging ? .cancelled : .failed
        finish()
    }

    override func _compatTimeAdvanced(to time: TimeInterval) { reachHold(at: time) }

    /// Begins a hold once a finger has rested long enough.
    private func reachHold(at time: TimeInterval) {
        guard let owner, let input = owner.input, !dragging, case let .resting(since, _, _) = course, time - since >= Self.holdTime,
              let touch = record.touches.first, touch.type != .indirectPointer else { return }
        if owner.takesHold?(start) ?? false { return giveUp() }
        state = .began
        guard dragging else { return }
        if !input.isFirstResponder { _ = input.becomeFirstResponder() }
        owner.dismissMenu()
        let position = owner.offset(at: place)
        if owner.isEditable() {
            course = .holding(anchor: nil)
            owner.select(TextSpan(location: position, length: 0))
        } else {
            let word = owner.boundaries.span(at: position, by: .word)
            course = .holding(anchor: word)
            owner.select(word)
        }
    }

    /// The touch is none of the text's.
    private func giveUp() {
        course = .none
        state = dragging ? .cancelled : .failed
        finish()
    }

    private func finish() {
        guard began else { return }
        began = false
        owner?.didEnd?()
    }

    override func reset() {
        course = .none
        finish()
    }
}
