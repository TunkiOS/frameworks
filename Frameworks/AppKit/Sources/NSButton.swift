#if os(macOS)
import Foundation

// A button: a control whose cell is a button cell. Its value is its state.
// Clicking it, with the mouse, performClick: or its key equivalent, moves its
// state on and sends the action.

/// The modifier keys a key equivalent tells apart; the others (shift, caps lock, the numeric pad and the function key) are ignored.
private let significantModifiers: NSEvent.ModifierFlags = [.control, .option, .command]

@objc @implementation
extension NSButton {
    private var buttonKind = NSButton.ButtonType.momentaryPushIn
    private var buttonDestructive = false
    private var buttonSpringLoaded = false
    private var buttonAcceleratorLevels = 1
    private var buttonContentTint: NSColor?
    private var buttonProminence = NSTintProminence.automatic
    private var buttonImageHugs = false
    private var buttonSymbolConfiguration: NSImage.SymbolConfiguration?
    private var buttonCompression: [NSUserInterfaceCompressionOptions] = []
    private var buttonBorderShape = NSControl.BorderShape.automatic

    /// Makes a push button with the frame, titled "Button".
    @objc(initWithFrame:) override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setUpButton()
    }

    /// Makes a push button with an empty frame.
    @objc override init() {
        super.init()
        setUpButton()
    }

    /// What a new button's cell is given: a title that truncates at its tail, and the tag -1 of a view.
    /// QUIRK: a new NSButton has the tag -1 (a plain control's is 0) and a cell that truncates its title at the tail and does not wrap; observed on macOS 27.0.1, pinned by ControlTests.
    private func setUpButton() {
        tag = -1
        buttonCell?.lineBreakMode = .byTruncatingTail
        buttonCell?.wraps = false
    }

    private var buttonCell: NSButtonCell? { cell as? NSButtonCell }

    /// A button reacts to the click that also brings its window forward; a plain control does not.
    @objc(acceptsFirstMouse:) public override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    /// A button is laid out from the top.
    @objc(flipped) public override var isFlipped: Bool { @objc(isFlipped) get { true } }

    // MARK: Factories
    // The system's Swift overlay shows these as initializers; here they are plain class methods, as the compiler does not yet generate a class method for an implemented initializer.

    /// A push button with a title.
    @objc(buttonWithTitle:target:action:) class func button(title: String, target: Any?, action: Selector?) -> NSButton {
        let button = NSButton(frame: .zero)
        button.configure(title: title, image: nil, target: target, action: action)
        return button
    }

    /// A button with an image and no title. The image shows alone.
    @objc(buttonWithImage:target:action:) class func button(image: NSImage, target: Any?, action: Selector?) -> NSButton {
        let button = NSButton(frame: .zero)
        button.configure(title: "", image: image, target: target, action: action)
        button.imagePosition = .imageOnly
        return button
    }

    /// A button with a title and an image, the image first.
    @objc(buttonWithTitle:image:target:action:) class func button(title: String, image: NSImage, target: Any?, action: Selector?) -> NSButton {
        let button = NSButton(frame: .zero)
        button.configure(title: title, image: image, target: target, action: action)
        button.imagePosition = .imageLeading
        return button
    }

    /// A check box.
    /// QUIRK: factory buttons scale an image down to fit (not none, as a plain NSButton does), and check boxes and radio buttons have the regular square bezel; observed on macOS 27.0.1, pinned by ControlTests.
    @objc(checkboxWithTitle:target:action:) class func checkbox(title: String, target: Any?, action: Selector?) -> NSButton {
        let button = NSButton(frame: .zero)
        button.configure(title: title, image: nil, target: target, action: action)
        button.setButtonType(.switch)
        button.bezelStyle = .regularSquare
        return button
    }

    /// A radio button.
    @objc(radioButtonWithTitle:target:action:) class func radioButton(title: String, target: Any?, action: Selector?) -> NSButton {
        let button = NSButton(frame: .zero)
        button.configure(title: title, image: nil, target: target, action: action)
        button.setButtonType(.radio)
        button.bezelStyle = .regularSquare
        return button
    }

    @nonobjc private final func configure(title: String, image: NSImage?, target: Any?, action: Selector?) {
        buttonCell?.title = title
        buttonCell?.image = image
        buttonCell?.imageScaling = .scaleProportionallyDown
        self.target = target as AnyObject?
        self.action = action
    }

    // MARK: Look and content

    /// The title. A button that shows only an image shows the title over it once it has one.
    /// QUIRK: giving a button that shows its image alone a title makes the image overlap the title; observed on macOS 27.0.1, pinned by ControlTests.
    @objc var title: String {
        get { buttonCell?.title ?? "" }
        set {
            buttonCell?.title = newValue
            if imagePosition == .imageOnly && !newValue.isEmpty { imagePosition = .imageOverlaps }
            needsDisplay = true
        }
    }
    /// The title of the on state.
    @objc var alternateTitle: String {
        get { buttonCell?.alternateTitle ?? "" }
        set { buttonCell?.alternateTitle = newValue }
    }
    /// The image. A button that shows no image starts showing one that is given to it, alone.
    /// QUIRK: giving a button with no image position an image makes the position image only, even with a title; observed on macOS 27.0.1, pinned by ControlTests.
    @objc var image: NSImage? {
        get { buttonCell?.image }
        set {
            buttonCell?.image = newValue
            if newValue != nil && imagePosition == .noImage { imagePosition = .imageOnly }
            needsDisplay = true
        }
    }
    /// The image of the on state.
    @objc var alternateImage: NSImage? {
        get { buttonCell?.alternateImage }
        set { buttonCell?.alternateImage = newValue }
    }
    /// The image position.
    @objc var imagePosition: NSControl.ImagePosition {
        get { buttonCell?.imagePosition ?? .noImage }
        set { buttonCell?.imagePosition = newValue }
    }
    /// The image scaling.
    @objc var imageScaling: NSImageScaling {
        get { buttonCell?.imageScaling ?? .scaleNone }
        set { buttonCell?.imageScaling = newValue }
    }
    /// The state.
    @objc var state: NSControl.StateValue {
        get { buttonCell?.state ?? .off }
        set {
            buttonCell?.state = newValue
            needsDisplay = true
        }
    }
    /// Whether the mixed state is allowed.
    @objc var allowsMixedState: Bool {
        get { buttonCell?.allowsMixedState ?? false }
        set { buttonCell?.allowsMixedState = newValue }
    }
    /// Moves to the next state.
    @objc func setNextState() {
        buttonCell?.setNextState()
        needsDisplay = true
    }
    /// The key equivalent.
    @objc var keyEquivalent: String {
        get { buttonCell?.keyEquivalent ?? "" }
        set { buttonCell?.keyEquivalent = newValue }
    }
    /// The modifier mask of the key equivalent.
    @objc var keyEquivalentModifierMask: NSEvent.ModifierFlags {
        get { buttonCell?.keyEquivalentModifierMask ?? [] }
        set { buttonCell?.keyEquivalentModifierMask = newValue }
    }
    /// The bezel style.
    @objc var bezelStyle: NSButton.BezelStyle {
        get { buttonCell?.bezelStyle ?? .automatic }
        set { buttonCell?.bezelStyle = newValue }
    }
    /// Whether the button has a border.
    @objc(bordered) var isBordered: Bool {
        @objc(isBordered) get { buttonCell?.isBordered ?? false }
        set {
            buttonCell?.isBordered = newValue
            needsDisplay = true
        }
    }
    /// Whether the button draws nothing.
    @objc(transparent) var isTransparent: Bool {
        @objc(isTransparent) get { buttonCell?.isTransparent ?? false }
        set { buttonCell?.isTransparent = newValue }
    }
    /// The bezel color.
    @objc var bezelColor: NSColor? {
        get { buttonCell?.bezelColor }
        set { buttonCell?.bezelColor = newValue }
    }
    /// Whether the border shows only under the pointer.
    @objc var showsBorderOnlyWhileMouseInside: Bool {
        get { buttonCell?.showsBorderOnlyWhileMouseInside ?? false }
        set { buttonCell?.showsBorderOnlyWhileMouseInside = newValue }
    }

    /// Sets the type, which decides what a click does to a radio button and what the cell shows.
    @objc(setButtonType:) func setButtonType(_ type: NSButton.ButtonType) {
        buttonKind = type
        buttonCell?.setButtonType(type)
        needsDisplay = true
    }

    /// Shows the button pressed or not.
    @objc(highlight:) func highlight(_ flag: Bool) { isHighlighted = flag }

    // MARK: Clicking

    /// Clicks the button: its state moves on first, then the action goes out while the button shows pressed.
    /// A radio button only turns on, and turns off the radio buttons that share its superview and action. A disabled button does nothing.
    /// QUIRK: every button type moves its state on when clicked, the momentary ones too (a momentary light goes on, off, on), and a button with no target or action still changes state; observed on macOS 27.0.1, pinned by ControlTests.
    /// QUIRK: the control events go out as tracking began, value changed, the primary action, then tracking ended inside; observed on macOS 27.0.1, pinned by ControlFillTests.
    @objc(performClick:) public override func performClick(_ sender: Any?) {
        guard isEnabled, let cell = buttonCell else { return }
        sendActions(for: .trackingBegan)
        defer { sendActions(for: .trackingEndedInside) }
        if buttonKind == .radio {
            cell.state = .on
            for sibling in superview?.subviews ?? [] where sibling !== self {
                if let other = sibling as? NSButton, other.buttonKind == .radio, other.action == action { other.state = .off }
            }
        } else {
            cell.setNextState()
        }
        sendActions(for: .valueChanged)
        needsDisplay = true
        isHighlighted = true
        _ = sound?.play()
        _ = sendAction(action, to: target)
        isHighlighted = false
    }

    /// Presses the button when the event is its key equivalent: the key matches, control, option and command are held exactly as the mask says, and the button is enabled and shown.
    /// QUIRK: shift, caps lock, the numeric pad and function keys are ignored in the comparison, even a shift the mask names; observed on macOS 27.0.1 by sending key events to NSButton, pinned by ControlTests.
    @objc(performKeyEquivalent:) public override func performKeyEquivalent(with event: NSEvent) -> Bool {
        guard isEnabled, !isHidden, !keyEquivalent.isEmpty, event.type == .keyDown,
              event.charactersIgnoringModifiers == keyEquivalent,
              event.modifierFlags.intersection(significantModifiers) == keyEquivalentModifierMask.intersection(significantModifiers) else { return false }
        performClick(nil)
        return true
    }

    // MARK: Further settings

    /// The title with its attributes, through the cell.
    @objc var attributedTitle: NSAttributedString {
        get { buttonCell?.attributedTitle ?? NSAttributedString() }
        set { buttonCell?.attributedTitle = newValue; needsDisplay = true; invalidateIntrinsicContentSize() }
    }
    /// The on state's title with its attributes, through the cell.
    @objc var attributedAlternateTitle: NSAttributedString {
        get { buttonCell?.attributedAlternateTitle ?? NSAttributedString() }
        set { buttonCell?.attributedAlternateTitle = newValue; needsDisplay = true }
    }
    /// Whether the action destroys something.
    @objc var hasDestructiveAction: Bool {
        get { buttonDestructive }
        set { buttonDestructive = newValue }
    }
    /// The sound of a click, through the cell.
    @objc var sound: NSSound? {
        get { buttonCell?.sound }
        set { buttonCell?.sound = newValue }
    }
    /// Whether a resting drag clicks the button.
    @objc(springLoaded) var isSpringLoaded: Bool {
        @objc(isSpringLoaded) get { buttonSpringLoaded }
        set { buttonSpringLoaded = newValue }
    }
    /// The pressure levels of an accelerator button.
    /// QUIRK: only a multi-level accelerator button takes another number, and a number outside 1 to 5 is refused with a logged warning; the old number stays; observed on macOS 27.0.1, pinned by ControlFillTests.
    @objc var maxAcceleratorLevel: Int {
        get { buttonAcceleratorLevels }
        set {
            guard buttonKind == .multiLevelAccelerator else { return }
            guard (1...5).contains(newValue) else {
                NSLog("Warning: NSButton's maxAcceleratorLevel may range from 1 to 5.  %ld is not a valid value.", newValue)
                return
            }
            buttonAcceleratorLevels = newValue
        }
    }
    /// Sets the repeat timing, through the cell.
    @objc(setPeriodicDelay:interval:) func setPeriodicDelay(_ delay: Float, interval: Float) {
        buttonCell?.setPeriodicDelay(delay, interval: interval)
    }
    /// The repeat timing, through the cell.
    @objc(getPeriodicDelay:interval:) func getPeriodicDelay(_ delay: UnsafeMutablePointer<Float>, interval: UnsafeMutablePointer<Float>) {
        if let buttonCell { buttonCell.getPeriodicDelay(delay, interval: interval) } else { delay.pointee = 0.4; interval.pointee = 0.075 }
    }
    /// The tint of a borderless button's content.
    @objc var contentTintColor: NSColor? {
        get { buttonContentTint }
        set { buttonContentTint = newValue?.copy() as? NSColor; needsDisplay = true }
    }
    /// How strongly the tint shows.
    @objc var tintProminence: NSTintProminence {
        get { buttonProminence }
        set { buttonProminence = newValue; needsDisplay = true }
    }
    /// Whether the image keeps to the title.
    @objc var imageHugsTitle: Bool {
        get { buttonImageHugs }
        set { buttonImageHugs = newValue; needsDisplay = true }
    }
    /// The symbol configuration.
    @objc var symbolConfiguration: NSImage.SymbolConfiguration? {
        get { buttonSymbolConfiguration }
        set { buttonSymbolConfiguration = newValue?.copy() as? NSImage.SymbolConfiguration; needsDisplay = true }
    }
    /// Keeps the options; they take effect as the button is laid out.
    @objc(compressWithPrioritizedCompressionOptions:) func compress(withPrioritizedCompressionOptions prioritizedOptions: [NSUserInterfaceCompressionOptions]) {
        buttonCompression = prioritizedOptions
        invalidateIntrinsicContentSize()
    }
    /// The size the content needs; a button does not shrink below it.
    @objc(minimumSizeWithPrioritizedCompressionOptions:) func minimumSize(withPrioritizedCompressionOptions prioritizedOptions: [NSUserInterfaceCompressionOptions]) -> NSSize {
        let size = intrinsicContentSize
        return NSSize(width: max(size.width, 0), height: max(size.height, 0))
    }
    /// The options last given, together.
    @objc var activeCompressionOptions: NSUserInterfaceCompressionOptions {
        NSUserInterfaceCompressionOptions(compressionOptions: Set(buttonCompression))
    }
    /// The shape of the border.
    @objc var borderShape: NSControl.BorderShape {
        get { buttonBorderShape }
        set { buttonBorderShape = newValue; needsDisplay = true }
    }
    /// Makes a button from an archive, with the button cell it was archived with.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}
#endif
