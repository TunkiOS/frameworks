import Foundation
import UIKit

// The find bar and the edit menu's buttons, used as a person would. What they do follows Apple's description of the find
// interaction and the edit menu interaction; how they look is this framework's own.

private func all<T: UIView>(_ type: T.Type, in view: UIView) -> [T] {
    view.subviews.flatMap { view -> [T] in ((view as? T).map { [$0] } ?? []) + all(type, in: view) }
}

private func press(_ title: String, in view: UIView) -> Bool {
    guard let button = all(UIButton.self, in: view).first(where: { ($0.accessibilityLabel == title || $0.title(for: .normal) == title) && !$0.isHidden && $0.isEnabled }) else { return false }
    view.layoutIfNeeded()
    let point = button.convert(CGPoint(x: button.bounds.midX, y: button.bounds.midY), to: nil)
    pressTime += 10
    fingerTap(button.window!, point, at: pressTime)
    return true
}

/// Presses a button of the edit menu, on whichever page it is.
private func choose(_ title: String, in window: UIView) -> Bool {
    while !press(title, in: window) { guard press("\u{25B6}", in: window) else { return false } }
    return true
}

private nonisolated(unsafe) var pressTime: TimeInterval = 5000

func runFindBarTests() {
    let (window, host) = makeWindow()
    let view = UITextView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    view.text = "one two One twone two"
    host.addSubview(view)
    window.layoutIfNeeded()
    view.isFindInteractionEnabled = true
    guard let find = view.findInteraction else { return check(false, "a find interaction") }
    check(all(UISearchTextField.self, in: host).isEmpty, "no find bar at first")
    find.presentFindNavigator(showingReplace: false)
    guard let field = all(UISearchTextField.self, in: host).first else { return check(false, "the find bar shows") }
    check(field.isFirstResponder, "ready to be typed into")
    func label() -> String? { all(UILabel.self, in: host).compactMap(\.text).first { $0.hasSuffix("Found") || $0.contains(" of ") } }
    field.insertText("one")
    check(find.searchText == "one" && find.activeFindSession?.resultCount == 3 && label() == "1 of 3", "typing searches, whatever the case: \(label() ?? "nil")")
    check(press("Next", in: host) && label() == "2 of 3" && press("Previous", in: host) && label() == "1 of 3", "the buttons go between the matches")
    field.insertText("\n")
    check(label() == "2 of 3", "and so does the Return key")
    field.insertText("x")
    check(label() == "Not Found" && !press("Next", in: host), "nothing found, nowhere to go")
    field.deleteBackward()

    find.optionsMenuProvider = { UIMenu(title: "Mine", children: $0) }
    check(press("Options", in: host) && choose("\u{2713} Ignore Case", in: window), "the options are a menu")
    check(find.activeFindSession?.resultCount == 2, "matching the case finds fewer: \(find.activeFindSession?.resultCount ?? -1)")
    check(press("Options", in: host) && choose("Whole Words", in: window) && find.activeFindSession?.resultCount == 1, "whole words fewer still")
    check(press("Options", in: host) && choose("\u{2713} Whole Words", in: window), "they are turned off again")

    find.presentFindNavigator(showingReplace: true)
    let replacement = all(UITextField.self, in: host).first { !($0 is UISearchTextField) }
    check(replacement?.isHidden == false, "the replacement's row shows")
    _ = replacement?.becomeFirstResponder()
    replacement?.insertText("1")
    check(find.replacementText == "1" && press("Replace", in: host) && view.text == "1 two One twone two", "one match is replaced: \(view.text ?? "")")
    check(press("Replace All", in: host) && view.text == "1 two One tw1 two", "and all that are left: \(view.text ?? "")")
    find.searchText = "two"
    check(field.text == "two" && label() == "1 of 2", "the program's search shows in the bar: \(label() ?? "nil")")
    find.activeFindSession?.searchResultDisplayStyle = .total
    find.updateResultCount()
    check(label() == "2 Found", "and so does the session's way of counting")
    check(press("Done", in: host) && !find.isFindNavigatorVisible && all(UISearchTextField.self, in: host).isEmpty, "the Done button ends the search")

    runFindBarMoveTests()
    runEditMenuBarTests()
    runEditMenuEndTests()
}

