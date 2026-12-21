#if os(macOS)
import Foundation

// A button cell: its value is its state, its text is a separate title.

/// What changes with the state and what lights while pressed for each button type, as the system's cells report it.
private let buttonStyles: [NSButton.ButtonType: (shows: NSCell.StyleMask, highlights: NSCell.StyleMask)] = [
    .momentaryLight: ([], [.changeGrayCell, .changeBackgroundCell]),
    .pushOnPushOff: ([.changeGrayCell, .changeBackgroundCell], [.pushInCell, .changeGrayCell, .changeBackgroundCell]),
    .toggle: ([.contentsCell], [.contentsCell, .pushInCell]),
    .switch: ([.contentsCell], [.contentsCell]),
    .radio: ([.contentsCell], [.contentsCell]),
    .momentaryChange: ([], [.contentsCell]),
    .onOff: ([.changeGrayCell, .changeBackgroundCell], [.changeGrayCell, .changeBackgroundCell]),
    .momentaryPushIn: ([], [.pushInCell, .changeGrayCell, .changeBackgroundCell]),
    .accelerator: ([], [.changeGrayCell, .changeBackgroundCell]),
    .multiLevelAccelerator: ([], [.changeGrayCell, .changeBackgroundCell]),
]

/// The integer at the start of text, as a number reads it, or nil if there is none.
private func leadingInteger(_ text: String) -> Int? {
    let scanner = Scanner(string: text)
    scanner.charactersToBeSkipped = .whitespacesAndNewlines
    var value = 0
    return scanner.scanInt(&value) ? value : nil
}

@objc @implementation
extension NSButtonCell {
    private var buttonTitle = "Button"
    private var buttonAlternateTitle = ""
    private var buttonAlternateImage: NSImage?
    private var buttonImagePosition = NSControl.ImagePosition.noImage
    private var buttonImageScaling = NSImageScaling.scaleNone
    private var buttonKeyEquivalent = ""
    private var buttonKeyMask = NSEvent.ModifierFlags()
    private var buttonBezelStyle = NSButton.BezelStyle.automatic
    private var buttonTransparent = false
    private var buttonBezelColor: NSColor?
    private var buttonBorderOnlyInside = false
    private var buttonShowsStateBy = NSCell.StyleMask()
    private var buttonHighlightsBy = NSCell.StyleMask([.pushInCell, .changeGrayCell, .changeBackgroundCell])

    /// Makes a push button cell titled "Button".
    @objc override init() {
        super.init(textCell: "Button")
        setUp()
    }

    /// Makes a push button cell with the title.
    @objc(initTextCell:) override init(textCell string: String) {
        super.init(textCell: string)
        setUp()
        buttonTitle = string
    }

    /// Makes a push button cell for the image.
    @objc(initImageCell:) override init(imageCell image: NSImage?) {
        super.init(imageCell: image)
        setUp()
    }

    /// What every new button cell has: a border, a centered title and the push-in button type.
    private func setUp() {
        tag = 0
        isBordered = true
        alignment = .center
        font = NSFont.systemFont(ofSize: 13)
    }

