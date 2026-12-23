import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension __UIContentUnavailableImageProperties {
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

    /// Reads the size, radius and flag; the tint and symbol configuration start as they do in a new one.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        symbolConfiguration = UIImage.SymbolConfiguration.configuration(pointSize: 48)
        super.init()
        radius = coder.decodeDouble(forKey: "cornerRadius")
        maximum = CGSize(width: coder.decodeDouble(forKey: "maximumWidth"), height: coder.decodeDouble(forKey: "maximumHeight"))
        ignoresInvertColors = coder.decodeBool(forKey: "accessibilityIgnoresInvertColors")
    }

    /// Writes the size, radius and flag.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(Double(radius), forKey: "cornerRadius")
        coder.encode(Double(maximum.width), forKey: "maximumWidth")
        coder.encode(Double(maximum.height), forKey: "maximumHeight")
        coder.encode(ignoresInvertColors, forKey: "accessibilityIgnoresInvertColors")
    }

    /// Properties can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// A copy with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = __UIContentUnavailableImageProperties()
        made.symbolConfiguration = symbolConfiguration
        made.tint = tint
        made.radius = radius
        made.maximum = maximum
        made.ignoresInvertColors = ignoresInvertColors
        return made
    }

    /// Equal when every value is.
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

    /// Reads the numbers and flags; the font and color start as they do in a new one.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        breakMode = NSLineBreakMode(rawValue: coder.decodeInteger(forKey: "lineBreakMode")) ?? .byTruncatingTail
        lines = coder.decodeInteger(forKey: "numberOfLines")
        adjustsSize = coder.decodeBool(forKey: "adjustsFontSizeToFitWidth")
        scaleFactor = coder.decodeDouble(forKey: "minimumScaleFactor")
        tightens = coder.decodeBool(forKey: "allowsDefaultTighteningForTruncation")
    }

    /// Writes the numbers and flags.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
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
        made.textFont = textFont
        made.textColor = textColor
        made.breakMode = breakMode
        made.lines = lines
        made.adjustsSize = adjustsSize
        made.scaleFactor = scaleFactor
        made.tightens = tightens
        return made
    }

    /// Equal when every value is.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? __UIContentUnavailableTextProperties else { return false }
        return other.textFont.isEqual(textFont) && other.textColor.isEqual(textColor) && other.breakMode == breakMode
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
    @nonobjc final var action: UIAction?
    @nonobjc final var buttonMenu: UIMenu?
    @nonobjc final var enabledFlag = true
    @nonobjc final var buttonRole = UIButton.Role.normal

    /// Makes properties of an enabled button with no action or menu.
    override init() {
        super.init()
    }

    /// Reads the flag and role; actions and menus are not archived.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        enabledFlag = coder.containsValue(forKey: "enabled") ? coder.decodeBool(forKey: "enabled") : true
        buttonRole = UIButton.Role(rawValue: coder.decodeInteger(forKey: "role")) ?? .normal
    }

    /// Writes the flag and role.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(enabledFlag, forKey: "enabled")
        coder.encode(buttonRole.rawValue, forKey: "role")
    }

    /// Properties can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// A copy with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = __UIContentUnavailableButtonProperties()
        made.action = action
        made.buttonMenu = buttonMenu
        made.enabledFlag = enabledFlag
        made.buttonRole = buttonRole
        return made
    }

    /// Equal when every value is.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? __UIContentUnavailableButtonProperties else { return false }
        return other.action == action && other.buttonMenu == buttonMenu && other.enabledFlag == enabledFlag && other.buttonRole == buttonRole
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

    /// The getter of `enabled`.
    @objc(isEnabled) final func enabledGetter() -> Bool { enabledFlag }
    /// Whether the button can be tapped.
    @objc(enabled) var isEnabled: Bool {
        get { enabledFlag }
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
    @nonobjc final var shownImage: UIImage?
    @nonobjc final var imageStore = __UIContentUnavailableImageProperties()
    @nonobjc final var plainText: String?
    @nonobjc final var richText: NSAttributedString?
    @nonobjc final var textStore = __UIContentUnavailableTextProperties()
    @nonobjc final var plainSecondaryText: String?
    @nonobjc final var richSecondaryText: NSAttributedString?
    @nonobjc final var secondaryTextStore = __UIContentUnavailableTextProperties()
    @nonobjc final var buttonStore = __UIButtonConfiguration.plain()
    @nonobjc final var buttonPropertiesStore = __UIContentUnavailableButtonProperties()
    @nonobjc final var secondaryButtonStore = __UIButtonConfiguration.plain()
    @nonobjc final var secondaryButtonPropertiesStore = __UIContentUnavailableButtonProperties()
    @nonobjc final var alignmentValue = __UIContentUnavailableAlignment.center
    @nonobjc final var preservedAxes = UIAxis.horizontal
    @nonobjc final var margins = NSDirectionalEdgeInsets(top: 16, leading: 32, bottom: 16, trailing: 32)
    @nonobjc final var paddings = ContentUnavailablePaddings()
    @nonobjc final var backgroundStore = __UIBackgroundConfiguration.clear()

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

    /// Reads the texts, alignment, margins and paddings; the rest starts as an empty configuration's.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        textStore.textFont = .boldSystemFont(ofSize: 22)
        textStore.textColor = .label
        style = coder.decodeInteger(forKey: "style")
        plainText = coder.decodeObject(of: NSString.self, forKey: "text") as String?
        plainSecondaryText = coder.decodeObject(of: NSString.self, forKey: "secondaryText") as String?
        alignmentValue = __UIContentUnavailableAlignment(rawValue: coder.decodeInteger(forKey: "alignment")) ?? .center
        margins = NSDirectionalEdgeInsets(top: coder.decodeDouble(forKey: "marginTop"), leading: coder.decodeDouble(forKey: "marginLeading"),
                                          bottom: coder.decodeDouble(forKey: "marginBottom"), trailing: coder.decodeDouble(forKey: "marginTrailing"))
        paddings.imageToText = coder.decodeDouble(forKey: "imageToTextPadding")
        paddings.textToSecondaryText = coder.decodeDouble(forKey: "textToSecondaryTextPadding")
        paddings.textToButton = coder.decodeDouble(forKey: "textToButtonPadding")
        paddings.buttonToSecondaryButton = coder.decodeDouble(forKey: "buttonToSecondaryButtonPadding")
    }

    /// Writes the texts, alignment, margins and paddings.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(style, forKey: "style")
        coder.encode(plainText, forKey: "text")
        coder.encode(plainSecondaryText, forKey: "secondaryText")
        coder.encode(alignmentValue.rawValue, forKey: "alignment")
        coder.encode(Double(margins.top), forKey: "marginTop")
        coder.encode(Double(margins.leading), forKey: "marginLeading")
        coder.encode(Double(margins.bottom), forKey: "marginBottom")
        coder.encode(Double(margins.trailing), forKey: "marginTrailing")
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
        made.shownImage = shownImage
        made.imageStore = imageStore.copy() as! __UIContentUnavailableImageProperties
        made.plainText = plainText
        made.richText = richText
        made.textStore = textStore.copy() as! __UIContentUnavailableTextProperties
        made.plainSecondaryText = plainSecondaryText
        made.richSecondaryText = richSecondaryText
        made.secondaryTextStore = secondaryTextStore.copy() as! __UIContentUnavailableTextProperties
        made.buttonStore = buttonStore.copy() as! __UIButtonConfiguration
        made.buttonPropertiesStore = buttonPropertiesStore.copy() as! __UIContentUnavailableButtonProperties
        made.secondaryButtonStore = secondaryButtonStore.copy() as! __UIButtonConfiguration
        made.secondaryButtonPropertiesStore = secondaryButtonPropertiesStore.copy() as! __UIContentUnavailableButtonProperties
        made.alignmentValue = alignmentValue
        made.preservedAxes = preservedAxes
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
    @objc(updatedConfigurationForState:) func updatedConfiguration(for state: any __UIConfigurationState) -> Self {
        copy() as! Self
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
        set { preservedAxes = newValue }
    }

    /// The margins around the parts; 16 above and below and 32 at the sides at first.
    @objc var directionalLayoutMargins: NSDirectionalEdgeInsets {
        get { margins }
        set { margins = newValue }
    }

    /// The space between the image and the text; 15 at first, 8 for loading.
    @objc var imageToTextPadding: CGFloat {
        get { paddings.imageToText }
        set { paddings.imageToText = newValue }
    }

    /// The space between the text and the secondary text; 3 at first.
    @objc var textToSecondaryTextPadding: CGFloat {
        get { paddings.textToSecondaryText }
        set { paddings.textToSecondaryText = newValue }
    }

    /// The space between the texts and the first button; 20 at first.
    @objc var textToButtonPadding: CGFloat {
        get { paddings.textToButton }
        set { paddings.textToButton = newValue }
    }

    /// The space between the two buttons; 15 at first.
    @objc var buttonToSecondaryButtonPadding: CGFloat {
        get { paddings.buttonToSecondaryButton }
        set { paddings.buttonToSecondaryButton = newValue }
    }

    /// The background behind the parts; clear at first.
    @objc var background: __UIBackgroundConfiguration {
        get { backgroundStore }
        set { backgroundStore = newValue }
    }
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
    @nonobjc final var traits: UITraitCollection
    @nonobjc final var search: String?
    @nonobjc final var custom: [String: Any] = [:]

    /// Makes a state with a trait collection and no search text.
    @objc(initWithTraitCollection:) public required init(traitCollection: UITraitCollection) {
        traits = traitCollection
        super.init()
    }

    /// Reads the search text; the traits are the current ones, as trait collections are not archived.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        traits = UITraitCollection.current
        super.init()
        search = coder.decodeObject(of: NSString.self, forKey: "searchText") as String?
    }

    /// Writes the search text.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(search, forKey: "searchText")
    }

    /// States can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// A copy with the same traits, search text and custom states.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = type(of: self).init(traitCollection: traits)
        made.search = search
        made.custom = custom
        return made
    }

    /// Equal when the traits, search text and custom states are.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? __UIContentUnavailableConfigurationState else { return false }
        return other.search == search && other.traits.isEqual(traits) && NSDictionary(dictionary: other.custom).isEqual(to: custom)
    }

    /// A hash that agrees with equality.
    @objc public override var hash: Int { search?.hashValue ?? 0 }

    /// The view's traits.
    @objc var traitCollection: UITraitCollection {
        get { traits }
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
