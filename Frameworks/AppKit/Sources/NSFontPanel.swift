#if os(macOS)
import Foundation

// The font panel. It has no controls here: the shared panel is made on
// request but stays hidden, keeps the font it is told about, and gives fonts
// back unchanged.

nonisolated(unsafe) private var sharedPanel: NSFontPanel?

@objc @implementation
extension NSFontPanel {
    private var panelFont: NSFont?
    private var panelMultiple = false
    private var accessory: NSView?
    private var panelEnabled = true

    /// The shared panel, made the first time it is asked for.
    @objc(sharedFontPanel) class var shared: NSFontPanel {
        if let sharedPanel { return sharedPanel }
        let panel = NSFontPanel(contentRect: NSRect(x: 0, y: 0, width: 400, height: 300),
                                styleMask: [.titled, .closable, .resizable, .utilityWindow], backing: .buffered, defer: true)
        panel.title = "Fonts"
        sharedPanel = panel
        return panel
    }

    /// Whether the shared panel was made.
    @objc class var sharedFontPanelExists: Bool { sharedPanel != nil }

    /// Whether the panel works while a modal window runs.
    /// QUIRK: a font panel answers yes, both when new and after being told no; observed on macOS 27.0.1, pinned by ClassAdditionTests.
    @objc public override var worksWhenModal: Bool {
        get { true }
        set { super.worksWhenModal = newValue }
    }

    /// The accessory view.
    @objc var accessoryView: NSView? {
        get { accessory }
        set { accessory = newValue }
    }

    /// Keeps the font and whether the selection has several.
    @objc(setPanelFont:isMultiple:) func setPanelFont(_ fontObj: NSFont, isMultiple flag: Bool) {
        panelFont = fontObj
        panelMultiple = flag
    }

    /// The font as it is.
    @objc(panelConvertFont:) func convert(_ fontObj: NSFont) -> NSFont { fontObj }

    /// Whether the controls respond.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { panelEnabled }
        set { panelEnabled = newValue }
    }

    /// There are no families to read.
    @objc func reloadDefaultFontFamilies() {}

    /// Stays hidden: an empty panel would be no help.
    @objc(orderFront:) public override func orderFront(_ sender: Any?) {}
}
#endif
