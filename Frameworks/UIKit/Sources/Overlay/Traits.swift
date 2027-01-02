// Traits as Swift types: their definitions, the system's traits with their
// names and defaults, and overrides as a value of traits set.
import Foundation
import UIKitPrivate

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
  /// The Objective-C overrides of the object these belong to, which every
  /// change is passed on to, so that it reaches the object's traits.
  var _objc: (any __UITraitOverrides)?
  /// Overrides with no trait set.
  init() {}
  /// Passes a change on to the object's Objective-C overrides, which keep
  /// a trait the program defines under its key.
  func _writeThrough<T: UIKit.UITraitDefinition>(_ trait: T.Type, _ change: (inout _UIMutableTraitsBridge) -> Swift.Void) {
    guard let _objc else { return }
    var bridge = _UIMutableTraitsBridge(storage: _UIObjCMutableTraits(traits: _objc))
    change(&bridge)
  }
  /// Whether the trait has a value set, unspecified included.
  public func contains(_ trait: UIKit.UITrait) -> Swift.Bool { _entries[Swift.ObjectIdentifier(trait)] != nil }
  /// Takes the trait's value out; a trait with none is left as it is.
  public mutating func remove(_ trait: UIKit.UITrait) {
    let key = Swift.ObjectIdentifier(trait)
    guard _entries.removeValue(forKey: key) != nil else { return }
    _order.removeAll { $0 == key }
    if let found = NSClassFromString(trait.identifier) as? any __UITraitDefinition.Type {
      _objc?.removeTrait(found)
    } else {
      (_objc as? TraitEditor)?.removeSwiftTrait(_UISystemTraits.swiftKey(trait))
    }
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
    set { _set(trait, newValue); _writeThrough(trait) { $0[trait] = newValue } }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == CoreFoundation.CGFloat {
    get { _value(trait) }
    set { _set(trait, newValue); _writeThrough(trait) { $0[trait] = newValue } }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == CoreFoundation.CGFloat? {
    get { _value(trait) }
    set { _set(trait, newValue); _writeThrough(trait) { $0[trait] = newValue } }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Double {
    get { _value(trait) }
    set { _set(trait, newValue); _writeThrough(trait) { $0[trait] = newValue } }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Double? {
    get { _value(trait) }
    set { _set(trait, newValue); _writeThrough(trait) { $0[trait] = newValue } }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Int {
    get { _value(trait) }
    set { _set(trait, newValue); _writeThrough(trait) { $0[trait] = newValue } }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Int? {
    get { _value(trait) }
    set { _set(trait, newValue); _writeThrough(trait) { $0[trait] = newValue } }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Bool {
    get { _value(trait) }
    set { _set(trait, newValue); _writeThrough(trait) { $0[trait] = newValue } }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit._UICustomRawRepresentableTraitDefinition {
    get { _value(trait) }
    set { _set(trait, newValue); _writeThrough(trait) { $0[trait] = newValue } }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == CoreFoundation.CGFloat {
    get { _value(trait) }
    set { _set(trait, newValue); _writeThrough(trait) { $0[trait] = newValue } }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == Swift.Double {
    get { _value(trait) }
    set { _set(trait, newValue); _writeThrough(trait) { $0[trait] = newValue } }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == Swift.Int {
    get { _value(trait) }
    set { _set(trait, newValue); _writeThrough(trait) { $0[trait] = newValue } }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable {
    get { _value(trait) }
    set { _set(trait, newValue); _writeThrough(trait) { $0[trait] = newValue } }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == CoreFoundation.CGFloat {
    get { _value(trait) }
    set { _set(trait, newValue); _writeThrough(trait) { $0[trait] = newValue } }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == Swift.Double {
    get { _value(trait) }
    set { _set(trait, newValue); _writeThrough(trait) { $0[trait] = newValue } }
  }
  /// The value set for a trait; setting one adds it.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == Swift.Int {
    get { _value(trait) }
    set { _set(trait, newValue); _writeThrough(trait) { $0[trait] = newValue } }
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
  public static let defaultValue: UIContentSizeCategory = .unspecified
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
  @_Concurrency.MainActor public func registerForTraitChanges<Self>(_ traits: [UIKit.UITrait], handler: @escaping UIView.TraitChangeHandler<Self>) -> any UITraitChangeRegistration where Self : UITraitEnvironment {
    __registerForTraitChanges(_UISystemTraits.classes(of: traits)) { environment, previous in handler(environment as! Self, previous) }
  }
  @discardableResult
  @_Concurrency.MainActor public func registerForTraitChanges(_ traits: [UIKit.UITrait], target: Any, action: ObjectiveC.Selector) -> any UITraitChangeRegistration {
    __registerForTraitChanges(_UISystemTraits.classes(of: traits), withTarget: target, action: action)
  }
  @discardableResult
  @_Concurrency.MainActor public func registerForTraitChanges(_ traits: [UIKit.UITrait], action: ObjectiveC.Selector) -> any UITraitChangeRegistration {
    __registerForTraitChanges(_UISystemTraits.classes(of: traits), withAction: action)
  }
  @_Concurrency.MainActor public func unregisterForTraitChanges(_ registration: any UITraitChangeRegistration) { __unregisterForTraitChanges(registration) }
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
  @_Concurrency.MainActor public func registerForTraitChanges<Self>(_ traits: [UIKit.UITrait], handler: @escaping UIViewController.TraitChangeHandler<Self>) -> any UITraitChangeRegistration where Self : UITraitEnvironment {
    __registerForTraitChanges(_UISystemTraits.classes(of: traits)) { environment, previous in handler(environment as! Self, previous) }
  }
  @discardableResult
  @_Concurrency.MainActor public func registerForTraitChanges(_ traits: [UIKit.UITrait], target: Any, action: ObjectiveC.Selector) -> any UITraitChangeRegistration {
    __registerForTraitChanges(_UISystemTraits.classes(of: traits), withTarget: target, action: action)
  }
  @discardableResult
  @_Concurrency.MainActor public func registerForTraitChanges(_ traits: [UIKit.UITrait], action: ObjectiveC.Selector) -> any UITraitChangeRegistration {
    __registerForTraitChanges(_UISystemTraits.classes(of: traits), withAction: action)
  }
  @_Concurrency.MainActor public func unregisterForTraitChanges(_ registration: any UITraitChangeRegistration) { __unregisterForTraitChanges(registration) }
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
  @_Concurrency.MainActor public func registerForTraitChanges<Self>(_ traits: [UIKit.UITrait], handler: @escaping UIPresentationController.TraitChangeHandler<Self>) -> any UITraitChangeRegistration where Self : UITraitEnvironment {
    __registerForTraitChanges(_UISystemTraits.classes(of: traits)) { environment, previous in handler(environment as! Self, previous) }
  }
  @discardableResult
  @_Concurrency.MainActor public func registerForTraitChanges(_ traits: [UIKit.UITrait], target: Any, action: ObjectiveC.Selector) -> any UITraitChangeRegistration {
    __registerForTraitChanges(_UISystemTraits.classes(of: traits), withTarget: target, action: action)
  }
  @discardableResult
  @_Concurrency.MainActor public func registerForTraitChanges(_ traits: [UIKit.UITrait], action: ObjectiveC.Selector) -> any UITraitChangeRegistration {
    __registerForTraitChanges(_UISystemTraits.classes(of: traits), withAction: action)
  }
  @_Concurrency.MainActor public func unregisterForTraitChanges(_ registration: any UITraitChangeRegistration) { __unregisterForTraitChanges(registration) }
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
  @_Concurrency.MainActor public func registerForTraitChanges<Self>(_ traits: [UIKit.UITrait], handler: @escaping UIWindowScene.TraitChangeHandler<Self>) -> any UITraitChangeRegistration where Self : UITraitEnvironment {
    __registerForTraitChanges(_UISystemTraits.classes(of: traits)) { environment, previous in handler(environment as! Self, previous) }
  }
  @discardableResult
  @_Concurrency.MainActor public func registerForTraitChanges(_ traits: [UIKit.UITrait], target: Any, action: ObjectiveC.Selector) -> any UITraitChangeRegistration {
    __registerForTraitChanges(_UISystemTraits.classes(of: traits), withTarget: target, action: action)
  }
  @discardableResult
  @_Concurrency.MainActor public func registerForTraitChanges(_ traits: [UIKit.UITrait], action: ObjectiveC.Selector) -> any UITraitChangeRegistration {
    __registerForTraitChanges(_UISystemTraits.classes(of: traits), withAction: action)
  }
  @_Concurrency.MainActor public func unregisterForTraitChanges(_ registration: any UITraitChangeRegistration) { __unregisterForTraitChanges(registration) }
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
    var found = (objc_getAssociatedObject(object, key) as? Box)?.overrides ?? UITraitOverrides()
    found._objc = objcOverrides(of: object)
    if let objc = found._objc { syncStyle(&found, from: objc) }
    return found
  }

  /// Takes the interface style from the Objective-C overrides, which
  /// `overrideUserInterfaceStyle` writes to without passing through here.
  static func syncStyle(_ overrides: inout UITraitOverrides, from objc: any __UITraitOverrides) {
    let style = UITraitUserInterfaceStyle.self
    if objc.containsTrait(__UITraitUserInterfaceStyle.self) {
      let value = _UIMutableTraitsBridge(storage: _UIObjCMutableTraits(traits: objc))[style]
      overrides._set(style, value)
    } else if overrides.contains(style) {
      let key = Swift.ObjectIdentifier(style)
      overrides._entries.removeValue(forKey: key)
      overrides._order.removeAll { $0 == key }
    }
  }

  /// The Objective-C overrides the object keeps.
  static func objcOverrides(of object: AnyObject) -> (any __UITraitOverrides)? {
    switch object {
    case let view as UIView: return view.__traitOverrides
    case let controller as UIViewController: return controller.__traitOverrides
    case let presentation as UIPresentationController: return presentation.__traitOverrides
    case let scene as UIWindowScene: return scene.__traitOverrides
    default: return nil
    }
  }

  static func setOverrides(_ overrides: UITraitOverrides, of object: AnyObject) {
    objc_setAssociatedObject(object, key, Box(overrides), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
  }
}

// MARK: Traits over the Objective-C trait storage

/// Where trait values are read from: a trait collection, or the editable
/// traits a block building one is given. Values are reached through the
/// Objective-C trait class whose name is the trait's identifier.
protocol _UITraitStorage {
  func _cgFloat(_ trait: any __UICGFloatTraitDefinition.Type) -> CoreFoundation.CGFloat
  func _integer(_ trait: any __UINSIntegerTraitDefinition.Type) -> Swift.Int
  func _object(_ trait: any __UIObjectTraitDefinition.Type) -> Any?
  func _swift(_ key: Swift.String) -> TraitValue?
}

/// Where trait values are written to.
protocol _UIMutableTraitStorage: _UITraitStorage {
  func _setCGFloat(_ value: CoreFoundation.CGFloat, _ trait: any __UICGFloatTraitDefinition.Type)
  func _setInteger(_ value: Swift.Int, _ trait: any __UINSIntegerTraitDefinition.Type)
  func _setObject(_ value: Any?, _ trait: any __UIObjectTraitDefinition.Type)
  func _setSwift(_ value: TraitValue?, _ key: Swift.String)
}

extension UITraitCollection: _UITraitStorage {
  func _cgFloat(_ trait: any __UICGFloatTraitDefinition.Type) -> CoreFoundation.CGFloat { __value(forCGFloatTrait: trait) }
  func _integer(_ trait: any __UINSIntegerTraitDefinition.Type) -> Swift.Int { __value(forNSIntegerTrait: trait) }
  func _object(_ trait: any __UIObjectTraitDefinition.Type) -> Any? { __object(forTrait: trait) }
  func _swift(_ key: Swift.String) -> TraitValue? { reading(key)[key] ?? SwiftTraits.archived(key, in: record.values) }
}

/// The Objective-C editable traits a block is given, seen as Swift's.
struct _UIObjCMutableTraits: _UIMutableTraitStorage {
  let traits: any __UIMutableTraits
  func _cgFloat(_ trait: any __UICGFloatTraitDefinition.Type) -> CoreFoundation.CGFloat { traits.value(forCGFloatTrait: trait) }
  func _integer(_ trait: any __UINSIntegerTraitDefinition.Type) -> Swift.Int { traits.value(forNSIntegerTrait: trait) }
  func _object(_ trait: any __UIObjectTraitDefinition.Type) -> Any? { traits.object(forTrait: trait) }
  func _setCGFloat(_ value: CoreFoundation.CGFloat, _ trait: any __UICGFloatTraitDefinition.Type) { traits.setCGFloatValue(value, forTrait: trait) }
  func _setInteger(_ value: Swift.Int, _ trait: any __UINSIntegerTraitDefinition.Type) { traits.setNSIntegerValue(value, forTrait: trait) }
  func _setObject(_ value: Any?, _ trait: any __UIObjectTraitDefinition.Type) { traits.setObject(value as? NSObject, forTrait: trait) }
  func _swift(_ key: Swift.String) -> TraitValue? { (traits as? TraitEditor)?.values[key] }
  func _setSwift(_ value: TraitValue?, _ key: Swift.String) { (traits as? TraitEditor)?.setSwiftTrait(value, key) }
}

/// The kinds of Objective-C trait class.
enum _UITraitClass {
  case cgFloat(any __UICGFloatTraitDefinition.Type)
  case integer(any __UINSIntegerTraitDefinition.Type)
  case object(any __UIObjectTraitDefinition.Type)
  /// A trait the program defines in Swift, which has no class: its key.
  case swift(Swift.String)

  /// The class standing for a trait; a trait the program defines in Swift
  /// is kept by its type instead.
  init<T: UITraitDefinition>(_ trait: T.Type) {
    let found: AnyClass? = NSClassFromString(T.identifier)
    if let found = found as? any __UICGFloatTraitDefinition.Type {
      self = .cgFloat(found)
    } else if let found = found as? any __UINSIntegerTraitDefinition.Type {
      self = .integer(found)
    } else if let found = found as? any __UIObjectTraitDefinition.Type {
      self = .object(found)
    } else {
      self = .swift(SwiftTraits.key(for: T.self, name: T.name, identifier: T.identifier, affectsColor: T.affectsColorAppearance))
    }
  }

  /// The trait's value as a number, when it is stored as one.
  func number(in storage: some _UITraitStorage) -> Swift.Double? {
    switch self {
    case .cgFloat(let trait): return Swift.Double(storage._cgFloat(trait))
    case .integer(let trait): return Swift.Double(storage._integer(trait))
    case .object(let trait): return (storage._object(trait) as? NSNumber)?.doubleValue
    case .swift(let key):
      switch storage._swift(key) {
      case .float(let value)?: return value
      case .integer(let value)?: return Swift.Double(value)
      case .object(let box)?: return ((box?.base as? SwiftTraitBox)?.value as? NSNumber)?.doubleValue
      case nil: return nil
      }
    }
  }

  /// The trait's value as an object.
  func object(in storage: some _UITraitStorage) -> Any? {
    switch self {
    case .object(let trait): return storage._object(trait)
    case .swift(let key):
      if case .object(let box)? = storage._swift(key) { return (box?.base as? SwiftTraitBox)?.value }
      return number(in: storage).map { NSNumber(value: $0) }
    default: return number(in: storage).map { NSNumber(value: $0) }
    }
  }

  /// Stores a number.
  func setNumber(_ value: Swift.Double, in storage: some _UIMutableTraitStorage) {
    switch self {
    case .cgFloat(let trait): storage._setCGFloat(CoreFoundation.CGFloat(value), trait)
    case .integer(let trait): storage._setInteger(Swift.Int(value), trait)
    case .object(let trait): storage._setObject(NSNumber(value: value), trait)
    case .swift(let key): storage._setSwift(.float(value), key)
    }
  }

  /// Stores an object; numbers go to number traits as numbers.
  func setObject(_ value: Any?, in storage: some _UIMutableTraitStorage) {
    switch self {
    case .object(let trait): storage._setObject(value, trait)
    case .swift(let key):
      if let number = value as? NSNumber {
        storage._setSwift(.float(number.doubleValue), key)
      } else {
        storage._setSwift(.object(SwiftTraitBox(value: value as Any)), key)
      }
    default: setNumber((value as? NSNumber)?.doubleValue ?? 0, in: storage)
    }
  }
}

/// Reads and writes Swift trait values in Objective-C trait storage.
enum _UITraitAccess {
  static func value<T: UITraitDefinition>(_ trait: T.Type, in storage: some _UITraitStorage) -> T.Value {
    (_UITraitClass(trait).object(in: storage) as? T.Value) ?? T.defaultValue
  }
  static func number<T: UITraitDefinition>(_ trait: T.Type, in storage: some _UITraitStorage) -> Swift.Double? {
    _UITraitClass(trait).number(in: storage)
  }
  static func raw<T: UITraitDefinition>(_ trait: T.Type, in storage: some _UITraitStorage) -> T.Value where T.Value: Swift.RawRepresentable {
    let storedClass = _UITraitClass(trait)
    switch storedClass {
    case .object, .swift:
      return (storedClass.object(in: storage) as? T.Value.RawValue).flatMap(T.Value.init(rawValue:)) ?? T.defaultValue
    default:
      return T.defaultValue
    }
  }
  /// Takes out the value of a Swift trait being set to its default, as the
  /// system does, so that the collection does not list it. Answers whether it did.
  ///
  /// QUIRK: a Swift trait set to its default is not kept: the collection's
  /// description leaves it out and no change is reported against an empty
  /// collection; observed on Mac Catalyst 27.0, pinned by runTraitCollectionOverlayTests.
  static func clearsDefault<T: UITraitDefinition>(_ trait: T.Type, _ value: T.Value, in storage: some _UIMutableTraitStorage) -> Swift.Bool {
    guard case .swift(let key) = _UITraitClass(trait), SwiftTraitBox.equal(value, T.defaultValue) == true else { return false }
    storage._setSwift(nil, key)
    return true
  }
  static func custom<T: _UICustomRawRepresentableTraitDefinition>(_ trait: T.Type, in storage: some _UITraitStorage) -> T.Value {
    guard let raw = _UITraitClass(trait).object(in: storage) as? T._CustomRawValue else { return T.defaultValue }
    return T._value(from: raw) ?? T.defaultValue
  }
  static func set<T: UITraitDefinition>(_ trait: T.Type, object: Any?, in storage: some _UIMutableTraitStorage) {
    _UITraitClass(trait).setObject(object, in: storage)
  }
  static func set<T: UITraitDefinition>(_ trait: T.Type, number: Swift.Double, in storage: some _UIMutableTraitStorage) {
    _UITraitClass(trait).setNumber(number, in: storage)
  }
}

/// Swift's view of the editable traits a block building a collection is given.
struct _UIMutableTraitsBridge: UIKit.UIMutableTraits {
  let storage: _UIObjCMutableTraits

  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition {
    get { _UITraitAccess.value(trait, in: storage) }
    set { if _UITraitAccess.clearsDefault(trait, newValue, in: storage) { return }; _UITraitAccess.set(trait, object: newValue, in: storage) }
  }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == CoreFoundation.CGFloat {
    get { _UITraitAccess.number(trait, in: storage).map { CoreFoundation.CGFloat($0) } ?? T.defaultValue }
    set { if _UITraitAccess.clearsDefault(trait, newValue, in: storage) { return }; _UITraitAccess.set(trait, number: Swift.Double(newValue), in: storage) }
  }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == CoreFoundation.CGFloat? {
    get { _UITraitAccess.number(trait, in: storage).map { CoreFoundation.CGFloat($0) } ?? T.defaultValue }
    set { if _UITraitAccess.clearsDefault(trait, newValue, in: storage) { return }; _UITraitAccess.set(trait, object: newValue.map { NSNumber(value: Swift.Double($0)) }, in: storage) }
  }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Double {
    get { _UITraitAccess.number(trait, in: storage) ?? T.defaultValue }
    set { if _UITraitAccess.clearsDefault(trait, newValue, in: storage) { return }; _UITraitAccess.set(trait, number: newValue, in: storage) }
  }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Double? {
    get { _UITraitAccess.number(trait, in: storage) ?? T.defaultValue }
    set { if _UITraitAccess.clearsDefault(trait, newValue, in: storage) { return }; _UITraitAccess.set(trait, object: newValue.map { NSNumber(value: $0) }, in: storage) }
  }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Int {
    get { _UITraitAccess.number(trait, in: storage).map { Swift.Int($0) } ?? T.defaultValue }
    set { if _UITraitAccess.clearsDefault(trait, newValue, in: storage) { return }; _UITraitAccess.set(trait, number: Swift.Double(newValue), in: storage) }
  }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Int? {
    get { _UITraitAccess.number(trait, in: storage).map { Swift.Int($0) } ?? T.defaultValue }
    set { if _UITraitAccess.clearsDefault(trait, newValue, in: storage) { return }; _UITraitAccess.set(trait, object: newValue.map { NSNumber(value: $0) }, in: storage) }
  }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Bool {
    get { _UITraitAccess.number(trait, in: storage).map { $0 != 0 } ?? T.defaultValue }
    set { if _UITraitAccess.clearsDefault(trait, newValue, in: storage) { return }; _UITraitAccess.set(trait, number: newValue ? 1 : 0, in: storage) }
  }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit._UICustomRawRepresentableTraitDefinition {
    get { _UITraitAccess.custom(trait, in: storage) }
    set { if _UITraitAccess.clearsDefault(trait, newValue, in: storage) { return }; _UITraitAccess.set(trait, object: T._customRawValue(for: newValue), in: storage) }
  }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == CoreFoundation.CGFloat {
    get { _UITraitAccess.number(trait, in: storage).flatMap { T._value(from: CoreFoundation.CGFloat($0)) } ?? T.defaultValue }
    set { if _UITraitAccess.clearsDefault(trait, newValue, in: storage) { return }; _UITraitAccess.set(trait, number: Swift.Double(T._customRawValue(for: newValue)), in: storage) }
  }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == Swift.Double {
    get { _UITraitAccess.number(trait, in: storage).flatMap { T._value(from: $0) } ?? T.defaultValue }
    set { if _UITraitAccess.clearsDefault(trait, newValue, in: storage) { return }; _UITraitAccess.set(trait, number: T._customRawValue(for: newValue), in: storage) }
  }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == Swift.Int {
    get { _UITraitAccess.number(trait, in: storage).flatMap { T._value(from: Swift.Int($0)) } ?? T.defaultValue }
    set { if _UITraitAccess.clearsDefault(trait, newValue, in: storage) { return }; _UITraitAccess.set(trait, number: Swift.Double(T._customRawValue(for: newValue)), in: storage) }
  }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable {
    get { _UITraitAccess.raw(trait, in: storage) }
    set { if _UITraitAccess.clearsDefault(trait, newValue, in: storage) { return }; _UITraitAccess.set(trait, object: newValue.rawValue, in: storage) }
  }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == CoreFoundation.CGFloat {
    get { _UITraitAccess.number(trait, in: storage).flatMap { T.Value(rawValue: CoreFoundation.CGFloat($0)) } ?? T.defaultValue }
    set { if _UITraitAccess.clearsDefault(trait, newValue, in: storage) { return }; _UITraitAccess.set(trait, number: Swift.Double(newValue.rawValue), in: storage) }
  }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == Swift.Double {
    get { _UITraitAccess.number(trait, in: storage).flatMap { T.Value(rawValue: $0) } ?? T.defaultValue }
    set { if _UITraitAccess.clearsDefault(trait, newValue, in: storage) { return }; _UITraitAccess.set(trait, number: newValue.rawValue, in: storage) }
  }
  subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == Swift.Int {
    get { _UITraitAccess.number(trait, in: storage).flatMap { T.Value(rawValue: Swift.Int($0)) } ?? T.defaultValue }
    set { if _UITraitAccess.clearsDefault(trait, newValue, in: storage) { return }; _UITraitAccess.set(trait, number: Swift.Double(newValue.rawValue), in: storage) }
  }
}

/// The system's traits as Swift types, by identifier.
enum _UISystemTraits {
  @available(iOS 17.0, tvOS 17.0, *)
  static let all: [Swift.String: UITrait] = {
    var traits: [UITrait] = [
      UITraitUserInterfaceIdiom.self, UITraitUserInterfaceStyle.self, UITraitLayoutDirection.self,
      UITraitDisplayScale.self, UITraitHorizontalSizeClass.self, UITraitVerticalSizeClass.self,
      UITraitForceTouchCapability.self, UITraitPreferredContentSizeCategory.self, UITraitDisplayGamut.self,
      UITraitAccessibilityContrast.self, UITraitUserInterfaceLevel.self, UITraitLegibilityWeight.self,
      UITraitActiveAppearance.self, UITraitToolbarItemPresentationSize.self, UITraitImageDynamicRange.self,
      UITraitSceneCaptureState.self, UITraitTypesettingLanguage.self,
    ]
    if #available(iOS 18.0, *) { traits.append(UITraitListEnvironment.self) }
    if #available(iOS 26.0, *) {
      traits += [UITraitResolvesNaturalAlignmentWithBaseWritingDirection.self, UITraitHDRHeadroomUsageLimit.self]
    }
    if #available(iOS 27.0, *) { traits.append(UITraitSystemPrefersReducedResourceUsage.self) }
    return Swift.Dictionary(uniqueKeysWithValues: traits.map { ($0.identifier, $0) })
  }()

  /// The Objective-C trait classes of Swift trait types, by identifier. A
  /// trait the program defines has none; a class made to stand for it
  /// answers its key, so that a registration watches its value.
  @available(iOS 17.0, tvOS 17.0, *)
  static func classes(of traits: [UITrait]) -> [any __UITraitDefinition.Type] {
    traits.compactMap { trait in
      if let found = NSClassFromString(trait.identifier) as? any __UITraitDefinition.Type { return found }
      return SwiftTraits.marker(for: swiftKey(trait)) as? any __UITraitDefinition.Type
    }
  }

  /// The key a Swift trait's values are kept under.
  @available(iOS 17.0, tvOS 17.0, *)
  static func swiftKey<T: UITraitDefinition>(_ trait: T.Type) -> Swift.String {
    SwiftTraits.key(for: T.self, name: T.name, identifier: T.identifier, affectsColor: T.affectsColorAppearance)
  }

  /// The Swift trait types of Objective-C trait classes, leaving out any
  /// without one.
  @available(iOS 17.0, tvOS 17.0, *)
  static func types(of classes: some Swift.Sequence<Any>) -> [UITrait] {
    classes.compactMap { item in (item as? AnyClass).flatMap { all[NSStringFromClass($0)] } }
  }
}

/// The Swift traits whose values differ between collections.
enum _UISwiftTraits {
  @available(iOS 17.0, tvOS 17.0, *)
  static func changed(in collection: UITraitCollection, from other: UITraitCollection?) -> [UITrait] {
    collection.record.values.changed(from: other?.record.values ?? TraitValues())
      .filter { $0.hasPrefix(SwiftTraits.prefix) }.sorted()
      .compactMap { SwiftTraits.type($0) as? UITrait }
  }
}
