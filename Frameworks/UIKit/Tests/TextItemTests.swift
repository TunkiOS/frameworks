import Foundation
import UIKit

// The links, attachments, tags and detected data of a text view: what a tap and a hold do, through the delegate methods
// Apple documents. That detecting data leaves the text's attributes alone was read on Mac Catalyst 27.0.

private let linkKey = NSAttributedString.Key("NSLink")

private class ItemDelegate: NSObject, UITextViewDelegate {
    var log: [String] = []
    func take() -> [String] { defer { log = [] }; return log }
}

private final class ActionDelegate: ItemDelegate {
    var primary: ((UIAction) -> UIAction?) = { $0 }
    var menu: ((UIMenu) -> UITextItem.MenuConfiguration?) = { UITextItem.MenuConfiguration(menu: $0) }
    private func describe(_ item: UITextItem) -> String {
        switch item.content {
        case let .link(url): return "link \(url.absoluteString) \(item.range)"
        case let .textAttachment(attachment): return "attachment \(attachment.fileType ?? "-") \(item.range)"
        case let .tag(tag): return "tag \(tag) \(item.range)"
        @unknown default: return "?"
        }
    }
    func textView(_ view: UITextView, primaryActionFor item: UITextItem, defaultAction: UIAction) -> UIAction? {
        log.append("primary " + describe(item))
        return primary(defaultAction)
    }
    func textView(_ view: UITextView, menuConfigurationFor item: UITextItem, defaultMenu: UIMenu) -> UITextItem.MenuConfiguration? {
        log.append("menu \(defaultMenu.children.count) " + describe(item))
        return menu(defaultMenu)
    }
    func textView(_ view: UITextView, textItemMenuWillDisplayFor item: UITextItem, animator: any UIContextMenuInteractionAnimating) { log.append("show") }
    func textView(_ view: UITextView, textItemMenuWillEndFor item: UITextItem, animator: any UIContextMenuInteractionAnimating) { log.append("end") }
}

private final class OlderDelegate: ItemDelegate {
    var allows = true
    func textView(_ view: UITextView, shouldInteractWith url: URL, in range: NSRange, interaction: UITextItemInteraction) -> Bool {
        log.append("url \(url.absoluteString) \(range) \(interaction.rawValue)")
        return allows
    }
}

private func opened() -> [String] { UIApplication.shared._compatOpenedURLs.map(\.absoluteString) }

