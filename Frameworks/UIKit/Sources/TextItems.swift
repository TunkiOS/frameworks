import Foundation
import CoreGraphics
import UIKitPrivate

// The items in a text view that a person can use: links, attachments, tagged
// text and what Foundation's data detector finds. A tap does an item's
// primary action and a hold shows its menu, each through the delegate, as
// Apple's description of UITextViewDelegate and UITextItem says.

/// An item in a text and where it is.
struct TextItemPlace {
    enum Content {
        case link(URL)
        case attachment(NSTextAttachment)
        case tag(String)
    }
    var range: NSRange
    var content: Content
    /// What a tap opens where it is not the link itself.
    var opens: URL?
    /// Whether nothing but the delegate knows what to do with the link.
    var isOpaque = false
}

/// The items of one text view.
final class TextItems: NSObject {
    private weak var view: UITextView?
    /// What was detected, and the text it was detected in, which a program may edit through the text storage.
    private var detected: (text: String, places: [TextItemPlace])?
    private var menu: UIEditMenuInteraction?
    /// The item whose menu shows, and its menu.
    private var shown: (item: UITextItem, place: TextItemPlace, menu: UIMenu)?

    init(_ view: UITextView) { self.view = view }

    /// Forgets what was detected, once the kinds of data to detect change.
    func forget() { detected = nil }

    // MARK: Finding items

    /// What the data detector finds in a text that is not editable: web and mail addresses, phone numbers as `tel` links, and
    /// postal addresses, dates and flights.
    /// QUIRK: the last three have a link that only says where in the text they are, `x-apple-data-detectors://embedded-result/21`
    /// for a date at character 21. Of the other kinds the system finds shipments too, for which Foundation's detector has no name,
    /// and was not seen to find money or measurements. Observed with the links of `attributedText` in a window on Mac Catalyst
    /// 27.0, where the system adds them some time after the text was shown; here the text's own attributes stay as they are. Pinned
    /// by runTextItemTests and runDetectedDataTests.
    var detectedLinks: [TextItemPlace] {
        guard let view, !view.isEditable, !view.dataDetectorTypes.isEmpty else { return [] }
        let text = view.textStorage.string
        if let detected, detected.text == text { return detected.places }
        let asked = view.dataDetectorTypes
        var types: NSTextCheckingResult.CheckingType = []
        if asked.contains(.link) { types.insert(.link) }
        if asked.contains(.phoneNumber) { types.insert(.phoneNumber) }
        if asked.contains(.address) { types.insert(.address) }
        if asked.contains(.calendarEvent) { types.insert(.date) }
        if asked.contains(.flightNumber) { types.insert(.transitInformation) }
        var found: [TextItemPlace] = []
        if !types.isEmpty, let detector = try? NSDataDetector(types: types.rawValue) {
            for match in detector.matches(in: text, options: [], range: NSRange(location: 0, length: (text as NSString).length)) {
                let url = Self.url(for: match, text: text as NSString)
                switch match.resultType {
                case .address, .date, .transitInformation:
                    guard let place = URL(string: "x-apple-data-detectors://embedded-result/\(match.range.location)") else { continue }
                    found.append(TextItemPlace(range: match.range, content: .link(place), opens: url, isOpaque: url == nil))
                case .phoneNumber:
                    // QUIRK: a number's link has it as it is written; observed for four numbers as above. What opens has its digits.
                    guard let url, let written = match.phoneNumber?.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
                          let link = URL(string: "tel:" + written) else { continue }
                    found.append(TextItemPlace(range: match.range, content: .link(link), opens: url))
                default:
                    if let url { found.append(TextItemPlace(range: match.range, content: .link(url))) }
                }
            }
        }
        detected = (text, found)
        return found
    }

