import Foundation
import UIKitPrivate

@objc @implementation
extension UITab {
    /// A tab with a title, an image, an identifier, and a block that makes its controller on first use.
    @objc(initWithTitle:image:identifier:viewControllerProvider:)
    init(title: String, image: UIImage?, identifier: String, viewControllerProvider: ((UITab) -> UIViewController)?) {
        self.identifier = identifier
        self.title = title
        self.image = image
        provider = viewControllerProvider
        super.init()
    }

    /// A tab with no identifier, title or controller, which cannot be selected.
    /// QUIRK: the tab starts disabled, unlike others; observed on Mac Catalyst 27.0, pinned by runMadeConfigurationTests.
    /// The system's title and identifier are then nil, though declared as never nil; here they are empty.
    @objc override init() {
        identifier = ""
        title = ""
        super.init()
        enabledValue = false
        springLoadedValue = false
    }

    /// The tab's identifier, title and what else it has been given.
    /// QUIRK: the flags are named only when on, the lines and the image only when set; observed on Mac Catalyst 27.0,
    /// pinned by runMadeConfigurationTests.
    @objc public override var description: String {
        var parts = ["identifier=\(identifier)", "title=\(title)"]
        if let subtitle { parts.append("subtitle=\(subtitle)") }
        if let image { parts.append("image=\(TabDescription.short(image))") }
        if let badgeValue { parts.append("badgeValue=\(badgeValue)") }
        parts.append("placement=\(TabDescription.name(of: preferredPlacement))")
        if hiddenValue { parts.append("hidden=YES") }
        if enabledValue { parts.append("enabled=YES") }
        if allowsHiding { parts.append("allowsHiding=YES") }
        if let made { parts.append("viewController=\(TabDescription.short(made))") }
        if let group = self as? UITabGroup, !group.childList.isEmpty {
            parts.append("children=\(TabDescription.short(group.childList as NSArray))")
        }
        return "<\(NSStringFromClass(type(of: self))): \(addressText(self)): \(parts.joined(separator: ", "))>"
    }

    @nonobjc final var provider: ((UITab) -> UIViewController)?
    @nonobjc final var made: UIViewController?
    @nonobjc final weak var parentGroup: UITabGroup?
    @nonobjc final weak var controller: UITabBarController?
    /// The tab bar item that shows this tab in a tab bar controller's bar, once it has one.
    @nonobjc final var item: UITabBarItem?
    @nonobjc final var enabledValue = true
    @nonobjc final var hiddenValue = false
    @nonobjc final var hiddenByDefaultValue = false

    /// The identifier given at creation.
    @objc let identifier: String

    /// Whether the user can select the tab; true at first.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { enabledValue }
        set { enabledValue = newValue; item?.isEnabled = newValue }
    }

    /// The title, which the tab bar item follows.
    @objc var title: String {
        didSet { item?.title = title }
    }

    /// The image, which the tab bar item follows.
    @objc var image: UIImage? {
        didSet { item?.image = image }
    }

    /// The image while selected, which the tab bar item follows.
    @objc var selectedImage: UIImage? {
        didSet { item?.selectedImage = selectedImage }
    }

    /// A second line for the sidebar.
    @objc var subtitle: String?

    /// The badge text, which the tab bar item follows; nil for none.
    @objc var badgeValue: String? {
        didSet { item?.badgeValue = badgeValue }
    }

    /// QUIRK: a tab made with a title and an identifier is spring-loaded, and one made with nothing is not; observed on
    /// Mac Catalyst 27.0, pinned by runTabDefaultTests.
    @nonobjc final var springLoadedValue = true
    /// Where the tab may be placed; automatic at first.
    @objc var preferredPlacement: UITab.Placement = .automatic

    /// Anything the program keeps with the tab.
    @objc var userInfo: Any?

    /// The group the tab is a child of.
    @objc weak var parent: UITabGroup? { parentGroup }

    /// The tab bar controller the tab, or the group it is in, belongs to.
    @objc var tabBarController: UITabBarController? {
        controller ?? parentGroup?.tabBarController
    }

    /// The tab's controller, made by the provider the first time it is asked for.
    @objc var viewController: UIViewController? {
        if let made { return made }
        guard let provider else { return nil }
        let controller = provider(self)
        controller.barItems.tab = self
        made = controller
        return controller
    }

    /// The nearest group above the tab with a managing navigation controller.
    @objc var managingTabGroup: UITabGroup? {
        var current = parentGroup
        while let group = current {
            if group.managingNavigationController != nil { return group }
            current = group.parent
        }
        return nil
    }

    /// Whether the tab is hidden; a hidden tab leaves the tab bar.
    @objc(hidden) var isHidden: Bool {
        @objc(isHidden) get { hiddenValue }
        set {
            hiddenValue = newValue
            tabBarController?.tabsDidChange()
        }
    }

    /// Whether the tab starts out hidden.
    @objc(hiddenByDefault) var isHiddenByDefault: Bool {
        @objc(isHiddenByDefault) get { hiddenByDefaultValue }
        set { hiddenByDefaultValue = newValue }
    }

    /// Whether the user may hide the tab; false at first.
    @objc var allowsHiding = false

    /// Whether the tab is in a tab bar controller and not hidden, nor in a hidden group.
    @objc var hasVisiblePlacement: Bool {
        guard tabBarController != nil, !hiddenValue else { return false }
        return parentGroup?.hasVisiblePlacement ?? true
    }
}

@objc(UITab) @implementation
extension UIViewController {
    /// The tab whose provider made this controller.
    @objc weak var tab: UITab? { barItems.tab }
}

/// The words of a tab's description.
private enum TabDescription {
    /// An object as its class and address.
    static func short(_ object: NSObject) -> String {
        "<\(NSStringFromClass(type(of: object))): \(addressText(object))>"
    }

    static func name(of placement: UITab.Placement) -> String {
        switch placement {
        case .automatic: return ".automatic"
        case .default: return ".default"
        case .optional: return ".optional"
        case .pinned: return ".pinned"
        case .fixed: return ".fixed"
        case .sidebarOnly: return ".sidebarOnly"
        default: return "<unknown>(\(placement.rawValue))"
        }
    }
}
