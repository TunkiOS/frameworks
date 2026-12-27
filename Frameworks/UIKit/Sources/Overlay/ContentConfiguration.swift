// List content configurations: the text, secondary text and image of a list
// cell, header or footer, with the styles the system starts them from. The
// styles' values were recorded from the system's UIKit on Mac Catalyst 27.0.
import Foundation
import UIKitPrivate

/// The colors list content starts from, as the system's label colors resolve
/// on Mac Catalyst in the light appearance.
enum _UIListContentColors {
  static let primary = UIColor(white: 0, alpha: 0.847)
  static let secondary = UIColor(white: 0, alpha: 0.498)
  static let tertiary = UIColor(white: 0, alpha: 0.259)
  static let quaternary = UIColor(white: 0, alpha: 0.098)
}

/// Whether two optional objects are equal by `isEqual(_:)`.
private func _sameObject(_ a: NSObject?, _ b: NSObject?) -> Swift.Bool {
  switch (a, b) {
  case (nil, nil): return true
  case let (a?, b?): return a.isEqual(b)
  default: return false
  }
}

/// The content of a list row, header or footer: an image, a text and a
/// secondary text, and how each is laid out.
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
public struct UIListContentConfiguration : UIKit.UIContentConfiguration, Swift.Hashable {
  /// How the image of list content is shown.
  public struct ImageProperties : Swift.Hashable {
    /// The symbol configuration applied to a symbol image.
    public var preferredSymbolConfiguration: UIImage.SymbolConfiguration? = nil
    /// The image's tint; nil for the view's.
    public var tintColor: UIColor? = nil
    /// A transformer applied to the tint.
    public var tintColorTransformer: UIKit.UIConfigurationColorTransformer? = nil
    /// The tint the image is drawn in, given the view's tint.
    public func resolvedTintColor(for tintColor: UIColor) -> UIColor {
      let color = self.tintColor ?? tintColor
      return tintColorTransformer?(color) ?? color
    }
    /// The radius of the image's rounded corners.
    public var cornerRadius: CoreFoundation.CGFloat = 0
    /// The largest the image is drawn; zero in a dimension leaves it free.
    public var maximumSize: CoreFoundation.CGSize = .zero
    /// The space kept for the image, even when it is smaller.
    public var reservedLayoutSize: CoreFoundation.CGSize = .zero
    /// Whether inverting colors for accessibility leaves the image alone.
    public var accessibilityIgnoresInvertColors: Swift.Bool = false
    var _strokeColor: UIColor? = UIColor(white: 0, alpha: 0)
    var _strokeColorTransformer: UIKit.UIConfigurationColorTransformer? = nil
    var _strokeWidth: CoreFoundation.CGFloat = 0
    /// The color of the line around the image.
    @available(iOS 18.0, tvOS 18.0, *)
    public var strokeColor: UIColor? {
      get { _strokeColor }
      set { _strokeColor = newValue }
    }
    /// A transformer applied to the stroke color.
    @available(iOS 18.0, tvOS 18.0, *)
    public var strokeColorTransformer: UIKit.UIConfigurationColorTransformer? {
      get { _strokeColorTransformer }
      set { _strokeColorTransformer = newValue }
    }
    /// The color the line around the image is drawn in, given the view's tint.
    @available(iOS 18.0, tvOS 18.0, *)
    public func resolvedStrokeColor(for tintColor: UIColor) -> UIColor {
      let color = _strokeColor ?? tintColor
      return _strokeColorTransformer?(color) ?? color
    }
    /// The width of the line around the image.
    @available(iOS 18.0, tvOS 18.0, *)
    public var strokeWidth: CoreFoundation.CGFloat {
      get { _strokeWidth }
      set { _strokeWidth = newValue }
    }
    /// The size to give `reservedLayoutSize` to reserve the system's standard
    /// space for an image in that dimension.
    public static let standardDimension: CoreFoundation.CGFloat = -.greatestFiniteMagnitude
    /// Equal when every property is; transformers count as equal when both
    /// are set or both are not.
    public static func == (a: UIKit.UIListContentConfiguration.ImageProperties, b: UIKit.UIListContentConfiguration.ImageProperties) -> Swift.Bool {
      _sameObject(a.preferredSymbolConfiguration, b.preferredSymbolConfiguration) && _sameObject(a.tintColor, b.tintColor)
        && (a.tintColorTransformer == nil) == (b.tintColorTransformer == nil)
        && a.cornerRadius == b.cornerRadius && a.maximumSize == b.maximumSize
        && a.reservedLayoutSize == b.reservedLayoutSize
        && a.accessibilityIgnoresInvertColors == b.accessibilityIgnoresInvertColors
        && _sameObject(a._strokeColor, b._strokeColor)
        && (a._strokeColorTransformer == nil) == (b._strokeColorTransformer == nil) && a._strokeWidth == b._strokeWidth
    }
    /// Hashes the sizes and flags.
    public func hash(into hasher: inout Swift.Hasher) {
      hasher.combine(cornerRadius)
      hasher.combine(maximumSize.width)
      hasher.combine(maximumSize.height)
      hasher.combine(reservedLayoutSize.width)
      hasher.combine(reservedLayoutSize.height)
      hasher.combine(accessibilityIgnoresInvertColors)
      hasher.combine(_strokeWidth)
    }
  }
  /// How a text of list content is shown.
  public struct TextProperties : Swift.Hashable {
    /// How lines of text line up.
    public enum TextAlignment : Swift.Hashable {
      /// By the writing direction.
      case natural
      /// Centered.
      case center
      /// Stretched to both edges.
      case justified
    }
    /// How the letters of a text are cased.
    public enum TextTransform : Swift.Hashable {
      /// As written.
      case none
      /// All capitals.
      case uppercase
      /// All lowercase.
      case lowercase
      /// Each word capitalized.
      case capitalized
    }
    /// The text's font.
    public var font: UIFont = UIFont.systemFont(ofSize: 17)
    /// The text's color.
    public var color: UIColor = _UIListContentColors.primary
    /// A transformer applied to the text's color.
    public var colorTransformer: UIKit.UIConfigurationColorTransformer? = nil
    /// The color the text is drawn in.
    public func resolvedColor() -> UIColor { colorTransformer?(color) ?? color }
    /// How lines of text line up.
    public var alignment: UIKit.UIListContentConfiguration.TextProperties.TextAlignment = .natural
    /// How lines that do not fit are broken or cut.
    public var lineBreakMode: NSLineBreakMode = .byTruncatingTail
    /// The most lines shown; zero for no limit.
    public var numberOfLines: Swift.Int = 0
    /// Whether the font shrinks to fit the width.
    public var adjustsFontSizeToFitWidth: Swift.Bool = false
    /// The smallest scale the font shrinks to.
    public var minimumScaleFactor: CoreFoundation.CGFloat = 0
    /// Whether letters are drawn closer before the text is cut.
    public var allowsDefaultTighteningForTruncation: Swift.Bool = false
    /// Whether the font follows the preferred content size.
    public var adjustsFontForContentSizeCategory: Swift.Bool = true
    var _showsExpansionTextWhenTruncated = true
    /// Whether text that is cut shows in full when the pointer rests on it.
    @available(macCatalyst 16.0, *)
    public var showsExpansionTextWhenTruncated: Swift.Bool {
      get { _showsExpansionTextWhenTruncated }
      set { _showsExpansionTextWhenTruncated = newValue }
    }
    /// How the text's letters are cased.
    public var transform: UIKit.UIListContentConfiguration.TextProperties.TextTransform = .none
    /// Equal when every property is; transformers count as equal when both
    /// are set or both are not.
    public static func == (a: UIKit.UIListContentConfiguration.TextProperties, b: UIKit.UIListContentConfiguration.TextProperties) -> Swift.Bool {
      a.font.isEqual(b.font) && a.color.isEqual(b.color) && (a.colorTransformer == nil) == (b.colorTransformer == nil)
        && a.alignment == b.alignment && a.lineBreakMode == b.lineBreakMode && a.numberOfLines == b.numberOfLines
        && a.adjustsFontSizeToFitWidth == b.adjustsFontSizeToFitWidth && a.minimumScaleFactor == b.minimumScaleFactor
        && a.allowsDefaultTighteningForTruncation == b.allowsDefaultTighteningForTruncation
        && a.adjustsFontForContentSizeCategory == b.adjustsFontForContentSizeCategory
        && a._showsExpansionTextWhenTruncated == b._showsExpansionTextWhenTruncated && a.transform == b.transform
    }
    /// Hashes the layout values.
    public func hash(into hasher: inout Swift.Hasher) {
      hasher.combine(alignment)
      hasher.combine(lineBreakMode)
      hasher.combine(numberOfLines)
      hasher.combine(transform)
    }
  }
  /// The style a configuration was made from, which decides how a state
  /// changes its colors.
  enum _Style {
    case cell, section, sidebar
  }
  var _style = _Style.cell
  /// The name of the style the configuration was made as, which its description gives.
  var _baseStyle = "Cell"
  /// The same content under another style's name.
  func _named(_ baseStyle: Swift.String) -> UIListContentConfiguration {
    var configuration = self
    configuration._baseStyle = baseStyle
    return configuration
  }
  /// The content of a plain list cell: text beside an image.
  public static func cell() -> UIKit.UIListContentConfiguration {
    var configuration = UIListContentConfiguration()
    configuration.secondaryTextProperties.font = UIFont.systemFont(ofSize: 15)
    configuration.secondaryTextProperties.color = _UIListContentColors.secondary
    return configuration
  }
  /// A cell whose secondary text sits under the text.
  public static func subtitleCell() -> UIKit.UIListContentConfiguration {
    var configuration = cell()
    configuration.textToSecondaryTextVerticalPadding = 0
    return configuration._named("Subtitle Cell")
  }
  /// A cell whose secondary text sits beside the text when it fits.
  public static func valueCell() -> UIKit.UIListContentConfiguration {
    var configuration = cell()
    configuration.secondaryTextProperties.font = UIFont.systemFont(ofSize: 17)
    configuration.prefersSideBySideTextAndSecondaryText = true
    return configuration._named("Value Cell")
  }
  /// The content of a section header.
  @available(iOS 18.0, tvOS 18.0, visionOS 2.0, *)
  public static func header() -> UIKit.UIListContentConfiguration { _sectionHeader()._named("Header") }
  /// The content of a section footer.
  @available(iOS 18.0, tvOS 18.0, visionOS 2.0, *)
  public static func footer() -> UIKit.UIListContentConfiguration { _sectionFooter()._named("Footer") }
  /// The content of a prominent header in an inset grouped list.
  @available(iOS 15.0, *)
  public static func prominentInsetGroupedHeader() -> UIKit.UIListContentConfiguration { _sectionHeader()._named("Grouped Header") }
  /// The content of a larger prominent header in an inset grouped list.
  @available(iOS 15.0, *)
  public static func extraProminentInsetGroupedHeader() -> UIKit.UIListContentConfiguration { _sectionHeader()._named("Grouped Header") }
  /// A sidebar cell in a split view's secondary column.
  public static func accompaniedSidebarCell() -> UIKit.UIListContentConfiguration { _sidebar(subtitle: false)._named("Accompanied Sidebar Cell") }
  /// A sidebar cell with a subtitle in a split view's secondary column.
  public static func accompaniedSidebarSubtitleCell() -> UIKit.UIListContentConfiguration { _sidebar(subtitle: true)._named("Accompanied Sidebar Subtitle Cell") }

