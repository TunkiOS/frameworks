#if os(macOS)
import Foundation

private final class GroupTouchBarItemState {
    var groupTouchBar = NSTouchBar()
    var customizationLabel = ""
    var direction = NSUserInterfaceLayoutDirection.leftToRight
    var prefersEqualWidths = false
    // QUIRK: on macOS 27.0.1 a new group gave -1 for its preferred item
    // width and the four standard ways of shrinking, one at a time, in
    // this order; pinned by TouchBarItemTests.
    var preferredItemWidth: CGFloat = -1
    var prioritizedCompressionOptions: [NSUserInterfaceCompressionOptions] = [
        .breakEqualWidths, .reduceMetrics, .hideText, .hideImages,
    ]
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

    /// The width given to each item when they are equally wide; -1 unless
    /// set.
    @objc var preferredItemWidth: CGFloat {
        get { group.preferredItemWidth }
        set { group.preferredItemWidth = newValue }
    }

    /// The ways the group is shrunk now: none, as nothing shrinks it without
    /// a Touch Bar to fit.
    @objc var effectiveCompressionOptions: NSUserInterfaceCompressionOptions { NSUserInterfaceCompressionOptions() }

    /// The ways the group may shrink, in the order tried.
    @objc var prioritizedCompressionOptions: [NSUserInterfaceCompressionOptions] {
        get { group.prioritizedCompressionOptions }
        set { group.prioritizedCompressionOptions = newValue }
    }
}
#endif
