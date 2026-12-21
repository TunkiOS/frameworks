#if os(macOS)
import Foundation

private final class GroupTouchBarItemState {
    var groupTouchBar = NSTouchBar()
    var customizationLabel = ""
    var direction = NSUserInterfaceLayoutDirection.leftToRight
    var prefersEqualWidths = false
}

@objc @implementation
extension NSGroupTouchBarItem {
    @nonobjc private var group = GroupTouchBarItemState()

    /// The bar holding the items.
    @objc var groupTouchBar: NSTouchBar {
        get { group.groupTouchBar }
        set { group.groupTouchBar = newValue }
    }

    /// The group's view: none of its own, the items show in its bar.
    @objc public override var view: NSView? { nil }

    /// The palette name; nil sets it back to empty.
    @objc public override var customizationLabel: String {
        get { group.customizationLabel }
        set { group.customizationLabel = newValue }
    }

    /// The direction the items run in; left to right unless set.
    @objc var groupUserInterfaceLayoutDirection: NSUserInterfaceLayoutDirection {
        get { group.direction }
        set { group.direction = newValue }
    }

    /// Whether the items are made equally wide.
    @objc var prefersEqualWidths: Bool {
        get { group.prefersEqualWidths }
        set { group.prefersEqualWidths = newValue }
    }
}
#endif
