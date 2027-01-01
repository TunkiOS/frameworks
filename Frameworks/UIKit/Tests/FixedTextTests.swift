import UIKit

// What `fixAttributes(in:)` does to attributed text, and what a text storage does to its own by who shows it. Every value was
// recorded with UIKit on Mac Catalyst 27.0.

private let original = NSAttributedString.Key("NSOriginalFont"), attachmentKey = NSAttributedString.Key("NSAttachment")
private func named(_ name: String, _ size: CGFloat = 20) -> UIFont { UIFont(name: name, size: size) ?? .systemFont(ofSize: size) }
private func text(_ string: String, _ font: UIFont? = named("Helvetica"), _ added: [NSAttributedString.Key: Any] = [:]) -> NSAttributedString {
    var attributes = added
    if let font { attributes[.font] = font }
    return NSAttributedString(string: string, attributes: attributes)
}
private func joined(_ parts: NSAttributedString...) -> NSAttributedString {
    let result = NSMutableAttributedString()
    parts.forEach(result.append)
    return result
}
private func font(_ value: Any?) -> String { (value as? UIFont).map { "\($0.fontName)/\(Int($0.pointSize))" } ?? "nil" }

/// The runs of a text with their fonts, the fonts those are in place of, how their paragraphs are aligned and their attachments.
private func runs(_ text: NSAttributedString) -> String {
    var runs: [String] = []
    text.enumerateAttributes(in: NSRange(location: 0, length: text.length), options: []) { attributes, range, _ in
        var words = ["\(range.location),\(range.length)", font(attributes[.font])]
        if let first = attributes[original] { words.append("<\(font(first))>") }
        if let style = attributes[.paragraphStyle] as? NSParagraphStyle { words.append("aligned \(style.alignment.rawValue)") }
        if attributes[attachmentKey] != nil { words.append("attachment") }
        runs.append(words.joined(separator: " "))
    }
    return runs.joined(separator: " | ")
}

private func expect(_ name: String, _ got: String, _ wanted: String) { check(got == wanted, "QUIRK: \(name) is\n\(got)\nand not\n\(wanted)") }

private func aligned(_ alignment: NSTextAlignment) -> [NSAttributedString.Key: Any] {
    let style = NSMutableParagraphStyle()
    style.alignment = alignment
    return [.paragraphStyle: style]
}

@MainActor func runFixedAttributeTests() {
    func fixed(_ string: NSAttributedString, in range: NSRange? = nil) -> String {
        let text = NSMutableAttributedString(attributedString: string)
        text.fixAttributes(in: range ?? NSRange(location: 0, length: text.length))
        return runs(text)
    }
    expect("Han letters beside Latin", fixed(text("a漢字b")), "0,1 Helvetica/20 | 1,2 PingFangSC-Regular/20 | 3,1 Helvetica/20")
    expect("a serif font's", fixed(text("a漢字", named("Georgia"))), "0,1 Georgia/20 | 1,2 STSongti-SC-Regular/20")
    expect("a bold font's", fixed(text("a漢", named("Helvetica-Bold"))), "0,1 Helvetica-Bold/20 | 1,1 PingFangSC-Semibold/20")
    expect("emoji", fixed(text("x😀👨‍👩‍👧y")), "0,1 Helvetica/20 | 1,10 AppleColorEmoji/20 | 11,1 Helvetica/20")
    expect("text without a font", fixed(text("a漢b", nil)), "0,1 Helvetica/12 | 1,2 PingFangSC-Regular/12")
    expect("plain text without one", fixed(text("abc", nil)), "0,3 Helvetica/12")
    expect("a font that has all of it", fixed(text("abc é")), "0,5 Helvetica/20")
    expect("white space between", fixed(text("漢 字")), "0,1 PingFangSC-Regular/20 | 1,1 Helvetica/20 | 2,1 PingFangSC-Regular/20")
    expect("a part of the text", fixed(text("漢字漢字"), in: NSRange(location: 1, length: 2)), "0,1 Helvetica/20 | 1,2 PingFangSC-Regular/20 | 3,1 Helvetica/20")
    expect("a font kept already", fixed(text("a漢b", named("Helvetica"), [original: named("Georgia")])), "0,1 Helvetica/20 <Georgia/20> | 1,1 PingFangSC-Regular/20 <Georgia/20> | 2,1 Helvetica/20 <Georgia/20>")
    expect("paragraphs of two styles", fixed(joined(text("ab", named("Helvetica"), aligned(.center)), text("cd\nef", named("Helvetica"), aligned(.right)), text("gh"))), "0,5 Helvetica/20 aligned 1 | 5,4 Helvetica/20 aligned 2")
    expect("one that begins without a style", fixed(joined(text("ab"), text("cd", named("Helvetica"), aligned(.right)), text("\nef"))), "0,7 Helvetica/20")
    let attachment = NSTextAttachment()
    expect("attachments on letters", fixed(joined(text("ab", named("Helvetica"), [attachmentKey: attachment]), text("\u{FFFC}"), text("\u{FFFC}", named("Helvetica"), [attachmentKey: attachment]))), "0,3 Helvetica/20 | 3,1 Helvetica/20 attachment")
}

