import UIKitPrivate
import Foundation
import CoreGraphics

// The Objective-C list content classes. Each keeps the Swift value of the same name, so both
// languages share one set of defaults, styles and state updates (`Overlay/ContentConfiguration.swift`).

@objc @implementation
extension __UIListContentImageProperties {
    @nonobjc final var value = UIListContentConfiguration.ImageProperties()

    /// Makes the properties a configuration starts with.
    @objc override init() {
        super.init()
    }

    /// Reads the sizes and corner radius; colors and symbol configurations are not archived.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        value.cornerRadius = CGFloat(coder.decodeDouble(forKey: "cornerRadius"))
        value.maximumSize = CGSize(width: coder.decodeDouble(forKey: "maximumWidth"), height: coder.decodeDouble(forKey: "maximumHeight"))
        value.reservedLayoutSize = CGSize(width: coder.decodeDouble(forKey: "reservedWidth"), height: coder.decodeDouble(forKey: "reservedHeight"))
        value.accessibilityIgnoresInvertColors = coder.decodeBool(forKey: "accessibilityIgnoresInvertColors")
    }

    /// Writes the sizes and corner radius.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(Double(value.cornerRadius), forKey: "cornerRadius")
        coder.encode(Double(value.maximumSize.width), forKey: "maximumWidth")
        coder.encode(Double(value.maximumSize.height), forKey: "maximumHeight")
        coder.encode(Double(value.reservedLayoutSize.width), forKey: "reservedWidth")
        coder.encode(Double(value.reservedLayoutSize.height), forKey: "reservedHeight")
        coder.encode(value.accessibilityIgnoresInvertColors, forKey: "accessibilityIgnoresInvertColors")
    }

    /// The properties can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// A copy whose values can change apart from these.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = __UIListContentImageProperties()
        made.value = value
        return made
    }

    /// Equal when every value is.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        (object as? __UIListContentImageProperties)?.value == value
    }

    /// A hash that agrees with equality.
    @objc public override var hash: Int { value.hashValue }

    /// The symbol configuration applied to a symbol image.
    @objc var preferredSymbolConfiguration: UIImage.SymbolConfiguration? {
        get { value.preferredSymbolConfiguration }
        set { value.preferredSymbolConfiguration = newValue }
    }

    /// The image's tint; nil for the view's.
    @objc var tintColor: UIColor? {
        get { value.tintColor }
        set { value.tintColor = newValue }
    }

    /// A transformer applied to the tint.
    @objc var tintColorTransformer: ((UIColor) -> UIColor)? {
        get { value.tintColorTransformer?.transform }
        set { value.tintColorTransformer = newValue.map(UIConfigurationColorTransformer.init) }
    }

    /// The tint the image is drawn in, given the view's.
    @objc(resolvedTintColorForTintColor:) func resolvedTintColor(forTintColor tintColor: UIColor) -> UIColor {
        value.resolvedTintColor(for: tintColor)
    }

    /// The color of the line around the image.
    @objc var strokeColor: UIColor? {
        get { value._strokeColor }
        set { value._strokeColor = newValue }
    }

    /// A transformer applied to the stroke color.
    @objc var strokeColorTransformer: ((UIColor) -> UIColor)? {
        get { value._strokeColorTransformer?.transform }
        set { value._strokeColorTransformer = newValue.map(UIConfigurationColorTransformer.init) }
    }

    /// The color the line around the image is drawn in, given the view's tint.
    @objc(resolvedStrokeColorForTintColor:) func resolvedStrokeColor(forTintColor tintColor: UIColor) -> UIColor {
        let color = value._strokeColor ?? tintColor
        return value._strokeColorTransformer?(color) ?? color
    }

    /// The width of the line around the image.
    @objc var strokeWidth: CGFloat {
        get { value._strokeWidth }
        set { value._strokeWidth = newValue }
    }

    /// The radius of the image's rounded corners.
    @objc var cornerRadius: CGFloat {
        get { value.cornerRadius }
        set { value.cornerRadius = newValue }
    }

    /// The largest the image is drawn.
    @objc var maximumSize: CGSize {
        get { value.maximumSize }
        set { value.maximumSize = newValue }
    }

    /// The space kept for the image.
    @objc var reservedLayoutSize: CGSize {
        get { value.reservedLayoutSize }
        set { value.reservedLayoutSize = newValue }
    }

    /// Whether inverting colors leaves the image alone.
    @objc var accessibilityIgnoresInvertColors: Bool {
        get { value.accessibilityIgnoresInvertColors }
        set { value.accessibilityIgnoresInvertColors = newValue }
    }
}

