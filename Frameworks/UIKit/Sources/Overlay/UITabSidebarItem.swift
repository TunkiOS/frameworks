import UIKitPrivate
import Foundation

// The rows of a tab bar controller's sidebar, which TabSidebarView shows. An
// item keeps what its row shows: per Apple's documentation of
// UITabSidebarItem, an item made from a request starts with the default
// sidebar content filled in from its tab or action, the default sidebar
// background and no accessories. The Swift side is in `Overlay/Bars.swift`.

/// What a sidebar item keeps, in Swift's terms.
final class SidebarItemRecord {
    /// The content, as given in Swift or Objective-C.
    var content: StoredContent?
    /// The background.
    var background = UIBackgroundConfiguration.listSidebarCell()
    /// The accessories, as the Objective-C objects.
    var accessories: [__UICellAccessory] = []
    /// The row's state; unselected at first.
    var state = UICellConfigurationState(traitCollection: UITraitCollection())
}

@objc @implementation
extension UITabSidebarItem {
    @nonobjc final var record = SidebarItemRecord()
    @nonobjc final var shownTab: UITab?
    @nonobjc final var shownAction: UIAction?

    @objc override init() { super.init() }

    /// An item for the request's tab or action, its content's text and image
    /// taken from it.
    @objc(itemFromRequest:) class func _compatItem(from request: UITabSidebarItem.Request) -> Self {
        let item = (self as NSObject.Type).init() as! Self
        item.shownTab = request.__tab
        item.shownAction = request.__action
        var content = UIListContentConfiguration.sidebarCell()
        content.text = request.__tab?.title ?? request.__action?.title
        content.image = request.__tab?.image ?? request.__action?.image
        item.record.content = .swift(content)
        return item
    }

    @objc(tab) var __tab: UITab? { shownTab }
    @objc(action) var __action: UIAction? { shownAction }

    @objc(configurationState) var __configurationState: __UICellConfigurationState { record.state._bridgeToObjectiveC() }

    @objc(contentConfiguration) var __contentConfiguration: any __UIContentConfiguration {
        get { (record.content?.objcValue) ?? __UIListContentConfiguration.make(.sidebarCell()) }
        set { record.content = StoredContent.from(objc: newValue) }
    }

    @objc(backgroundConfiguration) var __backgroundConfiguration: __UIBackgroundConfiguration {
        get { backgroundObject(record.background)! }
        set { record.background = backgroundValue(newValue) ?? .listSidebarCell() }
    }

    @objc(accessories) var __accessories: [__UICellAccessory] {
        get { record.accessories }
        set { record.accessories = newValue.map { $0.copy() as! __UICellAccessory } }
    }

    @objc(defaultContentConfiguration) func __defaultContentConfiguration() -> __UIListContentConfiguration {
        __UIListContentConfiguration.make(.sidebarCell())
    }

    @objc(defaultBackgroundConfiguration) func __defaultBackgroundConfiguration() -> __UIBackgroundConfiguration {
        backgroundObject(.listSidebarCell())!
    }

    /// A new item showing the same thing, with copies of what it shows.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = UITabSidebarItem()
        made.shownTab = shownTab
        made.shownAction = shownAction
        made.record.content = record.content
        made.record.background = record.background
        made.record.accessories = record.accessories
        made.record.state = record.state
        return made
    }
}

@objc @implementation
extension UITabSidebarItem.Request {
    @nonobjc final var askedTab: UITab?
    @nonobjc final var askedAction: UIAction?

    /// A request for no tab and no action.
    @objc override init() { super.init() }

    @objc(initForCompatTab:action:) init(forCompatTab tab: UITab?, action: UIAction?) {
        askedTab = tab
        askedAction = action
        super.init()
    }

    @objc(tab) var __tab: UITab? { askedTab }
    @objc(action) var __action: UIAction? { askedAction }
}
