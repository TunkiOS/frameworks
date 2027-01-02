import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UIButton {
    @nonobjc final let buttonRecord = ButtonRecord()

    /// Makes a custom button at a frame.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        isOpaque = false
        followState()
    }

    /// Reads the Button's values from an archive, on top of the view's own.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        decodeButton(from: coder)
    }

    /// Writes the Button's values after the view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeButton(to: coder)
    }

    /// Hooks the button to its control's state changes.
    @nonobjc final func followState() {
        controlRecord.stateDidChange = { [weak self] in self?.setNeedsUpdateConfiguration() }
    }

    /// Shows an action's title and image as the normal state's.
    /// QUIRK: a button made with a primary action takes the action's title as its normal title, also when it has a configuration; observed on Mac Catalyst 27.0, pinned by runButtonTests.
    @objc(_compatShowAction:) func _compatShow(_ action: UIAction) {
        buttonRecord.titles.set(action.title, for: 0)
        if let image = action.image { buttonRecord.images.set(image, for: 0) }
        contentChanged()
    }

    /// Makes the button the kind of a type.
    @objc(_compatSetButtonType:) func _compatSetButtonType(_ buttonType: UIButton.ButtonType) {
        buttonRecord.type = buttonType
        // QUIRK: only a custom button fades its image while disabled unless told to; observed on Mac Catalyst 27.0, pinned by
        // runButtonImageColorTests.
        buttonRecord.adjustsWhenDisabled = buttonType == .custom
        // QUIRK: and only a custom one darkens it while pressed; observed there, pinned by runPressedButtonTests.
        buttonRecord.adjustsWhenHighlighted = buttonType == .custom
        // QUIRK: a close button has its pointer interaction from the start; observed on Mac Catalyst 27.0, pinned by
        // runButtonKindPictureTests.
        if buttonType == .close { isPointerInteractionEnabled = true }
    }

    // MARK: Configuration

    /// The configuration, copied in and out.
    @objc(configuration) var __configuration: __UIButtonConfiguration? {
        get { buttonRecord.configuration?.copy() as? __UIButtonConfiguration }
        set {
            buttonRecord.configuration = newValue?.copy() as? __UIButtonConfiguration
            setNeedsUpdateConfiguration()
            contentChanged()
        }
    }

    /// Asks for the configuration to follow the state at the next layout.
    @objc func setNeedsUpdateConfiguration() {
        buttonRecord.needsConfigurationUpdate = true
        setNeedsLayout()
        setNeedsDisplay()
    }

    /// Calls the update handler, which can change the configuration for the state.
    @objc func updateConfiguration() {
        buttonRecord.needsConfigurationUpdate = false
        buttonRecord.updateHandler?(self)
    }

    /// Runs a pending configuration update.
    @objc public override func layoutSubviews() {
        super.layoutSubviews()
        if buttonRecord.needsConfigurationUpdate { updateConfiguration() }
        // A configured button shows its text in its labels, so laying it out makes them.
        if buttonRecord.configuration != nil {
            _ = titleLabel
            _ = subtitleLabel
        }
        updateContentViews()
        updateBackgroundViews()
    }

    /// The update handler.
    @objc var configurationUpdateHandler: UIButton.ConfigurationUpdateHandler? {
        get { buttonRecord.updateHandler }
        set {
            buttonRecord.updateHandler = newValue
            setNeedsUpdateConfiguration()
        }
    }

    /// Whether the configuration's colors follow the state by themselves.
    @objc var automaticallyUpdatesConfiguration: Bool {
        get { buttonRecord.automaticallyUpdates }
        set {
            buttonRecord.automaticallyUpdates = newValue
            setNeedsDisplay()
        }
    }

    // MARK: Kind and behavior

    /// The kind of button.
    @objc var buttonType: UIButton.ButtonType { buttonRecord.type }

    /// The role.
    @objc var role: UIButton.Role {
        get { buttonRecord.role }
        set { buttonRecord.role = newValue }
    }

    /// Whether the button has a pointer interaction, which shows an effect under the pointer.
    ///
    /// QUIRK: turning it on adds a `UIPointerInteraction` to the button's interactions; observed on Mac Catalyst 27.0,
    /// pinned by runPointerEffectTests.
    @objc(pointerInteractionEnabled) var isPointerInteractionEnabled: Bool {
        @objc(isPointerInteractionEnabled) get { buttonRecord.pointerInteraction }
        set {
            guard newValue != buttonRecord.pointerInteraction else { return }
            buttonRecord.pointerInteraction = newValue
            buttonRecord.ownPointer?.remove()
            buttonRecord.ownPointer = newValue ? OwnPointer(self) { ($0 as? UIButton)?.pointerStyle() } : nil
        }
    }

    /// The menu, shown by a long press or, when it is the primary action, a tap.
    ///
    /// QUIRK: setting a menu turns the context menu interaction on and
    /// clearing it turns it off; observed by reading the property on Mac
    /// Catalyst 27.0, pinned by `testControlMenus`.
    @objc var menu: UIMenu? {
        get { buttonRecord.menu }
        set {
            buttonRecord.menu = newValue?.copy() as? UIMenu
            isContextMenuInteractionEnabled = newValue != nil
            popUpMenuChanged()
        }
    }

    /// Whether a tap toggles the selection, or, on a button that shows a menu as its primary action, the menu gives
    /// the button its title.
    @objc var changesSelectionAsPrimaryAction: Bool {
        get { buttonRecord.changesSelection }
        set {
            buttonRecord.changesSelection = newValue
            popUpMenuChanged()
        }
    }

    /// Toggles the selection when a touch up inside goes out and the button changes selection as its primary action.
    /// QUIRK: touch-up-inside sends primary-action-triggered after itself, on a button and not on every control; observed the same way, pinned by runControlSpringLoadingTests in Tests/ControlSpringLoadingTests.swift.
    /// QUIRK: the selection toggles when touch-up-inside is sent, not when primary-action-triggered is sent alone; observed through sendActionsForControlEvents: on Mac Catalyst 27.0, pinned by runButtonTests.
    @objc(sendActionsForControlEvents:) public override func sendActions(for controlEvents: UIControl.Event) {
        if buttonRecord.changesSelection, !isPopUp, controlEvents.contains(.touchUpInside) {
            isSelected.toggle()
        }
        super.sendActions(for: controlEvents)
        // The actions may have changed the button, but not that it was pressed.
        if controlEvents.contains(.touchUpInside) { super.sendActions(for: .primaryActionTriggered) }
    }

    // MARK: Values per state

    /// Sets the title of a state.
    @objc(setTitle:forState:) func setTitle(_ title: String?, for state: UIControl.State) {
        buttonRecord.titles.set(title, for: state.rawValue)
        contentChanged()
    }

    /// Sets the title color of a state.
    @objc(setTitleColor:forState:) func setTitleColor(_ color: UIColor?, for state: UIControl.State) {
        buttonRecord.titleColors.set(color, for: state.rawValue)
        setNeedsDisplay()
        setNeedsLayout()
    }

    /// Sets the title shadow color of a state.
    @objc(setTitleShadowColor:forState:) func setTitleShadowColor(_ color: UIColor?, for state: UIControl.State) {
        buttonRecord.shadowColors.set(color, for: state.rawValue)
        setNeedsDisplay()
        setNeedsLayout()
    }

    /// Sets the image of a state.
    @objc(setImage:forState:) func setImage(_ image: UIImage?, for state: UIControl.State) {
        buttonRecord.images.set(image, for: state.rawValue)
        contentChanged()
    }

    /// Sets the background image of a state.
    @objc(setBackgroundImage:forState:) func setBackgroundImage(_ image: UIImage?, for state: UIControl.State) {
        buttonRecord.backgroundImages.set(image, for: state.rawValue)
        setNeedsDisplay()
    }

    /// Sets the attributed title of a state, which shows over the plain one.
    @objc(setAttributedTitle:forState:) func setAttributedTitle(_ title: NSAttributedString?, for state: UIControl.State) {
        buttonRecord.attributedTitles.set(title?.copy() as? NSAttributedString, for: state.rawValue)
        contentChanged()
    }

    /// The title of a state, falling back as the class describes.
    /// QUIRK: a state with no title of its own takes the highlighted title when it is highlighted and not selected, and the normal title otherwise; observed on Mac Catalyst 27.0, pinned by runButtonTests.
    @objc(titleForState:) func title(for state: UIControl.State) -> String? {
        buttonRecord.titles.value(for: state.rawValue)
    }

    /// The title color of a state; a custom button's is white unless set.
    /// QUIRK: a custom button's title color is white in every state unless set; observed on Mac Catalyst 27.0, pinned by runButtonTests.
    @objc(titleColorForState:) func titleColor(for state: UIControl.State) -> UIColor? {
        if let color = buttonRecord.titleColors.value(for: state.rawValue) { return color }
        return buttonRecord.defaultTitleColor(state: state.rawValue, of: self)
    }

    /// The title shadow color of a state.
    @objc(titleShadowColorForState:) func titleShadowColor(for state: UIControl.State) -> UIColor? {
        buttonRecord.shadowColors.value(for: state.rawValue)
    }

    /// The image of a state, or of the kind of button.
    @objc(imageForState:) func image(for state: UIControl.State) -> UIImage? {
        buttonRecord.images.value(for: state.rawValue) ?? buttonRecord.type.image
    }

    /// The background image of a state.
    @objc(backgroundImageForState:) func backgroundImage(for state: UIControl.State) -> UIImage? {
        buttonRecord.backgroundImages.value(for: state.rawValue)
    }

    /// The attributed title of a state.
    @objc(attributedTitleForState:) func attributedTitle(for state: UIControl.State) -> NSAttributedString? {
        buttonRecord.attributedTitles.value(for: state.rawValue)
    }

    /// The current state's title.
    @objc var currentTitle: String? { title(for: state) }

    /// The current state's title color.
    @objc var currentTitleColor: UIColor { titleColor(for: state) ?? tintColor }

    /// The current state's title shadow color.
    @objc var currentTitleShadowColor: UIColor? { titleShadowColor(for: state) }

    /// The current state's image.
    @objc var currentImage: UIImage? { image(for: state) }

    /// The current state's background image.
    @objc var currentBackgroundImage: UIImage? { backgroundImage(for: state) }

    /// The current state's attributed title.
    @objc var currentAttributedTitle: NSAttributedString? { attributedTitle(for: state) }

    /// Redraws and resizes after the title or image changed.
    @nonobjc final func contentChanged() {
        invalidateIntrinsicContentSize()
        setNeedsDisplay()
        if buttonRecord.content.titleLabel != nil || buttonRecord.content.imageView != nil { setNeedsLayout() }
    }

    /// The view whose first line others line up with: the title's, or the image view in a button that has an image or was
    /// asked for its image view and has no title.
    /// QUIRK: a button with a configuration is that view itself; observed on Mac Catalyst 27.0, pinned by
    /// runControlDefaultTests.
    @objc(viewForFirstBaselineLayout) public override var forFirstBaselineLayout: UIView { baselineView }
    @objc(viewForLastBaselineLayout) public override var forLastBaselineLayout: UIView { baselineView }

    @nonobjc private final var baselineView: UIView {
        guard buttonRecord.configuration == nil else { return self }
        if currentTitle == nil, currentAttributedTitle == nil, buttonRecord.content.imageView != nil || buttonRecord.shownImage(of: self) != nil {
            return imageView ?? self
        }
        return titleLabel ?? self
    }

    /// The tint, kept and inherited as any view's is.
    @objc public override var tintColor: UIColor! {
        get { super.tintColor }
        set { super.tintColor = newValue }
    }

    /// Redraws a button whose title or configuration takes its color from the tint.
    @objc open override func tintColorDidChange() {
        super.tintColorDidChange()
        setNeedsDisplay()
    }

    /// The title's font: 18 points for a custom button, 15 for the others, unless set.
    /// QUIRK: a custom button's title font is the system font at 18 points and a system button's at 15; observed through titleLabel on Mac Catalyst 27.0, pinned by runButtonTests.
    @objc var _compatTitleFont: UIFont {
        get { buttonRecord.titleFont }
        set { buttonRecord.font = newValue; buttonRecord.content.titleLabel?.font = newValue; contentChanged() }
    }

    /// How a long title is cut.
    @objc var _compatTitleLineBreakMode: NSLineBreakMode {
        get { buttonRecord.lineBreakMode }
        set { buttonRecord.lineBreakMode = newValue; buttonRecord.content.titleLabel?.lineBreakMode = newValue; setNeedsDisplay() }
    }

    /// The title shadow's offset.
    @objc var _compatTitleShadowOffset: CGSize {
        get { buttonRecord.shadowOffset }
        set { buttonRecord.shadowOffset = newValue; setNeedsDisplay() }
    }

    // MARK: Size and drawing

    /// The size of the title and image with their insets.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize {
        let content = buttonRecord.contentSize(of: self)
        return CGSize(width: content.width, height: content.height)
    }

    /// The size that fits.
    @objc public override var intrinsicContentSize: CGSize { sizeThatFits(.zero) }

    /// Draws the background, image and title.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        buttonRecord.draw(self, in: ctx)
    }
}

