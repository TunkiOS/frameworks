import Foundation
import UIKit

// Deferred menu elements, preview actions, search tabs and tab accessories.
// Expectations marked "observed" were read from the
// system's UIKit on Mac Catalyst 27.0 through the same calls.

func runMenuElementTests() {
    testPreviewActions()
    if #available(iOS 26.0, macCatalyst 26.0, *) {
        testDeferredMenuElement()
        testSearchTab()
        testTabAccessory()
    }
    MainActor.assumeIsolated { testControlMenus() }
    testItemAppearanceArchiving()
    MainActor.assumeIsolated { testSwiftMenuInitializers() }
    if #available(iOS 27.0, macCatalyst 27.0, *) {
        testBarMinimizationValue()
        MainActor.assumeIsolated { testTabBarUpdates() }
        MainActor.assumeIsolated { testSidebarDefaults() }
        MainActor.assumeIsolated { testMainMenuSystem() }
        MainActor.assumeIsolated { testStandardMenuChoices() }
    }
    MainActor.assumeIsolated { testActionExtras() }
    if #available(iOS 26.0, macCatalyst 26.0, *) { MainActor.assumeIsolated { testBarItemArchiving() } }
    testBarAppearanceArchiving()
}

@available(iOS 26.0, macCatalyst 26.0, *)
func testDeferredMenuElement() {
    var runs = 0
    let element = UIDeferredMenuElement { completion in
        runs += 1
        completion([UIAction(title: "One") { _ in }])
    }
    // Observed: the title while loading, the dynamic identifier, and copying answers the element.
    check(element.title == "Loading…", "a deferred element's title is Loading…")
    check(element.identifier.rawValue.hasPrefix("com.apple.deferred-element.dynamic."), "a block-based element's identifier is dynamic")
    check((element.copy() as AnyObject) === element, "copying a deferred element answers it")
    check(runs == 0, "the provider waits until the menu is shown")
    let other = UIDeferredMenuElement.uncached { $0([]) }
    check(other.identifier != element.identifier, "each element gets its own identifier")
    let focused = UIDeferredMenuElement.usingFocus(identifier: UIDeferredMenuElement.Identifier("focus.test"), shouldCacheItems: true)
    check(focused.identifier.rawValue == "focus.test", "a focus element keeps its identifier")
    let menu = UIMenu(title: "M", children: [element])
    check(menu.children.first === element, "a menu keeps the deferred element as a child")
}

func testPreviewActions() {
    var chosen: String?
    let action = UIPreviewAction(title: "Delete", style: .destructive) { item, _ in chosen = item.title }
    check(action.title == "Delete", "a preview action keeps its title")
    let copy = action.copy() as! UIPreviewAction
    check(copy !== action && copy.title == "Delete", "a preview action copies")
    copy.handler(copy, UIViewController())
    check(chosen == "Delete", "the handler gets the action")
    let group = UIPreviewActionGroup(title: "More", style: .default, actions: [action])
    check(group.title == "More", "a preview action group keeps its title")
    check((group.copy() as! UIPreviewActionGroup).title == "More", "a group copies")
    check(UIViewController().previewActionItems.isEmpty, "a controller has no preview actions")
}

@available(iOS 26.0, macCatalyst 26.0, *)
func testSearchTab() {
    let tab = UISearchTab { _ in UIViewController() }
    // Observed: the system's title, identifier, image and placement.
    check(tab.title == "Search", "a search tab's title is Search")
    check(tab.identifier == "com.apple.UIKit.Search", "a search tab's identifier")
    if #available(iOS 26.4, macCatalyst 26.4, *) {
        check(UISearchTab.identifier == "com.apple.UIKit.Search", "the class identifier")
    }
    // Observed: the magnifying glass symbol; where symbol images are not made, there is none.
    check((tab.image == nil) == (UIImage(systemName: "magnifyingglass") == nil), "a search tab has the magnifying glass image")
    check(tab.preferredPlacement == .pinned, "a search tab is pinned")
    check(!tab.automaticallyActivatesSearch, "search is not activated at first")
}