    private static func url(for match: NSTextCheckingResult, text: NSString) -> URL? {
        switch match.resultType {
        case .link: return match.url
        case .phoneNumber:
            let digits = (match.phoneNumber ?? "").filter { $0.isASCII && ($0.isNumber || "+*#,;".contains($0)) }
            return digits.isEmpty ? nil : URL(string: "tel:" + digits.replacingOccurrences(of: "#", with: "%23"))
        case .address:
            var parts = URLComponents(string: "https://maps.apple.com/")
            parts?.queryItems = [URLQueryItem(name: "q", value: text.substring(with: match.range).split(whereSeparator: \.isNewline).joined(separator: ", "))]
            return parts?.url
        default: return nil
        }
    }

    /// The item at an offset: a link before a tag before an attachment, and what was detected last.
    func place(at index: Int) -> TextItemPlace? {
        guard let storage = view?.textStorage, index >= 0, index < storage.length else { return nil }
        let all = NSRange(location: 0, length: storage.length)
        var range = NSRange()
        if let value = storage.attribute(TextKeys.link, at: index, longestEffectiveRange: &range, in: all),
           let url = value as? URL ?? (value as? String).flatMap(URL.init(string:)) { return TextItemPlace(range: range, content: .link(url)) }
        if let tag = storage.attribute(NSAttributedString.Key("UITextItemTagAttribute"), at: index, longestEffectiveRange: &range, in: all) as? String {
            return TextItemPlace(range: range, content: .tag(tag))
        }
        if (storage.string as NSString).character(at: index) == 0xFFFC, let attachment = storage.attribute(TextKeys.attachment, at: index, effectiveRange: nil) as? NSTextAttachment {
            return TextItemPlace(range: NSRange(location: index, length: 1), content: .attachment(attachment))
        }
        return detectedLinks.first { NSLocationInRange(index, $0.range) }
    }

    /// The item drawn at a point of the view, where the view is not editable and its text can be selected.
    func place(at point: CGPoint) -> TextItemPlace? {
        guard let view, !view.isEditable, view.isSelectable, view.textStorage.length > 0 else { return nil }
        let layoutManager = view.drawingLayoutManager
        let inside = CGPoint(x: point.x - view.textContainerInset.left, y: point.y - view.textContainerInset.top)
        let index = Int(layoutManager.characterIndexForGlyph(at: layoutManager.glyphIndex(for: inside, in: view.textContainer)))
        guard let place = place(at: index) else { return nil }
        let span = TextSpan(location: place.range.location, length: place.range.length)
        return view.lineRects(span).contains { $0.contains(point) } ? place : nil
    }

    /// The object the delegate gets.
    private func item(for place: TextItemPlace) -> UITextItem {
        let item = UITextItem()
        item.setValue(NSValue(range: place.range), forKey: "range")
        switch place.content {
        case let .link(url):
            item.setValue(0, forKey: "contentType")
            item.setValue(url, forKey: "link")
        case let .attachment(attachment):
            item.setValue(1, forKey: "contentType")
            item.setValue(attachment, forKey: "textAttachment")
        case let .tag(tag):
            item.setValue(2, forKey: "contentType")
            item.setValue(tag, forKey: "tagIdentifier")
        }
        return item
    }

    // MARK: Using them

    /// Whether the older delegate methods let a person use an item; nil when the delegate has none for it.
    private func olderAnswer(_ place: TextItemPlace, _ interaction: UITextItemInteraction) -> Bool? {
        guard let view, let delegate = view.delegate else { return nil }
        switch place.content {
        case let .link(url):
            return delegate.textView?(view, shouldInteractWith: url, in: place.range, interaction: interaction)
                ?? delegate.textView?(view, shouldInteractWith: url, in: place.range)
        case let .attachment(attachment):
            return delegate.textView?(view, shouldInteractWith: attachment, in: place.range, interaction: interaction)
                ?? delegate.textView?(view, shouldInteractWith: attachment, in: place.range)
        case .tag: return nil
        }
    }

