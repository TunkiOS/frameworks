import Foundation
import UIKit

// The Swift overlay of scenes, bars, sidebar items and arrangements. Expected
// values were recorded from the system's UIKit on Mac Catalyst 27.0 through a
// probe program with no scene manifest; the same checks run against it.
// Arrangements are iOS 27.1 API, which this Mac does not run, so their checks
// follow Apple's documentation and run only where 27.1 is.

/// A small drawn image, as symbol images are not registered here.
@MainActor private func overlayImage() -> UIImage {
    UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2)).image { _ in }
}

private final class OverlayRenameDelegate: UINavigationItemRenameDelegate {
    func navigationItem(_: UINavigationItem, didEndRenamingWith title: String) {}
}

@MainActor func runSceneOverlayTests() {
    guard #available(iOS 17.0, macCatalyst 17.0, *) else { return }
    let request = UISceneSessionActivationRequest()
    check(request.role == .windowApplication && request.session == nil && request.userActivity == nil && request.options == nil,
          "a request is for a new application window, with nothing else")
    check(request == request && request != UISceneSessionActivationRequest(), "requests are equal only to themselves")
    var withOptions = UISceneSessionActivationRequest(role: .windowApplication, userActivity: NSUserActivity(activityType: "a"))
    let options = UIWindowScene.ActivationRequestOptions()
    withOptions.options = options
    check(withOptions.options != nil && withOptions.options !== options, "a request copies its options")
    var changed = withOptions
    changed.userActivity = nil
    check(withOptions.userActivity != nil && changed.userActivity == nil, "requests are values")

    let placed = UIWindowScene.ActivationRequestOptions()
    check(placed.placement == nil, "options have no placement at first")
    placed.placement = .standard()
    check(placed.placement is UIWindowSceneStandardPlacement, "a standard placement is kept")
    placed.placement = .prominent()
    check(placed.placement is UIWindowSceneProminentPlacement, "and a prominent one")
    check(UIWindowSceneStandardPlacement() == UIWindowSceneStandardPlacement()
          && UIWindowSceneProminentPlacement().hashValue == UIWindowSceneProminentPlacement().hashValue,
          "placements of a kind are alike")

    let phone = UIWindowScene.GeometryPreferences.iOS()
    check(phone.interfaceOrientations == nil, "iOS preferences ask for no orientations")
    phone.interfaceOrientations = .landscapeLeft
    check(phone.interfaceOrientations == .landscapeLeft, "and keep those given")
    phone.interfaceOrientations = nil
    check(phone.interfaceOrientations == nil, "nil takes them away")
    check(UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: []).interfaceOrientations == nil, "an empty mask reads as nil")
    let mac = UIWindowScene.GeometryPreferences.Mac()
    check(mac.systemFrame == nil, "Mac preferences ask for no frame")
    mac.systemFrame = CGRect(x: 1, y: 2, width: 3, height: 4)
    check(mac.systemFrame == CGRect(x: 1, y: 2, width: 3, height: 4), "and keep the one given")
    mac.systemFrame = nil
    check(mac.systemFrame == nil, "nil takes it away")
    check(UIWindowScene.GeometryPreferences.Mac(systemFrame: .zero).systemFrame == .zero, "a zero frame is a frame")
    check(UIApplication.openNotificationSettingsURLString == "app-settings:notifications", "the notification settings address")

    let alternate = UIAction(title: "alt", image: overlayImage()) { _ in }
    let plain = UIWindowScene.ActivationAction(title: "Open", subtitle: "s", attributes: [.destructive]) { _ in nil }
    check(plain.title == "Open" && plain.subtitle == "s" && plain.attributes == [.destructive, .hidden],
          "a window action keeps what it is given and is hidden where one scene is shown")
    let untitled = UIWindowScene.ActivationAction(discoverabilityTitle: "d") { _ in nil }
    check(untitled.title == "Open in New Window" && untitled.discoverabilityTitle == "d", "with no title it has the standard one")
    let standIn = UIWindowScene.ActivationAction(title: "T", discoverabilityTitle: "dd", attributes: [.destructive], alternate: alternate) { _ in nil }
    check(standIn.title == "alt" && standIn.attributes == [] && standIn.discoverabilityTitle == nil,
          "with an alternate it takes the alternate's title and nothing given")
    let configuration = UIWindowScene.ActivationConfiguration(userActivity: NSUserActivity(activityType: "a"), options: placed)
    check(configuration.options === placed && configuration.preview == nil, "a configuration keeps its options")

    if #available(iOS 18.0, macCatalyst 18.0, *) {
        let launch = UIDocumentViewController.LaunchOptions()
        var background = UIBackgroundConfiguration.clear()
        background.backgroundColor = .red
        launch.background = background
        check(launch.background.backgroundColor == .red, "the launch options keep their background")
    }
}

