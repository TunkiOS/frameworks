import Foundation
import UIKit

// A group of items shown by one that represents it, renaming what a title stands for, the title's menu, and the size of a
// search bar read from an archive. "(system)" marks what was observed on Mac Catalyst 27.0.

@MainActor private func place(_ item: UIBarButtonItem, _ view: UIView) -> CGRect { item.frame(in: view) ?? .null }

@MainActor private func titled(_ title: String, _ taps: @escaping () -> Void = {}) -> UIBarButtonItem {
    UIBarButtonItem(title: title, primaryAction: UIAction(title: title) { _ in taps() })
}

@MainActor func runRepresentativeItemTests() {
    let animates = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer { UIView.setAnimationsEnabled(animates) }
    let stage = MenuStage()
    defer { stage.end() }
    let bar = UINavigationBar(frame: CGRect(x: 0, y: 40, width: 1000, height: 54)), item = UINavigationItem(title: "T")
    var log: [String] = []
    let names = ["alpha", "bravo", "delta", "echo"], items = names.map { name in titled(name) { log.append(name) } }
    let one = UIBarButtonItem(title: "first", style: .plain, target: nil, action: nil), two = UIBarButtonItem(title: "second", style: .plain, target: nil, action: nil)
    let first = UIBarButtonItemGroup(barButtonItems: Array(items[..<2]), representativeItem: one)
    let second = UIBarButtonItemGroup.fixedGroup(representativeItem: two, items: Array(items[2...]))
    item.trailingItemGroups = [first, second]
    bar.items = [item]
    stage.ground.addSubview(bar)
    /// What each width shows: 1 and 2 for the representatives, letters for the items, and a dot for the overflow button.
    func shown(_ width: CGFloat) -> String {
        bar.frame.size.width = width
        stage.window.layoutIfNeeded()
        let more = (item.overflowPresentationSource as? UIBarButtonItem).map { place($0, bar) }
        func visible(_ item: UIBarButtonItem) -> Bool { let frame = place(item, bar); return !frame.isEmpty && !frame.isNull && frame != more }
        return (first.isDisplayingRepresentativeItem ? "1" : "") + (second.isDisplayingRepresentativeItem ? "2" : "")
            + zip(items, ["a", "b", "d", "e"]).map { visible($0) ? $1 : "" }.joined() + (more == nil ? "" : ".")
    }
    func steps() -> [String] {
        var list: [String] = []
        for width in stride(from: CGFloat(600), through: 90, by: -2) {
            let now = shown(width)
            if list.last != now { list.append(now) }
        }
        return list
    }
    var seen = steps()
    check(seen == ["abde", "2ab", "ab", "12", "1.", "."], "the last group is shown by its item and then by nothing before the first one is by its item (system): \(seen)")
    one.title = "first ones"
    two.title = "next ones"
    seen = steps()
    check(seen == ["abde", "2ab", "ab", "ab.", "1.", "."], "with wider ones the button comes before both of them show (system): \(seen)")
    one.title = "first"
    two.title = "second"
    _ = shown(600)
    check(!first.isDisplayingRepresentativeItem && !second.isDisplayingRepresentativeItem, "with room they show their items again (system)")
    if #available(iOS 27.0, macCatalyst 27.0, *) {
        items[3].visibilityPriority = .high
        seen = steps()
        check(seen.prefix(4) == ["abde", "1de", "de", "12"], "a group with an important item goes after the others (system): \(seen)")
        items[3].visibilityPriority = .standard
    }
    first.representativeItem = nil
    seen = steps()
    check(seen.first == "abde" && seen[1] == "2ab" && !seen.contains { $0.contains("1") }, "a group without one has none (system): \(seen)")
    first.representativeItem = one

    // A group that is no longer in the bar, or under another item.
    var narrow: CGFloat = 600
    while !shown(narrow).hasPrefix("12") { narrow -= 2 }
    item.trailingItemGroups = [first]
    stage.window.layoutIfNeeded()
    check(!second.isDisplayingRepresentativeItem, "a group taken out of the bar is not shown by its item (system)")
    item.trailingItemGroups = [first, second]
    check(shown(narrow).hasPrefix("12"), "one put back is")
    bar.pushItem(UINavigationItem(title: "U"), animated: false)
    stage.window.layoutIfNeeded()
    check(!first.isDisplayingRepresentativeItem && !second.isDisplayingRepresentativeItem, "nor are those under another item (system)")
    bar.popItem(animated: false)
    stage.window.layoutIfNeeded()
    check(first.isDisplayingRepresentativeItem && second.isDisplayingRepresentativeItem, "until it is gone")
    let elsewhere = UINavigationBar(frame: CGRect(x: 0, y: 200, width: narrow, height: 54)), there = UINavigationItem(title: "T")
    stage.ground.addSubview(elsewhere)
    there.trailingItemGroups = [first, second]
    elsewhere.items = [there]
    stage.window.layoutIfNeeded()
    item.trailingItemGroups = []
    stage.window.layoutIfNeeded()
    check(first.isDisplayingRepresentativeItem && second.isDisplayingRepresentativeItem, "the bar they left has no say in another one")
    elsewhere.removeFromSuperview()
    item.trailingItemGroups = [first, second]
    bar.setNeedsLayout()

    // What the item does.
    bar.frame = CGRect(x: 0, y: 40, width: 1000, height: 54)
    var width: CGFloat = 600
    while !shown(width).hasPrefix("12") { width -= 2 }
    let middle = place(two, stage.window)
    stage.tap(CGPoint(x: middle.midX, y: middle.midY))
    check(stage.shown == ["delta", "echo"], "one with nothing to do opens a menu of the group's items: \(stage.shown)")
    stage.choose("echo")
    check(log == ["echo"], "which do what they do: \(log)")
    while !shown(width).contains(".") { width -= 2 }
    guard let button = item.overflowPresentationSource as? UIBarButtonItem else { return check(false, "there is an overflow button") }
    let end = place(button, stage.window)
    stage.tap(CGPoint(x: end.midX, y: end.midY))
    check(stage.shown == ["delta", "echo"], "behind the overflow button the group is its items: \(stage.shown)")
    stage.choose("delta")
    check(log == ["echo", "delta"], "too: \(log)")
}

