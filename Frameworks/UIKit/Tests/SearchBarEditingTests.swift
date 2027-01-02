import Foundation
import UIKit

// Editing in a search bar: what its delegate hears, its buttons, and the archive keys behind them. The delegate calls,
// the enabled state and the archive were recorded from the system's UIKit on Mac Catalyst 27.0; the cancel button,
// which the system does not show there, and the search controller follow Apple's documentation.

private final class SearchBarLog: NSObject, UISearchBarDelegate, UISearchResultsUpdating, UISearchControllerDelegate {
    var log: [String] = []
    var begins = true, ends = true, changes = true
    func take() -> [String] { defer { log = [] }; return log }
    func searchBarShouldBeginEditing(_ bar: UISearchBar) -> Bool { log.append("shouldBegin"); return begins }
    func searchBarTextDidBeginEditing(_ bar: UISearchBar) { log.append("didBegin") }
    func searchBarShouldEndEditing(_ bar: UISearchBar) -> Bool { log.append("shouldEnd"); return ends }
    func searchBarTextDidEndEditing(_ bar: UISearchBar) { log.append("didEnd") }
    func searchBar(_ bar: UISearchBar, textDidChange text: String) { log.append("text \(text)") }
    func searchBar(_ bar: UISearchBar, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        log.append("change \(range.location),\(range.length) '\(text)'")
        return changes
    }
    func searchBarSearchButtonClicked(_ bar: UISearchBar) { log.append("search") }
    func searchBarCancelButtonClicked(_ bar: UISearchBar) { log.append("cancel") }
    func searchBarBookmarkButtonClicked(_ bar: UISearchBar) { log.append("bookmark") }
    func searchBarResultsListButtonClicked(_ bar: UISearchBar) { log.append("results") }
    func searchBar(_ bar: UISearchBar, selectedScopeButtonIndexDidChange index: Int) { log.append("scope \(index)") }
    func updateSearchResults(for controller: UISearchController) { log.append("update \(controller.searchBar.text ?? "")") }
}

private func parts<T: UIView>(_ type: T.Type, in view: UIView) -> [T] {
    view.subviews.flatMap { ($0 as? T).map { [$0] } ?? [] + parts(type, in: $0) }
}

private func shownButton(_ title: String, in bar: UISearchBar) -> UIButton? {
    parts(UIButton.self, in: bar).first { $0.title(for: .normal) == title && !$0.isHidden }
}

private func center(_ view: UIView) -> CGPoint { view.convert(CGPoint(x: view.bounds.midX, y: view.bounds.midY), to: nil) }

private func runSearchBarTypingTests() {
    let (window, view) = makeWindow()
    let bar = UISearchBar(frame: CGRect(x: 0, y: 0, width: 300, height: 54)), watcher = SearchBarLog()
    bar.delegate = watcher
    view.addSubview(bar)
    window.layoutIfNeeded()
    let field = bar.searchTextField
    check(field.isDescendant(of: bar) && field.frame.width > 200, "the field is in the bar")
    check(field.delegate == nil, "QUIRK: and has no delegate of its own")
    watcher.begins = false
    check(!bar.becomeFirstResponder() && !bar.isFirstResponder && watcher.take() == ["shouldBegin"], "the delegate can keep editing from beginning")
    watcher.begins = true
    check(bar.canBecomeFirstResponder && bar.becomeFirstResponder() && field.isFirstResponder && bar.isFirstResponder, "QUIRK: the bar is first responder while its field is")
    check(watcher.take() == ["shouldBegin", "didBegin"], "the delegate hears of editing")
    typeKeys("ab")
    check(bar.text == "ab" && watcher.take() == ["change 0,0 'a'", "text a", "change 1,0 'b'", "text ab"], "typing is asked for and told")
    typeKeys("<")
    check(watcher.take() == ["change 1,1 ''", "text a"], "deleting too")
    watcher.changes = false
    typeKeys("z")
    check(bar.text == "a" && watcher.take() == ["change 1,0 'z'"], "a refused change is not made")
    watcher.changes = true
    typeKeys("\n")
    check(watcher.take() == ["search"] && bar.isFirstResponder && bar.text == "a", "QUIRK: the Return key searches and goes on editing")
    bar.text = "new"
    field.text = "newer"
    check(watcher.take().isEmpty, "the program's changes are its own")
    watcher.ends = false
    check(!bar.resignFirstResponder() && bar.isFirstResponder && watcher.take() == ["shouldEnd"], "the delegate can keep editing from ending")
    watcher.ends = true
    field.insertText("?\n")
    field.insertText("\n")
    let inserted = watcher.take()
    check(inserted == ["text newer? ", "search"] && bar.isFirstResponder, "QUIRK: text the program puts in is told, and not asked for, and a line feed searches: \(inserted)")
    field.text = "newer"
    check(bar.resignFirstResponder() && !bar.isFirstResponder && watcher.take() == ["shouldEnd", "didEnd"], "and hears of its end")
    field.insertText("!")
    let told = watcher.take()
    check(told == ["text newer!"], "QUIRK: text put in while the field is not edited is told, and not asked for: \(told)")

    fingerTap(window, center(field), at: 10)
    check(bar.isFirstResponder && watcher.take() == ["shouldBegin", "didBegin"], "a tap in the field begins editing")
    let clear = field.clearButtonRect(forBounds: field.bounds)
    window.layoutIfNeeded()
    fingerTap(window, field.convert(CGPoint(x: clear.midX, y: clear.midY), to: nil), at: 20)
    check(bar.text == "" && watcher.take() == ["text "], "the clear button empties the bar and tells the delegate")
}

