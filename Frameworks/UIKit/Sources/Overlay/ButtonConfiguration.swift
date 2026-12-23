// A button's configuration in Swift: a value type over the Objective-C
// configuration, copied before a change when another value shares it. The
// image reservation has no Objective-C counterpart to carry it, so it stays
// with the Swift value. Text attribute transformers become the Objective-C
// configuration's blocks, which take and give attribute dictionaries.
import Foundation

/// A function that changes the attributes of a configuration's title or subtitle.
@available(iOS 15.0, tvOS 15.0, *)
@available(watchOS, unavailable)
public struct UIConfigurationTextAttributesTransformer {
  /// The function.
  public let transform: (Foundation.AttributeContainer) -> Foundation.AttributeContainer
  /// A transformer that applies the function.
  public init(_ transform: @escaping (Foundation.AttributeContainer) -> Foundation.AttributeContainer) { self.transform = transform }
  /// The attributes the function makes of the input.
  public func callAsFunction(_ input: Foundation.AttributeContainer) -> Foundation.AttributeContainer { transform(input) }

  /// A transformer that runs an Objective-C configuration's block on the container's attributes.
  init(_block block: @escaping ([NSAttributedString.Key: Any]) -> [NSAttributedString.Key: Any]) {
    transform = { Foundation.AttributeContainer(_uiKit: block($0._uiKitAttributes)) }
  }

  /// The function as an Objective-C configuration's block.
  var _block: ([NSAttributedString.Key: Any]) -> [NSAttributedString.Key: Any] {
    let transform = self.transform
    return { transform(Foundation.AttributeContainer(_uiKit: $0))._uiKitAttributes }
  }
}

@available(iOS 15.0, tvOS 15.0, *)
extension Foundation.AttributeContainer {
  /// A container of the attributes in a dictionary that UIKit's scope knows.
  init(_uiKit attributes: [NSAttributedString.Key: Any]) {
    self = (try? Foundation.AttributeContainer(attributes, including: \.uiKit)) ?? Foundation.AttributeContainer()
  }

  /// The container's attributes as a dictionary keyed by attribute name.
  var _uiKitAttributes: [NSAttributedString.Key: Any] {
    let text = NSAttributedString(_uiKit: Foundation.AttributedString(" ", attributes: self))
    return text.length > 0 ? text.attributes(at: 0, effectiveRange: nil) : [:]
  }
}

@available(iOS 15.0, tvOS 15.0, *)
extension Foundation.AttributedString {
  /// The Swift string of an attributed string, keeping the attributes UIKit's scope knows.
  init(_uiKit text: NSAttributedString) {
    self = (try? Foundation.AttributedString(text, including: \.uiKit)) ?? Foundation.AttributedString(text.string)
  }
}

@available(iOS 15.0, tvOS 15.0, *)
extension NSAttributedString {
  /// The Objective-C string of an attributed string, keeping the attributes UIKit's scope knows.
  convenience init(_uiKit text: Foundation.AttributedString) {
    if let converted = try? NSAttributedString(text, including: \.uiKit) {
      self.init(attributedString: converted)
    } else {
      self.init(string: String(text.characters))
    }
  }
}

@available(iOS 15.0, tvOS 15.0, *)
@available(watchOS, unavailable)
extension UIButton {
  /// The look of a button: its style, colors, title, subtitle and image, and how they are placed.
  public struct Configuration : Swift.Hashable {
    /// How large the button is drawn.
    public enum Size {
      /// The smallest size.
      case mini
      /// A small size.
      case small
      /// The usual size.
      case medium
      /// The largest size.
      case large

      init(_ raw: __UIButtonConfigurationSize) {
        switch raw {
        case .mini: self = .mini
        case .small: self = .small
        case .large: self = .large
        default: self = .medium
        }
      }

      /// Whether two values are the same case.
      public static func == (a: UIButton.Configuration.Size, b: UIButton.Configuration.Size) -> Swift.Bool { a.objectiveC == b.objectiveC }
      /// Hashes the case.
      public func hash(into hasher: inout Swift.Hasher) { hasher.combine(objectiveC.rawValue) }
      /// The case's hash.
      public var hashValue: Swift.Int { objectiveC.rawValue.hashValue }

      var objectiveC: __UIButtonConfigurationSize {
        switch self {
        case .mini: return .mini
        case .small: return .small
        case .medium: return .medium
        case .large: return .large
        }
      }
    }

    /// How a title and subtitle line up with each other.
    public enum TitleAlignment {
      /// As the image's placement suits.
      case automatic
      /// Along the leading edge.
      case leading
      /// In the middle.
      case center
      /// Along the trailing edge.
      case trailing

