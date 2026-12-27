// Background configurations in Swift: a value type over the Objective-C
// background configuration, with the list styles and how a cell's state
// changes them. The styles' values and their state changes were recorded from
// the system's UIKit on Mac Catalyst 27.0; the starting values are in the
// UIKitPrivate BackgroundPreset table, shared with the Objective-C factories.
import Foundation
import UIKitPrivate

/// The values of a shadow, kept apart from `UIShadowProperties` so that a
/// background configuration can hold them on every system it runs on.
struct _UIShadowValues: Hashable {
  var color = UIColor(white: 0, alpha: 1)
  var opacity: CoreFoundation.CGFloat = 0
  var radius: CoreFoundation.CGFloat = 0
  var offset = CoreFoundation.CGSize.zero
  var path: UIBezierPath?

  init() {}

  /// The values of an Objective-C shadow.
  init(_ shadow: __UIShadowProperties) {
    (color, opacity, radius, offset, path) = (shadow.color, shadow.opacity, shadow.radius, shadow.offset, shadow.path)
  }

  /// Gives an Objective-C shadow these values.
  func give(to shadow: __UIShadowProperties) {
    (shadow.color, shadow.opacity, shadow.radius, shadow.offset, shadow.path) = (color, opacity, radius, offset, path)
  }

  static func == (a: _UIShadowValues, b: _UIShadowValues) -> Swift.Bool {
    a.color.isEqual(b.color) && a.opacity == b.opacity && a.radius == b.radius && a.offset == b.offset
      && (a.path == nil ? b.path == nil : b.path.map { a.path!.isEqual($0) } ?? false)
  }

  func hash(into hasher: inout Swift.Hasher) {
    hasher.combine(opacity)
    hasher.combine(radius)
    hasher.combine(offset.width)
    hasher.combine(offset.height)
  }
}