private func runSearchBarButtonTests() {
    let (window, view) = makeWindow()
    let bar = UISearchBar(frame: CGRect(x: 0, y: 0, width: 300, height: 101)), watcher = SearchBarLog()
    bar.delegate = watcher
    view.addSubview(bar)
    window.layoutIfNeeded()
    let wide = bar.searchTextField.frame.width
    check(shownButton("Cancel", in: bar) == nil, "no cancel button at first")
    bar.showsCancelButton = true
    window.layoutIfNeeded()
    check(bar.searchTextField.frame.width < wide, "a cancel button takes its room from the field")
    if let cancel = shownButton("Cancel", in: bar) {
        fingerTap(window, center(cancel), at: 10)
        check(watcher.take() == ["cancel"], "a tap on the cancel button reaches the delegate")
    } else { check(false, "the cancel button shows") }

    bar.scopeButtonTitles = ["One", "Two"]
    bar.showsScopeBar = true
    window.layoutIfNeeded()
    if let scopes = parts(UISegmentedControl.self, in: bar).first {
        check(!scopes.isHidden && scopes.numberOfSegments == 2 && scopes.selectedSegmentIndex == 0, "the scope buttons are a segmented control")
        let place = scopes.convert(CGPoint(x: scopes.bounds.width * 0.75, y: scopes.bounds.midY), to: nil)
        fingerTap(window, place, at: 20)
        check(bar.selectedScopeButtonIndex == 1 && watcher.take() == ["scope 1"], "a tap on a scope button selects it and reaches the delegate")
        bar.selectedScopeButtonIndex = 0
        check(scopes.selectedSegmentIndex == 0 && watcher.take().isEmpty, "the program's selection shows and is not told")
        bar.showsScopeBar = false
        check(scopes.isHidden, "the scope buttons hide")
    } else { check(false, "the scope buttons show") }

    let field = bar.searchTextField
    check(field.rightView == nil, "nothing at the field's end")
    bar.showsBookmarkButton = true
    window.layoutIfNeeded()
    check(field.rightView is UIButton && field.rightViewMode == .unlessEditing, "QUIRK: the bookmark button is the field's right view")
    fingerTap(window, center(field.rightView!), at: 30)
    check(watcher.take() == ["bookmark"], "a tap on it reaches the delegate")
    bar.showsBookmarkButton = false
    bar.showsSearchResultsButton = true
    bar.isSearchResultsButtonSelected = true
    window.layoutIfNeeded()
    check((field.rightView as? UIButton)?.isSelected == true, "QUIRK: the results list button is selected with the bar's property")
    fingerTap(window, center(field.rightView!), at: 40)
    check(watcher.take() == ["results"], "a tap on it reaches the delegate")
    bar.showsSearchResultsButton = false
    check(field.rightView == nil && field.rightViewMode == .never, "both go")

    let image = UIImage()
    bar.setImage(image, for: .search, state: .normal)
    check((field.leftView as? UIImageView)?.image === image, "the search icon's image shows in the field")
    let before = field.textRect(forBounds: CGRect(x: 0, y: 0, width: 200, height: 36))
    bar.searchTextPositionAdjustment = UIOffset(horizontal: 5, vertical: 1)
    check(field.textRect(forBounds: CGRect(x: 0, y: 0, width: 200, height: 36)) == before.offsetBy(dx: 5, dy: 1), "the text moves by the adjustment")

    bar.isEnabled = false
    check(!bar.isUserInteractionEnabled && !field.isEnabled && field.isUserInteractionEnabled, "QUIRK: a disabled bar takes no touches and its field is disabled")
    bar.isEnabled = true
    check(bar.isUserInteractionEnabled && field.isEnabled, "and back")
    bar.isUserInteractionEnabled = false
    check(bar.isEnabled, "a bar without touches is still enabled")
    bar.isEnabled = true
    check(!bar.isUserInteractionEnabled, "QUIRK: and enabling it, enabled as it is, changes nothing")
}