@objc(UIButtonLayout) @implementation
extension UIButton {
    /// The space around the content.
    @objc var contentEdgeInsets: UIEdgeInsets {
        get { buttonRecord.contentInsets }
        set { buttonRecord.contentInsets = newValue; contentChanged() }
    }

    /// Moves the title.
    @objc var titleEdgeInsets: UIEdgeInsets {
        get { buttonRecord.titleInsets }
        set { buttonRecord.titleInsets = newValue; setNeedsDisplay() }
    }

    /// Moves the image.
    @objc var imageEdgeInsets: UIEdgeInsets {
        get { buttonRecord.imageInsets }
        set { buttonRecord.imageInsets = newValue; setNeedsDisplay() }
    }

    /// Whether the title shadow's offset is turned around while highlighted.
    @objc var reversesTitleShadowWhenHighlighted: Bool {
        get { buttonRecord.reversesShadow }
        set { buttonRecord.reversesShadow = newValue; setNeedsDisplay() }
    }

    /// Whether the image darkens while highlighted.
    @objc var adjustsImageWhenHighlighted: Bool {
        get { buttonRecord.adjustsWhenHighlighted }
        set { buttonRecord.adjustsWhenHighlighted = newValue }
    }

    /// Whether the image fades while disabled.
    @objc var adjustsImageWhenDisabled: Bool {
        get { buttonRecord.adjustsWhenDisabled }
        set { buttonRecord.adjustsWhenDisabled = newValue }
    }

