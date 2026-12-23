import UIKitPrivate
import Foundation
import CoreGraphics

// The Swift face of arrangement view controllers: arrangement values that
// are handed to the Objective-C container as `UIArrangement` objects, and the
// places and view states as Swift values. The API is new in iOS 27.1, which
// the reference machine (Mac Catalyst 27.0) does not run, so it follows the
// declarations and Apple's documentation of UIArrangementViewController.

/// An arrangement this module can hand to the Objective-C container.
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
internal protocol _UIArrangementBridging {
  /// A new Objective-C arrangement with the same values.
  func _makeArrangementObject() -> __UIArrangement
}

#if compiler(>=5.3) && $TildeSendable
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
public struct UIOverlayArrangement : ~Swift.Sendable {
  /// How an overlay arrangement shows one place.
  public struct ViewProperties : ~Swift.Sendable {
    internal var _edge: NSDirectionalRectEdge = .leading
    /// The edge the place takes when the places are shown apart; leading
    /// until set.
    public var edge: NSDirectionalRectEdge {
    get { _edge }
    set { _edge = newValue }
  }
  }
  internal var _axes: UIKit.UIAxis = [.horizontal, .vertical]
  internal var _properties: [UIArrangementViewController.ViewPlacement: UIKit.UIOverlayArrangement.ViewProperties] = [:]
  /// An overlay arrangement that may set its places apart along either axis.
  public init() {}
}
#else
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
public struct UIOverlayArrangement {
  /// How an overlay arrangement shows one place.
  public struct ViewProperties {
    internal var _edge: NSDirectionalRectEdge = .leading
    /// The edge the place takes when the places are shown apart; leading
    /// until set.
    public var edge: NSDirectionalRectEdge {
    get { _edge }
    set { _edge = newValue }
  }
  }
  internal var _axes: UIKit.UIAxis = [.horizontal, .vertical]
  internal var _properties: [UIArrangementViewController.ViewPlacement: UIKit.UIOverlayArrangement.ViewProperties] = [:]
  /// An overlay arrangement that may set its places apart along either axis.
  public init() {}
}
#endif
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
extension UIKit.UIOverlayArrangement {
  /// The properties of a place that was given none: the leading edge.
  public var defaultViewProperties: UIKit.UIOverlayArrangement.ViewProperties {
    get { ViewProperties() }
  }
  /// Sets how a place is shown.
  public mutating func setViewProperties(_ properties: UIKit.UIOverlayArrangement.ViewProperties, for placement: UIArrangementViewController.ViewPlacement) {
    _properties[placement] = properties
  }
  /// The same arrangement, setting its places apart only along these axes.
  public func axes(_ axes: UIKit.UIAxis) -> UIKit.UIOverlayArrangement {
    var made = self
    made._axes = axes
    return made
  }
}
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
extension UIKit.UIOverlayArrangement : _UIArrangementBridging {
  internal func _makeArrangementObject() -> __UIArrangement {
    let object = __UIOverlayArrangement.overlayArrangement()
    object.axes = _axes
    for (placement, properties) in _properties {
      let kept = __UIOverlayArrangementViewProperties()
      kept.edge = properties.edge
      object.setViewProperties(kept, for: placement._objectValue)
    }
    return object
  }
}
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
extension UIArrangementViewController.Arrangement where Self == UIKit.UIOverlayArrangement {
  /// A new overlay arrangement.
  @_alwaysEmitIntoClient public static var overlay: UIKit.UIOverlayArrangement {
    get { UIKit.UIOverlayArrangement() }
  }
}
#if compiler(>=5.3) && $TildeSendable
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
public struct UISplitArrangement : ~Swift.Sendable {
  /// How a split arrangement sizes one place along both axes.
  public struct ViewProperties : ~Swift.Sendable {
    internal var _width = UIKit.UISplitArrangement.DimensionRange()
    internal var _height = UIKit.UISplitArrangement.DimensionRange()
    internal var _layoutPriority: CoreFoundation.CGFloat = 0
    /// The range of widths; automatic until set.
    public var width: UIKit.UISplitArrangement.DimensionRange {
    get { _width }
    set { _width = newValue }
  }
    /// The range of heights; automatic until set.
    public var height: UIKit.UISplitArrangement.DimensionRange {
    get { _height }
    set { _height = newValue }
  }
    /// Which place gives way first when there is not room: the lower
    /// priority does. Zero until set.
    public var layoutPriority: CoreFoundation.CGFloat {
    get { _layoutPriority }
    set { _layoutPriority = newValue }
  }
  }
  internal var _axes: UIKit.UIAxis = [.horizontal, .vertical]
  internal var _properties: [UIArrangementViewController.ViewPlacement: UIKit.UISplitArrangement.ViewProperties] = [:]
  /// A split arrangement that may divide along either axis.
  public init() {}
}
#else
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
public struct UISplitArrangement {
  /// How a split arrangement sizes one place along both axes.
  public struct ViewProperties {
    internal var _width = UIKit.UISplitArrangement.DimensionRange()
    internal var _height = UIKit.UISplitArrangement.DimensionRange()
    internal var _layoutPriority: CoreFoundation.CGFloat = 0
    /// The range of widths; automatic until set.
    public var width: UIKit.UISplitArrangement.DimensionRange {
    get { _width }
    set { _width = newValue }
  }
    /// The range of heights; automatic until set.
    public var height: UIKit.UISplitArrangement.DimensionRange {
    get { _height }
    set { _height = newValue }
  }
    /// Which place gives way first when there is not room: the lower
    /// priority does. Zero until set.
    public var layoutPriority: CoreFoundation.CGFloat {
    get { _layoutPriority }
    set { _layoutPriority = newValue }
  }
  }
  internal var _axes: UIKit.UIAxis = [.horizontal, .vertical]
  internal var _properties: [UIArrangementViewController.ViewPlacement: UIKit.UISplitArrangement.ViewProperties] = [:]
  /// A split arrangement that may divide along either axis.
  public init() {}
}
#endif
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
extension UIKit.UISplitArrangement {
  /// A size for a place: chosen by the arrangement, asked for by the content,
  /// a fraction of the container, or a number of points.
  public struct Dimension : Swift.Equatable, Swift.Hashable, Swift.Sendable {
    internal var _value: SplitDimensionValue
    internal init(_value: SplitDimensionValue) { self._value = _value }
    /// A size the arrangement chooses: an equal share of what is left.
    public static var automatic: UIKit.UISplitArrangement.Dimension {
    get { Dimension(_value: .automatic) }
  }
    /// The size the place's content asks for.
    public static var intrinsic: UIKit.UISplitArrangement.Dimension {
    get { Dimension(_value: .intrinsic) }
  }
    /// A fraction of the container's length.
    public static func fractional(_ dimension: CoreFoundation.CGFloat) -> UIKit.UISplitArrangement.Dimension {
      Dimension(_value: SplitDimensionValue(kind: .fractional, amount: Double(dimension)))
    }
    /// A length in points.
    public static func absolute(_ dimension: CoreFoundation.CGFloat) -> UIKit.UISplitArrangement.Dimension {
      Dimension(_value: SplitDimensionValue(kind: .absolute, amount: Double(dimension)))
    }
    /// Sizes are equal when they are of the same kind and amount.
    public static func == (a: UIKit.UISplitArrangement.Dimension, b: UIKit.UISplitArrangement.Dimension) -> Swift.Bool { a._value == b._value }
    /// Hashes the kind and amount.
    public func hash(into hasher: inout Swift.Hasher) { hasher.combine(_value) }
    /// The hash of the kind and amount.
    public var hashValue: Swift.Int {
    get { _value.hashValue }
  }
    /// The same size as an Objective-C object.
    internal var _object: __UISplitArrangementDimension {
      switch _value.kind {
      case .automatic: return __UISplitArrangementDimension.automatic()
      case .intrinsic: return __UISplitArrangementDimension.intrinsic()
      case .fractional: return __UISplitArrangementDimension.fractional(CoreFoundation.CGFloat(_value.amount))
      case .absolute: return __UISplitArrangementDimension.absolute(CoreFoundation.CGFloat(_value.amount))
      }
    }
  }
  /// The smallest, preferred and largest sizes of a place.
  public struct DimensionRange : Swift.Equatable, Swift.Hashable, Swift.Sendable {
    internal var _value = SplitRangeValue()
    /// The smallest size; automatic until set.
    public var minimum: UIKit.UISplitArrangement.Dimension {
    get { Dimension(_value: _value.minimum) }
    set { _value.minimum = newValue._value }
  }
    /// The size wanted; automatic until set.
    public var preferred: UIKit.UISplitArrangement.Dimension {
    get { Dimension(_value: _value.preferred) }
    set { _value.preferred = newValue._value }
  }
    /// The largest size; automatic until set.
    public var maximum: UIKit.UISplitArrangement.Dimension {
    get { Dimension(_value: _value.maximum) }
    set { _value.maximum = newValue._value }
  }
    /// A range that is automatic throughout.
    public init() {}
    /// Ranges are equal when their three sizes are.
    public static func == (a: UIKit.UISplitArrangement.DimensionRange, b: UIKit.UISplitArrangement.DimensionRange) -> Swift.Bool { a._value == b._value }
    /// Hashes the three sizes.
    public func hash(into hasher: inout Swift.Hasher) { hasher.combine(_value) }
    /// The hash of the three sizes.
    public var hashValue: Swift.Int {
    get { _value.hashValue }
  }
    /// The same range as an Objective-C object.
    internal var _object: __UISplitArrangementDimensionRange {
      let object = __UISplitArrangementDimensionRange()
      object.minimum = minimum._object
      object.preferred = preferred._object
      object.maximum = maximum._object
      return object
    }
  }
  /// The properties of a place that was given none: automatic ranges and no
  /// priority.
  public var defaultViewProperties: UIKit.UISplitArrangement.ViewProperties {
    get { ViewProperties() }
  }
  /// Sets how a place is sized.
  public mutating func setViewProperties(_ properties: UIKit.UISplitArrangement.ViewProperties, for placement: UIArrangementViewController.ViewPlacement) {
    _properties[placement] = properties
  }
  /// The same arrangement, dividing only along these axes.
  public func axes(_ axes: UIKit.UIAxis) -> UIKit.UISplitArrangement {
    var made = self
    made._axes = axes
    return made
  }
}
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
extension UIKit.UISplitArrangement : _UIArrangementBridging {
  internal func _makeArrangementObject() -> __UIArrangement {
    let object = __UISplitArrangement.splitArrangement()
    object.axes = _axes
    for (placement, properties) in _properties {
      let kept = __UISplitArrangementViewProperties()
      kept.width = properties.width._object
      kept.height = properties.height._object
      kept.layoutPriority = properties.layoutPriority
      object.setViewProperties(kept, for: placement._objectValue)
    }
    return object
  }
}
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
extension UIArrangementViewController.Arrangement where Self == UIKit.UISplitArrangement {
  /// A new split arrangement.
  @_alwaysEmitIntoClient public static var split: UIKit.UISplitArrangement {
    get { UIKit.UISplitArrangement() }
  }
}
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
extension UIArrangementViewController {
  /// One of the two places of an arrangement view controller.
  @available(anyAppleOS 27.1, *)
  @available(watchOS, unavailable)
  public struct ViewPlacement : Swift.Equatable, Swift.Hashable, Swift.Sendable {
    internal var _place: ArrangementPlace
    internal init(_place: ArrangementPlace) { self._place = _place }
    /// The main place.
    public static var primary: UIArrangementViewController.ViewPlacement {
    get { ViewPlacement(_place: .primary) }
  }
    /// The second place, beside or over the main one.
    public static var secondary: UIArrangementViewController.ViewPlacement {
    get { ViewPlacement(_place: .secondary) }
  }
    /// Places are equal when they are the same place.
    public static func == (a: UIArrangementViewController.ViewPlacement, b: UIArrangementViewController.ViewPlacement) -> Swift.Bool { a._place == b._place }
    /// Hashes the place.
    public func hash(into hasher: inout Swift.Hasher) { hasher.combine(_place) }
    /// The hash of the place.
    public var hashValue: Swift.Int {
    get { _place.hashValue }
  }
    /// The place as the Objective-C enumeration has it.
    internal var _objectValue: __UIArrangementViewControllerViewPlacement {
      __UIArrangementViewControllerViewPlacement(rawValue: _place.rawValue)!
    }
    /// The place of an Objective-C value; nil for none.
    internal init?(_objectValue: __UIArrangementViewControllerViewPlacement) {
      guard let place = ArrangementPlace(rawValue: _objectValue.rawValue) else { return nil }
      _place = place
    }
  }
  /// A way to lay out the places of an arrangement view controller.
  @available(anyAppleOS 27.1, *)
  @available(watchOS, unavailable)
  public protocol Arrangement {
    associatedtype ViewProperties
    var defaultViewProperties: Self.ViewProperties { get }
    mutating func setViewProperties(_ properties: Self.ViewProperties, for placement: UIArrangementViewController.ViewPlacement)
  }
  #if compiler(>=5.3) && $TildeSendable
  /// How one place of an arrangement is shown.
  @available(anyAppleOS 27.1, *)
  @available(watchOS, unavailable)
  public struct ViewState : ~Swift.Sendable {
    internal var _object: __UIArrangementViewState
    /// The place's stacking order: higher is in front.
    public var zIndex: Swift.Int {
    get { _object.zIndex }
  }
    /// The axis along which a split arrangement divides the place from the other.
    public var splitAxis: UIKit.UIAxis {
    get { _object.splitAxis }
  }
    /// Whether the place is not shown.
    public var isHidden: Swift.Bool {
    get { _object.isHidden }
  }
  }
  #else
  /// How one place of an arrangement is shown.
  @available(anyAppleOS 27.1, *)
  @available(watchOS, unavailable)
  public struct ViewState {
    internal var _object: __UIArrangementViewState
    /// The place's stacking order: higher is in front.
    public var zIndex: Swift.Int {
    get { _object.zIndex }
  }
    /// The axis along which a split arrangement divides the place from the other.
    public var splitAxis: UIKit.UIAxis {
    get { _object.splitAxis }
  }
    /// Whether the place is not shown.
    public var isHidden: Swift.Bool {
    get { _object.isHidden }
  }
  }
  #endif
  /// Changes the arrangement and lays the places out again. An arrangement
  /// of a type other than the split and overlay arrangements leaves the
  /// current one in place.
  @_Concurrency.MainActor @preconcurrency final public func updateArrangement<A>(_ arrangement: A, animated: Swift.Bool = false) where A : UIArrangementViewController.Arrangement {
    guard let bridging = arrangement as? any _UIArrangementBridging else { return }
    __update(bridging._makeArrangementObject(), animated: animated)
  }
  /// How a place is shown.
  @_Concurrency.MainActor @preconcurrency final public func state(for placement: UIArrangementViewController.ViewPlacement) -> UIArrangementViewController.ViewState? {
    __state(for: placement._objectValue).map { ViewState(_object: $0) }
  }
  /// The child in a place.
  @_Concurrency.MainActor @preconcurrency final public func viewController(for placement: UIArrangementViewController.ViewPlacement) -> UIViewController? {
    __viewController(for: placement._objectValue)
  }
  /// The place of a child, or nil when it was not given one.
  @_Concurrency.MainActor @preconcurrency final public func placement(for viewController: UIViewController) -> UIArrangementViewController.ViewPlacement? {
    ViewPlacement(_objectValue: __placement(for: viewController))
  }
  /// Puts a child in a place, replacing the one there; nil empties the place.
  @_Concurrency.MainActor @preconcurrency final public func setViewController(_ viewController: UIViewController?, for placement: UIArrangementViewController.ViewPlacement, animated: Swift.Bool = false) {
    __setViewController(viewController, for: placement._objectValue, animated: animated)
  }
}
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
extension UIKit.UIOverlayArrangement : UIArrangementViewController.Arrangement {}
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
extension UIKit.UISplitArrangement : UIArrangementViewController.Arrangement {}