@objc @implementation
extension __UIListContentTextProperties {
    @nonobjc final var value = UIListContentConfiguration.TextProperties()

    /// Makes the properties a configuration's text starts with.
    @objc override init() {
        super.init()
    }

    /// Reads the layout values; fonts and colors are not archived.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        value.numberOfLines = coder.decodeInteger(forKey: "numberOfLines")
        value.lineBreakMode = NSLineBreakMode(rawValue: coder.decodeInteger(forKey: "lineBreakMode")) ?? .byTruncatingTail
        value.adjustsFontSizeToFitWidth = coder.decodeBool(forKey: "adjustsFontSizeToFitWidth")
        value.minimumScaleFactor = CGFloat(coder.decodeDouble(forKey: "minimumScaleFactor"))
    }

    /// Writes the layout values.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(value.numberOfLines, forKey: "numberOfLines")
        coder.encode(value.lineBreakMode.rawValue, forKey: "lineBreakMode")
        coder.encode(value.adjustsFontSizeToFitWidth, forKey: "adjustsFontSizeToFitWidth")
        coder.encode(Double(value.minimumScaleFactor), forKey: "minimumScaleFactor")
    }

    /// The properties can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// A copy whose values can change apart from these.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = __UIListContentTextProperties()
        made.value = value
        return made
    }

    /// Equal when every value is.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        (object as? __UIListContentTextProperties)?.value == value
    }

    /// A hash that agrees with equality.
    @objc public override var hash: Int { value.hashValue }

    /// The font.
    @objc var font: UIFont {
        get { value.font }
        set { value.font = newValue }
    }

    /// The color.
    @objc var color: UIColor {
        get { value.color }
        set { value.color = newValue }
    }

    /// A transformer applied to the color.
    @objc var colorTransformer: ((UIColor) -> UIColor)? {
        get { value.colorTransformer?.transform }
        set { value.colorTransformer = newValue.map(UIConfigurationColorTransformer.init) }
    }

    /// The color the text is drawn in.
    @objc func resolvedColor() -> UIColor { value.resolvedColor() }

    /// How lines line up.
    @objc var alignment: __UIListContentTextAlignment {
        get {
            switch value.alignment {
            case .natural: return .natural
            case .center: return .center
            case .justified: return .justified
            }
        }
        set {
            switch newValue {
            case .center: value.alignment = .center
            case .justified: value.alignment = .justified
            default: value.alignment = .natural
            }
        }
    }

    /// How the text breaks and truncates.
    @objc var lineBreakMode: NSLineBreakMode {
        get { value.lineBreakMode }
        set { value.lineBreakMode = newValue }
    }

    /// The most lines shown.
    @objc var numberOfLines: Int {
        get { value.numberOfLines }
        set { value.numberOfLines = newValue }
    }

    /// Whether the font shrinks to fit.
    @objc var adjustsFontSizeToFitWidth: Bool {
        get { value.adjustsFontSizeToFitWidth }
        set { value.adjustsFontSizeToFitWidth = newValue }
    }

    /// The smallest scale the font shrinks to.
    @objc var minimumScaleFactor: CGFloat {
        get { value.minimumScaleFactor }
        set { value.minimumScaleFactor = newValue }
    }

    /// Whether letters tighten before truncating.
    @objc var allowsDefaultTighteningForTruncation: Bool {
        get { value.allowsDefaultTighteningForTruncation }
        set { value.allowsDefaultTighteningForTruncation = newValue }
    }

    /// Whether the font follows the content size category.
    @objc var adjustsFontForContentSizeCategory: Bool {
        get { value.adjustsFontForContentSizeCategory }
        set { value.adjustsFontForContentSizeCategory = newValue }
    }

    /// How the letters are cased.
    @objc var transform: __UIListContentTextTransform {
        get {
            switch value.transform {
            case .none: return .none
            case .uppercase: return .uppercase
            case .lowercase: return .lowercase
            case .capitalized: return .capitalized
            }
        }
        set {
            switch newValue {
            case .uppercase: value.transform = .uppercase
            case .lowercase: value.transform = .lowercase
            case .capitalized: value.transform = .capitalized
            default: value.transform = .none
            }
        }
    }

    /// Whether pointing at truncated text shows it whole.
    @objc var showsExpansionTextWhenTruncated: Bool {
        get { value._showsExpansionTextWhenTruncated }
        set { value._showsExpansionTextWhenTruncated = newValue }
    }
}