/// The find bar of a view that moves. That the navigator stays visible while its view is out of the window was recorded
/// on Mac Catalyst 27.0.
private func runFindBarMoveTests() {
    let (window, host) = makeWindow()
    let view = UITextView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    view.text = "one two One"
    host.addSubview(view)
    view.isFindInteractionEnabled = true
    guard let find = view.findInteraction else { return check(false, "a find interaction") }
    func bars(_ view: UIView) -> Int { all(UISearchTextField.self, in: view).count }
    find.presentFindNavigator(showingReplace: false)
    check(bars(host) == 1, "the find bar shows")
    check((ArchiveRecorder.written(host)["UISubviews"] as? [UIView])?.count == 1, "and is left out of an archive")
    let other = UIView(frame: host.bounds)
    host.addSubview(other)
    other.addSubview(view)
    check(host.subviews.count == 1 && bars(other) == 1, "the bar goes along to another superview")
    view.removeFromSuperview()
    check(bars(window) == 0 && find.isFindNavigatorVisible && find.activeFindSession != nil, "QUIRK: out of the window the bar goes, and the navigator is still visible")
    host.addSubview(view)
    check(bars(host) == 1 && host.subviews.count == 3, "it comes back with the view")
    host.removeFromSuperview()
    check(bars(host) == 0 && find.isFindNavigatorVisible, "and goes with the view's superview")
    find.dismissFindNavigator()
    window.addSubview(host)
    check(bars(window) == 0, "a search that ended shows no bar")
}

private final class MenuDelegate: NSObject, UIEditMenuInteractionDelegate {
    var menu: UIMenu?
    var dismissals = 0
    func editMenuInteraction(_ interaction: UIEditMenuInteraction, willDismissMenuFor configuration: UIEditMenuConfiguration, animator: any UIEditMenuInteractionAnimating) { dismissals += 1 }
    func editMenuInteraction(_ interaction: UIEditMenuInteraction, menuFor configuration: UIEditMenuConfiguration, suggestedActions: [UIMenuElement]) -> UIMenu? { menu }
}

private func runEditMenuBarTests() {
    let (window, host) = makeWindow()
    let field = UITextField(frame: CGRect(x: 10, y: 100, width: 280, height: 40))
    field.font = UIFont(name: "Menlo", size: 12)
    field.text = "Hello brave world"
    host.addSubview(field)
    window.layoutIfNeeded()
    fingerTap(window, edge(field, 8), at: 6000, count: 2)
    guard let copy = all(UIButton.self, in: window).first(where: { $0.title(for: .normal) == "Copy" }) else { return check(false, "the edit menu's buttons show") }
    let bar = copy.superview?.frame ?? .zero
    check(bar.maxY <= field.convert(field.selectionRects(for: field.selectedTextRange!)[0].rect, to: nil).minY && window.bounds.contains(bar), "above the selection: \(bar)")
    UIPasteboard.general.string = ""
    check(press("Copy", in: window) && UIPasteboard.general.string == "brave", "a press on Copy copies the selection")
    check(!all(UIButton.self, in: window).contains { $0.title(for: .normal) == "Copy" }, "and the menu goes")

    let view = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 300)), delegate = MenuDelegate()
    host.addSubview(view)
    let interaction = UIEditMenuInteraction(delegate: delegate)
    view.addInteraction(interaction)
    var log: [String] = []
    func action(_ title: String, _ attributes: UIMenuElement.Attributes = []) -> UIAction { UIAction(title: title, attributes: attributes) { _ in log.append(title) } }
    delegate.menu = UIMenu(children: [action("A"), action("Hidden", .hidden), action("Off", .disabled), UIMenu(options: .displayInline, children: [action("Inline")]),
                                      UIMenu(title: "More", children: [action("Deep")])] + (0..<12).map { action("Number \($0)") })
    interaction.presentEditMenu(with: UIEditMenuConfiguration(identifier: nil, sourcePoint: CGPoint(x: 150, y: 10)))
    func titles() -> [String] { all(UIButton.self, in: window).compactMap { $0.title(for: .normal) } }
    check(titles().starts(with: ["A", "Off", "Inline"]) && !titles().contains("Hidden") && !titles().contains("Number 11"), "a menu within shows its elements, a hidden one does not: \(titles())")
    check((all(UIButton.self, in: window).first?.superview?.frame.minY ?? 0) > 10, "below a place with no room above")
    var pages = 0
    while !titles().contains("Number 11"), pages < 10, press("\u{25B6}", in: window) { pages += 1 }
    check(pages > 0 && titles().contains("Number 11"), "what does not fit is on further pages")
    while press("\u{25C0}", in: window) {}
    while !titles().contains("More"), press("\u{25B6}", in: window) {}
    check(press("More", in: window) && titles() == ["Deep"], "a menu opens in the place of the first: \(titles())")
    check(press("Deep", in: window) && log == ["Deep"] && titles().isEmpty && interaction._compatVisibleMenu == nil, "a choice runs and ends the menu: \(log)")
}