    /// Kept; no glow is drawn.
    @objc var showsTouchWhenHighlighted: Bool {
        get { buttonRecord.showsTouch }
        set { buttonRecord.showsTouch = newValue }
    }

    /// The bounds.
    @objc(backgroundRectForBounds:) func backgroundRect(forBounds bounds: CGRect) -> CGRect { bounds }

    /// The bounds less the content insets and the padding above and below the title.
    /// QUIRK: the content rectangle sits 6 points inside the top and bottom of the bounds; observed as (0, 6, 200, 38) for a 200 by 50 custom button on Mac Catalyst 27.0, pinned by runButtonTests.
    @objc(contentRectForBounds:) func contentRect(forBounds bounds: CGRect) -> CGRect {
        buttonRecord.layout(for: self).contentRect(bounds: Box(bounds)).cgRect
    }

    /// The title's place in the content, after the image; nothing without a title.
    @objc(titleRectForContentRect:) func titleRect(forContentRect contentRect: CGRect) -> CGRect {
        if let frames = buttonRecord.configuredFrames(of: self, in: contentRect) { return frames.titles }
        let title = buttonRecord.titleSize(of: self)
        guard title != .zero || buttonRecord.configuration != nil else { return .zero }
        let image = buttonRecord.imageSize(of: self)
        return buttonRecord.layout(for: self).titleRect(content: Box(contentRect), titleWidth: Double(title.width),
                                                         titleHeight: Double(title.height), imageWidth: Double(image.width)).cgRect
    }

