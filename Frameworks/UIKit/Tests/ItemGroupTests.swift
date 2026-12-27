import Foundation
import UIKit

// The groups of items of a navigation item in its bar, the overflow button, the title's menu, and bars that hide by
// themselves. "(system)" marks what was observed on Mac Catalyst 27.0.

/// Where a bar has an item.
@MainActor private func place(_ item: UIBarButtonItem, _ view: UIView) -> CGRect { item.frame(in: view) ?? .null }

@MainActor private func titled(_ title: String, _ taps: @escaping () -> Void = {}) -> UIBarButtonItem {
    UIBarButtonItem(title: title, primaryAction: UIAction(title: title) { _ in taps() })
}

@MainActor private func group(_ items: [UIBarButtonItem]) -> UIBarButtonItemGroup { UIBarButtonItemGroup(barButtonItems: items, representativeItem: nil) }

/// The elements of an open menu of a bar's touched item.
@MainActor private func overflowSource(_ item: UINavigationItem) -> UIBarButtonItem? { item.overflowPresentationSource as? UIBarButtonItem }

@MainActor func runItemGroupTests() {
    // Lists and groups stand in for each other.
    let lone = UINavigationItem(title: "t"), a = titled("a"), b = titled("b"), c = titled("c")
    lone.rightBarButtonItems = [a]
    lone.trailingItemGroups = [group([b, c])]
    check(lone.rightBarButtonItems == nil && lone.rightBarButtonItem == nil, "groups take the items' place (system)")
    lone.rightBarButtonItems = []
    check(lone.trailingItemGroups.count == 1, "no items leave them (system)")
    lone.rightBarButtonItems = nil
    check(lone.trailingItemGroups.count == 1, "nor does nil (system)")
    lone.rightBarButtonItem = a
    check(lone.trailingItemGroups.isEmpty, "items take the groups' place (system)")
    lone.leftBarButtonItem = a
    lone.leadingItemGroups = [group([b])]
    check(lone.leftBarButtonItems == nil, "at the leading side too (system)")
    lone.leftBarButtonItems = [c]
    check(lone.leadingItemGroups.isEmpty, "both ways (system)")

    // In a bar.
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 1000, height: 700)), content = UIViewController(), stack = UINavigationController(rootViewController: content)
    window.rootViewController = stack
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    let bar = stack.navigationBar, item = content.navigationItem
    var taps: [String] = []
    let names = ["one", "two", "three", "four"], items = names.map { name in titled(name) { taps.append(name) } }
    item.title = "Title"
    item.trailingItemGroups = [group([items[0], items[1]]), group([items[2]])]
    item.leadingItemGroups = [group([items[3]])]
    window.layoutIfNeeded()
    let frames = items.map { place($0, bar) }
    check(frames[0].maxX < frames[1].minX && frames[1].maxX < frames[2].minX && frames[2].maxX > 950, "trailing groups in reading order (system): \(frames)")
    check(frames[3].minX < 50 && !frames[3].isEmpty, "a leading group at the leading side (system): \(frames[3])")
    check(item.overflowPresentationSource == nil, "with no overflow button (system)")
    let pinned = titled("pinned"), middle = titled("middle")
    item.pinnedTrailingGroup = group([pinned])
    window.layoutIfNeeded()
    check(place(pinned, bar).minX > place(items[2], bar).maxX, "the pinned group is last (system)")
    item.trailingItemGroups[1].isHidden = true
    window.layoutIfNeeded()
    check(place(items[2], bar).isEmpty && !place(items[0], bar).isEmpty, "a hidden group is not there")
    item.trailingItemGroups[1].isHidden = false
    window.layoutIfNeeded()
    check(!place(items[2], bar).isEmpty, "and comes back")
    items[1].isHidden = true
    window.layoutIfNeeded()
    check(place(items[1], bar).isEmpty, "nor is a hidden item")
    items[1].isHidden = false
    item.pinnedTrailingGroup = nil

    // A group that is empty at first.
    let late = titled("late"), empty = group([]), groups = item.trailingItemGroups
    item.trailingItemGroups = groups + [empty]
    window.layoutIfNeeded()
    empty.barButtonItems = [late]
    window.layoutIfNeeded()
    check(place(late, bar).minX > place(items[2], bar).maxX, "an empty group is filled in the bar: \(place(late, bar))")
    empty.barButtonItems = []
    window.layoutIfNeeded()
    check(place(late, bar).isEmpty, "and emptied (system)")
    empty.barButtonItems = [late]
    window.layoutIfNeeded()
    check(!place(late, bar).isEmpty, "and filled again (system)")
    let elsewhere = group([late])
    window.layoutIfNeeded()
    check(place(late, bar).isEmpty && empty.barButtonItems.isEmpty && elsewhere.barButtonItems == [late], "an item another group takes leaves the bar")
    item.trailingItemGroups = groups

    // The middle.
    item.centerItemGroups = [group([middle])]
    window.layoutIfNeeded()
    let button = overflowSource(item)
    check(button != nil && place(button!, bar).width == 36 && place(button!, bar).maxX > 950, "the navigator puts them behind an overflow button at the end (system)")
    check(button != nil && place(middle, bar) == place(button!, bar), "where they are then (system): \(place(middle, bar))")
    item.style = .browser
    window.layoutIfNeeded()
    check(item.overflowPresentationSource == nil && abs(place(middle, bar).midX - 500) < 1, "a browser shows them in the middle (system): \(place(middle, bar))")
    item.style = .navigator
    item.centerItemGroups = []
    window.layoutIfNeeded()
    check(item.overflowPresentationSource == nil, "the button goes")

    // Crowding.
    window.frame = CGRect(x: 0, y: 0, width: 215, height: 700)
    window.layoutIfNeeded()
    let more = overflowSource(item)
    check(more != nil && place(items[2], bar) == place(more!, bar) && place(items[3], bar) != place(more!, bar), "what does not fit is behind the button (system): \(items.map { place($0, bar) })")
    check(!item.trailingItemGroups[1].isDisplayingRepresentativeItem, "with no representative item (system)")
    if #available(iOS 27.0, macCatalyst 27.0, *) {
        items[2].visibilityPriority = .high
        window.layoutIfNeeded()
        check(more != nil && place(items[2], bar) != place(more!, bar) && place(items[1], bar) == place(more!, bar), "a high priority stays longer: \(items.map { place($0, bar) })")
    }

    window.isHidden = true
}

