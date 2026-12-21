#if os(macOS)
import Foundation

@available(macOS 27.0, *) @objc @implementation
extension NSRefreshController {
    @nonobjc private final var refreshing = false
    @nonobjc private final var tint: NSColor?
    @nonobjc private final var title: NSAttributedString?
    @nonobjc private final var actionSelector: Selector?
    /// The scroll view the controller is attached to.
    @nonobjc final weak var scrollView: NSScrollView?

    @objc var isRefreshing: Bool { refreshing }

    @objc var tintColor: NSColor? {
        get { tint }
        set { tint = newValue }
    }

    @objc var attributedTitle: NSAttributedString? {
        get { title }
        set { title = newValue?.copy() as? NSAttributedString }
    }

    @objc weak var target: AnyObject?

    @objc var action: Selector? {
        get { actionSelector }
        set { actionSelector = newValue }
    }

    /// Shows the progress in the scroll view.
    /// QUIRK: a controller whose scroll view is not in a window, or that has none, does not start
    /// refreshing (observed on macOS 27.0.1); pinned by ViewControllerAdditionTests.
    @objc func beginRefreshing() {
        guard scrollView?.window != nil else { return }
        refreshing = true
    }

    @objc func endRefreshing() {
        refreshing = false
    }

    /// Begins a refresh the user asked for, and sends the action.
    @nonobjc final func userBeganRefresh() {
        guard !refreshing else { return }
        beginRefreshing()
        if let actionSelector { NSApplication.shared.sendAction(actionSelector, to: target, from: self) }
    }
}
#endif