    /// The image's place in the content, before the title.
    @objc(imageRectForContentRect:) func imageRect(forContentRect contentRect: CGRect) -> CGRect {
        if let frames = buttonRecord.configuredFrames(of: self, in: contentRect) {
            return frames.image ?? CGRect(x: frames.titles.minX, y: contentRect.midY, width: 0, height: 0)
        }
        let title = buttonRecord.titleSize(of: self)
        let image = buttonRecord.imageSize(of: self)
        return buttonRecord.layout(for: self).imageRect(content: Box(contentRect), imageWidth: Double(image.width),
                                                         imageHeight: Double(image.height), titleWidth: Double(title.width)).cgRect
    }
}

@objc(UIBehavioralStyle) @implementation
extension UIButton {
    /// The style the button behaves in.
    /// QUIRK: the iPad style, whatever is preferred; observed on Mac Catalyst 27.0 in the iPad idiom,
    /// pinned by runButtonLabelTests.
    @objc var behavioralStyle: UIBehavioralStyle { .pad }

    /// The style asked for.
    @objc var preferredBehavioralStyle: UIBehavioralStyle {
        get { buttonRecord.preferredBehavioralStyle }
        set { buttonRecord.preferredBehavioralStyle = newValue }
    }
}

/// The values of a button.
final class ButtonRecord {
    /// The padding above and below a title, and the narrowest a button is.
    static let titlePadding: CGFloat = 6
    static let minimumWidth: CGFloat = 30

    var type = UIButton.ButtonType.custom
    var titles = StateValueTable<String>(fallback: .button)
    var titleColors = StateValueTable<UIColor>(fallback: .button)
    var shadowColors = StateValueTable<UIColor>(fallback: .button)
    var images = StateValueTable<UIImage>(fallback: .button)
    var backgroundImages = StateValueTable<UIImage>(fallback: .button)
    var attributedTitles = StateValueTable<NSAttributedString>(fallback: .button)
    var configuration: __UIButtonConfiguration?
    var needsConfigurationUpdate = false
    var updateHandler: UIButton.ConfigurationUpdateHandler?
    var automaticallyUpdates = true
    var role = UIButton.Role.normal
    var pointerInteraction = false
    /// The interaction that presses the button under a drag, while it is spring-loaded.
    var springLoading: UISpringLoadedInteraction?
    var ownPointer: OwnPointer?
    var menu: UIMenu?
    var changesSelection = false
    /// The menu whose element that is on titles the button.
    var popUpMenu: UIMenu?
    var contentInsets = UIEdgeInsets()
    var titleInsets = UIEdgeInsets()
    var imageInsets = UIEdgeInsets()
    var reversesShadow = false
    var adjustsWhenHighlighted = true
    var adjustsWhenDisabled = true
    var showsTouch = false
    var adjustsImageSize = false
    var font: UIFont?
    var lineBreakMode = NSLineBreakMode.byTruncatingMiddle
    var shadowOffset = CGSize.zero
    var preferredBehavioralStyle = UIBehavioralStyle.automatic
    let content = ButtonContentRecord()

    /// The title font in use.
    var titleFont: UIFont { content.titleLabel?.font ?? font ?? UIFont.systemFont(ofSize: type == .custom ? 18 : 15) }

    /// The title shadow's offset, turned around while highlighted when asked to.
    func reversedShadowOffset(of button: UIButton) -> CGSize {
        reversesShadow && button.isHighlighted ? CGSize(width: -shadowOffset.width, height: -shadowOffset.height) : shadowOffset
    }

    /// The image shown: the configuration's or the current state's.
    func shownImage(of button: UIButton) -> UIImage? { configuration?.image ?? button.currentImage }

    /// Whether an image with the automatic rendering mode takes the tint color.
    /// QUIRK: it does in every kind of button but a custom one, and in none with a configuration; the image itself and a
    /// background image stay as they are. Observed in the pixels drawn on Mac Catalyst 27.0, pinned by runPressedButtonTests.
    var prefersTemplate: Bool { type != .custom && configuration == nil }

    /// The tint of the button's image, where it is not the button's own.
    /// QUIRK: a configuration's image has the color of its title. Without one, the image of a disabled button that is not a
    /// custom one has the gray of its disabled title, and a close button's cross has the label color while the button is
    /// enabled; observed in the pixels drawn with a red and a half transparent blue tint on Mac Catalyst 27.0, pinned by
    /// runButtonImageColorTests.
    func imageTint(of button: UIButton) -> UIColor? {
        if configuration != nil { return configurationForegroundColor(of: button).resolvedColor(with: button.traitCollection) }
        guard type != .custom else { return nil }
        guard button.isEnabled else { return disabledTint(of: button) }
        return type == .close ? .label.resolvedColor(with: button.traitCollection) : nil
    }