    /// The title.
    @objc public override var title: String {
        get { buttonTitle }
        set { buttonTitle = newValue }
    }
    /// The title for the on state.
    @objc var alternateTitle: String {
        get { buttonAlternateTitle }
        set { buttonAlternateTitle = newValue }
    }
    /// The image for the on state.
    @objc var alternateImage: NSImage? {
        get { buttonAlternateImage }
        set { buttonAlternateImage = newValue }
    }
    /// Where the image sits.
    @objc var imagePosition: NSControl.ImagePosition {
        get { buttonImagePosition }
        set { buttonImagePosition = newValue }
    }
    /// How the image is scaled.
    @objc var imageScaling: NSImageScaling {
        get { buttonImageScaling }
        set { buttonImageScaling = newValue }
    }
    /// The key equivalent.
    @objc public override var keyEquivalent: String {
        get { buttonKeyEquivalent }
        set { buttonKeyEquivalent = newValue }
    }
    /// The modifier mask of the key equivalent.
    @objc var keyEquivalentModifierMask: NSEvent.ModifierFlags {
        get { buttonKeyMask }
        set { buttonKeyMask = newValue }
    }
    /// The bezel style.
    @objc var bezelStyle: NSButton.BezelStyle {
        get { buttonBezelStyle }
        set { buttonBezelStyle = newValue }
    }
    /// Whether nothing is drawn.
    @objc(transparent) var isTransparent: Bool {
        @objc(isTransparent) get { buttonTransparent }
        set { buttonTransparent = newValue }
    }
    /// The bezel color.
    @objc var bezelColor: NSColor? {
        get { buttonBezelColor }
        set { buttonBezelColor = newValue }
    }
    /// Whether the border shows only under the pointer.
    @objc var showsBorderOnlyWhileMouseInside: Bool {
        get { buttonBorderOnlyInside }
        set { buttonBorderOnlyInside = newValue }
    }
    /// What changes with the state.
    @objc var showsStateBy: NSCell.StyleMask {
        get { buttonShowsStateBy }
        set { buttonShowsStateBy = newValue }
    }
    /// What changes while pressed.
    @objc var highlightsBy: NSCell.StyleMask {
        get { buttonHighlightsBy }
        set { buttonHighlightsBy = newValue }
    }

    /// Sets the masks the type stands for. A check box or radio button also loses its border, puts its image before its title and aligns by the reading direction.
    /// QUIRK: the masks for each type, and the plain look of a switch or radio button, are what the system's NSButton shows after setButtonType: (read back through showsStateBy, highlightsBy, isBordered, imagePosition and alignment on macOS 27.0.1); pinned by ControlTests.
    @objc(setButtonType:) func setButtonType(_ type: NSButton.ButtonType) {
        guard let style = buttonStyles[type] else { return }
        buttonShowsStateBy = style.shows
        buttonHighlightsBy = style.highlights
        if type == .switch || type == .radio {
            isBordered = false
            buttonImagePosition = .imageLeading
            alignment = .natural
        }
    }

    // MARK: The value is the state

    /// The state as a number.
    @objc public override var objectValue: Any? {
        get { NSNumber(value: state.rawValue) }
        set {
            switch newValue {
            case let number as NSNumber: state = NSControl.StateValue(rawValue: number.intValue) ?? .off
            case let text as String: state = NSControl.StateValue(rawValue: (text as NSString).integerValue) ?? .off
            default: state = .off
            }
        }
    }
    /// The state as text. Text without a number in front is ignored.
    /// QUIRK: setting a string with no leading number changes nothing, while setting a non-number object value reads as 0; observed on macOS 27.0.1 with NSButton, pinned by ControlTests.
    @objc public override var stringValue: String {
        get { String(state.rawValue) }
        set { if let number = leadingInteger(newValue) { state = NSControl.StateValue(rawValue: number) ?? .off } }
    }
    /// The state as an int.
    @objc public override var intValue: Int32 {
        get { Int32(state.rawValue) }
        set { state = NSControl.StateValue(rawValue: Int(newValue)) ?? .off }
    }
    /// The state as an integer.
    @objc public override var integerValue: Int {
        get { state.rawValue }
        set { state = NSControl.StateValue(rawValue: newValue) ?? .off }
    }
    /// The state as a float.
    @objc public override var floatValue: Float {
        get { Float(state.rawValue) }
        set { state = NSControl.StateValue(rawValue: Int(newValue)) ?? .off }
    }
    /// The state as a double.
    @objc public override var doubleValue: Double {
        get { Double(state.rawValue) }
        set { state = NSControl.StateValue(rawValue: Int(newValue)) ?? .off }
    }

    /// Yes: buttons are followed with the mouse.
    @objc public override var _compatTracksMouse: Bool { true }

    /// Makes a button cell from an archive: the cell, then its title, type, bezel, key equivalent and images.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init(coder: coder)
        applyArchivedButtonState(coder)
    }
}
#endif