@objc @implementation
extension __UIListContentConfiguration {
    @nonobjc final var base = UIListContentConfiguration.cell()
    @nonobjc final let imagePropertiesObject = __UIListContentImageProperties()
    @nonobjc final let textPropertiesObject = __UIListContentTextProperties()
    @nonobjc final let secondaryTextPropertiesObject = __UIListContentTextProperties()

    /// Makes a cell's content; the class factories start from it.
    @objc override init() {
        super.init()
        take(base)
    }

    /// Reads the texts and layout values; images and fonts are not archived.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        take(base)
        base.text = coder.decodeObject(of: NSString.self, forKey: "text") as String?
        base.secondaryText = coder.decodeObject(of: NSString.self, forKey: "secondaryText") as String?
        base.prefersSideBySideTextAndSecondaryText = coder.decodeBool(forKey: "prefersSideBySideTextAndSecondaryText")
    }

    /// Writes the texts and layout values.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(base.text, forKey: "text")
        coder.encode(base.secondaryText, forKey: "secondaryText")
        coder.encode(base.prefersSideBySideTextAndSecondaryText, forKey: "prefersSideBySideTextAndSecondaryText")
    }

    /// Configurations can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// A copy whose values can change apart from this one.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = __UIListContentConfiguration()
        made.take(swiftValue)
        return made
    }

    /// Equal when every value is.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        (object as? __UIListContentConfiguration)?.swiftValue == swiftValue
    }

    /// A hash that agrees with equality.
    @objc public override var hash: Int { swiftValue.hashValue }

    /// Makes a list content view showing this content.
    @objc func makeContentView() -> UIView & __UIContentView {
        UIListContentView(configuration: swiftValue)
    }

    /// A copy adjusted for a state, as the Swift value adjusts.
    @objc(updatedConfigurationForState:) func updatedConfiguration(for state: any __UIConfigurationState) -> Self {
        let made = self.copy() as! Self
        made.take(swiftValue.updated(for: configurationState(state)))
        return made
    }

    /// Gives the configuration a factory's starting values; the factories in the `.m` call it.
    @objc(_compatApplyStyle:) func _compatApplyStyle(_ style: Int) {
        let styles: [() -> UIListContentConfiguration] = [
            UIListContentConfiguration.cell, UIListContentConfiguration.subtitleCell, UIListContentConfiguration.valueCell,
            UIListContentConfiguration.header, UIListContentConfiguration.footer,
            UIListContentConfiguration.prominentInsetGroupedHeader, UIListContentConfiguration.extraProminentInsetGroupedHeader,
            UIListContentConfiguration.accompaniedSidebarCell, UIListContentConfiguration.accompaniedSidebarSubtitleCell,
            UIListContentConfiguration.sidebarCell, UIListContentConfiguration.sidebarSubtitleCell,
            UIListContentConfiguration.plainHeader, UIListContentConfiguration.plainFooter,
            UIListContentConfiguration.groupedHeader, UIListContentConfiguration.groupedFooter,
            UIListContentConfiguration.sidebarHeader,
        ]
        take(styles.indices.contains(style) ? styles[style]() : .cell())
    }

    /// The image.
    @objc var image: UIImage? {
        get { base.image }
        set { base.image = newValue }
    }

    /// How the image is shown; changes to it change this configuration.
    @objc var imageProperties: __UIListContentImageProperties { imagePropertiesObject }

    /// The text.
    @objc var text: String? {
        get { base.text }
        set { base.text = newValue }
    }

    /// The attributed text.
    @objc var attributedText: NSAttributedString? {
        get { base.attributedText }
        set { base.attributedText = newValue }
    }

    /// How the text is shown; changes to it change this configuration.
    @objc var textProperties: __UIListContentTextProperties { textPropertiesObject }

    /// The secondary text.
    @objc var secondaryText: String? {
        get { base.secondaryText }
        set { base.secondaryText = newValue }
    }

    /// The secondary attributed text.
    @objc var secondaryAttributedText: NSAttributedString? {
        get { base.secondaryAttributedText }
        set { base.secondaryAttributedText = newValue }
    }

    /// How the secondary text is shown; changes to it change this configuration.
    @objc var secondaryTextProperties: __UIListContentTextProperties { secondaryTextPropertiesObject }

    /// The axes along which the superview's margins are kept.
    @objc var axesPreservingSuperviewLayoutMargins: UIAxis {
        get { base.axesPreservingSuperviewLayoutMargins }
        set { base.axesPreservingSuperviewLayoutMargins = newValue }
    }

    /// The margins around the content.
    @objc var directionalLayoutMargins: NSDirectionalEdgeInsets {
        get { base.directionalLayoutMargins }
        set { base.directionalLayoutMargins = newValue }
    }

    /// Whether the texts go side by side.
    @objc var prefersSideBySideTextAndSecondaryText: Bool {
        get { base.prefersSideBySideTextAndSecondaryText }
        set { base.prefersSideBySideTextAndSecondaryText = newValue }
    }

    /// The space between the image and the texts.
    @objc var imageToTextPadding: CGFloat {
        get { base.imageToTextPadding }
        set { base.imageToTextPadding = newValue }
    }

    /// The space between the texts side by side.
    @objc var textToSecondaryTextHorizontalPadding: CGFloat {
        get { base.textToSecondaryTextHorizontalPadding }
        set { base.textToSecondaryTextHorizontalPadding = newValue }
    }

    /// The space between the texts stacked.
    @objc var textToSecondaryTextVerticalPadding: CGFloat {
        get { base.textToSecondaryTextVerticalPadding }
        set { base.textToSecondaryTextVerticalPadding = newValue }
    }

    /// The opacity of the content.
    @objc var alpha: CGFloat {
        get { base._alpha }
        set { base._alpha = newValue }
    }
}

