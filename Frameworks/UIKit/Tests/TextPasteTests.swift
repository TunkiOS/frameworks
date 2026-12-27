import Foundation
import UIKit

// What becomes of the items dropped on a text view or field: whether text keeps its attributes, and what the paste
// delegate is asked and does. What is expected is what Mac Catalyst 27.0 does when the public delegate methods of the
// drop interaction its views and fields answer are called with sessions of our own; this file passes against it as
// well as ours, but for runTextPasteWithoutDataTests.

private let menlo = UIFont(name: "Menlo-Regular", size: 14) ?? UIFont.systemFont(ofSize: 14)
private let courier = UIFont(name: "Courier", size: 20) ?? UIFont.systemFont(ofSize: 20)
private let rich = NSAttributedString(string: "RED", attributes: [.font: courier, .foregroundColor: UIColor.red, .kern: 3])

/// A drop of some items at a point of a view, the first with a local object where one is given.
private final class ItemDrop: NSObject, UIDropSession {
    let items: [UIDragItem]
    private let place: CGPoint
    init(_ objects: [any NSItemProviderWriting], local: Any?, at place: CGPoint) {
        items = objects.map { UIDragItem(itemProvider: NSItemProvider(object: $0)) }
        items.first?.localObject = local
        self.place = place
    }
    init(items: [UIDragItem], at place: CGPoint) {
        self.items = items
        self.place = place
    }
    /// The header says an item has one, but an item made with init has none.
    private func provider(of item: UIDragItem) -> NSItemProvider? { item.value(forKey: "itemProvider") as? NSItemProvider }
    let progress = Progress(totalUnitCount: 1)
    var progressIndicatorStyle = UIDropSessionProgressIndicatorStyle.none
    var localDragSession: (any UIDragSession)? { nil }
    var allowsMoveOperation: Bool { true }
    var isRestrictedToDraggingApplication: Bool { false }
    func location(in view: UIView) -> CGPoint { view.convert(place, from: nil) }
    func hasItemsConforming(toTypeIdentifiers typeIdentifiers: [String]) -> Bool {
        items.contains { item in typeIdentifiers.contains { provider(of: item)?.hasItemConformingToTypeIdentifier($0) == true } }
    }
    func canLoadObjects(ofClass aClass: any NSItemProviderReading.Type) -> Bool { items.contains { provider(of: $0)?.canLoadObject(ofClass: aClass) == true } }
    func loadObjects(ofClass aClass: any NSItemProviderReading.Type, completion: @escaping ([any NSItemProviderReading]) -> Void) -> Progress { progress }
}

private class Transformer: NSObject, UITextPasteDelegate {
    var lines: [String] = []
    var transform: (any UITextPasteItem) -> Void = { $0.setDefaultResult() }
    func textPasteConfigurationSupporting(_ textPasteConfigurationSupporting: any UITextPasteConfigurationSupporting, transform item: any UITextPasteItem) {
        lines.append("transform \(item.defaultAttributes[.font] as? UIFont == menlo)")
        transform(item)
    }
}

private final class Combiner: Transformer {
    func textPasteConfigurationSupporting(_ textPasteConfigurationSupporting: any UITextPasteConfigurationSupporting, combineItemAttributedStrings itemStrings: [NSAttributedString],
                                          for textRange: UITextRange) -> NSAttributedString {
        lines.append("combine \(itemStrings.map(\.string).joined(separator: ","))")
        return NSAttributedString(string: itemStrings.map(\.string).joined(separator: "+"), attributes: [.font: courier])
    }
}

private final class Performer: Transformer {
    func textPasteConfigurationSupporting(_ textPasteConfigurationSupporting: any UITextPasteConfigurationSupporting, performPasteOf attributedString: NSAttributedString,
                                          to textRange: UITextRange) -> UITextRange {
        guard let view = textPasteConfigurationSupporting as? any UITextInput else { return textRange }
        lines.append("perform \(attributedString.string) at \(view.offset(from: view.beginningOfDocument, to: textRange.start))")
        view.replace(textRange, withText: "<\(attributedString.string)>")
        guard let start = view.position(from: view.beginningOfDocument, offset: 1), let end = view.position(from: view.beginningOfDocument, offset: 2) else { return textRange }
        return view.textRange(from: start, to: end) ?? textRange
    }
}

private final class Changes: NSObject, UITextViewDelegate {
    var lines: [String] = []
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool { lines.append("should \(range.location) \(text)"); return true }
    func textViewDidChange(_ textView: UITextView) { lines.append("changed") }
}

/// Drops objects at the fourth edge between a text's characters.
@MainActor private func drop(_ objects: [any NSItemProviderWriting], local: Any? = nil, on text: UIView & UITextInput & UITextDroppable) -> Bool? {
    drop({ ItemDrop(objects, local: local, at: $0) }, on: text)
}

