import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension __UIContentUnavailableImageProperties {
    /// The configuration's image, which is archived with its properties.
    @nonobjc final var shownImage: UIImage?
    @nonobjc final var symbolConfiguration: UIImage.SymbolConfiguration?
    @nonobjc final var tint: UIColor? = .secondaryLabel
    @nonobjc final var radius: CGFloat = 0
    @nonobjc final var maximum: CGSize = .zero
    @nonobjc final var ignoresInvertColors = false

    /// Makes properties with a symbol configuration of 48 points and the secondary label tint.
    override init() {
        symbolConfiguration = UIImage.SymbolConfiguration.configuration(pointSize: 48)
        super.init()
    }

    /// Reads the properties and the image.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        symbolConfiguration = coder.decodeObject(of: UIImage.SymbolConfiguration.self, forKey: "preferredSymbolConfiguration")
        super.init()
        shownImage = coder.decodeObject(of: UIImage.self, forKey: "image")
        tint = coder.decodeObject(of: UIColor.self, forKey: "tintColor")
        radius = coder.decodeDouble(forKey: "cornerRadius")
        maximum = coder.decodeCGSize(forKey: "maximumSize")
        ignoresInvertColors = coder.decodeBool(forKey: "accessibilityIgnoresInvertColors")
    }

    /// Writes the properties and the image.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(shownImage, forKey: "image")
        coder.encode(symbolConfiguration, forKey: "preferredSymbolConfiguration")
        coder.encode(tint, forKey: "tintColor")
        coder.encode(Double(radius), forKey: "cornerRadius")
        coder.encode(__NSStringFromCGSize(maximum), forKey: "maximumSize")
        coder.encode(ignoresInvertColors, forKey: "accessibilityIgnoresInvertColors")
    }

    /// Properties can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// A copy with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = __UIContentUnavailableImageProperties()
        made.shownImage = shownImage
        made.symbolConfiguration = symbolConfiguration
        made.tint = tint
        made.radius = radius
        made.maximum = maximum
        made.ignoresInvertColors = ignoresInvertColors
        return made
    }

    /// A copy for a configuration that has these properties: it keeps the configuration's image.
    @nonobjc final func copy(for present: __UIContentUnavailableImageProperties) -> __UIContentUnavailableImageProperties {
        let made = copy() as! __UIContentUnavailableImageProperties
        made.shownImage = present.shownImage
        return made
    }

    /// Equal when every value a program can read is, whatever the image.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? __UIContentUnavailableImageProperties else { return false }
        return other.symbolConfiguration == symbolConfiguration && other.tint == tint && other.radius == radius
            && other.maximum == maximum && other.ignoresInvertColors == ignoresInvertColors
    }

    /// A hash that agrees with equality.
    @objc public override var hash: Int { radius.hashValue ^ ignoresInvertColors.hashValue }

    /// The symbol configuration applied to a symbol image.
    @objc var preferredSymbolConfiguration: UIImage.SymbolConfiguration? {
        get { symbolConfiguration }
        set { symbolConfiguration = newValue }
    }

    /// The image's tint; nil for the view's.
    @objc var tintColor: UIColor? {
        get { tint }
        set { tint = newValue }
    }

    /// The radius of the image's corners.
    @objc var cornerRadius: CGFloat {
        get { radius }
        set { radius = newValue }
    }

    /// The largest size the image is shown at; zero for no limit.
    @objc var maximumSize: CGSize {
        get { maximum }
        set { maximum = newValue }
    }

    /// Whether the image keeps its colors when colors are inverted.
    @objc var accessibilityIgnoresInvertColors: Bool {
        get { ignoresInvertColors }
        set { ignoresInvertColors = newValue }
    }
}

@objc @implementation
extension __UIContentUnavailableTextProperties {
    /// The configuration's text, which is archived with its properties.
    @nonobjc final var plain: String?
    @nonobjc final var rich: NSAttributedString?
    /// The configuration's alignment, which is archived with both texts' properties.
    @nonobjc final var alignment = __UIContentUnavailableAlignment.center
    @nonobjc final var textFont: UIFont = .systemFont(ofSize: 15)
    @nonobjc final var textColor: UIColor = .secondaryLabel
    @nonobjc final var breakMode = NSLineBreakMode.byTruncatingTail
    @nonobjc final var lines = 0
    @nonobjc final var adjustsSize = false
    @nonobjc final var scaleFactor: CGFloat = 0
    @nonobjc final var tightens = false