/// A storage that keeps its own characters.
private final class OwnStorage: NSTextStorage {
    private let kept = NSMutableAttributedString()
    override var string: String { kept.string }
    override func attributes(at location: Int, effectiveRange range: NSRangePointer?) -> [NSAttributedString.Key: Any] { kept.attributes(at: location, effectiveRange: range) }
    override func replaceCharacters(in range: NSRange, with string: String) {
        kept.replaceCharacters(in: range, with: string)
        edited(.editedCharacters, range: range, changeInLength: string.utf16.count - range.length)
    }
    override func setAttributes(_ attributes: [NSAttributedString.Key: Any]?, range: NSRange) {
        kept.setAttributes(attributes, range: range)
        edited(.editedAttributes, range: range, changeInLength: 0)
    }
}

/// The alignment of each character, or a line for one without a style.
private func alignments(_ text: NSAttributedString) -> String {
    (0..<text.length).map { ((text.attribute(.paragraphStyle, at: $0, effectiveRange: nil) as? NSParagraphStyle)?.alignment.rawValue).map { "\($0)" } ?? "-" }.joined()
}

@MainActor func runJoinedParagraphTests() {
    let helvetica = named("Helvetica")
    // Which range takes which style off, in a paragraph with three and another with two.
    let mixed = joined(text("ab", helvetica, aligned(.center)), text("cd", helvetica, aligned(.right)), text("ef\n"), text("g", helvetica, aligned(.center)), text("h", helvetica, aligned(.right)))
    let ranges = [(0, 1), (0, 2), (1, 0), (1, 1), (2, 0), (3, 0), (3, 1), (3, 5), (4, 0), (5, 2), (5, 3), (7, 0), (8, 0), (8, 1)]
    expect("the styles fixed by range", ranges.map { location, length in
        let text = NSMutableAttributedString(attributedString: mixed)
        text.fixAttributes(in: NSRange(location: location, length: length))
        return alignments(text)
    }.joined(separator: " "), "1122---12 111111112 1122---12 111111112 111111112 1122---12 112222212 112222211 112222212 1122---12 1122---11 1122---12 1122---11 1122---11")
    // Deletions, the first of which join paragraphs.
    let three = joined(text("ab\n", helvetica, aligned(.center)), text("cd\n", helvetica, aligned(.right)), text("ef"))
    for (name, make) in [("a storage", { NSTextStorage() }), ("a storage that keeps its own characters", { OwnStorage() })] as [(String, () -> NSTextStorage)] {
        expect("the styles after deletions in \(name)", [(2, 1), (5, 1), (1, 2), (2, 2), (2, 4), (0, 1), (0, 3), (6, 2), (0, 8)].map { location, length in
            let storage = make()
            storage.append(three)
            storage.deleteCharacters(in: NSRange(location: location, length: length))
            return alignments(storage)
        }.joined(separator: " "), "11111-- 1112222 1111-- 1111-- 1111 11222-- 222-- 111222 ")
    }
    for old in [false, true] {
        let view = UITextView(frame: CGRect(x: 0, y: 0, width: 300, height: 200))
        if old { _ = view.layoutManager }
        view.attributedText = three
        var seen: [String] = []
        for (location, edit) in [(3, { view.deleteBackward() }), (5, { view.deleteBackward() }), (2, { view.insertText("\n") })] as [(Int, () -> Void)] {
            view.selectedRange = NSRange(location: location, length: 0)
            edit()
            seen.append(alignments(view.textStorage))
        }
        expect("the styles after paragraphs are joined in a text view\(old ? " with TextKit 1" : "")", seen.joined(separator: " "), "11111-- 111111 1111111")
    }
}

