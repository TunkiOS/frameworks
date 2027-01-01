import Foundation
import UIKit

// Dragging selected text out of fields and views and dropping text in them. What becomes of the text, and what the
// delegates are asked, is what Mac Catalyst 27.0 does when the public delegate methods of the interactions its fields
// and views answer are called with sessions of our own.

private func settle(_ time: TimeInterval = 0.5) { RunLoop.main.run(until: Date(timeIntervalSinceNow: time)) }

private final class Log: NSObject, UITextDragDelegate, UITextDropDelegate, UITextViewDelegate, UITextFieldDelegate {
    var lines: [String] = []
    var makesItems: ((any UITextDragRequest) -> [UIDragItem])?
    var makesProposal: ((any UITextDropRequest) -> UITextDropProposal)?
    var allows = true
    private func offset(_ view: any UITextInput, _ position: UITextPosition) -> Int { view.offset(from: view.beginningOfDocument, to: position) }

    func textDraggableView(_ textDraggableView: any UIView & UITextDraggable, itemsForDrag dragRequest: any UITextDragRequest) -> [UIDragItem] {
        lines.append("drag \(offset(textDraggableView, dragRequest.dragRange.start))-\(offset(textDraggableView, dragRequest.dragRange.end)) \(dragRequest.suggestedItems.count) \(dragRequest.isSelected)")
        return makesItems?(dragRequest) ?? dragRequest.suggestedItems
    }
    func textDraggableView(_ textDraggableView: any UIView & UITextDraggable, dragSessionWillBegin session: any UIDragSession) { lines.append("drag begins \(textDraggableView.isTextDragActive)") }
    func textDraggableView(_ textDraggableView: any UIView & UITextDraggable, dragSessionDidEnd session: any UIDragSession, with operation: UIDropOperation) {
        lines.append("drag ended \(operation.rawValue) \(textDraggableView.isTextDragActive)")
    }
    func textDroppableView(_ textDroppableView: any UIView & UITextDroppable, willBecomeEditableForDrop drop: any UITextDropRequest) -> UITextDropEditability { lines.append("editable?"); return .yes }
    func textDroppableView(_ textDroppableView: any UIView & UITextDroppable, proposalForDrop drop: any UITextDropRequest) -> UITextDropProposal {
        let suggested = drop.suggestedProposal
        lines.append("propose \(offset(textDroppableView, drop.dropPosition)) \(drop.isSameView) \(suggested.operation.rawValue) \(suggested.isPrecise)")
        return makesProposal?(drop) ?? suggested
    }
    func textDroppableView(_ textDroppableView: any UIView & UITextDroppable, willPerformDrop drop: any UITextDropRequest) { lines.append("perform \(offset(textDroppableView, drop.dropPosition)) \(textDroppableView.isTextDropActive)") }
    func textDroppableView(_ textDroppableView: any UIView & UITextDroppable, dropSessionDidEnter session: any UIDropSession) { lines.append("enter") }
    func textDroppableView(_ textDroppableView: any UIView & UITextDroppable, dropSessionDidExit session: any UIDropSession) { lines.append("exit") }
    func textDroppableView(_ textDroppableView: any UIView & UITextDroppable, dropSessionDidEnd session: any UIDropSession) { lines.append("drop ended \(textDroppableView.isTextDropActive)") }

    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool { lines.append("should \(range.location)+\(range.length) '\(text)'"); return allows }
    func textViewDidChange(_ textView: UITextView) { lines.append("changed '\(textView.text!)'") }
    func textViewDidChangeSelection(_ textView: UITextView) { lines.append("selected \(textView.selectedRange.location)+\(textView.selectedRange.length)") }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool { lines.append("should \(range.location)+\(range.length) '\(string)'"); return allows }
}

/// Whether a loader has given its data, which it may do on any queue.
private final class Given: @unchecked Sendable {
    private let lock = NSLock()
    private var value = false
    var isSet: Bool {
        lock.lock()
        defer { lock.unlock() }
        return value
    }
    func set() {
        lock.lock()
        value = true
        lock.unlock()
    }
}