@MainActor func runItemMenuTests() {
    let animates = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer { UIView.setAnimationsEnabled(animates) }
    let stage = MenuStage()
    defer { stage.end() }
    let bar = UINavigationBar(frame: CGRect(x: 0, y: 40, width: 320, height: 44)), item = UINavigationItem(title: "Title")
    var log: [String] = []
    let far = titled("Far") { log.append("far") }, near = titled("Near") { log.append("near") }
    item.centerItemGroups = [group([far, near])]
    near.menuRepresentation = UIAction(title: "Instead") { _ in log.append("instead") }
    item.additionalOverflowItems = UIDeferredMenuElement { $0([UIAction(title: "Added") { _ in log.append("added") }]) }
    bar.items = [item]
    stage.ground.addSubview(bar)
    stage.window.layoutIfNeeded()
    guard let button = item.overflowPresentationSource as? UIBarButtonItem else { return check(false, "there is an overflow button") }
    let middle = place(button, stage.window)
    stage.tap(CGPoint(x: middle.midX, y: middle.midY))
    check(stage.shown == ["Far", "Instead", "Added"], "the overflow button opens a menu of what did not fit and what the program adds: \(stage.shown)")
    stage.choose("Far")
    check(log == ["far"] && stage.menu == nil, "whose elements do what the items do: \(log)")
    item.centerItemGroups = []
    check(item.overflowPresentationSource != nil, "more elements alone make the button appear (system)")
    item.additionalOverflowItems = nil
    check(item.overflowPresentationSource == nil, "without them it goes")

    // The title's menu.
    item.titleMenuProvider = { suggested in UIMenu(children: suggested + [UIAction(title: "Rename") { _ in log.append("rename") }]) }
    stage.window.layoutIfNeeded()
    stage.tap(CGPoint(x: 160, y: 62))
    check(stage.shown == ["Rename"], "a title with a menu opens it: \(stage.shown)")
    stage.choose("Rename")
    check(log.last == "rename", "and its elements do what they say")
    item.titleMenuProvider = nil
    stage.tap(CGPoint(x: 160, y: 62))
    check(stage.menu == nil, "without one it does nothing")
}