  static func _sectionHeader() -> UIListContentConfiguration {
    var configuration = UIListContentConfiguration()
    configuration._style = .section
    configuration.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 10, leading: 8, bottom: 10, trailing: 8)
    for keyPath in [\UIListContentConfiguration.textProperties, \.secondaryTextProperties] {
      configuration[keyPath: keyPath].font = UIFont.systemFont(ofSize: 17, weight: .semibold)
      configuration[keyPath: keyPath].color = _UIListContentColors.secondary
      configuration[keyPath: keyPath]._showsExpansionTextWhenTruncated = false
    }
    return configuration
  }

  static func _sectionFooter() -> UIListContentConfiguration {
    var configuration = UIListContentConfiguration()
    configuration._style = .section
    configuration.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 8, leading: 8, bottom: 6, trailing: 8)
    for keyPath in [\UIListContentConfiguration.textProperties, \.secondaryTextProperties] {
      configuration[keyPath: keyPath].font = UIFont.systemFont(ofSize: 13)
      configuration[keyPath: keyPath].color = _UIListContentColors.secondary
      configuration[keyPath: keyPath]._showsExpansionTextWhenTruncated = false
    }
    return configuration
  }

  static func _sidebar(subtitle: Swift.Bool, header: Swift.Bool = false) -> UIListContentConfiguration {
    var configuration = UIListContentConfiguration()
    configuration._style = .sidebar
    let vertical: CoreFoundation.CGFloat = subtitle ? 4 : 11
    configuration.directionalLayoutMargins = NSDirectionalEdgeInsets(top: vertical, leading: 8, bottom: vertical, trailing: 8)
    configuration.imageToTextPadding = 10
    if subtitle { configuration.textToSecondaryTextVerticalPadding = 0 }
    for keyPath in [\UIListContentConfiguration.textProperties, \.secondaryTextProperties] {
      configuration[keyPath: keyPath].numberOfLines = 1
      configuration[keyPath: keyPath].adjustsFontSizeToFitWidth = true
      configuration[keyPath: keyPath].minimumScaleFactor = 0.9
      configuration[keyPath: keyPath].allowsDefaultTighteningForTruncation = true
    }
    configuration.secondaryTextProperties.font = UIFont.systemFont(ofSize: 13)
    configuration.secondaryTextProperties.color = _UIListContentColors.secondary
    if header {
      configuration.textProperties.font = UIFont.systemFont(ofSize: 17, weight: .medium)
      configuration.textProperties.color = _UIListContentColors.secondary
    }
    return configuration
  }

  /// The least height a row keeps for this content in an environment: set by the content's
  /// style and the idiom, never by the text, image or margins.
  public func _minimumHeight(for traitCollection: UITraitCollection) -> CoreFoundation.CGFloat {
    let style: ListContentMinimumHeight.Style
    switch _style {
    case .cell: style = .cell
    case .sidebar: style = .sidebar
    case .section: style = .section
    }
    let idiom = ListContentMinimumHeight.Idiom(rawValue: traitCollection.userInterfaceIdiom.rawValue) ?? .phone
    #if targetEnvironment(macCatalyst)
    let padScale = ListContentMinimumHeight.catalystPadScale
    #else
    let padScale: CoreFoundation.CGFloat = 1
    #endif
    return ListContentMinimumHeight.height(style: style, idiom: idiom, padScale: padScale)
  }

  /// A view that shows this content.
  @_Concurrency.MainActor public func makeContentView() -> any UIView & UIKit.UIContentView { UIListContentView(configuration: self) }
  /// The content as it shows in a state. Only a disabled state changes it: a
  /// cell dims the colors its style starts with (colors the program set stay),
  /// a header or footer dims its image, and a sidebar row fades to half.
  public func updated(for state: any UIKit.UIConfigurationState) -> UIKit.UIListContentConfiguration {
    guard (state as? UICellConfigurationState)?.isDisabled ?? (state as? UIViewConfigurationState)?.isDisabled ?? false else {
      return self
    }
    var configuration = self
    switch _style {
    case .sidebar:
      configuration._alpha = 0.5
      return configuration
    case .section:
      if configuration.imageProperties.tintColor == nil {
        configuration.imageProperties.tintColor = _UIListContentColors.tertiary
      }
      return configuration
    case .cell:
      break
    }
    if configuration.textProperties.color.isEqual(_UIListContentColors.primary) {
      configuration.textProperties.color = _UIListContentColors.tertiary
    }
    if configuration.secondaryTextProperties.color.isEqual(_UIListContentColors.secondary) {
      configuration.secondaryTextProperties.color = _UIListContentColors.quaternary
    }
    if configuration.imageProperties.tintColor == nil {
      configuration.imageProperties.tintColor = _UIListContentColors.tertiary
    }
    return configuration
  }
  /// The image shown.
  public var image: UIImage? = nil
  /// How the image is shown.
  public var imageProperties = UIKit.UIListContentConfiguration.ImageProperties()
  /// The main text; setting it clears the attributed text.
  public var text: Swift.String? = nil {
    didSet { if text != nil { attributedText = nil } }
  }
  /// The main text with attributes; setting it clears the plain text.
  public var attributedText: Foundation.NSAttributedString? = nil {
    didSet { if attributedText != nil { text = nil } }
  }
  /// How the main text is shown.
  public var textProperties = UIKit.UIListContentConfiguration.TextProperties()
  /// The secondary text; setting it clears the attributed secondary text.
  public var secondaryText: Swift.String? = nil {
    didSet { if secondaryText != nil { secondaryAttributedText = nil } }
  }
  /// The secondary text with attributes; setting it clears the plain one.
  public var secondaryAttributedText: Foundation.NSAttributedString? = nil {
    didSet { if secondaryAttributedText != nil { secondaryText = nil } }
  }
  /// How the secondary text is shown.
  public var secondaryTextProperties = UIKit.UIListContentConfiguration.TextProperties()
  /// The axes on which the view keeps its superview's margins.
  public var axesPreservingSuperviewLayoutMargins: UIKit.UIAxis = .horizontal
  /// The margins around the content.
  public var directionalLayoutMargins = NSDirectionalEdgeInsets(top: 15, leading: 16, bottom: 15, trailing: 8)
  /// Whether the two texts sit side by side when they fit.
  public var prefersSideBySideTextAndSecondaryText: Swift.Bool = false
  /// The space between the image and the text.
  public var imageToTextPadding: CoreFoundation.CGFloat = 16
  /// The space between the texts when they sit side by side.
  public var textToSecondaryTextHorizontalPadding: CoreFoundation.CGFloat = 8
  /// The space between the texts when one is under the other.
  public var textToSecondaryTextVerticalPadding: CoreFoundation.CGFloat = 4
  var _alpha: CoreFoundation.CGFloat = 1
  /// The content's opacity.
  @available(iOS 18.0, tvOS 18.0, visionOS 2.0, *)
  public var alpha: CoreFoundation.CGFloat {
    get { _alpha }
    set { _alpha = newValue }
  }
  /// Equal when every property is.
  public static func == (a: UIKit.UIListContentConfiguration, b: UIKit.UIListContentConfiguration) -> Swift.Bool {
    _sameObject(a.image, b.image) && a.imageProperties == b.imageProperties && a.text == b.text
      && _sameObject(a.attributedText, b.attributedText) && a.textProperties == b.textProperties
      && a.secondaryText == b.secondaryText && _sameObject(a.secondaryAttributedText, b.secondaryAttributedText)
      && a.secondaryTextProperties == b.secondaryTextProperties
      && a.axesPreservingSuperviewLayoutMargins == b.axesPreservingSuperviewLayoutMargins
      && a.directionalLayoutMargins == b.directionalLayoutMargins
      && a.prefersSideBySideTextAndSecondaryText == b.prefersSideBySideTextAndSecondaryText
      && a.imageToTextPadding == b.imageToTextPadding
      && a.textToSecondaryTextHorizontalPadding == b.textToSecondaryTextHorizontalPadding
      && a.textToSecondaryTextVerticalPadding == b.textToSecondaryTextVerticalPadding && a._alpha == b._alpha
  }
  /// Hashes the texts and the layout values.
  public func hash(into hasher: inout Swift.Hasher) {
    hasher.combine(text)
    hasher.combine(secondaryText)
    hasher.combine(textProperties)
    hasher.combine(secondaryTextProperties)
    hasher.combine(imageToTextPadding)
  }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UIListContentConfiguration {
  /// The content of a plain list's section header.
  @available(iOS, introduced: 14.0, deprecated: 18.0, renamed: "header")
  @available(tvOS, introduced: 14.0, deprecated: 18.0, renamed: "header")
  public static func plainHeader() -> UIKit.UIListContentConfiguration { _sectionHeader()._named("Plain Header") }
  /// The content of a plain list's section footer.
  @available(iOS, introduced: 14.0, deprecated: 18.0, renamed: "footer")
  @available(tvOS, introduced: 14.0, deprecated: 18.0, renamed: "footer")
  public static func plainFooter() -> UIKit.UIListContentConfiguration { _sectionFooter()._named("Plain Footer") }
  /// The content of a grouped list's section header.
  @available(iOS, introduced: 14.0, deprecated: 18.0, renamed: "header")
  @available(tvOS, introduced: 14.0, deprecated: 18.0, renamed: "header")
  public static func groupedHeader() -> UIKit.UIListContentConfiguration { _sectionHeader()._named("Grouped Header") }
  /// The content of a grouped list's section footer.
  @available(iOS, introduced: 14.0, deprecated: 18.0, renamed: "footer")
  @available(tvOS, introduced: 14.0, deprecated: 18.0, renamed: "footer")
  public static func groupedFooter() -> UIKit.UIListContentConfiguration { _sectionFooter()._named("Grouped Footer") }
  /// A sidebar cell.
  @available(iOS, introduced: 14.0, deprecated: 18.0, renamed: "cell")
  @available(tvOS, unavailable)
  public static func sidebarCell() -> UIKit.UIListContentConfiguration { _sidebar(subtitle: false)._named("Sidebar Cell") }
  /// A sidebar cell with a subtitle.
  @available(iOS, introduced: 14.0, deprecated: 18.0, renamed: "subtitleCell")
  @available(tvOS, unavailable)
  public static func sidebarSubtitleCell() -> UIKit.UIListContentConfiguration { _sidebar(subtitle: true)._named("Sidebar Subtitle Cell") }
  /// A sidebar section header.
  @available(iOS, introduced: 14.0, deprecated: 18.0, renamed: "header")
  public static func sidebarHeader() -> UIKit.UIListContentConfiguration { _sidebar(subtitle: false, header: true)._named("Sidebar Header") }
}
/// The address a description gives for an object.
private func _address(_ object: Swift.AnyObject) -> Swift.UInt {
  Swift.UInt(bitPattern: Swift.ObjectIdentifier(object))
}