extension __UIListContentConfiguration {
    /// The Swift value of the configuration, with its property objects' values.
    @nonobjc var swiftValue: UIListContentConfiguration {
        var value = base
        value.imageProperties = imagePropertiesObject.value
        value.textProperties = textPropertiesObject.value
        value.secondaryTextProperties = secondaryTextPropertiesObject.value
        return value
    }

    /// Takes every value of a Swift configuration.
    @nonobjc func take(_ value: UIListContentConfiguration) {
        base = value
        imagePropertiesObject.value = value.imageProperties
        textPropertiesObject.value = value.textProperties
        secondaryTextPropertiesObject.value = value.secondaryTextProperties
    }

    /// An Objective-C configuration holding a Swift one.
    @nonobjc static func make(_ value: UIListContentConfiguration) -> __UIListContentConfiguration {
        let made = __UIListContentConfiguration()
        made.take(value)
        return made
    }
}

/// The Swift state an Objective-C state holds, a cell's when it is one.
func configurationState(_ state: any __UIConfigurationState) -> any UIConfigurationState {
    if let cell = state as? __UICellConfigurationState { return UICellConfigurationState._unconditionallyBridgeFromObjectiveC(cell) }
    if let view = state as? __UIViewConfigurationState { return UIViewConfigurationState._unconditionallyBridgeFromObjectiveC(view) }
    var made = UIViewConfigurationState(traitCollection: state.traitCollection)
    made.isDisabled = false
    return made
}