@MainActor func runBarHidingTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 700)), content = UIViewController(), stack = UINavigationController(rootViewController: content)
    window.rootViewController = stack
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    stack.isToolbarHidden = false
    func height(_ size: UIUserInterfaceSizeClass) {
        window.traitOverrides.verticalSizeClass = size
        stack.view.setNeedsLayout()
        window.layoutIfNeeded()
    }
    height(.compact)
    check(!stack.isNavigationBarHidden && !stack.isToolbarHidden, "bars stay in a compact height")
    height(.regular)
    stack.hidesBarsWhenVerticallyCompact = true
    window.layoutIfNeeded()
    check(!stack.isNavigationBarHidden, "and in a regular one")
    height(.compact)
    check(stack.isNavigationBarHidden && stack.isToolbarHidden, "but hide in a compact one when asked to")
    Finger(window, 200, 350, at: 30_000).up(at: 30_000.05)
    check(!stack.isNavigationBarHidden && !stack.isToolbarHidden, "a tap brings them back")
    Finger(window, 200, 350, at: 30_010).up(at: 30_010.05)
    check(!stack.isNavigationBarHidden, "and only that")
    height(.regular)
    height(.compact)
    check(stack.isNavigationBarHidden, "they hide the next time too")
    height(.regular)
    check(!stack.isNavigationBarHidden && !stack.isToolbarHidden, "and show again in a regular one")

    let field = UITextField(frame: CGRect(x: 20, y: 200, width: 200, height: 40))
    content.view.addSubview(field)
    stack.hidesBarsWhenKeyboardAppears = true
    NotificationCenter.default.post(name: UIResponder.keyboardWillShowNotification, object: nil)
    check(!stack.isNavigationBarHidden, "a keyboard for something else changes nothing")
    field.becomeFirstResponder()
    NotificationCenter.default.post(name: UIResponder.keyboardWillShowNotification, object: nil)
    check(stack.isNavigationBarHidden && stack.isToolbarHidden, "a keyboard for the content hides the bars")
    Finger(window, 200, 500, at: 30_020).up(at: 30_020.05)
    check(!stack.isNavigationBarHidden, "until a tap")
    func keyboard() { NotificationCenter.default.post(name: UIResponder.keyboardWillShowNotification, object: nil) }
    let tap = stack.barHideOnTapGestureRecognizer
    keyboard()
    stack.setNavigationBarHidden(false, animated: false)
    check(!stack.isNavigationBarHidden && stack.isToolbarHidden && tap.view != nil, "or the program shows one, which leaves the other to a tap")
    keyboard()
    check(stack.isNavigationBarHidden, "the next keyboard hides it again (system)")
    Finger(window, 200, 500, at: 30_030).up(at: 30_030.05)
    check(!stack.isNavigationBarHidden && !stack.isToolbarHidden && tap.view == nil, "and a tap shows both")
    keyboard()
    stack.isToolbarHidden = false
    stack.isNavigationBarHidden = false
    check(tap.view == nil, "with both shown by the program no tap is waited for")
    Finger(window, 200, 500, at: 30_040).up(at: 30_040.05)
    check(!stack.isNavigationBarHidden && !stack.isToolbarHidden, "and one does nothing")
    stack.hidesBarsWhenKeyboardAppears = false
    NotificationCenter.default.post(name: UIResponder.keyboardWillShowNotification, object: nil)
    check(!stack.isNavigationBarHidden, "not when not asked to")
    field.resignFirstResponder()
    window.isHidden = true
}