      init(_ raw: __UIButtonConfigurationTitleAlignment) {
        switch raw {
        case .leading: self = .leading
        case .center: self = .center
        case .trailing: self = .trailing
        default: self = .automatic
        }
      }

      /// Whether two values are the same case.
      public static func == (a: UIButton.Configuration.TitleAlignment, b: UIButton.Configuration.TitleAlignment) -> Swift.Bool { a.objectiveC == b.objectiveC }
      /// Hashes the case.
      public func hash(into hasher: inout Swift.Hasher) { hasher.combine(objectiveC.rawValue) }
      /// The case's hash.
      public var hashValue: Swift.Int { objectiveC.rawValue.hashValue }

      var objectiveC: __UIButtonConfigurationTitleAlignment {
        switch self {
        case .automatic: return .automatic
        case .leading: return .leading
        case .center: return .center
        case .trailing: return .trailing
        }
      }
    }

    /// How round the background's corners are.
    public enum CornerStyle {
      /// The background's own corner radius, unchanged.
      case fixed
      /// A radius that follows the button's size.
      case dynamic
      /// A small radius.
      case small
      /// A medium radius.
      case medium
      /// A large radius.
      case large
      /// Half the height, for round ends.
      case capsule

      init(_ raw: __UIButtonConfigurationCornerStyle) {
        switch raw {
        case .fixed: self = .fixed
        case .small: self = .small
        case .medium: self = .medium
        case .large: self = .large
        case .capsule: self = .capsule
        default: self = .dynamic
        }
      }

      /// Whether two values are the same case.
      public static func == (a: UIButton.Configuration.CornerStyle, b: UIButton.Configuration.CornerStyle) -> Swift.Bool { a.objectiveC == b.objectiveC }
      /// Hashes the case.
      public func hash(into hasher: inout Swift.Hasher) { hasher.combine(objectiveC.rawValue) }
      /// The case's hash.
      public var hashValue: Swift.Int { objectiveC.rawValue.hashValue }

      var objectiveC: __UIButtonConfigurationCornerStyle {
        switch self {
        case .fixed: return .fixed
        case .dynamic: return .dynamic
        case .small: return .small
        case .medium: return .medium
        case .large: return .large
        case .capsule: return .capsule
        }
      }
    }

    /// The look on the Mac idiom.
    public enum MacIdiomStyle {
      /// The look the style calls for.
      case automatic
      /// With a border.
      case bordered
      /// Without a border.
      case borderless
      /// Without a border, in the tint color.
      case borderlessTinted

      init(_ raw: __UIButtonConfigurationMacIdiomStyle) {
        switch raw {
        case .bordered: self = .bordered
        case .borderless: self = .borderless
        case .borderlessTinted: self = .borderlessTinted
        default: self = .automatic
        }
      }

      /// Whether two values are the same case.
      public static func == (a: UIButton.Configuration.MacIdiomStyle, b: UIButton.Configuration.MacIdiomStyle) -> Swift.Bool { a.objectiveC == b.objectiveC }
      /// Hashes the case.
      public func hash(into hasher: inout Swift.Hasher) { hasher.combine(objectiveC.rawValue) }
      /// The case's hash.
      public var hashValue: Swift.Int { objectiveC.rawValue.hashValue }

      var objectiveC: __UIButtonConfigurationMacIdiomStyle {
        switch self {
        case .automatic: return .automatic
        case .bordered: return .bordered
        case .borderless: return .borderless
        case .borderlessTinted: return .borderlessTinted
        }
      }
    }

    /// The mark a button with a menu shows.
    @available(iOS 16.0, tvOS 16.0, *)
    public enum Indicator {
      /// The mark the button's menu calls for.
      case automatic
      /// No mark.
      case none
      /// An up and down chevron, for a menu that picks a value.
      case popup

      init(_ raw: __UIButtonConfigurationIndicator) {
        switch raw {
        case .none: self = .none
        case .popup: self = .popup
        default: self = .automatic
        }
      }

      /// Whether two values are the same case.
      public static func == (a: UIButton.Configuration.Indicator, b: UIButton.Configuration.Indicator) -> Swift.Bool { a.objectiveC == b.objectiveC }
      /// Hashes the case.
      public func hash(into hasher: inout Swift.Hasher) { hasher.combine(objectiveC.rawValue) }
      /// The case's hash.
      public var hashValue: Swift.Int { objectiveC.rawValue.hashValue }