private final class Renamer: NSObject, UINavigationItemRenameDelegate {
    var log: [String] = [], lets = true, ends = true, start: (String, NSRange)?
    func take() -> [String] { defer { log = [] }; return log }
    func navigationItem(_ item: UINavigationItem, didEndRenamingWith title: String) { log.append("did \(title) \(item.title ?? "nil")") }
    func navigationItemShouldBeginRenaming(_ item: UINavigationItem) -> Bool { log.append("begin"); return lets }
    func navigationItem(_ item: UINavigationItem, willBeginRenamingWith suggestedTitle: String, selectedRange: Range<String.Index>) -> (String, Range<String.Index>) {
        log.append("will \(suggestedTitle) \(suggestedTitle[selectedRange])")
        guard let (name, range) = start, let selected = Range(range, in: name) else { return (suggestedTitle, selectedRange) }
        return (name, selected)
    }
    func navigationItem(_ item: UINavigationItem, shouldEndRenamingWith title: String) -> Bool { log.append("should \(title)"); return ends }
}

/// A delegate as an Objective-C program has it.
private final class ObjectiveRenamer: NSObject, __UINavigationItemRenameDelegate {
    var log: [String] = []
    func navigationItem(_ navigationItem: UINavigationItem, didEndRenamingWithTitle title: String) { log.append("did \(title)") }
    func navigationItem(_ navigationItem: UINavigationItem, willBeginRenamingWithSuggestedTitle title: String, selectedRange: UnsafeMutablePointer<NSRange>) -> String {
        log.append("will \(title) \(selectedRange.pointee)")
        selectedRange.pointee = NSRange(location: 1, length: 2)
        return "abcd"
    }
}

/// Answers one of a document's commands.
private final class RenamedPage: UIViewController {
    var duplicated = 0
    @objc(duplicate:) func duplicateDocument(_ sender: Any?) { duplicated += 1 }
}

