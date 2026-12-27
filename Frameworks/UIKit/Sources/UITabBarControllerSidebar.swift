import Foundation

@available(iOS 18.0, macCatalyst 18.0, *)
@objc @implementation
extension __UITabSidebarScrollTarget {
    @nonobjc final var kind = 0
    @nonobjc final weak var tab: UITab?

    /// A new target for the header.
    ///
    /// QUIRK: each call makes a new target; observed on Mac Catalyst 27.0,
    /// pinned by `testSidebarDefaults`.
    @objc class func targetForHeader() -> Self { made(0, nil) }
    /// A new target for the footer.
    @objc class func targetForFooter() -> Self { made(1, nil) }
    /// A new target for the tab's row.
    @objc(targetForTab:) class func targetForTab(_ tab: UITab) -> Self { made(2, tab) }

    /// The tab of a tab target.
    @objc var _compatTab: UITab? { tab }
    /// What the target points at.
    @objc var _compatKind: Int { kind }
}

@available(iOS 18.0, macCatalyst 18.0, *)
extension __UITabSidebarScrollTarget {
    @nonobjc private class func made(_ kind: Int, _ tab: UITab?) -> Self {
        let target = __UITabSidebarScrollTarget()
        target.kind = kind
        target.tab = tab
        return target as! Self
    }
}

@available(iOS 18.0, macCatalyst 18.0, *)
@objc @implementation
extension UITabBarController.Sidebar {
    @nonobjc final weak var tabBarController: UITabBarController?

    /// A sidebar of no tab bar controller, which keeps its values and shows nothing.
    @objc override init() {
        super.init()
    }

    /// The sidebar of the tab bar controller.
    @objc(initForCompatTabBarController:) init(forCompatTabBarController tabBarController: UITabBarController) {
        self.tabBarController = tabBarController
        super.init()
    }

    /// The object told about the sidebar's items and changes.
    @objc weak var delegate: (any UITabBarController.Sidebar.Delegate)? {
        didSet { view?.reload() }
    }
    /// Whether the sidebar can be shown.
    ///
    /// QUIRK: false for a tab bar controller in no window; observed on Mac
    /// Catalyst 27.0, pinned by `testSidebarDefaults`. In a window it is what
    /// TabSidebar.isAvailable says.
    @available(iOS 27.0, macCatalyst 27.0, *)
    @objc var isAvailable: Bool { tabBarController?.canShowSidebar ?? false }
    /// Where the tabs should go.
    @nonobjc final var placementValue = 0
    @available(iOS 27.0, macCatalyst 27.0, *)
    @objc var preferredPlacement: UITabBarController.Sidebar.Placement {
        get { UITabBarController.Sidebar.Placement(rawValue: placementValue) ?? .automatic }
        set { placementValue = newValue.rawValue; tabBarController?.layoutTabs() }
    }
    @nonobjc final var hiddenValue = false
    /// Whether the sidebar is hidden.
    @objc(isHidden) final func hiddenGetter() -> Bool { hiddenValue }
    @objc(hidden) var isHidden: Bool {
        get { hiddenValue }
        set {
            guard hiddenValue != newValue else { return }
            hiddenValue = newValue
            tabBarController?.sidebarVisibilityChanged()
        }
    }
    /// How the sidebar should sit next to the content.
    @objc var preferredLayout: UITabBarController.Sidebar.Layout = .automatic {
        didSet { tabBarController?.layoutTabs() }
    }
    /// Items for the navigation bar's overflow menu.
    @nonobjc final var overflowItems: AnyObject?
    @available(iOS 18.2, macCatalyst 18.2, *)
    @objc var navigationOverflowItems: UIDeferredMenuElement? {
        get { overflowItems as? UIDeferredMenuElement }
        set { overflowItems = newValue }
    }
    @nonobjc final var header: (any __UIContentConfiguration)?
    @nonobjc final var footer: (any __UIContentConfiguration)?
    /// The content above the tabs; a copy is kept.
    @objc(headerContentConfiguration) var __headerContentConfiguration: (any __UIContentConfiguration)? {
        get { header }
        set { header = newValue.map { $0.copy() as! any __UIContentConfiguration }; view?.reloadEnds() }
    }
    /// The content below the tabs; a copy is kept.
    @objc(footerContentConfiguration) var __footerContentConfiguration: (any __UIContentConfiguration)? {
        get { footer }
        set { footer = newValue.map { $0.copy() as! any __UIContentConfiguration }; view?.reloadEnds() }
    }
    /// A view at the bottom of the sidebar.
    @objc var bottomBarView: UIView? {
        didSet { view?.reloadEnds() }
    }
    /// The view of the sidebar on screen.
    @nonobjc final var view: TabSidebarView? { tabBarController?.record.sidebarView }

    /// Scrolls the rows of the sidebar on screen to a tab's row or to an end.
    @objc(scrollToTarget:animated:) func __scroll(to target: __UITabSidebarScrollTarget, animated: Bool) { view?.scroll(to: target, animated: animated) }
    /// Asks for the item of a tab on screen again.
    @objc(reconfigureItemForTab:) func reconfigureItem(for tab: UITab) { view?.reconfigure(tab) }
}
