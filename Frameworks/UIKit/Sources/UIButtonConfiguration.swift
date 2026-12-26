import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension __UIButtonConfiguration {
    @nonobjc final let configurationRecord = ButtonConfigurationRecord()

    /// Makes a plain configuration.
    @objc public override init() {
        super.init()
        _compatApplyStyle(0)
    }

    /// Reads the title, subtitle, sizes and paddings; colors, images and transformers are not archived.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        _compatApplyStyle(coder.decodeInteger(forKey: "style"))
        let record = configurationRecord
        record.title = coder.decodeObject(of: NSString.self, forKey: "title") as String?
        record.subtitle = coder.decodeObject(of: NSString.self, forKey: "subtitle") as String?
        record.buttonSize = coder.decodeInteger(forKey: "buttonSize")
        record.cornerStyle = coder.decodeInteger(forKey: "cornerStyle")
        record.imagePadding = CGFloat(coder.decodeDouble(forKey: "imagePadding"))
        record.titlePadding = CGFloat(coder.decodeDouble(forKey: "titlePadding"))
        record.contentInsets = NSDirectionalEdgeInsets(
            top: CGFloat(coder.decodeDouble(forKey: "insetTop")), leading: CGFloat(coder.decodeDouble(forKey: "insetLeading")),
            bottom: CGFloat(coder.decodeDouble(forKey: "insetBottom")), trailing: CGFloat(coder.decodeDouble(forKey: "insetTrailing")))
    }

    /// Writes the style, title, subtitle, sizes and paddings.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        let record = configurationRecord
        coder.encode(record.style.rawValue, forKey: "style")
        coder.encode(record.title, forKey: "title")
        coder.encode(record.subtitle, forKey: "subtitle")
        coder.encode(record.buttonSize, forKey: "buttonSize")
        coder.encode(record.cornerStyle, forKey: "cornerStyle")
        coder.encode(Double(record.imagePadding), forKey: "imagePadding")
        coder.encode(Double(record.titlePadding), forKey: "titlePadding")
        coder.encode(Double(record.contentInsets.top), forKey: "insetTop")
        coder.encode(Double(record.contentInsets.leading), forKey: "insetLeading")
        coder.encode(Double(record.contentInsets.bottom), forKey: "insetBottom")
        coder.encode(Double(record.contentInsets.trailing), forKey: "insetTrailing")
    }

    /// Configurations can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// A copy whose values, background included, can change apart from this one.
    /// QUIRK: a copy is equal with the same hash, and has its own background object; observed on Mac Catalyst 27.0, pinned by runButtonTests.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = __UIButtonConfiguration()
        copy.configurationRecord.take(configurationRecord)
        return copy
    }

    /// Configurations are equal when every value is.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? __UIButtonConfiguration else { return false }
        return other === self || other.configurationRecord.matches(configurationRecord)
    }

    /// A hash that agrees with equality.
    @objc public override var hash: Int { (configurationRecord.title?.hashValue ?? 0) ^ configurationRecord.style.rawValue }

    /// Gives the configuration a style's starting values.
    /// QUIRK: every style starts with content insets of 7 and 12, an image padding of 0, a title padding of 1, the image leading, and a background described at ButtonStyle; observed on Mac Catalyst 27.0, pinned by runButtonTests.
    @objc(_compatApplyStyle:) func _compatApplyStyle(_ style: Int) {
        let record = configurationRecord
        let resolved = ButtonStyle(rawValue: style) ?? .plain
        record.style = resolved
        record.cornerStyle = resolved.cornerStyle
        record.automaticallyUpdateForSelection = resolved.updatesForSelection
        let background = __UIBackgroundConfiguration()
        background._compatApplyPreset(BackgroundPreset.button.rawValue)
        background.cornerRadius = CGFloat(resolved.backgroundCornerRadius)
        record.background = background
        record.setDefaultInsets()
    }

    /// A copy with the background color the button's state and the style call for.
    /// QUIRK: a color the program gave the background stays, in every state and over a base background color, and so does clear; nil is the tint color. Observed on Mac Catalyst 27.0, pinned by runBackgroundDrawingTests in Tests/BackgroundDrawingTests.swift.
    @objc(updatedConfigurationForButton:) func updatedConfiguration(for button: UIButton) -> Self {
        let copy = self.copy() as! Self
        let record = copy.configurationRecord
        let background = record.background.backgroundRecord
        guard !background.programSetColor else { return copy }
        if let base = record.baseBackgroundColor {
            background.backgroundColor = base
        } else {
            let role = record.style.backgroundRole(enabled: button.isEnabled, highlighted: button.isHighlighted)
            background.backgroundColor = ButtonConfigurationRecord.color(for: role, tint: button.tintColor)
        }
        return copy
    }

    /// The background.
    @objc var background: __UIBackgroundConfiguration {
        get { configurationRecord.background }
        set { configurationRecord.background = newValue }
    }

    /// The corner style.
    @objc var cornerStyle: __UIButtonConfigurationCornerStyle {
        get { __UIButtonConfigurationCornerStyle(rawValue: configurationRecord.cornerStyle) ?? .dynamic }
        set { configurationRecord.cornerStyle = newValue.rawValue }
    }

    /// The button size; setting it brings back that size's content insets.
    @objc var buttonSize: __UIButtonConfigurationSize {
        get { __UIButtonConfigurationSize(rawValue: configurationRecord.buttonSize) ?? .medium }
        set {
            configurationRecord.buttonSize = newValue.rawValue
            configurationRecord.setDefaultInsets()
        }
    }

    /// The Mac idiom style.
    @objc var macIdiomStyle: __UIButtonConfigurationMacIdiomStyle {
        get { __UIButtonConfigurationMacIdiomStyle(rawValue: configurationRecord.macIdiomStyle) ?? .automatic }
        set { configurationRecord.macIdiomStyle = newValue.rawValue }
    }

    /// The title and image color.
    @objc var baseForegroundColor: UIColor? {
        get { configurationRecord.baseForegroundColor }
        set { configurationRecord.baseForegroundColor = newValue }
    }

    /// The color behind the content.
    @objc var baseBackgroundColor: UIColor? {
        get { configurationRecord.baseBackgroundColor }
        set { configurationRecord.baseBackgroundColor = newValue }
    }

    /// The image.
    @objc var image: UIImage? {
        get { configurationRecord.image }
        set { configurationRecord.image = newValue }
    }

    /// The image color's transformer.
    @objc var imageColorTransformer: ((UIColor) -> UIColor)? {
        get { configurationRecord.imageColorTransformer }
        set { configurationRecord.imageColorTransformer = newValue }
    }

    /// The symbol configuration for the image.
    @objc var preferredSymbolConfigurationForImage: UIImage.SymbolConfiguration? {
        get { configurationRecord.symbolConfiguration }
        set { configurationRecord.symbolConfiguration = newValue }
    }

    /// Whether a spinner shows in the image's place.
    @objc var showsActivityIndicator: Bool {
        get { configurationRecord.showsActivityIndicator }
        set { configurationRecord.showsActivityIndicator = newValue }
    }

    /// The spinner color's transformer.
    @objc var activityIndicatorColorTransformer: ((UIColor) -> UIColor)? {
        get { configurationRecord.activityIndicatorColorTransformer }
        set { configurationRecord.activityIndicatorColorTransformer = newValue }
    }

    /// The title; setting it replaces the attributed title.
    /// QUIRK: the plain and attributed titles replace each other, and the plain one reads the attributed one's text; observed on Mac Catalyst 27.0, pinned by runButtonTests.
    @objc var title: String? {
        get { configurationRecord.title ?? configurationRecord.attributedTitle?.string }
        set {
            configurationRecord.title = newValue
            configurationRecord.attributedTitle = nil
        }
    }

    /// The attributed title; setting it replaces the plain title.
    @objc var attributedTitle: NSAttributedString? {
        get { configurationRecord.attributedTitle ?? configurationRecord.title.map { NSAttributedString(string: $0) } }
        set {
            configurationRecord.attributedTitle = newValue?.copy() as? NSAttributedString
            configurationRecord.title = nil
        }
    }

    /// The title attributes' transformer.
    @objc var titleTextAttributesTransformer: (([NSAttributedString.Key: Any]) -> [NSAttributedString.Key: Any])? {
        get { configurationRecord.titleTransformer }
        set { configurationRecord.titleTransformer = newValue }
    }

    /// How a long title is cut.
    @objc var titleLineBreakMode: NSLineBreakMode {
        get { configurationRecord.titleLineBreakMode }
        set { configurationRecord.titleLineBreakMode = newValue }
    }

    /// The subtitle; setting it replaces the attributed subtitle.
    @objc var subtitle: String? {
        get { configurationRecord.subtitle ?? configurationRecord.attributedSubtitle?.string }
        set {
            configurationRecord.subtitle = newValue
            configurationRecord.attributedSubtitle = nil
        }
    }

    /// The attributed subtitle; setting it replaces the plain subtitle.
    @objc var attributedSubtitle: NSAttributedString? {
        get { configurationRecord.attributedSubtitle ?? configurationRecord.subtitle.map { NSAttributedString(string: $0) } }
        set {
            configurationRecord.attributedSubtitle = newValue?.copy() as? NSAttributedString
            configurationRecord.subtitle = nil
        }
    }

    /// The subtitle attributes' transformer.
    @objc var subtitleTextAttributesTransformer: (([NSAttributedString.Key: Any]) -> [NSAttributedString.Key: Any])? {
        get { configurationRecord.subtitleTransformer }
        set { configurationRecord.subtitleTransformer = newValue }
    }

    /// How a long subtitle is cut.
    @objc var subtitleLineBreakMode: NSLineBreakMode {
        get { configurationRecord.subtitleLineBreakMode }
        set { configurationRecord.subtitleLineBreakMode = newValue }
    }

    /// The menu mark.
    @objc var indicator: __UIButtonConfigurationIndicator {
        get { __UIButtonConfigurationIndicator(rawValue: configurationRecord.indicator) ?? .automatic }
        set { configurationRecord.indicator = newValue.rawValue }
    }

    /// The menu mark color's transformer.
    @objc var indicatorColorTransformer: ((UIColor) -> UIColor)? {
        get { configurationRecord.indicatorColorTransformer }
        set { configurationRecord.indicatorColorTransformer = newValue }
    }

    /// The symbol image's transition.
    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc var symbolContentTransition: UISymbolContentTransition? {
        get { configurationRecord.symbolContentTransition as? UISymbolContentTransition }
        set { configurationRecord.symbolContentTransition = newValue }
    }

    /// The space around the content.
    @objc var contentInsets: NSDirectionalEdgeInsets {
        get { configurationRecord.contentInsets }
        set { configurationRecord.contentInsets = newValue }
    }

    /// Brings back the button size's content insets.
    @objc func setDefaultContentInsets() {
        configurationRecord.setDefaultInsets()
    }

    /// The image's place next to the titles.
    @objc var imagePlacement: NSDirectionalRectEdge {
        get { configurationRecord.imagePlacement }
        set { configurationRecord.imagePlacement = newValue }
    }

    /// The space between image and titles.
    @objc var imagePadding: CGFloat {
        get { configurationRecord.imagePadding }
        set { configurationRecord.imagePadding = newValue }
    }

    /// The space between title and subtitle.
    @objc var titlePadding: CGFloat {
        get { configurationRecord.titlePadding }
        set { configurationRecord.titlePadding = newValue }
    }

    /// Where the titles line up.
    @objc var titleAlignment: __UIButtonConfigurationTitleAlignment {
        get { __UIButtonConfigurationTitleAlignment(rawValue: configurationRecord.titleAlignment) ?? .automatic }
        set { configurationRecord.titleAlignment = newValue.rawValue }
    }

    /// Whether the selection changes the colors.
    @objc var automaticallyUpdateForSelection: Bool {
        get { configurationRecord.automaticallyUpdateForSelection }
        set { configurationRecord.automaticallyUpdateForSelection = newValue }
    }
}

