import Foundation
import UIKitPrivate

// The other readings of text a program or a dictation service typed, which a text view keeps as an attribute of it.

extension NSAttributedString.Key {
    /// The attribute the readings are under, whose name is the system's.
    static let textAlternatives = NSAttributedString.Key("NSTextAlternatives")
}

#if targetEnvironment(macCatalyst)
/// A text as it was typed and what else it may be: a value of AppKit's NSTextAlternatives, which UIKit is linked to here
/// but Swift cannot name in it. Foundation's secure reading of an attributed string lets values of that class in, and none
/// of a class of our own.
private func textAlternatives(_ text: String, _ others: [String], lowConfidence: Bool) -> AnyObject? {
    typealias Initializer = @convention(c) (Unmanaged<AnyObject>, Selector, NSString, NSArray) -> Unmanaged<AnyObject>?
    let selector = NSSelectorFromString("initWithPrimaryString:alternativeStrings:")
    guard let type = NSClassFromString("NSTextAlternatives"), type.instancesRespond(to: selector),
          let implementation = class_getMethodImplementation(type, selector), let empty = class_createInstance(type, 0) else { return nil }
    // An initializer takes over the object it is given and hands one back, both with a count of their own.
    let made = unsafeBitCast(implementation, to: Initializer.self)(.passRetained(empty as AnyObject), selector, text as NSString, others as NSArray)?
        .takeRetainedValue()
    typealias Setter = @convention(c) (AnyObject, Selector, Bool) -> Void
    let mark = NSSelectorFromString("setIsLowConfidence:")
    if let made, let implementation = class_getMethodImplementation(type, mark), type.instancesRespond(to: mark) {
        unsafeBitCast(implementation, to: Setter.self)(made, mark, lowConfidence)
    }
    return made
}
#else
/// A text as it was typed and what else it may be. It has the name and the archive of the class a Mac's AppKit has, which is
/// what Foundation's secure reading of an attributed string lets in.
@objc(NSTextAlternatives) final class TextAlternatives: NSObject, NSSecureCoding {
    /// The text that was typed.
    @objc let primaryString: String
    /// The other readings, the likeliest first.
    @objc let alternativeStrings: [String]
    /// Whether whoever typed the text was not sure of it.
    @objc let isLowConfidence: Bool

    init(primaryString: String, alternativeStrings: [String], isLowConfidence: Bool) {
        (self.primaryString, self.alternativeStrings, self.isLowConfidence) = (primaryString, alternativeStrings, isLowConfidence)
        super.init()
    }

    static var supportsSecureCoding: Bool { true }

    required init?(coder: NSCoder) {
        primaryString = coder.decodeObject(of: NSString.self, forKey: "NSPrimary") as String? ?? ""
        alternativeStrings = coder.decodeObject(of: [NSArray.self, NSString.self], forKey: "NSAlternatives") as? [String] ?? []
        isLowConfidence = coder.decodeObject(of: NSNumber.self, forKey: "NSLowConfidence")?.boolValue ?? false
        super.init()
    }

    /// Writes the texts as the Mac's class does (see NSTextAlternatives.swift in AppKit).
    func encode(with coder: NSCoder) {
        coder.encode(primaryString as NSString, forKey: "NSPrimary")
        coder.encode(alternativeStrings as NSArray, forKey: "NSAlternatives")
        coder.encode(nil, forKey: "NSIdentifier")
        coder.encode(NSNumber(value: isLowConfidence), forKey: "NSLowConfidence")
    }
}

private func textAlternatives(_ text: String, _ others: [String], lowConfidence: Bool) -> AnyObject? {
    TextAlternatives(primaryString: text, alternativeStrings: others, isLowConfidence: lowConfidence)
}
#endif

extension UITextView {
    /// Types text that may be read in other ways, and keeps those.
    ///
    /// QUIRK: the text has the attribute "NSTextAlternatives", whose value answers primaryString and alternativeStrings,
    /// and isLowConfidence for the style of that name; the delegate is not asked about the change but hears of it; what is typed next does not
    /// have the attribute, and a field keeps none. The value's class is NSTextAlternatives, which a secure archive of the text
    /// is read back with. Observed on Mac Catalyst 27.0, pinned by runTextAlternativeTests.
    @objc(_compatInsertText:alternatives:lowConfidence:)
    func _compatInsertText(_ text: String, alternatives: [String], lowConfidence: Bool) {
        guard !text.isEmpty, !alternatives.isEmpty else { return insertText(text) }
        var attributes = typingAttributes
        attributes[.textAlternatives] = textAlternatives(text, alternatives, lowConfidence: lowConfidence)
        apply(input.editing.insert(text), attributed: NSAttributedString(string: text, attributes: attributes))
    }

    /// Takes the other readings from the word just typed in or deleted from.
    ///
    /// QUIRK: a letter typed at the end of a word, in it or before it, or deleted there, makes its readings wrong, and they
    /// go from the whole word; a space, a mark or a new word after it leaves them, and so does a change that is not typed,
    /// or one before the word. Observed with 18 characters typed after a word and deletions around one on Mac Catalyst
    /// 27.0, pinned by TypedWordTests and runTextAlternativeTests.
    @nonobjc final func forgetAlternatives() {
        let storage = textView.storage, caret = input.editing.selection.location
        // Most texts have none, and are not read through for a word.
        guard storage.length > 0 else { return }
        var found = false
        storage.enumerateAttribute(.textAlternatives, in: NSRange(location: 0, length: storage.length)) { value, _, stop in
            if value != nil { (found, stop.pointee) = (true, true) }
        }
        guard found, let word = TypedWord.span(before: caret, in: storage.string) else { return }
        storage.removeAttribute(.textAlternatives, range: NSRange(location: word.location, length: word.length))
    }
}