@MainActor func runBarOverlayTests() {
    if #available(iOS 27.0, macCatalyst 27.0, *) {
        let standard = UIBarButtonItemVisibilityPriority.standard
        check(UIBarButtonItemVisibilityPriority(lowerThan: standard).rawValue == -1
              && UIBarButtonItemVisibilityPriority(higherThan: standard).rawValue == 1, "a priority just below or above another")
        check(UIBarButtonItemVisibilityPriority(lowerThan: .low).rawValue == UIBarButtonItemVisibilityPriority.low.rawValue - 1,
              "is one away")
        check(UIBarButtonItemVisibilityPriority.low < .high && !(UIBarButtonItemVisibilityPriority.high < .low), "priorities are ordered")
    }
    let action = UIAction(title: "Act", image: overlayImage()) { _ in }
    let menu = UIMenu(title: "M", children: [])
    let system = UIBarButtonItem(systemItem: .done, primaryAction: nil, menu: menu)
    check(system.style == .done && system.menu?.title == "M", "a system item with a menu")
    let systemAction = UIBarButtonItem(systemItem: .add, primaryAction: action)
    check(systemAction.title == nil && systemAction.image == nil, "a system item keeps its own look")
    let fromAction = UIBarButtonItem(title: nil, image: nil, primaryAction: action, menu: nil)
    check(fromAction.title == "Act" && fromAction.image != nil, "an item takes the action's title and image")
    let titled = UIBarButtonItem(title: "T", image: nil, primaryAction: action, menu: menu)
    check(titled.title == "T" && titled.image == nil && titled.menu?.title == "M", "a title given replaces both")
    let pictured = UIBarButtonItem(title: nil, image: overlayImage(), primaryAction: action, menu: nil)
    check(pictured.title == nil && pictured.image != nil, "and so does an image")
    let targeted = UIBarButtonItem(title: "X", image: nil, target: nil, action: #selector(UIResponder.copy(_:)), menu: menu)
    check(targeted.title == "X" && targeted.action == #selector(UIResponder.copy(_:)) && targeted.menu?.title == "M",
          "an item with a target, an action and a menu")
    if #available(iOS 16.0, macCatalyst 16.0, *) {
        let group = targeted.creatingOptionalGroup(customizationIdentifier: "cid")
        check(group.barButtonItems.count == 1 && group.barButtonItems.first === targeted && group.representativeItem == nil,
              "an optional group of the item alone")
    }
    if #available(iOS 17.0, macCatalyst 17.0, *) {
        targeted.addSymbolEffect(.bounce)
        targeted.removeAllSymbolEffects()
        targeted.setSymbolImage(overlayImage(), contentTransition: .replace)
        check(targeted.image != nil, "a content transition sets the image")
    }

    let item = UINavigationItem(title: "Hi")
    if #available(iOS 26.0, macCatalyst 26.0, *) {
        check(item.attributedTitle.map { String($0.characters) } == "Hi" && item.attributedSubtitle == nil,
              "the attributed title follows the title")
        item.attributedTitle = AttributedString("Big")
        check(item.title == "Big", "and sets it")
        item.title = "Again"
        check(item.attributedTitle.map { String($0.characters) } == "Again", "and follows it again")
        item.subtitle = "s"
        item.largeSubtitle = "ls"
        check(item.attributedSubtitle.map { String($0.characters) } == "s"
              && item.largeAttributedSubtitle.map { String($0.characters) } == "ls", "and the subtitles")
    }
    if #available(iOS 27.0, macCatalyst 27.0, *) {
        check(item.navigationBarMinimization == UIBarMinimization(), "a navigation bar minimizes automatically at first")
        var minimization = UIBarMinimization()
        minimization.minimizationBehavior = .onScrollDown
        item.navigationBarMinimization = minimization
        check(item.navigationBarMinimization.minimizationBehavior == .onScrollDown, "and keeps what it is given")
    }
    if #available(iOS 16.0, macCatalyst 16.0, *) {
        let delegate = OverlayRenameDelegate()
        let name = "hello.txt"
        let selection = name.startIndex..<name.index(name.startIndex, offsetBy: 5)
        let started = delegate.navigationItem(item, willBeginRenamingWith: name, selectedRange: selection)
        check(delegate.navigationItemShouldBeginRenaming(item) && started.0 == name && started.1 == selection
              && delegate.navigationItem(item, shouldEndRenamingWith: ""), "renaming's defaults allow everything and change nothing")
    }

    let layoutItem = NSCollectionLayoutItem(layoutSize: NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .absolute(10)))
    let row = NSCollectionLayoutGroup.horizontalGroup(with: NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .absolute(10)),
                                                      repeatingSubitem: layoutItem, count: 3)
    check(row.subitems.count == 1, "a repeating group keeps its one item")

    // Sidebar items are made by the sidebar from requests, which programs
    // cannot make; this framework has a request initializer of its own.
    if #available(iOS 18.0, macCatalyst 18.0, *),
       let requestClass = NSClassFromString("UITabSidebarItemRequest") as? NSObject.Type,
       requestClass.instancesRespond(to: NSSelectorFromString("initForCompatTab:action:")) {
        typealias MakeRequest = @convention(c) (AnyObject, Selector, AnyObject?, AnyObject?) -> AnyObject
        typealias MakeItem = @convention(c) (AnyClass, Selector, AnyObject) -> AnyObject
        let allocated = requestClass.perform(NSSelectorFromString("alloc"))!.takeUnretainedValue()
        let initializer = NSSelectorFromString("initForCompatTab:action:")
        let make = unsafeBitCast(class_getMethodImplementation(object_getClass(allocated), initializer)!, to: MakeRequest.self)
        let request = make(allocated, initializer, nil, action) as! UITabSidebarItem.Request
        let factory = NSSelectorFromString("itemFromRequest:")
        let itemMaker = unsafeBitCast(class_getMethodImplementation(object_getClass(UITabSidebarItem.self), factory)!, to: MakeItem.self)
        let sidebarItem = itemMaker(UITabSidebarItem.self, factory, request) as! UITabSidebarItem
        if case .action(let shown) = sidebarItem.content, case .action(let asked) = request.content {
            check(shown === action && asked === action, "a sidebar item shows its request's action")
        } else {
            check(false, "a sidebar item shows its request's action")
        }
        let content = sidebarItem.contentConfiguration as? UIListContentConfiguration
        check(content?.text == "Act" && content?.image != nil, "with the action's title and image")
        check(sidebarItem.backgroundConfiguration == .listSidebarCell() && sidebarItem.accessories.isEmpty
              && !sidebarItem.configurationState.isSelected, "a sidebar background, no accessories, unselected")
        sidebarItem.accessories = [.disclosureIndicator()]
        check(sidebarItem.accessories.count == 1, "accessories are kept")
        check(sidebarItem.defaultContentConfiguration().text == nil, "the default content has nothing filled in")
    }

    if #available(iOS 27.1, macCatalyst 27.1, *) {
        // From the documentation: a split or overlay arrangement holds its
        // places' properties, and the container reports a place for each
        // child it was given, nil for others.
        var split = UISplitArrangement.split.axes(.vertical)
        var properties = split.defaultViewProperties
        properties.width.preferred = .fractional(0.25)
        split.setViewProperties(properties, for: .primary)
        check(properties.width.minimum == .automatic && properties.layoutPriority == 0, "ranges start automatic")
        check(UISplitArrangement.Dimension.absolute(3) == .absolute(3) && UISplitArrangement.Dimension.absolute(3) != .fractional(3),
              "sizes compare by kind and amount")
        let container = UIArrangementViewController()
        let primary = UIViewController(), secondary = UIViewController()
        container.setViewController(primary, for: .primary)
        container.setViewController(secondary, for: .secondary)
        check(container.viewController(for: .primary) === primary && container.placement(for: secondary) == .secondary
              && container.placement(for: UIViewController()) == nil, "a container keeps a child in each place")
        container.updateArrangement(.overlay)
        check(container.state(for: .secondary)?.zIndex == 1 && container.state(for: .primary)?.isHidden == false,
              "an overlay puts the secondary in front")
        container.updateArrangement(split)
    }
}