    /// Makes properties for a secondary text: the system font of 15 points in the secondary label color.
    override init() {
        super.init()
    }

    /// Reads the properties and the text.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        plain = coder.decodeObject(of: NSString.self, forKey: "text") as String?
        rich = coder.decodeObject(of: NSAttributedString.self, forKey: "attributedText")
        alignment = __UIContentUnavailableAlignment(rawValue: coder.decodeInteger(forKey: "alignment")) ?? .center
        if let font = coder.decodeObject(of: UIFont.self, forKey: "font") { textFont = font }
        if let color = coder.decodeObject(of: UIColor.self, forKey: "color") { textColor = color }
        breakMode = NSLineBreakMode(rawValue: coder.decodeInteger(forKey: "lineBreakMode")) ?? .byTruncatingTail
        lines = coder.decodeInteger(forKey: "numberOfLines")
        adjustsSize = coder.decodeBool(forKey: "adjustsFontSizeToFitWidth")
        scaleFactor = coder.decodeDouble(forKey: "minimumScaleFactor")
        tightens = coder.decodeBool(forKey: "allowsDefaultTighteningForTruncation")
    }

    /// Writes the properties and the text.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(plain, forKey: "text")
        coder.encode(rich, forKey: "attributedText")
        coder.encode(alignment.rawValue, forKey: "alignment")
        coder.encode(textFont, forKey: "font")
        coder.encode(textColor, forKey: "color")
        coder.encode(breakMode.rawValue, forKey: "lineBreakMode")
        coder.encode(lines, forKey: "numberOfLines")
        coder.encode(adjustsSize, forKey: "adjustsFontSizeToFitWidth")
        coder.encode(Double(scaleFactor), forKey: "minimumScaleFactor")
        coder.encode(tightens, forKey: "allowsDefaultTighteningForTruncation")
    }

    /// Properties can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// A copy with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = __UIContentUnavailableTextProperties()
        made.plain = plain
        made.rich = rich
        made.alignment = alignment
        made.textFont = textFont
        made.textColor = textColor
        made.breakMode = breakMode
        made.lines = lines
        made.adjustsSize = adjustsSize
        made.scaleFactor = scaleFactor
        made.tightens = tightens
        return made
    }

    /// A copy for a configuration that has these properties: it keeps the configuration's text.
    @nonobjc final func copy(for present: __UIContentUnavailableTextProperties) -> __UIContentUnavailableTextProperties {
        let made = copy() as! __UIContentUnavailableTextProperties
        made.plain = present.plain
        made.rich = present.rich
        return made
    }

    /// Equal when every value a program can read is, and the alignment, whatever the text.
    /// QUIRK: the alignment belongs to the properties, so that ones taken before it was changed are not equal to those
    /// after, and give their alignment back to a configuration they are set on; observed on Mac Catalyst 27.0, pinned by
    /// runMadeConfigurationTests.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? __UIContentUnavailableTextProperties else { return false }
        return other.alignment == alignment && other.textFont.isEqual(textFont) && other.textColor.isEqual(textColor) && other.breakMode == breakMode
            && other.lines == lines && other.adjustsSize == adjustsSize && other.scaleFactor == scaleFactor && other.tightens == tightens
    }

    /// A hash that agrees with equality.
    @objc public override var hash: Int { lines ^ breakMode.rawValue }

    /// The text's font.
    @objc var font: UIFont {
        get { textFont }
        set { textFont = newValue }
    }

    /// The text's color.
    @objc var color: UIColor {
        get { textColor }
        set { textColor = newValue }
    }

    /// How lines too long for the width end.
    @objc var lineBreakMode: NSLineBreakMode {
        get { breakMode }
        set { breakMode = newValue }
    }

    /// The most lines shown; 0 for no limit.
    @objc var numberOfLines: Int {
        get { lines }
        set { lines = newValue }
    }

    /// Whether the font shrinks for the text to fit.
    @objc var adjustsFontSizeToFitWidth: Bool {
        get { adjustsSize }
        set { adjustsSize = newValue }
    }

    /// The smallest share of the font size the text shrinks to.
    @objc var minimumScaleFactor: CGFloat {
        get { scaleFactor }
        set { scaleFactor = newValue }
    }

    /// Whether letters may be drawn closer before the text is cut.
    @objc var allowsDefaultTighteningForTruncation: Bool {
        get { tightens }
        set { tightens = newValue }
    }
}