/// Gives items from a view of its own, as something elsewhere in the program would.
private final class Elsewhere: NSObject, UIDragInteractionDelegate {
    let items: [UIDragItem]
    let view = UIView(frame: CGRect(x: 0, y: 250, width: 300, height: 50))
    convenience init(_ objects: [any NSItemProviderWriting]) { self.init(items: objects.map { UIDragItem(itemProvider: NSItemProvider(object: $0)) }) }
    init(items: [UIDragItem]) {
        self.items = items
        super.init()
        let drag = UIDragInteraction(delegate: self)
        drag.isEnabled = true
        view.addInteraction(drag)
    }
    func dragInteraction(_ interaction: UIDragInteraction, itemsForBeginning session: any UIDragSession) -> [UIDragItem] { items }
}

/// Takes drops on a view of its own, and asks the session what it has.
private final class Taker: NSObject, UIDropInteractionDelegate {
    let view = UIView(frame: CGRect(x: 0, y: 120, width: 300, height: 60))
    var lines: [String] = []
    var loaded: [String]?
    override init() {
        super.init()
        view.addInteraction(UIDropInteraction(delegate: self))
    }
    private func ask(_ session: any UIDragDropSession) -> String {
        "\(session.items.count) \(session.canLoadObjects(ofClass: NSString.self)) \(session.hasItemsConforming(toTypeIdentifiers: ["public.text"]))"
    }
    func dropInteraction(_ interaction: UIDropInteraction, sessionDidUpdate session: any UIDropSession) -> UIDropProposal { UIDropProposal(operation: .copy) }
    func dropInteraction(_ interaction: UIDropInteraction, performDrop session: any UIDropSession) {
        lines = [ask(session)] + (session.localDragSession.map { [ask($0)] } ?? [])
        _ = session.loadObjects(ofClass: NSString.self) { [weak self] in self?.loaded = $0.compactMap { ($0 as? NSString) as String? } }
    }
}

private typealias Text = UIView & UITextInput & UITextDraggable & UITextDroppable

private func content(_ text: any Text) -> String { text.textRange(from: text.beginningOfDocument, to: text.endOfDocument).flatMap { text.text(in: $0) } ?? "" }

private func select(_ text: any Text, _ from: Int, _ to: Int) {
    guard let start = text.position(from: text.beginningOfDocument, offset: from), let end = text.position(from: text.beginningOfDocument, offset: to) else { return }
    text.selectedTextRange = text.textRange(from: start, to: end)
}

/// The place of an edge between characters, in the window.
private func place(_ text: any Text, _ offset: Int) -> CGPoint {
    guard let position = text.position(from: text.beginningOfDocument, offset: offset) else { return .zero }
    let bar = text.caretRect(for: position)
    return (text.textInputView ?? text).convert(CGPoint(x: bar.midX, y: bar.midY), to: nil)
}

private var clock: TimeInterval = 5000

/// Drags from one point to others and lets go at the last.
private func drag(_ window: UIWindow, from start: CGPoint, through points: [CGPoint]) {
    clock += 10
    let finger = Finger(window, start.x, start.y, at: clock)
    UIApplication.shared._compatAdvanceTime(to: clock + 0.6)
    for (index, point) in points.enumerated() { finger.move(point.x, point.y, at: clock + 1 + Double(index) / 10) }
    finger.up(at: clock + 2)
    settle()
}

private func makeText(_ window: UIWindow, _ log: Log) -> UITextView {
    let view = UITextView(frame: CGRect(x: 0, y: 0, width: 300, height: 100))
    view.font = .systemFont(ofSize: 17)
    view.text = "hello wide world"
    view.textDragDelegate = log
    view.textDropDelegate = log
    window.addSubview(view)
    view.textDragInteraction?.isEnabled = true
    view.layoutIfNeeded()
    return view
}

func runTextDragTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    window.makeKeyAndVisible()
    let log = Log()
    let view = makeText(window, log)
    check(view.interactions.contains { $0 === view.textDragInteraction } && view.interactions.contains { $0 === view.textDropInteraction }, "a text view has its drag and drop interactions")
    view.selectedRange = NSRange(location: 6, length: 4)
    let middle = place(view, 8)
    let session = { (point: CGPoint) in view.textDragInteraction?._compatBeginDrag(atLocation: view.convert(point, from: nil)) ?? false }
    check(!session(middle), "text that is not first responder is not dragged")
    _ = view.becomeFirstResponder()
    view.selectedRange = NSRange(location: 6, length: 4)
    check(!session(place(view, 2)) && log.lines.isEmpty, "nor is text that is not selected")

    // A move within the view.
    view.delegate = log
    for (to, result, start) in [(0, "widehello  world", 0), (16, "hello  worldwide", 12), (11, "hello  wideworld", 7), (8, "hello wide world", 6)] {
        view.text = "hello wide world"
        view.selectedRange = NSRange(location: 6, length: 4)
        log.lines = []
        drag(window, from: middle, through: [place(view, 4), place(view, to)])
        check(view.text == result && view.selectedRange == NSRange(location: start, length: 4), "a drag of a selection to \(to) moves it: \(view.text!) \(view.selectedRange)")
        check(log.lines.prefix(2) == ["drag 6-10 1 true", "drag begins true"] && log.lines.contains("propose \(to) true 3 true"), "and the delegates are asked: \(log.lines)")
        check(!log.lines.contains { $0.hasPrefix("should") || $0.hasPrefix("changed") } && log.lines.contains("drag ended 3 true") && !view.isTextDragActive, "but not about the change: \(log.lines)")
    }

    // QUIRK: a move within the text is no change to take back: the undo manager has what was typed before it, which goes by
    // places in the text. Observed on Mac Catalyst 27.0 with the same calls, pinned here.
    view.text = "hello wide world"
    view.undoManager?.removeAllActions()
    view.selectedRange = NSRange(location: 6, length: 4)
    drag(window, from: middle, through: [place(view, 4), place(view, 0)])
    check(view.text == "widehello  world" && view.undoManager?.canUndo == false, "there is nothing to take back after a move: \(view.text!)")
    view.text = "hello wide world"
    view.selectedRange = NSRange(location: 16, length: 0)
    view.insertText("!")
    settle(0.1)
    view.selectedRange = NSRange(location: 6, length: 4)
    drag(window, from: middle, through: [place(view, 4), place(view, 12)])
    check(view.text == "hello  wwideorld!" && view.undoManager?.undoActionName == "Typing", "a move after typing: \(view.text!)")
    view.undoManager?.undo()
    check(view.text == "hello  wwideorld" && view.undoManager?.canUndo == false && view.selectedRange == NSRange(location: 16, length: 0), "only the typing is taken back: \(view.text!) \(view.selectedRange)")
    view.undoManager?.redo()
    check(view.text == "hello  wwideorld!", "and put back: \(view.text!)")
    view.undoManager?.removeAllActions()

    // Its picture is not made smaller, however wide.
    view.text = String(repeating: "wide ", count: 7)
    view.selectedRange = NSRange(location: 0, length: 34)
    clock += 10
    let start = place(view, 8), wide = Finger(window, start.x, start.y, at: clock)
    UIApplication.shared._compatAdvanceTime(to: clock + 0.6)
    wide.move(start.x + 20, start.y, at: clock + 1)
    if let interaction = view.textDragInteraction, let session = interaction._compatActiveSession {
        check(interaction.delegate?.dragInteraction?(interaction, prefersFullSizePreviewsFor: session) == true, "dragged text keeps its full size")
        check((window.subviews.last?.bounds.width ?? 0) > 240 && window.subviews.last?.transform == .identity, "as its picture shows: \(String(describing: window.subviews.last))")
    } else { check(false, "wide text is dragged") }
    wide.cancel(at: clock + 2)
    settle()

    // The attributes go along.
    let colored = NSMutableAttributedString(string: "hello wide world", attributes: [.font: UIFont.systemFont(ofSize: 17)])
    colored.addAttribute(.foregroundColor, value: UIColor.red, range: NSRange(location: 6, length: 4))
    view.attributedText = colored
    view.selectedRange = NSRange(location: 6, length: 4)
    drag(window, from: middle, through: [place(view, 4), place(view, 0)])
    check(view.text == "widehello  world" && view.textStorage.attribute(.foregroundColor, at: 0, effectiveRange: nil) as? UIColor == .red
          && view.textStorage.attribute(.foregroundColor, at: 5, effectiveRange: nil) as? UIColor != .red, "text is moved with its attributes")

    // A drag that goes elsewhere as a move takes a space along; one that is let go nowhere changes nothing.
    let other = UITextView(frame: CGRect(x: 0, y: 120, width: 300, height: 60)), others = Log()
    other.font = .systemFont(ofSize: 17)
    other.text = "ab"
    other.textDropDelegate = others
    window.addSubview(other)
    other.layoutIfNeeded()
    view.text = "hello wide world"
    view.selectedRange = NSRange(location: 6, length: 4)
    drag(window, from: middle, through: [place(other, 1)])
    check(other.text == "awideb" && view.text == "hello wide world" && others.lines.contains("propose 1 false 2 true"), "text is copied to another view: \(other.text!) \(others.lines)")
    others.makesProposal = { _ in UITextDropProposal(operation: .move) }
    log.lines = []
    drag(window, from: middle, through: [place(other, 0)])
    check(other.text.hasPrefix("wide") && view.text == "hello world" && log.lines.contains("changed 'hello world'"), "or moved, when that proposes it: \(view.text!) \(log.lines)")
    view.text = "hello wide world"
    view.selectedRange = NSRange(location: 6, length: 4)
    drag(window, from: middle, through: [CGPoint(x: 150, y: 290)])
    check(view.text == "hello wide world", "let go over nothing it stays")

    // The delegate's items take the place of the text, and none stops the drag.
    log.makesItems = { _ in [UIDragItem(itemProvider: NSItemProvider(object: "other" as NSString))] }
    others.makesProposal = nil
    other.text = ""
    drag(window, from: middle, through: [place(other, 0)])
    check(other.text == "other", "the delegate chooses what is dragged: \(other.text!)")
    log.makesItems = { _ in [] }
    other.text = ""
    drag(window, from: middle, through: [place(other, 0)])
    check(other.text == "" && !view.isTextDragActive, "or that nothing is")
    log.makesItems = nil

    // Text whose data comes after the drag ended goes where it was dropped, less what was taken out before it.
    for (to, result) in [(13, "hello wowiderld"), (2, "hewidello world")] {
        for late in [false, true] {
            let provider = NSItemProvider(), given = Given()
            provider.registerDataRepresentation(forTypeIdentifier: "public.utf8-plain-text", visibility: .all) { completion in
                let give = {
                    completion(Data("wide".utf8), nil)
                    given.set()
                }
                if late { DispatchQueue.global().asyncAfter(deadline: .now() + 1, execute: give) } else { give() }
                return nil
            }
            log.makesItems = { _ in [UIDragItem(itemProvider: provider)] }
            log.makesProposal = { _ in
                let made = UITextDropProposal(operation: .move)
                made.useFastSameViewOperations = false
                return made
            }
            view.text = "hello wide world"
            view.selectedRange = NSRange(location: 6, length: 4)
            drag(window, from: middle, through: [place(view, 4), place(view, to)])
            if late { check(view.text == "hello world", "the text goes before its data comes: \(view.text!)") }
            // The data is given on another queue, a second after it is asked for: the wait is for it, and then for
            // the main queue to have it put in.
            let limit = Date(timeIntervalSinceNow: 10)
            while !given.isSet && Date() < limit { settle(0.05) }
            settle(1)
            check(view.text == result, "a move that loads its data \(late ? "late" : "at once") to \(to): \(view.text!)")
        }
    }
    log.makesItems = nil
    log.makesProposal = nil
    view.text = "hello wide world"
    other.text = ""

    // Text that cannot be edited can be dragged, and secure text cannot.
    view.isEditable = false
    _ = view.becomeFirstResponder()
    view.selectedRange = NSRange(location: 6, length: 4)
    drag(window, from: middle, through: [place(other, 0)])
    check(other.text == "wide" && view.text == "hello wide world", "text is dragged out of a view that cannot be edited: \(other.text!)")
    let field = UITextField(frame: CGRect(x: 0, y: 200, width: 300, height: 40))
    field.text = "hello wide world"
    window.addSubview(field)
    field.textDragInteraction?.isEnabled = true
    _ = field.becomeFirstResponder()
    field.layoutIfNeeded()
    select(field, 6, 10)
    drag(window, from: place(field, 8), through: [place(field, 4), place(field, 0)])
    check(field.text == "widehello  world", "a field moves its text too: \(field.text!)")
    field.isSecureTextEntry = true
    other.text = ""
    select(field, 0, 16)
    drag(window, from: place(field, 8), through: [place(other, 0)])
    check(other.text == "", "secure text stays")

    // Holding a finger elsewhere still moves the insertion point.
    view.isEditable = true
    _ = view.becomeFirstResponder()
    view.selectedRange = NSRange(location: 6, length: 4)
    let far = place(view, 14)
    clock += 10
    let finger = Finger(window, far.x, far.y, at: clock)
    UIApplication.shared._compatAdvanceTime(to: clock + 0.6)
    check(view.selectedRange == NSRange(location: 14, length: 0), "a hold away from the selection moves the insertion point: \(view.selectedRange)")
    finger.up(at: clock + 1)
    window.isHidden = true
}

