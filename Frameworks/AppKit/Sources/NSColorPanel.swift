#if os(macOS)
import Foundation

// The shared color panel: it keeps a color and its settings, and sends its
// action to its target when the color is set. It is not drawn here.

/// The panel and the settings it is made with.
private enum ColorPanelShared {
    nonisolated(unsafe) static var panel: NSColorPanel?
    nonisolated(unsafe) static var mode = NSColorPanel.Mode.wheel
    nonisolated(unsafe) static var mask = NSColorPanel.Options(rawValue: 65535)
}

@objc @implementation
extension NSColorPanel {
    private var colorPanelColor = NSColor.white
    private var colorPanelContinuous = true
    private var colorPanelShowsAlpha = true
    private var colorPanelMode = NSColorPanel.Mode.wheel
    private var colorPanelExposure: CGFloat = 0
    private var colorPanelAccessory: NSView?
    private var colorPanelAction: Selector?
    private weak var colorPanelTarget: AnyObject?
    private var colorPanelLists: [NSColorList] = []

    /// Makes a color panel.
    @objc(initWithContentRect:styleMask:backing:defer:screen:)
    override init(contentRect: NSRect, styleMask style: NSWindow.StyleMask, backing backingStoreType: NSWindow.BackingStoreType, `defer` flag: Bool, screen: NSScreen?) {
        super.init(contentRect: contentRect, styleMask: style, backing: backingStoreType, defer: flag, screen: screen)
    }

    /// The color panel, made on first use: a titled, closable, resizable utility panel named "Colors" that floats.
    /// QUIRK: the shared panel is titled "Colors", has the style mask 27, is 266 by 441, floats, becomes key only if needed, works when modal, shows the wheel and transparency and is continuous; observed on macOS 27.0.1, pinned by ChoiceTests.
    @objc(sharedColorPanel) class var shared: NSColorPanel {
        if let panel = ColorPanelShared.panel { return panel }
        let panel = NSColorPanel(contentRect: NSRect(x: 0, y: 0, width: 266, height: 441), styleMask: NSWindow.StyleMask(rawValue: 27),
                                 backing: .buffered, defer: true, screen: nil)
        panel.title = "Colors"
        panel.isFloatingPanel = true
        panel.becomesKeyOnlyIfNeeded = true
        panel.worksWhenModal = true
        panel.colorPanelMode = ColorPanelShared.mode
        ColorPanelShared.panel = panel
        return panel
    }
    /// Whether the panel was made.
    @objc class var sharedColorPanelExists: Bool { ColorPanelShared.panel != nil }
    /// The pickers to offer.
    @objc(setPickerMask:) class func setPickerMask(_ mask: NSColorPanel.Options) { ColorPanelShared.mask = mask }
    /// The picker a new panel shows.
    @objc(setPickerMode:) class func setPickerMode(_ mode: NSColorPanel.Mode) { ColorPanelShared.mode = mode }
    /// Colors are not dragged here.
    @objc(dragColor:withEvent:fromView:) class func dragColor(_ color: NSColor, with event: NSEvent, from sourceView: NSView) -> Bool { false }

    /// The color; setting it sends the action to the target and tells observers.
    @objc var color: NSColor {
        get { colorPanelColor }
        set {
            colorPanelColor = newValue.copy() as? NSColor ?? newValue
            if let colorPanelAction { NSApplication.shared.sendAction(colorPanelAction, to: colorPanelTarget, from: self) }
            NotificationCenter.default.post(name: Notification.Name("NSColorPanelColorDidChangeNotification"), object: self)
        }
    }
    /// The color's opacity, or 1 when the panel does not show transparency.
    @objc var alpha: CGFloat { colorPanelShowsAlpha ? colorPanelColor.alphaComponent : 1 }
    /// Whether the panel offers transparency.
    @objc var showsAlpha: Bool {
        get { colorPanelShowsAlpha && !NSColor.ignoresAlpha }
        set { colorPanelShowsAlpha = newValue }
    }
    /// Whether the action goes out as the color changes.
    @objc(continuous) var isContinuous: Bool {
        @objc(isContinuous) get { colorPanelContinuous }
        set { colorPanelContinuous = newValue }
    }
    /// The picker shown.
    @objc var mode: NSColorPanel.Mode {
        get { colorPanelMode }
        set { colorPanelMode = newValue }
    }
    /// The extended range; 0 by default.
    @objc var maximumLinearExposure: CGFloat {
        get { colorPanelExposure }
        set { colorPanelExposure = newValue }
    }
    /// The accessory view.
    @objc var accessoryView: NSView? {
        get { colorPanelAccessory }
        set { colorPanelAccessory = newValue }
    }
    /// Sets the action.
    @objc(setAction:) func setAction(_ selector: Selector?) { colorPanelAction = selector }
    /// Sets the target.
    @objc(setTarget:) func setTarget(_ target: Any?) { colorPanelTarget = target as AnyObject? }
    /// Offers the list.
    @objc(attachColorList:) func attachColorList(_ colorList: NSColorList) {
        if !colorPanelLists.contains(where: { $0 === colorList }) { colorPanelLists.append(colorList) }
    }
    /// Stops offering the list.
    @objc(detachColorList:) func detachColorList(_ colorList: NSColorList) { colorPanelLists.removeAll { $0 === colorList } }
}
#endif