@objc @implementation
extension __UIContentUnavailableButtonProperties {
    /// The look of the button, which is archived with its properties.
    @nonobjc final var look = __UIButtonConfiguration.plain()
    @nonobjc final var action: UIAction?
    @nonobjc final var buttonMenu: UIMenu?
    @nonobjc final var enabledFlag = true
    @nonobjc final var buttonRole = UIButton.Role.normal

    /// Makes properties of an enabled button with no action or menu.
    override init() {
        super.init()
    }

    /// Reads the button's look, action, menu, flag and role.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        if let archived = coder.decodeObject(of: __UIButtonConfiguration.self, forKey: "configuration") { look = archived }
        action = coder.decodeObject(of: UIAction.self, forKey: "primaryAction")
        buttonMenu = coder.decodeObject(of: UIMenu.self, forKey: "menu")
        enabledFlag = coder.containsValue(forKey: "enabled") ? coder.decodeBool(forKey: "enabled") : true
        buttonRole = UIButton.Role(rawValue: coder.decodeInteger(forKey: "role")) ?? .normal
    }

    /// Writes the button's look, action, menu, flag and role.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(look, forKey: "configuration")
        coder.encode(action, forKey: "primaryAction")
        coder.encode(buttonMenu, forKey: "menu")
        coder.encode(enabledFlag, forKey: "enabled")
        coder.encode(buttonRole.rawValue, forKey: "role")
    }

    /// Properties can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// A copy with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = __UIContentUnavailableButtonProperties()
        made.look = look.copy() as! __UIButtonConfiguration
        made.action = action
        made.buttonMenu = buttonMenu
        made.enabledFlag = enabledFlag
        made.buttonRole = buttonRole
        return made
    }

    /// A copy for a configuration that has these properties: it keeps the look of the configuration's button.
    @nonobjc final func copy(for present: __UIContentUnavailableButtonProperties) -> __UIContentUnavailableButtonProperties {
        let made = copy() as! __UIContentUnavailableButtonProperties
        made.look = present.look
        return made
    }

    /// Equal when every value is, the look of the button among them.
    /// QUIRK: the look counts, though a program cannot read it from the properties; observed on Mac Catalyst 27.0,
    /// pinned by runMadeConfigurationTests.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? __UIContentUnavailableButtonProperties else { return false }
        return other.look.isEqual(look) && other.action == action && other.buttonMenu == buttonMenu && other.enabledFlag == enabledFlag && other.buttonRole == buttonRole
    }

    /// A hash that agrees with equality.
    @objc public override var hash: Int { enabledFlag.hashValue ^ buttonRole.rawValue }

    /// The action the button sends when tapped.
    @objc var primaryAction: UIAction? {
        get { action }
        set { action = newValue }
    }

    /// The menu the button shows.
    @objc var menu: UIMenu? {
        get { buttonMenu }
        set { buttonMenu = newValue }
    }

    /// Whether the button can be tapped.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { enabledFlag }
        set { enabledFlag = newValue }
    }

    /// What the button does, as its look shows it.
    @objc var role: UIButton.Role {
        get { buttonRole }
        set { buttonRole = newValue }
    }
}

