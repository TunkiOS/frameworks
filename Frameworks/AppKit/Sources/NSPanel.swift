#if os(macOS)
import Foundation

private final class PanelState {
    var floating = false
    var becomesKeyOnlyIfNeeded = false
    var worksWhenModal = false
}

@objc @implementation
extension NSPanel {
    @nonobjc private var panel = PanelState()

    /// Makes a panel around the content rectangle.
    @objc(initWithContentRect:styleMask:backing:defer:)
    override init(contentRect: NSRect, styleMask style: NSWindow.StyleMask, backing backingStoreType: NSWindow.BackingStoreType, `defer` flag: Bool) {
        super.init(contentRect: contentRect, styleMask: style, backing: backingStoreType, defer: flag)
    }

    /// Makes a panel around the content rectangle, on the screen.
    @objc(initWithContentRect:styleMask:backing:defer:screen:)
    override init(contentRect: NSRect, styleMask style: NSWindow.StyleMask, backing backingStoreType: NSWindow.BackingStoreType, `defer` flag: Bool, screen: NSScreen?) {
        super.init(contentRect: contentRect, styleMask: style, backing: backingStoreType, defer: flag, screen: screen)
    }

    /// Whether the panel floats above ordinary windows.
    @objc(floatingPanel) public override var isFloatingPanel: Bool {
        @objc(isFloatingPanel) get { panel.floating }
        @objc(setFloatingPanel:) set { panel.floating = newValue }
    }

    /// Whether the panel becomes key only when a view in it needs typing.
    @objc var becomesKeyOnlyIfNeeded: Bool {
        get { panel.becomesKeyOnlyIfNeeded }
        set { panel.becomesKeyOnlyIfNeeded = newValue }
    }

    /// Whether the panel takes events while another window runs modally.
    @objc public override var worksWhenModal: Bool {
        get { panel.worksWhenModal }
        set { panel.worksWhenModal = newValue }
    }

    /// A panel never becomes the main window.
    @objc public override var canBecomeMainWindow: Bool { false }
}
#endif