@available(iOS 26.0, macCatalyst 26.0, *)
func testTabAccessory() {
    let view = UIView()
    let accessory = UITabAccessory(contentView: view)
    check(accessory.contentView === view, "an accessory keeps its view")
}

@MainActor func testControlMenus() {
    // Observed: a plain control has no interaction; a button has one from the start.
    let control = UIControl()
    check(control.contextMenuInteraction == nil, "a plain control has no menu interaction")
    let button = UIButton(type: .system)
    button.frame = CGRect(x: 0, y: 0, width: 100, height: 40)
    check(button.contextMenuInteraction != nil, "a button has a menu interaction")
    check(!button.isContextMenuInteractionEnabled, "a button's interaction starts off")
    guard let interaction = button.contextMenuInteraction else { return }
    check(button.contextMenuInteraction(interaction, configurationForMenuAtLocation: .zero) != nil, "a configuration even without a menu")
    button.menu = UIMenu(title: "M", children: [UIAction(title: "A") { _ in }])
    check(button.isContextMenuInteractionEnabled, "a menu turns the interaction on")
    check(button.interactions.contains { $0 === interaction }, "the interaction is added")
    let configuration = button.contextMenuInteraction(interaction, configurationForMenuAtLocation: CGPoint(x: 5, y: 5))
    check(configuration != nil, "a button with a menu gives a configuration")
    if let configuration {
        check(button.menuAttachmentPoint(for: configuration) == .zero, "the menu attaches at the origin")
        check(button.contextMenuInteraction(interaction, previewForHighlightingMenuWithConfiguration: configuration) == nil, "no preview outside a window")
    }
    button.menu = nil
    check(!button.isContextMenuInteractionEnabled, "clearing the menu turns the interaction off")
    let primary = UIButton(type: .system)
    primary.showsMenuAsPrimaryAction = true
    check(!primary.isContextMenuInteractionEnabled, "showing the menu as the primary action does not turn the interaction on")
}

func archiveRoot(_ object: NSObject) -> [String: Any] {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true),
          let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
          let objects = plist["$objects"] as? [Any], objects.count > 1 else { return [:] }
    return objects[1] as? [String: Any] ?? [:]
}

func testItemAppearanceArchiving() {
    check(UIBarButtonItemAppearance.supportsSecureCoding && UITabBarItemAppearance.supportsSecureCoding, "item appearances support secure coding")
    // Observed: the style key names whether anything was changed.
    check(archiveRoot(UIBarButtonItemAppearance())["DefaultStyle"] as? Int == 0, "an unchanged appearance writes its default style")
    let button = UIBarButtonItemAppearance(style: .done)
    button.normal.titlePositionAdjustment = UIOffset(horizontal: 1.5, vertical: -2)
    button.disabled.titleTextAttributes = [.kern: 1]
    let root = archiveRoot(button)
    check(root["CustomizedStyle"] as? Int == 2, "a changed appearance writes its customized style")
    check(root["Normal.TitlePosition"] != nil && root["Disabled.TitleTextAttributes"] != nil, "changed values are written by state")
    check(root["Highlighted.TitleTextAttributes"] == nil, "unchanged values are left out")
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: button, requiringSecureCoding: true),
          let read = try? NSKeyedUnarchiver.unarchivedObject(ofClass: UIBarButtonItemAppearance.self, from: data) else {
        check(false, "a bar button item appearance reads back")
        return
    }
    check(read.normal.titlePositionAdjustment == UIOffset(horizontal: 1.5, vertical: -2), "the offset reads back")
    check(read.disabled.titleTextAttributes[.kern] as? Int == 1, "the attributes read back")
    check(read.disabled.titleTextAttributes[.font] != nil, "the style's font stays under the read attributes")
    let tab = UITabBarItemAppearance(style: .inline)
    tab.selected.badgeTitlePositionAdjustment = UIOffset(horizontal: 3, vertical: 3)
    check(archiveRoot(tab)["Selected.BadgeTitlePosition"] != nil, "a tab item's badge offset is written")
    if let tabData = try? NSKeyedArchiver.archivedData(withRootObject: tab, requiringSecureCoding: true),
       let tabRead = try? NSKeyedUnarchiver.unarchivedObject(ofClass: UITabBarItemAppearance.self, from: tabData) {
        check(tabRead.selected.badgeTitlePositionAdjustment == UIOffset(horizontal: 3, vertical: 3), "a tab item's badge offset reads back")
    } else {
        check(false, "a tab bar item appearance reads back")
    }
}