@MainActor private func drop(_ makeSession: (CGPoint) -> ItemDrop, on text: UIView & UITextInput & UITextDroppable) -> Bool? {
    guard let interaction = text.textDropInteraction, let delegate = interaction.delegate, let position = text.position(from: text.beginningOfDocument, offset: 3) else { return nil }
    let bar = text.caretRect(for: position)
    let session = makeSession(text.convert(CGPoint(x: bar.midX, y: bar.midY), to: nil))
    let takes = delegate.dropInteraction?(interaction, canHandle: session)
    delegate.dropInteraction?(interaction, sessionDidEnter: session)
    _ = delegate.dropInteraction?(interaction, sessionDidUpdate: session)
    delegate.dropInteraction?(interaction, performDrop: session)
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.4))
    delegate.dropInteraction?(interaction, sessionDidEnd: session)
    return takes
}

@MainActor private func makeView(keepsAttributes: Bool, _ delegate: (any UITextPasteDelegate)? = nil) -> UITextView {
    let view = UITextView(frame: CGRect(x: 0, y: 0, width: 300, height: 100))
    view.font = menlo
    view.allowsEditingTextAttributes = keepsAttributes
    view.text = "one two"
    view.pasteDelegate = delegate
    view.layoutIfNeeded()
    return view
}

@MainActor private func font(_ view: UITextView, _ index: Int) -> UIFont? { view.textStorage.attribute(.font, at: index, effectiveRange: nil) as? UIFont }

@MainActor func runTextPasteTests() {
    var view = makeView(keepsAttributes: false)
    _ = drop([rich], on: view)
    check(view.text == "oneRED two" && font(view, 3) == menlo && view.textStorage.attribute(.kern, at: 3, effectiveRange: nil) == nil, "text dropped on a view takes the view's looks: \(view.textStorage)")
    view = makeView(keepsAttributes: true)
    let changes = Changes()
    view.delegate = changes
    _ = drop([rich, "X" as NSString], on: view)
    check(view.text == "oneRED X two" && font(view, 3) == courier && font(view, 6) == courier && view.textStorage.attribute(.foregroundColor, at: 4, effectiveRange: nil) as? UIColor == .red
          && font(view, 9) == menlo, "and keeps its own where they may be edited: \(view.textStorage)")
    check(font(view, 7)?.pointSize == 12, "plain text beside it is in the font of text without one: \(String(describing: font(view, 7)))")
    check(changes.lines == ["should 3 RED X", "changed"], "the view's delegate is asked about the letters: \(changes.lines)")

    // What an item has as its local object goes in place of what its provider holds.
    let partly = NSMutableAttributedString(string: "AT")
    partly.append(rich)
    let locals: [(String, Any, String)] = [("a string", "LOCAL", "LOCAL"), ("attributed text", partly, "ATRED"), ("an address", URL(string: "https://a.b/c") as Any, "https://a.b/c"),
                                           ("no letters", "", ""), ("a number", 5 as NSNumber, "X")]
    for keepsAttributes in [false, true] {
        for (name, local, expected) in locals {
            view = makeView(keepsAttributes: keepsAttributes)
            _ = drop(["X" as NSString], local: local, on: view)
            check(view.text == "one\(expected) two", "\(name) as the local object: \(view.text!)")
            if local is NSAttributedString {
                check(font(view, 3) == nil && font(view, 5) == courier && view.textStorage.attribute(.kern, at: 5, effectiveRange: nil) as? Int == 3 && font(view, 8) == menlo,
                      "attributed text as the local object stays as it is: \(view.textStorage)")
            } else if expected != "X", !expected.isEmpty {
                check(font(view, 3) == menlo, "\(name) as the local object takes the view's looks: \(view.textStorage)")
            }
        }
    }
    for (name, local, expected) in locals {
        let field = UITextField(frame: CGRect(x: 0, y: 0, width: 300, height: 40))
        field.text = "one two"
        field.layoutIfNeeded()
        _ = drop(["X" as NSString], local: local, on: field)
        check(field.text == "one\(expected) two", "\(name) as the local object on a field: \(field.text!)")
    }

    // The paste delegate is asked for each item, and says what becomes of it.
    let asked = Transformer()
    view = makeView(keepsAttributes: false, asked)
    _ = drop(["X" as NSString, "Y" as NSString], on: view)
    check(view.text == "oneX Y two" && asked.lines == ["transform true", "transform true"], "the paste delegate is asked about every item: \(view.text!) \(asked.lines)")
    let picture = NSTextAttachment()
    picture.image = UIGraphicsImageRenderer(size: CGSize(width: 5, height: 5)).image { _ in }
    let results: [(String, (any UITextPasteItem) -> Void, String)] = [
        ("a string", { $0.setResult(string: "S") }, "oneS S two"), ("no result", { $0.setNoResult() }, "one two"), ("an attachment", { $0.setResult(attachment: picture) }, "one\u{FFFC} \u{FFFC} two"),
        ("a later string", { item in DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { item.setResult(string: "L") } }, "oneL L two"), ("no answer", { _ in }, "one two"),
    ]
    for (name, transform, expected) in results {
        let delegate = Transformer()
        delegate.transform = transform
        view = makeView(keepsAttributes: false, delegate)
        _ = drop(["X" as NSString, "Y" as NSString], on: view)
        check(view.text == expected, "\(name) for each item: \(view.text!)")
    }
    let dresser = Transformer()
    dresser.transform = { $0.setResult(attributedString: rich) }
    view = makeView(keepsAttributes: false, dresser)
    _ = drop(["X" as NSString], on: view)
    check(view.text == "oneRED two" && font(view, 3) == courier, "attributed text the delegate gives keeps its attributes: \(view.textStorage)")

    // What has no text is taken where the paste configuration has its type, and the delegate makes text of it.
    let namer = Transformer()
    namer.transform = { $0.setResult(string: "color") }
    view = makeView(keepsAttributes: false, namer)
    check(drop([UIColor.red], on: view) != true, "a color is not taken by itself")
    view = makeView(keepsAttributes: false, namer)
    view.pasteConfiguration = UIPasteConfiguration(acceptableTypeIdentifiers: ["com.apple.uikit.color"])
    check(drop([UIColor.red], on: view) == true && view.text == "onecolor two", "but with its type in the paste configuration: \(view.text!)")

    // It puts several texts together, and the text in the view.
    let combiner = Combiner()
    view = makeView(keepsAttributes: false, combiner)
    _ = drop(["X" as NSString, "Y" as NSString], on: view)
    check(view.text == "oneX+Y two" && font(view, 4) == courier && combiner.lines.last == "combine X,Y", "the delegate puts the texts together: \(view.text!) \(combiner.lines)")
    let performer = Performer()
    view = makeView(keepsAttributes: false, performer)
    let told = Changes()
    view.delegate = told
    _ = drop(["X" as NSString], on: view)
    check(view.text == "one<X> two" && view.selectedRange == NSRange(location: 2, length: 0) && performer.lines.last == "perform X at 3" && !told.lines.contains { $0.hasPrefix("should") },
          "or in the view, and the insertion point goes to the end of the range it gives: \(view.text!) \(view.selectedRange) \(performer.lines) \(told.lines)")

    // A field takes the letters alone.
    for (name, delegate, expected) in [("no delegate", nil, "oneRED two"), ("attributed text", dresser, "oneRED two"), ("a combined text", Combiner(), "oneRED two")] as [(String, Transformer?, String)] {
        let field = UITextField(frame: CGRect(x: 0, y: 0, width: 300, height: 40))
        field.font = menlo
        field.allowsEditingTextAttributes = true
        field.text = "one two"
        field.pasteDelegate = delegate
        field.layoutIfNeeded()
        _ = drop([rich], on: field)
        check(field.text == expected && field.attributedText?.attribute(.font, at: 3, effectiveRange: nil) as? UIFont == menlo, "a field with \(name) takes the letters: \(String(describing: field.attributedText))")
    }
    runTextPasteWithoutDataTests()
}