/// The values of a button configuration.
final class ButtonConfigurationRecord {
    var style = ButtonStyle.plain
    var background = __UIBackgroundConfiguration()
    var cornerStyle = 0
    var buttonSize = 0
    var macIdiomStyle = 0
    var baseForegroundColor: UIColor?
    var baseBackgroundColor: UIColor?
    var image: UIImage?
    var imageColorTransformer: ((UIColor) -> UIColor)?
    var symbolConfiguration: UIImage.SymbolConfiguration?
    var showsActivityIndicator = false
    var activityIndicatorColorTransformer: ((UIColor) -> UIColor)?
    var title: String?
    var attributedTitle: NSAttributedString?
    var titleTransformer: (([NSAttributedString.Key: Any]) -> [NSAttributedString.Key: Any])?
    var titleLineBreakMode = NSLineBreakMode.byWordWrapping
    var subtitle: String?
    var attributedSubtitle: NSAttributedString?
    var subtitleTransformer: (([NSAttributedString.Key: Any]) -> [NSAttributedString.Key: Any])?
    var subtitleLineBreakMode = NSLineBreakMode.byWordWrapping
    var indicator = 0
    var indicatorColorTransformer: ((UIColor) -> UIColor)?
    /// A `UISymbolContentTransition`, a class not every system the framework runs on has.
    var symbolContentTransition: NSObject?
    var contentInsets = NSDirectionalEdgeInsets()
    var imagePlacement = NSDirectionalRectEdge.leading
    var imagePadding: CGFloat = 0
    var titlePadding: CGFloat = 1
    var titleAlignment = 0
    var automaticallyUpdateForSelection = true