    /// How opaque the button's image is in the state it is in.
    /// QUIRK: a disabled button that adjusts its image shows it at half its opacity, but not the picture of a detail, add
    /// or close button nor a configuration's image, which are never faded; observed on Mac Catalyst 27.0, pinned by
    /// runButtonImageColorTests.
    func imageAlpha(of button: UIButton) -> CGFloat {
        guard !button.isEnabled else { return pressedAlpha(of: button) }
        let fades = configuration == nil && type != .detailDisclosure && type != .contactAdd && type != .close
        return fades && adjustsWhenDisabled ? 0.5 : 1
    }

    /// How opaque the image, the title and the background image are while the button is pressed.
    /// QUIRK: a button that is not a custom one shows all three at a fifth of their opacity, and at two fifths in the dark
    /// style, also those the program set for the highlighted state; a custom button, and one with a configuration, whose
    /// colors change instead, show them whole. Observed in the pixels drawn and with the image view's and title label's
    /// `alpha` on Mac Catalyst 27.0, pinned by runPressedButtonTests.
    func pressedAlpha(of button: UIButton) -> CGFloat {
        guard button.isEnabled, button.isHighlighted, type != .custom, configuration == nil else { return 1 }
        return button.traitCollection.userInterfaceStyle == .dark ? 0.4 : 0.2
    }

    /// Whether the image, or the background image, is darkened while the button is pressed.
    /// QUIRK: `adjustsImageWhenHighlighted`, which is on in a custom button only until it is set, darkens both, but neither
    /// where the program set one for the highlighted state, and no image of a configuration; observed on Mac Catalyst 27.0,
    /// pinned by runPressedButtonTests.
    func darkens(_ images: StateValueTable<UIImage>, of button: UIButton) -> Bool {
        button.isEnabled && button.isHighlighted && adjustsWhenHighlighted && configuration == nil
            && images.value(for: button.state.rawValue) === images.value(for: button.state.subtracting(.highlighted).rawValue)
    }

    /// The color of a configuration's title, subtitle and marks.
    func configurationForegroundColor(of button: UIButton) -> UIColor {
        guard let configuration else { return button.currentTitleColor }
        return configuration.baseForegroundColor ?? ButtonConfigurationRecord.color(
            for: configuration.configurationRecord.style.foregroundRole(enabled: button.isEnabled, highlighted: button.isHighlighted),
            tint: button.tintColor)
    }

    /// A configuration's subtitle in its font and color, through the subtitle transformer, or nil.
    func subtitleText(of button: UIButton) -> NSAttributedString? {
        guard let configuration, let subtitle = configuration.attributedSubtitle, subtitle.length > 0 else { return nil }
        return ButtonRecord.styled(subtitle, font: ButtonContentRecord.subtitleFont(size: configuration.configurationRecord.buttonSize),
                                   color: configurationForegroundColor(of: button),
                                   transformer: configuration.subtitleTextAttributesTransformer)
    }

    /// A configuration's text with the font and color it lacks at its start, then each run's attributes
    /// passed through the transformer.
    /// QUIRK: the transformer is given the attributes the text is drawn with, its own font in place of the
    /// configuration's when it has one, and what it returns is what the label shows; observed with a title
    /// font of 9 points and transformers setting font, color and kern on Mac Catalyst 27.0, pinned by
    /// runTextTransformerTests.
    static func styled(_ text: NSAttributedString, font: UIFont, color: UIColor,
                       transformer: (([NSAttributedString.Key: Any]) -> [NSAttributedString.Key: Any])?) -> NSAttributedString {
        let styled = NSMutableAttributedString(attributedString: text)
        let whole = NSRange(location: 0, length: styled.length)
        if styled.attribute(.font, at: 0, effectiveRange: nil) == nil { styled.addAttribute(.font, value: font, range: whole) }
        if styled.attribute(.foregroundColor, at: 0, effectiveRange: nil) == nil { styled.addAttribute(.foregroundColor, value: color, range: whole) }
        guard let transformer else { return styled }
        var runs: [(NSRange, [NSAttributedString.Key: Any])] = []
        styled.enumerateAttributes(in: whole) { attributes, range, _ in runs.append((range, attributes)) }
        for (range, attributes) in runs { styled.setAttributes(transformer(attributes), range: range) }
        return styled
    }