@objc @implementation
extension __UIContentUnavailableConfiguration {
    @nonobjc final var style = 0
    @nonobjc final var imageStore = __UIContentUnavailableImageProperties()
    @nonobjc final var textStore = __UIContentUnavailableTextProperties()
    @nonobjc final var secondaryTextStore = __UIContentUnavailableTextProperties()
    @nonobjc final var buttonPropertiesStore = __UIContentUnavailableButtonProperties()
    @nonobjc final var secondaryButtonPropertiesStore = __UIContentUnavailableButtonProperties()
    @nonobjc final var preservedAxes = UIAxis.horizontal
    @nonobjc final var margins = NSDirectionalEdgeInsets(top: 16, leading: 32, bottom: 16, trailing: 32)
    @nonobjc final var paddings = ContentUnavailablePaddings()
    @nonobjc final var unsetMeasures: ContentUnavailableMeasures = []
    @nonobjc final var backgroundStore = __UIBackgroundConfiguration.clear()

    // The image, the texts, their alignment and the buttons are kept with their properties, where archives have them too.
    @nonobjc final var shownImage: UIImage? { get { imageStore.shownImage } set { imageStore.shownImage = newValue } }
    @nonobjc final var plainText: String? { get { textStore.plain } set { textStore.plain = newValue } }
    @nonobjc final var richText: NSAttributedString? { get { textStore.rich } set { textStore.rich = newValue } }
    @nonobjc final var plainSecondaryText: String? { get { secondaryTextStore.plain } set { secondaryTextStore.plain = newValue } }
    @nonobjc final var richSecondaryText: NSAttributedString? { get { secondaryTextStore.rich } set { secondaryTextStore.rich = newValue } }
    @nonobjc final var buttonStore: __UIButtonConfiguration { get { buttonPropertiesStore.look } set { buttonPropertiesStore.look = newValue } }
    @nonobjc final var alignmentValue: __UIContentUnavailableAlignment {
        get { textStore.alignment }
        set { textStore.alignment = newValue; secondaryTextStore.alignment = newValue }
    }
    @nonobjc final var secondaryButtonStore: __UIButtonConfiguration {
        get { secondaryButtonPropertiesStore.look }
        set { secondaryButtonPropertiesStore.look = newValue }
    }

    /// The parts, the style and the measures, as in `<UIContentUnavailableConfiguration: 0x…; text = "Loading…"; …>`.
    /// QUIRK: a part that is not there is left out, but for the buttons, which are then `none`; observed on Mac Catalyst
    /// 27.0, pinned by runMadeConfigurationTests.
    @objc public override var description: String {
        var parts: [String] = []
        if let shownImage { parts.append("image = \(shownImage)") }
        func add(_ name: String, _ store: __UIContentUnavailableTextProperties) {
            if let rich = store.rich { parts.append("\(name) = \(rich)") } else if let plain = store.plain { parts.append("\(name) = \"\(plain)\"") }
        }
        add("text", textStore)
        add("secondaryText", secondaryTextStore)
        for (name, look) in [("buttonProperties", buttonStore), ("secondaryButtonProperties", secondaryButtonStore)] {
            let shows = look.title != nil || look.attributedTitle != nil || look.image != nil
            parts.append("\(name) = \(shows ? look.description : "none")")
        }
        parts.append("Base Style = \(style == 1 ? "Loading" : style == 2 ? "Search" : "Empty")")
        switch preservedAxes {
        case []: break
        case .horizontal: parts.append("axesPreservingSuperviewLayoutMargins = [Horizontal]")
        case .vertical: parts.append("axesPreservingSuperviewLayoutMargins = [Vertical]")
        default: parts.append("axesPreservingSuperviewLayoutMargins = Both")
        }
        let edges = [margins.top, margins.leading, margins.bottom, margins.trailing]
        if edges.contains(where: { $0 != 0 }) {
            parts.append("directionalLayoutMargins = {\(edges.map { String(format: "%g", Double($0)) }.joined(separator: ", "))}")
        }
        for (name, padding) in [("imageToTextPadding", paddings.imageToText), ("textToSecondaryTextPadding", paddings.textToSecondaryText),
                                ("textToButtonPadding", paddings.textToButton), ("buttonToSecondaryButtonPadding", paddings.buttonToSecondaryButton)] {
            parts.append("\(name) = \(String(format: "%g", Double(padding)))")
        }
        parts.append("background = \(backgroundStore)")
        return "<\(NSStringFromClass(type(of: self))): \(addressText(self)); \(parts.joined(separator: "; "))>"
    }