    /// Sets the content insets of the button size.
    func setDefaultInsets() {
        let insets = ButtonStyle.contentInsets(size: buttonSize)
        contentInsets = NSDirectionalEdgeInsets(top: CGFloat(insets.vertical), leading: CGFloat(insets.horizontal),
                                                bottom: CGFloat(insets.vertical), trailing: CGFloat(insets.horizontal))
    }

    /// Takes every value of another record, with a copy of its background.
    func take(_ other: ButtonConfigurationRecord) {
        style = other.style
        background = other.background.copy() as! __UIBackgroundConfiguration
        cornerStyle = other.cornerStyle
        buttonSize = other.buttonSize
        macIdiomStyle = other.macIdiomStyle
        baseForegroundColor = other.baseForegroundColor
        baseBackgroundColor = other.baseBackgroundColor
        image = other.image
        imageColorTransformer = other.imageColorTransformer
        symbolConfiguration = other.symbolConfiguration
        showsActivityIndicator = other.showsActivityIndicator
        activityIndicatorColorTransformer = other.activityIndicatorColorTransformer
        title = other.title
        attributedTitle = other.attributedTitle
        titleTransformer = other.titleTransformer
        titleLineBreakMode = other.titleLineBreakMode
        subtitle = other.subtitle
        attributedSubtitle = other.attributedSubtitle
        subtitleTransformer = other.subtitleTransformer
        subtitleLineBreakMode = other.subtitleLineBreakMode
        indicator = other.indicator
        indicatorColorTransformer = other.indicatorColorTransformer
        symbolContentTransition = other.symbolContentTransition
        contentInsets = other.contentInsets
        imagePlacement = other.imagePlacement
        imagePadding = other.imagePadding
        titlePadding = other.titlePadding
        titleAlignment = other.titleAlignment
        automaticallyUpdateForSelection = other.automaticallyUpdateForSelection
    }