      var objectiveC: __UIButtonConfigurationIndicator {
        switch self {
        case .automatic: return .automatic
        case .none: return .none
        case .popup: return .popup
        }
      }
    }

    var _object: __UIButtonConfiguration
    var _imageReservation: CoreFoundation.CGFloat = 0

    init(_object object: __UIButtonConfiguration) {
      _object = object
    }

    /// The Objective-C configuration, copied first when another value shares it.
    var _mutableObject: __UIButtonConfiguration {
      mutating get {
        if !isKnownUniquelyReferenced(&_object) {
          _object = _object.copy() as! __UIButtonConfiguration
        }
        return _object
      }
    }

    /// A configuration with no background.
    public static func plain() -> UIButton.Configuration { Configuration(_object: __UIButtonConfiguration.plain()) }
    /// A configuration with a light tint behind the content.
    public static func tinted() -> UIButton.Configuration { Configuration(_object: __UIButtonConfiguration.tinted()) }
    /// A configuration with a gray background.
    public static func gray() -> UIButton.Configuration { Configuration(_object: __UIButtonConfiguration.gray()) }
    /// A configuration filled with the tint color.
    public static func filled() -> UIButton.Configuration { Configuration(_object: __UIButtonConfiguration.filled()) }
    /// The configuration of a borderless button.
    public static func borderless() -> UIButton.Configuration { Configuration(_object: __UIButtonConfiguration.borderless()) }
    /// The configuration of a bordered button.
    public static func bordered() -> UIButton.Configuration { Configuration(_object: __UIButtonConfiguration.bordered()) }
    /// The configuration of a bordered button in the tint color.
    public static func borderedTinted() -> UIButton.Configuration { Configuration(_object: __UIButtonConfiguration.borderedTinted()) }
    /// The configuration of a prominent bordered button.
    public static func borderedProminent() -> UIButton.Configuration { Configuration(_object: __UIButtonConfiguration.borderedProminent()) }

    /// The configuration as it looks in the button's current state.
    public func updated(for button: UIButton) -> UIButton.Configuration {
      var updated = self
      updated._object = _object.updatedConfiguration(for: button)
      return updated
    }