    /// Makes a configuration with no margins, paddings, axes or parts.
    /// QUIRK: every number is 0, unlike an empty configuration's; observed on Mac Catalyst 27.0, pinned by
    /// runMadeConfigurationTests. The properties of the parts are there, where the system has none and forgets any text
    /// or image it is given.
    @objc override init() {
        super.init()
        preservedAxes = []
        margins = NSDirectionalEdgeInsets()
        paddings = ContentUnavailablePaddings(imageToText: 0, textToSecondaryText: 0, textToButton: 0, buttonToSecondaryButton: 0)
        unsetMeasures = .all
    }

    /// Makes a configuration with the values of a style, as observed on Mac Catalyst 27.0: the text
    /// is bold 22 points in the label color, the secondary text 15 points in the secondary label
    /// color; loading has a smaller indicator, closer to its text, which is 15 points in the
    /// secondary label color; search has a magnifying glass and texts saying nothing was found.
    @objc(initWithCompatStyle:) init(compatStyle: Int) {
        super.init()
        style = compatStyle
        textStore.textFont = .boldSystemFont(ofSize: 22)
        textStore.textColor = .label
        switch compatStyle {
        case 1:
            plainText = "Loading…"
            textStore.textFont = .systemFont(ofSize: 15)
            textStore.textColor = .secondaryLabel
            imageStore.symbolConfiguration = UIImage.SymbolConfiguration.configuration(pointSize: 32)
            paddings.imageToText = 8
        case 2:
            shownImage = UIImage(systemName: "magnifyingglass")
            plainText = "No Results"
            plainSecondaryText = "Check the spelling or try a new search."
        default:
            break
        }
    }

