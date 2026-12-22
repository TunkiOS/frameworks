import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UIButton {
    @nonobjc final let buttonRecord = ButtonRecord()

    /// Makes a custom button with no frame.
    @objc override init() {
        super.init(frame: .zero)
        followState()
    }

    /// Makes a custom button at a frame.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        followState()
    }

    /// Reading from an archive is not written yet; this stops the program with a message.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        fatalError("UIKit: UIButton initWithCoder: is declared but has no implementation yet")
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

    /// Kept; there is no pointer effect.
    @objc(isPointerInteractionEnabled) final func pointerInteractionEnabledGetter() -> Bool { buttonRecord.pointerInteraction }
    @objc(pointerInteractionEnabled) var isPointerInteractionEnabled: Bool {
        get { buttonRecord.pointerInteraction }
        set { buttonRecord.pointerInteraction = newValue }
    }

    /// Kept; menus are not presented yet.
    @objc var menu: UIMenu? {
        get { buttonRecord.menu }
        set { buttonRecord.menu = newValue }
    }

    /// Whether a tap toggles the selection.
    @objc var changesSelectionAsPrimaryAction: Bool {
        get { buttonRecord.changesSelection }
        set { buttonRecord.changesSelection = newValue }
    }

    /// Toggles the selection when a touch up inside goes out and the button changes selection as its primary action.
    /// QUIRK: the selection toggles when touch-up-inside is sent, not when primary-action-triggered is sent alone; observed through sendActionsForControlEvents: on Mac Catalyst 27.0, pinned by runButtonTests.
    @objc(sendActionsForControlEvents:) public override func sendActions(for controlEvents: UIControl.Event) {
        if buttonRecord.changesSelection, controlEvents.contains(.touchUpInside) {
            isSelected.toggle()
        }
        super.sendActions(for: controlEvents)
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
    }

    /// Sets the title shadow color of a state; kept, as title shadows are not drawn yet.
    @objc(setTitleShadowColor:forState:) func setTitleShadowColor(_ color: UIColor?, for state: UIControl.State) {
        buttonRecord.shadowColors.set(color, for: state.rawValue)
        setNeedsDisplay()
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
        return buttonRecord.defaultTitleColor(state: state.rawValue, tint: tintColor)
    }

    /// The title shadow color of a state.
    @objc(titleShadowColorForState:) func titleShadowColor(for state: UIControl.State) -> UIColor? {
        buttonRecord.shadowColors.value(for: state.rawValue)
    }

    /// The image of a state.
    @objc(imageForState:) func image(for state: UIControl.State) -> UIImage? {
        buttonRecord.images.value(for: state.rawValue)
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
        set { buttonRecord.font = newValue; contentChanged() }
    }

    /// How a long title is cut.
    @objc var _compatTitleLineBreakMode: NSLineBreakMode {
        get { buttonRecord.lineBreakMode }
        set { buttonRecord.lineBreakMode = newValue; setNeedsDisplay() }
    }

    /// The title shadow's offset; kept, as title shadows are not drawn yet.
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

    /// Kept; shadows are not flipped.
    @objc var reversesTitleShadowWhenHighlighted: Bool {
        get { buttonRecord.reversesShadow }
        set { buttonRecord.reversesShadow = newValue }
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

    /// The title's place in the content, after the image.
    @objc(titleRectForContentRect:) func titleRect(forContentRect contentRect: CGRect) -> CGRect {
        let title = buttonRecord.titleSize(of: self)
        let image = buttonRecord.imageSize(of: self)
        return buttonRecord.layout(for: self).titleRect(content: Box(contentRect), titleWidth: Double(title.width),
                                                         titleHeight: Double(title.height), imageWidth: Double(image.width)).cgRect
    }

    /// The image's place in the content, before the title.
    @objc(imageRectForContentRect:) func imageRect(forContentRect contentRect: CGRect) -> CGRect {
        let title = buttonRecord.titleSize(of: self)
        let image = buttonRecord.imageSize(of: self)
        return buttonRecord.layout(for: self).imageRect(content: Box(contentRect), imageWidth: Double(image.width),
                                                         imageHeight: Double(image.height), titleWidth: Double(title.width)).cgRect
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
    var menu: UIMenu?
    var changesSelection = false
    var contentInsets = UIEdgeInsets()
    var titleInsets = UIEdgeInsets()
    var imageInsets = UIEdgeInsets()
    var reversesShadow = false
    var adjustsWhenHighlighted = true
    var adjustsWhenDisabled = true
    var showsTouch = false
    var font: UIFont?
    var lineBreakMode = NSLineBreakMode.byTruncatingMiddle
    var shadowOffset = CGSize.zero

    /// The title font in use.
    var titleFont: UIFont { font ?? UIFont.systemFont(ofSize: type == .custom ? 18 : 15) }

    /// The title color a state has when none is set: white for a custom button, the tint for others, and the tint
    /// turned gray and faded when disabled.
    /// QUIRK: a disabled system button's title is the tint's gray, as a dimmed tint has, at 0.45 opacity; observed as
    /// white 0.524 for the default tint and 0.509 for red on Mac Catalyst 27.0, pinned by runControlTintTests.
    func defaultTitleColor(state: UInt, tint: UIColor) -> UIColor {
        if type == .custom { return .white }
        guard ControlFlags.disabledBit & state != 0 else { return tint }
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        tint.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        let gray = ViewInsets.dimmed(red: Double(red), green: Double(green), blue: Double(blue), alpha: Double(alpha))
        return UIColor(white: CGFloat(gray.white), alpha: 0.45)
    }

    /// The text shown in a state.
    func text(of button: UIButton) -> NSAttributedString? {
        if let configuration { return configuration.attributedTitle }
        if let attributed = button.currentAttributedTitle { return attributed }
        guard let title = button.currentTitle, !title.isEmpty else { return nil }
        return NSAttributedString(string: title, attributes: [.font: titleFont, .foregroundColor: button.currentTitleColor])
    }

    /// The title's size, rounded up.
    func titleSize(of button: UIButton) -> CGSize {
        guard let text = text(of: button) else { return .zero }
        let size = text.size()
        return CGSize(width: ceil(size.width), height: ceil(size.height))
    }

    /// The image's size.
    func imageSize(of button: UIButton) -> CGSize {
        (configuration?.image ?? button.currentImage)?.size ?? .zero
    }

    /// The layout of the title and image, from the button's alignments and insets.
    func layout(for button: UIButton) -> ButtonLayout {
        let rtl = false
        let horizontal = ContentAlignment.effective(button.contentHorizontalAlignment.rawValue, rightToLeft: rtl)
        var content = edges(contentInsets)
        if configuration == nil {
            content.top += Double(ButtonRecord.titlePadding)
            content.bottom += Double(ButtonRecord.titlePadding)
        } else if let insets = configuration?.contentInsets {
            content = EdgeInsets(top: Double(insets.top), left: Double(insets.leading), bottom: Double(insets.bottom), right: Double(insets.trailing))
        }
        return ButtonLayout(horizontalAlignment: horizontal, verticalAlignment: button.contentVerticalAlignment.rawValue,
                            contentInsets: content, titleInsets: edges(titleInsets), imageInsets: edges(imageInsets))
    }

    /// The size of the content with its insets: at least 30 wide, and with no title as tall as a line of the title font.
    func contentSize(of button: UIButton) -> CGSize {
        let title = titleSize(of: button)
        let image = imageSize(of: button)
        let height = title.height > 0 || configuration != nil ? title.height : ceil(titleFont.lineHeight)
        let size = layout(for: button).fittingSize(titleWidth: Double(title.width), titleHeight: Double(height),
                                                   imageWidth: Double(image.width), imageHeight: Double(image.height))
        return CGSize(width: max(CGFloat(size.width), ButtonRecord.minimumWidth), height: CGFloat(size.height))
    }

    /// Draws a button.
    func draw(_ button: UIButton, in ctx: CGContext) {
        let bounds = button.bounds
        if var configuration {
            if automaticallyUpdates { configuration = configuration.updatedConfiguration(for: button) }
            let background = configuration.background
            let color = background.resolvedBackgroundColor(forTintColor: button.tintColor)
            let radius = configuration.cornerStyle == .capsule ? bounds.height / 2 : background.cornerRadius
            ControlDrawing.fill(bounds, radius: radius, color: color, in: ctx)
        } else if let backgroundImage = button.currentBackgroundImage {
            backgroundImage.draw(in: button.backgroundRect(forBounds: bounds))
        }
        let content = button.contentRect(forBounds: bounds)
        if let image = imageSize(of: button) != .zero ? (configuration?.image ?? button.currentImage) : nil {
            let alpha: CGFloat = !button.isEnabled && adjustsWhenDisabled ? 0.4 : (button.isHighlighted && adjustsWhenHighlighted ? 0.7 : 1)
            image.draw(in: button.imageRect(forContentRect: content), blendMode: .normal, alpha: alpha)
        }
        if let text = text(of: button) {
            if let configuration {
                let color = configuration.baseForegroundColor ?? ButtonConfigurationRecord.color(
                    for: configuration.configurationRecord.style.foregroundRole(enabled: button.isEnabled, highlighted: button.isHighlighted),
                    tint: button.tintColor)
                let styled = NSMutableAttributedString(attributedString: text)
                styled.addAttribute(.foregroundColor, value: color, range: NSRange(location: 0, length: styled.length))
                if styled.attribute(.font, at: 0, effectiveRange: nil) == nil {
                    styled.addAttribute(.font, value: UIFont.systemFont(ofSize: 17), range: NSRange(location: 0, length: styled.length))
                }
                styled.draw(in: button.titleRect(forContentRect: content))
            } else {
                text.draw(in: button.titleRect(forContentRect: content))
            }
        }
    }

    /// Plain insets from UIKit's.
    private func edges(_ insets: UIEdgeInsets) -> EdgeInsets {
        EdgeInsets(top: Double(insets.top), left: Double(insets.left), bottom: Double(insets.bottom), right: Double(insets.right))
    }
}