    /// What a tap does unless the delegate says otherwise: a link opens, and nothing happens for the others.
    private func defaultAction(for place: TextItemPlace) -> UIAction {
        guard case let .link(link) = place.content, !place.isOpaque else { return menuAction { _ in } }
        let url = place.opens ?? link
        return menuAction("Open Link") { _ in UIApplication.shared.open(url, options: [:], completionHandler: nil) }
    }

    /// Does the primary action of the item at a point; false when there is none there.
    func tap(at point: CGPoint) -> Bool {
        dismissMenu()
        guard let view, let place = place(at: point) else { return false }
        let action = defaultAction(for: place)
        if let delegate = view.delegate, delegate.responds(to: NSSelectorFromString("textView:primaryActionForTextItem:defaultAction:")) {
            let item = item(for: place)
            if let chosen = delegate.textView?(view, primaryActionFor: item, defaultAction: action) ?? nil {
                chosen.perform(sender: view)
            } else {
                showMenu(for: place, item: item)
            }
            return true
        }
        let answer = olderAnswer(place, .invokeDefaultAction)
        guard case .link = place.content else { return answer != nil }
        if answer ?? true { action.perform(sender: view) }
        return true
    }

    /// Shows the menu of the item at a point; false when there is none there.
    func hold(at point: CGPoint) -> Bool {
        dismissMenu()
        guard let place = place(at: point) else { return false }
        if view?.delegate?.responds(to: NSSelectorFromString("textView:menuConfigurationForTextItem:defaultMenu:")) != true,
           olderAnswer(place, .presentActions) == false { return true }
        return showMenu(for: place, item: item(for: place))
    }

    private func defaultMenu(for place: TextItemPlace) -> UIMenu {
        switch place.content {
        case .link where place.isOpaque: return plainMenu(of: [])
        case let .link(link):
            let url = place.opens ?? link
            let copy = menuAction("Copy Link") { _ in UIPasteboard.general.url = url }
            return plainMenu(titled: url.absoluteString, of: [defaultAction(for: place), copy])
        case let .attachment(attachment):
            guard let image = attachment.image else { return plainMenu(of: []) }
            return plainMenu(of: [menuAction("Copy Image") { _ in UIPasteboard.general.image = image }])
        case .tag: return plainMenu(of: [])
        }
    }

    /// Shows an item's menu, the delegate's or the default one, telling the delegate; false when there is nothing to show.
    @discardableResult
    private func showMenu(for place: TextItemPlace, item: UITextItem) -> Bool {
        guard let view else { return false }
        var menu = defaultMenu(for: place)
        if let delegate = view.delegate, delegate.responds(to: NSSelectorFromString("textView:menuConfigurationForTextItem:defaultMenu:")) {
            guard let asked = delegate.textView?(view, menuConfigurationFor: item, defaultMenu: menu) ?? nil else { return true }
            guard let given = (asked as NSObject).value(forKey: "compatMenu") as? UIMenu else { return true }
            menu = given
        }
        guard !menu.children.isEmpty else { return false }
        dismissMenu()
        let interaction: UIEditMenuInteraction
        if let made = self.menu { interaction = made } else {
            interaction = UIEditMenuInteraction(delegate: self)
            view.addInteraction(interaction)
            self.menu = interaction
        }
        shown = (item, place, menu)
        let target = targetRect(of: place)
        interaction.presentEditMenu(with: UIEditMenuConfiguration(_compatIdentifier: nil, sourcePoint: CGPoint(x: target.midX, y: target.minY)))
        return true
    }

    /// Hides the menu of an item.
    func dismissMenu() { menu?.dismissMenu() }

    private func targetRect(of place: TextItemPlace) -> CGRect {
        view?.lineRects(TextSpan(location: place.range.location, length: place.range.length)).first ?? .zero
    }
}

extension TextItems: UIEditMenuInteractionDelegate {
    func editMenuInteraction(_ interaction: UIEditMenuInteraction, menuFor configuration: UIEditMenuConfiguration, suggestedActions: [UIMenuElement]) -> UIMenu? {
        shown?.menu
    }

