// Traits as Swift types: their definitions, the system's traits with their
// names and defaults, and overrides as a value of traits set.
import Foundation

@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public protocol UIMutableTraits {
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition { get set }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == CoreFoundation.CGFloat { get set }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == CoreFoundation.CGFloat? { get set }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Double { get set }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Double? { get set }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Int { get set }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Int? { get set }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Bool { get set }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit._UICustomRawRepresentableTraitDefinition { get set }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == CoreFoundation.CGFloat { get set }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == Swift.Double { get set }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == Swift.Int { get set }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable { get set }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == CoreFoundation.CGFloat { get set }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == Swift.Double { get set }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == Swift.Int { get set }
}
/// The traits a view, view controller or scene sets for what it contains, by trait.
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public struct UITraitOverrides : UIKit.UIMutableTraits {
  /// One trait's override: the trait's name and its value.
  struct _Entry {
    var name: Swift.String
    var value: Any
  }
  /// The overrides, by trait type.
  var _entries: [Swift.ObjectIdentifier: _Entry] = [:]
  /// The traits overridden, in the order they were first set.
  var _order: [Swift.ObjectIdentifier] = []
  /// Overrides with no trait set.
  init() {}
  /// Whether the trait has a value set, unspecified included.
  public func contains(_ trait: UIKit.UITrait) -> Swift.Bool { _entries[Swift.ObjectIdentifier(trait)] != nil }
  /// Takes the trait's value out; a trait with none is left as it is.
  public mutating func remove(_ trait: UIKit.UITrait) {
    let key = Swift.ObjectIdentifier(trait)
    guard _entries.removeValue(forKey: key) != nil else { return }
    _order.removeAll { $0 == key }
  }
  /// The value set for a trait.
  func _value<T: UIKit.UITraitDefinition>(_ trait: T.Type) -> T.Value {
    // QUIRK: reading a trait with no override stops the program ("Can't return value for
    // trait ... that has no override"); observed with a probe on Mac Catalyst 27.0. Not
    // pinned by a test, since a test cannot survive the stop.
    guard let entry = _entries[Swift.ObjectIdentifier(trait)] else {
      fatalError("Can't return value for trait \(T.name) that has no override")
    }
    return entry.value as! T.Value
  }
  /// Sets the value for a trait, keeping its place if it already had one.
  mutating func _set<T: UIKit.UITraitDefinition>(_ trait: T.Type, _ value: T.Value) {
    let key = Swift.ObjectIdentifier(trait)
    if _entries[key] == nil { _order.append(key) }
    _entries[key] = _Entry(name: T.name, value: value)
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition {
    get { _value(trait) }
    set { _set(trait, newValue) }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == CoreFoundation.CGFloat {
    get { _value(trait) }
    set { _set(trait, newValue) }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == CoreFoundation.CGFloat? {
    get { _value(trait) }
    set { _set(trait, newValue) }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Double {
    get { _value(trait) }
    set { _set(trait, newValue) }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Double? {
    get { _value(trait) }
    set { _set(trait, newValue) }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Int {
    get { _value(trait) }
    set { _set(trait, newValue) }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Int? {
    get { _value(trait) }
    set { _set(trait, newValue) }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Bool {
    get { _value(trait) }
    set { _set(trait, newValue) }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit._UICustomRawRepresentableTraitDefinition {
    get { _value(trait) }
    set { _set(trait, newValue) }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == CoreFoundation.CGFloat {
    get { _value(trait) }
    set { _set(trait, newValue) }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == Swift.Double {
    get { _value(trait) }
    set { _set(trait, newValue) }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == Swift.Int {
    get { _value(trait) }
    set { _set(trait, newValue) }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable {
    get { _value(trait) }
    set { _set(trait, newValue) }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == CoreFoundation.CGFloat {
    get { _value(trait) }
    set { _set(trait, newValue) }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == Swift.Double {
    get { _value(trait) }
    set { _set(trait, newValue) }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == Swift.Int {
    get { _value(trait) }
    set { _set(trait, newValue) }
  }
}
/// The system trait TabAccessoryEnvironment; its values are recorded from the system's.
@available(iOS 26.0, *)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
public struct UITraitTabAccessoryEnvironment : UIKit.UITraitDefinition {
  public static let defaultValue: UITabAccessory.Environment = UITabAccessory.Environment(rawValue: 0)!
  public static let name: Swift.String = "TabAccessoryEnvironment"
  public static let identifier: Swift.String = "UITraitTabAccessoryEnvironment"
  public static let affectsColorAppearance: Swift.Bool = false
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 26.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @available(visionOS, unavailable)
  public typealias Value = UITabAccessory.Environment
}
@available(iOS 26.0, *)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitTabAccessoryEnvironment.
  public var tabAccessoryEnvironment: UITabAccessory.Environment {
    get { self[UITraitTabAccessoryEnvironment.self] }
    set { self[UITraitTabAccessoryEnvironment.self] = newValue }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public protocol UITraitDefinition {
  associatedtype Value
  static var defaultValue: Self.Value { get }
  static var identifier: Swift.String { get }
  static var name: Swift.String { get }
  static var affectsColorAppearance: Swift.Bool { get }
  static var _defaultValueRepresentsUnspecified: Swift.Bool { get }
  static var _isPrivate: Swift.Bool { get }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public typealias UITrait = any UIKit.UITraitDefinition.Type
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UITraitDefinition {
  /// No identifier: a trait of the program's own is told apart by its type.
  public static var identifier: Swift.String {
    get { "" }
  }
  /// The name of the type.
  public static var name: Swift.String {
    get { "\(Self.self)" }
  }
  /// Colors do not depend on the trait unless it says so.
  public static var affectsColorAppearance: Swift.Bool {
    get { false }
  }
  /// Whether the default value is nil, and so stands for a value not specified.
  public static var _defaultValueRepresentsUnspecified: Swift.Bool {
    get { (defaultValue as? any _UITraitOptionalValue)?._isNone ?? false }
  }
  /// A trait of the program's own is public.
  public static var _isPrivate: Swift.Bool {
    get { false }
  }
}

/// An optional, which can say whether it is empty whatever its wrapped type.
private protocol _UITraitOptionalValue {
  var _isNone: Swift.Bool { get }
}

extension Swift.Optional : _UITraitOptionalValue {
  fileprivate var _isNone: Swift.Bool { self == nil }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public protocol _UICustomRawRepresentableTraitDefinition : UIKit.UITraitDefinition {
  associatedtype _CustomRawValue
  static func _customRawValue(for value: Self.Value) -> Self._CustomRawValue
  static func _value(from customRawValue: Self._CustomRawValue) -> Self.Value?
}
/// The system trait UserInterfaceIdiom; its values are recorded from the system's.
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public struct UITraitUserInterfaceIdiom : UIKit.UITraitDefinition {
  public static let defaultValue: UIUserInterfaceIdiom = UIUserInterfaceIdiom(rawValue: -1)!
  public static let name: Swift.String = "UserInterfaceIdiom"
  public static let identifier: Swift.String = "UITraitUserInterfaceIdiom"
  public static let affectsColorAppearance: Swift.Bool = true
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  public typealias Value = UIUserInterfaceIdiom
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitUserInterfaceIdiom.
  public var userInterfaceIdiom: UIUserInterfaceIdiom {
    get { self[UITraitUserInterfaceIdiom.self] }
    set { self[UITraitUserInterfaceIdiom.self] = newValue }
  }
}
/// The system trait UserInterfaceStyle; its values are recorded from the system's.
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public struct UITraitUserInterfaceStyle : UIKit.UITraitDefinition {
  public static let defaultValue: UIUserInterfaceStyle = UIUserInterfaceStyle(rawValue: 0)!
  public static let name: Swift.String = "UserInterfaceStyle"
  public static let identifier: Swift.String = "UITraitUserInterfaceStyle"
  public static let affectsColorAppearance: Swift.Bool = true
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  public typealias Value = UIUserInterfaceStyle
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitUserInterfaceStyle.
  public var userInterfaceStyle: UIUserInterfaceStyle {
    get { self[UITraitUserInterfaceStyle.self] }
    set { self[UITraitUserInterfaceStyle.self] = newValue }
  }
}
/// The system trait LayoutDirection; its values are recorded from the system's.
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public struct UITraitLayoutDirection : UIKit.UITraitDefinition {
  public static let defaultValue: UITraitEnvironmentLayoutDirection = UITraitEnvironmentLayoutDirection(rawValue: -1)!
  public static let name: Swift.String = "LayoutDirection"
  public static let identifier: Swift.String = "UITraitLayoutDirection"
  public static let affectsColorAppearance: Swift.Bool = false
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  public typealias Value = UITraitEnvironmentLayoutDirection
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitLayoutDirection.
  public var layoutDirection: UITraitEnvironmentLayoutDirection {
    get { self[UITraitLayoutDirection.self] }
    set { self[UITraitLayoutDirection.self] = newValue }
  }
}
/// The system trait DisplayScale; its values are recorded from the system's.
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public struct UITraitDisplayScale : UIKit.UITraitDefinition {
  public static let defaultValue: CoreFoundation.CGFloat = 0.0
  public static let name: Swift.String = "DisplayScale"
  public static let identifier: Swift.String = "UITraitDisplayScale"
  public static let affectsColorAppearance: Swift.Bool = false
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  public typealias Value = CoreFoundation.CGFloat
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitDisplayScale.
  public var displayScale: CoreFoundation.CGFloat {
    get { self[UITraitDisplayScale.self] }
    set { self[UITraitDisplayScale.self] = newValue }
  }
}
/// The system trait HorizontalSizeClass; its values are recorded from the system's.
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public struct UITraitHorizontalSizeClass : UIKit.UITraitDefinition {
  public static let defaultValue: UIUserInterfaceSizeClass = UIUserInterfaceSizeClass(rawValue: 0)!
  public static let name: Swift.String = "HorizontalSizeClass"
  public static let identifier: Swift.String = "UITraitHorizontalSizeClass"
  public static let affectsColorAppearance: Swift.Bool = false
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  public typealias Value = UIUserInterfaceSizeClass
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitHorizontalSizeClass.
  public var horizontalSizeClass: UIUserInterfaceSizeClass {
    get { self[UITraitHorizontalSizeClass.self] }
    set { self[UITraitHorizontalSizeClass.self] = newValue }
  }
}
/// The system trait VerticalSizeClass; its values are recorded from the system's.
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public struct UITraitVerticalSizeClass : UIKit.UITraitDefinition {
  public static let defaultValue: UIUserInterfaceSizeClass = UIUserInterfaceSizeClass(rawValue: 0)!
  public static let name: Swift.String = "VerticalSizeClass"
  public static let identifier: Swift.String = "UITraitVerticalSizeClass"
  public static let affectsColorAppearance: Swift.Bool = false
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  public typealias Value = UIUserInterfaceSizeClass
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitVerticalSizeClass.
  public var verticalSizeClass: UIUserInterfaceSizeClass {
    get { self[UITraitVerticalSizeClass.self] }
    set { self[UITraitVerticalSizeClass.self] = newValue }
  }
}
/// The system trait ForceTouchCapability; its values are recorded from the system's.
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public struct UITraitForceTouchCapability : UIKit.UITraitDefinition {
  public static let defaultValue: UIForceTouchCapability = UIForceTouchCapability(rawValue: 0)!
  public static let name: Swift.String = "ForceTouchCapability"
  public static let identifier: Swift.String = "UITraitForceTouchCapability"
  public static let affectsColorAppearance: Swift.Bool = false
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  public typealias Value = UIForceTouchCapability
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitForceTouchCapability.
  public var forceTouchCapability: UIForceTouchCapability {
    get { self[UITraitForceTouchCapability.self] }
    set { self[UITraitForceTouchCapability.self] = newValue }
  }
}
/// The system trait PreferredContentSizeCategory; its values are recorded from the system's.
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public struct UITraitPreferredContentSizeCategory : UIKit.UITraitDefinition {
  public static let defaultValue: UIContentSizeCategory = UIContentSizeCategory(rawValue: UIContentSizeCategoryUnspecified)
  public static let name: Swift.String = "PreferredContentSizeCategory"
  public static let identifier: Swift.String = "UITraitPreferredContentSizeCategory"
  public static let affectsColorAppearance: Swift.Bool = false
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  public typealias Value = UIContentSizeCategory
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitPreferredContentSizeCategory.
  public var preferredContentSizeCategory: UIContentSizeCategory {
    get { self[UITraitPreferredContentSizeCategory.self] }
    set { self[UITraitPreferredContentSizeCategory.self] = newValue }
  }
}
/// The system trait DisplayGamut; its values are recorded from the system's.
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public struct UITraitDisplayGamut : UIKit.UITraitDefinition {
  public static let defaultValue: UIDisplayGamut = UIDisplayGamut(rawValue: -1)!
  public static let name: Swift.String = "DisplayGamut"
  public static let identifier: Swift.String = "UITraitDisplayGamut"
  public static let affectsColorAppearance: Swift.Bool = true
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  public typealias Value = UIDisplayGamut
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitDisplayGamut.
  public var displayGamut: UIDisplayGamut {
    get { self[UITraitDisplayGamut.self] }
    set { self[UITraitDisplayGamut.self] = newValue }
  }
}
/// The system trait AccessibilityContrast; its values are recorded from the system's.
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public struct UITraitAccessibilityContrast : UIKit.UITraitDefinition {
  public static let defaultValue: UIAccessibilityContrast = UIAccessibilityContrast(rawValue: -1)!
  public static let name: Swift.String = "AccessibilityContrast"
  public static let identifier: Swift.String = "UITraitAccessibilityContrast"
  public static let affectsColorAppearance: Swift.Bool = true
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  public typealias Value = UIAccessibilityContrast
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitAccessibilityContrast.
  public var accessibilityContrast: UIAccessibilityContrast {
    get { self[UITraitAccessibilityContrast.self] }
    set { self[UITraitAccessibilityContrast.self] = newValue }
  }
}
/// The system trait UserInterfaceLevel; its values are recorded from the system's.
@available(iOS 17.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public struct UITraitUserInterfaceLevel : UIKit.UITraitDefinition {
  public static let defaultValue: UIUserInterfaceLevel = UIUserInterfaceLevel(rawValue: -1)!
  public static let name: Swift.String = "UserInterfaceLevel"
  public static let identifier: Swift.String = "UITraitUserInterfaceLevel"
  public static let affectsColorAppearance: Swift.Bool = true
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 17.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  public typealias Value = UIUserInterfaceLevel
}
@available(iOS 17.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitUserInterfaceLevel.
  public var userInterfaceLevel: UIUserInterfaceLevel {
    get { self[UITraitUserInterfaceLevel.self] }
    set { self[UITraitUserInterfaceLevel.self] = newValue }
  }
}
/// The system trait LegibilityWeight; its values are recorded from the system's.
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public struct UITraitLegibilityWeight : UIKit.UITraitDefinition {
  public static let defaultValue: UILegibilityWeight = UILegibilityWeight(rawValue: -1)!
  public static let name: Swift.String = "LegibilityWeight"
  public static let identifier: Swift.String = "UITraitLegibilityWeight"
  public static let affectsColorAppearance: Swift.Bool = false
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  public typealias Value = UILegibilityWeight
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitLegibilityWeight.
  public var legibilityWeight: UILegibilityWeight {
    get { self[UITraitLegibilityWeight.self] }
    set { self[UITraitLegibilityWeight.self] = newValue }
  }
}
/// The system trait ActiveAppearance; its values are recorded from the system's.
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public struct UITraitActiveAppearance : UIKit.UITraitDefinition {
  public static let defaultValue: UIUserInterfaceActiveAppearance = UIUserInterfaceActiveAppearance(rawValue: -1)!
  public static let name: Swift.String = "ActiveAppearance"
  public static let identifier: Swift.String = "UITraitActiveAppearance"
  public static let affectsColorAppearance: Swift.Bool = true
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  public typealias Value = UIUserInterfaceActiveAppearance
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitActiveAppearance.
  public var activeAppearance: UIUserInterfaceActiveAppearance {
    get { self[UITraitActiveAppearance.self] }
    set { self[UITraitActiveAppearance.self] = newValue }
  }
}
/// The system trait ToolbarItemPresentationSize; its values are recorded from the system's.
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public struct UITraitToolbarItemPresentationSize : UIKit.UITraitDefinition {
  public static let defaultValue: UINSToolbarItemPresentationSize = UINSToolbarItemPresentationSize(rawValue: -1)!
  public static let name: Swift.String = "ToolbarItemPresentationSize"
  public static let identifier: Swift.String = "UITraitToolbarItemPresentationSize"
  public static let affectsColorAppearance: Swift.Bool = false
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  public typealias Value = UINSToolbarItemPresentationSize
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitToolbarItemPresentationSize.
  public var toolbarItemPresentationSize: UINSToolbarItemPresentationSize {
    get { self[UITraitToolbarItemPresentationSize.self] }
    set { self[UITraitToolbarItemPresentationSize.self] = newValue }
  }
}
/// The system trait ImageDynamicRange; its values are recorded from the system's.
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public struct UITraitImageDynamicRange : UIKit.UITraitDefinition {
  public static let defaultValue: UIImage.DynamicRange = UIImage.DynamicRange(rawValue: -1)!
  public static let name: Swift.String = "ImageDynamicRange"
  public static let identifier: Swift.String = "UITraitImageDynamicRange"
  public static let affectsColorAppearance: Swift.Bool = false
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  public typealias Value = UIImage.DynamicRange
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitImageDynamicRange.
  public var imageDynamicRange: UIImage.DynamicRange {
    get { self[UITraitImageDynamicRange.self] }
    set { self[UITraitImageDynamicRange.self] = newValue }
  }
}
/// The system trait SceneCaptureState; its values are recorded from the system's.
@available(iOS 17.0, tvOS 17.0, visionOS 1.0, *)
@available(watchOS, unavailable)
public struct UITraitSceneCaptureState : UIKit.UITraitDefinition {
  public static let defaultValue: UISceneCaptureState = UISceneCaptureState(rawValue: -1)!
  public static let name: Swift.String = "SceneCaptureState"
  public static let identifier: Swift.String = "UITraitSceneCaptureState"
  public static let affectsColorAppearance: Swift.Bool = false
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 17.0, tvOS 17.0, visionOS 1.0, *)
  @available(watchOS, unavailable)
  public typealias Value = UISceneCaptureState
}
@available(iOS 17.0, tvOS 17.0, visionOS 1.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitSceneCaptureState.
  public var sceneCaptureState: UISceneCaptureState {
    get { self[UITraitSceneCaptureState.self] }
    set { self[UITraitSceneCaptureState.self] = newValue }
  }
}
/// The system trait TypesettingLanguage; its values are recorded from the system's.
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public struct UITraitTypesettingLanguage : UIKit.UITraitDefinition {
  public static let defaultValue: Foundation.Locale.Language? = nil
  public static let name: Swift.String = "TypesettingLanguage"
  public static let identifier: Swift.String = "UITraitTypesettingLanguage"
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  public typealias Value = Foundation.Locale.Language?
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UITraitTypesettingLanguage : UIKit._UICustomRawRepresentableTraitDefinition {
  /// The language's code, without script or region (`zh` for `zh-Hans-CN`).
  public static func _customRawValue(for value: Foundation.Locale.Language?) -> Swift.String? {
    value?.languageCode?.identifier
  }
  /// The language a code names; none for no code.
  public static func _value(from customRawValue: Swift.String?) -> Foundation.Locale.Language?? {
    guard let customRawValue else { return nil }
    return .some(Foundation.Locale.Language(identifier: customRawValue))
  }
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  public typealias _CustomRawValue = Swift.String?
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitTypesettingLanguage.
  public var typesettingLanguage: Foundation.Locale.Language? {
    get { self[UITraitTypesettingLanguage.self] }
    set { self[UITraitTypesettingLanguage.self] = newValue }
  }
}
/// The system trait ResolvesNaturalAlignmentWithBaseWritingDirection; its values are recorded from the system's.
@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
public struct UITraitResolvesNaturalAlignmentWithBaseWritingDirection : UIKit.UITraitDefinition {
  public static let defaultValue: Swift.Bool? = nil
  public static let name: Swift.String = "ResolvesNaturalAlignmentWithBaseWritingDirection"
  public static let identifier: Swift.String = "UITraitResolvesNaturalAlignmentWithBaseWritingDirection"
  public static let affectsColorAppearance: Swift.Bool = false
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public typealias Value = Swift.Bool?
}
@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitResolvesNaturalAlignmentWithBaseWritingDirection.
  public var resolvesNaturalAlignmentWithBaseWritingDirection: Swift.Bool {
    // QUIRK: with the trait unspecified (nil) this reads true; observed in a new trait
    // collection's mutations on Mac Catalyst 27.0, pinned by OverlayTests.
    get { self[UITraitResolvesNaturalAlignmentWithBaseWritingDirection.self] ?? true }
    set { self[UITraitResolvesNaturalAlignmentWithBaseWritingDirection.self] = newValue }
  }
}
/// The system trait SystemPrefersReducedResourceUsage; its values are recorded from the system's.
@available(iOS 27.0, tvOS 27.0, visionOS 27.0, *)
@available(watchOS, unavailable)
public struct UITraitSystemPrefersReducedResourceUsage : UIKit.UITraitDefinition {
  public static let defaultValue: Swift.Bool = false
  public static let name: Swift.String = "SystemPrefersReducedResourceUsage"
  public static let identifier: Swift.String = "UITraitSystemPrefersReducedResourceUsage"
  public static let affectsColorAppearance: Swift.Bool = false
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 27.0, tvOS 27.0, visionOS 27.0, *)
  @available(watchOS, unavailable)
  public typealias Value = Swift.Bool
}
@available(iOS 27.0, tvOS 27.0, visionOS 27.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitSystemPrefersReducedResourceUsage.
  public var systemPrefersReducedResourceUsage: Swift.Bool {
    get { self[UITraitSystemPrefersReducedResourceUsage.self] }
    set { self[UITraitSystemPrefersReducedResourceUsage.self] = newValue }
  }
}
/// The system trait HDRHeadroomUsageLimit; its values are recorded from the system's.
@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
public struct UITraitHDRHeadroomUsageLimit : UIKit.UITraitDefinition {
  public static let defaultValue: UIHDRHeadroomUsageLimit = UIHDRHeadroomUsageLimit(rawValue: -1)!
  public static let name: Swift.String = "HDRHeadroomUsageLimit"
  public static let identifier: Swift.String = "UITraitHDRHeadroomUsageLimit"
  public static let affectsColorAppearance: Swift.Bool = false
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public typealias Value = UIHDRHeadroomUsageLimit
}
@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitHDRHeadroomUsageLimit.
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public var headroomUsageLimit: UIKit.UITraitHDRHeadroomUsageLimit.Value {
    get { self[UITraitHDRHeadroomUsageLimit.self] }
    set { self[UITraitHDRHeadroomUsageLimit.self] = newValue }
  }
}
/// The system trait NavigationTitleAlignment; its values are recorded from the system's.
@available(iOS 27.2, tvOS 27.2, visionOS 27.2, *)
@available(watchOS, unavailable)
public struct UITraitNavigationTitleAlignment : UIKit.UITraitDefinition {
  public static let defaultValue: UINavigationItem.TitleAlignment = UINavigationItem.TitleAlignment(rawValue: 0)!
  public static let name: Swift.String = "NavigationTitleAlignment"
  public static let identifier: Swift.String = "UITraitNavigationTitleAlignment"
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  @available(iOS 27.2, tvOS 27.2, visionOS 27.2, *)
  @available(watchOS, unavailable)
  public typealias Value = UINavigationItem.TitleAlignment
}
@available(iOS 27.2, tvOS 27.2, visionOS 27.2, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitNavigationTitleAlignment.
  @available(iOS 27.2, tvOS 27.2, visionOS 27.2, *)
  @available(watchOS, unavailable)
  public var navigationTitleAlignment: UINavigationItem.TitleAlignment {
    get { self[UITraitNavigationTitleAlignment.self] }
    set { self[UITraitNavigationTitleAlignment.self] = newValue }
  }
}
/// The system trait SplitViewControllerLayoutEnvironment; its values are recorded from the system's.
@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
public struct UITraitSplitViewControllerLayoutEnvironment : UIKit.UITraitDefinition {
  public static let defaultValue: UISplitViewController.LayoutEnvironment = UISplitViewController.LayoutEnvironment(rawValue: 0)!
  public static let name: Swift.String = "SplitViewControllerLayoutEnvironment"
  public static let identifier: Swift.String = "UITraitSplitViewControllerLayoutEnvironment"
  public static let affectsColorAppearance: Swift.Bool = false
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = false
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public typealias Value = UISplitViewController.LayoutEnvironment
}
@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitSplitViewControllerLayoutEnvironment.
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public var splitViewControllerLayoutEnvironment: UISplitViewController.LayoutEnvironment {
    get { self[UITraitSplitViewControllerLayoutEnvironment.self] }
    set { self[UITraitSplitViewControllerLayoutEnvironment.self] = newValue }
  }
}
/// The system trait ListEnvironment; its values are recorded from the system's.
@available(iOS 18.0, tvOS 18.0, visionOS 2.0, *)
@available(watchOS, unavailable)
public struct UITraitListEnvironment : UIKit.UITraitDefinition {
  public static let defaultValue: UIListEnvironment = UIListEnvironment(rawValue: 0)!
  public static let name: Swift.String = "ListEnvironment"
  public static let identifier: Swift.String = "UITraitListEnvironment"
  public static let affectsColorAppearance: Swift.Bool = true
  public static let _defaultValueRepresentsUnspecified: Swift.Bool = true
  public static let _isPrivate: Swift.Bool = false
  @available(iOS 18.0, tvOS 18.0, visionOS 2.0, *)
  @available(watchOS, unavailable)
  public typealias Value = UIListEnvironment
}
@available(iOS 18.0, tvOS 18.0, visionOS 2.0, *)
@available(watchOS, unavailable)
extension UIKit.UIMutableTraits {
  /// The value of UITraitListEnvironment.
  public var listEnvironment: UIListEnvironment {
    get { self[UITraitListEnvironment.self] }
    set { self[UITraitListEnvironment.self] = newValue }
  }
}


@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UITraitOverrides : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  /// "no overrides", or the overridden traits by name with their values.
  public var description: Swift.String {
    get {
      guard !_order.isEmpty else { return "<UITraitOverrides; no overrides>" }
      let items = _order.compactMap { _entries[$0] }.map { "\($0.name) = \($0.value)" }
      return "<UITraitOverrides; overrides = { \(items.joined(separator: ", ")) }>"
    }
  }
  /// The same as the description.
  public var debugDescription: Swift.String {
    get { description }
  }
  /// A mirror with no children: the overrides show only through the description.
  public var customMirror: Swift.Mirror {
    get { Swift.Mirror(self, children: [:]) }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIView : UIKit.UITraitChangeObservable {
  /// The traits this object overrides for what it contains.
  @discardableResult
  @_Concurrency.MainActor public func registerForTraitChanges<Self>(_ traits: [UIKit.UITrait], handler: @escaping UIView.TraitChangeHandler<Self>) -> any UITraitChangeRegistration where Self : UITraitEnvironment { fatalError("not implemented") }
  @discardableResult
  @_Concurrency.MainActor public func registerForTraitChanges(_ traits: [UIKit.UITrait], target: Any, action: ObjectiveC.Selector) -> any UITraitChangeRegistration { fatalError("not implemented") }
  @discardableResult
  @_Concurrency.MainActor public func registerForTraitChanges(_ traits: [UIKit.UITrait], action: ObjectiveC.Selector) -> any UITraitChangeRegistration { fatalError("not implemented") }
  @_Concurrency.MainActor public func unregisterForTraitChanges(_ registration: any UITraitChangeRegistration) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public var traitOverrides: UIKit.UITraitOverrides {
    get { _UITraitOverridesStore.overrides(of: self) }
    set { _UITraitOverridesStore.setOverrides(newValue, of: self) }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIViewController : UIKit.UITraitChangeObservable {
  /// The traits this object overrides for what it contains.
  @discardableResult
  @_Concurrency.MainActor public func registerForTraitChanges<Self>(_ traits: [UIKit.UITrait], handler: @escaping UIViewController.TraitChangeHandler<Self>) -> any UITraitChangeRegistration where Self : UITraitEnvironment { fatalError("not implemented") }
  @discardableResult
  @_Concurrency.MainActor public func registerForTraitChanges(_ traits: [UIKit.UITrait], target: Any, action: ObjectiveC.Selector) -> any UITraitChangeRegistration { fatalError("not implemented") }
  @discardableResult
  @_Concurrency.MainActor public func registerForTraitChanges(_ traits: [UIKit.UITrait], action: ObjectiveC.Selector) -> any UITraitChangeRegistration { fatalError("not implemented") }
  @_Concurrency.MainActor public func unregisterForTraitChanges(_ registration: any UITraitChangeRegistration) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public var traitOverrides: UIKit.UITraitOverrides {
    get { _UITraitOverridesStore.overrides(of: self) }
    set { _UITraitOverridesStore.setOverrides(newValue, of: self) }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIPresentationController : UIKit.UITraitChangeObservable {
  /// The traits this object overrides for what it contains.
  @discardableResult
  @_Concurrency.MainActor public func registerForTraitChanges<Self>(_ traits: [UIKit.UITrait], handler: @escaping UIPresentationController.TraitChangeHandler<Self>) -> any UITraitChangeRegistration where Self : UITraitEnvironment { fatalError("not implemented") }
  @discardableResult
  @_Concurrency.MainActor public func registerForTraitChanges(_ traits: [UIKit.UITrait], target: Any, action: ObjectiveC.Selector) -> any UITraitChangeRegistration { fatalError("not implemented") }
  @discardableResult
  @_Concurrency.MainActor public func registerForTraitChanges(_ traits: [UIKit.UITrait], action: ObjectiveC.Selector) -> any UITraitChangeRegistration { fatalError("not implemented") }
  @_Concurrency.MainActor public func unregisterForTraitChanges(_ registration: any UITraitChangeRegistration) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public var traitOverrides: UIKit.UITraitOverrides {
    get { _UITraitOverridesStore.overrides(of: self) }
    set { _UITraitOverridesStore.setOverrides(newValue, of: self) }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIWindowScene : UIKit.UITraitChangeObservable {
  /// The traits this object overrides for what it contains.
  @discardableResult
  @_Concurrency.MainActor public func registerForTraitChanges<Self>(_ traits: [UIKit.UITrait], handler: @escaping UIWindowScene.TraitChangeHandler<Self>) -> any UITraitChangeRegistration where Self : UITraitEnvironment { fatalError("not implemented") }
  @discardableResult
  @_Concurrency.MainActor public func registerForTraitChanges(_ traits: [UIKit.UITrait], target: Any, action: ObjectiveC.Selector) -> any UITraitChangeRegistration { fatalError("not implemented") }
  @discardableResult
  @_Concurrency.MainActor public func registerForTraitChanges(_ traits: [UIKit.UITrait], action: ObjectiveC.Selector) -> any UITraitChangeRegistration { fatalError("not implemented") }
  @_Concurrency.MainActor public func unregisterForTraitChanges(_ registration: any UITraitChangeRegistration) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public var traitOverrides: UIKit.UITraitOverrides {
    get { _UITraitOverridesStore.overrides(of: self) }
    set { _UITraitOverridesStore.setOverrides(newValue, of: self) }
  }
}

/// Keeps each object's trait overrides with the object.
@available(iOS 17.0, tvOS 17.0, *)
private enum _UITraitOverridesStore {
  /// The box an object holds its overrides in.
  final class Box {
    var overrides: UITraitOverrides
    init(_ overrides: UITraitOverrides) { self.overrides = overrides }
  }

  /// The address the boxes are attached under.
  static let key = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)

  static func overrides(of object: AnyObject) -> UITraitOverrides {
    (objc_getAssociatedObject(object, key) as? Box)?.overrides ?? UITraitOverrides()
  }

  static func setOverrides(_ overrides: UITraitOverrides, of object: AnyObject) {
    objc_setAssociatedObject(object, key, Box(overrides), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
  }
}
