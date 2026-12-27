// The Swift side of content-unavailable configurations, their state and their view. Each value
// wraps the Objective-C object that `UIContentUnavailableConfiguration.swift` implements, copied
// before a change when another value shares it.
import Foundation

/// Copies an object before a change when another value shares it.
private func _unique<T: NSObject & NSCopying>(_ object: inout T) -> T {
  if !isKnownUniquelyReferenced(&object) { object = object.copy() as! T }
  return object
}

@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIContentUnavailableView : UIKit.UIContentView {
  /// Whether the view can show a configuration: content-unavailable ones only.
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor public func supports(_ configuration: any UIKit.UIContentConfiguration) -> Swift.Bool {
    configuration is UIContentUnavailableConfiguration
  }
  /// The configuration shown; one of another kind is ignored.
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor public var configuration: any UIKit.UIContentConfiguration {
    get { UIContentUnavailableConfiguration(_object: __configuration) }
    set {
      if let unavailable = newValue as? UIContentUnavailableConfiguration { __configuration = unavailable._object }
    }
  }
  /// Makes a view showing a configuration.
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency convenience public init(configuration: UIKit.UIContentUnavailableConfiguration) {
    self.init(__configuration: configuration._object)
  }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public struct UIContentUnavailableConfiguration : UIKit.UIContentConfiguration, Swift.Hashable {
  /// How the image is shown.
  public struct ImageProperties : Swift.Hashable {
    var _object: __UIContentUnavailableImageProperties
    /// The symbol configuration applied to a symbol image.
    public var preferredSymbolConfiguration: UIImage.SymbolConfiguration? {
      get { _object.symbolConfiguration }
      set { _unique(&_object).symbolConfiguration = newValue }
    }
    /// The image's tint; nil for the view's.
    public var tintColor: UIColor? {
      get { _object.tint }
      set { _unique(&_object).tint = newValue }
    }
    /// The radius of the image's corners.
    public var cornerRadius: CoreFoundation.CGFloat {
      get { _object.radius }
      set { _unique(&_object).radius = newValue }
    }
    /// The largest size the image is shown at; zero for no limit.
    public var maximumSize: CoreFoundation.CGSize {
      get { _object.maximum }
      set { _unique(&_object).maximum = newValue }
    }
    /// Whether the image keeps its colors when colors are inverted.
    public var accessibilityIgnoresInvertColors: Swift.Bool {
      get { _object.ignoresInvertColors }
      set { _unique(&_object).ignoresInvertColors = newValue }
    }
    /// Equal when every value is.
    public static func == (a: UIKit.UIContentUnavailableConfiguration.ImageProperties, b: UIKit.UIContentUnavailableConfiguration.ImageProperties) -> Swift.Bool {
      a._object.isEqual(b._object)
    }
    /// Hashes as the Objective-C properties do.
    public func hash(into hasher: inout Swift.Hasher) { hasher.combine(_object.hash) }
  }
  /// How a text is shown.
  public struct TextProperties : Swift.Hashable {
    var _object: __UIContentUnavailableTextProperties
    /// The text's font.
    public var font: UIFont {
      get { _object.textFont }
      set { _unique(&_object).textFont = newValue }
    }
    /// The text's color.
    public var color: UIColor {
      get { _object.textColor }
      set { _unique(&_object).textColor = newValue }
    }
    /// How lines too long for the width end.
    public var lineBreakMode: NSLineBreakMode {
      get { _object.breakMode }
      set { _unique(&_object).breakMode = newValue }
    }
    /// The most lines shown; 0 for no limit.
    public var numberOfLines: Swift.Int {
      get { _object.lines }
      set { _unique(&_object).lines = newValue }
    }
    /// Whether the font shrinks for the text to fit.
    public var adjustsFontSizeToFitWidth: Swift.Bool {
      get { _object.adjustsSize }
      set { _unique(&_object).adjustsSize = newValue }
    }
    /// The smallest share of the font size the text shrinks to.
    public var minimumScaleFactor: CoreFoundation.CGFloat {
      get { _object.scaleFactor }
      set { _unique(&_object).scaleFactor = newValue }
    }
    /// Whether letters may be drawn closer before the text is cut.
    public var allowsDefaultTighteningForTruncation: Swift.Bool {
      get { _object.tightens }
      set { _unique(&_object).tightens = newValue }
    }
    /// Equal when every value is.
    public static func == (a: UIKit.UIContentUnavailableConfiguration.TextProperties, b: UIKit.UIContentUnavailableConfiguration.TextProperties) -> Swift.Bool {
      a._object.isEqual(b._object)
    }
    /// Hashes as the Objective-C properties do.
    public func hash(into hasher: inout Swift.Hasher) { hasher.combine(_object.hash) }
  }
  /// A button's action, menu, state and role.
  public struct ButtonProperties : Swift.Hashable {
    var _object: __UIContentUnavailableButtonProperties
    /// The action the button sends when tapped.
    public var primaryAction: UIAction? {
      get { _object.action }
      set { _unique(&_object).action = newValue }
    }
    /// The menu the button shows.
    public var menu: UIMenu? {
      get { _object.buttonMenu }
      set { _unique(&_object).buttonMenu = newValue }
    }
    /// Whether the button can be tapped.
    public var isEnabled: Swift.Bool {
      get { _object.enabledFlag }
      set { _unique(&_object).enabledFlag = newValue }
    }
    /// What the button does, as its look shows it.
    public var role: UIButton.Role {
      get { _object.buttonRole }
      set { _unique(&_object).buttonRole = newValue }
    }
    /// Equal when every value is.
    public static func == (a: UIKit.UIContentUnavailableConfiguration.ButtonProperties, b: UIKit.UIContentUnavailableConfiguration.ButtonProperties) -> Swift.Bool {
      a._object.isEqual(b._object)
    }
    /// Hashes as the Objective-C properties do.
    public func hash(into hasher: inout Swift.Hasher) { hasher.combine(_object.hash) }
  }
  /// How the parts line up.
  public enum Alignment : Swift.Hashable {
    /// Along the leading margin.
    case natural
    /// Centred.
    case center
  }

  var _object: __UIContentUnavailableConfiguration

  init(_object: __UIContentUnavailableConfiguration) { self._object = _object }

  /// No image or texts, for a place with no content.
  public static func empty() -> UIKit.UIContentUnavailableConfiguration {
    UIContentUnavailableConfiguration(_object: __UIContentUnavailableConfiguration(compatStyle: 0))
  }
  /// A spinning indicator over "Loading…", for content on its way.
  public static func loading() -> UIKit.UIContentUnavailableConfiguration {
    UIContentUnavailableConfiguration(_object: __UIContentUnavailableConfiguration(compatStyle: 1))
  }
  /// A magnifying glass over "No Results", for a search that found nothing.
  public static func search() -> UIKit.UIContentUnavailableConfiguration {
    UIContentUnavailableConfiguration(_object: __UIContentUnavailableConfiguration(compatStyle: 2))
  }
  /// A view showing the configuration.
  @_Concurrency.MainActor public func makeContentView() -> any UIView & UIKit.UIContentView {
    UIContentUnavailableView(configuration: self)
  }
  /// The configuration for a state; the values do not change with the state, as observed on Mac
  /// Catalyst 27.0 for a search with search text.
  public func updated(for state: any UIKit.UIConfigurationState) -> UIKit.UIContentUnavailableConfiguration { self }
  /// The image shown above the text.
  public var image: UIImage? {
    get { _object.shownImage }
    set { _unique(&_object).shownImage = newValue }
  }
  /// How the image is shown, apart from the image, which setting it keeps.
  public var imageProperties: UIKit.UIContentUnavailableConfiguration.ImageProperties {
    get { ImageProperties(_object: _object.imageStore.copy() as! __UIContentUnavailableImageProperties) }
    set { _unique(&_object).imageStore = newValue._object.copy(for: _object.imageStore) }
  }
  /// The main text; setting it takes away the attributed text.
  public var text: Swift.String? {
    get { _object.text }
    set { _unique(&_object).text = newValue }
  }
  /// The main text with attributes; setting it takes away the plain text.
  public var attributedText: Foundation.NSAttributedString? {
    get { _object.richText }
    set { _unique(&_object).attributedText = newValue }
  }
  /// How the main text is shown, with the alignment but apart from the text, which setting it keeps.
  public var textProperties: UIKit.UIContentUnavailableConfiguration.TextProperties {
    get { TextProperties(_object: _object.textStore.copy() as! __UIContentUnavailableTextProperties) }
    set { _unique(&_object).textStore = newValue._object.copy(for: _object.textStore) }
  }
  /// The text under the main text; setting it takes away the attributed secondary text.
  public var secondaryText: Swift.String? {
    get { _object.secondaryText }
    set { _unique(&_object).secondaryText = newValue }
  }
  /// The secondary text with attributes; setting it takes away the plain one.
  public var secondaryAttributedText: Foundation.NSAttributedString? {
    get { _object.richSecondaryText }
    set { _unique(&_object).secondaryAttributedText = newValue }
  }
  /// How the secondary text is shown, apart from the text, which setting it keeps.
  public var secondaryTextProperties: UIKit.UIContentUnavailableConfiguration.TextProperties {
    get { TextProperties(_object: _object.secondaryTextStore.copy() as! __UIContentUnavailableTextProperties) }
    set { _unique(&_object).secondaryTextStore = newValue._object.copy(for: _object.secondaryTextStore) }
  }
  /// The first button; shown when it has a title, an image or an action.
  public var button: UIButton.Configuration {
    get { UIButton.Configuration._unconditionallyBridgeFromObjectiveC(_object.buttonStore) }
    set { _unique(&_object).buttonStore = newValue._bridgeToObjectiveC() }
  }
  /// The first button's action, menu, state and role; setting them keeps the button's look.
  public var buttonProperties: UIKit.UIContentUnavailableConfiguration.ButtonProperties {
    get { ButtonProperties(_object: _object.buttonPropertiesStore.copy() as! __UIContentUnavailableButtonProperties) }
    set { _unique(&_object).buttonPropertiesStore = newValue._object.copy(for: _object.buttonPropertiesStore) }
  }
  /// The button under the first one.
  public var secondaryButton: UIButton.Configuration {
    get { UIButton.Configuration._unconditionallyBridgeFromObjectiveC(_object.secondaryButtonStore) }
    set { _unique(&_object).secondaryButtonStore = newValue._bridgeToObjectiveC() }
  }
  /// The second button's action, menu, state and role; setting them keeps the button's look.
  public var secondaryButtonProperties: UIKit.UIContentUnavailableConfiguration.ButtonProperties {
    get { ButtonProperties(_object: _object.secondaryButtonPropertiesStore.copy() as! __UIContentUnavailableButtonProperties) }
    set { _unique(&_object).secondaryButtonPropertiesStore = newValue._object.copy(for: _object.secondaryButtonPropertiesStore) }
  }
  /// How the parts line up; centred at first.
  public var alignment: UIKit.UIContentUnavailableConfiguration.Alignment {
    get { _object.alignmentValue == .natural ? .natural : .center }
    set { _unique(&_object).alignmentValue = newValue == .natural ? .natural : .center }
  }
  /// The axes along which the superview's larger margins are kept; horizontal at first.
  public var axesPreservingSuperviewLayoutMargins: UIKit.UIAxis {
    get { _object.preservedAxes }
    set { _unique(&_object).preservedAxes = newValue }
  }
  /// The margins around the parts; 16 above and below and 32 at the sides at first.
  public var directionalLayoutMargins: NSDirectionalEdgeInsets {
    get { _object.margins }
    set { _unique(&_object).margins = newValue }
  }
  /// The space between the image and the text; 15 at first, 8 for loading.
  public var imageToTextPadding: CoreFoundation.CGFloat {
    get { _object.paddings.imageToText }
    set { _unique(&_object).paddings.imageToText = newValue }
  }
  /// The space between the text and the secondary text; 3 at first.
  public var textToSecondaryTextPadding: CoreFoundation.CGFloat {
    get { _object.paddings.textToSecondaryText }
    set { _unique(&_object).paddings.textToSecondaryText = newValue }
  }
  /// The space between the texts and the first button; 20 at first.
  public var textToButtonPadding: CoreFoundation.CGFloat {
    get { _object.paddings.textToButton }
    set { _unique(&_object).paddings.textToButton = newValue }
  }
  /// The space between the two buttons; 15 at first.
  public var buttonToSecondaryButtonPadding: CoreFoundation.CGFloat {
    get { _object.paddings.buttonToSecondaryButton }
    set { _unique(&_object).paddings.buttonToSecondaryButton = newValue }
  }
  /// The background behind the parts; clear at first.
  public var background: UIKit.UIBackgroundConfiguration {
    get { backgroundValue(_object.backgroundStore) ?? .clear() }
    set { _unique(&_object).backgroundStore = backgroundObject(newValue)! }
  }
  /// Equal when every value is.
  public static func == (a: UIKit.UIContentUnavailableConfiguration, b: UIKit.UIContentUnavailableConfiguration) -> Swift.Bool {
    a._object.isEqual(b._object)
  }
  /// Hashes as the Objective-C configuration does.
  public func hash(into hasher: inout Swift.Hasher) { hasher.combine(_object.hash) }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIContentUnavailableConfiguration.ImageProperties : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  /// The values, in a line.
  public var description: Swift.String {
    get { "<ImageProperties: cornerRadius = \(cornerRadius); maximumSize = \(maximumSize)>" }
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
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIContentUnavailableConfiguration.TextProperties : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  /// The values, in a line.
  public var description: Swift.String {
    get { "<TextProperties: font = \(font); numberOfLines = \(numberOfLines)>" }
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
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIContentUnavailableConfiguration.ButtonProperties : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  /// The values, in a line.
  public var description: Swift.String {
    get { "<ButtonProperties: isEnabled = \(isEnabled); role = \(role.rawValue)>" }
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
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIContentUnavailableConfiguration : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  /// The texts, in a line.
  public var description: Swift.String {
    get { "<UIContentUnavailableConfiguration: text = \(text ?? "nil"); secondaryText = \(secondaryText ?? "nil")>" }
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
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public struct UIContentUnavailableConfigurationState : UIKit.UIConfigurationState, Swift.Hashable {
  /// The view's traits.
  public var traitCollection: UITraitCollection
  /// The text searched for, when there is a search.
  public var searchText: Swift.String?
  var _custom: [UIConfigurationStateCustomKey: Swift.AnyHashable] = [:]
  /// A value of the program's own; nil when none is set.
  public subscript(key: UIConfigurationStateCustomKey) -> Swift.AnyHashable? {
    get { _custom[key] }
    set { _custom[key] = newValue }
  }
  /// A state with no search text, for a view with the given traits.
  public init(traitCollection: UITraitCollection) { self.traitCollection = traitCollection }
  /// Equal when the traits, search text and custom values are.
  public static func == (lhs: UIKit.UIContentUnavailableConfigurationState, rhs: UIKit.UIContentUnavailableConfigurationState) -> Swift.Bool {
    (lhs.traitCollection === rhs.traitCollection || lhs.traitCollection.isEqual(rhs.traitCollection)) && lhs.searchText == rhs.searchText
      && lhs._custom == rhs._custom
  }
  /// Hashes the search text.
  public func hash(into hasher: inout Swift.Hasher) { hasher.combine(searchText) }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIContentUnavailableConfigurationState : Swift._ObjectiveCBridgeable {
  /// An Objective-C state with the same traits, search text and custom values.
  @_semantics("convertToObjectiveC") public func _bridgeToObjectiveC() -> __UIContentUnavailableConfigurationState {
    let object = __UIContentUnavailableConfigurationState(traitCollection: traitCollection)
    object.searchText = searchText
    for (key, value) in _custom { object.setCustom(value.base, forKey: key) }
    return object
  }
  /// The state an Objective-C state describes.
  public static func _forceBridgeFromObjectiveC(_ input: __UIContentUnavailableConfigurationState, result: inout UIKit.UIContentUnavailableConfigurationState?) {
    result = _unconditionallyBridgeFromObjectiveC(input)
  }
  /// The state an Objective-C state describes; it always bridges.
  public static func _conditionallyBridgeFromObjectiveC(_ input: __UIContentUnavailableConfigurationState, result: inout UIKit.UIContentUnavailableConfigurationState?) -> Swift.Bool {
    result = _unconditionallyBridgeFromObjectiveC(input)
    return true
  }
  /// The state an Objective-C state describes; a state with the current traits for nil.
  @_effects(readonly) public static func _unconditionallyBridgeFromObjectiveC(_ _state: __UIContentUnavailableConfigurationState?) -> UIKit.UIContentUnavailableConfigurationState {
    guard let object = _state else { return UIContentUnavailableConfigurationState(traitCollection: UITraitCollection.current) }
    var state = UIContentUnavailableConfigurationState(traitCollection: object.traitCollection)
    state.searchText = object.search
    for (key, value) in object.custom {
      if let hashable = value as? Swift.AnyHashable { state._custom[UIConfigurationStateCustomKey(rawValue: key)] = hashable }
    }
    return state
  }
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  public typealias _ObjectiveCType = __UIContentUnavailableConfigurationState
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIContentUnavailableConfigurationState : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  // QUIRK: the description is the other states' line: the name, an address, the traits, then the
  // search text when there is one (an empty one too), unquoted, and the custom states when there
  // are some; the debug description is the same. Observed with String(describing:) and
  // String(reflecting:) on Mac Catalyst 27.0, pinned by runListContentReflectionTests.
  /// The traits, the search text when set, and the custom states.
  public var description: Swift.String {
    get {
      _UIStateDescription.describe("UIContentUnavailableConfigurationState", object: _bridgeToObjectiveC(), traits: traitCollection,
        flags: searchText.map { ["searchText = \($0)"] } ?? [], custom: _custom)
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
