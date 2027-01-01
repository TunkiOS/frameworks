import Foundation
import UIKit

// The other readings of typed text, which a text view keeps as an attribute. The values were recorded on Mac Catalyst
// 27.0, in an application with a window.

private final class Listener: NSObject, UITextViewDelegate {
    var lines: [String] = []
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool { lines.append("should '\(text)'"); return false }
    func textViewDidChangeSelection(_ textView: UITextView) { lines.append("selected \(textView.selectedRange.location)") }
    func textViewDidChange(_ textView: UITextView) { lines.append("changed") }
}

@MainActor
func runTextAlternativeTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    window.makeKeyAndVisible()
    /// The text, and each part with other readings: where it is, what was typed and what else it may be.
    func readings(_ text: NSAttributedString) -> String {
        var found = "\(text.string)|"
        text.enumerateAttribute(NSAttributedString.Key("NSTextAlternatives"), in: NSRange(location: 0, length: text.length)) { value, range, _ in
            guard let value = value as? NSObject else { return }
            let others = value.value(forKey: "alternativeStrings") as? [String] ?? []
            found += " \(range.location)+\(range.length) \(value.value(forKey: "primaryString") ?? "")/\(others.joined(separator: ","))"
        }
        return found
    }
    func expect(_ expected: String, _ what: String, style: UITextAlternativeStyle = .none, _ change: (UITextView) -> Void) {
        let view = UITextView(frame: CGRect(x: 0, y: 0, width: 300, height: 100))
        window.addSubview(view)
        view.becomeFirstResponder()
        view.insertText("one ")
        view.insertText("two", alternatives: ["too", "to"], style: style)
        change(view)
        let found = readings(view.attributedText)
        check(found == expected, "\(what): \(found), not \(expected)")
        view.removeFromSuperview()
    }
    let kept = "4+3 two/too,to"
    expect("one two| \(kept)", "the readings") { check($0.selectedRange == NSRange(location: 7, length: 0), "the insertion point is after the text") }
    expect("one two| \(kept)", "the style changes nothing", style: .lowConfidence) { _ in }
    for mark in [" ", "\n", ".", "-", "a b"] as [String] {
        expect(mark == "a b" ? "one twoa b| \(kept)" : "one two\(mark)| \(kept)", "what ends a word, typed after it") { $0.insertText(mark) }
    }
    expect("one twoX|", "a letter typed after it") { $0.insertText("X") }
    expect("one tXwo|", "one typed in it") { $0.selectedRange = NSRange(location: 5, length: 0); $0.insertText("X") }
    expect("one Xtwo|", "one typed before it") { $0.selectedRange = NSRange(location: 4, length: 0); $0.insertText("X") }
    expect("one tw|", "its last letter deleted") { $0.deleteBackward() }
    expect("one wo| 4+2 two/too,to", "its first letter deleted") { $0.selectedRange = NSRange(location: 5, length: 0); $0.deleteBackward() }
    expect("onetwo|", "the space before it deleted") { $0.selectedRange = NSRange(location: 4, length: 0); $0.deleteBackward() }
    expect("one too|", "another word typed over it") { $0.selectedRange = NSRange(location: 4, length: 3); $0.insertText("too") }
    expect("one tWo| 4+1 two/too,to 6+1 two/too,to", "a letter replaced by the program") { view in
        guard let start = view.position(from: view.beginningOfDocument, offset: 5), let end = view.position(from: start, offset: 1),
              let range = view.textRange(from: start, to: end) else { return }
        view.replace(range, withText: "W")
    }
    expect("one twofour| \(kept) 7+4 four/for", "two texts") { $0.insertText("four", alternatives: ["for"], style: .none) }
    expect("sea| 0+3 sea/see", "in place of the selection") { $0.selectedRange = NSRange(location: 0, length: 7); $0.insertText("sea", alternatives: ["see"], style: .none) }
    expect("one two z| \(kept)", "no readings given") { $0.insertText(" z", alternatives: [], style: .none) }
    expect("one two| \(kept)", "taken back and put back") { $0.undoManager?.undo(); check($0.text == "", "nothing is left: \($0.text!)"); $0.undoManager?.redo() }

    // The delegate hears of the change and is not asked.
    let listener = Listener()
    expect("one twodee| \(kept) 7+3 dee/d", "with a delegate that refuses") { view in
        view.delegate = listener
        view.insertText("dee", alternatives: ["d"], style: .none)
        check(listener.lines == ["selected 10", "changed"], "what it hears: \(listener.lines)")
    }
    // The readings go into an archive of the text and out of it.
    expect("one two| \(kept)", "an archive") { view in
        do {
            let data = try NSKeyedArchiver.archivedData(withRootObject: view.attributedText!, requiringSecureCoding: true)
            let read = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSAttributedString.self, from: data)
            check(read.map(readings) == "one two| \(kept)", "what is read back: \(read.map(readings) ?? "nothing")")
            // The system's names, which its own UIKit reads.
            let list = try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any], objects = list?["$objects"] as? [Any] ?? []
            let values = objects.compactMap { $0 as? [String: Any] }
            check(values.contains { $0["$classname"] as? String == "NSTextAlternatives" } && values.contains { $0["NSPrimary"] != nil && $0["NSAlternatives"] != nil },
                  "the names in the archive: \(values.compactMap { $0["$classname"] })")
        } catch { check(false, "a secure archive: \(error)") }
    }

    // The archive, and the value, say whether the text was typed with low confidence.
    for (style, mark) in [(UITextAlternativeStyle.none, false), (.lowConfidence, true)] {
        expect("one two| \(kept)", "an archive of a style", style: style) { view in
            guard let data = try? NSKeyedArchiver.archivedData(withRootObject: view.attributedText!, requiringSecureCoding: true),
                  let read = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSAttributedString.self, from: data) else { check(false, "a secure archive"); return }
            for (text, name) in [(view.attributedText!, "typed"), (read, "read back")] {
                let value = text.attribute(NSAttributedString.Key("NSTextAlternatives"), at: 4, effectiveRange: nil) as? NSObject
                check(value?.value(forKey: "isLowConfidence") as? Bool == mark, "QUIRK: text of style \(style.rawValue), \(name): \(String(describing: value))")
            }
            let list = (try? PropertyListSerialization.propertyList(from: data, format: nil)) as? [String: Any], objects = list?["$objects"] as? [Any] ?? []
            let marks = objects.compactMap { ($0 as? [String: Any])?["NSLowConfidence"] }.map { value -> Bool? in
                if let value = value as? Bool { return value }
                // The value is an object of its own, which a reference names by its place.
                guard let place = "\(value)".components(separatedBy: "value = ").last.flatMap({ Int($0.prefix { $0.isNumber }) }), objects.indices.contains(place) else { return nil }
                return objects[place] as? Bool
            }
            check(marks == [mark], "QUIRK: the archive of text of style \(style.rawValue): \(marks)")
        }
    }

    let field = UITextField(frame: CGRect(x: 0, y: 120, width: 300, height: 40))
    window.addSubview(field)
    field.insertText("two", alternatives: ["too"], style: .none)
    check(field.attributedText.map(readings) == "two|", "a field keeps none: \(field.attributedText.map(readings) ?? "")")
    window.isHidden = true
}