    /// Reads what `encode(with:)` writes.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        style = coder.decodeInteger(forKey: "defaultStyle")
        if let archived = coder.decodeObject(of: __UIContentUnavailableImageProperties.self, forKey: "imageProperties") { imageStore = archived }
        if let archived = coder.decodeObject(of: __UIContentUnavailableTextProperties.self, forKey: "textProperties") { textStore = archived }
        if let archived = coder.decodeObject(of: __UIContentUnavailableTextProperties.self, forKey: "secondaryTextProperties") { secondaryTextStore = archived }
        if let archived = coder.decodeObject(of: __UIContentUnavailableButtonProperties.self, forKey: "buttonProperties") { buttonPropertiesStore = archived }
        if let archived = coder.decodeObject(of: __UIContentUnavailableButtonProperties.self, forKey: "secondaryButtonProperties") {
            secondaryButtonPropertiesStore = archived
        }
        if let archived = coder.decodeObject(of: __UIBackgroundConfiguration.self, forKey: "background") { backgroundStore = archived }
        preservedAxes = UIAxis(rawValue: UInt(bitPattern: coder.decodeInteger(forKey: "axesPreservingSuperviewLayoutMargins")))
        margins = coder.decodeDirectionalEdgeInsets(forKey: "directionalLayoutMargins")
        paddings.imageToText = coder.decodeDouble(forKey: "imageToTextPadding")
        paddings.textToSecondaryText = coder.decodeDouble(forKey: "textToSecondaryTextPadding")
        paddings.textToButton = coder.decodeDouble(forKey: "textToButtonPadding")
        paddings.buttonToSecondaryButton = coder.decodeDouble(forKey: "buttonToSecondaryButtonPadding")
    }

    /// Writes the parts with their properties, the background, the margins and the paddings.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(style, forKey: "defaultStyle")
        coder.encode(imageStore, forKey: "imageProperties")
        coder.encode(textStore, forKey: "textProperties")
        coder.encode(secondaryTextStore, forKey: "secondaryTextProperties")
        coder.encode(buttonPropertiesStore, forKey: "buttonProperties")
        coder.encode(secondaryButtonPropertiesStore, forKey: "secondaryButtonProperties")
        coder.encode(backgroundStore, forKey: "background")
        coder.encode(Int(bitPattern: preservedAxes.rawValue), forKey: "axesPreservingSuperviewLayoutMargins")
        coder.encode(margins, forKey: "directionalLayoutMargins")
        coder.encode(Double(paddings.imageToText), forKey: "imageToTextPadding")
        coder.encode(Double(paddings.textToSecondaryText), forKey: "textToSecondaryTextPadding")
        coder.encode(Double(paddings.textToButton), forKey: "textToButtonPadding")
        coder.encode(Double(paddings.buttonToSecondaryButton), forKey: "buttonToSecondaryButtonPadding")
    }

    /// Configurations can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// A copy with the same values and copies of the property objects.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = __UIContentUnavailableConfiguration(compatStyle: 0)
        made.style = style
        made.imageStore = imageStore.copy() as! __UIContentUnavailableImageProperties
        made.textStore = textStore.copy() as! __UIContentUnavailableTextProperties
        made.secondaryTextStore = secondaryTextStore.copy() as! __UIContentUnavailableTextProperties
        made.buttonPropertiesStore = buttonPropertiesStore.copy() as! __UIContentUnavailableButtonProperties
        made.secondaryButtonPropertiesStore = secondaryButtonPropertiesStore.copy() as! __UIContentUnavailableButtonProperties
        made.preservedAxes = preservedAxes
        made.unsetMeasures = unsetMeasures
        made.margins = margins
        made.paddings = paddings
        made.backgroundStore = backgroundStore.copy() as! __UIBackgroundConfiguration
        return made
    }

    /// Equal when every value is.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? __UIContentUnavailableConfiguration else { return false }
        return other.shownImage == shownImage && other.imageStore.isEqual(imageStore) && other.plainText == plainText
            && other.richText == richText && other.textStore.isEqual(textStore) && other.plainSecondaryText == plainSecondaryText
            && other.richSecondaryText == richSecondaryText && other.secondaryTextStore.isEqual(secondaryTextStore)
            && other.buttonStore.isEqual(buttonStore) && other.buttonPropertiesStore.isEqual(buttonPropertiesStore)
            && other.secondaryButtonStore.isEqual(secondaryButtonStore)
            && other.secondaryButtonPropertiesStore.isEqual(secondaryButtonPropertiesStore)
            && other.alignmentValue == alignmentValue && other.preservedAxes == preservedAxes
            && other.margins.top == margins.top && other.margins.leading == margins.leading
            && other.margins.bottom == margins.bottom && other.margins.trailing == margins.trailing
            && other.paddings == paddings && other.backgroundStore.isEqual(backgroundStore)
    }

    /// A hash that agrees with equality.
    @objc public override var hash: Int { (plainText?.hashValue ?? 0) ^ (plainSecondaryText?.hashValue ?? 0) ^ alignmentValue.rawValue }

    /// A view showing the configuration.
    @objc func makeContentView() -> UIView & __UIContentView {
        UIContentUnavailableView(__configuration: self)
    }

    /// A copy for a state; the values do not change with the state.
    ///
    /// QUIRK: one made with `init` gets an empty configuration's margins, axes and paddings in place of its zeros, but for
    /// those it was given, zero too; observed by setting each of them on Mac Catalyst 27.0, pinned by
    /// runUpdatedConfigurationTests. The system's then has none of the texts and no alignment it was given either, as it
    /// forgets them from the start.
    @objc(updatedConfigurationForState:) func updatedConfiguration(for state: any __UIConfigurationState) -> Self {
        let made = copy() as! Self, unset = unsetMeasures, usual = ContentUnavailablePaddings()
        if unset.contains(.axes) { made.axesPreservingSuperviewLayoutMargins = .horizontal }
        if unset.contains(.margins) { made.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 16, leading: 32, bottom: 16, trailing: 32) }
        if unset.contains(.imageToText) { made.imageToTextPadding = usual.imageToText }
        if unset.contains(.textToSecondaryText) { made.textToSecondaryTextPadding = usual.textToSecondaryText }
        if unset.contains(.textToButton) { made.textToButtonPadding = usual.textToButton }
        if unset.contains(.buttonToSecondaryButton) { made.buttonToSecondaryButtonPadding = usual.buttonToSecondaryButton }
        return made
    }

    /// The image shown above the text.
    @objc var image: UIImage? {
        get { shownImage }
        set { shownImage = newValue }
    }

    /// How the image is shown.
    @objc var imageProperties: __UIContentUnavailableImageProperties { imageStore }

    /// The main text; setting it takes away the attributed text.
    @objc var text: String? {
        get { plainText ?? richText?.string }
        set { plainText = newValue; richText = nil }
    }

    /// The main text with attributes; setting it takes away the plain text.
    @objc var attributedText: NSAttributedString? {
        get { richText }
        set { richText = newValue; plainText = nil }
    }

    /// How the main text is shown.
    @objc var textProperties: __UIContentUnavailableTextProperties { textStore }

    /// The secondary text; setting it takes away the attributed secondary text.
    @objc var secondaryText: String? {
        get { plainSecondaryText ?? richSecondaryText?.string }
        set { plainSecondaryText = newValue; richSecondaryText = nil }
    }

    /// The secondary text with attributes; setting it takes away the plain one.
    @objc var secondaryAttributedText: NSAttributedString? {
        get { richSecondaryText }
        set { richSecondaryText = newValue; plainSecondaryText = nil }
    }

    /// How the secondary text is shown.
    @objc var secondaryTextProperties: __UIContentUnavailableTextProperties { secondaryTextStore }

    /// The first button; a plain button with nothing to show at first.
    @objc var button: __UIButtonConfiguration {
        get { buttonStore }
        set { buttonStore = newValue }
    }

    /// The first button's action, menu, state and role.
    @objc var buttonProperties: __UIContentUnavailableButtonProperties { buttonPropertiesStore }

    /// The second button; a plain button with nothing to show at first.
    @objc var secondaryButton: __UIButtonConfiguration {
        get { secondaryButtonStore }
        set { secondaryButtonStore = newValue }
    }

    /// The second button's action, menu, state and role.
    @objc var secondaryButtonProperties: __UIContentUnavailableButtonProperties { secondaryButtonPropertiesStore }

    /// How the parts line up; centred at first.
    @objc var alignment: __UIContentUnavailableAlignment {
        get { alignmentValue }
        set { alignmentValue = newValue }
    }

    /// The axes along which the superview's larger margins are kept; horizontal at first.
    @objc var axesPreservingSuperviewLayoutMargins: UIAxis {
        get { preservedAxes }
        set { preservedAxes = newValue; unsetMeasures.remove(.axes) }
    }

    /// The margins around the parts; 16 above and below and 32 at the sides at first.
    @objc var directionalLayoutMargins: NSDirectionalEdgeInsets {
        get { margins }
        set { margins = newValue; unsetMeasures.remove(.margins) }
    }

    /// The space between the image and the text; 15 at first, 8 for loading.
    @objc var imageToTextPadding: CGFloat {
        get { paddings.imageToText }
        set { paddings.imageToText = newValue; unsetMeasures.remove(.imageToText) }
    }

    /// The space between the text and the secondary text; 3 at first.
    @objc var textToSecondaryTextPadding: CGFloat {
        get { paddings.textToSecondaryText }
        set { paddings.textToSecondaryText = newValue; unsetMeasures.remove(.textToSecondaryText) }
    }

    /// The space between the texts and the first button; 20 at first.
    @objc var textToButtonPadding: CGFloat {
        get { paddings.textToButton }
        set { paddings.textToButton = newValue; unsetMeasures.remove(.textToButton) }
    }

    /// The space between the two buttons; 15 at first.
    @objc var buttonToSecondaryButtonPadding: CGFloat {
        get { paddings.buttonToSecondaryButton }
        set { paddings.buttonToSecondaryButton = newValue; unsetMeasures.remove(.buttonToSecondaryButton) }
    }

    /// The background behind the parts; clear at first.
    @objc var background: __UIBackgroundConfiguration {
        get { backgroundStore }
        set { backgroundStore = newValue }
    }
}

