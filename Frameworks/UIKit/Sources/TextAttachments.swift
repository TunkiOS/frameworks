import Foundation
import CoreGraphics
import CoreText
import UIKitPrivate

// Attachments in laid out text: the room each takes on its line, which
// CoreText learns from a run delegate, their pictures, and the views a text
// view shows in the place of those whose file type has a view provider.

/// The room an attachment takes, as CoreText's run delegate asks for it.
private final class AttachmentRoom {
    let bounds: CGRect
    init(_ bounds: CGRect) { self.bounds = bounds }
}

/// The attachments of a text and their rectangles, whose origin is on the baseline.
struct TextAttachmentPlaces {
    /// By the offset of the character the attachment stands on.
    var bounds: [Int: CGRect] = [:]

    /// Text for CoreText in which each attachment's character is as wide and as tall as the attachment.
    func making(roomIn text: NSAttributedString) -> NSAttributedString {
        guard !bounds.isEmpty else { return text }
        let result = NSMutableAttributedString(attributedString: text)
        for (index, bounds) in bounds {
            var callbacks = CTRunDelegateCallbacks(
                version: kCTRunDelegateVersion1,
                dealloc: { Unmanaged<AttachmentRoom>.fromOpaque($0).release() },
                getAscent: { max(Unmanaged<AttachmentRoom>.fromOpaque($0).takeUnretainedValue().bounds.maxY, 0) },
                getDescent: { max(-Unmanaged<AttachmentRoom>.fromOpaque($0).takeUnretainedValue().bounds.minY, 0) },
                getWidth: { Unmanaged<AttachmentRoom>.fromOpaque($0).takeUnretainedValue().bounds.width })
            guard let delegate = CTRunDelegateCreate(&callbacks, Unmanaged.passRetained(AttachmentRoom(bounds)).toOpaque()) else { continue }
            result.addAttribute(NSAttributedString.Key(kCTRunDelegateAttributeName as String), value: delegate, range: NSRange(location: index, length: 1))
        }
        return result
    }
}

/// The attachments of a text, each with the offset of its character. An attribute on any other character is no attachment.
func textAttachments(in text: NSAttributedString) -> [(index: Int, attachment: NSTextAttachment)] {
    var found: [(index: Int, attachment: NSTextAttachment)] = []
    let string = text.string as NSString
    text.enumerateAttribute(TextKeys.attachment, in: NSRange(location: 0, length: text.length), options: []) { value, range, _ in
        guard let attachment = value as? NSTextAttachment else { return }
        for index in range.location..<NSMaxRange(range) where string.character(at: index) == 0xFFFC { found.append((index, attachment)) }
    }
    return found
}

/// The view providers of a text view, one for each attachment that has one.
final class TextAttachmentViews {
    /// How far a provider's view is: it is loaded once, and has no bounds until that is over.
    private enum Loading { case none, busy, done }
    private var providers: [ObjectIdentifier: (attachment: NSTextAttachment, provider: NSTextAttachmentViewProvider?, loading: Loading)] = [:]
    private var shown: [ObjectIdentifier: UIView] = [:]
    /// Whether a layout was made without the bounds of a view that was still being loaded.
    private var missedBounds = false

    /// The provider of an attachment, made the first time.
    func provider(of attachment: NSTextAttachment, at index: Int, in view: UITextView) -> NSTextAttachmentViewProvider? {
        let key = ObjectIdentifier(attachment)
        if let known = providers[key] { return known.provider }
        guard attachment.allowsTextAttachmentView, let type = attachment.fileType,
              NSTextAttachment.textAttachmentViewProviderClass(forFileType: type) != nil else { return nil }
        let made = attachment.viewProvider(forParentView: view, location: TextOffsetLocation.at(index), textContainer: view.textContainer)
        // Kept before the view is loaded, which may ask for the layout.
        providers[key] = (attachment, made, .none)
        return made
    }

    /// Has a provider load its view, once; false while it is still at it, when the loading itself asks for the layout.
    private func load(_ provider: NSTextAttachmentViewProvider, of attachment: NSTextAttachment, in view: UITextView) -> Bool {
        let key = ObjectIdentifier(attachment)
        switch providers[key]?.loading {
        case .busy:
            missedBounds = true
            return false
        case .done: return true
        default: break
        }
        providers[key]?.loading = .busy
        if provider.view == nil { provider.loadView() }
        providers[key]?.loading = .done
        if missedBounds {
            missedBounds = false
            view.textContainer.layoutManager?.dropLayout()
        }
        return true
    }

    /// The bounds the provider's view asks for, when they follow the view and it has a size of its own.
    func bounds(of attachment: NSTextAttachment, at index: Int, in view: UITextView, line: CGRect) -> CGRect? {
        guard let provider = provider(of: attachment, at: index, in: view) else { return nil }
        guard load(provider, of: attachment, in: view), provider.tracksTextAttachmentViewBounds else { return nil }
        let asked = provider.attachmentBounds(forAttributes: [:], location: provider.location, textContainer: view.textContainer, proposedLineFragment: line, position: .zero)
        return asked.width > 0 && asked.height > 0 ? asked : nil
    }

    /// Whether a view of the text view is one that stands for an attachment.
    func holds(_ view: UIView) -> Bool { shown.values.contains { $0 === view } }

    /// Whether a view stands in the place of an attachment's picture.
    func shows(_ attachment: NSTextAttachment) -> Bool { providers[ObjectIdentifier(attachment)]?.provider?.view != nil }

    /// Puts each view in its place, and takes away those whose attachment is gone.
    func layout(_ found: [(index: Int, attachment: NSTextAttachment)], in view: UITextView, frame: (Int) -> CGRect) {
        guard !found.isEmpty || !shown.isEmpty else { return }
        var kept = Set<ObjectIdentifier>()
        for (index, attachment) in found {
            guard let provider = provider(of: attachment, at: index, in: view) else { continue }
            guard load(provider, of: attachment, in: view), let made = provider.view else { continue }
            let key = ObjectIdentifier(attachment)
            kept.insert(key)
            if let old = shown[key], old !== made { old.removeFromSuperview() }
            shown[key] = made
            if made.superview !== view { view.addSubview(made) }
            made.frame = frame(index)
        }
        for (key, old) in shown where !kept.contains(key) {
            old.removeFromSuperview()
            shown[key] = nil
            providers[key] = nil
        }
    }
}
