import Foundation
import UIKit

// What programs that change the text of fields and text views get, and whom it is told. Every expected line was written by the same
// code over the system's UIKit on Mac Catalyst 27.0.

/// What a field and a text view have, and whom they told, after a program changed their text while they are edited and while not.
@MainActor func insertedTextLines(_ window: UIWindow) -> [String] {
    var lines: [String] = []
    for edited in [false, true] {
        for refusing in [false, true] {
            let listener = TextListener(), field = UITextField(frame: CGRect(x: 0, y: 0, width: 200, height: 30)), view = UITextView(frame: CGRect(x: 0, y: 40, width: 200, height: 90))
            listener.refuses = refusing
            field.delegate = listener
            view.delegate = listener
            field.addTarget(listener, action: #selector(TextListener.changed), for: .editingChanged)
            field.addTarget(listener, action: #selector(TextListener.exited), for: .editingDidEndOnExit)
            field.addTarget(listener, action: #selector(TextListener.acted), for: .primaryActionTriggered)
            window.rootViewController!.view.addSubview(field)
            window.rootViewController!.view.addSubview(view)
            func add(_ name: String, _ text: String?) {
                lines.append("\(edited ? "edited" : "at rest")\(refusing ? ", refused" : "") \(name): \(text!.debugDescription) told \(listener.told)")
                listener.told = []
            }
            if edited { field.becomeFirstResponder() }
            listener.told = []
            for text in ["ab", "c", "\r", "x\ny\r\n", "\n\n", "\u{2028}"] {
                field.insertText(text)
                add("field \(text.debugDescription)", field.text)
            }
            field.deleteBackward()
            add("field deleted", field.text)
            for text in ["hello", "hello", "hi", ""] {
                field.text = text
                add("field set", field.text)
            }
            composeText(in: field) { add("field \($0)", field.text) }
            field.text = ""
            field.insertText("\n")
            add("field returned, editing \(field.isEditing)", field.text)
            if edited { view.becomeFirstResponder() }
            listener.told = []
            for text in ["ab", "\n", "c"] {
                view.insertText(text)
                add("view \(text.debugDescription)", view.text)
            }
            view.deleteBackward()
            add("view deleted", view.text)
            for text in ["hello", "hello", "hi", ""] {
                view.text = text
                add("view set", view.text)
            }
            composeText(in: view) { add("view \($0)", view.text) }
            view.resignFirstResponder()
            field.removeFromSuperview()
            view.removeFromSuperview()
        }
    }
    return lines
}

/// Replaces all the text, marks some, keeps it and inserts nothing, calling back after each.
@MainActor func composeText(in input: UITextInput, _ done: (String) -> Void) {
    input.replace(input.textRange(from: input.beginningOfDocument, to: input.endOfDocument)!, withText: "q\n")
    done("replaced")
    input.setMarkedText("m\n", selectedRange: NSRange(location: 1, length: 0))
    done("marked")
    input.unmarkText()
    done("unmarked")
    input.insertText("")
    done("given nothing")
}

/// A delegate that may refuse every change, and the field's events.
final class TextListener: NSObject, UITextFieldDelegate, UITextViewDelegate {
    var told: [String] = []
    var refuses = false
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool { told.append("asked"); return !refuses }
    func textFieldDidChangeSelection(_ textField: UITextField) { told.append("selection") }
    func textViewDidChangeSelection(_ textView: UITextView) { told.append("selection") }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool { told.append("return"); return !refuses }
    func textFieldDidEndEditing(_ textField: UITextField) { told.append("ended") }
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool { told.append("asked"); return !refuses }
    func textViewDidChange(_ textView: UITextView) { told.append("changed") }
    @objc func changed() { told.append("changed") }
    @objc func exited() { told.append("exit") }
    @objc func acted() { told.append("action") }
}

@MainActor func runInsertedTextTests() {
    let window = placeWindow()
    checkPlaces(insertedTextLines(window), [
        "at rest field \"ab\": \"ab\" told [\"selection\", \"changed\"]",
        "at rest field \"c\": \"abc\" told [\"selection\", \"changed\"]",
        "at rest field \"\\r\": \"abc \" told [\"selection\", \"changed\"]",
        "at rest field \"x\\ny\\r\\n\": \"abc x y \" told [\"selection\", \"changed\"]",
        "at rest field \"\\n\\n\": \"abc x y   \" told [\"selection\", \"changed\"]",
        "at rest field \" \": \"abc x y    \" told [\"selection\", \"changed\"]",
        "at rest field deleted: \"abc x y   \" told [\"selection\", \"changed\"]",
        "at rest field set: \"hello\" told []",
        "at rest field set: \"hello\" told []",
        "at rest field set: \"hi\" told []",
        "at rest field set: \"\" told []",
        "at rest field replaced: \"q \" told [\"selection\", \"changed\"]",
        "at rest field marked: \"q m \" told [\"selection\", \"changed\"]",
        "at rest field unmarked: \"q m \" told [\"selection\", \"selection\", \"changed\"]",
        "at rest field given nothing: \"q m \" told [\"changed\"]",
        "at rest field returned, editing false: \"\" told [\"exit\", \"action\"]",
        "at rest view \"ab\": \"ab\" told [\"selection\", \"changed\"]",
        "at rest view \"\\n\": \"ab\\n\" told [\"selection\", \"changed\"]",
        "at rest view \"c\": \"ab\\nc\" told [\"selection\", \"changed\"]",
        "at rest view deleted: \"ab\\n\" told [\"selection\", \"changed\"]",
        "at rest view set: \"hello\" told [\"selection\"]",
        "at rest view set: \"hello\" told []",
        "at rest view set: \"hi\" told [\"selection\"]",
        "at rest view set: \"\" told [\"selection\"]",
        "at rest view replaced: \"q\\n\" told [\"selection\", \"changed\"]",
        "at rest view marked: \"q\\nm\\n\" told [\"selection\", \"changed\"]",
        "at rest view unmarked: \"q\\nm\\n\" told [\"selection\", \"selection\", \"changed\"]",
        "at rest view given nothing: \"q\\nm\\n\" told [\"changed\"]",
        "at rest, refused field \"ab\": \"ab\" told [\"selection\", \"changed\"]",
        "at rest, refused field \"c\": \"abc\" told [\"selection\", \"changed\"]",
        "at rest, refused field \"\\r\": \"abc \" told [\"selection\", \"changed\"]",
        "at rest, refused field \"x\\ny\\r\\n\": \"abc x y \" told [\"selection\", \"changed\"]",
        "at rest, refused field \"\\n\\n\": \"abc x y   \" told [\"selection\", \"changed\"]",
        "at rest, refused field \" \": \"abc x y    \" told [\"selection\", \"changed\"]",
        "at rest, refused field deleted: \"abc x y   \" told [\"selection\", \"changed\"]",
        "at rest, refused field set: \"hello\" told []",
        "at rest, refused field set: \"hello\" told []",
        "at rest, refused field set: \"hi\" told []",
        "at rest, refused field set: \"\" told []",
        "at rest, refused field replaced: \"q \" told [\"selection\", \"changed\"]",
        "at rest, refused field marked: \"q m \" told [\"selection\", \"changed\"]",
        "at rest, refused field unmarked: \"q m \" told [\"selection\", \"selection\", \"changed\"]",
        "at rest, refused field given nothing: \"q m \" told [\"changed\"]",
        "at rest, refused field returned, editing false: \"\" told [\"exit\", \"action\"]",
        "at rest, refused view \"ab\": \"ab\" told [\"selection\", \"changed\"]",
        "at rest, refused view \"\\n\": \"ab\\n\" told [\"selection\", \"changed\"]",
        "at rest, refused view \"c\": \"ab\\nc\" told [\"selection\", \"changed\"]",
        "at rest, refused view deleted: \"ab\\n\" told [\"selection\", \"changed\"]",
        "at rest, refused view set: \"hello\" told [\"selection\"]",
        "at rest, refused view set: \"hello\" told []",
        "at rest, refused view set: \"hi\" told [\"selection\"]",
        "at rest, refused view set: \"\" told [\"selection\"]",
        "at rest, refused view replaced: \"q\\n\" told [\"selection\", \"changed\"]",
        "at rest, refused view marked: \"q\\nm\\n\" told [\"selection\", \"changed\"]",
        "at rest, refused view unmarked: \"q\\nm\\n\" told [\"selection\", \"selection\", \"changed\"]",
        "at rest, refused view given nothing: \"q\\nm\\n\" told [\"changed\"]",
        "edited field \"ab\": \"ab\" told [\"selection\", \"changed\"]",
        "edited field \"c\": \"abc\" told [\"selection\", \"changed\"]",
        "edited field \"\\r\": \"abc \" told [\"selection\", \"changed\"]",
        "edited field \"x\\ny\\r\\n\": \"abc x y \" told [\"selection\", \"changed\"]",
        "edited field \"\\n\\n\": \"abc x y   \" told [\"selection\", \"changed\"]",
        "edited field \" \": \"abc x y    \" told [\"selection\", \"changed\"]",
        "edited field deleted: \"abc x y   \" told [\"selection\", \"changed\"]",
        "edited field set: \"hello\" told [\"selection\"]",
        "edited field set: \"hello\" told []",
        "edited field set: \"hi\" told [\"selection\"]",
        "edited field set: \"\" told [\"selection\"]",
        "edited field replaced: \"q \" told [\"selection\", \"changed\"]",
        "edited field marked: \"q m \" told [\"selection\", \"changed\"]",
        "edited field unmarked: \"q m \" told [\"selection\", \"selection\", \"changed\"]",
        "edited field given nothing: \"q m \" told [\"changed\"]",
        "edited field returned, editing false: \"\" told [\"selection\", \"exit\", \"action\", \"ended\"]",
        "edited view \"ab\": \"ab\" told [\"selection\", \"changed\"]",
        "edited view \"\\n\": \"ab\\n\" told [\"selection\", \"changed\"]",
        "edited view \"c\": \"ab\\nc\" told [\"selection\", \"changed\"]",
        "edited view deleted: \"ab\\n\" told [\"selection\", \"changed\"]",
        "edited view set: \"hello\" told [\"selection\"]",
        "edited view set: \"hello\" told []",
        "edited view set: \"hi\" told [\"selection\"]",
        "edited view set: \"\" told [\"selection\"]",
        "edited view replaced: \"q\\n\" told [\"selection\", \"changed\"]",
        "edited view marked: \"q\\nm\\n\" told [\"selection\", \"changed\"]",
        "edited view unmarked: \"q\\nm\\n\" told [\"selection\", \"selection\", \"changed\"]",
        "edited view given nothing: \"q\\nm\\n\" told [\"changed\"]",
        "edited, refused field \"ab\": \"ab\" told [\"selection\", \"changed\"]",
        "edited, refused field \"c\": \"abc\" told [\"selection\", \"changed\"]",
        "edited, refused field \"\\r\": \"abc \" told [\"selection\", \"changed\"]",
        "edited, refused field \"x\\ny\\r\\n\": \"abc x y \" told [\"selection\", \"changed\"]",
        "edited, refused field \"\\n\\n\": \"abc x y   \" told [\"selection\", \"changed\"]",
        "edited, refused field \" \": \"abc x y    \" told [\"selection\", \"changed\"]",
        "edited, refused field deleted: \"abc x y   \" told [\"selection\", \"changed\"]",
        "edited, refused field set: \"hello\" told [\"selection\"]",
        "edited, refused field set: \"hello\" told []",
        "edited, refused field set: \"hi\" told [\"selection\"]",
        "edited, refused field set: \"\" told [\"selection\"]",
        "edited, refused field replaced: \"q \" told [\"selection\", \"changed\"]",
        "edited, refused field marked: \"q m \" told [\"selection\", \"changed\"]",
        "edited, refused field unmarked: \"q m \" told [\"selection\", \"selection\", \"changed\"]",
        "edited, refused field given nothing: \"q m \" told [\"changed\"]",
        "edited, refused field returned, editing false: \"\" told [\"selection\", \"exit\", \"action\", \"ended\"]",
        "edited, refused view \"ab\": \"ab\" told [\"selection\", \"changed\"]",
        "edited, refused view \"\\n\": \"ab\\n\" told [\"selection\", \"changed\"]",
        "edited, refused view \"c\": \"ab\\nc\" told [\"selection\", \"changed\"]",
        "edited, refused view deleted: \"ab\\n\" told [\"selection\", \"changed\"]",
        "edited, refused view set: \"hello\" told [\"selection\"]",
        "edited, refused view set: \"hello\" told []",
        "edited, refused view set: \"hi\" told [\"selection\"]",
        "edited, refused view set: \"\" told [\"selection\"]",
        "edited, refused view replaced: \"q\\n\" told [\"selection\", \"changed\"]",
        "edited, refused view marked: \"q\\nm\\n\" told [\"selection\", \"changed\"]",
        "edited, refused view unmarked: \"q\\nm\\n\" told [\"selection\", \"selection\", \"changed\"]",
        "edited, refused view given nothing: \"q\\nm\\n\" told [\"changed\"]",
    ])
    window.isHidden = true
}
