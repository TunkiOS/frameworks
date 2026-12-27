import Foundation
import UIKit

// Menus and their parts made with a plain `init`, as the system's UIKit makes them on Mac Catalyst 27.0.

private func isNil(_ object: NSObject, _ keys: String...) -> Bool { keys.allSatisfy { object.value(forKey: $0) == nil } }
private func readBack<Object: NSObject & NSCoding>(_ object: Object) -> Object {
    let archived = try! NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
    return try! NSKeyedUnarchiver.unarchivedObject(ofClass: Object.self, from: archived)!
}

private final class OwnItem: UIMenuItem {
    var setUps = 0
    override init(title: String, action: Selector) { super.init(title: title, action: action); setUps += 1 }
}

@MainActor func runMadeMenuTests() {
    let menu = plainlyMade(UIMenu.self)
    check(isNil(menu, "title", "identifier", "children", "displayPreferences") && menu.children.isEmpty && menu.options == [] && menu.preferredElementSize == .small
          && menu.selectedElements.isEmpty, "a menu of nothing")
    let description = menu.description.replacingOccurrences(of: "0x[0-9a-f]+", with: "@", options: .regularExpression)
    check(description == "<UIMenu: @; identifier = (null); preferredElementSize = compact; children = <NSArray: @>>", "its description: \(description)")
    check(!menu.isEqual(plainlyMade(UIMenu.self)) && !menu.isEqual(menu.copy()) && menu.isEqual(menu), "it is equal to no other")
    check(isNil(menu.copy() as! UIMenu, "title", "identifier", "children"), "and copied as it is")
    let filled = menu.replacingChildren([UIAction(title: "a") { _ in }])
    check(isNil(filled, "title", "identifier") && filled.children.map(\.title) == ["a"], "it can be given children")
    let read = readBack(menu)
    check(isNil(read, "identifier", "children", "displayPreferences") && read.title == "", "and be read back from an archive")
    let button = UIButton(type: .system)
    button.menu = menu
    check(button.menu != nil, "a button takes it")
    for (size, word) in [(UIMenu.ElementSize.small, "compact"), (.medium, "medium"), (.large, "large")] {
        let sized = UIMenu(title: "a", options: .displayInline, children: [])
        check(!sized.description.contains("preferredElementSize"), "an automatic size is not described")
        sized.preferredElementSize = size
        check(sized.description.contains("; options = (Inline); preferredElementSize = \(word); children"), "and others are: \(sized)")
    }

    // What a menu's archive keeps besides its elements.
    let kept = UIMenu(title: "a", children: [])
    let preferences = UIMenuDisplayPreferences()
    preferences.maximumNumberOfTitleLines = 3
    kept.displayPreferences = preferences
    kept.accessibilityIdentifier = "q"
    check(readBack(kept).displayPreferences?.maximumNumberOfTitleLines == 3 && readBack(kept).accessibilityIdentifier == "q", "a menu's display preferences and accessibility identifier are archived")
    let action = UIAction(title: "b") { _ in }
    action.accessibilityIdentifier = "r"
    check(readBack(UIMenu(title: "a", children: [action])).children.first?.accessibilityIdentifier == "r", "and those of its elements")

    let item = UIMenuItem()
    check(item.title == "" && NSStringFromSelector(item.action) == "self", "a menu item without a title sends self")
    item.setValue(nil, forKey: "title")
    check(isNil(item, "title"), "a title can be taken away")
    check(plainlyMade(OwnItem.self).setUps == 1, "init calls the initializer a subclass overrides, once")

    let alternate = plainlyMade(UICommandAlternate.self)
    for each in [alternate, alternate.copy() as! UICommandAlternate, readBack(alternate)] {
        check(isNil(each, "title") && each.modifierFlags == [] && each.perform(NSSelectorFromString("action")) == nil, "an alternate has no title, action or keys")
    }

    for name in ["UIMenuSystem", "UIContextMenuSystem", "UIMainMenuSystem"] {
        let system = (NSClassFromString(name) as! NSObject.Type).init() as! UIMenuSystem
        system.setNeedsRebuild()
        system.setNeedsRevalidate()
        check(system !== UIMenuSystem.main && system !== UIMenuSystem.context && !system.isEqual(UIMenuSystem.main), "\(name) made with init is another system")
    }

    if #available(macCatalyst 26.0, *) {
        let element = UIDeferredMenuElement.usingFocus(identifier: UIDeferredMenuElement.Identifier(rawValue: "made"), shouldCacheItems: false)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
        let responder = ProvidingView(frame: window.bounds)
        window.addSubview(responder)
        window.makeKeyAndVisible()
        responder.becomeFirstResponder()
        var given: [UIMenuElement]?
        element._compatLoadElements { given = $0 }
        check(responder.asked && given?.isEmpty == true, "a provider made with init gives no elements")
        window.isHidden = true
    }
}

@available(macCatalyst 26.0, *)
private final class ProvidingView: UIView {
    var asked = false
    override var canBecomeFirstResponder: Bool { true }
    override func provider(for deferredElement: UIDeferredMenuElement) -> UIDeferredMenuElement.Provider? {
        asked = true
        return plainlyMade(UIDeferredMenuElement.Provider.self)
    }
}