/// The measures of a content-unavailable configuration made with `init` that it was not given.
struct ContentUnavailableMeasures: OptionSet {
    let rawValue: Int
    static let axes = Self(rawValue: 1), margins = Self(rawValue: 2), imageToText = Self(rawValue: 4)
    static let textToSecondaryText = Self(rawValue: 8), textToButton = Self(rawValue: 16), buttonToSecondaryButton = Self(rawValue: 32)
    static let all = Self(rawValue: 63)
}

/// The spaces of a content-unavailable configuration, as observed on Mac Catalyst 27.0.
struct ContentUnavailablePaddings: Equatable {
    var imageToText: CGFloat = 15
    var textToSecondaryText: CGFloat = 3
    var textToButton: CGFloat = 20
    var buttonToSecondaryButton: CGFloat = 15

    /// The paddings as the layout takes them.
    var layout: ContentUnavailableLayout.Padding {
        .init(imageToText: imageToText, textToSecondaryText: textToSecondaryText, textToButton: textToButton,
              buttonToSecondaryButton: buttonToSecondaryButton)
    }
}

@objc @implementation
extension __UIContentUnavailableConfigurationState {
    @nonobjc final var traits: UITraitCollection?
    @nonobjc final var search: String?
    @nonobjc final var custom: [String: Any] = [:]