    /// The layout of a configuration's parts at their own sizes, or nil without a configuration.
    func configuredLayout(of button: UIButton) -> ConfiguredButtonLayout? {
        guard let record = configuration?.configurationRecord else { return nil }
        var layout = ConfiguredButtonLayout()
        layout.placement = ConfiguredButtonLayout.Placement(rawValue: record.imagePlacement.rawValue) ?? .leading
        layout.titleAlignment = ConfiguredButtonLayout.TitleAlignment(rawValue: record.titleAlignment) ?? .automatic
        layout.imagePadding = Double(record.imagePadding)
        layout.titlePadding = Double(record.titlePadding)
        layout.horizontalAlignment = button.effectiveContentHorizontalAlignment.rawValue
        layout.verticalAlignment = button.contentVerticalAlignment.rawValue
        layout.rightToLeft = button.runsRightToLeft
        layout.scale = max(Double(button.traitCollection.displayScale), 1)
        let image = imageSize(of: button)
        if image != .zero { layout.image = image }
        layout.title = ButtonRecord.size(of: text(of: button), scale: layout.scale)
        layout.subtitle = ButtonRecord.size(of: subtitleText(of: button), scale: layout.scale)
        return layout
    }

    /// The size of a text, up to whole pixels: on one line, or on as many as it takes in a width.
    private static func size(of text: NSAttributedString?, in width: CGFloat? = nil, scale: Double) -> CGSize? {
        guard let text, text.length > 0 else { return nil }
        let size = width.map { text.boundingRect(with: CGSize(width: $0, height: .greatestFiniteMagnitude), options: .usesLineFragmentOrigin, context: nil).size } ?? text.size()
        let scale = CGFloat(scale)
        return CGSize(width: ceil(size.width * scale) / scale, height: ceil(size.height * scale) / scale)
    }

    /// Where a configuration's parts go in the content rectangle, the texts on several lines where they have less room than
    /// one line of them takes; nil without a configuration.
    func configuredFrames(of button: UIButton, in content: CGRect) -> ConfiguredButtonLayout.Frames? {
        guard var layout = configuredLayout(of: button) else { return nil }
        wrap(&layout, of: button, in: content.width)
        return layout.frames(in: content)
    }

    /// Puts the texts of a layout on several lines where the content has less room than one line of them takes.
    private func wrap(_ layout: inout ConfiguredButtonLayout, of button: UIButton, in width: CGFloat) {
        let room = CGFloat(layout.titlesWidth(in: Double(width)))
        guard room > 0, layout.titlesSize.width > room else { return }
        if let title = layout.title, title.width > room { layout.title = ButtonRecord.size(of: text(of: button), in: room, scale: layout.scale) }
        if let subtitle = layout.subtitle, subtitle.width > room {
            layout.subtitle = ButtonRecord.size(of: subtitleText(of: button), in: room, scale: layout.scale)
        }
    }

    /// Where a configuration's title and subtitle go in the title's rectangle, which a subclass may have moved.
    func stackedRects(in rect: CGRect, of button: UIButton) -> (title: CGRect, subtitle: CGRect) {
        let content = button.contentRect(forBounds: button.bounds)
        guard let frames = configuredFrames(of: button, in: content) else { return (rect, CGRect(x: rect.minX, y: rect.maxY, width: 0, height: 0)) }
        let (x, y) = (rect.minX - frames.titles.minX, rect.minY - frames.titles.minY)
        return (frames.title?.offsetBy(dx: x, dy: y) ?? CGRect(x: rect.minX, y: rect.minY, width: 0, height: 0),
                frames.subtitle?.offsetBy(dx: x, dy: y) ?? CGRect(x: rect.minX, y: rect.maxY, width: 0, height: 0))
    }

    /// The subtitle's size, rounded up.
    func subtitleSize(of button: UIButton) -> CGSize {
        guard let text = subtitleText(of: button) else { return .zero }
        let size = text.size()
        return CGSize(width: ceil(size.width * 2) / 2, height: ceil(size.height * 2) / 2)
    }

    /// Whether a configuration draws a pop-up mark after the title.
    var showsMenuIndicator: Bool { configuration?.indicator == .popup }

    /// The title color a state has when none is set: white for a custom button, the tint for others, and the tint
    /// turned gray and faded when disabled.
    func defaultTitleColor(state: UInt, of button: UIButton) -> UIColor {
        if type == .custom { return .white }
        return ControlFlags.disabledBit & state != 0 ? disabledTint(of: button) : button.tintColor
    }

    /// The gray a button's tint turns to while the button is disabled.
    /// QUIRK: it is the tint's gray, as a dimmed tint has, at 0.45 of the tint's opacity, or 0.35 in the dark style; observed
    /// as white 0.524 for the default tint, 0.509 for red and 0.273 at 0.225 for blue at half opacity on Mac Catalyst 27.0,
    /// pinned by runControlTintTests and runButtonImageColorTests.
    private func disabledTint(of button: UIButton) -> UIColor {
        let traits = button.traitCollection
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        button.tintColor.resolvedColor(with: traits).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        let gray = ViewInsets.dimmed(red: Double(red), green: Double(green), blue: Double(blue), alpha: Double(alpha))
        return UIColor(white: CGFloat(gray.white), alpha: alpha * (traits.userInterfaceStyle == .dark ? 0.35 : 0.45))
    }

    /// The text shown in a state.
    func text(of button: UIButton) -> NSAttributedString? {
        if let configuration, let title = configuration.attributedTitle, title.length > 0 {
            return ButtonRecord.styled(title, font: ButtonContentRecord.titleFont(size: configuration.configurationRecord.buttonSize),
                                       color: configurationForegroundColor(of: button),
                                       transformer: configuration.titleTextAttributesTransformer)
        }
        if configuration != nil { return nil }
        // An attributed title without characters is no title: it does not take the height of an empty line.
        if let attributed = button.currentAttributedTitle { return attributed.length > 0 ? attributed : nil }
        guard let title = button.currentTitle, !title.isEmpty else { return nil }
        return NSAttributedString(string: title, attributes: [.font: titleFont, .foregroundColor: button.currentTitleColor])
    }