@MainActor func runRenamingTests() {
    let animates = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer { UIView.setAnimationsEnabled(animates) }
    let stage = MenuStage()
    defer { stage.end() }
    let page = RenamedPage(), stack = UINavigationController(rootViewController: page), item = page.navigationItem, renamer = Renamer(), rename = NSSelectorFromString("rename:")
    stage.ground.removeFromSuperview()
    stage.window.rootViewController = stack
    stage.window.layoutIfNeeded()
    let bar = stack.navigationBar
    func field() -> UITextField? {
        func find(_ view: UIView) -> UITextField? { view as? UITextField ?? view.subviews.lazy.compactMap(find).first }
        return find(bar)
    }
    func begin() { _ = stack.perform(rename, with: nil); stage.window.layoutIfNeeded() }
    item.title = "Report.txt"
    check(!stack.canPerformAction(rename, withSender: nil), "with no delegate nothing is renamed (system)")
    begin()
    check(field() == nil, "also when told to (system)")
    item.renameDelegate = renamer
    check(stack.canPerformAction(rename, withSender: nil) && renamer.take() == ["begin"], "a delegate is asked whether it can be (system)")
    renamer.lets = false
    check(!stack.canPerformAction(rename, withSender: nil), "and may say no")
    renamer.lets = true
    _ = renamer.take()
    begin()
    check(renamer.take() == ["will Report.txt Report.txt"], "it has the text to start from, all selected (system)")
    guard let first = field() else { return check(false, "a field is in the bar") }
    check(first.text == "Report.txt" && first.isFirstResponder && first.returnKeyType == .done && first.clearButtonMode == .always, "the title is edited in place (system)")
    check(first.bounds.size == CGSize(width: 280, height: 34), "in a field (system): \(first.frame)")
    check(first.selectedTextRange.map { first.text(in: $0) } == "Report.txt", "with all of it selected (system)")
    begin()
    check(field() === first && renamer.take().isEmpty, "asking again does nothing (system)")
    first.text = "New"
    first.resignFirstResponder()
    check(renamer.take() == ["should New", "did New New"] && item.title == "New" && field() == nil, "the title is the new one before the delegate hears (system)")
    begin()
    field()?.text = ""
    field()?.resignFirstResponder()
    check(renamer.take() == ["will New New", "should New", "did New New"] && item.title == "New", "nothing is as good as the old name (system)")

    // Not let go.
    renamer.ends = false
    begin()
    _ = renamer.take()
    field()?.text = "Third"
    if let shown = field() { _ = shown.delegate?.textFieldShouldReturn?(shown) }
    check(field()?.isFirstResponder == true && item.title == "New" && renamer.take() == ["should Third"], "a delegate may keep the user at it (system)")
    renamer.ends = true
    if let shown = field() { _ = shown.delegate?.textFieldShouldReturn?(shown) }
    check(item.title == "Third" && field() == nil && renamer.take() == ["should Third", "did Third Third"], "the return key ends it (system)")
    renamer.start = ("Suggested.pdf", NSRange(location: 0, length: 9))
    begin()
    check(field()?.text == "Suggested.pdf" && field().flatMap { shown in shown.selectedTextRange.flatMap { shown.text(in: $0) } } == "Suggested",
          "the delegate may give another text and selection (system)")
    renamer.ends = false
    _ = renamer.take()
    stack.pushViewController(UIViewController(), animated: false)
    stage.window.layoutIfNeeded()
    check(field() == nil && item.title == "Third" && !renamer.take().contains { $0.hasPrefix("did") }, "another controller on top ends it, without the name when that is refused (system)")
    stack.popViewController(animated: false)
    renamer.ends = true
    renamer.start = nil
    begin()
    field()?.text = "Fourth"
    stack.pushViewController(UIViewController(), animated: false)
    stage.window.layoutIfNeeded()
    check(field() == nil && item.title == "Fourth", "and with it otherwise (documented)")
    stack.popViewController(animated: false)
    stage.window.layoutIfNeeded()

    // The menu of the title.
    _ = renamer.take()
    var suggested: [UIMenuElement] = []
    func open() {
        stage.window.layoutIfNeeded()
        stage.tap(CGPoint(x: bar.bounds.midX, y: bar.convert(CGPoint(x: 0, y: bar.bounds.midY), to: nil).y))
    }
    open()
    check(field() == nil && stage.label("Duplicate") == nil, "a title without a document or a menu opens none")
    item.titleMenuProvider = { elements in suggested = elements; return UIMenu(children: elements + [UIAction(title: "Mine") { _ in }]) }
    item.documentProperties = UIDocumentProperties(url: URL(fileURLWithPath: "/tmp/Budget.txt"))
    open()
    let document = suggested.compactMap { $0 as? UIMenu }.first { $0.identifier == .document }
    check(document?.children.map(\.title) == ["Duplicate", "Rename…"] && document?.children.allSatisfy { $0 is UICommand } == true,
          "the program is given the commands for the document (system): \(document?.children.map(\.title) ?? [])")
    check(stage.label("Budget.txt") != nil && stage.label("Mine") != nil, "and a header with its name: \(stage.shown)")
    stage.choose("Duplicate")
    check(page.duplicated == 1, "a command goes to the controller")
    item.titleMenuProvider = nil
    open()
    check(stage.label("Budget.txt") != nil && stage.label("Mine") == nil, "a document alone has a menu too: \(stage.shown)")
    _ = renamer.take()
    stage.choose("Rename…")
    check(field()?.text == "Fourth" && renamer.take().last == "will Fourth Fourth", "where it is renamed")
    field()?.resignFirstResponder()
    item.renameDelegate = nil
    open()
    check(stage.label("Duplicate") != nil && stage.label("Rename…") == nil, "without a delegate it is not")
    stage.choose("Duplicate")

    let other = ObjectiveRenamer()
    item.__renameDelegate = other
    check(stack.canPerformAction(rename, withSender: nil), "a delegate that does not say lets it begin")
    begin()
    check(field()?.text == "abcd" && field().flatMap { shown in shown.selectedTextRange.flatMap { shown.text(in: $0) } } == "bc" && other.log == ["will Fourth {0, 6}"],
          "an Objective-C delegate gives its text and selection: \(other.log)")
    field()?.resignFirstResponder()
    check(other.log.last == "did abcd" && item.title == "abcd", "and hears the name")
}