    /// Makes a state with a trait collection and no search text.
    @objc(initWithTraitCollection:) public required init(traitCollection: UITraitCollection) {
        traits = traitCollection
        super.init()
    }

    /// Makes a state with no traits; the current ones stand in until it is given some.
    /// QUIRK: such a state cannot be copied, nor read back from an archive; observed on Mac Catalyst 27.0, pinned by
    /// runMadeConfigurationTests.
    @objc override init() {
        super.init()
    }

    /// Reads the traits, the search text and the custom states; an archive with no traits gives no state.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        traits = coder.decodeObject(of: UITraitCollection.self, forKey: "traitCollection")
        guard traits != nil else { return nil }
        custom = coder.decodedCustomStates()
        search = coder.decodeObject(of: NSString.self, forKey: "searchText") as String?
    }

    /// The traits, the search text and the custom states.
    @objc public override var description: String {
        configurationStateDescription(self, traits: traits, search.map { ["searchText = \($0)"] } ?? [], custom: custom)
    }

    /// Writes the traits, the search text and the custom states.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(traits, forKey: "traitCollection")
        coder.encodeCustomStates(custom)
        coder.encode(search, forKey: "searchText")
    }

    /// States can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// A copy with the same traits, search text and custom states.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        guard let traits else { return raiseForStateWithoutTraits(self) }
        let made = type(of: self).init(traitCollection: traits)
        made.search = search
        made.custom = custom
        return made
    }

    /// Equal when the traits, search text and custom states are.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? __UIContentUnavailableConfigurationState else { return false }
        return other.search == search && other.traits == traits && NSDictionary(dictionary: other.custom).isEqual(to: custom)
    }

    /// A hash that agrees with equality.
    @objc public override var hash: Int { search?.hashValue ?? 0 }

    /// The view's traits.
    @objc var traitCollection: UITraitCollection {
        get { traits ?? UITraitCollection.current }
        set { traits = newValue }
    }

    /// The text searched for, when there is a search.
    @objc var searchText: String? {
        get { search }
        set { search = newValue }
    }

    /// The app's own state under a key, or nil.
    @objc(customStateForKey:) func customState(forKey key: UIConfigurationStateCustomKey) -> Any? { custom[key.rawValue] }

    /// Sets the app's own state under a key; nil takes it away.
    @objc(setCustomState:forKey:) func setCustom(_ customState: Any?, forKey key: UIConfigurationStateCustomKey) {
        custom[key.rawValue] = customState
    }

    /// The app's own state under a key, by subscript.
    @objc subscript(key: UIConfigurationStateCustomKey) -> Any? {
        get { custom[key.rawValue] }
        set { custom[key.rawValue] = newValue }
    }
}