    /// The title's size, rounded up.
    func titleSize(of button: UIButton) -> CGSize {
        let subtitle = subtitleSize(of: button)
        guard let text = text(of: button) else { return subtitle }
        let size = text.size()
        let title = CGSize(width: ceil(size.width), height: ceil(size.height))
        guard subtitle != .zero else { return title }
        return CGSize(width: max(title.width, subtitle.width), height: title.height + ButtonContentRecord.subtitleGap + subtitle.height)
    }

    /// The image's size, larger at the accessibility text sizes when a button without a configuration adjusts it.
    func imageSize(of button: UIButton) -> CGSize {
        if configuration?.showsActivityIndicator == true {
            let side = ButtonContentRecord.activityIndicatorSide
            return CGSize(width: side, height: side)
        }
        guard let image = shownImage(of: button) else { return .zero }
        guard configuration == nil, adjustsImageSize else { return image.size }
        return image.size(adjustedFor: button.traitCollection)
    }

    /// Whether the button keeps room above and below its title, and a least width.
    /// QUIRK: only a title alone has them, in a button without a configuration, insets, or an image or background: one with
    /// an image is as large as the two parts, and the slightest content inset takes the room away. Observed with images of
    /// 10 to 40 points and insets on each side on Mac Catalyst 27.0, pinned by runButtonGeometryTests.
    func isPadded(_ button: UIButton) -> Bool {
        configuration == nil && edges(contentInsets) == EdgeInsets() && shownImage(of: button) == nil && button.currentBackgroundImage == nil
    }

    /// The layout of the title and image, from the button's alignments and insets.
    func layout(for button: UIButton) -> ButtonLayout {
        let rtl = button.runsRightToLeft
        let horizontal = button.effectiveContentHorizontalAlignment.rawValue
        var content = edges(contentInsets)
        if isPadded(button) {
            content.top += Double(ButtonRecord.titlePadding)
            content.bottom += Double(ButtonRecord.titlePadding)
        } else if let insets = configuration?.contentInsets {
            content = EdgeInsets(top: Double(insets.top), left: Double(rtl ? insets.trailing : insets.leading),
                                 bottom: Double(insets.bottom), right: Double(rtl ? insets.leading : insets.trailing))
        }
        return ButtonLayout(horizontalAlignment: horizontal, verticalAlignment: button.contentVerticalAlignment.rawValue,
                            contentInsets: content, titleInsets: edges(titleInsets), imageInsets: edges(imageInsets),
                            rightToLeft: rtl)
    }

    /// The size of the content with its insets: at least 30 wide for a title alone, no smaller than the background image, and
    /// with no title as tall as a line of the title font.
    /// QUIRK: that line is the one the font has in drawn text, taken up to a whole point, and not the font's line
    /// height: a button without a title is 37 points high with the 21-point system font (a line of 25, line height
    /// 24), 30 with Didot at 12 points (18 and 15) and 33 with the body text style's font (20.02); observed with
    /// `intrinsicContentSize` for 112 fonts and sizes on Mac Catalyst 27.0, pinned by FontMetricsTests.
    func contentSize(of button: UIButton) -> CGSize {
        let mark = showsMenuIndicator ? ButtonContentRecord.menuIndicatorWidth : 0
        if var layout = configuredLayout(of: button), let insets = configuration?.contentInsets {
            if let width = button.wrapWidth { wrap(&layout, of: button, in: width - insets.leading - insets.trailing - mark) }
            return CGSize(width: max(layout.size.width + insets.leading + insets.trailing + mark, ButtonRecord.minimumWidth),
                          height: layout.size.height + insets.top + insets.bottom)
        }
        let title = titleSize(of: button)
        let image = imageSize(of: button)
        let height = title.height > 0 ? title.height : ceil(CGFloat(titleFont.drawnLine.height))
        let size = layout(for: button).fittingSize(titleWidth: Double(title.width), titleHeight: Double(height),
                                                   imageWidth: Double(image.width), imageHeight: Double(image.height))
        var fitted = CGSize(width: CGFloat(size.width), height: CGFloat(size.height))
        if isPadded(button) { fitted.width = max(fitted.width, ButtonRecord.minimumWidth) }
        if let background = button.currentBackgroundImage?.size {
            fitted = CGSize(width: max(fitted.width, background.width), height: max(fitted.height, background.height))
        }
        return fitted
    }