/// The images of the field and the scope buttons. Which images the field gets was recorded by setting them on the
/// system's search bar on Mac Catalyst 27.0; that the scope buttons have the bar's images follows Apple's documentation.
private func runSearchBarImageTests() {
    func image(_ width: CGFloat) -> UIImage { UIGraphicsImageRenderer(size: CGSize(width: width, height: 20)).image { _ in } }
    typealias Step = (UISearchBar) -> Void
    func bar(_ width: CGFloat?, _ state: UIControl.State) -> Step { { $0.setSearchFieldBackgroundImage(width.map(image), for: state) } }
    func field(_ width: CGFloat?) -> Step { { $0.searchTextField.background = width.map(image) } }
    func disabledField(_ width: CGFloat?) -> Step { { $0.searchTextField.disabledBackground = width.map(image) } }
    /// The widths of the field's two images, 0 for none.
    func images(_ steps: Step...) -> [CGFloat] {
        let made = UISearchBar(frame: CGRect(x: 0, y: 0, width: 300, height: 100))
        steps.forEach { $0(made) }
        return [made.searchTextField.background, made.searchTextField.disabledBackground].map { $0?.size.width ?? 0 }
    }
    check(images(bar(31, .normal)) == [31, 31], "QUIRK: the bar's normal image is the field's for both states")
    check(images(bar(31, .normal), bar(53, .disabled)) == [31, 53] && images(bar(31, .normal), bar(53, .disabled), bar(nil, .disabled)) == [31, 31], "unless it has one for the disabled state")
    check(images(bar(53, .disabled)) == [0, 0] && images(field(47), bar(53, .disabled)) == [47, 0], "QUIRK: a disabled image alone does not reach the field")
    check(images(bar(31, .normal), bar(nil, .normal)) == [31, 31] && images(bar(31, .normal), field(47), bar(nil, .normal)) == [47, 31], "QUIRK: taking the bar's image away leaves the field's")
    check(images(field(47), bar(31, .normal)) == [31, 31] && images(bar(31, .normal), field(47), bar(53, .disabled)) == [31, 53], "QUIRK: an image of the bar takes the place of the field's own")
    let others: Step = { $0.showsCancelButton = true; $0.showsBookmarkButton = true; $0.scopeButtonTitles = ["a"]; $0.showsScopeBar = true; $0.setImage(image(9), for: .search, state: .normal) }
    check(images(field(47), disabledField(48), others) == [47, 48], "the field's own images outlast the bar's other properties: \(images(field(47), disabledField(48), others))")

    let scoped = UISearchBar(frame: CGRect(x: 0, y: 0, width: 300, height: 100)), given = image(5)
    guard let scopes = parts(UISegmentedControl.self, in: scoped).first else { return check(false, "the scope buttons are there") }
    scoped.setScopeBarButtonBackgroundImage(given, for: .selected)
    scoped.setScopeBarButtonDividerImage(given, forLeftSegmentState: .normal, rightSegmentState: .selected)
    func divider() -> UIImage? { scopes.dividerImage(forLeftSegmentState: .normal, rightSegmentState: .selected, barMetrics: .default) }
    check(scopes.backgroundImage(for: .selected, barMetrics: .default) === given && divider() === given, "the scope buttons have the bar's images")
    scoped.setScopeBarButtonBackgroundImage(nil, for: .selected)
    scoped.setScopeBarButtonDividerImage(nil, forLeftSegmentState: .normal, rightSegmentState: .selected)
    check(scopes.backgroundImage(for: .selected, barMetrics: .default) == nil && divider() == nil, "and lose them with the bar")
}

private func runSearchControllerEditingTests() {
    let (window, view) = makeWindow()
    let controller = UISearchController(searchResultsController: nil), watcher = SearchBarLog()
    controller.searchResultsUpdater = watcher
    controller.automaticallyShowsCancelButton = true
    let bar = controller.searchBar
    bar.frame = CGRect(x: 0, y: 0, width: 300, height: 54)
    view.addSubview(bar)
    window.layoutIfNeeded()
    _ = bar.becomeFirstResponder()
    check(controller.isActive && bar.showsCancelButton && watcher.take() == ["update "], "editing the search bar starts the search")
    bar.searchTextField.insertText("q")
    check(watcher.take() == ["update q"], "typing updates the results")
    window.layoutIfNeeded()
    if let cancel = shownButton("Cancel", in: bar) { fingerTap(window, center(cancel), at: 10) } else { check(false, "the cancel button shows during the search") }
    check(!controller.isActive && !bar.isFirstResponder && bar.text == "" && !bar.showsCancelButton, "and its cancel button ends it")
}