@MainActor func runSearchBarDecodedSizeTests() {
    let width = UIScreen.main.bounds.width
    func decoded(_ frame: CGRect, _ set: (UISearchBar) -> Void = { _ in }) -> CGRect {
        let bar = UISearchBar(frame: frame)
        set(bar)
        let data = try! NSKeyedArchiver.archivedData(withRootObject: bar, requiringSecureCoding: false)
        let coder = try! NSKeyedUnarchiver(forReadingFrom: data)
        coder.requiresSecureCoding = false
        return (coder.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? UISearchBar)?.frame ?? .null
    }
    check(decoded(.zero) == CGRect(x: 0, y: 0, width: width, height: 54), "a bar archived without a size is as wide as the screen (system: 2048 by 54): \(decoded(.zero))")
    check(decoded(CGRect(x: 1, y: 2, width: 0, height: 70)) == CGRect(x: 1, y: 2, width: width, height: 54), "where it was (system)")
    for height in [0, 20, 54, 100] as [CGFloat] {
        let frame = decoded(CGRect(x: 1, y: 2, width: 300, height: height))
        check(frame == CGRect(x: 1, y: 2, width: 300, height: 54), "one of \(height) points is 54 high (system): \(frame)")
    }
    check(decoded(CGRect(x: 1, y: 2, width: 300, height: 100)) { $0.prompt = "p" }.height == 54, "a prompt does not count (system)")
    check(decoded(CGRect(x: 1, y: 2, width: 300, height: 100)) { $0.scopeButtonTitles = ["a", "b"]; $0.showsScopeBar = true }.height == 101, "a scope bar does (system)")
}