@MainActor func runFixedStorageTests() {
    let helvetica = named("Helvetica"), all = { (text: NSAttributedString) in NSRange(location: 0, length: text.length) }
    func heights(_ manager: NSLayoutManager) -> String {
        var heights: [String] = []
        manager.enumerateLineFragments(forGlyphRange: NSRange(location: 0, length: Int(manager.numberOfGlyphs))) { rect, _, _, _, _ in heights.append(String(format: "%g", rect.height)) }
        return heights.joined(separator: " ")
    }
    // No layout manager: another font, and nothing of the first.
    let storage = NSTextStorage(attributedString: text("a漢b"))
    expect("a storage made with Han letters", runs(storage), "0,1 Helvetica/20 | 1,1 PingFangSC-Regular/20 | 2,1 Helvetica/20")
    let manager = NSLayoutManager()
    manager.addTextContainer(NSTextContainer(size: CGSize(width: 300, height: 1000)))
    storage.addLayoutManager(manager)
    expect("the same one shown", runs(storage) + " " + heights(manager), "0,1 Helvetica/20 | 1,1 PingFangSC-Regular/20 | 2,1 Helvetica/20 28")
    // With one, the first font is kept, and the line is as high as it is.
    storage.addAttribute(.font, value: helvetica, range: all(storage))
    expect("the same font set again", runs(storage) + " " + heights(manager), "0,1 Helvetica/20 | 1,1 PingFangSC-Regular/20 <Helvetica/20> | 2,1 Helvetica/20 24")
    storage.addAttribute(.font, value: named("Helvetica", 40), range: all(storage))
    expect("a larger font set", runs(storage) + " " + heights(manager), "0,1 Helvetica/40 | 1,1 PingFangSC-Regular/40 <Helvetica/40> | 2,1 Helvetica/40 48")
    storage.replaceCharacters(in: NSRange(location: 2, length: 0), with: "x")
    expect("a letter after a Han letter", runs(storage) + " " + heights(manager), "0,1 Helvetica/40 | 1,2 PingFangSC-Regular/40 <Helvetica/40> | 3,1 Helvetica/40 48")
    storage.addAttribute(.foregroundColor, value: UIColor.red, range: all(storage))
    expect("a color set", heights(manager), "48")
    storage.setAttributes([.font: helvetica], range: all(storage))
    expect("all attributes set", runs(storage) + " " + heights(manager), "0,1 Helvetica/20 | 1,1 PingFangSC-Regular/20 <Helvetica/20> | 2,2 Helvetica/20 24")
    storage.beginEditing()
    storage.addAttribute(.font, value: named("Georgia"), range: all(storage))
    let during = runs(storage)
    storage.endEditing()
    expect("fonts while the text is edited", during, "0,1 Georgia/20 | 1,1 Georgia/20 <Helvetica/20> | 2,2 Georgia/20")
    expect("and after", runs(storage), "0,1 Georgia/20 | 1,1 STSongti-SC-Regular/20 <Georgia/20> | 2,2 Georgia/20")
    if let data = try? NSKeyedArchiver.archivedData(withRootObject: storage, requiringSecureCoding: false), let reader = try? NSKeyedUnarchiver(forReadingFrom: data) {
        // AppKit's has a class of this name too, in a process that loads both.
        reader.setClass(NSTextStorage.self, forClassName: "NSTextStorage")
        guard let back = reader.decodeObject(of: NSTextStorage.self, forKey: NSKeyedArchiveRootObjectKey) else { return check(false, "a storage is read back: \(String(describing: reader.error))") }
        expect("an archive of it", runs(back), "0,1 Georgia/20 | 1,1 STSongti-SC-Regular/20 <Georgia/20> | 2,2 Georgia/20")
    } else { check(false, "a storage is archived") }
    // A text view keeps the fonts it is given until its TextKit 1 layout manager is asked for.
    let view = UITextView(frame: CGRect(x: 0, y: 0, width: 300, height: 200))
    view.font = helvetica
    view.attributedText = text("a漢b")
    expect("a text view's text", runs(view.textStorage) + " as " + runs(view.attributedText), "0,3 Helvetica/20 as 0,3 Helvetica/20")
    _ = view.layoutManager
    expect("once its layout manager is asked for", runs(view.textStorage), "0,1 Helvetica/20 | 1,1 PingFangSC-Regular/20 <Helvetica/20> | 2,1 Helvetica/20")
    view.selectedRange = NSRange(location: 2, length: 0)
    view.insertText("z")
    expect("a letter typed after the Han letter", (0..<4).map { font(view.textStorage.attribute(.font, at: $0, effectiveRange: nil)) }.joined(separator: " "), "Helvetica/20 PingFangSC-Regular/20 Helvetica/20 Helvetica/20")
    let content = NSTextContentStorage(), shown = NSTextLayoutManager()
    content.addTextLayoutManager(shown)
    content.textStorage?.setAttributedString(text("a漢b", nil))
    expect("a content storage's text", content.textStorage.map(runs) ?? "nil", "0,3 nil")
    let label = UILabel()
    label.attributedText = text("a漢b")
    expect("a label's", label.attributedText.map { font($0.attribute(.font, at: 1, effectiveRange: nil)) } ?? "nil", "Helvetica/20")
    // What the delegate is told goes over all that was changed.
    final class Delegate: NSObject, NSTextStorageDelegate {
        var told: [String] = []
        func textStorage(_ textStorage: NSTextStorage, willProcessEditing mask: NSTextStorage.EditActions, range: NSRange, changeInLength delta: Int) {
            told.append("will \(mask.rawValue) \(range.location),\(range.length) \(delta)")
        }
        func textStorage(_ textStorage: NSTextStorage, didProcessEditing mask: NSTextStorage.EditActions, range: NSRange, changeInLength delta: Int) {
            told.append("did \(mask.rawValue) \(range.location),\(range.length) \(delta)")
        }
    }
    let delegate = Delegate(), told = NSTextStorage(attributedString: text("ab\ncd"))
    told.addLayoutManager(NSLayoutManager())
    told.delegate = delegate
    told.replaceCharacters(in: NSRange(location: 1, length: 0), with: "漢")
    told.addAttributes(aligned(.right), range: NSRange(location: 4, length: 1))
    told.replaceCharacters(in: NSRange(location: 0, length: 1), with: "x")
    expect("what a delegate is told", delegate.told.joined(separator: " | ") + " " + runs(told), "will 2 1,1 1 | did 3 1,1 1 | will 1 4,1 0 | did 1 4,2 0 | will 2 0,1 0 | did 2 0,1 0 0,1 Helvetica/20 | 1,1 PingFangSC-Regular/20 <Helvetica/20> | 2,2 Helvetica/20 | 4,2 Helvetica/20 aligned 2")
}