// QUIRK: a list content value describes itself in one line, `<Name: address; field; …>`, under
// the name of its Objective-C class, with the fields `ListContentDescription` lists; its debug
// description is the same, and its mirror has no children, so no stored field shows. Observed
// with String(describing:), String(reflecting:) and Mirror(reflecting:) on the configurations of
// every style and on their image and text properties, on Mac Catalyst 27.0; pinned by
// runListContentReflectionTests and ListContentDescriptionTests. Two things the system prints are
// not reproduced: it names the three preset color transformers of an image (`Grayscale`,
// `Preferred Tint`, `Monochrome Tint`), where every transformer prints as `Custom` here, and the
// text properties read from a configuration that has a text start with that text.
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UIListContentConfiguration.ImageProperties : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  /// The properties in a line: the tint, and the others that are set.
  public var description: Swift.String {
    get {
      // QUIRK: the stroke is written when its width is above zero and its color is not the one the
      // properties start with, clear black in the gray color space, whatever the transformer.
      // Observed on Mac Catalyst 27.0 with the widths 1, 0.5, 1e-7, 0 and -1 and with the colors
      // nil, blue, `UIColor.clear`, black with its alpha set to 0, white with alpha 0, red with
      // alpha 0 and RGB black with alpha 0: of the transparent ones only the first two, which are
      // equal to the starting color, are left out. Pinned by runListContentReflectionTests.
      var stroke: ListContentDescription.Stroke? = nil
      if _strokeWidth > 0, !(_strokeColor?.isEqual(UIColor(white: 0, alpha: 0)) ?? false) {
        stroke = ListContentDescription.Stroke(
          color: _strokeColor?.description, transformer: _strokeColorTransformer == nil ? nil : "Custom", width: _strokeWidth)
      }
      return ListContentDescription.line(
        name: "UIListContentImageProperties", address: _address(__UIListContentImageProperties()),
        fields: ListContentDescription.imageProperties(
          symbolConfiguration: preferredSymbolConfiguration?.description, tintColor: tintColor?.description,
          tintTransformer: tintColorTransformer == nil ? nil : "Custom", cornerRadius: cornerRadius,
          reservedLayoutSize: (reservedLayoutSize.width, reservedLayoutSize.height),
          maximumSize: (maximumSize.width, maximumSize.height),
          ignoresInvertColors: accessibilityIgnoresInvertColors, stroke: stroke))
    }
  }
  /// The same as the description.
  public var debugDescription: Swift.String {
    get { description }
  }
  /// A mirror with no children.
  public var customMirror: Swift.Mirror {
    get { Swift.Mirror(self, children: [Swift.Mirror.Child]()) }
  }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UIListContentConfiguration.TextProperties : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  /// The properties in a line: the font, the color, the line limit, and the others that are set.
  public var description: Swift.String {
    get {
      let alignmentName: Swift.String?
      switch alignment {
      case .natural: alignmentName = nil
      case .center: alignmentName = "center"
      case .justified: alignmentName = "justified"
      }
      let transformName: Swift.String?
      switch transform {
      case .none: transformName = nil
      case .uppercase: transformName = "uppercase"
      case .lowercase: transformName = "lowercase"
      case .capitalized: transformName = "capitalized"
      }
      return ListContentDescription.line(
        name: "UIListContentTextProperties", address: _address(__UIListContentTextProperties()),
        fields: ListContentDescription.textProperties(
          font: font.description, color: color.description, hasColorTransformer: colorTransformer != nil,
          alignment: alignmentName, numberOfLines: numberOfLines, adjustsFontSizeToFitWidth: adjustsFontSizeToFitWidth,
          minimumScaleFactor: minimumScaleFactor, allowsDefaultTightening: allowsDefaultTighteningForTruncation,
          adjustsFontForContentSizeCategory: adjustsFontForContentSizeCategory,
          showsExpansionText: _showsExpansionTextWhenTruncated, transform: transformName))
    }
  }
  /// The same as the description.
  public var debugDescription: Swift.String {
    get { description }
  }
  /// A mirror with no children.
  public var customMirror: Swift.Mirror {
    get { Swift.Mirror(self, children: [Swift.Mirror.Child]()) }
  }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UIListContentConfiguration : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  /// The content in a line: the image and texts that are set, the style the configuration was
  /// made as, and its margins and paddings.
  public var description: Swift.String {
    get {
      ListContentDescription.line(
        name: "UIListContentConfiguration", address: _address(__UIListContentConfiguration.make(self)),
        fields: ListContentDescription.configuration(
          image: image?.description, text: text ?? attributedText?.string,
          secondaryText: secondaryText ?? secondaryAttributedText?.string, alpha: _alpha, baseStyle: _baseStyle,
          margins: (directionalLayoutMargins.top, directionalLayoutMargins.leading, directionalLayoutMargins.bottom, directionalLayoutMargins.trailing),
          preservesHorizontalMargins: axesPreservingSuperviewLayoutMargins.contains(.horizontal),
          preservesVerticalMargins: axesPreservingSuperviewLayoutMargins.contains(.vertical),
          prefersSideBySide: prefersSideBySideTextAndSecondaryText, imageToTextPadding: imageToTextPadding,
          horizontalTextPadding: textToSecondaryTextHorizontalPadding, verticalTextPadding: textToSecondaryTextVerticalPadding))
    }
  }
  /// The same as the description.
  public var debugDescription: Swift.String {
    get { description }
  }
  /// A mirror with no children.
  public var customMirror: Swift.Mirror {
    get { Swift.Mirror(self, children: [Swift.Mirror.Child]()) }
  }
}

