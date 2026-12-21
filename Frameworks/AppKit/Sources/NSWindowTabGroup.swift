#if os(macOS)
import Foundation

/// A window of a group, held without retaining it.
private struct Member {
    weak var window: NSWindow?
}

@objc @implementation
extension NSWindowTabGroup {
    @nonobjc private var members: [Member] = []
    private var showsOverview = false
    private var forcesTabBar = false
    private weak var chosen: NSWindow?

    /// The tabbing identifier of the group's first window.
    @objc var identifier: NSWindow.TabbingIdentifier { windows.first?.tabbingIdentifier ?? "" }

    @objc var windows: [NSWindow] { members.compactMap(\.window) }

    @objc(overviewVisible) var isOverviewVisible: Bool {
        @objc(isOverviewVisible) get { showsOverview }
        set { showsOverview = newValue }
    }

    @objc(tabBarVisible) var isTabBarVisible: Bool {
        @objc(isTabBarVisible) get { forcesTabBar || windows.count > 1 }
    }

    /// The chosen window, or the first while none is chosen.
    @objc weak var selectedWindow: NSWindow? {
        get {
            if let chosen, windows.contains(where: { $0 === chosen }) { return chosen }
            return windows.first
        }
        set {
            guard let newValue, windows.contains(where: { $0 === newValue }) else { return }
            chosen = newValue
        }
    }

    @objc(addWindow:) func addWindow(_ window: NSWindow) {
        insertWindow(window, at: windows.count)
    }

    @objc(insertWindow:atIndex:) func insertWindow(_ window: NSWindow, at index: Int) {
        if let old = window.windowExtras.tabGroup, old !== self { old.forget(window) }
        forget(window)
        members.removeAll { $0.window == nil }
        members.insert(Member(window: window), at: max(0, min(index, members.count)))
        window.windowExtras.tabGroup = self
    }

    @objc(removeWindow:) func removeWindow(_ window: NSWindow) {
        guard windows.contains(where: { $0 === window }) else { return }
        forget(window)
        window.windowExtras.tabGroup = nil
    }

    /// Takes the window out of the list.
    @nonobjc final func forget(_ window: NSWindow) {
        members.removeAll { $0.window == nil || $0.window === window }
    }

    /// Turns the tab bar on or off for a group of one window.
    @nonobjc final func toggleTabBar() { forcesTabBar.toggle() }
}
#endif