    func editMenuInteraction(_ interaction: UIEditMenuInteraction, targetRectFor configuration: UIEditMenuConfiguration) -> CGRect {
        shown.map { targetRect(of: $0.place) } ?? .null
    }

    func editMenuInteraction(_ interaction: UIEditMenuInteraction, willPresentMenuFor configuration: UIEditMenuConfiguration, animator: any UIEditMenuInteractionAnimating) {
        guard let view, let shown else { return }
        let own = TextItemMenuAnimator()
        view.delegate?.textView?(view, textItemMenuWillDisplayFor: shown.item, animator: own)
        animator.addCompletion { own.finish() }
    }

    func editMenuInteraction(_ interaction: UIEditMenuInteraction, willDismissMenuFor configuration: UIEditMenuConfiguration, animator: any UIEditMenuInteractionAnimating) {
        guard let view, let shown else { return }
        self.shown = nil
        let own = TextItemMenuAnimator()
        view.delegate?.textView?(view, textItemMenuWillEndFor: shown.item, animator: own)
        animator.addCompletion { own.finish() }
    }
}

/// The animator an item's delegate gets. There is no transition: animations run as they are added, completions after.
private final class TextItemMenuAnimator: NSObject, UIContextMenuInteractionAnimating {
    private var completions: [() -> Void] = []
    var previewViewController: UIViewController? { nil }
    func addAnimations(_ animations: @escaping () -> Void) { animations() }
    func addCompletion(_ completion: @escaping () -> Void) { completions.append(completion) }
    func finish() {
        let pending = completions
        completions = []
        pending.forEach { $0() }
    }
}

extension UITextView {
    /// The items of the text.
    @nonobjc final var textItems: TextItems {
        if let made = extras.items { return made }
        let made = TextItems(self)
        extras.items = made
        return made
    }

    /// What is drawn over the text's own attributes: links in the link attributes, and the matches of a search.
    /// QUIRK: a match's mark and a detected link leave the text's attributes as they are; observed on Mac Catalyst 27.0,
    /// pinned by TextInputTests and runTextItemTests.
    @nonobjc final func addDrawnAttributes(to text: NSMutableAttributedString) {
        let all = NSRange(location: 0, length: text.length)
        let style = linkTextAttributes ?? [:]
        text.enumerateAttribute(TextKeys.link, in: all, options: []) { value, range, _ in
            if value != nil { text.addAttributes(style, range: range) }
        }
        for place in textItems.detectedLinks { text.addAttributes(style, range: NSIntersectionRange(place.range, all)) }
        for (span, style) in extras.decorations {
            let range = NSIntersectionRange(NSRange(location: span.location, length: span.length), all)
            guard range.length > 0 else { continue }
            text.addAttribute(TextKeys.backgroundColor, value: UIColor.systemYellow.withAlphaComponent(style == .highlighted ? 1 : 0.35), range: range)
            if style == .highlighted { text.addAttribute(.foregroundColor, value: UIColor.black, range: range) }
        }
    }

    /// The bounds an attachment's view asks for in the layout.
    @nonobjc final var attachmentViewBounds: (NSTextAttachment, Int, CGRect) -> CGRect? {
        { [weak self] attachment, index, line in
            guard let self else { return nil }
            return self.extras.attachmentViews.bounds(of: attachment, at: index, in: self, line: line)
        }
    }

    /// Puts the attachments' views where their characters are.
    @nonobjc final func layoutAttachmentViews() {
        let layoutManager = drawingLayoutManager
        extras.attachmentViews.layout(textAttachments(in: textStorage), in: self) { index in
            let line = layoutManager.lineFragmentRect(forGlyphAt: UInt(index), effectiveRange: nil)
            let place = layoutManager.location(forGlyphAt: UInt(index)), size = layoutManager.attachmentSize(forGlyphAt: UInt(index))
            return CGRect(x: self.textContainerInset.left + line.minX + place.x, y: self.textContainerInset.top + line.minY + place.y - size.height,
                          width: size.width, height: size.height)
        }
    }
}