/// The state of a view, for configurations to update against.
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
public struct UIViewConfigurationState : UIKit.UIConfigurationState, Swift.Hashable {
  /// The trait collection of the view the state is for.
  public var traitCollection: UITraitCollection
  /// Whether the view is disabled.
  public var isDisabled: Swift.Bool = false
  /// Whether the view is highlighted.
  public var isHighlighted: Swift.Bool = false
  /// Whether the view is selected.
  public var isSelected: Swift.Bool = false
  /// Whether the view has focus.
  public var isFocused: Swift.Bool = false
  var _isPinned = false
  /// Whether the view is pinned, as a section header at the top of a list.
  @available(iOS 15.0, tvOS 15.0, *)
  public var isPinned: Swift.Bool {
    get { _isPinned }
    set { _isPinned = newValue }
  }
  var _custom: [UIConfigurationStateCustomKey: Swift.AnyHashable] = [:]
  /// A value of the program's own; nil when none is set.
  public subscript(key: UIConfigurationStateCustomKey) -> Swift.AnyHashable? {
    get { _custom[key] }
    set { _custom[key] = newValue }
  }
  /// A state with nothing set, for a view with the given traits.
  public init(traitCollection: UITraitCollection) { self.traitCollection = traitCollection }
  /// Equal when the traits, flags and custom values are.
  public static func == (lhs: UIKit.UIViewConfigurationState, rhs: UIKit.UIViewConfigurationState) -> Swift.Bool {
    (lhs.traitCollection === rhs.traitCollection || lhs.traitCollection.isEqual(rhs.traitCollection)) && lhs.isDisabled == rhs.isDisabled && lhs.isHighlighted == rhs.isHighlighted && lhs.isSelected == rhs.isSelected && lhs.isFocused == rhs.isFocused && lhs._isPinned == rhs._isPinned && lhs._custom == rhs._custom
  }
  /// Hashes the flags.
  public func hash(into hasher: inout Swift.Hasher) {
    hasher.combine(isDisabled)
    hasher.combine(isHighlighted)
    hasher.combine(isSelected)
    hasher.combine(isFocused)
  }
}
/// The state of a list cell, for configurations to update against.
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
public struct UICellConfigurationState : UIKit.UIConfigurationState, Swift.Hashable {
  /// Where a cell is in being dragged.
  @available(iOS 14.0, *)
  public enum DragState : Swift.Hashable {
    /// Not being dragged.
    case none
    /// Lifting, at the start of a drag.
    case lifting
    /// Being dragged.
    case dragging
  }
  /// Where a cell is in having something dropped on it.
  @available(iOS 14.0, *)
  public enum DropState : Swift.Hashable {
    /// No drag is under way.
    case none
    /// A drag is under way, over something else.
    case notTargeted
    /// A drag is over the cell.
    case targeted
  }
  /// The trait collection of the view the state is for.
  public var traitCollection: UITraitCollection
  /// Whether the view is disabled.
  public var isDisabled: Swift.Bool = false
  /// Whether the view is highlighted.
  public var isHighlighted: Swift.Bool = false
  /// Whether the view is selected.
  public var isSelected: Swift.Bool = false
  /// Whether the view has focus.
  public var isFocused: Swift.Bool = false
  var _isPinned = false
  /// Whether the view is pinned, as a section header at the top of a list.
  @available(iOS 15.0, tvOS 15.0, *)
  public var isPinned: Swift.Bool {
    get { _isPinned }
    set { _isPinned = newValue }
  }
  var _custom: [UIConfigurationStateCustomKey: Swift.AnyHashable] = [:]
  /// A value of the program's own; nil when none is set.
  public subscript(key: UIConfigurationStateCustomKey) -> Swift.AnyHashable? {
    get { _custom[key] }
    set { _custom[key] = newValue }
  }
  /// A state with nothing set, for a view with the given traits.
  public init(traitCollection: UITraitCollection) { self.traitCollection = traitCollection }
  /// Whether the list is being edited.
  public var isEditing: Swift.Bool = false
  /// Whether the cell's children are shown.
  public var isExpanded: Swift.Bool = false
  /// Whether the cell is swiped to show its actions.
  public var isSwiped: Swift.Bool = false
  /// Whether the cell is being moved.
  public var isReordering: Swift.Bool = false
  /// Where the cell is in being dragged.
  public var cellDragState: UIKit.UICellConfigurationState.DragState = .none
  /// Where the cell is in having something dropped on it.
  public var cellDropState: UIKit.UICellConfigurationState.DropState = .none
  /// Equal when the traits, flags, drag states and custom values are.
  public static func == (lhs: UIKit.UICellConfigurationState, rhs: UIKit.UICellConfigurationState) -> Swift.Bool {
    (lhs.traitCollection === rhs.traitCollection || lhs.traitCollection.isEqual(rhs.traitCollection)) && lhs.isDisabled == rhs.isDisabled && lhs.isHighlighted == rhs.isHighlighted && lhs.isSelected == rhs.isSelected && lhs.isFocused == rhs.isFocused && lhs._isPinned == rhs._isPinned && lhs._custom == rhs._custom
      && lhs.isEditing == rhs.isEditing && lhs.isExpanded == rhs.isExpanded && lhs.isSwiped == rhs.isSwiped
      && lhs.isReordering == rhs.isReordering && lhs.cellDragState == rhs.cellDragState && lhs.cellDropState == rhs.cellDropState
  }
  /// Hashes the flags.
  public func hash(into hasher: inout Swift.Hasher) {
    hasher.combine(isDisabled)
    hasher.combine(isHighlighted)
    hasher.combine(isSelected)
    hasher.combine(isEditing)
    hasher.combine(cellDragState)
  }
}