    /// The background.
    public var background: UIKit.UIBackgroundConfiguration {
      get {
        var background = UIKit.UIBackgroundConfiguration.clear()
        background._object = _object.background.copy() as! __UIBackgroundConfiguration
        return background
      }
      set { _mutableObject.background = newValue._object.copy() as! __UIBackgroundConfiguration }
    }
    /// How round the background's corners are.
    public var cornerStyle: UIButton.Configuration.CornerStyle {
      get { CornerStyle(_object.cornerStyle) }
      set { _mutableObject.cornerStyle = newValue.objectiveC }
    }
    /// How large the button is drawn.
    public var buttonSize: UIButton.Configuration.Size {
      get { Size(_object.buttonSize) }
      set { _mutableObject.buttonSize = newValue.objectiveC }
    }
    /// The look on the Mac idiom.
    public var macIdiomStyle: UIButton.Configuration.MacIdiomStyle {
      get { MacIdiomStyle(_object.macIdiomStyle) }
      set { _mutableObject.macIdiomStyle = newValue.objectiveC }
    }
    /// The color of the title, subtitle and image the style starts from.
    public var baseForegroundColor: UIColor? {
      get { _object.baseForegroundColor }
      set { _mutableObject.baseForegroundColor = newValue }
    }
    /// The color of the background the style starts from.
    public var baseBackgroundColor: UIColor? {
      get { _object.baseBackgroundColor }
      set { _mutableObject.baseBackgroundColor = newValue }
    }
    /// The image.
    public var image: UIImage? {
      get { _object.image }
      set { _mutableObject.image = newValue }
    }
    /// A change made to the image's color.
    public var imageColorTransformer: UIKit.UIConfigurationColorTransformer? {
      get { _object.imageColorTransformer.map(UIKit.UIConfigurationColorTransformer.init) }
      set { _mutableObject.imageColorTransformer = newValue?.transform }
    }
    /// The symbol configuration for a symbol image.
    public var preferredSymbolConfigurationForImage: UIImage.SymbolConfiguration? {
      get { _object.preferredSymbolConfigurationForImage }
      set { _mutableObject.preferredSymbolConfigurationForImage = newValue }
    }
    /// Whether an activity indicator shows in place of the image.
    public var showsActivityIndicator: Swift.Bool {
      get { _object.showsActivityIndicator }
      set { _mutableObject.showsActivityIndicator = newValue }
    }
    /// A change made to the activity indicator's color.
    public var activityIndicatorColorTransformer: UIKit.UIConfigurationColorTransformer? {
      get { _object.activityIndicatorColorTransformer.map(UIKit.UIConfigurationColorTransformer.init) }
      set { _mutableObject.activityIndicatorColorTransformer = newValue?.transform }
    }
    /// The title.
    public var title: Swift.String? {
      get { _object.title }
      set { _mutableObject.title = newValue }
    }
    /// The title with attributes.
    public var attributedTitle: Foundation.AttributedString? {
      get { _object.attributedTitle.map(Foundation.AttributedString.init(_uiKit:)) }
      set { _mutableObject.attributedTitle = newValue.map(NSAttributedString.init(_uiKit:)) }
    }
    /// A change made to the title's attributes before it is drawn.
    public var titleTextAttributesTransformer: UIKit.UIConfigurationTextAttributesTransformer? {
      get { _object.titleTextAttributesTransformer.map(UIKit.UIConfigurationTextAttributesTransformer.init(_block:)) }
      set { _mutableObject.titleTextAttributesTransformer = newValue?._block }
    }
    /// The subtitle.
    public var subtitle: Swift.String? {
      get { _object.subtitle }
      set { _mutableObject.subtitle = newValue }
    }
    /// The subtitle with attributes.
    public var attributedSubtitle: Foundation.AttributedString? {
      get { _object.attributedSubtitle.map(Foundation.AttributedString.init(_uiKit:)) }
      set { _mutableObject.attributedSubtitle = newValue.map(NSAttributedString.init(_uiKit:)) }
    }
    /// A change made to the subtitle's attributes before it is drawn.
    public var subtitleTextAttributesTransformer: UIKit.UIConfigurationTextAttributesTransformer? {
      get { _object.subtitleTextAttributesTransformer.map(UIKit.UIConfigurationTextAttributesTransformer.init(_block:)) }
      set { _mutableObject.subtitleTextAttributesTransformer = newValue?._block }
    }
    /// The mark a button with a menu shows.
    @available(iOS 16.0, tvOS 16.0, *)
    public var indicator: UIButton.Configuration.Indicator {
      get { Indicator(_object.indicator) }
      set { _mutableObject.indicator = newValue.objectiveC }
    }
    /// A change made to the mark's color.
    @available(iOS 16.0, tvOS 16.0, *)
    public var indicatorColorTransformer: UIKit.UIConfigurationColorTransformer? {
      get { _object.indicatorColorTransformer.map(UIKit.UIConfigurationColorTransformer.init) }
      set { _mutableObject.indicatorColorTransformer = newValue?.transform }
    }
    /// The transition shown when the symbol image changes; kept, as symbol transitions are not drawn.
    @available(iOS 26.0, tvOS 26.0, *)
    @available(watchOS, unavailable)
    public var symbolContentTransition: UISymbolContentTransition? {
      get { _object.symbolContentTransition }
      set { _mutableObject.symbolContentTransition = newValue }
    }
    /// The space between the edges and the content.
    public var contentInsets: NSDirectionalEdgeInsets {
      get { _object.contentInsets }
      set { _mutableObject.contentInsets = newValue }
    }
    /// Puts back the insets the style and size start with.
    public mutating func setDefaultContentInsets() { _mutableObject.setDefaultContentInsets() }
    /// Which side of the title the image is on.
    public var imagePlacement: NSDirectionalRectEdge {
      get { _object.imagePlacement }
      set { _mutableObject.imagePlacement = newValue }
    }
    /// The space between the image and the title.
    public var imagePadding: CoreFoundation.CGFloat {
      get { _object.imagePadding }
      set { _mutableObject.imagePadding = newValue }
    }
    /// The space between the title and the subtitle.
    public var titlePadding: CoreFoundation.CGFloat {
      get { _object.titlePadding }
      set { _mutableObject.titlePadding = newValue }
    }
    /// How the title and subtitle line up.
    public var titleAlignment: UIButton.Configuration.TitleAlignment {
      get { TitleAlignment(_object.titleAlignment) }
      set { _mutableObject.titleAlignment = newValue.objectiveC }
    }
    /// Whether a selected button's configuration takes the selected look by itself.
    public var automaticallyUpdateForSelection: Swift.Bool {
      get { _object.automaticallyUpdateForSelection }
      set { _mutableObject.automaticallyUpdateForSelection = newValue }
    }