@MainActor func testSwiftMenuInitializers() {
    let action = UIAction(title: "Copy", subtitle: "Text", discoverabilityTitle: "Copy text", attributes: .destructive, state: .on) { _ in }
    check(action.title == "Copy" && action.subtitle == "Text", "an action keeps its title and subtitle")
    check(action.discoverabilityTitle == "Copy text" && action.attributes == .destructive && action.state == .on, "an action keeps its other values")
    let menu = UIMenu(title: "Edit", subtitle: "More", options: .displayInline, children: [action])
    check(menu.title == "Edit" && menu.subtitle == "More" && menu.options == .displayInline, "a menu keeps its values")
    check(menu.children.count == 1, "a menu keeps its children")
    let command = UICommand(title: "Paste", action: #selector(UIResponder.paste(_:)), discoverabilityTitle: "Paste text", state: .mixed)
    check(command.title == "Paste" && command.action == #selector(UIResponder.paste(_:)), "a command keeps its title and action")
    check(command.discoverabilityTitle == "Paste text" && command.state == .mixed, "a command keeps its other values")
}

@available(iOS 27.0, macCatalyst 27.0, *)
func testBarMinimizationValue() {
    var value = UIBarMinimization()
    check(value.minimizationBehavior == .automatic && value.safeAreaAdjustment == .automatic && value.restorationBehavior == .automatic, "minimization starts automatic")
    let start = value
    check(value == start && value.hashValue == start.hashValue, "equal values hash alike")
    value.safeAreaAdjustment = UIBarMinimizationSafeAreaAdjustment(rawValue: 1)!
    check(value != start, "a changed choice makes a different value")
}

@available(iOS 27.0, macCatalyst 27.0, *)
@MainActor func testTabBarUpdates() {
    // Observed: items in no bar on screen answer the zero rectangle.
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
    check(UIBarButtonItem(title: "x", style: .plain, target: nil, action: nil).frame(in: view) == .zero, "a bar button item off screen has no frame")
    check(UITabBarItem(title: "t", image: nil, tag: 0).frame(in: view) == .zero, "a tab bar item off screen has no frame")
    let tab = UITab(title: "a", image: nil, identifier: "a") { _ in UIViewController() }
    check(tab.frame(in: view) == .zero, "a tab off screen has no frame")
    let controller = UITabBarController()
    controller.tabs = [tab]
    var ran = false
    controller.performBatchUpdates { ran = true }
    check(ran, "batch updates run the block at once")
    controller.setProminentTabIdentifier("a", animated: false)
    check(controller.prominentTabIdentifier == "a", "the prominent tab is set")
    let accessory = UITabAccessory(contentView: UIView())
    controller.setBottomAccessory(accessory, animated: true)
    check(controller.bottomAccessory === accessory, "the bottom accessory is set")
}

@available(iOS 27.0, macCatalyst 27.0, *)
@MainActor func testSidebarDefaults() {
    // Observed: one sidebar per controller, shown, not available off screen.
    let controller = UITabBarController()
    let sidebar = controller.sidebar
    check(sidebar === controller.sidebar, "a tab bar controller keeps one sidebar")
    check(!sidebar.isHidden && !sidebar.isAvailable, "a sidebar off screen is shown but not available")
    check(sidebar.preferredLayout == .automatic && sidebar.preferredPlacement == .automatic, "a sidebar's layout and placement are automatic")
    check(sidebar.bottomBarView == nil, "a sidebar has no bottom bar view")
    sidebar.isHidden = true
    check(sidebar.isHidden, "a sidebar can be hidden")
    // Observed: each scroll target is a new object.
    let targets = NSClassFromString("UITabSidebarScrollTarget") as! NSObject.Type
    let first = targets.perform(NSSelectorFromString("targetForHeader"))!.takeUnretainedValue()
    let second = targets.perform(NSSelectorFromString("targetForHeader"))!.takeUnretainedValue()
    check(first !== second, "each header target is new")
}

@available(iOS 27.0, macCatalyst 27.0, *)
@MainActor func testMainMenuSystem() {
    // Observed: the shared system is the main system, and the handler is not called at once.
    let system = UIMainMenuSystem.shared
    check(system === UIMainMenuSystem.shared, "there is one main menu system")
    check(system === (UIMenuSystem.main as AnyObject), "the main menu system is the main system")
    var calls = 0
    system.setBuildConfiguration(UIMainMenuSystem.Configuration()) { _ in calls += 1 }
    check(calls == 0, "the build handler is not called when set")
    check(UIContextMenuSystem.shared === UIContextMenuSystem.shared && UIContextMenuSystem.shared === (UIMenuSystem.context as AnyObject),
          "the context menu system is the context system")
}

/// The commands and groups a menu bar starts with for a configuration, as observed on Mac Catalyst 27.0.
@available(iOS 26.0, macCatalyst 26.0, *)
@MainActor func testStandardMenuChoices() {
    let system = UIMainMenuSystem.shared
    func started(_ set: (UIMainMenuSystem.Configuration) -> Void) -> Set<String> {
        let configuration = UIMainMenuSystem.Configuration()
        set(configuration)
        var found: Set<String> = []
        func look(_ menu: UIMenu) {
            found.insert(menu.identifier.rawValue)
            for child in menu.children { if let menu = child as? UIMenu { look(menu) } else { found.insert(child.title) } }
        }
        system.setBuildConfiguration(configuration) { if let root = $0.menu(for: .root) { look(root) } }
        _ = UIMenuSystem.main._compatRootMenu
        return found
    }
    let all = started { _ in }
    check(all.isSuperset(of: ["New Window", "Duplicate", "Print…", "Find…", "Find & Replace", "Show Toolbar", "Show Sidebar", "Show Inspector", UIMenu.Identifier.format.rawValue]),
          "every standard group is there by itself: \(all)")
    func gone(_ set: (UIMainMenuSystem.Configuration) -> Void) -> Set<String> { all.subtracting(started(set)) }
    check(gone { $0.newScenePreference = .removed } == ["New Window"], "a new window is not offered, its group stays")
    check(gone { $0.documentPreference = .removed } == ["Duplicate", "Move", "Rename…", "Export As…"], "nor a document's commands")
    check(gone { $0.printingPreference = .removed } == ["Print…"], "nor printing")
    check(gone { $0.toolbarPreference = .removed } == ["Show Toolbar", "Customize Toolbar…"], "nor the toolbar's")
    check(gone { $0.sidebarPreference = .removed } == ["Show Sidebar"], "nor the sidebar's")
    check(gone { $0.inspectorPreference = .removed } == ["Show Inspector"], "nor the inspector's")
    check(gone { $0.textFormattingPreference = .removed }.contains(UIMenu.Identifier.format.rawValue), "the Format menu goes as a whole")
    let find: Set<String> = [UIMenu.Identifier.findPanel.rawValue, "Find…", "Find & Replace", "Find Next", "Find Previous", "Use Selection for Find"]
    check(gone { $0.findingPreference = .removed } == find, "the panel group goes with finding")
    check(gone { $0.findingConfiguration.style = .nonEditableText } == ["Find & Replace"], "text that is only read has no replacing")
    check(gone { $0.findingConfiguration.style = .editableText }.isEmpty, "text that is edited has it")
    let search = started { $0.findingConfiguration.style = .search }
    check(all.subtracting(search) == find && search.contains("Search"), "a search is one command")
    check(gone { $0.printingPreference = .included }.isEmpty, "included is as automatic")

    let one = UIMainMenuSystem.Configuration()
    one.printingPreference = .removed
    one.findingConfiguration.style = .search
    let copy = one.copy() as! UIMainMenuSystem.Configuration
    check(copy !== one && copy == one && copy.findingConfiguration !== one.findingConfiguration && copy.findingConfiguration.style == .search,
          "a copy is equal, with a finding configuration of its own")
    check(copy != UIMainMenuSystem.Configuration(), "and not equal to another")
    system.setBuildConfiguration(UIMainMenuSystem.Configuration(), buildHandler: nil)
}

@MainActor func testActionExtras() {
    // Observed: the text capture action's title.
    let capture = UIAction.captureTextFromCamera(responder: UITextField(frame: .zero), identifier: nil)
    check(capture.title == "Scan Text", "the text capture action is titled Scan Text")
    let named = UIAction.captureTextFromCamera(responder: UITextField(frame: .zero), identifier: UIAction.Identifier("x"))
    check(named.identifier.rawValue == "x", "the text capture action takes the identifier")
}

/// The top-level values of an object's keyed archive, with objects as their class names.
func archivedValues(_ object: NSObject) -> [String: Any] {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false),
          let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
          let objects = plist["$objects"] as? [Any], let root = objects.dropFirst().first as? [String: Any] else { return [:] }
    var values: [String: Any] = [:]
    for (key, value) in root where key != "$class" {
        let text = "\(value)"
        if text.contains("CFKeyedArchiverUID"), let index = Int(text.split(separator: "=").last!.trimmingCharacters(in: CharacterSet(charactersIn: " }>"))) {
            values[key] = objects[index]
        } else {
            values[key] = value
        }
    }
    return values
}

func unarchived<T: NSObject>(_ object: NSObject, as type: T.Type) -> T? {
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false),
          let reader = try? NSKeyedUnarchiver(forReadingFrom: data) else { return nil }
    reader.requiresSecureCoding = false
    return reader.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? T
}