private func runSearchBarArchiveKeyTests() {
    func written(_ archive: [String: Any]) -> [String: Any] { UISearchBar(coder: ArchiveTable(archive)).map { ArchiveRecorder.written($0) } ?? [:] }
    let keys = ["UIAllowsInlineScopeBar", "UICombinesLandscapeBars", "UIHidesBackground", "UIUsesEmbeddedAppearance", "UIShowsSeparator",
                "UIAutoDisableCancelButton", "UISearchBarTranslucence", "UISearchBarIsTranslucent", "UISearchBarDisabled", "UIUserInteractionDisabled",
                "UISearchTextPositionAdjustment", "UISearchFieldBackgroundPositionAdjustment", "UISubviews"]
    func kept(_ archive: [String: Any]) -> [String] {
        let values = written(archive)
        return keys.compactMap { key in values[key].map { "\(key)=\($0)" } }
    }
    check(kept([:]).isEmpty, "a plain bar writes none of them, and not its own views: \(kept([:]))")
    for key in ["UIAllowsInlineScopeBar", "UIHidesBackground", "UIUsesEmbeddedAppearance", "UIShowsSeparator"] {
        check(kept([key: true]) == ["\(key)=true"] && kept([key: false]).isEmpty, "QUIRK: \(key) is kept: \(kept([key: true]))")
    }
    check(kept(["UICombinesLandscapeBars": true]) == ["UIAllowsInlineScopeBar=true"], "QUIRK: the older key of the inline scope bar")
    check(kept(["UIAutoDisableCancelButton": false]) == ["UIAutoDisableCancelButton=false"] && kept(["UIAutoDisableCancelButton": true]).isEmpty,
          "QUIRK: the cancel button's flag is written when it is off")
    check(kept(["UISearchBarIsTranslucent": true]) == ["UISearchBarTranslucence=1"] && kept(["UISearchBarIsTranslucent": false]).isEmpty,
          "QUIRK: the older key of the translucence")
    check(kept(["UISearchBarTranslucence": 1]) == ["UISearchBarTranslucence=1"] && kept(["UISearchBarTranslucence": 2]) == ["UISearchBarTranslucence=2"],
          "QUIRK: the translucence is written as it was read")
    let told = UISearchBar()
    told.isTranslucent = true
    check(ArchiveRecorder.written(told)["UISearchBarTranslucence"] as? Int == 1, "QUIRK: a bar told to be translucent writes it")
    let disabled = UISearchBar(coder: ArchiveTable(["UISearchBarDisabled": true]))
    check(disabled?.isEnabled == false && disabled?.isUserInteractionEnabled == false && disabled?.searchTextField.isEnabled == false, "a disabled bar is read")
    check(kept(["UISearchBarDisabled": true]) == ["UISearchBarDisabled=true", "UIUserInteractionDisabled=true"], "and written")

    let offset = NSValue(uiOffset: UIOffset(horizontal: 3, vertical: 4))
    let moved = UISearchBar(coder: ArchiveTable(["UISearchTextPositionAdjustment": offset, "UISearchFieldBackgroundPositionAdjustment": offset]))
    check(moved?.searchTextPositionAdjustment == UIOffset(horizontal: 3, vertical: 4)
          && moved?.searchFieldBackgroundPositionAdjustment == UIOffset(horizontal: 3, vertical: 4), "the position adjustments are read")
    if let moved {
        let values = ArchiveRecorder.written(moved)
        check(values["UISearchTextPositionAdjustment"] as? NSValue == offset && values["UISearchFieldBackgroundPositionAdjustment"] as? NSValue == offset, "and written")
    }
    check(UISearchBar(coder: ArchiveTable(["UISearchTextPositionAdjustment": "{3, 4}"]))?.searchTextPositionAdjustment == .zero, "QUIRK: text is not an adjustment")
}

func runSearchBarEditingTests() {
    runSearchBarTypingTests()
    runSearchBarButtonTests()
    runSearchBarImageTests()
    runSearchControllerEditingTests()
    runSearchBarArchiveKeyTests()
}