/// Copies the flags shared by view and cell states into an Objective-C state.
private func _fill(_ object: __UIViewConfigurationState, traits: UITraitCollection, disabled: Swift.Bool, highlighted: Swift.Bool,
                   selected: Swift.Bool, focused: Swift.Bool, pinned: Swift.Bool, custom: [UIConfigurationStateCustomKey: Swift.AnyHashable]) {
  object.flags.disabled = disabled
  object.flags.highlighted = highlighted
  object.flags.selected = selected
  object.flags.focused = focused
  object.flags.pinned = pinned
  for (key, value) in custom { object.custom[key.rawValue] = value.base }
}

/// The custom states of an Objective-C state that Swift can hash.
private func _customStates(_ object: __UIViewConfigurationState) -> [UIConfigurationStateCustomKey: Swift.AnyHashable] {
  var result: [UIConfigurationStateCustomKey: Swift.AnyHashable] = [:]
  for (key, value) in object.custom {
    if let hashable = value as? Swift.AnyHashable { result[UIConfigurationStateCustomKey(rawValue: key)] = hashable }
  }
  return result
}

@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UIViewConfigurationState : Swift._ObjectiveCBridgeable {
  /// The Objective-C state with the same traits, flags and custom states.
  @_semantics("convertToObjectiveC") public func _bridgeToObjectiveC() -> __UIViewConfigurationState {
    let object = __UIViewConfigurationState(traitCollection: traitCollection)
    _fill(object, traits: traitCollection, disabled: isDisabled, highlighted: isHighlighted, selected: isSelected,
          focused: isFocused, pinned: _isPinned, custom: _custom)
    return object
  }
  /// The state an Objective-C state holds.
  public static func _forceBridgeFromObjectiveC(_ input: __UIViewConfigurationState, result: inout UIKit.UIViewConfigurationState?) {
    result = _unconditionallyBridgeFromObjectiveC(input)
  }
  /// The state an Objective-C state holds; it always bridges.
  public static func _conditionallyBridgeFromObjectiveC(_ input: __UIViewConfigurationState, result: inout UIKit.UIViewConfigurationState?) -> Swift.Bool {
    result = _unconditionallyBridgeFromObjectiveC(input)
    return true
  }
  /// The state an Objective-C state holds, or one with the current traits for nil.
  @_effects(readonly) public static func _unconditionallyBridgeFromObjectiveC(_ _state: __UIViewConfigurationState?) -> UIKit.UIViewConfigurationState {
    guard let object = _state else { return UIViewConfigurationState(traitCollection: UITraitCollection.current) }
    var state = UIViewConfigurationState(traitCollection: object.traitCollection)
    state.isDisabled = object.flags.disabled
    state.isHighlighted = object.flags.highlighted
    state.isSelected = object.flags.selected
    state.isFocused = object.flags.focused
    state._isPinned = object.flags.pinned
    state._custom = _customStates(object)
    return state
  }
  /// The Objective-C class a view state bridges to.
  public typealias _ObjectiveCType = __UIViewConfigurationState
}