    /// Whether another record has the same values; transformers compare by presence.
    func matches(_ other: ButtonConfigurationRecord) -> Bool {
        style == other.style && background.isEqual(other.background)
            && cornerStyle == other.cornerStyle && buttonSize == other.buttonSize && macIdiomStyle == other.macIdiomStyle
            && baseForegroundColor == other.baseForegroundColor && baseBackgroundColor == other.baseBackgroundColor
            && image === other.image && showsActivityIndicator == other.showsActivityIndicator
            && title == other.title && attributedTitle == other.attributedTitle
            && subtitle == other.subtitle && attributedSubtitle == other.attributedSubtitle
            && titleLineBreakMode == other.titleLineBreakMode && subtitleLineBreakMode == other.subtitleLineBreakMode
            && indicator == other.indicator && symbolContentTransition == other.symbolContentTransition
            && contentInsets.top == other.contentInsets.top && contentInsets.leading == other.contentInsets.leading
            && contentInsets.bottom == other.contentInsets.bottom && contentInsets.trailing == other.contentInsets.trailing
            && imagePlacement == other.imagePlacement && imagePadding == other.imagePadding
            && titlePadding == other.titlePadding && titleAlignment == other.titleAlignment
            && automaticallyUpdateForSelection == other.automaticallyUpdateForSelection
            && (titleTransformer == nil) == (other.titleTransformer == nil)
            && (imageColorTransformer == nil) == (other.imageColorTransformer == nil)
    }

    /// The color of a style's role for a tint.
    static func color(for role: ButtonStyle.ColorRole, tint: UIColor) -> UIColor {
        switch role {
        case .clear: return .clear
        case .tint(let alpha): return alpha == 1 ? tint : tint.withAlphaComponent(CGFloat(alpha))
        case .gray(let alpha): return UIColor(red: 120 / 255, green: 120 / 255, blue: 128 / 255, alpha: CGFloat(alpha))
        case .white: return .white
        case .disabledText: return UIColor(red: 60 / 255, green: 60 / 255, blue: 67 / 255, alpha: 0.3)
        }
    }
}