/// Items made with `init`, which have no provider. The system's text raises for a drop with one, so what is expected here is
/// this UIKit's own: the item gives no text but its local object's, and the others give theirs.
@MainActor private func runTextPasteWithoutDataTests() {
    func empty(_ local: Any? = nil) -> UIDragItem {
        let item = plainlyMade(UIDragItem.self)
        item.localObject = local
        return item
    }
    func letters(_ text: String) -> UIDragItem { UIDragItem(itemProvider: NSItemProvider(object: text as NSString)) }
    let drops: [(String, [UIDragItem], Bool, String)] = [
        ("an item without data", [empty()], false, "one two"), ("one before text", [empty(), letters("X")], true, "oneX two"), ("one after text", [letters("X"), empty()], true, "oneX two"),
        ("one between texts", [letters("X"), empty(), letters("Y")], true, "oneX Y two"), ("one with a string as its local object", [empty("LOCAL"), letters("X")], true, "oneLOCAL X two"),
        ("a string as a local object alone", [empty("LOCAL")], false, "one two"),
    ]
    for (name, items, taken, expected) in drops {
        for types in [nil, ["public.utf8-plain-text"]] {
            let view = makeView(keepsAttributes: false), field = UITextField(frame: CGRect(x: 0, y: 0, width: 300, height: 40))
            field.text = "one two"
            field.layoutIfNeeded()
            for text in [view, field] as [UIView & UITextInput & UITextDroppable] {
                text.pasteConfiguration = types.map { UIPasteConfiguration(acceptableTypeIdentifiers: $0) }
                let takes = drop({ ItemDrop(items: items, at: $0) }, on: text)
                let made = text.textRange(from: text.beginningOfDocument, to: text.endOfDocument).flatMap { text.text(in: $0) }
                // Only a drop the text says it takes is carried out by a drag.
                check(takes == taken && (!taken || made == expected), "\(name) dropped on a \(type(of: text)): \(String(describing: takes)) \(made ?? "")")
            }
        }
    }
    let asked = Transformer()
    var provided: [Int] = []
    asked.transform = { provided.append($0.itemProvider.registeredTypeIdentifiers.count); $0.setDefaultResult() }
    _ = drop({ ItemDrop(items: [empty(), letters("X")], at: $0) }, on: makeView(keepsAttributes: false, asked))
    check(provided.count == 2 && provided[0] == 0 && provided[1] > 0, "the paste delegate gets a provider of nothing for it: \(provided)")
}
