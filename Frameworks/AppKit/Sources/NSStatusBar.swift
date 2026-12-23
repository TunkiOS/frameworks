#if os(macOS)
import AppKitPrivate
import Foundation

// The status bar's items. There is no menu bar here: each item keeps its
// length, button or view, menu, visibility and autosave name as state, and
// sits in a window of its own that is never shown, sized as the item would
// be in the bar, so that the app can measure and draw it.

/// The menu bar's status bar, made the first time it is asked for.
private enum SystemStatusBar {
    nonisolated(unsafe) static let bar: NSStatusBar = {
        let bar = NSStatusBar()
        bar.isSystemBar = true
        return bar
    }()
}

@objc @implementation
extension NSStatusBar {
    /// The items, from first made to last, until they are removed.
    private var barItems: [NSStatusItem] = []
    /// Whether this is the menu bar's status bar.
    @nonobjc final var isSystemBar = false
    /// The items, from first made to last; for the platform backend.
    @nonobjc final var items: [NSStatusItem] { barItems }

    /// The menu bar's status bar, the same object every time.
    @objc(systemStatusBar) class var system: NSStatusBar { SystemStatusBar.bar }

    /// Makes an item of the length at the end of the bar.
    @objc(statusItemWithLength:) func statusItem(withLength length: CGFloat) -> NSStatusItem {
        let item = NSStatusItem()
        item.attach(to: self, length: length)
        barItems.append(item)
        return item
    }

    /// Takes the item out of the bar; it keeps its bar and button.
    @objc(removeStatusItem:) func removeStatusItem(_ item: NSStatusItem) {
        barItems.removeAll { $0 === item }
    }

    /// A status bar runs from left to right.
    @objc(vertical) var isVertical: Bool {
        @objc(isVertical) get { false }
    }

    /// The bar's height.
    @objc var thickness: CGFloat {
        CGFloat(isSystemBar ? StatusItemLayout.systemThickness : StatusItemLayout.otherThickness)
    }
}
#endif