    /// Configurations are equal when their Objective-C configurations and Swift-only values are.
    public static func == (a: UIButton.Configuration, b: UIButton.Configuration) -> Swift.Bool {
      a._object.isEqual(b._object) && a._imageReservation == b._imageReservation
    }
    /// Hashes the Objective-C configuration.
    public func hash(into hasher: inout Swift.Hasher) {
      hasher.combine(_object.hash)
      hasher.combine(_imageReservation)
    }
    /// The configuration's hash.
    public var hashValue: Swift.Int {
      var hasher = Swift.Hasher()
      hash(into: &hasher)
      return hasher.finalize()
    }
  }

  /// Makes a system button with a configuration, sending an action when tapped.
  @_Concurrency.MainActor @preconcurrency convenience public init(configuration: UIButton.Configuration, primaryAction: UIAction? = nil) {
    self.init(type: .system, primaryAction: primaryAction)
    self.configuration = configuration
  }
  /// The look of the button; nil for the older title and image per state.
  @_Concurrency.MainActor @preconcurrency public var configuration: UIButton.Configuration? {
    get { __configuration.map { Configuration(_object: $0) } }
    set { __configuration = newValue?._object }
  }
}

@available(iOS 15.0, tvOS 15.0, *)
@available(watchOS, unavailable)
extension UIButton.Configuration {
  /// How a title too long for its lines is broken.
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  public var titleLineBreakMode: NSLineBreakMode {
    get { _object.titleLineBreakMode }
    set { _mutableObject.titleLineBreakMode = newValue }
  }
  /// How a subtitle too long for its lines is broken.
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  public var subtitleLineBreakMode: NSLineBreakMode {
    get { _object.subtitleLineBreakMode }
    set { _mutableObject.subtitleLineBreakMode = newValue }
  }
  /// The least space kept for the image along its edge; kept with the Swift value.
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  public var imageReservation: CoreFoundation.CGFloat {
    get { _imageReservation }
    set { _imageReservation = newValue }
  }

}

@available(iOS 26.0, tvOS 26.0, *)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
extension UIButton.Configuration {
  /// A configuration with a glass background.
  public static func glass() -> UIButton.Configuration { UIButton.Configuration(_object: __UIButtonConfiguration.glass()) }
  /// A configuration with a tinted glass background.
  public static func prominentGlass() -> UIButton.Configuration { UIButton.Configuration(_object: __UIButtonConfiguration.prominentGlass()) }
  /// A configuration with a clear glass background.
  public static func clearGlass() -> UIButton.Configuration { UIButton.Configuration(_object: __UIButtonConfiguration.clearGlass()) }
  /// A configuration with a tinted clear glass background.
  public static func prominentClearGlass() -> UIButton.Configuration { UIButton.Configuration(_object: __UIButtonConfiguration.prominentClearGlass()) }
}

@available(iOS 15.0, tvOS 15.0, *)
@available(watchOS, unavailable)
extension UIButton.Configuration : Swift._ObjectiveCBridgeable {
  /// A copy of the Objective-C configuration.
  @_semantics("convertToObjectiveC") public func _bridgeToObjectiveC() -> __UIButtonConfiguration { _object.copy() as! __UIButtonConfiguration }
  /// The Swift value of an Objective-C configuration.
  public static func _forceBridgeFromObjectiveC(_ input: __UIButtonConfiguration, result: inout UIButton.Configuration?) {
    result = UIButton.Configuration(_object: input.copy() as! __UIButtonConfiguration)
  }
  /// The Swift value of an Objective-C configuration; it always succeeds.
  public static func _conditionallyBridgeFromObjectiveC(_ input: __UIButtonConfiguration, result: inout UIButton.Configuration?) -> Swift.Bool {
    _forceBridgeFromObjectiveC(input, result: &result)
    return true
  }
  /// The Swift value of an Objective-C configuration, or a plain one for nil.
  @_effects(readonly) public static func _unconditionallyBridgeFromObjectiveC(_ _config: __UIButtonConfiguration?) -> UIButton.Configuration {
    guard let _config else { return .plain() }
    return UIButton.Configuration(_object: _config.copy() as! __UIButtonConfiguration)
  }
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  public typealias _ObjectiveCType = __UIButtonConfiguration
}

extension UIButton {
  /// Makes a button of a type, sending an action when tapped.
  @available(iOS 14.0, tvOS 14.0, *)
  @_Concurrency.MainActor @preconcurrency convenience public init(type buttonType: UIButton.ButtonType = .system, primaryAction: UIAction?) {
    self.init(type: buttonType)
    if let primaryAction {
      addAction(primaryAction, for: .primaryActionTriggered)
      _compatShow(primaryAction)
    }
  }
}
