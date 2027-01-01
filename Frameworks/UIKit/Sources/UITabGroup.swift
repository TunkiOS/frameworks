import Foundation

@objc @implementation
extension UITabGroup {
    /// A group with no identifier, title or children. The system's raises when it is given children, on Mac Catalyst 27.0;
    /// this one takes them.
    @objc override init() {
        super.init()
    }

    /// A group with a title, an image, an identifier, children, and a block that makes its controller.
    @objc(initWithTitle:image:identifier:children:viewControllerProvider:)
    init(title: String, image: UIImage?, identifier: String, children: [UITab],
         viewControllerProvider: ((UITab) -> UIViewController)?) {
        super.init(title: title, image: image, identifier: identifier, viewControllerProvider: viewControllerProvider)
        self.children = children
    }

    @nonobjc final var childList: [UITab] = []
    @nonobjc final var chosen: UITab?

    /// The selected child; a tab that is not a child is ignored. Nil at first.
    @objc var selectedChild: UITab? {
        get { chosen }
        set {
            guard let newValue else { chosen = nil; return }
            guard childList.contains(where: { $0 === newValue }) else { return }
            chosen = newValue
        }
    }

    /// The identifier of the child selected when none has been.
    @objc var defaultChildIdentifier: String?

    /// The children; this group becomes their parent, and tabs that leave lose it.
    @objc var children: [UITab] {
        get { childList }
        set {
            for old in childList where !newValue.contains(where: { $0 === old }) && old.parentGroup === self {
                old.parentGroup = nil
            }
            childList = newValue
            for child in newValue { child.parentGroup = self }
            if let chosen, !newValue.contains(where: { $0 === chosen }) { self.chosen = nil }
            tabBarController?.tabsDidChange()
        }
    }

    /// Whether the user may reorder the children.
    @objc var allowsReordering = false

    /// The identifiers in the order the user chose; empty for the given order.
    @objc var displayOrderIdentifiers: [String] = [] {
        didSet { if displayOrderIdentifiers != oldValue { tabBarController?.record.sidebarView?.reload() } }
    }

    /// The children in display order: those named by the display order first, then the rest.
    @objc var displayOrder: [UITab] {
        var ordered: [UITab] = []
        for identifier in displayOrderIdentifiers {
            if let tab = childList.first(where: { $0.identifier == identifier }), !ordered.contains(where: { $0 === tab }) {
                ordered.append(tab)
            }
        }
        for tab in childList where !ordered.contains(where: { $0 === tab }) { ordered.append(tab) }
        return ordered
    }

    /// The tab with an identifier among the children and their descendants.
    @objc(tabForIdentifier:) func tab(forIdentifier identifier: String) -> UITab? {
        for child in childList {
            if child.identifier == identifier { return child }
            if let group = child as? UITabGroup, let found = group.tab(forIdentifier: identifier) { return found }
        }
        return nil
    }

    /// The navigation controller that shows the selected descendant.
    @objc var managingNavigationController: UINavigationController?

    /// The actions shown with the group in the sidebar.
    @objc var sidebarActions: [UIAction] = []

    /// How the group shows in the sidebar.
    @objc var sidebarAppearance: UITabGroup.SidebarAppearance = .automatic

    /// Whether selecting the group in the sidebar shows its own controller.
    @objc var isSidebarDestination = false

    @nonobjc final var collapsedByDefaultValue = false

    /// Whether the group starts out collapsed in the sidebar.
    @objc(collapsedByDefault) var isCollapsedByDefault: Bool {
        @objc(isCollapsedByDefault) get { collapsedByDefaultValue }
        set { collapsedByDefaultValue = newValue }
    }
}
