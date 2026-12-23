import Foundation
import UIKit

// Behavior of UIResponder as the documentation describes it, checked by a
// program built against the framework's headers and swiftmodule only.

nonisolated(unsafe) var failures = 0
func check(_ condition: @autoclosure () -> Bool, _ message: String, line: Int = #line) {
    if !condition() { print("FAIL line \(line): \(message)"); failures += 1 }
}

final class Link: UIResponder {
    var parent: UIResponder?
    var accepts = true
    var releases = true
    var manager: UndoManager?
    var copied = 0
    override var next: UIResponder? { parent }
    override var canBecomeFirstResponder: Bool { accepts }
    override var canResignFirstResponder: Bool { releases }
    override var undoManager: UndoManager? { manager ?? super.undoManager }
    override func copy(_ sender: Any?) { copied += 1 }
}

class Generic<Value>: UIResponder {
    var value: Value?
    var log: [String] = []
    override var canBecomeFirstResponder: Bool { true }
    override func selectAll(_ sender: Any?) { log.append("selectAll") }
}

func runResponderTests() {
    // A plain responder has no next responder and does not take focus.
    let plain = UIResponder()
    check(plain.next == nil, "a plain responder has no next responder")
    check(!plain.canBecomeFirstResponder, "a plain responder cannot become first responder")
    check(!plain.becomeFirstResponder(), "becomeFirstResponder fails when it cannot")
    check(!plain.isFirstResponder, "and it is not first responder")
    check(plain.canResignFirstResponder, "a responder can resign by default")
    check(plain.resignFirstResponder(), "resigning when not first responder succeeds")

    // Becoming first responder, and handing it over.
    let a = Link(), b = Link()
    check(a.becomeFirstResponder() && a.isFirstResponder, "a accepts focus")
    check(a.becomeFirstResponder(), "asking again is a success")
    check(b.becomeFirstResponder() && b.isFirstResponder && !a.isFirstResponder, "b takes focus from a")
    b.releases = false
    check(!a.becomeFirstResponder() && b.isFirstResponder && !a.isFirstResponder, "a responder that cannot resign keeps focus")
    b.releases = true
    check(b.resignFirstResponder() && !b.isFirstResponder, "resigning gives focus up")
    a.accepts = false
    check(!a.becomeFirstResponder(), "a responder that cannot become first responder is refused")

    // Actions go to the first responder on the chain that implements them.
    let leaf = Link(), middle = Link(), root = Link()
    leaf.parent = middle; middle.parent = root
    check(leaf.target(forAction: #selector(UIResponder.copy(_:)), withSender: nil) as AnyObject === leaf, "leaf implements copy:")
    check(leaf.target(forAction: Selector(("noSuchActionAnywhere:")), withSender: nil) == nil, "no responder implements it")
    // QUIRK: the standard editing actions count only when a subclass implements them, as UIResponder has none of
    // its own; observed on Mac Catalyst 27.0.
    check(!leaf.canPerformAction(#selector(UIResponder.paste(_:)), withSender: nil), "paste: needs an implementation of its own")
    check(leaf.canPerformAction(#selector(UIResponder.copy(_:)), withSender: nil), "copy: is implemented by the class")
    check(!leaf.canPerformAction(Selector(("noSuchActionAnywhere:")), withSender: nil), "an unknown action is refused")

    // The undo manager is the nearest one up the chain.
    let manager = UndoManager()
    check(leaf.undoManager == nil, "no undo manager on the chain")
    root.manager = manager
    check(leaf.undoManager === manager, "the nearest undo manager is found through the chain")

    // The editing actions do nothing in a plain responder.
    plain.copy(nil); plain.cut(nil); plain.paste(nil); plain.delete(nil); plain.select(nil); plain.selectAll(nil)
    leaf.copy(nil)
    check(leaf.copied == 1, "an override of copy: is called")

    // Subclasses in Swift, generic ones included, lay out and dispatch correctly.
    let generic = Generic<[String: Int]>()
    generic.value = ["a": 1]
    generic.selectAll(nil)
    check(generic.log == ["selectAll"] && generic.value?["a"] == 1, "a generic subclass keeps its own state")
    check(generic.becomeFirstResponder() && generic.isFirstResponder, "a generic subclass takes focus")
    check((generic as UIResponder).responds(to: #selector(UIResponder.selectAll(_:))), "selectors are visible to the runtime")
}