@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UICellConfigurationState : Swift._ObjectiveCBridgeable {
  /// The Objective-C state with the same traits, flags and custom states.
  @_semantics("convertToObjectiveC") public func _bridgeToObjectiveC() -> __UICellConfigurationState {
    let object = __UICellConfigurationState(traitCollection: traitCollection)
    _fill(object, traits: traitCollection, disabled: isDisabled, highlighted: isHighlighted, selected: isSelected,
          focused: isFocused, pinned: _isPinned, custom: _custom)
    object.flags.editing = isEditing
    object.flags.expanded = isExpanded
    object.flags.swiped = isSwiped
    object.flags.reordering = isReordering
    object.flags.dragState = cellDragState == .none ? 0 : cellDragState == .lifting ? 1 : 2
    object.flags.dropState = cellDropState == .none ? 0 : cellDropState == .notTargeted ? 1 : 2
    return object
  }
  /// The state an Objective-C state holds.
  public static func _forceBridgeFromObjectiveC(_ input: __UICellConfigurationState, result: inout UIKit.UICellConfigurationState?) {
    result = _unconditionallyBridgeFromObjectiveC(input)
  }
  /// The state an Objective-C state holds; it always bridges.
  public static func _conditionallyBridgeFromObjectiveC(_ input: __UICellConfigurationState, result: inout UIKit.UICellConfigurationState?) -> Swift.Bool {
    result = _unconditionallyBridgeFromObjectiveC(input)
    return true
  }
  /// The state an Objective-C state holds, or one with the current traits for nil.
  @_effects(readonly) public static func _unconditionallyBridgeFromObjectiveC(_ _state: __UICellConfigurationState?) -> UIKit.UICellConfigurationState {
    guard let object = _state else { return UICellConfigurationState(traitCollection: UITraitCollection.current) }
    var state = UICellConfigurationState(traitCollection: object.traitCollection)
    state.isDisabled = object.flags.disabled
    state.isHighlighted = object.flags.highlighted
    state.isSelected = object.flags.selected
    state.isFocused = object.flags.focused
    state._isPinned = object.flags.pinned
    state._custom = _customStates(object)
    state.isEditing = object.flags.editing
    state.isExpanded = object.flags.expanded
    state.isSwiped = object.flags.swiped
    state.isReordering = object.flags.reordering
    state.cellDragState = [.none, .lifting, .dragging][min(max(object.flags.dragState, 0), 2)]
    state.cellDropState = [.none, .notTargeted, .targeted][min(max(object.flags.dropState, 0), 2)]
    return state
  }
  /// The Objective-C class a cell state bridges to.
  public typealias _ObjectiveCType = __UICellConfigurationState
}
