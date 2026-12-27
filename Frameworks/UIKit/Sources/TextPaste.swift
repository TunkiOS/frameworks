import Foundation
import UIKitPrivate

// What becomes of the items dropped on a text field or view: the text each stands for, what a paste delegate makes of
// them, and how they are put together. Observed on Mac Catalyst 27.0 by calling the public delegate methods of the
// interaction the system's fields and views answer drops with, with sessions of our own; pinned by runTextPasteTests.

/// One dropped item on its way to being text. The paste delegate may answer for it later, and on any thread.
final class TextPasteItem: NSObject, UITextPasteItem {
    let itemProvider: NSItemProvider
    let localObject: Any?
    let defaultAttributes: [NSAttributedString.Key: Any]
    private let keepsAttributes: Bool
    private let lock = NSLock()
    /// Takes the text, or nil where there is none; the first answer counts.
    private var completion: ((NSAttributedString?) -> Void)?

    init(_ item: UIDragItem, attributes: [NSAttributedString.Key: Any], keepsAttributes: Bool, _ completion: @escaping (NSAttributedString?) -> Void) {
        itemProvider = item.itemRecord.provider ?? NSItemProvider()
        localObject = item.localObject
        defaultAttributes = attributes
        self.keepsAttributes = keepsAttributes
        self.completion = completion
    }

    private func answer(_ text: NSAttributedString?) {
        lock.lock()
        let waiting = completion
        completion = nil
        lock.unlock()
        waiting?(text)
    }

    /// Text that looks like the text it goes into.
    private func plain(_ text: String?) -> NSAttributedString? { text.map { NSAttributedString(string: $0, attributes: defaultAttributes) } }

    /// Text whose parts without a font have the one text is drawn in without one.
    private func withFonts(_ text: NSAttributedString) -> NSAttributedString {
        let made = NSMutableAttributedString(attributedString: text)
        text.enumerateAttribute(.font, in: NSRange(location: 0, length: text.length), options: []) { font, range, _ in
            if font == nil { made.addAttribute(.font, value: textKitDefaultFont(), range: range) }
        }
        return made
    }

    func setResult(string: String) { answer(plain(string)) }
    func setResult(attributedString string: NSAttributedString) { answer(string) }
    func setResult(attachment textAttachment: NSTextAttachment) { answer(NSAttributedString(attachment: textAttachment)) }
    func setNoResult() { answer(nil) }

    /// Loads the text the item has.
    /// QUIRK: a text keeps its own attributes only where a person may change those of the text it goes into, and plain
    /// text is then in the font a string without attributes has. An address is written out.
    /// QUIRK: a string, an attributed string or an address the item has as its local object goes in place of what its
    /// provider holds. An attributed string stays exactly as it is, without a font where it has none, whether or not a
    /// person may change attributes; a string and an address look like the text they go into. Observed as the rest of
    /// this file, pinned by runTextPasteTests.
    func setDefaultResult() {
        switch localObject {
        case let local as NSAttributedString: return answer(local)
        case let local as String: return answer(plain(local))
        case let local as URL: return answer(plain(local.absoluteString))
        default: break
        }
        if keepsAttributes, itemProvider.canLoadObject(ofClass: NSAttributedString.self) {
            _ = itemProvider.loadObject(ofClass: NSAttributedString.self) { [self] object, _ in answer((object as? NSAttributedString).map(withFonts)) }
        } else if itemProvider.canLoadObject(ofClass: NSString.self) {
            _ = itemProvider.loadObject(ofClass: NSString.self) { [self] object, _ in answer(plain(object as? String)) }
        } else if itemProvider.canLoadObject(ofClass: NSURL.self) {
            _ = itemProvider.loadObject(ofClass: NSURL.self) { [self] object, _ in answer(plain((object as? URL)?.absoluteString)) }
        } else {
            answer(nil)
        }
    }
}

extension DraggableText {
    private var pasteConfigured: any UITextPasteConfigurationSupporting { self }

    /// Loads the text of the items, in their order; what has none is left out. The paste delegate is asked about every
    /// item, those that hold no text included.
    func pastedTexts(of items: [UIDragItem], _ completion: @escaping ([NSAttributedString]) -> Void) {
        let group = DispatchGroup(), lock = NSLock()
        var texts: [Int: NSAttributedString] = [:]
        for (index, item) in items.enumerated() {
            group.enter()
            let asked = TextPasteItem(item, attributes: pasteAttributes, keepsAttributes: allowsEditingTextAttributes) { text in
                lock.lock()
                texts[index] = text
                lock.unlock()
                group.leave()
            }
            if dragExtras.pasteDelegate?.textPasteConfigurationSupporting?(pasteConfigured, transform: asked) == nil { asked.setDefaultResult() }
        }
        group.notify(queue: .main) { completion(texts.sorted { $0.key < $1.key }.map(\.value)) }
    }

    /// The texts as one: what the paste delegate makes of them, or else all of them with a space after each but the last.
    /// QUIRK: the space looks like the text before it.
    func combined(_ texts: [NSAttributedString], for range: UITextRange) -> NSAttributedString {
        if let made = dragExtras.pasteDelegate?.textPasteConfigurationSupporting?(pasteConfigured, combineItemAttributedStrings: texts, for: range) { return made }
        let result = NSMutableAttributedString()
        for text in texts {
            if result.length > 0 {
                var attributes = result.attributes(at: result.length - 1, effectiveRange: nil)
                attributes[TextKeys.attachment] = nil
                result.append(NSAttributedString(string: " ", attributes: attributes))
            }
            result.append(text)
        }
        return result
    }

    /// Has the paste delegate put a text in, where it does that itself, and gives the range it says the text is in.
    func pasteByDelegate(_ text: NSAttributedString, to range: UITextRange) -> UITextRange? {
        dragExtras.pasteDelegate?.textPasteConfigurationSupporting?(pasteConfigured, performPasteOf: text, to: range)
    }
}