func runTextDropTests() {
    let fresh = UITextDropProposal(operation: .copy)
    check(fresh.dropAction == .insert && fresh.dropPerformer == .view && fresh.dropProgressMode == .system && fresh.useFastSameViewOperations && fresh.isPrecise && !UIDropProposal(operation: .copy).isPrecise, "a new proposal's values")
    fresh.dropAction = .replaceAll
    fresh.dropPerformer = .delegate
    fresh.dropProgressMode = .custom
    fresh.useFastSameViewOperations = false
    fresh.isPrecise = false
    let copy = fresh.copy() as? UITextDropProposal
    check(copy?.dropAction == .replaceAll && copy?.dropPerformer == .delegate && copy?.dropProgressMode == .custom && copy?.useFastSameViewOperations == false && copy?.operation == .copy && copy?.isPrecise == false, "a copy keeps them")

    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    window.makeKeyAndVisible()
    let log = Log()
    let view = makeText(window, log)
    view.delegate = log
    /// Drops objects at an offset of a text.
    func drop(_ objects: [any NSItemProviderWriting], on text: any Text, at offset: Int) {
        let source = Elsewhere(objects)
        window.addSubview(source.view)
        log.lines = []
        drag(window, from: CGPoint(x: 150, y: 275), through: [CGPoint(x: 150, y: 260), place(text, offset)])
        settle(0.2)
        source.view.removeFromSuperview()
    }

    view.text = "one two three"
    drop(["NEW" as NSString], on: view, at: 3)
    check(view.text == "oneNEW two three", "text is dropped where the finger is: \(view.text!)")
    check(log.lines == ["propose 3 false 2 true", "enter", "perform 3 true", "selected 3+0", "should 3+0 'NEW'", "selected 6+0", "changed 'oneNEW two three'", "drop ended false"]
          || log.lines.filter { $0 != "drop ended false" } == ["propose 3 false 2 true", "enter", "perform 3 true", "selected 3+0", "should 3+0 'NEW'", "selected 6+0", "changed 'oneNEW two three'"],
          "with the delegates asked in order: \(log.lines)")
    check(view.selectedRange == NSRange(location: 6, length: 0) && !view.isFirstResponder, "the insertion point is after it")
    view.text = "one two three"
    drop(["X" as NSString, "Y" as NSString], on: view, at: 5)
    check(view.text == "one tX Ywo three", "several items are put in together: \(view.text!)")
    view.text = "one two three"
    drop([URL(string: "https://example.com/a")! as NSURL], on: view, at: 3)
    check(view.text == "onehttps://example.com/a two three", "an address is written out: \(view.text!)")
    view.text = "one two three"
    drop([UIColor.red], on: view, at: 3)
    check(view.text == "one two three" && !log.lines.contains("enter"), "what has no text is not taken: \(log.lines)")
    log.allows = false
    drop(["NEW" as NSString], on: view, at: 3)
    check(view.text == "one two three", "the delegate can refuse the change")
    log.allows = true

    // The other actions.
    func propose(_ change: @escaping (UITextDropProposal) -> Void) {
        log.makesProposal = { _ in
            let made = UITextDropProposal(operation: .copy)
            change(made)
            return made
        }
    }
    propose { $0.dropAction = .replaceAll }
    drop(["NEW" as NSString], on: view, at: 3)
    check(view.text == "NEW", "a drop can replace the whole text: \(view.text!)")
    propose { $0.dropAction = .replaceSelection }
    view.text = "one two three"
    _ = view.becomeFirstResponder()
    view.selectedRange = NSRange(location: 4, length: 3)
    drop(["NEW" as NSString], on: view, at: 1)
    check(view.text == "one NEW three", "or the selection: \(view.text!)")
    propose { $0.dropPerformer = .delegate }
    drop(["NEW" as NSString], on: view, at: 1)
    check(view.text == "one NEW three" && log.lines.contains("perform 1 true"), "or leave it to the delegate: \(log.lines)")
    log.makesProposal = { _ in UITextDropProposal(operation: .forbidden) }
    drop(["NEW" as NSString], on: view, at: 1)
    check(view.text == "one NEW three" && !log.lines.contains { $0.hasPrefix("perform") }, "or be forbidden")
    log.makesProposal = nil
    view.isEditable = false
    drop(["NEW" as NSString], on: view, at: 1)
    check(view.text == "one NEW three" && !log.lines.contains { $0 != "drop ended false" }, "a view that cannot be edited takes nothing: \(log.lines)")
    view.removeFromSuperview()

    // A field takes one line. A disabled one is passed over by hit testing, but what its interaction is asked, it takes.
    let field = UITextField(frame: CGRect(x: 0, y: 100, width: 300, height: 40))
    field.text = "one two"
    field.delegate = log
    field.textDropDelegate = log
    field.isEnabled = false
    window.addSubview(field)
    field.layoutIfNeeded()
    check(field.interactions.contains { $0 === field.textDropInteraction }, "a field in a window has its drop interaction")
    log.lines = []
    if let interaction = field.textDropInteraction, let delegate = interaction.delegate {
        let session = OneTextDrop("NEW", at: place(field, 3))
        check(delegate.dropInteraction?(interaction, canHandle: session) == true, "a disabled field can take a drop")
        delegate.dropInteraction?(interaction, sessionDidEnter: session)
        check(delegate.dropInteraction?(interaction, sessionDidUpdate: session).operation == .copy, "and proposes a copy")
        delegate.dropInteraction?(interaction, performDrop: session)
        settle(0.2)
        delegate.dropInteraction?(interaction, sessionDidEnd: session)
    } else { check(false, "its interaction has a delegate") }
    check(!field.isEnabled && field.text == "oneNEW two" && log.lines.contains("perform 3 true"), "a disabled field takes a drop: \(field.text!) \(log.lines)")
    field.isEnabled = true
    field.text = "one two"
    drop(["NEW\nLINE" as NSString], on: field, at: 3)
    check(field.text == "oneNEW LINE two" && log.lines.contains("propose 3 false 2 false") && log.lines.contains("should 3+0 'NEW LINE'"), "a field keeps to one line: \(field.text!) \(log.lines)")

    // A drag of items without data, which init makes. The system's text raises for one, so this is this UIKit's own.
    func empty() -> UIDragItem { plainlyMade(UIDragItem.self) }
    func letters() -> UIDragItem { UIDragItem(itemProvider: NSItemProvider(object: "NEW" as NSString)) }
    let taker = Taker()
    window.addSubview(taker.view)
    for (items, asked, loaded, result) in [([empty()], "1 false false", [], "one two"), ([empty(), letters()], "2 true true", ["NEW"], "oneNEW two"),
                                           ([letters(), empty()], "2 true true", ["NEW"], "oneNEW two")] as [([UIDragItem], String, [String], String)] {
        let source = Elsewhere(items: items)
        window.addSubview(source.view)
        let start = CGPoint(x: 150, y: 275)
        drag(window, from: start, through: [CGPoint(x: 150, y: 260), CGPoint(x: 150, y: 150)])
        check(taker.lines == [asked, asked] && taker.loaded == loaded, "a session with an item without data: \(taker.lines) \(String(describing: taker.loaded))")
        taker.loaded = nil
        field.text = "one two"
        drag(window, from: start, through: [CGPoint(x: 150, y: 260), place(field, 3)])
        settle(0.2)
        check(field.text == result, "and dropped on a field: \(field.text!)")
        source.view.removeFromSuperview()
    }
    window.isHidden = true
}