    /// Draws a button.
    func draw(_ button: UIButton, in ctx: CGContext) {
        let bounds = button.bounds
        if var configuration {
            if automaticallyUpdates { configuration = configuration.updatedConfiguration(for: button) }
            let background = configuration.background
            let color = background.resolvedBackgroundColor(forTintColor: button.tintColor)
            let radius = configuration.cornerStyle == .capsule ? bounds.height / 2 : background.cornerRadius
            if self.content.background == nil { ControlDrawing.fill(background.placement(in: button), radius: radius, color: color, in: ctx) }
        } else if let backgroundImage = button.currentBackgroundImage {
            let place = button.backgroundRect(forBounds: bounds)
            let shown = darkens(backgroundImages, of: button) ? backgroundImage.darkened(at: place.size) : backgroundImage
            shown.draw(in: place, blendMode: .normal, alpha: pressedAlpha(of: button))
        }
        let content = button.contentRect(forBounds: bounds)
        let imageRect = button.imageRect(forContentRect: content)
        if self.content.background == nil { drawMarks(button, in: ctx) }
        if self.content.imageView == nil, configuration?.showsActivityIndicator != true, let image = imageSize(of: button) != .zero ? shownImage(of: button) : nil {
            // A template takes the color the button's image view would give it.
            let drawn = (image.record.renderingMode == .alwaysTemplate || (prefersTemplate && image.record.renderingMode == .automatic)) && image.record.tintColor == nil ? image.withTintColor(imageTint(of: button) ?? button.tintColor) : image
            (darkens(images, of: button) ? drawn.darkened(at: imageRect.size) : drawn).draw(in: imageRect, blendMode: .normal, alpha: imageAlpha(of: button))
        }
        let titleRect = button.titleRect(forContentRect: content)
        if configuration != nil {
            let stacked = stackedRects(in: titleRect, of: button)
            if self.content.titleLabel == nil, let text = text(of: button) { text.draw(in: stacked.title) }
            if self.content.subtitleLabel == nil, let text = subtitleText(of: button) { text.draw(in: stacked.subtitle) }
        } else if self.content.titleLabel == nil, let text = text(of: button) {
            ctx.saveGState()
            defer { ctx.restoreGState() }
            ctx.setAlpha(pressedAlpha(of: button))
            if let shadow = button.currentTitleShadowColor {
                let offset = reversedShadowOffset(of: button)
                let shadowed = NSMutableAttributedString(attributedString: text)
                shadowed.addAttribute(.foregroundColor, value: shadow, range: NSRange(location: 0, length: shadowed.length))
                shadowed.draw(in: titleRect.offsetBy(dx: offset.width, dy: offset.height))
            }
            text.draw(in: titleRect)
        }
    }

    /// Draws what a configuration shows besides its image and text: the activity indicator and the pop-up mark.
    func drawMarks(_ button: UIButton, in ctx: CGContext) {
        guard let configuration else { return }
        let bounds = button.bounds, color = configurationForegroundColor(of: button)
        let content = button.contentRect(forBounds: bounds)
        if configuration.showsActivityIndicator { drawSpinner(in: button.imageRect(forContentRect: content), color: color, ctx: ctx) }
        guard showsMenuIndicator else { return }
        let title = button.titleRect(forContentRect: content)
        let beyond = ButtonContentRecord.menuIndicatorWidth / 2
        let x = button.runsRightToLeft ? max(title.minX - beyond, bounds.minX + 8) : min(title.maxX + beyond, bounds.maxX - 8)
        drawMenuMark(at: CGPoint(x: x, y: title.midY),
                     color: color, ctx: ctx)
    }

    /// Draws a configuration's activity indicator: eight spokes, fading one after another.
    func drawSpinner(in rect: CGRect, color: UIColor, ctx: CGContext) {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outer = min(rect.width, rect.height) / 2
        ctx.saveGState()
        ctx.setLineWidth(2)
        ctx.setLineCap(.round)
        for spoke in 0..<8 {
            let angle = CGFloat(spoke) * .pi / 4
            ctx.setStrokeColor(color.withAlphaComponent(0.25 + 0.75 * CGFloat(spoke) / 7).cgColor)
            ctx.move(to: CGPoint(x: center.x + cos(angle) * outer * 0.45, y: center.y + sin(angle) * outer * 0.45))
            ctx.addLine(to: CGPoint(x: center.x + cos(angle) * outer * 0.9, y: center.y + sin(angle) * outer * 0.9))
            ctx.strokePath()
        }
        ctx.restoreGState()
    }

    /// Draws a pop-up mark: a small chevron up over a chevron down.
    func drawMenuMark(at center: CGPoint, color: UIColor, ctx: CGContext) {
        ctx.saveGState()
        ctx.setStrokeColor(color.cgColor)
        ctx.setLineWidth(1.5)
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        ctx.move(to: CGPoint(x: center.x - 3, y: center.y - 2))
        ctx.addLine(to: CGPoint(x: center.x, y: center.y - 5))
        ctx.addLine(to: CGPoint(x: center.x + 3, y: center.y - 2))
        ctx.move(to: CGPoint(x: center.x - 3, y: center.y + 2))
        ctx.addLine(to: CGPoint(x: center.x, y: center.y + 5))
        ctx.addLine(to: CGPoint(x: center.x + 3, y: center.y + 2))
        ctx.strokePath()
        ctx.restoreGState()
    }

    /// Plain insets from UIKit's.
    private func edges(_ insets: UIEdgeInsets) -> EdgeInsets {
        EdgeInsets(top: Double(insets.top), left: Double(insets.left), bottom: Double(insets.bottom), right: Double(insets.right))
    }
}
