#if os(macOS)
import AppKitPrivate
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
    private var buttonKind = NSButton.ButtonType.momentaryPushIn
    private var buttonAttributedTitle: NSAttributedString?
    private var buttonAttributedAlternateTitle: NSAttributedString?
    private var buttonDimsImage = false
    private var buttonSound: NSSound?
    private var buttonBackgroundColor: NSColor?
    private var buttonPeriodicDelay: Float = 0.4
    private var buttonPeriodicInterval: Float = 0.075
    private var buttonGradient = NSButton.GradientType.none
    private var buttonKeyFont: NSFont?
    /// Whether the mouse is inside a button that shows its border only then.
    private var buttonMouseInside = false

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
    /// QUIRK: a button cell made for an image has an empty title and shows the image only; observed on macOS 27.0.1 with NSButtonCell(imageCell:), pinned by CellTests.
    @objc(initImageCell:) override init(imageCell image: NSImage?) {
        super.init(imageCell: image)
        setUp()
        buttonTitle = ""
        buttonImagePosition = .imageOnly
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
        set {
            buttonTitle = newValue
            buttonAttributedTitle = nil
        }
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
        buttonKind = type
        buttonShowsStateBy = style.shows
        buttonHighlightsBy = style.highlights
        if type == .switch || type == .radio {
            isBordered = false
            buttonImagePosition = .imageLeading
            alignment = .natural
            showCheckImages()
        }
    }

    /// Makes an archived button whose pictures are named a check box, a
    /// radio button, or a triangle that follows its state.
    @nonobjc final func applyImageSource(_ name: String) {
        switch name {
        case "NSSwitch": buttonKind = .switch
        case "NSRadioButton": buttonKind = .radio
        default: return
        }
        buttonShowsStateBy = [.contentsCell]
        buttonHighlightsBy = [.contentsCell]
        showCheckImages()
    }

    /// A check box or radio button without an image of its own has pictures of it off and on.
    /// QUIRK: its image is 18 points square and there is an alternate image; observed on macOS 27.0 with checkboxWithTitle:, pinned by NibStateTests.
    @nonobjc private final func showCheckImages() {
        guard image == nil else { return }
        let kind = buttonKind
        func picture(_ state: NSControl.StateValue) -> NSImage {
            NSImage._appKitImage(size: NSSize(width: 18, height: 18), flipped: false) { rect in
                let cell = NSButtonCell()
                cell.setButtonType(kind)
                cell.imagePosition = .imageOnly
                cell.state = state
                cell.drawCheck(rect)
                return true
            }
        }
        image = picture(.off)
        buttonAlternateImage = picture(.on)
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
    /// Compares the titles without regard to case: the state, which is the cell's value, takes no part.
    /// QUIRK: a button cell compares only with another button cell and raises for any other cell, naming both classes; observed on macOS 27.0.1 with -[NSButtonCell compare:].
    @objc(compare:) public override func compare(_ otherCell: Any) -> ComparisonResult {
        guard let other = otherCell as? NSButtonCell else {
            let given = NSStringFromClass(Swift.type(of: otherCell as AnyObject)), own = NSStringFromClass(Swift.type(of: self))
            NSException(name: NSExceptionName("NSBadComparisonException"),
                        reason: "Attempt to compare instance of \(given) class to instance of \(own) class not allowed", userInfo: nil).raise()
            return .orderedSame
        }
        return title.caseInsensitiveCompare(other.title)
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
    /// The kind of button set last, as `NSButtonType` numbers it.
    @objc var _compatButtonType: Int { Int(buttonKind.rawValue) }
    // MARK: Titles and looks

    /// The attributed title, or the title in the cell's font, color and alignment.
    @objc var attributedTitle: NSAttributedString {
        get { buttonAttributedTitle ?? NSAttributedString(string: buttonTitle, attributes: textAttributes(color: NSColor.controlTextColor)) }
        set {
            buttonTitle = newValue.string
            buttonAttributedTitle = newValue.copy() as? NSAttributedString
        }
    }
    /// The attributed alternate title.
    @objc var attributedAlternateTitle: NSAttributedString {
        get { buttonAttributedAlternateTitle ?? NSAttributedString(string: buttonAlternateTitle, attributes: textAttributes(color: NSColor.controlTextColor)) }
        set {
            buttonAlternateTitle = newValue.string
            buttonAttributedAlternateTitle = newValue.copy() as? NSAttributedString
        }
    }
    /// Opaque only when a bordered button has a background color.
    @objc(opaque) public override var isOpaque: Bool {
        @objc(isOpaque) get { isBordered && !buttonTransparent && buttonBackgroundColor != nil }
    }
    /// Whether the image dims while disabled.
    @objc var imageDimsWhenDisabled: Bool {
        get { buttonDimsImage }
        set { buttonDimsImage = newValue }
    }
    /// The sound.
    @objc var sound: NSSound? {
        get { buttonSound }
        set { buttonSound = newValue }
    }
    /// The background color.
    @objc var backgroundColor: NSColor? {
        get { buttonBackgroundColor }
        set { buttonBackgroundColor = newValue?.copy() as? NSColor }
    }
    /// The gradient type.
    @objc var gradientType: NSButton.GradientType {
        get { buttonGradient }
        set { buttonGradient = newValue }
    }
    /// The key equivalent's font; the system font until one is set.
    /// QUIRK: a new button cell's key equivalent font is the 13 point system font; observed on macOS 27.0.1, pinned by ControlTests.
    @objc var keyEquivalentFont: NSFont? {
        get { buttonKeyFont ?? NSFont.systemFont(ofSize: 13) }
        set { buttonKeyFont = newValue }
    }
    /// Sets the key equivalent's font by name.
    @objc(setKeyEquivalentFont:size:) func setKeyEquivalentFont(_ fontName: String, size fontSize: CGFloat) {
        buttonKeyFont = NSFont.font(withName: fontName, size: fontSize)
    }

    /// Sets the repeat timing.
    @objc(setPeriodicDelay:interval:) func setPeriodicDelay(_ delay: Float, interval: Float) {
        buttonPeriodicDelay = delay
        buttonPeriodicInterval = interval
    }
    /// QUIRK: a button cell repeats after 0.4 seconds every 0.075 seconds until told otherwise; observed on macOS 27.0.1 with NSButtonCell.getPeriodicDelay(_:interval:), pinned by ControlTests.
    @objc(getPeriodicDelay:interval:) public override func getPeriodicDelay(_ delay: UnsafeMutablePointer<Float>, interval: UnsafeMutablePointer<Float>) {
        delay.pointee = buttonPeriodicDelay
        interval.pointee = buttonPeriodicInterval
    }

    /// Clicks the button through its control, or highlights the cell and sends the action itself.
    @objc(performClick:) public override func performClick(_ sender: Any?) { super.performClick(sender) }

    /// The mouse came in.
    @objc(mouseEntered:) func mouseEntered(with event: NSEvent) {
        buttonMouseInside = true
        controlView?.needsDisplay = true
    }
    /// The mouse went out.
    @objc(mouseExited:) func mouseExited(with event: NSEvent) {
        buttonMouseInside = false
        controlView?.needsDisplay = true
    }

    /// The masks for the style attributes, the image position for the image ones, and the cell's own for the rest.
    /// QUIRK: a button cell answers 0 for the bordered attribute (10) whether or not it has a border; observed on macOS 27.0.1, pinned by ControlTests.
    @objc(cellAttribute:) public override func cellAttribute(_ parameter: NSCell.Attribute) -> Int {
        if parameter.rawValue == 10 { return 0 }
        return ButtonAttributes.value(parameter.rawValue, highlights: buttonHighlightsBy.rawValue, shows: buttonShowsStateBy.rawValue,
                                      imagePosition: buttonImagePosition.rawValue) ?? super.cellAttribute(parameter)
    }

    // MARK: Geometry

    /// Whether the cell draws as a check box or radio button.
    @nonobjc private final var isCheckLike: Bool { buttonKind == .switch || buttonKind == .radio }

    /// The width of the title in the cell's font.
    @nonobjc private final var titleWidth: CGFloat { attributedTitle.size().width }

    /// The layout of the cell.
    @nonobjc private final var layout: ButtonLayout {
        ButtonLayout(imagePosition: buttonImagePosition.rawValue, bordered: isBordered, checkLike: isCheckLike, bezelStyle: buttonBezelStyle.rawValue)
    }

    /// The size of the title, image and bezel.
    @objc public override var cellSize: NSSize {
        return layout.cellSize(titleWidth: Double(titleWidth), lineHeight: Double(lineHeight), image: image.map { LayoutSize($0.size) }, hasTitle: !buttonTitle.isEmpty).size
    }

    /// A button's size does not wrap to the bounds.
    /// QUIRK: cellSizeForBounds: of a push button keeps its height but takes the bounds' width; observed on macOS 27.0.1 with NSButtonCell, pinned by ControlTests.
    @objc(cellSizeForBounds:) public override func cellSize(forBounds rect: NSRect) -> NSSize {
        let size = cellSize
        return isCheckLike || !isBordered ? size : NSSize(width: rect.width, height: size.height)
    }

    /// The box of a check box, the image elsewhere, or nothing without an image.
    @objc(imageRectForBounds:) public override func imageRect(forBounds rect: NSRect) -> NSRect {
        if isCheckLike { return ButtonLayout.checkBox(in: LayoutRect(rect)).rect }
        guard let image else { return .zero }
        return CellLayout.imageRect(for: LayoutSize(image.size), in: LayoutRect(drawingRect(forBounds: rect))).rect
    }

    /// The bezel's inside: 12 in from each side and at most 24 high, centered.
    /// QUIRK: drawingRectForBounds: of a push button in 100 by 32 is (12, 4, 76, 24); observed on macOS 27.0.1, pinned by ControlTests.
    @objc(drawingRectForBounds:) public override func drawingRect(forBounds rect: NSRect) -> NSRect {
        guard isBordered && !isCheckLike else { return rect }
        let height = min(rect.height, 24)
        return NSRect(x: rect.minX + 12, y: rect.minY + (rect.height - height) / 2, width: max(0, rect.width - 24), height: height)
    }

    /// The title at its size, centered on the bounds, or after the box of a check box.
    @objc(titleRectForBounds:) public override func titleRect(forBounds rect: NSRect) -> NSRect {
        if isCheckLike { return ButtonLayout.checkTitle(in: LayoutRect(rect), titleWidth: Double(titleWidth), lineHeight: Double(lineHeight)).rect }
        let width = min((titleWidth * 2).rounded(.up) / 2, rect.width)
        return NSRect(x: (rect.midX - width / 2).rounded(), y: rect.minY + ((rect.height - lineHeight) / 2).rounded(.down), width: width, height: lineHeight)
    }

    // MARK: Drawing

    /// Nothing when transparent; a check box or radio button; or the bezel and then the title and image.
    @objc(drawWithFrame:inView:) public override func draw(withFrame cellFrame: NSRect, in controlView: NSView) {
        guard !buttonTransparent else { return }
        if isCheckLike {
            drawCheck(cellFrame)
            return
        }
        if isBordered && (!buttonBorderOnlyInside || buttonMouseInside) {
            drawBezel(withFrame: cellFrame, in: controlView)
        } else if let buttonBackgroundColor {
            buttonBackgroundColor.setFill()
            NSRectFill(cellFrame)
        }
        drawInterior(withFrame: cellFrame, in: controlView)
    }

    /// The title and image, as the state and image position put them.
    @objc(drawInteriorWithFrame:inView:) public override func drawInterior(withFrame cellFrame: NSRect, in controlView: NSView) {
        guard !buttonTransparent else { return }
        let frame = drawingRect(forBounds: cellFrame)
        let on = !buttonShowsStateBy.isEmpty && state != .off
        let picture = on ? (buttonAlternateImage ?? image) : image
        let title = on && !buttonAlternateTitle.isEmpty ? attributedAlternateTitle : attributedTitle
        if buttonImagePosition == .imageOnly || (title.length == 0 && picture != nil) {
            if let picture { drawImage(picture, withFrame: frame, in: controlView) }
            return
        }
        var textFrame = frame
        if let picture, [.imageLeft, .imageRight, .imageLeading, .imageTrailing].contains(buttonImagePosition) {
            let size = NSSize(width: min(picture.size.width, frame.height), height: min(picture.size.height, frame.height))
            let width = title.size().width
            let start = frame.midX - (size.width + 2 + width) / 2
            let leading = buttonImagePosition == .imageLeft || buttonImagePosition == .imageLeading
            drawImage(picture, withFrame: NSRect(x: leading ? start : start + width + 2, y: frame.midY - size.height / 2, width: size.width, height: size.height), in: controlView)
            textFrame = NSRect(x: leading ? start + size.width + 2 : start, y: frame.minY, width: width + 1, height: frame.height)
        } else if let picture, buttonImagePosition != .noImage {
            drawImage(picture, withFrame: frame, in: controlView)
        }
        let colored = NSMutableAttributedString(attributedString: title)
        let light = isBordered && (buttonKeyEquivalent == "\r" || on) && isEnabled && !isHighlighted
        colored.addAttribute(.foregroundColor, value: light ? NSColor.white : displayColor(nil), range: NSRange(location: 0, length: colored.length))
        _ = drawTitle(colored, withFrame: textFrame, in: controlView)
    }

    /// A rounded bezel: white with a gray edge, darker while pressed, and the accent color for a default or on button.
    @objc(drawBezelWithFrame:inView:) func drawBezel(withFrame frame: NSRect, in controlView: NSView) {
        let height = min(frame.height, 22)
        var bezel = NSRect(x: frame.minX + 1, y: frame.midY - height / 2 + 0.5, width: frame.width - 2, height: height - 1)
        let on = !buttonShowsStateBy.isEmpty && state != .off
        let accent = isEnabled && (buttonKeyEquivalent == "\r" || on)
        let fill: NSColor
        if isHighlighted {
            fill = NSColor(white: 0.82, alpha: 1)
        } else if let buttonBezelColor {
            fill = buttonBezelColor
        } else if accent {
            fill = NSColor.controlAccentColor
        } else {
            fill = NSColor.white
        }
        let radius: CGFloat
        switch buttonBezelStyle {
        case .circular:
            let side = min(bezel.width, bezel.height)
            bezel = NSRect(x: bezel.midX - side / 2, y: bezel.midY - side / 2, width: side, height: side)
            radius = side / 2
        case .shadowlessSquare, .regularSquare, .smallSquare: radius = 0
        default: radius = 5
        }
        let path = NSBezierPath(roundedRect: bezel, xRadius: radius, yRadius: radius)
        NSGraphicsContext.saveGraphicsState()
        fill.setFill()
        path.fill()
        NSColor(white: 0, alpha: 0.2).setStroke()
        path.lineWidth = 0.5
        path.stroke()
        NSGraphicsContext.restoreGraphicsState()
    }

    /// The image fitted into the frame, dimmed while disabled.
    @objc(drawImage:withFrame:inView:) func drawImage(_ image: NSImage, withFrame frame: NSRect, in controlView: NSView) {
        let rect = CellLayout.scaledRect(for: LayoutSize(image.size), in: LayoutRect(frame), scaling: buttonImageScaling.rawValue).rect
        guard rect.width > 0, rect.height > 0 else { return }
        image.draw(in: rect, from: .zero, operation: .sourceOver, fraction: isEnabled || !buttonDimsImage ? 1 : 0.5, respectFlipped: true, hints: nil)
    }

    /// The title on one line, centered in the frame.
    @objc(drawTitle:withFrame:inView:) func drawTitle(_ title: NSAttributedString, withFrame frame: NSRect, in controlView: NSView) -> NSRect {
        let size = title.size()
        let width = min(size.width, frame.width)
        let rect = NSRect(x: frame.midX - width / 2, y: frame.minY + ((frame.height - size.height) / 2).rounded(.down), width: width, height: size.height)
        title.draw(with: rect, options: [.truncatesLastVisibleLine])
        return rect
    }

    /// A check box or radio button, and the title after it.
    @nonobjc private final func drawCheck(_ frame: NSRect) {
        let box = ButtonLayout.checkBox(in: LayoutRect(frame)).rect.insetBy(dx: 1, dy: 1)
        let on = state != .off
        let radio = buttonKind == .radio
        let path = radio ? NSBezierPath(ovalIn: box.insetBy(dx: 0.5, dy: 0.5)) : NSBezierPath(roundedRect: box.insetBy(dx: 0.5, dy: 0.5), xRadius: 3, yRadius: 3)
        NSGraphicsContext.saveGraphicsState()
        (on ? (isEnabled ? NSColor.controlAccentColor : NSColor(white: 0.75, alpha: 1)) : NSColor.controlColor).setFill()
        path.fill()
        NSColor(white: 0, alpha: on ? 0 : 0.3).setStroke()
        path.lineWidth = 0.8
        path.stroke()
        if on {
            NSColor.white.set()
            if radio {
                NSBezierPath(ovalIn: NSRect(x: box.midX - 3, y: box.midY - 3, width: 6, height: 6)).fill()
            } else {
                let flipped = NSGraphicsContext.current?.isFlipped ?? false
                func y(_ dy: CGFloat) -> CGFloat { box.midY + (flipped ? dy : -dy) }
                let mark = NSBezierPath()
                if state == .mixed {
                    mark.move(to: NSPoint(x: box.minX + 3.5, y: box.midY))
                    mark.line(to: NSPoint(x: box.maxX - 3.5, y: box.midY))
                } else {
                    mark.move(to: NSPoint(x: box.minX + 3.5, y: y(0)))
                    mark.line(to: NSPoint(x: box.minX + 6, y: y(3)))
                    mark.line(to: NSPoint(x: box.maxX - 3, y: y(-3.5)))
                }
                mark.lineWidth = 1.8
                mark.stroke()
            }
        }
        NSGraphicsContext.restoreGraphicsState()
        guard buttonImagePosition != .imageOnly else { return }
        let title = NSMutableAttributedString(attributedString: attributedTitle)
        title.addAttribute(.foregroundColor, value: displayColor(nil), range: NSRange(location: 0, length: title.length))
        title.draw(with: NSRect(x: frame.minX + 22, y: frame.midY - lineHeight / 2, width: max(0, frame.maxX - frame.minX - 22), height: lineHeight),
                   options: [.truncatesLastVisibleLine])
    }

    /// Makes a button cell from an archive: the cell, then its title, type, bezel, key equivalent and images.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init(coder: coder)
        applyArchivedButtonState(coder)
    }

    /// Another button cell with the same values: the cell's, then the button's own.
    /// QUIRK: a copy keeps the title, alternate title, key equivalent, bezel, image settings, state, tag and repeat timing; observed on macOS 27.0.1 with copy(), pinned by CellTests.
    @objc(copyWithZone:) public override func copy(with zone: NSZone?) -> Any {
        let copy = super.copy(with: zone)
        (copy as? NSButtonCell)?.copyButtonValues(from: self)
        return copy
    }

    /// Takes the button values of another button cell; the mouse tracking state is not copied.
    @nonobjc private final func copyButtonValues(from other: NSButtonCell) {
        buttonTitle = other.buttonTitle; buttonAlternateTitle = other.buttonAlternateTitle; buttonAlternateImage = other.buttonAlternateImage
        buttonImagePosition = other.buttonImagePosition; buttonImageScaling = other.buttonImageScaling
        buttonKeyEquivalent = other.buttonKeyEquivalent; buttonKeyMask = other.buttonKeyMask; buttonBezelStyle = other.buttonBezelStyle
        buttonTransparent = other.buttonTransparent; buttonBezelColor = other.buttonBezelColor; buttonBorderOnlyInside = other.buttonBorderOnlyInside
        buttonShowsStateBy = other.buttonShowsStateBy; buttonHighlightsBy = other.buttonHighlightsBy; buttonKind = other.buttonKind
        buttonAttributedTitle = other.buttonAttributedTitle; buttonAttributedAlternateTitle = other.buttonAttributedAlternateTitle
        buttonDimsImage = other.buttonDimsImage; buttonSound = other.buttonSound; buttonBackgroundColor = other.buttonBackgroundColor
        buttonPeriodicDelay = other.buttonPeriodicDelay; buttonPeriodicInterval = other.buttonPeriodicInterval
        buttonGradient = other.buttonGradient; buttonKeyFont = other.buttonKeyFont
    }

    /// Archives the button cell: its cell, with the title as its contents, and its alternate title.
    @objc(encodeWithCoder:) open override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeArchivedButtonState(coder)
    }
}
#endif