/// The shadow drawn under a background: its color, opacity, blur radius,
/// offset and an optional outline.
@available(iOS 18.0, tvOS 18.0, visionOS 2.0, *)
@available(watchOS, unavailable)
public struct UIShadowProperties : Swift.Hashable {
  var _values = _UIShadowValues()
  init(_values: _UIShadowValues) { self._values = _values }
  /// The shadow's color; black to start with.
  public var color: UIColor {
    get { _values.color }
    set { _values.color = newValue }
  }
  /// The shadow's opacity; zero, so no shadow, to start with.
  public var opacity: CoreFoundation.CGFloat {
    get { _values.opacity }
    set { _values.opacity = newValue }
  }
  /// How far the shadow is blurred.
  public var radius: CoreFoundation.CGFloat {
    get { _values.radius }
    set { _values.radius = newValue }
  }
  /// How far the shadow is moved from the background.
  public var offset: CoreFoundation.CGSize {
    get { _values.offset }
    set { _values.offset = newValue }
  }
  /// The outline the shadow follows; nil for the background's own shape.
  public var path: UIBezierPath? {
    get { _values.path }
    set { _values.path = newValue }
  }
  /// Equal when every value is.
  public static func == (lhs: UIKit.UIShadowProperties, rhs: UIKit.UIShadowProperties) -> Swift.Bool {
    lhs._values == rhs._values
  }
  /// Hashes the sizes.
  public func hash(into hasher: inout Swift.Hasher) { hasher.combine(_values) }
}
@available(iOS 18.0, tvOS 18.0, visionOS 2.0, *)
@available(watchOS, unavailable)
extension UIKit.UIShadowProperties : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  // QUIRK: the description is `UIShadowProperties(color = …;; opacity = …; radius = …; offset =
  // (w, h))`, with two semicolons after the color and the path last when there is one; the debug
  // description is the same and the mirror has no children. Observed with String(describing:),
  // String(reflecting:) and Mirror(reflecting:) on Mac Catalyst 27.0, pinned by
  // runListContentReflectionTests.
  /// The values, in brief.
  public var description: Swift.String {
    get {
      var text = "UIShadowProperties(color = \(color);; opacity = \(opacity); radius = \(radius); offset = (\(offset.width), \(offset.height))"
      if let path { text += "; path = \(path)" }
      return text + ")"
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

/// The background of a cell, header or footer: a color, an image, a visual
/// effect or a view of the program's own, with its corners, insets and outline.
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
public struct UIBackgroundConfiguration : Swift.Hashable {
  /// The style a configuration was made from, which sets its starting values
  /// and how a state changes it.
  enum _Style: String {
    case custom = "Custom"
    case listCell = "List Cell"
    case listHeader = "List Header"
    case listFooter = "List Footer"
    case listAccompaniedSidebarCell = "List Accompanied Sidebar Cell"
    case listPlainCell = "List Plain Cell"
    case listGroupedCell = "List Grouped Cell"
    case listSidebarCell = "List Sidebar Cell"
    case listPlainHeaderFooter = "List Plain Header/Footer"
    case listGroupedHeaderFooter = "List Grouped Header/Footer"

    /// The entry of the table the Objective-C factories read too, so that
    /// both start from the same values.
    var preset: BackgroundPreset {
      switch self {
      case .custom: return .clear
      case .listCell: return .listCell
      case .listHeader: return .listHeader
      case .listFooter: return .listFooter
      case .listAccompaniedSidebarCell: return .listAccompaniedSidebarCell
      case .listPlainCell: return .listPlainCell
      case .listGroupedCell: return .listGroupedCell
      case .listSidebarCell: return .listSidebarCell
      case .listPlainHeaderFooter: return .listPlainHeaderFooter
      case .listGroupedHeaderFooter: return .listGroupedHeaderFooter
      }
    }

    var startingColor: UIColor {
      let gray = preset.backgroundColor
      return UIColor(white: CoreFoundation.CGFloat(gray.white), alpha: CoreFoundation.CGFloat(gray.alpha))
    }

    var startingCornerRadius: CoreFoundation.CGFloat { CoreFoundation.CGFloat(preset.cornerRadius) }
  }

  /// Where a color transformer came from: the program, or a state change.
  /// Transformers are closures, so two count as equal only when they are the
  /// same one: the same program value, or the same kind of state change.
  enum _TransformerSource: Hashable {
    case program(Int)
    case opacity(CoreFoundation.CGFloat)
  }

  var _object: __UIBackgroundConfiguration
  var _style: _Style
  var _backgroundTransformerSource: _TransformerSource?
  var _strokeTransformerSource: _TransformerSource?
  var _programSetBackgroundColor = false
  var _programSetCornerRadius = false

  nonisolated(unsafe) private static var _nextTransformerIdentity = 0

  private static func _newTransformerIdentity() -> Int {
    _nextTransformerIdentity += 1
    return _nextTransformerIdentity
  }

  init(_style style: _Style) {
    _object = __UIBackgroundConfiguration()
    _style = style
    // Given by the style and not by the program, whose color a button keeps.
    _object.backgroundRecord.backgroundColor = style.startingColor
    _object.cornerRadius = style.startingCornerRadius
    _object.strokeColor = UIColor(white: 0, alpha: 0)
  }

  /// The Objective-C configuration, copied first when another value shares it.
  private var _mutableObject: __UIBackgroundConfiguration {
    mutating get {
      if !isKnownUniquelyReferenced(&_object) {
        _object = _object.copy() as! __UIBackgroundConfiguration
      }
      return _object
    }
  }

  /// A transformer that scales a color's opacity.
  private static func _opacityTransformer(_ factor: CoreFoundation.CGFloat) -> (UIColor) -> UIColor {
    { color in
      var red: CoreFoundation.CGFloat = 0, green: CoreFoundation.CGFloat = 0, blue: CoreFoundation.CGFloat = 0, alpha: CoreFoundation.CGFloat = 0
      _ = color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
      return color.withAlphaComponent(alpha * factor)
    }
  }

  /// A background with no color, corners, outline or shadow.
  public static func clear() -> UIKit.UIBackgroundConfiguration { UIBackgroundConfiguration(_style: .custom) }
  /// The background of a list cell.
  @available(iOS 18.0, tvOS 18.0, visionOS 2.0, *)
  public static func listCell() -> UIKit.UIBackgroundConfiguration { UIBackgroundConfiguration(_style: .listCell) }
  /// The background of a list's section header.
  @available(iOS 18.0, tvOS 18.0, visionOS 2.0, *)
  public static func listHeader() -> UIKit.UIBackgroundConfiguration { UIBackgroundConfiguration(_style: .listHeader) }
  /// The background of a list's section footer.
  @available(iOS 18.0, tvOS 18.0, visionOS 2.0, *)
  public static func listFooter() -> UIKit.UIBackgroundConfiguration { UIBackgroundConfiguration(_style: .listFooter) }
  /// The background of a sidebar cell in a split view's secondary column.
  public static func listAccompaniedSidebarCell() -> UIKit.UIBackgroundConfiguration {
    UIBackgroundConfiguration(_style: .listAccompaniedSidebarCell)
  }

  /// The background as it shows in a state. Values the program set for the
  /// color and the corner radius stay; the rest follow the style.
  ///
  /// QUIRK: on Mac Catalyst a list cell's background turns light gray when
  /// selected or when a drop is over it (a grouped cell's only for the drop),
  /// light blue-gray with rounded corners when swiped, translucent white while
  /// reordering, and the tint at 12% opacity when focused, which wins over the
  /// rest. Disabled and highlighted cells keep their background. A sidebar
  /// cell's selection is a faint gray; it halves its opacity when disabled,
  /// keeps 30% when highlighted, and shows the full tint when selected and
  /// focused. Observed by calling `updated(for:)` on Mac Catalyst 27.0, pinned
  /// by runOverlayBackgroundTests.
  public func updated(for state: any UIKit.UIConfigurationState) -> UIKit.UIBackgroundConfiguration {
    let cell = state as? UICellConfigurationState
    let view = state as? UIViewConfigurationState
    let selected = cell?.isSelected ?? view?.isSelected ?? false
    let highlighted = cell?.isHighlighted ?? view?.isHighlighted ?? false
    let disabled = cell?.isDisabled ?? view?.isDisabled ?? false
    let focused = cell?.isFocused ?? view?.isFocused ?? false
    let swiped = cell?.isSwiped ?? false
    let reordering = cell?.isReordering ?? false
    let dropTarget = cell?.cellDropState == .targeted

    var color: UIColor? = _style.startingColor
    var radius = _style.startingCornerRadius
    var transformer: CoreFoundation.CGFloat?
    switch _style {
    case .custom, .listHeader, .listFooter, .listPlainHeaderFooter:
      return self
    case .listGroupedHeaderFooter:
      if focused {
        color = nil
        transformer = 0.12
      }
    case .listCell, .listPlainCell, .listGroupedCell:
      if swiped {
        color = UIColor(red: 0.898, green: 0.898, blue: 0.918, alpha: 1)
        radius = 26
      }
      if dropTarget || (selected && _style != .listGroupedCell) {
        color = UIColor(white: 0.863, alpha: 1)
      }
      if reordering {
        color = UIColor(white: 1, alpha: 0.8)
      }
      if focused {
        color = nil
        transformer = 0.12
      }
    case .listAccompaniedSidebarCell, .listSidebarCell:
      if swiped {
        color = UIColor(red: 0.898, green: 0.898, blue: 0.918, alpha: 1)
      }
      if selected || dropTarget {
        color = UIColor(red: 0.455, green: 0.455, blue: 0.502, alpha: 0.08)
      }
      if reordering {
        color = UIColor(white: 0.925, alpha: 1)
        transformer = 0.8
      }
      if focused {
        color = nil
        transformer = selected ? nil : 0.12
      } else if disabled {
        transformer = 0.5
      } else if selected && highlighted {
        transformer = 0.3
      }
    }

    var result = self
    let object = result._mutableObject
    if !_programSetBackgroundColor { object.backgroundRecord.backgroundColor = color }
    if !_programSetCornerRadius { object.cornerRadius = radius }
    if case .program = _backgroundTransformerSource, transformer == nil {
      // The program's own transformer stays when the state brings none.
    } else {
      object.backgroundColorTransformer = transformer.map(UIBackgroundConfiguration._opacityTransformer)
      result._backgroundTransformerSource = transformer.map { .opacity($0) }
    }
    return result
  }

  /// A view of the program's own, over the color and the image.
  public var customView: UIView? {
    get { _object.customView }
    set { _mutableObject.customView = newValue }
  }
  /// The radius of the background's rounded corners.
  public var cornerRadius: CoreFoundation.CGFloat {
    get { _object.cornerRadius }
    set {
      _mutableObject.cornerRadius = newValue
      _programSetCornerRadius = true
    }
  }
  /// How far the background is drawn inside its view.
  public var backgroundInsets: NSDirectionalEdgeInsets {
    get { _object.backgroundInsets }
    set { _mutableObject.backgroundInsets = newValue }
  }
  /// The edges at which the view's layout margins are added to the insets.
  public var edgesAddingLayoutMarginsToBackgroundInsets: NSDirectionalRectEdge {
    get { _object.edgesAddingLayoutMarginsToBackgroundInsets }
    set { _mutableObject.edgesAddingLayoutMarginsToBackgroundInsets = newValue }
  }
  /// The fill color; nil for the view's tint.
  public var backgroundColor: UIColor? {
    get { _object.backgroundColor }
    set {
      _mutableObject.backgroundColor = newValue
      _programSetBackgroundColor = true
    }
  }
  /// A transformer applied to the fill color.
  public var backgroundColorTransformer: UIKit.UIConfigurationColorTransformer? {
    get { _object.backgroundColorTransformer.map { UIConfigurationColorTransformer($0) } }
    set {
      _mutableObject.backgroundColorTransformer = newValue?.transform
      _backgroundTransformerSource = newValue.map { _ in .program(UIBackgroundConfiguration._newTransformerIdentity()) }
    }
  }
  /// The color the background is filled with, given the view's tint.
  public func resolvedBackgroundColor(for tintColor: UIColor) -> UIColor {
    _object.resolvedBackgroundColor(forTintColor: tintColor)
  }
  /// A blur or vibrancy effect drawn over the color.
  public var visualEffect: UIVisualEffect? {
    get { _object.visualEffect }
    set { _mutableObject.visualEffect = newValue }
  }
  /// An image drawn over the color.
  @available(iOS 15.0, tvOS 15.0, *)
  public var image: UIImage? {
    get { _object.image }
    set { _mutableObject.image = newValue }
  }
  /// How the image fills the background.
  @available(iOS 15.0, tvOS 15.0, *)
  public var imageContentMode: UIView.ContentMode {
    get { _object.imageContentMode }
    set { _mutableObject.imageContentMode = newValue }
  }
  /// The color of the outline; nil for the view's tint.
  public var strokeColor: UIColor? {
    get { _object.strokeColor }
    set { _mutableObject.strokeColor = newValue }
  }
  /// A transformer applied to the outline's color.
  public var strokeColorTransformer: UIKit.UIConfigurationColorTransformer? {
    get { _object.strokeColorTransformer.map { UIConfigurationColorTransformer($0) } }
    set {
      _mutableObject.strokeColorTransformer = newValue?.transform
      _strokeTransformerSource = newValue.map { _ in .program(UIBackgroundConfiguration._newTransformerIdentity()) }
    }
  }
  /// The color the outline is drawn in, given the view's tint.
  public func resolvedStrokeColor(for tintColor: UIColor) -> UIColor {
    _object.resolvedStrokeColor(forTintColor: tintColor)
  }
  /// The width of the outline.
  public var strokeWidth: CoreFoundation.CGFloat {
    get { _object.strokeWidth }
    set { _mutableObject.strokeWidth = newValue }
  }
  /// How far the outline is drawn outside the background.
  public var strokeOutset: CoreFoundation.CGFloat {
    get { _object.strokeOutset }
    set { _mutableObject.strokeOutset = newValue }
  }
  /// The shadow under the background; none to start with.
  @available(iOS 18.0, tvOS 18.0, visionOS 2.0, *)
  public var shadowProperties: UIKit.UIShadowProperties {
    get { UIShadowProperties(_values: _UIShadowValues(_object.shadowProperties)) }
    set { newValue._values.give(to: _mutableObject.shadowProperties) }
  }

  private static func _same(_ a: NSObject?, _ b: NSObject?) -> Swift.Bool {
    switch (a, b) {
    case (nil, nil): return true
    case let (a?, b?): return a.isEqual(b)
    default: return false
    }
  }

  /// Equal when the style and every value are, and any transformers are the
  /// same ones.
  public static func == (a: UIKit.UIBackgroundConfiguration, b: UIKit.UIBackgroundConfiguration) -> Swift.Bool {
    let x = a._object, y = b._object
    return a._style == b._style && x.customView === y.customView && x.cornerRadius == y.cornerRadius
      && x.backgroundInsets == y.backgroundInsets && x.edgesAddingLayoutMarginsToBackgroundInsets == y.edgesAddingLayoutMarginsToBackgroundInsets
      && _same(x.backgroundColor, y.backgroundColor) && a._backgroundTransformerSource == b._backgroundTransformerSource
      && _same(x.visualEffect, y.visualEffect) && _same(x.image, y.image) && x.imageContentMode == y.imageContentMode
      && _same(x.strokeColor, y.strokeColor) && a._strokeTransformerSource == b._strokeTransformerSource
      && x.strokeWidth == y.strokeWidth && x.strokeOutset == y.strokeOutset && x.shadowProperties.isEqual(y.shadowProperties)
  }
  /// Hashes the style and the sizes.
  public func hash(into hasher: inout Swift.Hasher) {
    hasher.combine(_style)
    hasher.combine(_object.cornerRadius)
    hasher.combine(_object.strokeWidth)
    hasher.combine(_object.strokeOutset)
    hasher.combine(_object.shadowProperties.hash)
  }
  /// The configuration's hash.
  public var hashValue: Swift.Int {
    var hasher = Swift.Hasher()
    hash(into: &hasher)
    return hasher.finalize()
  }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UIBackgroundConfiguration {
  /// The background of a plain list's cell.
  @available(iOS, introduced: 14.0, deprecated: 18.0, renamed: "listCell")
  @available(tvOS, introduced: 14.0, deprecated: 18.0, renamed: "listCell")
  public static func listPlainCell() -> UIKit.UIBackgroundConfiguration { UIBackgroundConfiguration(_style: .listPlainCell) }
  /// The background of a plain list's header or footer.
  @available(iOS, introduced: 14.0, deprecated: 18.0, message: "Use the generic listHeader() or listFooter() background configuration")
  @available(tvOS, introduced: 14.0, deprecated: 18.0, message: "Use the generic listHeader() or listFooter() background configuration")
  @available(watchOS, unavailable)
  public static func listPlainHeaderFooter() -> UIKit.UIBackgroundConfiguration { UIBackgroundConfiguration(_style: .listPlainHeaderFooter) }
  /// The background of a grouped list's cell.
  @available(iOS, introduced: 14.0, deprecated: 18.0, renamed: "listCell")
  @available(tvOS, introduced: 14.0, deprecated: 18.0, renamed: "listCell")
  @available(watchOS, unavailable)
  public static func listGroupedCell() -> UIKit.UIBackgroundConfiguration { UIBackgroundConfiguration(_style: .listGroupedCell) }
  /// The background of a grouped list's header or footer.
  @available(iOS, introduced: 14.0, deprecated: 18.0, message: "Use the generic listHeader() or listFooter() background configuration")
  @available(tvOS, introduced: 14.0, deprecated: 18.0, message: "Use the generic listHeader() or listFooter() background configuration")
  @available(watchOS, unavailable)
  public static func listGroupedHeaderFooter() -> UIKit.UIBackgroundConfiguration { UIBackgroundConfiguration(_style: .listGroupedHeaderFooter) }
  /// The background of a sidebar's header, which the system makes as a
  /// grouped list's header.
  @available(iOS, introduced: 14.0, deprecated: 18.0, message: "Use the generic listHeader() or listFooter() background configuration")
  @available(tvOS, unavailable)
  public static func listSidebarHeader() -> UIKit.UIBackgroundConfiguration { UIBackgroundConfiguration(_style: .listGroupedHeaderFooter) }
  /// The background of a sidebar's cell.
  @available(iOS, introduced: 14.0, deprecated: 18.0, renamed: "listCell")
  public static func listSidebarCell() -> UIKit.UIBackgroundConfiguration { UIBackgroundConfiguration(_style: .listSidebarCell) }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UIBackgroundConfiguration : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  /// The style and the values that differ from a clear background.
  public var description: Swift.String {
    get {
      var text = "<UIBackgroundConfiguration: \(Unmanaged.passUnretained(_object).toOpaque()); Base Style = \(_style.rawValue)"
      if cornerRadius != 0 { text += "; cornerRadius = \(cornerRadius)" }
      if let color = backgroundColor, !color.isEqual(UIColor(white: 0, alpha: 0)) { text += "; backgroundColor = \(color)" }
      return text + ">"
    }
  }
  /// The same as the description.
  public var debugDescription: Swift.String {
    get { description }
  }
  /// A mirror with no children, as the system's has.
  public var customMirror: Swift.Mirror {
    get { Swift.Mirror(self, children: [Swift.Mirror.Child]()) }
  }
}

@objc(UIBackgroundConfigurationStateUpdating) @implementation
extension __UIBackgroundConfiguration {
  /// The configuration updated as `updated(for:)` does, for a cell or view state; another
  /// kind of state leaves it as it is.
  @objc(_compatUpdatedConfigurationForState:) func _compatUpdatedConfiguration(for state: any __UIConfigurationState) -> Self {
    // The style follows the preset the Objective-C factory started from.
    let styles: [UIBackgroundConfiguration._Style] = [.custom, .listCell, .listHeader, .listFooter, .listAccompaniedSidebarCell,
                                                      .listPlainCell, .listGroupedCell, .listSidebarCell, .listPlainHeaderFooter,
                                                      .listGroupedHeaderFooter]
    var value = backgroundValue(self)!
    value._style = styles.first { $0.preset == backgroundRecord.preset } ?? .custom
    // Values still at the style's start were not set by the program, so the state may change them.
    value._programSetBackgroundColor = backgroundColor != value._style.startingColor
    value._programSetCornerRadius = cornerRadius != value._style.startingCornerRadius
    let updated: UIBackgroundConfiguration
    if let cell = state as? __UICellConfigurationState {
      updated = value.updated(for: UICellConfigurationState._unconditionallyBridgeFromObjectiveC(cell))
    } else if let view = state as? __UIViewConfigurationState {
      updated = value.updated(for: UIViewConfigurationState._unconditionallyBridgeFromObjectiveC(view))
    } else {
      updated = value
    }
    return backgroundObject(updated)! as! Self
  }
}
