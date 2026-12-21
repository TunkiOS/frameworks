#if os(macOS)
import Foundation

// A panel is a window with three settings of its own, which never becomes
// the main window.

@objc @implementation
extension NSPanel {
    private var panelFloats = false
    private var panelKeyOnlyIfNeeded = false
    private var panelWorksWhenModal = false

    /// Makes a panel.
    @objc(initWithContentRect:styleMask:backing:defer:)
    override init(contentRect: NSRect, styleMask style: NSWindow.StyleMask, backing backingStoreType: NSWindow.BackingStoreType, `defer` flag: Bool) {
        super.init(contentRect: contentRect, styleMask: style, backing: backingStoreType, defer: flag)
    }

    /// Makes a panel on the screen.
    @objc(initWithContentRect:styleMask:backing:defer:screen:)
    override init(contentRect: NSRect, styleMask style: NSWindow.StyleMask, backing backingStoreType: NSWindow.BackingStoreType, `defer` flag: Bool, screen: NSScreen?) {
        super.init(contentRect: contentRect, styleMask: style, backing: backingStoreType, defer: flag, screen: screen)
    }

    /// Whether the panel floats.
    @objc(floatingPanel) public override var isFloatingPanel: Bool {
        @objc(isFloatingPanel) get { panelFloats }
        set { panelFloats = newValue }
    }
    /// Whether the panel takes the keyboard only when needed.
    @objc var becomesKeyOnlyIfNeeded: Bool {
        get { panelKeyOnlyIfNeeded }
        set { panelKeyOnlyIfNeeded = newValue }
    }
    /// Whether the panel works while a modal window runs.
    @objc public override var worksWhenModal: Bool {
        get { panelWorksWhenModal }
        set { panelWorksWhenModal = newValue }
    }

    /// A panel never becomes the main window.
    @objc public override var canBecomeMainWindow: Bool { false }
}
#endif