/// What ends an edit menu besides a choice, and who a chosen action hears it comes from.
private func runEditMenuEndTests() {
    let (window, host) = makeWindow()
    let holder = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 100)), delegate = MenuDelegate(), sink = TapSink()
    let view = UIView(frame: holder.bounds), button = UIButton(frame: CGRect(x: 0, y: 200, width: 100, height: 40))
    host.addSubview(holder)
    holder.addSubview(view)
    host.addSubview(button)
    button.addTarget(sink, action: #selector(TapSink.tapped), for: .touchUpInside)
    let interaction = UIEditMenuInteraction(delegate: delegate)
    view.addInteraction(interaction)
    var sender: Any?
    delegate.menu = UIMenu(children: [UIAction(title: "Mine") { sender = $0.sender }, UIAction(title: "Off", attributes: .disabled) { _ in }])
    func present() { interaction.presentEditMenu(with: UIEditMenuConfiguration(identifier: nil, sourcePoint: CGPoint(x: 150, y: 80))) }
    func shows() -> Bool { all(UIButton.self, in: window).contains { $0.title(for: .normal) == "Mine" } }

    present()
    check(shows() && (ArchiveRecorder.written(window)["UISubviews"] as? [UIView])?.count == 1, "the menu shows, and is left out of an archive")
    check(press("Mine", in: window) && sender as? UIView === view && delegate.dismissals == 1, "a chosen action hears of the menu's responder: \(String(describing: sender))")

    present()
    fingerTap(window, CGPoint(x: 50, y: 220), at: 7000)
    check(!shows() && interaction._compatVisibleMenu == nil && delegate.dismissals == 2 && sink.taps == 1, "a touch elsewhere ends the menu and still does what it does")
    present()
    guard let off = all(UIButton.self, in: window).first(where: { $0.title(for: .normal) == "Off" }) else { return check(false, "a disabled entry shows") }
    fingerTap(window, off.convert(CGPoint(x: off.bounds.midX, y: off.bounds.midY), to: nil), at: 7010)
    check(shows() && delegate.dismissals == 2, "one on the menu does not")
    view.removeFromSuperview()
    check(!shows() && delegate.dismissals == 3, "the menu ends when its view leaves the window")
    holder.addSubview(view)
    check(!shows(), "and does not come back with it")
    present()
    holder.removeFromSuperview()
    check(!shows() && delegate.dismissals == 4, "or when a view above it does")

    let text = UITextView(frame: CGRect(x: 0, y: 0, width: 280, height: 100))
    text.attributedText = NSAttributedString(string: "a link here", attributes: [NSAttributedString.Key("NSLink"): URL(string: "https://example.org")!])
    text.isEditable = false
    host.addSubview(text)
    window.layoutIfNeeded()
    func linkMenu() -> Bool { all(UIButton.self, in: window).contains { $0.title(for: .normal) == "Copy Link" } }
    let point = edge(text, 3), finger = Finger(window, point.x, point.y, at: 7020)
    UIApplication.shared._compatAdvanceTime(to: 7020.6)
    finger.up(at: 7020.7)
    check(linkMenu(), "a held link shows its menu")
    text.removeFromSuperview()
    check(!linkMenu(), "which goes with the text view")
}

private final class TapSink: NSObject {
    var taps = 0
    @objc func tapped() { taps += 1 }
}
