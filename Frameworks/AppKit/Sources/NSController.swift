#if os(macOS)
import Foundation

// The controllers of bindings: an object controller holds its content, an
// array controller its arranged objects (sorted by its sort descriptors and
// filtered by its predicate) and selection, a tree controller its nodes, and
// the user defaults controller the defaults, by key path "values.<key>".
// Views bound to them follow their keys through key-value observing.

@objc @implementation
extension NSController {
    /// The editors with edits pending, in the order they began.
    private var controllerEditors: [NSObject] = []

    /// Makes a controller with no editors.
    @objc override init() { super.init() }

    /// Makes a controller from an archive, which holds nothing of its own.
    @objc public required init?(coder: NSCoder) { super.init() }

    /// Archives nothing of its own.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}

    /// Registers the editor, once.
    @objc(objectDidBeginEditing:) func objectDidBeginEditing(_ editor: any NSEditor) {
        guard let object = editor as? NSObject, !controllerEditors.contains(where: { $0 === object }) else { return }
        willChangeValue(forKey: "editing")
        controllerEditors.append(object)
        didChangeValue(forKey: "editing")
    }

    /// Forgets the editor.
    @objc(objectDidEndEditing:) func objectDidEndEditing(_ editor: any NSEditor) {
        guard let object = editor as? NSObject, controllerEditors.contains(where: { $0 === object }) else { return }
        willChangeValue(forKey: "editing")
        controllerEditors.removeAll { $0 === object }
        didChangeValue(forKey: "editing")
    }

    /// Has each editor throw its edits away.
    @objc func discardEditing() {
        for editor in controllerEditors { (editor as? NSEditor)?.discardEditing() }
    }

    /// Has each editor apply its edits, stopping at the first that cannot.
    @objc func commitEditing() -> Bool {
        for editor in controllerEditors {
            guard let editor = editor as? NSEditor else { continue }
            if !editor.commitEditing() { return false }
        }
        return true
    }

    /// Commits, then sends the delegate `editor:didCommit:contextInfo:` (or the selector given) with the outcome.
    @objc(commitEditingWithDelegate:didCommitSelector:contextInfo:)
    func commitEditing(withDelegate delegate: Any?, didCommit didCommitSelector: Selector?, contextInfo: UnsafeMutableRawPointer?) {
        let committed = commitEditing()
        guard let delegate = delegate as AnyObject as? NSObject, let didCommitSelector, delegate.responds(to: didCommitSelector),
              let implementation = delegate.method(for: didCommitSelector) else { return }
        typealias Callback = @convention(c) (AnyObject, Selector, AnyObject, ObjCBool, UnsafeMutableRawPointer?) -> Void
        unsafeBitCast(implementation, to: Callback.self)(delegate, didCommitSelector, self, ObjCBool(committed), contextInfo)
    }

    /// Commits the edits; no error is given when an editor refuses.
    @objc(commitEditingAndReturnError:) func commitEditingWithoutPresentingError() throws {
        if !commitEditing() { throw NSError(domain: NSCocoaErrorDomain, code: NSValidationErrorMinimum) }
    }

    /// Whether any editor has edits pending.
    @objc(editing) var isEditing: Bool {
        @objc(isEditing) get { !controllerEditors.isEmpty }
    }
}
#endif