@available(iOS 26.0, macCatalyst 26.0, *)
@MainActor func testBarItemArchiving() {
    // Observed: only changed values are written, UIEnabled always.
    let item = UIBarButtonItem(title: "T", style: .done, target: nil, action: #selector(UIResponder.copy(_:)))
    item.tag = 3
    item.width = 20
    item.isHidden = true
    item.identifier = "id"
    let values = archivedValues(item)
    check(Set(values.keys) == ["UIEnabled", "UITitle", "UITag", "UIWidth", "UIStyle", "UIAction", "UIItemHidden", "UIIdentifier"], "a bar button item writes its changed values")
    check(values["UITitle"] as? String == "T" && values["UIAction"] as? String == "copy:", "a bar button item writes its title and action")
    let back = unarchived(item, as: UIBarButtonItem.self)
    check(back?.title == "T" && back?.tag == 3 && back?.width == 20 && back?.style == .done, "a bar button item reads back")
    check(back?.isHidden == true && back?.identifier == "id" && back?.action == #selector(UIResponder.copy(_:)), "a bar button item's state reads back")
    let space = archivedValues(UIBarButtonItem.fixedSpace(5))
    check(UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil).hidesSharedBackground, "a flexible space hides the shared background")
    check(!UIBarButtonItem(barButtonSystemItem: .add, target: nil, action: nil).hidesSharedBackground, "an add item shares the background")
    check(space["UISystemItem"] as? Int == 6 && space["UIIsSystemItem"] as? Bool == true && space["UIHidesSharedBG"] as? Bool == true, "a fixed space writes its system item")

    let tab = UITabBarItem(title: "x", image: nil, tag: 2)
    tab.badgeValue = "1"
    check(Set(archivedValues(tab).keys) == ["UIEnabled", "UITitle", "UITag", "UIBadgeValue"], "a tab bar item writes its badge")
    check(unarchived(tab, as: UITabBarItem.self)?.badgeValue == "1", "a tab bar item's badge reads back")

    let group = UIBarButtonItemGroup.movableGroup(customizationIdentifier: "cid", representativeItem: nil, items: [])
    let groupValues = archivedValues(group)
    check(groupValues["UICustomizationIdentifier"] as? String == "cid" && groupValues["UICustomizationDisposition"] as? Int == 1, "a movable group writes its customization")

    let navigation = UINavigationItem(title: "N")
    navigation.prompt = "p"
    navigation.largeTitleDisplayMode = .never
    navigation.leftBarButtonItems = [UIBarButtonItem(title: "l", style: .plain, target: nil, action: nil)]
    let navigationValues = archivedValues(navigation)
    check(navigationValues["UILargeTitleDisplayMode"] as? Int == 2 && navigationValues["UIPrompt"] as? String == "p", "a navigation item writes its prompt and display mode")
    check(navigationValues["UILeftBarButtonItem"] != nil && navigationValues["UILeftBarButtonItems"] != nil, "a navigation item writes its left items")
    check(archivedValues(UINavigationItem()).keys.contains("UILargeTitleDisplayMode"), "a new navigation item writes its display mode")
    let navigationBack = unarchived(navigation, as: UINavigationItem.self)
    check(navigationBack?.title == "N" && navigationBack?.largeTitleDisplayMode == .never && navigationBack?.leftBarButtonItems?.first?.title == "l", "a navigation item reads back")

    let badged = UIBarButtonItem(title: "b", style: .plain, target: nil, action: nil)
    badged.badge = .string("hi")
    check(badged.badge?.stringValue == "hi", "a bar button item keeps its badge")
    badged.badge = .count(4)
    check(badged.badge == .count(4), "a count badge reads back")
    check(!archivedValues(badged).keys.contains { $0.lowercased().contains("badge") }, "a bar button item does not write its badge")
}

func testBarAppearanceArchiving() {
    // Observed: the background style a configure method chose, 3 for a new navigation bar appearance.
    let opaque = UIBarAppearance()
    opaque.configureWithOpaqueBackground()
    check(archivedValues(opaque)["Background.Style"] as? Int == 2, "an opaque appearance writes style 2")
    let transparent = UIToolbarAppearance()
    transparent.configureWithTransparentBackground()
    check(archivedValues(transparent)["Background.Style"] as? Int == 3, "a transparent appearance writes style 3")
    check(archivedValues(UIBarAppearance())["Background.Style"] as? Int == 1, "a new appearance writes style 1")
    check(archivedValues(UINavigationBarAppearance())["Background.Style"] as? Int == 3, "a new navigation bar appearance writes style 3")
    let tab = UITabBarAppearance()
    tab.stackedItemSpacing = 3
    tab.stackedItemPositioning = .centered
    let tabValues = archivedValues(tab)
    check(tabValues["Layout.Spacing"] as? Double == 3 && tabValues["Layout.Positioning"] as? Int == 2, "a tab bar appearance writes its layout")
    let back = unarchived(tab, as: UITabBarAppearance.self)
    check(back?.stackedItemSpacing == 3 && back?.stackedItemPositioning == .centered, "a tab bar appearance reads back")
    let opaqueBack = unarchived(opaque, as: UIBarAppearance.self)
    check(opaqueBack?.idiom == opaque.idiom && opaqueBack?.shadowColor != nil, "an appearance reads back its idiom and background")
}