func runTextItemTests() {
    let (window, host) = makeWindow()
    let view = UITextView(frame: CGRect(x: 0, y: 0, width: 280, height: 300))
    view.font = UIFont(name: "Helvetica", size: 12)
    host.addSubview(view)
    let text = NSMutableAttributedString(string: "go home or tagged \u{FFFC} plain", attributes: [.font: UIFont(name: "Helvetica", size: 12)!])
    text.addAttribute(linkKey, value: URL(string: "https://example.org/a")!, range: NSRange(location: 3, length: 4))
    text.addAttribute(NSAttributedString.Key("UITextItemTagAttribute"), value: "mine", range: NSRange(location: 11, length: 6))
    let attachment = NSTextAttachment(data: Data([1]), ofType: "org.example.data")
    text.addAttribute(NSAttributedString.Key("NSAttachment"), value: attachment, range: NSRange(location: 18, length: 1))
    view.attributedText = text
    view.isEditable = false
    window.layoutIfNeeded()
    func tap(_ offset: Int, _ time: TimeInterval) { fingerTap(window, edge(view, offset, dx: 3), at: time) }
    func hold(_ offset: Int, _ time: TimeInterval) {
        let point = edge(view, offset, dx: 3)
        let finger = Finger(window, point.x, point.y, at: time)
        UIApplication.shared._compatAdvanceTime(to: time + 0.6)
        finger.up(at: time + 0.7)
    }
    var menu: UIMenu? { view.interactions.compactMap { ($0 as? UIEditMenuInteraction)?._compatVisibleMenu }.first }

    ["http", "https", "tel"].forEach { UIApplication.shared._compatRegisterScheme($0) }
    var count = opened().count
    tap(4, 10)
    check(opened().count == count + 1 && opened().last == "https://example.org/a" && !view.isFirstResponder, "a tap on a link opens it")
    tap(1, 20)
    check(opened().count == count + 1 && view.isFirstResponder, "a tap on other text does not")

    let older = OlderDelegate()
    view.delegate = older
    older.allows = false
    count = opened().count
    tap(4, 30)
    check(older.take() == ["url https://example.org/a {3, 4} 0"] && opened().count == count, "the older delegate method can refuse it")
    hold(4, 40)
    check(older.take() == ["url https://example.org/a {3, 4} 1"] && menu == nil, "and the menu")
    older.allows = true
    tap(4, 50)
    check(opened().count == count + 1, "or allow it")

    let delegate = ActionDelegate()
    view.delegate = delegate
    var ran = 0
    delegate.primary = { _ in UIAction { _ in ran += 1 } }
    count = opened().count
    tap(4, 60)
    check(ran == 1 && opened().count == count && delegate.take() == ["primary link https://example.org/a {3, 4}"], "the delegate's action takes the place of opening")
    delegate.primary = { $0 }
    tap(4, 70)
    check(opened().count == count + 1, "the default action opens the link")
    _ = delegate.take()
    tap(13, 80)
    tap(18, 90)
    check(delegate.take() == ["primary tag mine {11, 6}", "primary attachment org.example.data {18, 1}"], "tags and attachments are items too")
    delegate.primary = { _ in nil }
    tap(4, 100)
    check(delegate.take() == ["primary link https://example.org/a {3, 4}", "menu 2 link https://example.org/a {3, 4}", "show"] && menu?.children.count == 2, "without an action the menu shows")
    tap(9, 110)
    check(menu == nil && delegate.take() == ["end"], "and ends with the next tap")
    hold(4, 120)
    let held = delegate.take()
    check(held == ["menu 2 link https://example.org/a {3, 4}", "show"] && menu != nil, "a hold shows the menu: \(held)")
    delegate.menu = { _ in nil }
    hold(4, 130)
    check(menu == nil, "the delegate can keep it from showing")
    view.isEditable = true
    _ = delegate.take()
    tap(4, 140)
    let edited = delegate.take()
    check(edited.isEmpty && view.isFirstResponder, "in a text that is edited a tap on a link is a tap on text: \(edited)")

    // Data detection.
    view.delegate = nil
    let plain = "see www.example.com or call +1 (408) 555-0123 now"
    view.text = plain
    view.isEditable = false
    view.dataDetectorTypes = [.link, .phoneNumber]
    window.layoutIfNeeded()
    count = opened().count
    let string = plain as NSString
    tap(string.range(of: "example").location, 200)
    check(opened().count == count + 1 && opened().last == "http://www.example.com", "a tap on a detected address opens it: \(opened().last ?? "")")
    tap(string.range(of: "555").location, 210)
    check(opened().last == "tel:+14085550123", "a detected phone number is a tel link: \(opened().last ?? "")")
    var links = 0
    view.attributedText.enumerateAttribute(linkKey, in: NSRange(location: 0, length: view.attributedText.length), options: []) { value, _, _ in if value != nil { links += 1 } }
    check(links == 0, "QUIRK: detecting data adds nothing to the text's attributes")
    // An edit through the text storage.
    count = opened().count
    let address = string.range(of: "www.example.com")
    view.textStorage.replaceCharacters(in: address, with: "nothing to see!")
    tap(address.location + 6, 212)
    check(opened().count == count, "text that takes a link's place through the text storage is no link: \(opened().last ?? "")")
    view.textStorage.replaceCharacters(in: address, with: "www.example.org")
    tap(address.location + 6, 214)
    check(opened().count == count + 1 && opened().last == "http://www.example.org", "and a new address is one: \(opened().last ?? "")")
    view.text = plain

    // A postal address.
    let letter = "Write to 1 Infinite Loop, Cupertino, CA 95014 today"
    view.text = letter
    view.dataDetectorTypes = .link
    tap((letter as NSString).range(of: "Infinite").location, 216)
    check(opened().count == count + 1, "a postal address is no link")
    view.dataDetectorTypes = .address
    tap((letter as NSString).range(of: "Infinite").location, 218)
    let map = opened().last.flatMap { URLComponents(string: $0) }
    check(opened().count == count + 2 && map?.host == "maps.apple.com" && map?.queryItems?.first { $0.name == "q" }?.value == "1 Infinite Loop, Cupertino, CA 95014",
          "a tap on one that is asked for searches the map for it: \(opened().last ?? "")")
    view.text = plain

    count = opened().count
    view.dataDetectorTypes = .phoneNumber
    tap(string.range(of: "example").location, 220)
    check(opened().count == count, "only the kinds asked for are detected")
    view.dataDetectorTypes = .all
    view.isEditable = true
    tap(string.range(of: "example").location, 230)
    check(opened().count == count, "and none in a text that is edited")
}
