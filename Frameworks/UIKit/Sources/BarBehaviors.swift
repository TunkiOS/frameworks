import Foundation

// What bars and their items do beyond what they show: springing open under a drag, and the hints about bars that stand
// upright or shrink.

@objc(UIBarBehaviors) @implementation
extension UIBarButtonItem {
    /// Which way round the item goes in an upright bar; no bar here stands upright.
    @available(iOS 27.1, macCatalyst 27.1, *)
    @objc var axisBehavior: UIBarButtonItem.AxisBehavior {
        get { UIBarButtonItem.AxisBehavior(rawValue: axisValue) ?? .automatic }
        set { axisValue = newValue.rawValue }
    }

    /// Whether the item goes without the room around its content; not at first.
    ///
    /// QUIRK: an item without it is as wide as what it shows, and at least 44 points, so that one with a small image gets
    /// wider; a custom view keeps its size. Observed on Mac Catalyst 27.0, pinned by runBarBehaviorTests.
    @available(iOS 27.0, macCatalyst 27.0, *)
    @objc(paddingRemoved) var isPaddingRemoved: Bool {
        @objc(isPaddingRemoved) get { paddingRemovedValue }
        @objc(setPaddingRemoved:) set {
            paddingRemovedValue = newValue
            itemChanged()
        }
    }

    /// Whether a drag held over the item does what a tap does; not at first.
    @objc(springLoaded) var isSpringLoaded: Bool {
        @objc(isSpringLoaded) get { springLoadedValue }
        set { springLoadedValue = newValue }
    }
}

@objc(UIBarBehaviors) @implementation
extension UITab {
    /// Whether a drag held over the tab selects it, which the tab bar item follows; true at first.
    ///
    /// QUIRK: a tab starts with it on, where a tab bar item starts with it off, and changing its item leaves the tab as
    /// it is; observed on Mac Catalyst 27.0, pinned by runBarSpringLoadingTests.
    @objc(springLoaded) var isSpringLoaded: Bool {
        @objc(isSpringLoaded) get { springLoadedValue }
        set { springLoadedValue = newValue; item?.springLoadedValue = newValue }
    }
}

@objc(UIBarBehaviors) @implementation
extension UITabBar {
    /// Whether a drag held over an item selects it.
    ///
    /// QUIRK: turning it on or off turns it on or off for every item of the bar and its tab, and an item added while it
    /// is on gets it too and keeps it; observed on Mac Catalyst 27.0, pinned by runBarSpringLoadingTests.
    @objc(springLoaded) var isSpringLoaded: Bool {
        @objc(isSpringLoaded) get { springLoadedValue }
        set {
            springLoadedValue = newValue
            for item in list ?? [] { item.springLoadedValue = newValue; item.tab?.springLoadedValue = newValue }
        }
    }
}

@objc(UIBarBehaviors) @implementation
extension UITabBarItem {
    /// Whether a drag held over the item selects it. The bar's own value sets that of its items.
    @objc(springLoaded) var isSpringLoaded: Bool {
        @objc(isSpringLoaded) get { springLoadedValue }
        set { springLoadedValue = newValue }
    }
}

@objc(UIBarBehaviors) @implementation
extension UINavigationBar {
    /// The style the bar has.
    ///
    /// QUIRK: it is the iPad's, whatever style is preferred and in any width; observed on Mac Catalyst 27.0, pinned by
    /// runBarBehaviorTests.
    @available(iOS 16.0, macCatalyst 16.0, *)
    @objc var behavioralStyle: UIBehavioralStyle { .pad }

    /// The style the program would like; automatic at first.
    @available(iOS 16.0, macCatalyst 16.0, *)
    @objc var preferredBehavioralStyle: UIBehavioralStyle {
        get { UIBehavioralStyle(rawValue: preferredStyle) ?? .automatic }
        set { preferredStyle = newValue.rawValue }
    }
}

@objc(UIBarBehaviors) @implementation
extension UINavigationController {
    /// Whether an outer container may show the bars; none does here.
    @available(iOS 27.3, macCatalyst 27.3, *)
    @objc var barContainerBehavior: UIBarContainerBehavior {
        get { UIBarContainerBehavior(rawValue: nav.barContainer) ?? .automatic }
        set { nav.barContainer = newValue.rawValue }
    }
}

@objc(UIBarBehaviors) @implementation
extension UINavigationItem {
    /// How the navigation bar shrinks as content scrolls.
    ///
    /// QUIRK: it is never missing: an item starts with three automatic choices; observed on Mac Catalyst 27.0, pinned by
    /// runBarBehaviorTests.
    @available(iOS 27.0, macCatalyst 27.0, *)
    @objc(navigationBarMinimization) var __navigationBarMinimization: __UIBarMinimization {
        get {
            if let kept = minimizationValue as? __UIBarMinimization { return kept }
            let made = __UIBarMinimization()
            minimizationValue = made
            return made
        }
        set { minimizationValue = newValue.copy(with: nil) as AnyObject }
    }

    /// What an upright bar gives up first; no bar here stands upright.
    @available(iOS 27.1, macCatalyst 27.1, *)
    @objc var verticalBarCompressionBehavior: UIVerticalBarCompressionBehavior {
        get { UIVerticalBarCompressionBehavior(rawValue: compressionValue) ?? .automatic }
        set { compressionValue = newValue.rawValue }
    }

    /// What a popover for the items that do not fit points at: the overflow button, while the bar shows it.
    ///
    /// QUIRK: nil while there is no such button; observed on Mac Catalyst 27.0, pinned by runItemGroupTests.
    @available(iOS 16.0, macCatalyst 16.0, *)
    @objc var overflowPresentationSource: (any UIPopoverPresentationControllerSourceItem)? {
        guard let bar, let button = bar.hosted.own?.overflow, bar.frame(of: button) != nil else { return nil }
        return button
    }
}
