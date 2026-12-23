@_exported import Accessibility
@_exported import CoreGraphics
import CoreText
import DataDetection
@_exported import DeveloperToolsSupport
import Dispatch
import Foundation
import QuartzCore
import Swift
import Symbols
import _Concurrency
import _StringProcessing
import _SwiftConcurrencyShims
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UITraitCollection {
  /// The value of a trait in this collection, or its default.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition {
    get { _UITraitAccess.value(trait, in: self) }
  }
  /// The value of a trait in this collection, or its default.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == CoreFoundation.CGFloat {
    get { _UITraitAccess.number(trait, in: self).map { CoreFoundation.CGFloat($0) } ?? T.defaultValue }
  }
  /// The value of a trait in this collection, or its default.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == CoreFoundation.CGFloat? {
    get { _UITraitAccess.number(trait, in: self).map { CoreFoundation.CGFloat($0) } ?? T.defaultValue }
  }
  /// The value of a trait in this collection, or its default.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Double {
    get { _UITraitAccess.number(trait, in: self) ?? T.defaultValue }
  }
  /// The value of a trait in this collection, or its default.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Double? {
    get { _UITraitAccess.number(trait, in: self) ?? T.defaultValue }
  }
  /// The value of a trait in this collection, or its default.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Int {
    get { _UITraitAccess.number(trait, in: self).map { Swift.Int($0) } ?? T.defaultValue }
  }
  /// The value of a trait in this collection, or its default.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Int? {
    get { _UITraitAccess.number(trait, in: self).map { Swift.Int($0) } ?? T.defaultValue }
  }
  /// The value of a trait in this collection, or its default.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value == Swift.Bool {
    get { _UITraitAccess.number(trait, in: self).map { $0 != 0 } ?? T.defaultValue }
  }
  /// The value of a trait in this collection, or its default.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit._UICustomRawRepresentableTraitDefinition {
    get { _UITraitAccess.custom(trait, in: self) }
  }
  /// The value of a trait in this collection, or its default.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == CoreFoundation.CGFloat {
    get { _UITraitAccess.number(trait, in: self).flatMap { T._value(from: CoreFoundation.CGFloat($0)) } ?? T.defaultValue }
  }
  /// The value of a trait in this collection, or its default.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == Swift.Double {
    get { _UITraitAccess.number(trait, in: self).flatMap { T._value(from: $0) } ?? T.defaultValue }
  }
  /// The value of a trait in this collection, or its default.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == Swift.Int {
    get { _UITraitAccess.number(trait, in: self).flatMap { T._value(from: Swift.Int($0)) } ?? T.defaultValue }
  }
  /// The value of a trait in this collection, or its default.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable {
    get { _UITraitAccess.raw(trait, in: self) }
  }
  /// The value of a trait in this collection, or its default.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == CoreFoundation.CGFloat {
    get { _UITraitAccess.number(trait, in: self).flatMap { T.Value(rawValue: CoreFoundation.CGFloat($0)) } ?? T.defaultValue }
  }
  /// The value of a trait in this collection, or its default.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == Swift.Double {
    get { _UITraitAccess.number(trait, in: self).flatMap { T.Value(rawValue: $0) } ?? T.defaultValue }
  }
  /// The value of a trait in this collection, or its default.
  public subscript<T>(trait: T.Type) -> T.Value where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == Swift.Int {
    get { _UITraitAccess.number(trait, in: self).flatMap { T.Value(rawValue: Swift.Int($0)) } ?? T.defaultValue }
  }
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition { fatalError("not implemented") }
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value == CoreFoundation.CGFloat { fatalError("not implemented") }
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value == CoreFoundation.CGFloat? { fatalError("not implemented") }
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value == Swift.Double { fatalError("not implemented") }
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value == Swift.Double? { fatalError("not implemented") }
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value == Swift.Int { fatalError("not implemented") }
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value == Swift.Int? { fatalError("not implemented") }
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value == Swift.Bool { fatalError("not implemented") }
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit._UICustomRawRepresentableTraitDefinition { fatalError("not implemented") }
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == CoreFoundation.CGFloat { fatalError("not implemented") }
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == Swift.Double { fatalError("not implemented") }
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == Swift.Int { fatalError("not implemented") }
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable { fatalError("not implemented") }
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == CoreFoundation.CGFloat { fatalError("not implemented") }
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == Swift.Double { fatalError("not implemented") }
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == Swift.Int { fatalError("not implemented") }
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition { fatalError("not implemented") }
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value == CoreFoundation.CGFloat { fatalError("not implemented") }
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value == CoreFoundation.CGFloat? { fatalError("not implemented") }
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value == Swift.Double { fatalError("not implemented") }
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value == Swift.Double? { fatalError("not implemented") }
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value == Swift.Int { fatalError("not implemented") }
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value == Swift.Int? { fatalError("not implemented") }
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value == Swift.Bool { fatalError("not implemented") }
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit._UICustomRawRepresentableTraitDefinition { fatalError("not implemented") }
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == CoreFoundation.CGFloat { fatalError("not implemented") }
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == Swift.Double { fatalError("not implemented") }
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == Swift.Int { fatalError("not implemented") }
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable { fatalError("not implemented") }
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == CoreFoundation.CGFloat { fatalError("not implemented") }
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == Swift.Double { fatalError("not implemented") }
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == Swift.Int { fatalError("not implemented") }
  public typealias TraitMutations = (_ mutableTraits: inout any UIKit.UIMutableTraits) -> Swift.Void
  /// A collection of the values a block sets.
  convenience public init(mutations: UITraitCollection.TraitMutations) {
    self.init(traitsFrom: [UITraitCollection.__traitCollection { traits in
      var mutable: any UIKit.UIMutableTraits = _UIMutableTraitsBridge(storage: _UIObjCMutableTraits(traits: traits))
      mutations(&mutable)
    }])
  }
  /// A copy with the values a block sets laid over this collection's.
  public func modifyingTraits(_ mutations: UITraitCollection.TraitMutations) -> UITraitCollection {
    __modifyingTraits { traits in
      var mutable: any UIKit.UIMutableTraits = _UIMutableTraitsBridge(storage: _UIObjCMutableTraits(traits: traits))
      mutations(&mutable)
    }
  }
  /// The system traits whose values differ from another collection's.
  public func changedTraits(from traitCollection: UITraitCollection?) -> [UIKit.UITrait] {
    _UISystemTraits.types(of: __changedTraits(from: traitCollection).map { $0.base })
  }
  /// The system traits whose changes can change how dynamic colors look.
  public static var systemTraitsAffectingColorAppearance: [UIKit.UITrait] {
    get { _UISystemTraits.types(of: __systemTraitsAffectingColorAppearance.map { $0 as Any }) }
  }
  /// The system traits whose changes can change which image an asset gives.
  public static var systemTraitsAffectingImageLookup: [UIKit.UITrait] {
    get { _UISystemTraits.types(of: __systemTraitsAffectingImageLookup.map { $0 as Any }) }
  }
}
@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UIView {
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var cornerConfiguration: UIKit.UICornerConfiguration {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
extension UIViewController {
  @available(swift 5.1)
  @available(iOS 16.4, tvOS 16.4, *)
  @propertyWrapper public struct ViewLoading<Value> {
    @available(*, unavailable, message: "@UIViewController.ViewLoading can only be used on subclasses of UIViewController")
    public var wrappedValue: Value {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init() { fatalError("not implemented") }
    public init(wrappedValue: Value) { fatalError("not implemented") }
    public static subscript<EnclosingSelf>(_enclosingInstance observed: EnclosingSelf, wrapped wrappedKeyPath: Swift.ReferenceWritableKeyPath<EnclosingSelf, Value>, storage storageKeyPath: Swift.ReferenceWritableKeyPath<EnclosingSelf, UIViewController.ViewLoading<Value>>) -> Value where EnclosingSelf : UIViewController {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  }
}
@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
public struct UICornerRadius : Swift.Equatable, Swift.Hashable, Swift.ExpressibleByFloatLiteral, Swift.ExpressibleByIntegerLiteral, Swift.CustomStringConvertible {
  public static func fixed(_ radius: Swift.Double) -> UIKit.UICornerRadius { fatalError("not implemented") }
  public static func containerConcentric(minimum: CoreFoundation.CGFloat? = nil) -> UIKit.UICornerRadius { fatalError("not implemented") }
  public init(floatLiteral value: Swift.FloatLiteralType) { fatalError("not implemented") }
  public init(integerLiteral value: Swift.IntegerLiteralType) { fatalError("not implemented") }
  public var description: Swift.String {
    get { fatalError("not implemented") }
  }
  public static func == (a: UIKit.UICornerRadius, b: UIKit.UICornerRadius) -> Swift.Bool { fatalError("not implemented") }
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public typealias FloatLiteralType = Swift.FloatLiteralType
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public typealias IntegerLiteralType = Swift.IntegerLiteralType
  public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
  public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UICollectionViewListCell {
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var accessories: [UIKit.UICellAccessory] {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
public struct UICellAccessory {
  public typealias ActionHandler = () -> Swift.Void
  public enum DisplayedState {
    case always
    case whenEditing
    case whenNotEditing
    public static func == (a: UIKit.UICellAccessory.DisplayedState, b: UIKit.UICellAccessory.DisplayedState) -> Swift.Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
    public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
  }
  public enum LayoutDimension {
    case actual
    case standard
    case custom(CoreFoundation.CGFloat)
  }
  public struct DisclosureIndicatorOptions {
    public var isHidden: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var tintColor: UIColor? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil) { fatalError("not implemented") }
  }
  public static func disclosureIndicator(displayed: UIKit.UICellAccessory.DisplayedState = .always, options: UIKit.UICellAccessory.DisclosureIndicatorOptions = DisclosureIndicatorOptions()) -> UIKit.UICellAccessory { fatalError("not implemented") }
  @available(iOS 15.4, tvOS 15.4, *)
  @available(watchOS, unavailable)
  public struct DetailOptions {
    public var isHidden: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var tintColor: UIColor? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil) { fatalError("not implemented") }
  }
  @available(iOS 15.4, tvOS 15.4, *)
  @available(watchOS, unavailable)
  public static func detail(displayed: UIKit.UICellAccessory.DisplayedState = .always, options: UIKit.UICellAccessory.DetailOptions = DetailOptions(), actionHandler: UIKit.UICellAccessory.ActionHandler? = nil) -> UIKit.UICellAccessory { fatalError("not implemented") }
  public struct CheckmarkOptions {
    public var isHidden: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var tintColor: UIColor? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil) { fatalError("not implemented") }
  }
  public static func checkmark(displayed: UIKit.UICellAccessory.DisplayedState = .always, options: UIKit.UICellAccessory.CheckmarkOptions = CheckmarkOptions()) -> UIKit.UICellAccessory { fatalError("not implemented") }
  public struct DeleteOptions {
    public var isHidden: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var tintColor: UIColor? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var backgroundColor: UIColor? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil, backgroundColor: UIColor? = nil) { fatalError("not implemented") }
  }
  public static func delete(displayed: UIKit.UICellAccessory.DisplayedState = .whenEditing, options: UIKit.UICellAccessory.DeleteOptions = DeleteOptions(), actionHandler: UIKit.UICellAccessory.ActionHandler? = nil) -> UIKit.UICellAccessory { fatalError("not implemented") }
  public struct InsertOptions {
    public var isHidden: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var tintColor: UIColor? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var backgroundColor: UIColor? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil, backgroundColor: UIColor? = nil) { fatalError("not implemented") }
  }
  public static func insert(displayed: UIKit.UICellAccessory.DisplayedState = .whenEditing, options: UIKit.UICellAccessory.InsertOptions = InsertOptions(), actionHandler: UIKit.UICellAccessory.ActionHandler? = nil) -> UIKit.UICellAccessory { fatalError("not implemented") }
  public struct ReorderOptions {
    public var isHidden: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var tintColor: UIColor? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var showsVerticalSeparator: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil, showsVerticalSeparator: Swift.Bool? = nil) { fatalError("not implemented") }
  }
  public static func reorder(displayed: UIKit.UICellAccessory.DisplayedState = .whenEditing, options: UIKit.UICellAccessory.ReorderOptions = ReorderOptions()) -> UIKit.UICellAccessory { fatalError("not implemented") }
  public struct MultiselectOptions {
    public var isHidden: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var tintColor: UIColor? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var backgroundColor: UIColor? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil, backgroundColor: UIColor? = nil) { fatalError("not implemented") }
  }
  public static func multiselect(displayed: UIKit.UICellAccessory.DisplayedState = .whenEditing, options: UIKit.UICellAccessory.MultiselectOptions = MultiselectOptions()) -> UIKit.UICellAccessory { fatalError("not implemented") }
  public struct OutlineDisclosureOptions {
    public enum Style {
      case automatic
      case header
      case cell
      public static func == (a: UIKit.UICellAccessory.OutlineDisclosureOptions.Style, b: UIKit.UICellAccessory.OutlineDisclosureOptions.Style) -> Swift.Bool { fatalError("not implemented") }
      public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
      public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
    }
    public var style: UIKit.UICellAccessory.OutlineDisclosureOptions.Style {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var isHidden: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var tintColor: UIColor? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(style: UIKit.UICellAccessory.OutlineDisclosureOptions.Style? = nil, isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil) { fatalError("not implemented") }
  }
  public static func outlineDisclosure(displayed: UIKit.UICellAccessory.DisplayedState = .always, options: UIKit.UICellAccessory.OutlineDisclosureOptions = OutlineDisclosureOptions(), actionHandler: UIKit.UICellAccessory.ActionHandler? = nil) -> UIKit.UICellAccessory { fatalError("not implemented") }
  public typealias MenuSelectedElementDidChangeHandler = (UIMenu) -> Swift.Void
  @available(iOS 16.0, *)
  public struct PopUpMenuOptions {
    public var isHidden: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var tintColor: UIColor? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil) { fatalError("not implemented") }
  }
  @available(iOS 16.0, *)
  public static func popUpMenu(_ menu: UIMenu, displayed: UIKit.UICellAccessory.DisplayedState = .always, options: UIKit.UICellAccessory.PopUpMenuOptions = PopUpMenuOptions(), selectedElementDidChangeHandler: UIKit.UICellAccessory.MenuSelectedElementDidChangeHandler? = nil) -> UIKit.UICellAccessory { fatalError("not implemented") }
  public struct LabelOptions {
    public var isHidden: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var tintColor: UIColor? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var font: UIFont {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var adjustsFontForContentSizeCategory: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil, font: UIFont? = nil, adjustsFontForContentSizeCategory: Swift.Bool? = nil) { fatalError("not implemented") }
  }
  public static func label(text: Swift.String, displayed: UIKit.UICellAccessory.DisplayedState = .always, options: UIKit.UICellAccessory.LabelOptions = LabelOptions()) -> UIKit.UICellAccessory { fatalError("not implemented") }
  public enum Placement {
    public typealias Position = (_ accessories: [UIKit.UICellAccessory]) -> Swift.Int
    public static func position(before accessory: UIKit.UICellAccessory) -> UIKit.UICellAccessory.Placement.Position { fatalError("not implemented") }
    public static func position(after accessory: UIKit.UICellAccessory) -> UIKit.UICellAccessory.Placement.Position { fatalError("not implemented") }
    case leading(displayed: UIKit.UICellAccessory.DisplayedState = .always, at: UIKit.UICellAccessory.Placement.Position = { $0.count })
    case trailing(displayed: UIKit.UICellAccessory.DisplayedState = .always, at: UIKit.UICellAccessory.Placement.Position = { _ in 0 })
  }
  public struct CustomViewConfiguration {
    public var customView: UIView { fatalError("not implemented") }
    public var placement: UIKit.UICellAccessory.Placement { fatalError("not implemented") }
    public var isHidden: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var tintColor: UIColor? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var maintainsFixedSize: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(customView: UIView, placement: UIKit.UICellAccessory.Placement, isHidden: Swift.Bool? = nil, reservedLayoutWidth: UIKit.UICellAccessory.LayoutDimension? = nil, tintColor: UIColor? = nil, maintainsFixedSize: Swift.Bool? = nil) { fatalError("not implemented") }
  }
  public static func customView(configuration: UIKit.UICellAccessory.CustomViewConfiguration) -> UIKit.UICellAccessory { fatalError("not implemented") }
  public enum AccessoryType : Swift.Hashable {
    case disclosureIndicator
    case outlineDisclosure
    case checkmark
    case delete
    case insert
    case reorder
    case multiselect
    case label
    case customView(UIView)
    @available(iOS 15.4, tvOS 15.4, *)
    @available(watchOS, unavailable)
    case detail
    @available(iOS 16.0, *)
    case popUpMenu
    public static func == (lhs: UIKit.UICellAccessory.AccessoryType, rhs: UIKit.UICellAccessory.AccessoryType) -> Swift.Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
    public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
  }
  public var accessoryType: UIKit.UICellAccessory.AccessoryType { fatalError("not implemented") }
}
@available(iOS 27.0, visionOS 27.0, tvOS 27.0, *)
@available(watchOS, unavailable)
public struct UIBarMinimization : Swift.Hashable, Swift.Sendable {
  public var minimizationBehavior: UIBarMinimizationBehavior {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var safeAreaAdjustment: UIBarMinimizationSafeAreaAdjustment {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var restorationBehavior: UIBarMinimizationRestorationBehavior {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init() { fatalError("not implemented") }
  public static func == (a: UIKit.UIBarMinimization, b: UIKit.UIBarMinimization) -> Swift.Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
  public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
}
@available(iOS 13.0, *)
@available(watchOS, unavailable)
extension UIMenu {
  @available(iOS 13.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_disfavoredOverload @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", image: UIImage? = nil, identifier: UIMenu.Identifier? = nil, options: UIMenu.Options = [], children: [UIMenuElement] = []) { fatalError("not implemented") }
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  @_disfavoredOverload @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", subtitle: Swift.String? = nil, image: UIImage? = nil, identifier: UIMenu.Identifier? = nil, options: UIMenu.Options = [], children: [UIMenuElement] = []) { fatalError("not implemented") }
  @available(iOS 16.0, tvOS 16.0, *)
  @available(watchOS, unavailable)
  @_disfavoredOverload @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", subtitle: Swift.String? = nil, image: UIImage? = nil, identifier: UIMenu.Identifier? = nil, options: UIMenu.Options = [], preferredElementSize: UIMenu.ElementSize = { if #available(iOS 17.0, tvOS 17.0, watchOS 10.0, *) { .automatic } else { .large } }(), children: [UIMenuElement] = []) { fatalError("not implemented") }
  @available(iOS 27.0, tvOS 27.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", subtitle: Swift.String? = nil, image: UIImage? = nil, preferredImageVisibility: UIMenuElement.ImageVisibility = .automatic, identifier: UIMenu.Identifier? = nil, options: UIMenu.Options = [], preferredElementSize: UIMenu.ElementSize = .automatic, children: [UIMenuElement] = []) { fatalError("not implemented") }
}
#if compiler(>=5.3) && $TildeSendable
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
public struct UIShape : UIKit.UIShapeProvider, ~Swift.Sendable {
  /// The Objective-C shape this one stands for.
  internal let _object: __UIShape
  internal init(_object: __UIShape) { self._object = _object }
  /// A rectangle filling the bounds.
  public static var rect: UIKit.UIShape {
    get { UIShape(_object: __UIShape.rect) }
  }
  /// A capsule filling the bounds.
  public static var capsule: UIKit.UIShape {
    get { UIShape(_object: __UIShape.capsule) }
  }
  /// The largest circle in the bounds.
  public static var circle: UIKit.UIShape {
    get { UIShape(_object: __UIShape.circle) }
  }
  /// A rounded rectangle filling the bounds.
  public static func rect(cornerRadius: CoreFoundation.CGFloat, cornerCurve: UICornerCurve = .automatic, maskedCorners: UIRectCorner = .allCorners) -> UIKit.UIShape {
    UIShape(_object: __UIShape.rectShape(withCornerRadius: cornerRadius, cornerCurve: cornerCurve, maskedCorners: maskedCorners))
  }
  /// A rectangle that does not follow the bounds.
  public static func fixedRect(_ rect: CoreFoundation.CGRect, cornerRadius: CoreFoundation.CGFloat = 0, cornerCurve: UICornerCurve = .automatic, maskedCorners: UIRectCorner = .allCorners) -> UIKit.UIShape {
    UIShape(_object: __UIShape.fixedRectShape(with: rect, cornerRadius: cornerRadius, cornerCurve: cornerCurve, maskedCorners: maskedCorners))
  }
  /// The path, whatever the bounds.
  public static func path(_ path: UIBezierPath) -> UIKit.UIShape { UIShape(_object: __UIShape._compatShape(bezierPath: path)) }
  /// The shape with its edges moved in.
  public func inset(by insets: UIEdgeInsets) -> UIKit.UIShape { UIShape(_object: _object.applying(insets)) }
  /// The shape with every edge moved in by the amount.
  public func inset(by amount: CoreFoundation.CGFloat) -> UIKit.UIShape { UIShape(_object: _object.applyingInset(amount)) }
  /// The shape a provider gives.
  public init(_ provider: some UIShapeProvider) {
    if let shape = provider as? UIShape { self = shape; return }
    _object = __UIShape._compatShape(provider: _UIShapeProviderBox(provider))
  }
  /// Shapes are equal when made the same way.
  public static func == (a: UIKit.UIShape, b: UIKit.UIShape) -> Swift.Bool { a._object.isEqual(b._object) }
}
#else
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
public struct UIShape : UIKit.UIShapeProvider {
  /// The Objective-C shape this one stands for.
  internal let _object: __UIShape
  internal init(_object: __UIShape) { self._object = _object }
  /// A rectangle filling the bounds.
  public static var rect: UIKit.UIShape {
    get { UIShape(_object: __UIShape.rect) }
  }
  /// A capsule filling the bounds.
  public static var capsule: UIKit.UIShape {
    get { UIShape(_object: __UIShape.capsule) }
  }
  /// The largest circle in the bounds.
  public static var circle: UIKit.UIShape {
    get { UIShape(_object: __UIShape.circle) }
  }
  /// A rounded rectangle filling the bounds.
  public static func rect(cornerRadius: CoreFoundation.CGFloat, cornerCurve: UICornerCurve = .automatic, maskedCorners: UIRectCorner = .allCorners) -> UIKit.UIShape {
    UIShape(_object: __UIShape.rectShape(withCornerRadius: cornerRadius, cornerCurve: cornerCurve, maskedCorners: maskedCorners))
  }
  /// A rectangle that does not follow the bounds.
  public static func fixedRect(_ rect: CoreFoundation.CGRect, cornerRadius: CoreFoundation.CGFloat = 0, cornerCurve: UICornerCurve = .automatic, maskedCorners: UIRectCorner = .allCorners) -> UIKit.UIShape {
    UIShape(_object: __UIShape.fixedRectShape(with: rect, cornerRadius: cornerRadius, cornerCurve: cornerCurve, maskedCorners: maskedCorners))
  }
  /// The path, whatever the bounds.
  public static func path(_ path: UIBezierPath) -> UIKit.UIShape { UIShape(_object: __UIShape._compatShape(bezierPath: path)) }
  /// The shape with its edges moved in.
  public func inset(by insets: UIEdgeInsets) -> UIKit.UIShape { UIShape(_object: _object.applying(insets)) }
  /// The shape with every edge moved in by the amount.
  public func inset(by amount: CoreFoundation.CGFloat) -> UIKit.UIShape { UIShape(_object: _object.applyingInset(amount)) }
  /// The shape a provider gives.
  public init(_ provider: some UIShapeProvider) {
    if let shape = provider as? UIShape { self = shape; return }
    _object = __UIShape._compatShape(provider: _UIShapeProviderBox(provider))
  }
  /// Shapes are equal when made the same way.
  public static func == (a: UIKit.UIShape, b: UIKit.UIShape) -> Swift.Bool { a._object.isEqual(b._object) }
}
#endif
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
extension UIKit.UIShape {
  #if compiler(>=5.3) && $TildeSendable
  public struct ResolutionContext : ~Swift.Sendable {
    /// The shape of the content the shape is resolved for.
    public var contentShape: UIKit.UIShape.Resolved
    internal init(_object: __UIShapeResolutionContext) { contentShape = UIShape.Resolved(_object: _object.contentShape) }
  }
  #else
  public struct ResolutionContext {
    /// The shape of the content the shape is resolved for.
    public var contentShape: UIKit.UIShape.Resolved
    internal init(_object: __UIShapeResolutionContext) { contentShape = UIShape.Resolved(_object: _object.contentShape) }
  }
  #endif
  /// What the shape comes to for the context's content.
  public func resolve(in context: UIKit.UIShape.ResolutionContext) -> UIKit.UIShape.Resolved {
    let objectContext = __UIShapeResolutionContext(compatContentBounds: context.contentShape.boundingRect)
    return Resolved(_object: _object.resolvedShape(in: objectContext))
  }
  #if compiler(>=5.3) && $TildeSendable
  public struct Resolved : Swift.Equatable, ~Swift.Sendable {
    internal let _object: __UIResolvedShape
    internal init(_object: __UIResolvedShape) {
      self._object = _object
      shape = UIShape(_object: _object.shape)
    }
    /// The shape this was resolved from.
    public let shape: UIKit.UIShape
    /// The rectangle that holds the path.
    public var boundingRect: CoreFoundation.CGRect {
    get { _object.boundingRect }
  }
    /// The outline.
    public var path: UIBezierPath {
    get { _object.path }
  }
    /// The same shape with its edges moved in.
    public func inset(by insets: UIEdgeInsets) -> UIKit.UIShape.Resolved { Resolved(_object: _object.applying(insets)) }
    /// The same shape with every edge moved in by the amount.
    public func inset(by amount: CoreFoundation.CGFloat) -> UIKit.UIShape.Resolved { Resolved(_object: _object.applyingInset(amount)) }
    /// Resolved shapes are equal when their outlines are.
    public static func == (lhs: UIKit.UIShape.Resolved, rhs: UIKit.UIShape.Resolved) -> Swift.Bool {
      lhs._object === rhs._object || (lhs.boundingRect == rhs.boundingRect && lhs.path.isEqual(rhs.path))
    }
  }
  #else
  public struct Resolved : Swift.Equatable {
    internal let _object: __UIResolvedShape
    internal init(_object: __UIResolvedShape) {
      self._object = _object
      shape = UIShape(_object: _object.shape)
    }
    /// The shape this was resolved from.
    public let shape: UIKit.UIShape
    /// The rectangle that holds the path.
    public var boundingRect: CoreFoundation.CGRect {
    get { _object.boundingRect }
  }
    /// The outline.
    public var path: UIBezierPath {
    get { _object.path }
  }
    /// The same shape with its edges moved in.
    public func inset(by insets: UIEdgeInsets) -> UIKit.UIShape.Resolved { Resolved(_object: _object.applying(insets)) }
    /// The same shape with every edge moved in by the amount.
    public func inset(by amount: CoreFoundation.CGFloat) -> UIKit.UIShape.Resolved { Resolved(_object: _object.applyingInset(amount)) }
    /// Resolved shapes are equal when their outlines are.
    public static func == (lhs: UIKit.UIShape.Resolved, rhs: UIKit.UIShape.Resolved) -> Swift.Bool {
      lhs._object === rhs._object || (lhs.boundingRect == rhs.boundingRect && lhs.path.isEqual(rhs.path))
    }
  }
  #endif
}
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
public protocol UIShapeProvider : Swift.Equatable {
  func resolve(in context: Self.Context) -> Self.Resolved
  typealias Context = UIKit.UIShape.ResolutionContext
  typealias Resolved = UIKit.UIShape.Resolved
}
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
extension UICornerCurve : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible {
  /// The curve's name.
  public var description: Swift.String {
    get {
      switch self {
      case .circular: return "circular"
      case .continuous: return "continuous"
      default: return "automatic"
      }
    }
  }
  /// The curve's name, as in `description`.
  public var debugDescription: Swift.String {
    get { "UICornerCurve.\(description)" }
  }
}
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
extension UIKit.UIShape : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible {
  /// What the shape is.
  public var description: Swift.String {
    get { "UIShape(\(_object.description))" }
  }
  /// What the shape is, as in `description`.
  public var debugDescription: Swift.String {
    get { description }
  }
}
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
extension UIKit.UIShape.Resolved : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible {
  /// The bounding rectangle of the resolved shape.
  public var description: Swift.String {
    get { "UIShape.Resolved(boundingRect: \(boundingRect))" }
  }
  /// As `description`.
  public var debugDescription: Swift.String {
    get { description }
  }
}

/// Lets a Swift shape provider stand behind an Objective-C shape.
internal final class _UIShapeProviderBox<Provider: UIShapeProvider>: ObjectiveC.NSObject, __UIShapeProvider {
  let provider: Provider
  init(_ provider: Provider) { self.provider = provider }
  func resolvedShape(in context: __UIShapeResolutionContext) -> __UIResolvedShape {
    provider.resolve(in: UIShape.ResolutionContext(_object: context))._object
  }
  override func isEqual(_ object: Any?) -> Bool {
    guard let other = object as? _UIShapeProviderBox<Provider> else { return false }
    return other.provider == provider
  }
}
extension UIFont.Weight {
  @available(iOS, unavailable)
  @available(tvOS, unavailable)
  @available(macCatalyst, unavailable)
  @available(watchOS, unavailable)
  @available(visionOS, unavailable)
  public func symbolWeight() -> UIImage.SymbolWeight { fatalError("not implemented") }
}
@available(iOS 16.0, *)
extension UIWindowScene.GeometryPreferences.iOS {
  public var interfaceOrientations: UIInterfaceOrientationMask? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(iOS 16.0, macCatalyst 16.0, *)
extension UIWindowScene.GeometryPreferences.Mac {
  public var systemFrame: CoreFoundation.CGRect? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
extension UIControl {
  @available(iOS 14.0, tvOS 14.0, *)
  @_Concurrency.MainActor @preconcurrency public func enumerateEventHandlers(_ iterator: (UIAction?, (Any?, ObjectiveC.Selector)?, UIControl.Event, inout Swift.Bool) -> Swift.Void) { fatalError("not implemented") }
}
@available(iOS 27.0, tvOS 27.0, visionOS 27.0, *)
@available(watchOS, unavailable)
extension UIBarButtonItemVisibilityPriority {
  @available(iOS 27.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @available(visionOS, unavailable)
  public init(lowerThan other: UIBarButtonItemVisibilityPriority) { fatalError("not implemented") }
  @available(iOS 27.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @available(visionOS, unavailable)
  public init(higherThan other: UIBarButtonItemVisibilityPriority) { fatalError("not implemented") }
}
@available(iOS 27.0, tvOS 27.0, macOS 27.0, visionOS 27.0, *)
@available(watchOS, unavailable)
extension UIBarButtonItemVisibilityPriority : Swift.Comparable {
  public static func < (lhs: borrowing UIBarButtonItemVisibilityPriority, rhs: borrowing UIBarButtonItemVisibilityPriority) -> Swift.Bool { fatalError("not implemented") }
}
@available(iOS 18.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UIDocumentViewController.LaunchOptions {
  @_Concurrency.MainActor @preconcurrency public var background: UIKit.UIBackgroundConfiguration {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(iOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(visionOS, unavailable)
extension UINavigationItem {
  @_Concurrency.MainActor @preconcurrency public var attributedTitle: Foundation.AttributedString? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @_Concurrency.MainActor @preconcurrency public var attributedSubtitle: Foundation.AttributedString? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @_Concurrency.MainActor @preconcurrency public var largeAttributedSubtitle: Foundation.AttributedString? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(iOS 16.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@preconcurrency @_Concurrency.MainActor public protocol UINavigationItemRenameDelegate : AnyObject {
  @_Concurrency.MainActor @preconcurrency func navigationItem(_: UINavigationItem, didEndRenamingWith title: Swift.String)
  @_Concurrency.MainActor @preconcurrency func navigationItemShouldBeginRenaming(_: UINavigationItem) -> Swift.Bool
  @_Concurrency.MainActor @preconcurrency func navigationItem(_: UINavigationItem, willBeginRenamingWith suggestedTitle: Swift.String, selectedRange: Swift.Range<Swift.String.Index>) -> (Swift.String, Swift.Range<Swift.String.Index>)
  @_Concurrency.MainActor @preconcurrency func navigationItem(_: UINavigationItem, shouldEndRenamingWith title: Swift.String) -> Swift.Bool
}
@available(iOS 16.0, *)
extension UIKit.UINavigationItemRenameDelegate {
  @_Concurrency.MainActor @preconcurrency public func navigationItemShouldBeginRenaming(_ navigationItem: UINavigationItem) -> Swift.Bool { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func navigationItem(_ navigationItem: UINavigationItem, willBeginRenamingWith suggestedTitle: Swift.String, selectedRange: Swift.Range<Swift.String.Index>) -> (Swift.String, Swift.Range<Swift.String.Index>) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func navigationItem(_ navigationItem: UINavigationItem, shouldEndRenamingWith title: Swift.String) -> Swift.Bool { fatalError("not implemented") }
}
extension UINavigationItem {
  @available(iOS 16.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  /// The object that takes part in renaming from the title; not retained.
  /// It is kept in the Objective-C property, which holds it weakly.
  @_Concurrency.MainActor @preconcurrency weak public var renameDelegate: (any UIKit.UINavigationItemRenameDelegate)? {
    get { value(forKey: "renameDelegate") as? any UIKit.UINavigationItemRenameDelegate }
    set { setValue(newValue, forKey: "renameDelegate") }
  }
}
@available(iOS 27.0, tvOS 27.0, visionOS 27.0, *)
@available(watchOS, unavailable)
extension UINavigationItem {
  @_Concurrency.MainActor @preconcurrency public var navigationBarMinimization: UIKit.UIBarMinimization {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UICollectionViewCell {
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var contentConfiguration: (any UIKit.UIContentConfiguration)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UICollectionViewListCell {
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func defaultContentConfiguration() -> UIKit.UIListContentConfiguration { fatalError("not implemented") }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UITableViewCell {
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var contentConfiguration: (any UIKit.UIContentConfiguration)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func defaultContentConfiguration() -> UIKit.UIListContentConfiguration { fatalError("not implemented") }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UITableViewHeaderFooterView {
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var contentConfiguration: (any UIKit.UIContentConfiguration)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func defaultContentConfiguration() -> UIKit.UIListContentConfiguration { fatalError("not implemented") }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIListContentView : UIKit.UIContentView {
  @available(iOS 16.0, tvOS 16.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor public func supports(_ configuration: any UIKit.UIContentConfiguration) -> Swift.Bool { fatalError("not implemented") }
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor public var configuration: any UIKit.UIContentConfiguration {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency convenience public init(configuration: UIKit.UIListContentConfiguration) { fatalError("not implemented") }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
@_Concurrency.MainActor public protocol UIContentView : ObjectiveC.NSObjectProtocol {
  @_Concurrency.MainActor var configuration: any UIKit.UIContentConfiguration { get set }
  @available(iOS 16.0, tvOS 16.0, *)
  @_Concurrency.MainActor func supports(_ configuration: any UIKit.UIContentConfiguration) -> Swift.Bool
}
@available(iOS 16.0, tvOS 16.0, *)
@available(watchOS, unavailable)
extension UIKit.UIContentView {
  @_Concurrency.MainActor public func supports(_ configuration: any UIKit.UIContentConfiguration) -> Swift.Bool { fatalError("not implemented") }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
public protocol UIContentConfiguration {
  @_Concurrency.MainActor func makeContentView() -> any UIView & UIKit.UIContentView
  func updated(for state: any UIKit.UIConfigurationState) -> Self
}
@available(iOS 18.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(macCatalyst, unavailable)
extension UITextFormattingViewController {
  public struct FormattingStyle : Swift.Equatable {
    public var styleKey: Swift.String { fatalError("not implemented") }
    public var title: Foundation.LocalizedStringResource { fatalError("not implemented") }
    public var attributes: Foundation.AttributeContainer { fatalError("not implemented") }
    public init(styleKey: Swift.String, title: Foundation.LocalizedStringResource, attributes: Foundation.AttributeContainer) { fatalError("not implemented") }
    public init(styleKey: Swift.String, title: Foundation.LocalizedStringResource, attributes: [Foundation.NSAttributedString.Key : Any]) { fatalError("not implemented") }
    public static func == (a: UITextFormattingViewController.FormattingStyle, b: UITextFormattingViewController.FormattingStyle) -> Swift.Bool { fatalError("not implemented") }
  }
}
@available(iOS 18.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(macCatalyst, unavailable)
extension UITextFormattingViewController.Configuration {
  public var formattingStyles: [UITextFormattingViewController.FormattingStyle]? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(tvOS, unavailable)
@available(visionOS, unavailable)
extension UISheetPresentationController.Detent {
  @available(iOS 16.0, *)
  @_Concurrency.MainActor @preconcurrency public static func custom(identifier: UISheetPresentationController.Detent.Identifier? = nil, resolver: @escaping (_ context: any UISheetPresentationControllerDetentResolutionContext) -> CoreFoundation.CGFloat?) -> UISheetPresentationController.Detent { fatalError("not implemented") }
  @available(iOS 16.0, *)
  @_Concurrency.MainActor @preconcurrency public func resolvedValue(in context: any UISheetPresentationControllerDetentResolutionContext) -> CoreFoundation.CGFloat? { fatalError("not implemented") }
}
@available(tvOS, unavailable)
extension UISheetPresentationController {
  @available(iOS 15.0, *)
  @available(visionOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var preferredCornerRadius: CoreFoundation.CGFloat? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
extension Foundation.URLResourceValues {
  @available(iOS, introduced: 8.0, deprecated: 15.0, message: "Use the QuickLookThumbnailing framework and extension point instead")
  @available(watchOS, introduced: 2.0, deprecated: 8.0, message: "Use the QuickLookThumbnailing framework and extension point instead")
  @available(visionOS, introduced: 1.0, deprecated: 1.0, message: "Use the QuickLookThumbnailing framework and extension point instead")
  public var thumbnailDictionary: [Foundation.URLThumbnailDictionaryItem : UIImage]? {
    get { fatalError("not implemented") }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
extension UIImageView {
  @_Concurrency.MainActor @preconcurrency public func addSymbolEffect(_ effect: some Symbols.SymbolEffect & Symbols.DiscreteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true, completion: UIKit.UISymbolEffectCompletion? = nil) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func addSymbolEffect(_ effect: some Symbols.SymbolEffect & Symbols.IndefiniteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true, completion: UIKit.UISymbolEffectCompletion? = nil) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func addSymbolEffect(_ effect: some Symbols.SymbolEffect & Symbols.DiscreteSymbolEffect & Symbols.IndefiniteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true, completion: UIKit.UISymbolEffectCompletion? = nil) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func removeSymbolEffect(ofType effect: some Symbols.SymbolEffect & Symbols.DiscreteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true, completion: UIKit.UISymbolEffectCompletion? = nil) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func removeSymbolEffect(ofType effect: some Symbols.SymbolEffect & Symbols.IndefiniteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true, completion: UIKit.UISymbolEffectCompletion? = nil) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func removeSymbolEffect(ofType effect: some Symbols.SymbolEffect & Symbols.DiscreteSymbolEffect & Symbols.IndefiniteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true, completion: UIKit.UISymbolEffectCompletion? = nil) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func removeAllSymbolEffects(options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func setSymbolImage(_ image: UIImage, contentTransition: some Symbols.SymbolEffect & Symbols.ContentTransitionSymbolEffect, options: Symbols.SymbolEffectOptions = .default, completion: UIKit.UISymbolEffectCompletion? = nil) { fatalError("not implemented") }
}
@available(iOS 17.0, tvOS 17.0, *)
public typealias UISymbolEffectCompletion = (UIKit.UISymbolEffectCompletionContext) -> Swift.Void
@available(iOS 17.0, tvOS 17.0, *)
@_Concurrency.MainActor public struct UISymbolEffectCompletionContext {
  @_Concurrency.MainActor public var isFinished: Swift.Bool {
    get { fatalError("not implemented") }
  }
  @_Concurrency.MainActor weak public var sender: Swift.AnyObject? {
    get { fatalError("not implemented") }
  }
  @_Concurrency.MainActor public var effect: any Symbols.SymbolEffect {
    get { fatalError("not implemented") }
  }
}
@available(iOS 11.0, tvOS 11.0, visionOS 1.0, *)
@available(watchOS, unavailable)
extension UIFocusItem {
  /// Whether the item is the one its focus system has focused.
  @_Concurrency.MainActor @preconcurrency public var isFocused: Swift.Bool {
    get { UIFocusSystem.__focusSystem(for: self)?.focusedItem === self }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
extension UIWindowScene.ActivationRequestOptions {
  @_Concurrency.MainActor @preconcurrency public var placement: (any UIKit.UIWindowScenePlacement)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(iOS 16.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UIEditMenuConfiguration {
  @_Concurrency.MainActor @preconcurrency public var identifier: Swift.AnyHashable {
    get { fatalError("not implemented") }
  }
  @_Concurrency.MainActor @preconcurrency convenience public init(identifier: Swift.AnyHashable?, sourcePoint: CoreFoundation.CGPoint) { fatalError("not implemented") }
}
@available(iOS 14.0, *)
@_Concurrency.MainActor @preconcurrency open class UIIndirectScribbleInteraction<Delegate> : ObjectiveC.NSObject, UIInteraction where Delegate : UIKit.UIIndirectScribbleInteractionDelegate {
  @_Concurrency.MainActor @preconcurrency @objc weak public var view: UIView? {
    get { fatalError("not implemented") }
  }
  @_Concurrency.MainActor @preconcurrency weak public var delegate: Delegate? {
    get { fatalError("not implemented") }
  }
  @_Concurrency.MainActor @preconcurrency @objc public func willMove(to view: UIView?) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency @objc public func didMove(to view: UIView?) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public init(delegate: Delegate) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public var isHandlingWriting: Swift.Bool {
    get { fatalError("not implemented") }
  }
}
@available(iOS 14.0, *)
public protocol UIIndirectScribbleInteractionDelegate : ObjectiveC.NSObjectProtocol {
  associatedtype ElementIdentifier : Swift.Hashable = Swift.String
  func indirectScribbleInteraction(_ interaction: any UIInteraction, requestElementsIn rect: CoreFoundation.CGRect, completion: @escaping ([Self.ElementIdentifier]) -> Swift.Void)
  @available(iOS 15.0, *)
  @_Concurrency.MainActor func indirectScribbleInteraction(_ interaction: any UIInteraction, requestElementsIn rect: CoreFoundation.CGRect) async -> [Self.ElementIdentifier]
  func indirectScribbleInteraction(_ interaction: any UIInteraction, isElementFocused elementIdentifier: Self.ElementIdentifier) -> Swift.Bool
  func indirectScribbleInteraction(_ interaction: any UIInteraction, frameForElement elementIdentifier: Self.ElementIdentifier) -> CoreFoundation.CGRect
  func indirectScribbleInteraction(_ interaction: any UIInteraction, focusElementIfNeeded elementIdentifier: Self.ElementIdentifier, referencePoint focusReferencePoint: CoreFoundation.CGPoint, completion: @escaping ((any UIResponder & UITextInput)?) -> Swift.Void)
  @available(iOS 15.0, *)
  @_Concurrency.MainActor func indirectScribbleInteraction(_ interaction: any UIInteraction, focusElementIfNeeded elementIdentifier: Self.ElementIdentifier, referencePoint focusReferencePoint: CoreFoundation.CGPoint) async -> (any UIResponder & UITextInput)?
  func indirectScribbleInteraction(_ interaction: any UIInteraction, shouldDelayFocusForElement elementIdentifier: Self.ElementIdentifier) -> Swift.Bool
  func indirectScribbleInteraction(_ interaction: any UIInteraction, willBeginWritingInElement elementIdentifier: Self.ElementIdentifier)
  func indirectScribbleInteraction(_ interaction: any UIInteraction, didFinishWritingInElement elementIdentifier: Self.ElementIdentifier)
}
@available(iOS 14.0, *)
extension UIKit.UIIndirectScribbleInteractionDelegate {
  public func indirectScribbleInteraction(_ interaction: any UIInteraction, willBeginWritingInElement elementIdentifier: Self.ElementIdentifier) { fatalError("not implemented") }
  public func indirectScribbleInteraction(_ interaction: any UIInteraction, didFinishWritingInElement elementIdentifier: Self.ElementIdentifier) { fatalError("not implemented") }
  public func indirectScribbleInteraction(_ interaction: any UIInteraction, shouldDelayFocusForElement elementIdentifier: Self.ElementIdentifier) -> Swift.Bool { fatalError("not implemented") }
}
@available(iOS 15.0, *)
extension UIKit.UIIndirectScribbleInteractionDelegate {
  @_Concurrency.MainActor public func indirectScribbleInteraction(_ interaction: any UIInteraction, requestElementsIn rect: CoreFoundation.CGRect) async -> [Self.ElementIdentifier] { fatalError("not implemented") }
  @_Concurrency.MainActor public func indirectScribbleInteraction(_ interaction: any UIInteraction, focusElementIfNeeded elementIdentifier: Self.ElementIdentifier, referencePoint focusReferencePoint: CoreFoundation.CGPoint) async -> (any UIResponder & UITextInput)? { fatalError("not implemented") }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UICollectionView {
  #if compiler(>=5.3) && $TildeSendable
  public struct CellRegistration<Cell, Item> : ~Swift.Sendable where Cell : UICollectionViewCell {
    public typealias Handler = (_ cell: Cell, _ indexPath: Foundation.IndexPath, _ itemIdentifier: Item) -> Swift.Void
    public init(handler: @escaping UICollectionView.CellRegistration<Cell, Item>.Handler) { fatalError("not implemented") }
    @available(visionOS, introduced: 1.0, deprecated: 1.0, message: "Loading Interface Builder products will not be supported in a future version of visionOS.")
    public init(cellNib: UINib, handler: @escaping UICollectionView.CellRegistration<Cell, Item>.Handler) { fatalError("not implemented") }
  }
  #else
  public struct CellRegistration<Cell, Item> where Cell : UICollectionViewCell {
    public typealias Handler = (_ cell: Cell, _ indexPath: Foundation.IndexPath, _ itemIdentifier: Item) -> Swift.Void
    public init(handler: @escaping UICollectionView.CellRegistration<Cell, Item>.Handler) { fatalError("not implemented") }
    @available(visionOS, introduced: 1.0, deprecated: 1.0, message: "Loading Interface Builder products will not be supported in a future version of visionOS.")
    public init(cellNib: UINib, handler: @escaping UICollectionView.CellRegistration<Cell, Item>.Handler) { fatalError("not implemented") }
  }
  #endif
  #if compiler(>=5.3) && $TildeSendable
  public struct SupplementaryRegistration<Supplementary> : ~Swift.Sendable where Supplementary : UICollectionReusableView {
    public typealias Handler = (_ supplementaryView: Supplementary, _ elementKind: Swift.String, _ indexPath: Foundation.IndexPath) -> Swift.Void
    public init(elementKind: Swift.String, handler: @escaping UICollectionView.SupplementaryRegistration<Supplementary>.Handler) { fatalError("not implemented") }
    @available(visionOS, introduced: 1.0, deprecated: 1.0, message: "Loading Interface Builder products will not be supported in a future version of visionOS.")
    public init(supplementaryNib: UINib, elementKind: Swift.String, handler: @escaping UICollectionView.SupplementaryRegistration<Supplementary>.Handler) { fatalError("not implemented") }
  }
  #else
  public struct SupplementaryRegistration<Supplementary> where Supplementary : UICollectionReusableView {
    public typealias Handler = (_ supplementaryView: Supplementary, _ elementKind: Swift.String, _ indexPath: Foundation.IndexPath) -> Swift.Void
    public init(elementKind: Swift.String, handler: @escaping UICollectionView.SupplementaryRegistration<Supplementary>.Handler) { fatalError("not implemented") }
    @available(visionOS, introduced: 1.0, deprecated: 1.0, message: "Loading Interface Builder products will not be supported in a future version of visionOS.")
    public init(supplementaryNib: UINib, elementKind: Swift.String, handler: @escaping UICollectionView.SupplementaryRegistration<Supplementary>.Handler) { fatalError("not implemented") }
  }
  #endif
  @_Concurrency.MainActor @preconcurrency public func dequeueConfiguredReusableCell<Cell, Item>(using registration: UICollectionView.CellRegistration<Cell, Item>, for indexPath: Foundation.IndexPath, item: Item?) -> Cell where Cell : UICollectionViewCell { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func dequeueConfiguredReusableSupplementary<Supplementary>(using registration: UICollectionView.SupplementaryRegistration<Supplementary>, for indexPath: Foundation.IndexPath) -> Supplementary where Supplementary : UICollectionReusableView { fatalError("not implemented") }
}
@available(iOS 17.0, tvOS 17.0, *)
public struct UISceneSessionActivationRequest : Swift.Hashable {
  public var role: UISceneSession.Role {
    get { fatalError("not implemented") }
  }
  public var session: UISceneSession? {
    get { fatalError("not implemented") }
  }
  public var userActivity: Foundation.NSUserActivity? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var options: UIScene.ActivationRequestOptions? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(role: UISceneSession.Role = .windowApplication, userActivity: Foundation.NSUserActivity? = nil, options: UIScene.ActivationRequestOptions? = nil) { fatalError("not implemented") }
  public init(session: UISceneSession, userActivity: Foundation.NSUserActivity? = nil, options: UIScene.ActivationRequestOptions? = nil) { fatalError("not implemented") }
  public static func == (a: UIKit.UISceneSessionActivationRequest, b: UIKit.UISceneSessionActivationRequest) -> Swift.Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
  public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
extension UIApplication {
  @_Concurrency.MainActor @preconcurrency public func activateSceneSession(for request: UIKit.UISceneSessionActivationRequest, errorHandler: ((any Swift.Error) -> Swift.Void)? = nil) { fatalError("not implemented") }
}
extension UIPasteboard {
  /// What pattern detection found in an item.
  @available(iOS 15.0, *)
  public struct DetectedValues {
    internal var _patterns: Swift.Set<Swift.PartialKeyPath<UIPasteboard.DetectedValues>> = []
    internal var _values: [UIPasteboard.DetectionPattern: Any] = [:]
    /// The key paths of the patterns that were found.
    public var patterns: Swift.Set<Swift.PartialKeyPath<UIPasteboard.DetectedValues>> {
    get { _patterns }
  }
    /// The text, when it is likely a web address; empty otherwise.
    public var probableWebURL: Swift.String {
    get { _values[.probableWebURL] as? String ?? "" }
  }
    /// The text, when it is likely words to search for; empty otherwise.
    public var probableWebSearch: Swift.String {
    get { _values[.probableWebSearch] as? String ?? "" }
  }
    /// The number the text is, if it is one.
    public var number: Swift.Double? {
    get { (_values[.number] as? Foundation.NSNumber)?.doubleValue }
  }
    /// Links; their match objects cannot be made here, so always empty.
    public var links: [DataDetection.DDMatchLink] {
    get { [] }
  }
    /// Phone numbers; always empty here.
    public var phoneNumbers: [DataDetection.DDMatchPhoneNumber] {
    get { [] }
  }
    /// Mail addresses; always empty here.
    public var emailAddresses: [DataDetection.DDMatchEmailAddress] {
    get { [] }
  }
    /// Postal addresses; always empty here.
    public var postalAddresses: [DataDetection.DDMatchPostalAddress] {
    get { [] }
  }
    /// Calendar events; always empty here.
    public var calendarEvents: [DataDetection.DDMatchCalendarEvent] {
    get { [] }
  }
    /// Shipment tracking numbers; always empty here.
    public var shipmentTrackingNumbers: [DataDetection.DDMatchShipmentTrackingNumber] {
    get { [] }
  }
    /// Flight numbers; always empty here.
    public var flightNumbers: [DataDetection.DDMatchFlightNumber] {
    get { [] }
  }
    /// Money amounts; always empty here.
    public var moneyAmounts: [DataDetection.DDMatchMoneyAmount] {
    get { [] }
  }
  }
}
@available(iOS 15.0, *)
extension UIPasteboard {
  /// The pattern each value key path stands for.
  internal static let _detectionKeyPaths: [(Swift.PartialKeyPath<UIPasteboard.DetectedValues>, UIPasteboard.DetectionPattern)] = [
    (\UIPasteboard.DetectedValues.probableWebURL, .probableWebURL),
    (\UIPasteboard.DetectedValues.probableWebSearch, .probableWebSearch),
    (\UIPasteboard.DetectedValues.number, .number),
    (\UIPasteboard.DetectedValues.links, .init(rawValue: "com.apple.uikit.pasteboard-detection-pattern.dd.link")),
    (\UIPasteboard.DetectedValues.phoneNumbers, .init(rawValue: "com.apple.uikit.pasteboard-detection-pattern.dd.phone")),
    (\UIPasteboard.DetectedValues.emailAddresses, .init(rawValue: "com.apple.uikit.pasteboard-detection-pattern.dd.email")),
    (\UIPasteboard.DetectedValues.postalAddresses, .init(rawValue: "com.apple.uikit.pasteboard-detection-pattern.dd.address")),
    (\UIPasteboard.DetectedValues.calendarEvents, .init(rawValue: "com.apple.uikit.pasteboard-detection-pattern.dd.event")),
    (\UIPasteboard.DetectedValues.shipmentTrackingNumbers, .init(rawValue: "com.apple.uikit.pasteboard-detection-pattern.dd.shipment")),
    (\UIPasteboard.DetectedValues.flightNumbers, .init(rawValue: "com.apple.uikit.pasteboard-detection-pattern.dd.flight")),
    (\UIPasteboard.DetectedValues.moneyAmounts, .init(rawValue: "com.apple.uikit.pasteboard-detection-pattern.dd.money")),
  ]
  internal static func _patterns(for keyPaths: Swift.Set<Swift.PartialKeyPath<UIPasteboard.DetectedValues>>) -> Swift.Set<UIPasteboard.DetectionPattern> {
    Swift.Set(_detectionKeyPaths.filter { keyPaths.contains($0.0) }.map(\.1))
  }
  internal static func _keyPaths(for patterns: Swift.Set<UIPasteboard.DetectionPattern>) -> Swift.Set<Swift.PartialKeyPath<UIPasteboard.DetectedValues>> {
    Swift.Set(_detectionKeyPaths.filter { patterns.contains($0.1) }.map(\.0))
  }
  internal static func _detected(_ values: [UIPasteboard.DetectionPattern: Any]?, found: Swift.Set<UIPasteboard.DetectionPattern>) -> UIPasteboard.DetectedValues {
    var detected = DetectedValues()
    detected._values = values ?? [:]
    detected._patterns = _keyPaths(for: found)
    return detected
  }
}
extension UIPasteboard {
  /// Which patterns the first item matches.
  @available(iOS, introduced: 14.0, deprecated: 15.0)
  @available(visionOS, introduced: 1.0, deprecated: 1.0)
  public func detectPatterns(for patterns: Swift.Set<UIPasteboard.DetectionPattern>, completionHandler: @escaping (Swift.Result<Swift.Set<UIPasteboard.DetectionPattern>, any Swift.Error>) -> ()) {
    __detectPatterns(forPatterns: patterns) { found, error in completionHandler(found.map { .success($0) } ?? .failure(error ?? CocoaError(.featureUnsupported))) }
  }
  /// Which of the key paths' patterns the first item matches.
  @available(iOS 15.0, *)
  public func detectPatterns(for keyPaths: Swift.Set<Swift.PartialKeyPath<UIPasteboard.DetectedValues>>, completionHandler: @escaping (Swift.Result<Swift.Set<Swift.PartialKeyPath<UIPasteboard.DetectedValues>>, any Swift.Error>) -> ()) {
    __detectPatterns(forPatterns: UIPasteboard._patterns(for: keyPaths)) { found, error in
      completionHandler(found.map { .success(UIPasteboard._keyPaths(for: $0)) } ?? .failure(error ?? CocoaError(.featureUnsupported)))
    }
  }
  /// Which of the key paths' patterns the first item matches.
  @available(iOS 15.0, *)
  public func detectedPatterns(for keyPaths: Swift.Set<Swift.PartialKeyPath<UIPasteboard.DetectedValues>>) async throws -> Swift.Set<Swift.PartialKeyPath<UIPasteboard.DetectedValues>> {
    try await withCheckedThrowingContinuation { continuation in detectPatterns(for: keyPaths) { continuation.resume(with: $0) } }
  }
  /// Which patterns each chosen item matches.
  @available(iOS, introduced: 14.0, deprecated: 15.0)
  @available(visionOS, introduced: 1.0, deprecated: 1.0)
  public func detectPatterns(for patterns: Swift.Set<UIPasteboard.DetectionPattern>, inItemSet itemSet: Foundation.IndexSet?, completionHandler: @escaping (Swift.Result<[Swift.Set<UIPasteboard.DetectionPattern>], any Swift.Error>) -> ()) {
    __detectPatterns(forPatterns: patterns, inItemSet: itemSet) { found, error in completionHandler(found.map { .success($0) } ?? .failure(error ?? CocoaError(.featureUnsupported))) }
  }
  /// Which of the key paths' patterns each chosen item matches.
  @available(iOS 15.0, *)
  public func detectPatterns(for keyPaths: Swift.Set<Swift.PartialKeyPath<UIPasteboard.DetectedValues>>, inItemSet itemSet: Foundation.IndexSet?, completionHandler: @escaping (Swift.Result<[Swift.Set<Swift.PartialKeyPath<UIPasteboard.DetectedValues>>], any Swift.Error>) -> ()) {
    __detectPatterns(forPatterns: UIPasteboard._patterns(for: keyPaths), inItemSet: itemSet) { found, error in
      completionHandler(found.map { .success($0.map(UIPasteboard._keyPaths(for:))) } ?? .failure(error ?? CocoaError(.featureUnsupported)))
    }
  }
  /// Which of the key paths' patterns each chosen item matches.
  @available(iOS 15.0, *)
  public func detectedPatterns(for keyPaths: Swift.Set<Swift.PartialKeyPath<UIPasteboard.DetectedValues>>, inItemSet itemSet: Foundation.IndexSet?) async throws -> [Swift.Set<Swift.PartialKeyPath<UIPasteboard.DetectedValues>>] {
    try await withCheckedThrowingContinuation { continuation in detectPatterns(for: keyPaths, inItemSet: itemSet) { continuation.resume(with: $0) } }
  }
  /// The values the first item gives for the patterns.
  @available(iOS, introduced: 14.0, deprecated: 15.0)
  @available(visionOS, introduced: 1.0, deprecated: 1.0)
  public func detectValues(for patterns: Swift.Set<UIPasteboard.DetectionPattern>, completionHandler: @escaping (Swift.Result<[UIPasteboard.DetectionPattern : Any], any Swift.Error>) -> ()) {
    __detectValues(forPatterns: patterns) { found, error in completionHandler(found.map { .success($0) } ?? .failure(error ?? CocoaError(.featureUnsupported))) }
  }
  /// The values the first item gives for the key paths' patterns.
  @available(iOS 15.0, *)
  public func detectValues(for keyPaths: Swift.Set<Swift.PartialKeyPath<UIPasteboard.DetectedValues>>, completionHandler: @escaping (Swift.Result<UIPasteboard.DetectedValues, any Swift.Error>) -> ()) {
    let patterns = UIPasteboard._patterns(for: keyPaths)
    __detectPatterns(forPatterns: patterns) { [self] found, error in
      guard let found else { return completionHandler(.failure(error ?? CocoaError(.featureUnsupported))) }
      __detectValues(forPatterns: patterns) { values, error in
        completionHandler(values.map { .success(UIPasteboard._detected($0, found: found)) } ?? .failure(error ?? CocoaError(.featureUnsupported)))
      }
    }
  }
  /// The values the first item gives for the key paths' patterns.
  @available(iOS 15.0, *)
  public func detectedValues(for keyPaths: Swift.Set<Swift.PartialKeyPath<UIPasteboard.DetectedValues>>) async throws -> UIPasteboard.DetectedValues {
    try await withCheckedThrowingContinuation { continuation in detectValues(for: keyPaths) { continuation.resume(with: $0) } }
  }
  /// The values each chosen item gives for the patterns.
  @available(iOS, introduced: 14.0, deprecated: 15.0)
  @available(visionOS, introduced: 1.0, deprecated: 1.0)
  public func detectValues(for patterns: Swift.Set<UIPasteboard.DetectionPattern>, inItemSet itemSet: Foundation.IndexSet?, completionHandler: @escaping (Swift.Result<[[UIPasteboard.DetectionPattern : Any]], any Swift.Error>) -> ()) {
    __detectValues(forPatterns: patterns, inItemSet: itemSet) { found, error in completionHandler(found.map { .success($0) } ?? .failure(error ?? CocoaError(.featureUnsupported))) }
  }
  /// The values each chosen item gives for the key paths' patterns.
  @available(iOS 15.0, *)
  public func detectValues(for keyPaths: Swift.Set<Swift.PartialKeyPath<UIPasteboard.DetectedValues>>, inItemSet itemSet: Foundation.IndexSet?, completionHandler: @escaping (Swift.Result<[UIPasteboard.DetectedValues], any Swift.Error>) -> ()) {
    let patterns = UIPasteboard._patterns(for: keyPaths)
    __detectPatterns(forPatterns: patterns, inItemSet: itemSet) { [self] found, error in
      guard let found else { return completionHandler(.failure(error ?? CocoaError(.featureUnsupported))) }
      __detectValues(forPatterns: patterns, inItemSet: itemSet) { values, error in
        guard let values else { return completionHandler(.failure(error ?? CocoaError(.featureUnsupported))) }
        completionHandler(.success(zip(values, found).map { UIPasteboard._detected($0.0, found: $0.1) }))
      }
    }
  }
  /// The values each chosen item gives for the key paths' patterns.
  @available(iOS 15.0, *)
  public func detectedValues(for keyPaths: Swift.Set<Swift.PartialKeyPath<UIPasteboard.DetectedValues>>, inItemSet itemSet: Foundation.IndexSet?) async throws -> [UIPasteboard.DetectedValues] {
    try await withCheckedThrowingContinuation { continuation in detectValues(for: keyPaths, inItemSet: itemSet) { continuation.resume(with: $0) } }
  }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UICollectionViewDiffableDataSource {
  #if compiler(>=5.3) && $TildeSendable
  @preconcurrency public struct SectionSnapshotHandlers<ItemIdentifierType> : ~Swift.Sendable where ItemIdentifierType : Swift.Hashable, ItemIdentifierType : Swift.Sendable {
    public var shouldExpandItem: ((ItemIdentifierType) -> Swift.Bool)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var willExpandItem: ((ItemIdentifierType) -> Swift.Void)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var shouldCollapseItem: ((ItemIdentifierType) -> Swift.Bool)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var willCollapseItem: ((ItemIdentifierType) -> Swift.Void)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var snapshotForExpandingParent: ((ItemIdentifierType, UIKit.NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>) -> UIKit.NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init() { fatalError("not implemented") }
  }
  #else
  @preconcurrency public struct SectionSnapshotHandlers<ItemIdentifierType> where ItemIdentifierType : Swift.Hashable, ItemIdentifierType : Swift.Sendable {
    public var shouldExpandItem: ((ItemIdentifierType) -> Swift.Bool)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var willExpandItem: ((ItemIdentifierType) -> Swift.Void)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var shouldCollapseItem: ((ItemIdentifierType) -> Swift.Bool)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var willCollapseItem: ((ItemIdentifierType) -> Swift.Void)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var snapshotForExpandingParent: ((ItemIdentifierType, UIKit.NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>) -> UIKit.NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init() { fatalError("not implemented") }
  }
  #endif
  @_Concurrency.MainActor @preconcurrency public var sectionSnapshotHandlers: UIKit.UICollectionViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType>.SectionSnapshotHandlers<ItemIdentifierType> {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(iOS 17.0, tvOS 17.0, watchOS 10.0, *)
public struct UIImageReader {
  public struct Configuration : Swift.Equatable {
    public var prefersHighDynamicRange: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var preparesImagesForDisplay: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var preferredThumbnailSize: CoreFoundation.CGSize {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var pixelsPerInch: Swift.Double {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init() { fatalError("not implemented") }
    public static func == (a: UIKit.UIImageReader.Configuration, b: UIKit.UIImageReader.Configuration) -> Swift.Bool { fatalError("not implemented") }
  }
  public static var `default`: UIKit.UIImageReader { fatalError("not implemented") }
  public init(configuration: UIKit.UIImageReader.Configuration) { fatalError("not implemented") }
  public var configuration: UIKit.UIImageReader.Configuration {
    get { fatalError("not implemented") }
  }
  public func image(contentsOf fileURL: Foundation.URL) -> UIImage? { fatalError("not implemented") }
  public func image(data: Foundation.Data) -> UIImage? { fatalError("not implemented") }
  public func image(contentsOf fileURL: Foundation.URL) async -> UIImage? { fatalError("not implemented") }
  public func image(data: Foundation.Data) async -> UIImage? { fatalError("not implemented") }
}
@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UIScene {
  @available(iOS 26.0, visionOS 26.0, tvOS 26.0, *)
  @available(watchOS, unavailable)
  public struct DestructionCondition : Swift.Hashable, Swift.Equatable, Swift.Sendable, Swift.CustomStringConvertible {
    @available(visionOS 26.0, *)
    @available(iOS, unavailable)
    @available(watchOS, unavailable)
    @available(tvOS, unavailable)
    public static var userInitiatedDismissal: UIScene.DestructionCondition {
    get { fatalError("not implemented") }
  }
    @available(visionOS 26.0, *)
    @available(iOS, unavailable)
    @available(watchOS, unavailable)
    @available(tvOS, unavailable)
    public static var systemDisconnection: UIScene.DestructionCondition {
    get { fatalError("not implemented") }
  }
    public var description: Swift.String {
    get { fatalError("not implemented") }
  }
    public static func == (a: UIScene.DestructionCondition, b: UIScene.DestructionCondition) -> Swift.Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
    public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
  }
}
@available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
@available(watchOS, unavailable)
extension UIView {
  @available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
  @available(watchOS, unavailable)
  public struct ReservedRegion : Swift.Equatable, Swift.Hashable, Swift.Identifiable {
    public var id: UIView.ReservedRegion.ID { fatalError("not implemented") }
    public var kind: UIView.ReservedRegion.Kind { fatalError("not implemented") }
    public var frame: CoreFoundation.CGRect { fatalError("not implemented") }
    public var margins: UIEdgeInsets { fatalError("not implemented") }
    public var isActive: Swift.Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
    public static func == (a: UIView.ReservedRegion, b: UIView.ReservedRegion) -> Swift.Bool { fatalError("not implemented") }
    public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
  }
  @available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func reservedRegions(kind: UIView.ReservedRegion.Kind, options: UIView.ReservedRegion.QueryOptions = []) -> [UIView.ReservedRegion] { fatalError("not implemented") }
}
@available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
@available(watchOS, unavailable)
extension UIView.ReservedRegion {
  @available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
  @available(watchOS, unavailable)
  public struct ID : Swift.Equatable, Swift.Hashable {
    public static func == (a: UIView.ReservedRegion.ID, b: UIView.ReservedRegion.ID) -> Swift.Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
    public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
  }
  @available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
  @available(watchOS, unavailable)
  public struct Kind : Swift.Equatable, Swift.Hashable {
    public static var occlusion: UIView.ReservedRegion.Kind { fatalError("not implemented") }
    public static var division: UIView.ReservedRegion.Kind { fatalError("not implemented") }
    public static func == (a: UIView.ReservedRegion.Kind, b: UIView.ReservedRegion.Kind) -> Swift.Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
    public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
  }
  @available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
  @available(watchOS, unavailable)
  public struct QueryOptions : Swift.OptionSet {
    public static var includeInactive: UIView.ReservedRegion.QueryOptions { fatalError("not implemented") }
    public init(rawValue: Swift.UInt) { fatalError("not implemented") }
    public var rawValue: Swift.UInt { fatalError("not implemented") }
    @available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
    @available(watchOS, unavailable)
    public typealias ArrayLiteralElement = UIView.ReservedRegion.QueryOptions
    @available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
    @available(watchOS, unavailable)
    public typealias Element = UIView.ReservedRegion.QueryOptions
    @available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
    @available(watchOS, unavailable)
    public typealias RawValue = Swift.UInt
  }
}
@available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
@available(watchOS, unavailable)
extension UIView.ReservedRegion.ID : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  public var description: Swift.String {
    get { fatalError("not implemented") }
  }
  public var debugDescription: Swift.String {
    get { fatalError("not implemented") }
  }
  public var customMirror: Swift.Mirror {
    get { fatalError("not implemented") }
  }
}
@available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
@available(watchOS, unavailable)
extension UIView.ReservedRegion.Kind : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  public var description: Swift.String {
    get { fatalError("not implemented") }
  }
  public var debugDescription: Swift.String {
    get { fatalError("not implemented") }
  }
  public var customMirror: Swift.Mirror {
    get { fatalError("not implemented") }
  }
}
extension UIBarButtonItem {
  @available(iOS 14.0, tvOS 14.0, *)
  @_Concurrency.MainActor @preconcurrency convenience public init(systemItem: UIBarButtonItem.SystemItem, primaryAction: UIAction? = nil, menu: UIMenu? = nil) { fatalError("not implemented") }
  @available(iOS 14.0, tvOS 14.0, *)
  @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String? = nil, image: UIImage? = nil, primaryAction: UIAction? = nil, menu: UIMenu? = nil) { fatalError("not implemented") }
  @available(iOS 16.0, tvOS 16.0, *)
  @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String?, image: UIImage?, target: Swift.AnyObject?, action: ObjectiveC.Selector?, menu: UIMenu? = nil) { fatalError("not implemented") }
}
extension UIBarButtonItem {
  @available(iOS 16.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func creatingOptionalGroup(customizationIdentifier: Swift.String, isInDefaultCustomization: Swift.Bool = true) -> UIBarButtonItemGroup { fatalError("not implemented") }
}
@available(iOS 17.0, tvOS 17.0, *)
extension UIBarButtonItem {
  @_Concurrency.MainActor @preconcurrency public func addSymbolEffect(_ effect: some Symbols.SymbolEffect & Symbols.DiscreteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func addSymbolEffect(_ effect: some Symbols.SymbolEffect & Symbols.IndefiniteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func addSymbolEffect(_ effect: some Symbols.SymbolEffect & Symbols.DiscreteSymbolEffect & Symbols.IndefiniteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func removeSymbolEffect(ofType effect: some Symbols.SymbolEffect & Symbols.DiscreteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func removeSymbolEffect(ofType effect: some Symbols.SymbolEffect & Symbols.IndefiniteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func removeSymbolEffect(ofType effect: some Symbols.SymbolEffect & Symbols.DiscreteSymbolEffect & Symbols.IndefiniteSymbolEffect, options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func removeAllSymbolEffects(options: Symbols.SymbolEffectOptions = .default, animated: Swift.Bool = true) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func setSymbolImage(_ image: UIImage, contentTransition: some Symbols.SymbolEffect & Symbols.ContentTransitionSymbolEffect, options: Symbols.SymbolEffectOptions = .default) { fatalError("not implemented") }
}
#if compiler(>=5.3) && $TildeSendable
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
public struct UIOverlayArrangement : ~Swift.Sendable {
  public struct ViewProperties : ~Swift.Sendable {
    public var edge: NSDirectionalRectEdge {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  }
  public init() { fatalError("not implemented") }
  public var defaultViewProperties: UIKit.UIOverlayArrangement.ViewProperties {
    get { fatalError("not implemented") }
  }
  public mutating func setViewProperties(_ properties: UIKit.UIOverlayArrangement.ViewProperties, for placement: UIArrangementViewController.ViewPlacement) { fatalError("not implemented") }
  public func axes(_ axes: UIKit.UIAxis) -> UIKit.UIOverlayArrangement { fatalError("not implemented") }
}
#else
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
public struct UIOverlayArrangement {
  public struct ViewProperties {
    public var edge: NSDirectionalRectEdge {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  }
  public init() { fatalError("not implemented") }
  public var defaultViewProperties: UIKit.UIOverlayArrangement.ViewProperties {
    get { fatalError("not implemented") }
  }
  public mutating func setViewProperties(_ properties: UIKit.UIOverlayArrangement.ViewProperties, for placement: UIArrangementViewController.ViewPlacement) { fatalError("not implemented") }
  public func axes(_ axes: UIKit.UIAxis) -> UIKit.UIOverlayArrangement { fatalError("not implemented") }
}
#endif
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
extension UIArrangementViewController.Arrangement where Self == UIKit.UIOverlayArrangement {
  @_alwaysEmitIntoClient public static var overlay: UIKit.UIOverlayArrangement {
    get { fatalError("not implemented") }
  }
}
#if compiler(>=5.3) && $TildeSendable
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
public struct UISplitArrangement : ~Swift.Sendable {
  public struct Dimension : Swift.Equatable, Swift.Hashable, Swift.Sendable {
    public static var automatic: UIKit.UISplitArrangement.Dimension {
    get { fatalError("not implemented") }
  }
    public static var intrinsic: UIKit.UISplitArrangement.Dimension {
    get { fatalError("not implemented") }
  }
    public static func fractional(_ dimension: CoreFoundation.CGFloat) -> UIKit.UISplitArrangement.Dimension { fatalError("not implemented") }
    public static func absolute(_ dimension: CoreFoundation.CGFloat) -> UIKit.UISplitArrangement.Dimension { fatalError("not implemented") }
    public static func == (a: UIKit.UISplitArrangement.Dimension, b: UIKit.UISplitArrangement.Dimension) -> Swift.Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
    public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
  }
  public struct DimensionRange : Swift.Equatable, Swift.Hashable, Swift.Sendable {
    public var minimum: UIKit.UISplitArrangement.Dimension {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var preferred: UIKit.UISplitArrangement.Dimension {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var maximum: UIKit.UISplitArrangement.Dimension {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init() { fatalError("not implemented") }
    public static func == (a: UIKit.UISplitArrangement.DimensionRange, b: UIKit.UISplitArrangement.DimensionRange) -> Swift.Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
    public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
  }
  public struct ViewProperties : ~Swift.Sendable {
    public var width: UIKit.UISplitArrangement.DimensionRange {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var height: UIKit.UISplitArrangement.DimensionRange {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var layoutPriority: CoreFoundation.CGFloat {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  }
  public init() { fatalError("not implemented") }
  public var defaultViewProperties: UIKit.UISplitArrangement.ViewProperties {
    get { fatalError("not implemented") }
  }
  public mutating func setViewProperties(_ properties: UIKit.UISplitArrangement.ViewProperties, for placement: UIArrangementViewController.ViewPlacement) { fatalError("not implemented") }
  public func axes(_ axes: UIKit.UIAxis) -> UIKit.UISplitArrangement { fatalError("not implemented") }
}
#else
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
public struct UISplitArrangement {
  public struct Dimension : Swift.Equatable, Swift.Hashable, Swift.Sendable {
    public static var automatic: UIKit.UISplitArrangement.Dimension {
    get { fatalError("not implemented") }
  }
    public static var intrinsic: UIKit.UISplitArrangement.Dimension {
    get { fatalError("not implemented") }
  }
    public static func fractional(_ dimension: CoreFoundation.CGFloat) -> UIKit.UISplitArrangement.Dimension { fatalError("not implemented") }
    public static func absolute(_ dimension: CoreFoundation.CGFloat) -> UIKit.UISplitArrangement.Dimension { fatalError("not implemented") }
    public static func == (a: UIKit.UISplitArrangement.Dimension, b: UIKit.UISplitArrangement.Dimension) -> Swift.Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
    public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
  }
  public struct DimensionRange : Swift.Equatable, Swift.Hashable, Swift.Sendable {
    public var minimum: UIKit.UISplitArrangement.Dimension {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var preferred: UIKit.UISplitArrangement.Dimension {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var maximum: UIKit.UISplitArrangement.Dimension {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init() { fatalError("not implemented") }
    public static func == (a: UIKit.UISplitArrangement.DimensionRange, b: UIKit.UISplitArrangement.DimensionRange) -> Swift.Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
    public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
  }
  public struct ViewProperties {
    public var width: UIKit.UISplitArrangement.DimensionRange {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var height: UIKit.UISplitArrangement.DimensionRange {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var layoutPriority: CoreFoundation.CGFloat {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  }
  public init() { fatalError("not implemented") }
  public var defaultViewProperties: UIKit.UISplitArrangement.ViewProperties {
    get { fatalError("not implemented") }
  }
  public mutating func setViewProperties(_ properties: UIKit.UISplitArrangement.ViewProperties, for placement: UIArrangementViewController.ViewPlacement) { fatalError("not implemented") }
  public func axes(_ axes: UIKit.UIAxis) -> UIKit.UISplitArrangement { fatalError("not implemented") }
}
#endif
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
extension UIArrangementViewController.Arrangement where Self == UIKit.UISplitArrangement {
  @_alwaysEmitIntoClient public static var split: UIKit.UISplitArrangement {
    get { fatalError("not implemented") }
  }
}
@available(iOS 17.0, *)
public struct UIWindowSceneProminentPlacement : UIKit.UIWindowScenePlacement {
  public init() { fatalError("not implemented") }
  public static func == (a: UIKit.UIWindowSceneProminentPlacement, b: UIKit.UIWindowSceneProminentPlacement) -> Swift.Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
  public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
}
@available(iOS 17.0, *)
extension UIKit.UIWindowScenePlacement where Self == UIKit.UIWindowSceneProminentPlacement {
  public static func prominent() -> Self { fatalError("not implemented") }
}
extension UIFontPickerViewController.Configuration {
  @available(iOS 18.0, visionOS 2.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var languageFilter: Foundation.Predicate<[Swift.String]>? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(iOS 14.5, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
public struct UIListSeparatorConfiguration : Swift.Hashable {
  public enum Visibility : Swift.Hashable {
    case automatic
    case visible
    case hidden
    public static func == (a: UIKit.UIListSeparatorConfiguration.Visibility, b: UIKit.UIListSeparatorConfiguration.Visibility) -> Swift.Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
    public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
  }
  public var topSeparatorVisibility: UIKit.UIListSeparatorConfiguration.Visibility {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var bottomSeparatorVisibility: UIKit.UIListSeparatorConfiguration.Visibility {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public static var automaticInsets: NSDirectionalEdgeInsets { fatalError("not implemented") }
  public var topSeparatorInsets: NSDirectionalEdgeInsets {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var bottomSeparatorInsets: NSDirectionalEdgeInsets {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var color: UIColor {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var multipleSelectionColor: UIColor {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(iOS 15.0, *)
  @available(watchOS, unavailable)
  @available(tvOS, unavailable)
  public var visualEffect: UIVisualEffect? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(listAppearance: UIKit.UICollectionLayoutListConfiguration.Appearance) { fatalError("not implemented") }
  public static func == (a: UIKit.UIListSeparatorConfiguration, b: UIKit.UIListSeparatorConfiguration) -> Swift.Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
  public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
}
@available(iOS 14.5, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
extension UIKit.UIListSeparatorConfiguration : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  public var description: Swift.String {
    get { fatalError("not implemented") }
  }
  public var debugDescription: Swift.String {
    get { fatalError("not implemented") }
  }
  public var customMirror: Swift.Mirror {
    get { fatalError("not implemented") }
  }
}
@available(iOS 14.5, *)
@available(watchOS, unavailable)
@available(tvOS, unavailable)
extension UIKit.UIListSeparatorConfiguration : Swift._ObjectiveCBridgeable {
  @_semantics("convertToObjectiveC") public func _bridgeToObjectiveC() -> __UIListSeparatorConfiguration { fatalError("not implemented") }
  public static func _forceBridgeFromObjectiveC(_ source: __UIListSeparatorConfiguration, result: inout UIKit.UIListSeparatorConfiguration?) { fatalError("not implemented") }
  public static func _conditionallyBridgeFromObjectiveC(_ input: __UIListSeparatorConfiguration, result: inout UIKit.UIListSeparatorConfiguration?) -> Swift.Bool { fatalError("not implemented") }
  @_effects(readonly) public static func _unconditionallyBridgeFromObjectiveC(_ _configuration: __UIListSeparatorConfiguration?) -> UIKit.UIListSeparatorConfiguration { fatalError("not implemented") }
  @available(iOS 14.5, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  public typealias _ObjectiveCType = __UIListSeparatorConfiguration
}
@available(iOS 13.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIMenuBuilder {
  @_Concurrency.MainActor @preconcurrency public func command(for action: ObjectiveC.Selector, propertyList: Any? = nil) -> UICommand? { fatalError("not implemented") }
}
@available(iOS 26.0, tvOS 26.0, *)
@available(watchOS, unavailable)
extension UIMenuBuilder {
  @_Concurrency.MainActor @preconcurrency public func replace(command replacedAction: ObjectiveC.Selector, propertyList replacedPropertyList: Any? = nil, with replacementElements: [UIMenuElement]) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func remove(command removedAction: ObjectiveC.Selector, propertyList removedPropertyList: Any? = nil) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func insertElements(_ insertedElements: [UIMenuElement], beforeCommand siblingAction: ObjectiveC.Selector, propertyList siblingPropertyList: Any? = nil) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func insertElements(_ insertedElements: [UIMenuElement], afterCommand siblingAction: ObjectiveC.Selector, propertyList siblingPropertyList: Any? = nil) { fatalError("not implemented") }
}
#if compiler(>=5.3) && $TildeSendable
@available(iOS 13.4, *)
public enum UIPointerShape : ~Swift.Sendable {
  case path(_: UIBezierPath)
  case roundedRect(_: CoreFoundation.CGRect, radius: CoreFoundation.CGFloat = UIPointerShape.defaultCornerRadius)
  case verticalBeam(length: CoreFoundation.CGFloat)
  case horizontalBeam(length: CoreFoundation.CGFloat)
  /// QUIRK: the default radius is the smallest positive number, which asks
  /// for the system's radius; observed through
  /// UIPointerShape.defaultCornerRadius on Mac Catalyst 27.0, pinned by
  /// runInteractionTests.
  public static let defaultCornerRadius: CoreFoundation.CGFloat = .leastNormalMagnitude
}
#else
@available(iOS 13.4, *)
public enum UIPointerShape {
  case path(_: UIBezierPath)
  case roundedRect(_: CoreFoundation.CGRect, radius: CoreFoundation.CGFloat = UIPointerShape.defaultCornerRadius)
  case verticalBeam(length: CoreFoundation.CGFloat)
  case horizontalBeam(length: CoreFoundation.CGFloat)
  /// QUIRK: the default radius is the smallest positive number, which asks
  /// for the system's radius; observed through
  /// UIPointerShape.defaultCornerRadius on Mac Catalyst 27.0, pinned by
  /// runInteractionTests.
  public static let defaultCornerRadius: CoreFoundation.CGFloat = .leastNormalMagnitude
}
#endif
@available(iOS 13.4, *)
public enum UIPointerEffect : Swift.Sendable, Swift.Equatable {
  public enum TintMode : Swift.Sendable, Swift.Equatable {
    case none, overlay, underlay
    internal var _rawValue: Int {
      switch self {
      case .none: return 0
      case .overlay: return 1
      case .underlay: return 2
      }
    }
    /// Tint modes are equal when they are the same case.
    public static func == (a: UIKit.UIPointerEffect.TintMode, b: UIKit.UIPointerEffect.TintMode) -> Swift.Bool { a._rawValue == b._rawValue }
    /// Hashes the case.
    public func hash(into hasher: inout Swift.Hasher) { hasher.combine(_rawValue) }
    /// The hash of the case.
    public var hashValue: Swift.Int {
    get { _rawValue.hashValue }
  }
  }
  case automatic(_: UITargetedPreview)
  case highlight(_: UITargetedPreview)
  case lift(_: UITargetedPreview)
  case hover(_: UITargetedPreview, preferredTintMode: UIKit.UIPointerEffect.TintMode = .overlay, prefersShadow: Swift.Bool = false, prefersScaledContent: Swift.Bool = true)
  /// The view the effect applies to.
  public var preview: UITargetedPreview {
    get {
      switch self {
      case let .automatic(preview), let .highlight(preview), let .lift(preview): return preview
      case let .hover(preview, _, _, _): return preview
      }
    }
  }
  /// Effects are equal when they are the same case of the same preview and values.
  public static func == (a: UIKit.UIPointerEffect, b: UIKit.UIPointerEffect) -> Swift.Bool {
    switch (a, b) {
    case let (.automatic(x), .automatic(y)), let (.highlight(x), .highlight(y)), let (.lift(x), .lift(y)): return x === y
    case let (.hover(x, t1, s1, c1), .hover(y, t2, s2, c2)): return x === y && t1 == t2 && s1 == s2 && c1 == c2
    default: return false
    }
  }
}
@available(iOS 15.0, *)
extension UIPointerAccessory {
  public struct Position : Swift.Sendable {
    /// QUIRK: the default offset is 16 points while the named positions sit
    /// at 14; observed through UIPointerAccessory.Position on Mac Catalyst
    /// 27.0, pinned by runInteractionTests.
    public static let defaultOffset: CoreFoundation.CGFloat = 16
    /// Points from the pointer's centre.
    public var offset: CoreFoundation.CGFloat
    /// Radians clockwise from the top.
    public var angle: CoreFoundation.CGFloat
    /// A position of the offset and angle.
    public init(offset: CoreFoundation.CGFloat = Position.defaultOffset, angle: CoreFoundation.CGFloat = 0) {
      self.offset = offset
      self.angle = angle
    }
    /// The position as the Objective-C structure.
    internal var _value: UIPointerAccessoryPosition { UIPointerAccessoryPosition(offset: offset, angle: angle) }
    /// The position 0 eighths of a turn clockwise from the top.
    public static var top: UIPointerAccessory.Position {
    get { Position(offset: 14, angle: CoreFoundation.CGFloat.pi / 4 * 0) }
  }
    /// The position 1 eighths of a turn clockwise from the top.
    public static var topRight: UIPointerAccessory.Position {
    get { Position(offset: 14, angle: CoreFoundation.CGFloat.pi / 4 * 1) }
  }
    /// The position 2 eighths of a turn clockwise from the top.
    public static var right: UIPointerAccessory.Position {
    get { Position(offset: 14, angle: CoreFoundation.CGFloat.pi / 4 * 2) }
  }
    /// The position 3 eighths of a turn clockwise from the top.
    public static var bottomRight: UIPointerAccessory.Position {
    get { Position(offset: 14, angle: CoreFoundation.CGFloat.pi / 4 * 3) }
  }
    /// The position 4 eighths of a turn clockwise from the top.
    public static var bottom: UIPointerAccessory.Position {
    get { Position(offset: 14, angle: CoreFoundation.CGFloat.pi / 4 * 4) }
  }
    /// The position 5 eighths of a turn clockwise from the top.
    public static var bottomLeft: UIPointerAccessory.Position {
    get { Position(offset: 14, angle: CoreFoundation.CGFloat.pi / 4 * 5) }
  }
    /// The position 6 eighths of a turn clockwise from the top.
    public static var left: UIPointerAccessory.Position {
    get { Position(offset: 14, angle: CoreFoundation.CGFloat.pi / 4 * 6) }
  }
    /// The position 7 eighths of a turn clockwise from the top.
    public static var topLeft: UIPointerAccessory.Position {
    get { Position(offset: 14, angle: CoreFoundation.CGFloat.pi / 4 * 7) }
  }
  }
  /// An accessory of the shape at the position.
  @_Concurrency.MainActor @preconcurrency convenience public init(_ shape: UIKit.UIPointerShape, position: UIPointerAccessory.Position) {
    self.init(_compatTag: 0)
    accessoryShape = shape._bridgeToObjectiveC()
    accessoryPosition = position._value
  }
  /// An arrow at the position.
  @_Concurrency.MainActor @preconcurrency public class func arrow(_ position: UIPointerAccessory.Position) -> Self {
    __arrowAccessory(with: position._value)
  }
  /// The accessory's outline.
  @_Concurrency.MainActor @preconcurrency public var shape: UIKit.UIPointerShape {
    get { UIPointerShape._unconditionallyBridgeFromObjectiveC(__shape) }
  }
}
@available(iOS 13.4, *)
extension UIPointerStyle {
  /// A style that applies the effect, with the pointer in the shape.
  @_Concurrency.MainActor @preconcurrency convenience public init(effect: UIKit.UIPointerEffect, shape: UIKit.UIPointerShape? = nil) {
    self.init(_compatTag: 0)
    let pointerEffect = effect._bridgeToObjectiveC()
    styleRecord.effect = pointerEffect
    styleRecord.pointerEffect = pointerEffect
    styleRecord.pointerShape = shape?._bridgeToObjectiveC()
  }
  /// A style that gives the pointer the shape, held to the axes.
  @_Concurrency.MainActor @preconcurrency convenience public init(shape: UIKit.UIPointerShape, constrainedAxes: UIKit.UIAxis = []) {
    self.init(_compatTag: 0)
    styleRecord.pointerShape = shape._bridgeToObjectiveC()
    styleRecord.constrainedAxes = constrainedAxes
  }
}
@available(iOS 13.4, *)
extension UIPointerRegion {
  /// A region of the rectangle with the identifier.
  @_Concurrency.MainActor @preconcurrency convenience public init(rect: CoreFoundation.CGRect, identifier: Swift.AnyHashable? = nil) {
    self.init(_compatTag: 0)
    regionRecord.rect = rect
    regionRecord.identifier = identifier.map { $0 as AnyObject as! NSObject }
  }
  /// What tells the region apart.
  @_Concurrency.MainActor @preconcurrency public var identifier: Swift.AnyHashable? {
    get { (__identifier as? NSObject).map { $0 as AnyHashable } }
  }
}
@available(iOS 13.4, *)
extension UIButton {
  public typealias PointerStyleProvider = (_ button: UIButton, _ proposedEffect: UIKit.UIPointerEffect, _ proposedShape: UIKit.UIPointerShape) -> UIPointerStyle?
  @_Concurrency.MainActor @preconcurrency public var pointerStyleProvider: UIButton.PointerStyleProvider? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(iOS 13.4, *)
extension UIKit.UIPointerEffect : Swift._ObjectiveCBridgeable {
  /// The Objective-C effect of the case.
  @_semantics("convertToObjectiveC") public func _bridgeToObjectiveC() -> __UIPointerEffect {
    switch self {
    case let .automatic(preview): return __UIPointerEffect._compatEffect(preview: preview)
    case let .highlight(preview): return __UIPointerHighlightEffect._compatEffect(preview: preview)
    case let .lift(preview): return __UIPointerLiftEffect._compatEffect(preview: preview)
    case let .hover(preview, tint, shadow, scaled):
      let effect = __UIPointerHoverEffect._compatEffect(preview: preview)
      effect.preferredTintMode = __UIPointerEffectTintMode(rawValue: tint._rawValue) ?? .overlay
      effect.prefersShadow = shadow
      effect.prefersScaledContent = scaled
      return effect
    }
  }
  /// The case of the Objective-C effect.
  public static func _forceBridgeFromObjectiveC(_ input: __UIPointerEffect, result: inout UIKit.UIPointerEffect?) {
    result = _unconditionallyBridgeFromObjectiveC(input)
  }
  /// The case of the Objective-C effect; always succeeds.
  public static func _conditionallyBridgeFromObjectiveC(_ input: __UIPointerEffect, result: inout UIKit.UIPointerEffect?) -> Swift.Bool {
    result = _unconditionallyBridgeFromObjectiveC(input)
    return true
  }
  /// The case of the Objective-C effect, by its class.
  @_effects(readonly) public static func _unconditionallyBridgeFromObjectiveC(_ internalEffect: __UIPointerEffect?) -> UIKit.UIPointerEffect {
    guard let effect = internalEffect else { preconditionFailure("a pointer effect is required") }
    switch effect {
    case let hover as __UIPointerHoverEffect:
      let tint: TintMode = hover.preferredTintMode == .none ? .none : hover.preferredTintMode == .underlay ? .underlay : .overlay
      return .hover(hover.preview, preferredTintMode: tint, prefersShadow: hover.prefersShadow, prefersScaledContent: hover.prefersScaledContent)
    case is __UIPointerHighlightEffect: return .highlight(effect.preview)
    case is __UIPointerLiftEffect: return .lift(effect.preview)
    default: return .automatic(effect.preview)
    }
  }
  @available(iOS 13.4, *)
  public typealias _ObjectiveCType = __UIPointerEffect
}
@available(iOS 13.4, *)
extension UIKit.UIPointerShape : Swift._ObjectiveCBridgeable {
  /// The Objective-C shape of the case.
  @_semantics("convertToObjectiveC") public func _bridgeToObjectiveC() -> __UIPointerShape {
    switch self {
    case let .path(path): return __UIPointerShape._compatShape(path: path)
    case let .roundedRect(rect, radius):
      return radius == UIPointerShape.defaultCornerRadius ? __UIPointerShape._compatShape(roundedRect: rect) : __UIPointerShape._compatShape(roundedRect: rect, cornerRadius: radius)
    case let .verticalBeam(length): return __UIPointerShape.beam(withPreferredLength: length, axis: .vertical)
    case let .horizontalBeam(length): return __UIPointerShape.beam(withPreferredLength: length, axis: .horizontal)
    }
  }
  /// The case of the Objective-C shape.
  public static func _forceBridgeFromObjectiveC(_ input: __UIPointerShape, result: inout UIKit.UIPointerShape?) {
    result = _unconditionallyBridgeFromObjectiveC(input)
  }
  /// The case of the Objective-C shape; always succeeds.
  public static func _conditionallyBridgeFromObjectiveC(_ input: __UIPointerShape, result: inout UIKit.UIPointerShape?) -> Swift.Bool {
    result = _unconditionallyBridgeFromObjectiveC(input)
    return true
  }
  /// The case of the Objective-C shape, by its kind.
  @_effects(readonly) public static func _unconditionallyBridgeFromObjectiveC(_ _effect: __UIPointerShape?) -> UIKit.UIPointerShape {
    guard let shape = _effect else { preconditionFailure("a pointer shape is required") }
    switch shape._compatKind {
    case 0: return .path(shape._compatPath ?? UIBezierPath())
    case 2: return shape._compatBeamAxis == .horizontal ? .horizontalBeam(length: shape._compatBeamLength) : .verticalBeam(length: shape._compatBeamLength)
    default: return .roundedRect(shape._compatRect, radius: shape._compatCornerRadius)
    }
  }
  @available(iOS 13.4, *)
  public typealias _ObjectiveCType = __UIPointerShape
}
@available(iOS 15.0, *)
extension UIBandSelectionInteraction {
  /// The band; nil when there is none.
  @_Concurrency.MainActor @preconcurrency public var selectionRect: CoreFoundation.CGRect? {
    get { __selectionRect.isNull ? nil : __selectionRect }
  }
}
@available(iOS 15.0, *)
@available(tvOS, unavailable)
extension UIToolTipConfiguration {
  /// The area of the tip; nil for the whole view.
  @_Concurrency.MainActor @preconcurrency public var sourceRect: CoreFoundation.CGRect? {
    get { __sourceRect.isNull ? nil : __sourceRect }
  }
}
@available(iOS 18.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(macCatalyst, unavailable)
extension UITextFormattingViewController {
  public enum ChangeValue {
    case undefined
    case bold(Swift.Bool)
    case italic(Swift.Bool)
    case underline(Swift.Bool)
    case strikethrough(Swift.Bool)
    case font(UIFont)
    case fontSize(Swift.Double)
    case increaseFontSize
    case decreaseFontSize
    case textColor(UIColor)
    case textList(UITextFormattingViewController.TextList?)
    case textAlignment(UITextFormattingViewController.TextAlignment)
    case lineHeightPointSize(Swift.Double)
    case increaseIndentation
    case decreaseIndentation
    case highlight(UITextFormattingViewController.Highlight?)
    case formattingStyle(Swift.String)
  }
}
@available(visionOS, introduced: 2.0, deprecated: 2.0, message: "UIWindowSceneReplacePlacement is deprecated. Use UIWindowScenePushPlacement instead.")
@available(iOS, unavailable)
@available(tvOS, unavailable)
@available(macCatalyst, unavailable)
public struct UIWindowSceneReplacePlacement : UIKit.UIWindowScenePlacement {
  public init(replacing sceneSession: UISceneSession) { fatalError("not implemented") }
  public static func == (a: UIKit.UIWindowSceneReplacePlacement, b: UIKit.UIWindowSceneReplacePlacement) -> Swift.Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
  public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
}
@available(visionOS, introduced: 2.0, deprecated: 2.0, message: "UIWindowSceneReplacePlacement is deprecated. Use UIWindowScenePushPlacement instead.")
@available(iOS, unavailable)
@available(tvOS, unavailable)
@available(macCatalyst, unavailable)
extension UIKit.UIWindowScenePlacement where Self == UIKit.UIWindowSceneReplacePlacement {
  public static func replacing(_ sceneSession: UISceneSession) -> Self { fatalError("not implemented") }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
@_Concurrency.MainActor public protocol UITraitChangeObservable {
  typealias TraitChangeHandler<TraitEnvironment> = (_ traitEnvironment: TraitEnvironment, _ previousTraitCollection: UITraitCollection) -> Swift.Void where TraitEnvironment : UITraitEnvironment
  @discardableResult
  @_Concurrency.MainActor func registerForTraitChanges<TraitEnvironment>(_ traits: [UIKit.UITrait], handler: @escaping Self.TraitChangeHandler<TraitEnvironment>) -> any UITraitChangeRegistration where TraitEnvironment : UITraitEnvironment
  @discardableResult
  @_Concurrency.MainActor func registerForTraitChanges(_ traits: [UIKit.UITrait], target: Any, action: ObjectiveC.Selector) -> any UITraitChangeRegistration
  @discardableResult
  @_Concurrency.MainActor func registerForTraitChanges(_ traits: [UIKit.UITrait], action: ObjectiveC.Selector) -> any UITraitChangeRegistration
  @_Concurrency.MainActor func unregisterForTraitChanges(_ registration: any UITraitChangeRegistration)
}
@available(iOS 13.0, *)
@available(watchOS, unavailable)
extension UICommand {
  @available(iOS 13.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @_disfavoredOverload @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", image: UIImage? = nil, action: ObjectiveC.Selector, propertyList: Any? = nil, alternates: [UICommandAlternate] = [], discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], state: UIMenuElement.State = .off) { fatalError("not implemented") }
  @available(iOS 15.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @_disfavoredOverload @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", subtitle: Swift.String? = nil, image: UIImage? = nil, action: ObjectiveC.Selector, propertyList: Any? = nil, alternates: [UICommandAlternate] = [], discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], state: UIMenuElement.State = .off) { fatalError("not implemented") }
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  @_disfavoredOverload @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", subtitle: Swift.String? = nil, image: UIImage? = nil, selectedImage: UIImage? = nil, action: ObjectiveC.Selector, propertyList: Any? = nil, alternates: [UICommandAlternate] = [], discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], state: UIMenuElement.State = .off) { fatalError("not implemented") }
  @available(iOS 27.0, tvOS 27.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", subtitle: Swift.String? = nil, image: UIImage? = nil, selectedImage: UIImage? = nil, preferredImageVisibility: UIMenuElement.ImageVisibility = .automatic, action: ObjectiveC.Selector, propertyList: Any? = nil, alternates: [UICommandAlternate] = [], discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], state: UIMenuElement.State = .off) { fatalError("not implemented") }
}
@available(iOS 26.0, *)
@available(visionOS, unavailable)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UIBarButtonItem {
  /// A badge a bar button item shows: a count, a short string, or a dot.
  @_Concurrency.MainActor public struct Badge : Swift.Equatable {
    /// What the badge shows.
    enum _Content : Swift.Equatable {
      case count(Swift.Int)
      case string(Swift.String)
      case indicator
    }
    let _content: _Content
    /// The color of the badge's text; nil for the system's.
    @_Concurrency.MainActor public var foregroundColor: UIColor?
    /// The color behind the badge's text; nil for the system's.
    @_Concurrency.MainActor public var backgroundColor: UIColor?
    /// The badge's font; nil for the system's.
    @_Concurrency.MainActor public var font: UIFont?
    init(_content: _Content) {
      self._content = _content
    }
    /// A badge that shows a number.
    @_Concurrency.MainActor public static func count(_ count: Swift.Int) -> UIBarButtonItem.Badge { Badge(_content: .count(count)) }
    /// A badge that shows a string.
    @_Concurrency.MainActor public static func string(_ string: Swift.String) -> UIBarButtonItem.Badge { Badge(_content: .string(string)) }
    /// A badge that shows only a dot.
    @_Concurrency.MainActor public static func indicator() -> UIBarButtonItem.Badge { Badge(_content: .indicator) }
    /// The text the badge shows: a count formatted for the current locale, the
    /// string, or nil for a dot.
    @_Concurrency.MainActor public var stringValue: Swift.String? {
      get {
        switch _content {
        case .count(let count): return count.formatted()
        case .string(let string): return string
        case .indicator: return nil
        }
      }
    }
    /// Badges are equal when they show the same thing in equal colors and fonts.
    nonisolated public static func == (a: UIBarButtonItem.Badge, b: UIBarButtonItem.Badge) -> Swift.Bool {
      a._content == b._content && a.foregroundColor == b.foregroundColor
        && a.backgroundColor == b.backgroundColor && a.font == b.font
    }
  }
  @_Concurrency.MainActor @preconcurrency public var badge: UIBarButtonItem.Badge? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(visionOS 2.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
@available(macCatalyst, unavailable)
public struct UIWindowScenePushPlacement : UIKit.UIWindowScenePlacement {
  public init(target sceneSession: UISceneSession) { fatalError("not implemented") }
  public static func == (a: UIKit.UIWindowScenePushPlacement, b: UIKit.UIWindowScenePushPlacement) -> Swift.Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
  public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
}
@available(visionOS 2.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
@available(macCatalyst, unavailable)
extension UIKit.UIWindowScenePlacement where Self == UIKit.UIWindowScenePushPlacement {
  public static func push(onto sceneSession: UISceneSession) -> Self { fatalError("not implemented") }
}
@available(iOS 27.1, tvOS 27.1, *)
@available(watchOS, unavailable)
extension UITraitCollection {
  public static var systemTraitsAffectingVerticalBarEdge: [UIKit.UITrait] {
    get { fatalError("not implemented") }
  }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UICollectionViewDiffableDataSource {
  @_Concurrency.MainActor @preconcurrency public func apply(_ snapshot: UIKit.NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>, to section: SectionIdentifierType, animatingDifferences: Swift.Bool = true, completion: (() -> Swift.Void)? = nil) { fatalError("not implemented") }
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func apply(_ snapshot: UIKit.NSDiffableDataSourceSectionSnapshot<ItemIdentifierType>, to section: SectionIdentifierType, animatingDifferences: Swift.Bool = true) async { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func snapshot(for section: SectionIdentifierType) -> UIKit.NSDiffableDataSourceSectionSnapshot<ItemIdentifierType> { fatalError("not implemented") }
}
extension UIBarButtonItemGroup {
  @available(iOS 16.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public class func fixedGroup(representativeItem: UIBarButtonItem? = nil, items: [UIBarButtonItem]) -> UIBarButtonItemGroup { fatalError("not implemented") }
  @available(iOS 16.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public class func movableGroup(customizationIdentifier: Swift.String, representativeItem: UIBarButtonItem? = nil, items: [UIBarButtonItem]) -> UIBarButtonItemGroup { fatalError("not implemented") }
  @available(iOS 16.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public class func optionalGroup(customizationIdentifier: Swift.String, isInDefaultCustomization: Swift.Bool = true, representativeItem: UIBarButtonItem? = nil, items: [UIBarButtonItem]) -> UIBarButtonItemGroup { fatalError("not implemented") }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
@preconcurrency public struct NSDiffableDataSourceSectionTransaction<SectionIdentifierType, ItemIdentifierType> : @unchecked Swift.Sendable where SectionIdentifierType : Swift.Hashable, SectionIdentifierType : Swift.Sendable, ItemIdentifierType : Swift.Hashable, ItemIdentifierType : Swift.Sendable {
  public var sectionIdentifier: SectionIdentifierType {
    get { fatalError("not implemented") }
  }
  public var initialSnapshot: UIKit.NSDiffableDataSourceSectionSnapshot<ItemIdentifierType> {
    get { fatalError("not implemented") }
  }
  public var finalSnapshot: UIKit.NSDiffableDataSourceSectionSnapshot<ItemIdentifierType> {
    get { fatalError("not implemented") }
  }
  public var difference: Swift.CollectionDifference<ItemIdentifierType> {
    get { fatalError("not implemented") }
  }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
@preconcurrency public struct NSDiffableDataSourceTransaction<SectionIdentifierType, ItemIdentifierType> : @unchecked Swift.Sendable where SectionIdentifierType : Swift.Hashable, SectionIdentifierType : Swift.Sendable, ItemIdentifierType : Swift.Hashable, ItemIdentifierType : Swift.Sendable {
  public var initialSnapshot: UIKit.NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType> {
    get { fatalError("not implemented") }
  }
  public var finalSnapshot: UIKit.NSDiffableDataSourceSnapshot<SectionIdentifierType, ItemIdentifierType> {
    get { fatalError("not implemented") }
  }
  public var difference: Swift.CollectionDifference<ItemIdentifierType> {
    get { fatalError("not implemented") }
  }
  public var sectionTransactions: [UIKit.NSDiffableDataSourceSectionTransaction<SectionIdentifierType, ItemIdentifierType>] {
    get { fatalError("not implemented") }
  }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UICollectionViewDiffableDataSource {
  public struct ReorderingHandlers {
    public var canReorderItem: ((ItemIdentifierType) -> Swift.Bool)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var willReorder: ((UIKit.NSDiffableDataSourceTransaction<SectionIdentifierType, ItemIdentifierType>) -> Swift.Void)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var didReorder: ((UIKit.NSDiffableDataSourceTransaction<SectionIdentifierType, ItemIdentifierType>) -> Swift.Void)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init() { fatalError("not implemented") }
  }
  @_Concurrency.MainActor @preconcurrency public var reorderingHandlers: UIKit.UICollectionViewDiffableDataSource<SectionIdentifierType, ItemIdentifierType>.ReorderingHandlers {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(*, unavailable)
extension UIKit.UICollectionViewDiffableDataSource.ReorderingHandlers : Swift.Sendable {
}
extension UIViewController {
  @available(iOS 15.0, tvOS 15.0, *)
  @_Concurrency.MainActor @preconcurrency public func setContentScrollView(_ scrollView: UIScrollView?) { fatalError("not implemented") }
}
@available(iOS 17.0, tvOS 17.0, *)
extension UIContentSizeCategory : Swift.Comparable {
}
@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
public struct UICornerConfiguration : Swift.Equatable, Swift.Hashable, Swift.CustomStringConvertible {
  public static func corners(radius: UIKit.UICornerRadius) -> UIKit.UICornerConfiguration { fatalError("not implemented") }
  public static func corners(topLeftRadius: UIKit.UICornerRadius?, topRightRadius: UIKit.UICornerRadius?, bottomLeftRadius: UIKit.UICornerRadius?, bottomRightRadius: UIKit.UICornerRadius?) -> UIKit.UICornerConfiguration { fatalError("not implemented") }
  public static func capsule(maximumRadius: Swift.Double? = nil) -> UIKit.UICornerConfiguration { fatalError("not implemented") }
  public static func uniformCorners(radius: UIKit.UICornerRadius) -> UIKit.UICornerConfiguration { fatalError("not implemented") }
  public static func uniformEdges(topRadius: UIKit.UICornerRadius, bottomRadius: UIKit.UICornerRadius) -> UIKit.UICornerConfiguration { fatalError("not implemented") }
  public static func uniformEdges(leftRadius: UIKit.UICornerRadius, rightRadius: UIKit.UICornerRadius) -> UIKit.UICornerConfiguration { fatalError("not implemented") }
  public static func uniformTopRadius(_ topRadius: UIKit.UICornerRadius, bottomLeftRadius: UIKit.UICornerRadius? = nil, bottomRightRadius: UIKit.UICornerRadius? = nil) -> UIKit.UICornerConfiguration { fatalError("not implemented") }
  public static func uniformBottomRadius(_ bottomRadius: UIKit.UICornerRadius, topLeftRadius: UIKit.UICornerRadius? = nil, topRightRadius: UIKit.UICornerRadius? = nil) -> UIKit.UICornerConfiguration { fatalError("not implemented") }
  public static func uniformLeftRadius(_ leftRadius: UIKit.UICornerRadius, topRightRadius: UIKit.UICornerRadius? = nil, bottomRightRadius: UIKit.UICornerRadius? = nil) -> UIKit.UICornerConfiguration { fatalError("not implemented") }
  public static func uniformRightRadius(_ rightRadius: UIKit.UICornerRadius, topLeftRadius: UIKit.UICornerRadius? = nil, bottomLeftRadius: UIKit.UICornerRadius? = nil) -> UIKit.UICornerConfiguration { fatalError("not implemented") }
  public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
  public var description: Swift.String {
    get { fatalError("not implemented") }
  }
  public static func == (a: UIKit.UICornerConfiguration, b: UIKit.UICornerConfiguration) -> Swift.Bool { fatalError("not implemented") }
  public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
}
@available(iOS 16.0, *)
public struct UITextSearchAggregator<DocumentIdentifier> where DocumentIdentifier : Swift.Hashable {
  public var allFoundRanges: [UITextRange] {
    get { fatalError("not implemented") }
  }
  public func foundRange(_ range: UITextRange, searchString: Swift.String, document: DocumentIdentifier) { fatalError("not implemented") }
  public func invalidateFoundRange(_ range: UITextRange, document: DocumentIdentifier) { fatalError("not implemented") }
  public func invalidate() { fatalError("not implemented") }
  public func finishedSearching() { fatalError("not implemented") }
}
@available(iOS 16.0, *)
public protocol UITextSearching : ObjectiveC.NSObjectProtocol {
  associatedtype DocumentIdentifier : Swift.Hashable = Swift.AnyHashable?
  var selectedTextRange: UITextRange? { get }
  func compare(_ foundRange: UITextRange, toRange: UITextRange, document: Self.DocumentIdentifier?) -> Foundation.ComparisonResult
  func performTextSearch(queryString: Swift.String, options: UITextSearchOptions, resultAggregator: UIKit.UITextSearchAggregator<Self.DocumentIdentifier>)
  func decorate(foundTextRange: UITextRange, document: Self.DocumentIdentifier?, usingStyle: UITextSearchFoundTextStyle)
  func clearAllDecoratedFoundText()
  var supportsTextReplacement: Swift.Bool { get }
  func shouldReplace(foundTextRange: UITextRange, document: Self.DocumentIdentifier?, withText: Swift.String) -> Swift.Bool
  func replace(foundTextRange: UITextRange, document: Self.DocumentIdentifier?, withText: Swift.String)
  func replaceAll(queryString: Swift.String, options: UITextSearchOptions, withText: Swift.String)
  func willHighlight(foundTextRange: UITextRange, document: Self.DocumentIdentifier?)
  func scrollRangeToVisible(_ range: UITextRange, inDocument: Self.DocumentIdentifier?)
  var selectedTextSearchDocument: Self.DocumentIdentifier? { get }
  func compare(document: Self.DocumentIdentifier, toDocument: Self.DocumentIdentifier) -> Foundation.ComparisonResult
}
@available(iOS 16.0, *)
extension UIKit.UITextSearching {
  public var supportsTextReplacement: Swift.Bool {
    get { fatalError("not implemented") }
  }
  public func shouldReplace(foundTextRange: UITextRange, document: Self.DocumentIdentifier?, withText: Swift.String) -> Swift.Bool { fatalError("not implemented") }
  public func replace(foundTextRange: UITextRange, document: Self.DocumentIdentifier?, withText: Swift.String) { fatalError("not implemented") }
  public func replaceAll(queryString: Swift.String, options: UITextSearchOptions, withText: Swift.String) { fatalError("not implemented") }
  public func willHighlight(foundTextRange: UITextRange, document: Self.DocumentIdentifier?) { fatalError("not implemented") }
  public func scrollRangeToVisible(_ range: UITextRange, inDocument: Self.DocumentIdentifier?) { fatalError("not implemented") }
  public var selectedTextSearchDocument: Self.DocumentIdentifier? {
    get { fatalError("not implemented") }
  }
  public func compare(document: Self.DocumentIdentifier, toDocument: Self.DocumentIdentifier) -> Foundation.ComparisonResult { fatalError("not implemented") }
}
@available(iOS 16.0, *)
extension UITextSearchingFindSession {
  @_Concurrency.MainActor @preconcurrency convenience public init<SearchableObject>(searchableObject: SearchableObject) where SearchableObject : UIKit.UITextSearching { fatalError("not implemented") }
}
@available(iOS 16.0, *)
extension UITextView {
  @_Concurrency.MainActor @preconcurrency public func compare(_ foundRange: UITextRange, toRange: UITextRange, document: Swift.AnyHashable??) -> Foundation.ComparisonResult { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func performTextSearch(queryString: Swift.String, options: UITextSearchOptions, resultAggregator: UIKit.UITextSearchAggregator<Swift.AnyHashable?>) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func decorate(foundTextRange: UITextRange, document: Swift.AnyHashable??, usingStyle: UITextSearchFoundTextStyle) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func shouldReplace(foundTextRange: UITextRange, document: Swift.AnyHashable??, withText text: Swift.String) -> Swift.Bool { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func replace(foundTextRange: UITextRange, document: Swift.AnyHashable??, withText text: Swift.String) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func replaceAll(queryString: Swift.String, options: UITextSearchOptions, withText text: Swift.String) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func willHighlight(foundTextRange: UITextRange, document: Swift.AnyHashable??) { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func scrollRangeToVisible(_ range: UITextRange, inDocument: Swift.AnyHashable??) { fatalError("not implemented") }
  @available(iOS 16.0, *)
  public typealias DocumentIdentifier = Swift.AnyHashable?
}
@available(iOS 11.0, tvOS 11.0, visionOS 1.0, *)
@available(watchOS, unavailable)
extension UIFocusEnvironment {
  /// Whether the environment is this one or inside it.
  @_Concurrency.MainActor @preconcurrency public func contains(_ environment: any UIFocusEnvironment) -> Swift.Bool { UIFocusSystem.__environment(self, contains: environment) }
}
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public protocol UIHoverEffect {
  func _resolve(in context: UIKit._UIHoverEffectResolutionContext) -> UIKit._UIResolvedHoverEffect
  func _makeBridgedEffect() -> any __UIHoverEffect
}
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public struct _UIHoverEffectResolutionContext {
}
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public struct _UIResolvedHoverEffect : UIKit.UIHoverEffect {
  internal let _bridged: any __UIHoverEffect
  internal init(_bridged: any __UIHoverEffect) { self._bridged = _bridged }
  /// A resolved effect is already resolved.
  public func _resolve(in context: UIKit._UIHoverEffectResolutionContext) -> UIKit._UIResolvedHoverEffect { self }
  /// The Objective-C effect it stands for.
  public func _makeBridgedEffect() -> any __UIHoverEffect { _bridged }
}

/// Turns Objective-C hover effects back into Swift values.
internal enum _UIHoverEffectBridge {
  @_Concurrency.MainActor static func effect(from object: any __UIHoverEffect) -> any UIKit.UIHoverEffect {
    switch object {
    case is __UIHoverHighlightEffect: return UIHoverHighlightEffect()
    case is __UIHoverLiftEffect: return UIHoverLiftEffect()
    case is __UIHoverAutomaticEffect: return UIHoverAutomaticEffect()
    case let pointer as __UIPointerEffect: return UIPointerEffect._unconditionallyBridgeFromObjectiveC(pointer)
    default: return _UIResolvedHoverEffect(_bridged: object)
    }
  }
}
#if compiler(>=5.3) && $TildeSendable
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public struct UIHoverHighlightEffect : UIKit.UIHoverEffect, ~Swift.Sendable {
  /// The effect.
  public init() {}
  /// The effect as its Objective-C object.
  public func _resolve(in context: UIKit._UIHoverEffectResolutionContext) -> UIKit._UIResolvedHoverEffect { _UIResolvedHoverEffect(_bridged: _makeBridgedEffect()) }
  /// A new Objective-C effect of this kind.
  public func _makeBridgedEffect() -> any __UIHoverEffect { __UIHoverHighlightEffect.effect() }
}
#else
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public struct UIHoverHighlightEffect : UIKit.UIHoverEffect {
  /// The effect.
  public init() {}
  /// The effect as its Objective-C object.
  public func _resolve(in context: UIKit._UIHoverEffectResolutionContext) -> UIKit._UIResolvedHoverEffect { _UIResolvedHoverEffect(_bridged: _makeBridgedEffect()) }
  /// A new Objective-C effect of this kind.
  public func _makeBridgedEffect() -> any __UIHoverEffect { __UIHoverHighlightEffect.effect() }
}
#endif
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UIKit.UIHoverEffect where Self == UIKit.UIHoverHighlightEffect {
  /// The highlight effect.
  public static var highlight: UIKit.UIHoverHighlightEffect {
    get { UIHoverHighlightEffect() }
  }
}
#if compiler(>=5.3) && $TildeSendable
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public struct UIHoverLiftEffect : UIKit.UIHoverEffect, ~Swift.Sendable {
  /// The effect.
  public init() {}
  /// The effect as its Objective-C object.
  public func _resolve(in context: UIKit._UIHoverEffectResolutionContext) -> UIKit._UIResolvedHoverEffect { _UIResolvedHoverEffect(_bridged: _makeBridgedEffect()) }
  /// A new Objective-C effect of this kind.
  public func _makeBridgedEffect() -> any __UIHoverEffect { __UIHoverLiftEffect.effect() }
}
#else
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public struct UIHoverLiftEffect : UIKit.UIHoverEffect {
  /// The effect.
  public init() {}
  /// The effect as its Objective-C object.
  public func _resolve(in context: UIKit._UIHoverEffectResolutionContext) -> UIKit._UIResolvedHoverEffect { _UIResolvedHoverEffect(_bridged: _makeBridgedEffect()) }
  /// A new Objective-C effect of this kind.
  public func _makeBridgedEffect() -> any __UIHoverEffect { __UIHoverLiftEffect.effect() }
}
#endif
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UIKit.UIHoverEffect where Self == UIKit.UIHoverLiftEffect {
  /// The lift effect.
  public static var lift: UIKit.UIHoverLiftEffect {
    get { UIHoverLiftEffect() }
  }
}
#if compiler(>=5.3) && $TildeSendable
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public struct UIHoverAutomaticEffect : UIKit.UIHoverEffect, ~Swift.Sendable {
  /// The effect.
  public init() {}
  /// The effect as its Objective-C object.
  public func _resolve(in context: UIKit._UIHoverEffectResolutionContext) -> UIKit._UIResolvedHoverEffect { _UIResolvedHoverEffect(_bridged: _makeBridgedEffect()) }
  /// A new Objective-C effect of this kind.
  public func _makeBridgedEffect() -> any __UIHoverEffect { __UIHoverAutomaticEffect.effect() }
}
#else
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
public struct UIHoverAutomaticEffect : UIKit.UIHoverEffect {
  /// The effect.
  public init() {}
  /// The effect as its Objective-C object.
  public func _resolve(in context: UIKit._UIHoverEffectResolutionContext) -> UIKit._UIResolvedHoverEffect { _UIResolvedHoverEffect(_bridged: _makeBridgedEffect()) }
  /// A new Objective-C effect of this kind.
  public func _makeBridgedEffect() -> any __UIHoverEffect { __UIHoverAutomaticEffect.effect() }
}
#endif
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UIKit.UIHoverEffect where Self == UIKit.UIHoverAutomaticEffect {
  /// The automatic effect.
  public static var automatic: UIKit.UIHoverAutomaticEffect {
    get { UIHoverAutomaticEffect() }
  }
}
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UIKit.UIPointerEffect : UIKit.UIHoverEffect {
  /// The effect as its Objective-C object.
  public func _resolve(in context: UIKit._UIHoverEffectResolutionContext) -> UIKit._UIResolvedHoverEffect { _UIResolvedHoverEffect(_bridged: _bridgeToObjectiveC()) }
  /// The Objective-C pointer effect.
  public func _makeBridgedEffect() -> any __UIHoverEffect { _bridgeToObjectiveC() }
}
@available(iOS 26.0, *)
@available(watchOS, unavailable)
extension UIMainMenuSystem {
  @_Concurrency.MainActor @preconcurrency public func setBuildConfiguration(_ configuration: UIMainMenuSystem.Configuration, buildHandler: ((any UIMenuBuilder) -> Swift.Void)? = nil) { fatalError("not implemented") }
}
@available(iOS 17.0, macOS 14.0, tvOS 17.0, *)
extension DeveloperToolsSupport.Preview {
  @_Concurrency.MainActor public init(_ name: Swift.String? = nil, traits: DeveloperToolsSupport.PreviewTrait<DeveloperToolsSupport.Preview.ViewTraits>..., body: @escaping @_Concurrency.MainActor () -> UIView) { fatalError("not implemented") }
  @_Concurrency.MainActor public init(_ name: Swift.String? = nil, traits: DeveloperToolsSupport.PreviewTrait<DeveloperToolsSupport.Preview.ViewTraits>..., body: @escaping @_Concurrency.MainActor () -> UIViewController) { fatalError("not implemented") }
}
@available(iOS 26.0, macOS 26.0, tvOS 26.0, *)
extension DeveloperToolsSupport.Preview {
  @_Concurrency.MainActor public init<T>(_ name: Swift.String? = nil, traits: DeveloperToolsSupport.PreviewTrait<DeveloperToolsSupport.Preview.ViewTraits>..., arguments: [T], @DeveloperToolsSupport.PreviewBodyBuilder<UIView> body: @escaping @_Concurrency.MainActor (T) -> UIView) { fatalError("not implemented") }
  @_Concurrency.MainActor public init<T>(_ name: Swift.String? = nil, traits: DeveloperToolsSupport.PreviewTrait<DeveloperToolsSupport.Preview.ViewTraits>..., arguments: [T], @DeveloperToolsSupport.PreviewBodyBuilder<UIViewController> body: @escaping @_Concurrency.MainActor (T) -> UIViewController) { fatalError("not implemented") }
}
@available(iOS 17.0, macOS 14.0, tvOS 17.0, *)
@freestanding(declaration) public macro Preview(_ name: Swift.String? = nil, traits: DeveloperToolsSupport.PreviewTrait<DeveloperToolsSupport.Preview.ViewTraits>..., @DeveloperToolsSupport.PreviewMacroBodyBuilder<UIView> body: @escaping @_Concurrency.MainActor () -> UIView) = #externalMacro(module: "PreviewsMacros", type: "KitViewMacro")
@available(iOS 17.0, macOS 14.0, tvOS 17.0, *)
@freestanding(declaration) public macro Preview(_ name: Swift.String? = nil, traits: DeveloperToolsSupport.PreviewTrait<DeveloperToolsSupport.Preview.ViewTraits>..., @DeveloperToolsSupport.PreviewMacroBodyBuilder<UIViewController> body: @escaping @_Concurrency.MainActor () -> UIViewController) = #externalMacro(module: "PreviewsMacros", type: "KitViewMacro")
@available(iOS 26.0, macOS 26.0, tvOS 26.0, *)
@freestanding(declaration) public macro Preview<T>(_ name: Swift.String? = nil, traits: DeveloperToolsSupport.PreviewTrait<DeveloperToolsSupport.Preview.ViewTraits>..., arguments: [T], @DeveloperToolsSupport.PreviewBodyBuilder<UIView> body: @escaping @_Concurrency.MainActor (T) -> UIView) = #externalMacro(module: "PreviewsMacros", type: "PreviewCommonGroup")
@available(iOS 26.0, macOS 26.0, tvOS 26.0, *)
@freestanding(declaration) public macro Preview<T>(_ name: Swift.String? = nil, traits: DeveloperToolsSupport.PreviewTrait<DeveloperToolsSupport.Preview.ViewTraits>..., arguments: [T], @DeveloperToolsSupport.PreviewBodyBuilder<UIViewController> body: @escaping @_Concurrency.MainActor (T) -> UIViewController) = #externalMacro(module: "PreviewsMacros", type: "PreviewCommonGroup")
@available(swift 5.1)
@available(iOS 15, tvOS 15, *)
@available(watchOS, unavailable)
public protocol UIViewInvalidating {
  func invalidate(view: UIView)
}
@available(swift 5.1)
@available(iOS 15, tvOS 15, *)
@available(watchOS, unavailable)
extension UIView {
  #if compiler(>=5.3) && $TildeSendable
  @available(swift 5.1)
  @available(iOS 15, tvOS 15, *)
  @available(watchOS, unavailable)
  @propertyWrapper public struct Invalidating<Value, InvalidationType> : ~Swift.Sendable where Value : Swift.Equatable, InvalidationType : UIKit.UIViewInvalidating {
    @available(*, unavailable, message: "@UIView.Invalidating can only be used on subclasses of UIView")
    public var wrappedValue: Value {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(wrappedValue: Value, _ invalidation: InvalidationType) { fatalError("not implemented") }
    public init<InvalidationType1, InvalidationType2>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2) where InvalidationType == UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating { fatalError("not implemented") }
    public init<InvalidationType1, InvalidationType2, InvalidationType3>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, InvalidationType3>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating { fatalError("not implemented") }
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating { fatalError("not implemented") }
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, InvalidationType5>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating { fatalError("not implemented") }
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, UIView.Invalidations.Tuple<InvalidationType5, InvalidationType6>>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating, InvalidationType6 : UIKit.UIViewInvalidating { fatalError("not implemented") }
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6, InvalidationType7>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6, _ invalidation7: InvalidationType7) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType5, InvalidationType6>, InvalidationType7>>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating, InvalidationType6 : UIKit.UIViewInvalidating, InvalidationType7 : UIKit.UIViewInvalidating { fatalError("not implemented") }
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6, InvalidationType7, InvalidationType8>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6, _ invalidation7: InvalidationType7, _ invalidation8: InvalidationType8) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType5, InvalidationType6>, UIView.Invalidations.Tuple<InvalidationType7, InvalidationType8>>>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating, InvalidationType6 : UIKit.UIViewInvalidating, InvalidationType7 : UIKit.UIViewInvalidating, InvalidationType8 : UIKit.UIViewInvalidating { fatalError("not implemented") }
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6, InvalidationType7, InvalidationType8, InvalidationType9>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6, _ invalidation7: InvalidationType7, _ invalidation8: InvalidationType8, _ invalidation9: InvalidationType9) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType5, InvalidationType6>, UIView.Invalidations.Tuple<InvalidationType7, InvalidationType8>>>, InvalidationType9>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating, InvalidationType6 : UIKit.UIViewInvalidating, InvalidationType7 : UIKit.UIViewInvalidating, InvalidationType8 : UIKit.UIViewInvalidating, InvalidationType9 : UIKit.UIViewInvalidating { fatalError("not implemented") }
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6, InvalidationType7, InvalidationType8, InvalidationType9, InvalidationType10>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6, _ invalidation7: InvalidationType7, _ invalidation8: InvalidationType8, _ invalidation9: InvalidationType9, _ invalidation10: InvalidationType10) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType5, InvalidationType6>, UIView.Invalidations.Tuple<InvalidationType7, InvalidationType8>>>, UIView.Invalidations.Tuple<InvalidationType9, InvalidationType10>>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating, InvalidationType6 : UIKit.UIViewInvalidating, InvalidationType7 : UIKit.UIViewInvalidating, InvalidationType8 : UIKit.UIViewInvalidating, InvalidationType9 : UIKit.UIViewInvalidating, InvalidationType10 : UIKit.UIViewInvalidating { fatalError("not implemented") }
    public static subscript<EnclosingSelf>(_enclosingInstance observed: EnclosingSelf, wrapped wrappedKeyPath: Swift.ReferenceWritableKeyPath<EnclosingSelf, Value>, storage storageKeyPath: Swift.ReferenceWritableKeyPath<EnclosingSelf, UIView.Invalidating<Value, InvalidationType>>) -> Value where EnclosingSelf : UIView {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  }
  #else
  @available(swift 5.1)
  @available(iOS 15, tvOS 15, *)
  @available(watchOS, unavailable)
  @propertyWrapper public struct Invalidating<Value, InvalidationType> where Value : Swift.Equatable, InvalidationType : UIKit.UIViewInvalidating {
    @available(*, unavailable, message: "@UIView.Invalidating can only be used on subclasses of UIView")
    public var wrappedValue: Value {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init(wrappedValue: Value, _ invalidation: InvalidationType) { fatalError("not implemented") }
    public init<InvalidationType1, InvalidationType2>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2) where InvalidationType == UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating { fatalError("not implemented") }
    public init<InvalidationType1, InvalidationType2, InvalidationType3>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, InvalidationType3>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating { fatalError("not implemented") }
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating { fatalError("not implemented") }
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, InvalidationType5>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating { fatalError("not implemented") }
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, UIView.Invalidations.Tuple<InvalidationType5, InvalidationType6>>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating, InvalidationType6 : UIKit.UIViewInvalidating { fatalError("not implemented") }
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6, InvalidationType7>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6, _ invalidation7: InvalidationType7) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType5, InvalidationType6>, InvalidationType7>>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating, InvalidationType6 : UIKit.UIViewInvalidating, InvalidationType7 : UIKit.UIViewInvalidating { fatalError("not implemented") }
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6, InvalidationType7, InvalidationType8>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6, _ invalidation7: InvalidationType7, _ invalidation8: InvalidationType8) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType5, InvalidationType6>, UIView.Invalidations.Tuple<InvalidationType7, InvalidationType8>>>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating, InvalidationType6 : UIKit.UIViewInvalidating, InvalidationType7 : UIKit.UIViewInvalidating, InvalidationType8 : UIKit.UIViewInvalidating { fatalError("not implemented") }
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6, InvalidationType7, InvalidationType8, InvalidationType9>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6, _ invalidation7: InvalidationType7, _ invalidation8: InvalidationType8, _ invalidation9: InvalidationType9) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType5, InvalidationType6>, UIView.Invalidations.Tuple<InvalidationType7, InvalidationType8>>>, InvalidationType9>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating, InvalidationType6 : UIKit.UIViewInvalidating, InvalidationType7 : UIKit.UIViewInvalidating, InvalidationType8 : UIKit.UIViewInvalidating, InvalidationType9 : UIKit.UIViewInvalidating { fatalError("not implemented") }
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6, InvalidationType7, InvalidationType8, InvalidationType9, InvalidationType10>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6, _ invalidation7: InvalidationType7, _ invalidation8: InvalidationType8, _ invalidation9: InvalidationType9, _ invalidation10: InvalidationType10) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType5, InvalidationType6>, UIView.Invalidations.Tuple<InvalidationType7, InvalidationType8>>>, UIView.Invalidations.Tuple<InvalidationType9, InvalidationType10>>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating, InvalidationType6 : UIKit.UIViewInvalidating, InvalidationType7 : UIKit.UIViewInvalidating, InvalidationType8 : UIKit.UIViewInvalidating, InvalidationType9 : UIKit.UIViewInvalidating, InvalidationType10 : UIKit.UIViewInvalidating { fatalError("not implemented") }
    public static subscript<EnclosingSelf>(_enclosingInstance observed: EnclosingSelf, wrapped wrappedKeyPath: Swift.ReferenceWritableKeyPath<EnclosingSelf, Value>, storage storageKeyPath: Swift.ReferenceWritableKeyPath<EnclosingSelf, UIView.Invalidating<Value, InvalidationType>>) -> Value where EnclosingSelf : UIView {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  }
  #endif
}
@available(swift 5.1)
@available(iOS 15, tvOS 15, *)
@available(watchOS, unavailable)
extension UIKit.UIViewInvalidating where Self == UIView.Invalidations.Display {
  @_alwaysEmitIntoClient public static var display: UIView.Invalidations.Display {
    get { fatalError("not implemented") }
  }
}
@available(swift 5.1)
@available(iOS 15, tvOS 15, *)
@available(watchOS, unavailable)
extension UIKit.UIViewInvalidating where Self == UIView.Invalidations.Layout {
  @_alwaysEmitIntoClient public static var layout: UIView.Invalidations.Layout {
    get { fatalError("not implemented") }
  }
}
@available(swift 5.1)
@available(iOS 15, tvOS 15, *)
@available(watchOS, unavailable)
extension UIKit.UIViewInvalidating where Self == UIView.Invalidations.Constraints {
  @_alwaysEmitIntoClient public static var constraints: UIView.Invalidations.Constraints {
    get { fatalError("not implemented") }
  }
}
@available(swift 5.1)
@available(iOS 15, tvOS 15, *)
@available(watchOS, unavailable)
extension UIKit.UIViewInvalidating where Self == UIView.Invalidations.IntrinsicContentSize {
  @_alwaysEmitIntoClient public static var intrinsicContentSize: UIView.Invalidations.IntrinsicContentSize {
    get { fatalError("not implemented") }
  }
}
@available(swift 5.1)
@available(iOS 15, tvOS 15, *)
@available(watchOS, unavailable)
extension UIKit.UIViewInvalidating where Self == UIView.Invalidations.Configuration {
  @_alwaysEmitIntoClient public static var configuration: UIView.Invalidations.Configuration {
    get { fatalError("not implemented") }
  }
}
@available(swift 5.1)
@available(iOS 26.0, tvOS 26.0, *)
@available(watchOS, unavailable)
extension UIKit.UIViewInvalidating where Self == UIView.Invalidations.Properties {
  @_alwaysEmitIntoClient public static var properties: UIView.Invalidations.Properties {
    get { fatalError("not implemented") }
  }
}
@available(swift 5.1)
@available(iOS 15, tvOS 15, *)
@available(watchOS, unavailable)
extension UIView {
  #if compiler(>=5.3) && $TildeSendable
  @available(swift 5.1)
  @available(iOS 15, tvOS 15, *)
  @available(watchOS, unavailable)
  public enum Invalidations : ~Swift.Sendable {
    public struct Display : UIKit.UIViewInvalidating, ~Swift.Sendable {
      public init() { fatalError("not implemented") }
      public func invalidate(view: UIView) { fatalError("not implemented") }
    }
    public struct Layout : UIKit.UIViewInvalidating, ~Swift.Sendable {
      public init() { fatalError("not implemented") }
      public func invalidate(view: UIView) { fatalError("not implemented") }
    }
    public struct Constraints : UIKit.UIViewInvalidating, ~Swift.Sendable {
      public init() { fatalError("not implemented") }
      public func invalidate(view: UIView) { fatalError("not implemented") }
    }
    public struct IntrinsicContentSize : UIKit.UIViewInvalidating, ~Swift.Sendable {
      public init() { fatalError("not implemented") }
      public func invalidate(view: UIView) { fatalError("not implemented") }
    }
    public struct Configuration : UIKit.UIViewInvalidating, ~Swift.Sendable {
      public init() { fatalError("not implemented") }
      public func invalidate(view: UIView) { fatalError("not implemented") }
    }
    @available(swift 5.1)
    @available(iOS 26.0, tvOS 26.0, *)
    @available(watchOS, unavailable)
    public struct Properties : UIKit.UIViewInvalidating, ~Swift.Sendable {
      public init() { fatalError("not implemented") }
      public func invalidate(view: UIView) { fatalError("not implemented") }
    }
    public struct Tuple<Invalidation1, Invalidation2> : UIKit.UIViewInvalidating, ~Swift.Sendable where Invalidation1 : UIKit.UIViewInvalidating, Invalidation2 : UIKit.UIViewInvalidating {
      public init(_ invalidation1: Invalidation1, _ invalidation2: Invalidation2) { fatalError("not implemented") }
      public func invalidate(view: UIView) { fatalError("not implemented") }
    }
  }
  #else
  @available(swift 5.1)
  @available(iOS 15, tvOS 15, *)
  @available(watchOS, unavailable)
  public enum Invalidations {
    public struct Display : UIKit.UIViewInvalidating {
      public init() { fatalError("not implemented") }
      public func invalidate(view: UIView) { fatalError("not implemented") }
    }
    public struct Layout : UIKit.UIViewInvalidating {
      public init() { fatalError("not implemented") }
      public func invalidate(view: UIView) { fatalError("not implemented") }
    }
    public struct Constraints : UIKit.UIViewInvalidating {
      public init() { fatalError("not implemented") }
      public func invalidate(view: UIView) { fatalError("not implemented") }
    }
    public struct IntrinsicContentSize : UIKit.UIViewInvalidating {
      public init() { fatalError("not implemented") }
      public func invalidate(view: UIView) { fatalError("not implemented") }
    }
    public struct Configuration : UIKit.UIViewInvalidating {
      public init() { fatalError("not implemented") }
      public func invalidate(view: UIView) { fatalError("not implemented") }
    }
    @available(swift 5.1)
    @available(iOS 26.0, tvOS 26.0, *)
    @available(watchOS, unavailable)
    public struct Properties : UIKit.UIViewInvalidating {
      public init() { fatalError("not implemented") }
      public func invalidate(view: UIView) { fatalError("not implemented") }
    }
    public struct Tuple<Invalidation1, Invalidation2> : UIKit.UIViewInvalidating where Invalidation1 : UIKit.UIViewInvalidating, Invalidation2 : UIKit.UIViewInvalidating {
      public init(_ invalidation1: Invalidation1, _ invalidation2: Invalidation2) { fatalError("not implemented") }
      public func invalidate(view: UIView) { fatalError("not implemented") }
    }
  }
  #endif
}
@available(iOS 18.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(macCatalyst, unavailable)
extension UITextFormattingViewController {
  @_Concurrency.MainActor @preconcurrency public var formattingDescriptor: UITextFormattingViewController.FormattingDescriptor? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(iOS 18.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(macCatalyst, unavailable)
extension UITextFormattingViewController {
  public struct FormattingDescriptor {
    public var fonts: [UIFont] {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var textColors: [UIColor] {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var lineHeight: Swift.Double? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var underlinePresent: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var strikethroughPresent: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var textAlignments: Swift.Set<UITextFormattingViewController.TextAlignment> {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var textLists: Swift.Set<UITextFormattingViewController.TextList> {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var highlights: Swift.Set<UITextFormattingViewController.Highlight> {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var formattingStyleKey: Swift.String? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public init() { fatalError("not implemented") }
    public init(string: Foundation.NSAttributedString, range: Foundation.NSRange) { fatalError("not implemented") }
    public init(attributes: [Foundation.NSAttributedString.Key : Any]) { fatalError("not implemented") }
    public init(string: some AttributedStringProtocol) { fatalError("not implemented") }
    public init(attributes: Foundation.AttributeContainer) { fatalError("not implemented") }
  }
}
@available(iOS 18.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(macCatalyst, unavailable)
extension UITextFormattingViewController.TextAlignment {
  public init(nsTextAlignment: NSTextAlignment) { fatalError("not implemented") }
  public var nsTextAlignment: NSTextAlignment {
    get { fatalError("not implemented") }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIViewController {
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var contentUnavailableConfiguration: (any UIKit.UIContentConfiguration)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  @objc(_bridgedContentUnavailableConfigurationState) @_Concurrency.MainActor @preconcurrency dynamic open var contentUnavailableConfigurationState: UIKit.UIContentUnavailableConfigurationState {
    @objc get { fatalError("not implemented") }
  }
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  @objc(_bridgedUpdateContentUnavailableConfigurationUsingState:) @_Concurrency.MainActor @preconcurrency dynamic open func updateContentUnavailableConfiguration(using state: UIKit.UIContentUnavailableConfigurationState) { fatalError("not implemented") }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIContentUnavailableView : UIKit.UIContentView {
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor public func supports(_ configuration: any UIKit.UIContentConfiguration) -> Swift.Bool { fatalError("not implemented") }
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor public var configuration: any UIKit.UIContentConfiguration {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency convenience public init(configuration: UIKit.UIContentUnavailableConfiguration) { fatalError("not implemented") }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public struct UIContentUnavailableConfiguration : UIKit.UIContentConfiguration, Swift.Hashable {
  public struct ImageProperties : Swift.Hashable {
    public var preferredSymbolConfiguration: UIImage.SymbolConfiguration? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var tintColor: UIColor? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var cornerRadius: CoreFoundation.CGFloat {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var maximumSize: CoreFoundation.CGSize {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var accessibilityIgnoresInvertColors: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public static func == (a: UIKit.UIContentUnavailableConfiguration.ImageProperties, b: UIKit.UIContentUnavailableConfiguration.ImageProperties) -> Swift.Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
    public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
  }
  public struct TextProperties : Swift.Hashable {
    public var font: UIFont {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var color: UIColor {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var lineBreakMode: NSLineBreakMode {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var numberOfLines: Swift.Int {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var adjustsFontSizeToFitWidth: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var minimumScaleFactor: CoreFoundation.CGFloat {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var allowsDefaultTighteningForTruncation: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public static func == (a: UIKit.UIContentUnavailableConfiguration.TextProperties, b: UIKit.UIContentUnavailableConfiguration.TextProperties) -> Swift.Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
    public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
  }
  public struct ButtonProperties : Swift.Hashable {
    public var primaryAction: UIAction? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var menu: UIMenu? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var isEnabled: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public var role: UIButton.Role {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public static func == (a: UIKit.UIContentUnavailableConfiguration.ButtonProperties, b: UIKit.UIContentUnavailableConfiguration.ButtonProperties) -> Swift.Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
    public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
  }
  public enum Alignment : Swift.Hashable {
    case natural
    case center
    public static func == (a: UIKit.UIContentUnavailableConfiguration.Alignment, b: UIKit.UIContentUnavailableConfiguration.Alignment) -> Swift.Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
    public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
  }
  public static func empty() -> UIKit.UIContentUnavailableConfiguration { fatalError("not implemented") }
  public static func loading() -> UIKit.UIContentUnavailableConfiguration { fatalError("not implemented") }
  public static func search() -> UIKit.UIContentUnavailableConfiguration { fatalError("not implemented") }
  @_Concurrency.MainActor public func makeContentView() -> any UIView & UIKit.UIContentView { fatalError("not implemented") }
  public func updated(for state: any UIKit.UIConfigurationState) -> UIKit.UIContentUnavailableConfiguration { fatalError("not implemented") }
  public var image: UIImage? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var imageProperties: UIKit.UIContentUnavailableConfiguration.ImageProperties {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var text: Swift.String? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var attributedText: Foundation.NSAttributedString? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var textProperties: UIKit.UIContentUnavailableConfiguration.TextProperties {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var secondaryText: Swift.String? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var secondaryAttributedText: Foundation.NSAttributedString? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var secondaryTextProperties: UIKit.UIContentUnavailableConfiguration.TextProperties {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var button: UIButton.Configuration {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var buttonProperties: UIKit.UIContentUnavailableConfiguration.ButtonProperties {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var secondaryButton: UIButton.Configuration {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var secondaryButtonProperties: UIKit.UIContentUnavailableConfiguration.ButtonProperties {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var alignment: UIKit.UIContentUnavailableConfiguration.Alignment {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var axesPreservingSuperviewLayoutMargins: UIKit.UIAxis {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var directionalLayoutMargins: NSDirectionalEdgeInsets {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var imageToTextPadding: CoreFoundation.CGFloat {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var textToSecondaryTextPadding: CoreFoundation.CGFloat {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var textToButtonPadding: CoreFoundation.CGFloat {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var buttonToSecondaryButtonPadding: CoreFoundation.CGFloat {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var background: UIKit.UIBackgroundConfiguration {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public static func == (a: UIKit.UIContentUnavailableConfiguration, b: UIKit.UIContentUnavailableConfiguration) -> Swift.Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
  public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIContentUnavailableConfiguration.ImageProperties : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  public var description: Swift.String {
    get { fatalError("not implemented") }
  }
  public var debugDescription: Swift.String {
    get { fatalError("not implemented") }
  }
  public var customMirror: Swift.Mirror {
    get { fatalError("not implemented") }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIContentUnavailableConfiguration.TextProperties : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  public var description: Swift.String {
    get { fatalError("not implemented") }
  }
  public var debugDescription: Swift.String {
    get { fatalError("not implemented") }
  }
  public var customMirror: Swift.Mirror {
    get { fatalError("not implemented") }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIContentUnavailableConfiguration.ButtonProperties : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  public var description: Swift.String {
    get { fatalError("not implemented") }
  }
  public var debugDescription: Swift.String {
    get { fatalError("not implemented") }
  }
  public var customMirror: Swift.Mirror {
    get { fatalError("not implemented") }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIContentUnavailableConfiguration : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  public var description: Swift.String {
    get { fatalError("not implemented") }
  }
  public var debugDescription: Swift.String {
    get { fatalError("not implemented") }
  }
  public var customMirror: Swift.Mirror {
    get { fatalError("not implemented") }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
public struct UIContentUnavailableConfigurationState : UIKit.UIConfigurationState, Swift.Hashable {
  public var traitCollection: UITraitCollection {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var searchText: Swift.String? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public subscript(key: UIConfigurationStateCustomKey) -> Swift.AnyHashable? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public init(traitCollection: UITraitCollection) { fatalError("not implemented") }
  public static func == (lhs: UIKit.UIContentUnavailableConfigurationState, rhs: UIKit.UIContentUnavailableConfigurationState) -> Swift.Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
  public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIContentUnavailableConfigurationState : Swift._ObjectiveCBridgeable {
  @_semantics("convertToObjectiveC") public func _bridgeToObjectiveC() -> __UIContentUnavailableConfigurationState { fatalError("not implemented") }
  public static func _forceBridgeFromObjectiveC(_ input: __UIContentUnavailableConfigurationState, result: inout UIKit.UIContentUnavailableConfigurationState?) { fatalError("not implemented") }
  public static func _conditionallyBridgeFromObjectiveC(_ input: __UIContentUnavailableConfigurationState, result: inout UIKit.UIContentUnavailableConfigurationState?) -> Swift.Bool { fatalError("not implemented") }
  @_effects(readonly) public static func _unconditionallyBridgeFromObjectiveC(_ _state: __UIContentUnavailableConfigurationState?) -> UIKit.UIContentUnavailableConfigurationState { fatalError("not implemented") }
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  public typealias _ObjectiveCType = __UIContentUnavailableConfigurationState
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIContentUnavailableConfigurationState : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  public var description: Swift.String {
    get { fatalError("not implemented") }
  }
  public var debugDescription: Swift.String {
    get { fatalError("not implemented") }
  }
  public var customMirror: Swift.Mirror {
    get { fatalError("not implemented") }
  }
}
@available(iOS 13.0, *)
@available(watchOS, unavailable)
extension UIKeyCommand {
  @available(iOS 13.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  @_disfavoredOverload @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", image: UIImage? = nil, action: ObjectiveC.Selector, input: Swift.String, modifierFlags: UIKeyModifierFlags = [], propertyList: Any? = nil, alternates: [UICommandAlternate] = [], discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], state: UIMenuElement.State = .off) { fatalError("not implemented") }
  @available(iOS 27.0, tvOS 27.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", subtitle: Swift.String? = nil, image: UIImage? = nil, selectedImage: UIImage? = nil, preferredImageVisibility: UIMenuElement.ImageVisibility = .automatic, action: ObjectiveC.Selector, input: Swift.String, modifierFlags: UIKeyModifierFlags = [], propertyList: Any? = nil, alternates: [UICommandAlternate] = [], discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], state: UIMenuElement.State = .off) { fatalError("not implemented") }
}
@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UIScene {
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var destructionConditions: Swift.Set<UIScene.DestructionCondition> {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(iOS 13.0, *)
@available(watchOS, unavailable)
extension UIAction {
  @available(iOS 13.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_disfavoredOverload @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", image: UIImage? = nil, identifier: UIAction.Identifier? = nil, discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], state: UIMenuElement.State = .off, handler: @escaping UIActionHandler) { fatalError("not implemented") }
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  @_disfavoredOverload @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", subtitle: Swift.String? = nil, image: UIImage? = nil, identifier: UIAction.Identifier? = nil, discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], state: UIMenuElement.State = .off, handler: @escaping UIActionHandler) { fatalError("not implemented") }
  @available(iOS 17.0, tvOS 17.0, *)
  @available(watchOS, unavailable)
  @_disfavoredOverload @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", subtitle: Swift.String? = nil, image: UIImage? = nil, selectedImage: UIImage? = nil, identifier: UIAction.Identifier? = nil, discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], state: UIMenuElement.State = .off, handler: @escaping UIActionHandler) { fatalError("not implemented") }
  @available(iOS 27.0, tvOS 27.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String = "", subtitle: Swift.String? = nil, image: UIImage? = nil, selectedImage: UIImage? = nil, preferredImageVisibility: UIMenuElement.ImageVisibility = .automatic, identifier: UIAction.Identifier? = nil, discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], state: UIMenuElement.State = .off, handler: @escaping UIActionHandler) { fatalError("not implemented") }
}
@available(iOS 18.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(macCatalyst, unavailable)
extension UITextFormattingViewController.Component {
  public static func component(_ componentKey: UITextFormattingViewController.ComponentKey, _ preferredSize: UITextFormattingViewController.ComponentSize) -> UITextFormattingViewController.Component { fatalError("not implemented") }
}
@available(iOS 18.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(macCatalyst, unavailable)
extension UITextFormattingViewController.ComponentGroup {
  public static func group(_ components: [UITextFormattingViewController.Component]) -> UITextFormattingViewController.ComponentGroup { fatalError("not implemented") }
}
@available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
@available(watchOS, unavailable)
extension UIView {
  @available(iOS 17.0, macOS 14.0, tvOS 17.0, visionOS 1.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public class func animate(springDuration duration: Foundation.TimeInterval = 0.5, bounce: CoreFoundation.CGFloat = 0.0, initialSpringVelocity: CoreFoundation.CGFloat = 0.0, delay: Foundation.TimeInterval = 0.0, options: UIView.AnimationOptions = [], animations: () -> Swift.Void, completion: ((Swift.Bool) -> Swift.Void)? = nil) { fatalError("not implemented") }
}
@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UIView {
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  public struct LayoutRegion : Swift.Hashable, Swift.Equatable {
    @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    @available(watchOS, unavailable)
    public enum AdaptivityAxis : Swift.Equatable {
      case horizontal
      case vertical
      public static func == (a: UIView.LayoutRegion.AdaptivityAxis, b: UIView.LayoutRegion.AdaptivityAxis) -> Swift.Bool { fatalError("not implemented") }
      public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
      public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
    }
    @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    @available(watchOS, unavailable)
    public static func safeArea(cornerAdaptation: UIView.LayoutRegion.AdaptivityAxis? = nil) -> UIView.LayoutRegion { fatalError("not implemented") }
    @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    @available(watchOS, unavailable)
    public static func margins(cornerAdaptation: UIView.LayoutRegion.AdaptivityAxis? = nil) -> UIView.LayoutRegion { fatalError("not implemented") }
    @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    @available(watchOS, unavailable)
    public static func readableContent(cornerAdaptation: UIView.LayoutRegion.AdaptivityAxis? = nil) -> UIView.LayoutRegion { fatalError("not implemented") }
    @available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
    @available(watchOS, unavailable)
    public static func bar(onEdge edge: UIKit.UIRectEdge, extent: CoreFoundation.CGFloat) -> UIView.LayoutRegion { fatalError("not implemented") }
    @available(iOS 27.1, tvOS 27.1, visionOS 27.1, *)
    @available(watchOS, unavailable)
    public static func bar(onEdge edge: NSDirectionalRectEdge, extent: CoreFoundation.CGFloat) -> UIView.LayoutRegion { fatalError("not implemented") }
    @available(iOS 27.2, tvOS 27.2, visionOS 27.2, *)
    @available(watchOS, unavailable)
    public static func bar(onEdge edge: UIKit.UIRectEdge) -> UIView.LayoutRegion { fatalError("not implemented") }
    @available(iOS 27.2, tvOS 27.2, visionOS 27.2, *)
    @available(watchOS, unavailable)
    public static func bar(onEdge edge: NSDirectionalRectEdge) -> UIView.LayoutRegion { fatalError("not implemented") }
    public static func == (a: UIView.LayoutRegion, b: UIView.LayoutRegion) -> Swift.Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
    public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
  }
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func layoutGuide(for region: UIView.LayoutRegion) -> UILayoutGuide { fatalError("not implemented") }
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func edgeInsets(for region: UIView.LayoutRegion) -> UIEdgeInsets { fatalError("not implemented") }
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func directionalEdgeInsets(for region: UIView.LayoutRegion) -> NSDirectionalEdgeInsets { fatalError("not implemented") }
  @available(iOS, unavailable)
  @available(tvOS, unavailable)
  @available(visionOS, unavailable)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func _rect(for region: UIView.LayoutRegion) -> CoreFoundation.CGRect { fatalError("not implemented") }
}
@available(iOS, unavailable)
@available(tvOS, unavailable)
@available(visionOS, unavailable)
@available(watchOS, unavailable)
extension UIView {
  @available(iOS, unavailable)
  @available(tvOS, unavailable)
  @available(visionOS, unavailable)
  @available(watchOS, unavailable)
  @available(iOS, deprecated: 27.0, message: "Use reservedRegions(kind:) with .division instead")
  @available(tvOS, deprecated: 27.0, message: "Use reservedRegions(kind:) with .division instead")
  @available(visionOS, deprecated: 27.0, message: "Use reservedRegions(kind:) with .division instead")
  @available(watchOS, deprecated: 27.0, message: "Use reservedRegions(kind:) with .division instead")
  @_Concurrency.MainActor @preconcurrency public var _boundaryLayoutRegions: [UIView.LayoutRegion] {
    get { fatalError("not implemented") }
  }
}
@available(iOS 27.0, tvOS 27.0, visionOS 27.0, *)
@available(watchOS, unavailable)
extension UIWindowScene {
  @_Concurrency.MainActor @preconcurrency public func displayLink(action: @escaping @Sendable (QuartzCore.CADisplayLink) -> Swift.Void) -> QuartzCore.CADisplayLink? { fatalError("not implemented") }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
public struct UICollectionLayoutListConfiguration {
  public enum Appearance {
    case plain
    case grouped
    @available(tvOS, unavailable)
    case insetGrouped
    @available(tvOS, unavailable)
    case sidebar
    @available(tvOS, unavailable)
    case sidebarPlain
    public static func == (a: UIKit.UICollectionLayoutListConfiguration.Appearance, b: UIKit.UICollectionLayoutListConfiguration.Appearance) -> Swift.Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
    public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
  }
  public enum HeaderMode {
    case none, supplementary, firstItemInSection
    public static func == (a: UIKit.UICollectionLayoutListConfiguration.HeaderMode, b: UIKit.UICollectionLayoutListConfiguration.HeaderMode) -> Swift.Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
    public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
  }
  public enum FooterMode {
    case none, supplementary
    public static func == (a: UIKit.UICollectionLayoutListConfiguration.FooterMode, b: UIKit.UICollectionLayoutListConfiguration.FooterMode) -> Swift.Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
    public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
  }
  @available(tvOS, unavailable)
  public typealias SwipeActionsConfigurationProvider = (_ indexPath: Foundation.IndexPath) -> UISwipeActionsConfiguration?
  @available(iOS 14.5, *)
  @available(watchOS, unavailable)
  @available(tvOS, unavailable)
  public typealias ItemSeparatorHandler = (_ itemIndexPath: Foundation.IndexPath, _ sectionSeparatorConfiguration: UIKit.UIListSeparatorConfiguration) -> UIKit.UIListSeparatorConfiguration
  public init(appearance: UIKit.UICollectionLayoutListConfiguration.Appearance) { fatalError("not implemented") }
  public var appearance: UIKit.UICollectionLayoutListConfiguration.Appearance {
    get { fatalError("not implemented") }
  }
  @available(tvOS, unavailable)
  public var showsSeparators: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(iOS 14.5, *)
  @available(watchOS, unavailable)
  @available(tvOS, unavailable)
  public var separatorConfiguration: UIKit.UIListSeparatorConfiguration {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(iOS 14.5, *)
  @available(watchOS, unavailable)
  @available(tvOS, unavailable)
  public var itemSeparatorHandler: UIKit.UICollectionLayoutListConfiguration.ItemSeparatorHandler? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var backgroundColor: UIColor? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(tvOS, unavailable)
  public var leadingSwipeActionsConfigurationProvider: UIKit.UICollectionLayoutListConfiguration.SwipeActionsConfigurationProvider? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(tvOS, unavailable)
  public var trailingSwipeActionsConfigurationProvider: UIKit.UICollectionLayoutListConfiguration.SwipeActionsConfigurationProvider? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var headerMode: UIKit.UICollectionLayoutListConfiguration.HeaderMode {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  public var footerMode: UIKit.UICollectionLayoutListConfiguration.FooterMode {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  public var headerTopPadding: CoreFoundation.CGFloat? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(iOS 18.0, tvOS 18.0, visionOS 2.0, *)
@available(watchOS, unavailable)
extension UIKit.UICollectionLayoutListConfiguration {
  public struct ContentHuggingElements : Swift.OptionSet {
    public var rawValue: Swift.Int { fatalError("not implemented") }
    public init(rawValue: Swift.Int) { fatalError("not implemented") }
    public static var supplementaryHeader: UIKit.UICollectionLayoutListConfiguration.ContentHuggingElements { fatalError("not implemented") }
    @available(iOS 18.0, tvOS 18.0, visionOS 2.0, *)
    @available(watchOS, unavailable)
    public typealias ArrayLiteralElement = UIKit.UICollectionLayoutListConfiguration.ContentHuggingElements
    @available(iOS 18.0, tvOS 18.0, visionOS 2.0, *)
    @available(watchOS, unavailable)
    public typealias Element = UIKit.UICollectionLayoutListConfiguration.ContentHuggingElements
    @available(iOS 18.0, tvOS 18.0, visionOS 2.0, *)
    @available(watchOS, unavailable)
    public typealias RawValue = Swift.Int
  }
  public var contentHuggingElements: UIKit.UICollectionLayoutListConfiguration.ContentHuggingElements {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UICollectionViewCompositionalLayout {
  @_Concurrency.MainActor @preconcurrency public static func list(using configuration: UIKit.UICollectionLayoutListConfiguration) -> UICollectionViewCompositionalLayout { fatalError("not implemented") }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension NSCollectionLayoutSection {
  @_Concurrency.MainActor @preconcurrency public static func list(using configuration: UIKit.UICollectionLayoutListConfiguration, layoutEnvironment: any NSCollectionLayoutEnvironment) -> NSCollectionLayoutSection { fatalError("not implemented") }
}
@available(iOS 15.0, tvOS 15.0, *)
@available(watchOS, unavailable)
extension UIFocusSystem {
  /// The focus system of the environment's window scene.
  @_Concurrency.MainActor @preconcurrency public class func focusSystem(for environment: any UIFocusEnvironment) -> UIFocusSystem? { __focusSystem(for: environment) }
}
@available(watchOS, unavailable)
extension NSCollectionLayoutGroup {
  @available(iOS, introduced: 16.0, deprecated: 16.0, renamed: "horizontal(layoutSize:repeatingSubitem:count:)")
  @_Concurrency.MainActor @preconcurrency public class func horizontalGroup(with size: NSCollectionLayoutSize, repeatingSubitem subitem: NSCollectionLayoutItem, count: Swift.Int) -> NSCollectionLayoutGroup { fatalError("not implemented") }
  @available(iOS, introduced: 16.0, deprecated: 16.0, renamed: "vertical(layoutSize:repeatingSubitem:count:)")
  @_Concurrency.MainActor @preconcurrency public class func verticalGroup(with size: NSCollectionLayoutSize, repeatingSubitem subitem: NSCollectionLayoutItem, count: Swift.Int) -> NSCollectionLayoutGroup { fatalError("not implemented") }
}
@available(swift, deprecated: 4.2, message: "Use the overload of UIApplicationMain where the type of the second parameter is UnsafeMutablePointer<UnsafeMutablePointer<Int8>?>, which is the same as the type of CommandLine.unsafeArgv.")
@available(watchOS, deprecated: 2.0, message: "Use the overload of UIApplicationMain where the type of the second parameter is UnsafeMutablePointer<UnsafeMutablePointer<Int8>?>, which is the same as the type of CommandLine.unsafeArgv.")
@available(watchOS, unavailable)
public func UIApplicationMain(_ argc: Swift.Int32, _ argv: Swift.UnsafeMutablePointer<Swift.UnsafeMutablePointer<Swift.Int8>>!, _ principalClassName: Swift.String?, _ delegateClassName: Swift.String?) -> Swift.Int32 { fatalError("not implemented") }
@available(iOS 2.0, *)
@available(watchOS, unavailable)
extension UIApplicationDelegate {
  @available(iOS 2.0, *)
  @available(watchOS, unavailable)
  @_alwaysEmitIntoClient @_Concurrency.MainActor @preconcurrency public static func main() { fatalError("not implemented") }
}
@available(iOS 16.0, *)
@available(watchOS, unavailable)
extension UIApplication {
  @available(iOS 16.0, *)
  @available(watchOS, unavailable)
  nonisolated public static var openNotificationSettingsURLString: Swift.String { fatalError("not implemented") }
}
@available(iOS 18.2, *)
@available(visionOS, unavailable)
@available(macCatalyst, unavailable)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UIApplication {
  @available(iOS 18.2, *)
  @available(visionOS, unavailable)
  @available(macCatalyst, unavailable)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  nonisolated public func isDefault(_ category: UIApplication.Category) throws -> Swift.Bool { fatalError("not implemented") }
}
@available(iOS 18.0, *)
extension UIViewController.Transition {
  @available(iOS 18.0, *)
  public static func zoom(options: UIViewController.Transition.ZoomOptions? = nil, sourceViewProvider: @escaping (_ context: UIViewController.Transition.ZoomSourceViewProviderContext) -> UIView?) -> Self { fatalError("not implemented") }
  @available(iOS 26.0, *)
  public static func zoom(options: UIViewController.Transition.ZoomOptions? = nil, sourceBarButtonItemProvider: @escaping (_ context: UIViewController.Transition.ZoomSourceViewProviderContext) -> UIBarButtonItem?) -> Self { fatalError("not implemented") }
  @available(iOS 18.0, *)
  public static var coverVertical: Self {
    get { fatalError("not implemented") }
  }
  @available(iOS 18.0, *)
  public static var flipHorizontal: Self {
    get { fatalError("not implemented") }
  }
  @available(iOS 18.0, *)
  public static var crossDissolve: Self {
    get { fatalError("not implemented") }
  }
  @available(iOS 18.0, *)
  public static var partialCurl: Self {
    get { fatalError("not implemented") }
  }
}
@available(iOS 18.0, *)
extension UIViewController.Transition.ZoomOptions {
  @available(iOS 18.0, *)
  public var alignmentRectProvider: ((_ context: UIViewController.Transition.ZoomOptions.AlignmentRectContext) -> CoreFoundation.CGRect?)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UITraitCollection {
  /// The language text is set in; nil when none is given.
  public var typesettingLanguage: Foundation.Locale.Language? {
    get { __typesettingLanguage.isEmpty ? nil : Foundation.Locale.Language(identifier: __typesettingLanguage) }
  }
  /// A collection with only the typesetting language given.
  convenience public init(typesettingLanguage: Foundation.Locale.Language?) {
    self.init(traitsFrom: [UITraitCollection.__traitCollection(typesettingLanguage: UITraitTypesettingLanguage._customRawValue(for: typesettingLanguage) ?? "")])
  }
}
@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UITraitCollection {
  /// Whether natural text alignment follows the base writing direction.
  public var resolvesNaturalAlignmentWithBaseWritingDirection: Swift.Bool {
    get { __resolvesNaturalAlignmentWithBaseWritingDirection }
  }
  /// A collection with only this trait given.
  convenience public init(resolvesNaturalAlignmentWithBaseWritingDirection: Swift.Bool) {
    self.init(traitsFrom: [UITraitCollection.__traitCollection(resolvesNaturalAlignmentWithBaseWritingDirection: resolvesNaturalAlignmentWithBaseWritingDirection)])
  }
}
@available(iOS 27.0, tvOS 27.0, visionOS 27.0, *)
@available(watchOS, unavailable)
extension UITraitCollection {
  /// Whether the system asks apps to use fewer resources.
  public var systemPrefersReducedResourceUsage: Swift.Bool {
    get { __systemPrefersReducedResourceUsage }
  }
  /// A collection with only this trait given.
  convenience public init(systemPrefersReducedResourceUsage: Swift.Bool) {
    self.init(traitsFrom: [UITraitCollection.__traitCollection(systemPrefersReducedResourceUsage: systemPrefersReducedResourceUsage)])
  }
}
@available(iOS 18.0, visionOS 2.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UITabBarController.Sidebar {
  @available(iOS 18.0, visionOS 2.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  public enum ScrollTarget {
    case header
    case footer
    case tab(UITab)
  }
  @_Concurrency.MainActor @preconcurrency public var headerContentConfiguration: (any UIKit.UIContentConfiguration)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @_Concurrency.MainActor @preconcurrency public var footerContentConfiguration: (any UIKit.UIContentConfiguration)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @_Concurrency.MainActor @preconcurrency public func scroll(to target: UITabBarController.Sidebar.ScrollTarget, animated: Swift.Bool) { fatalError("not implemented") }
}
@available(iOS 18.0, visionOS 2.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UITabSidebarItem {
  @available(iOS 18.0, visionOS 2.0, *)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  public enum Content {
    case tab(UITab)
    case action(UIAction)
  }
  @_Concurrency.MainActor @preconcurrency public var content: UITabSidebarItem.Content {
    get { fatalError("not implemented") }
  }
  @_Concurrency.MainActor @preconcurrency public var configurationState: UIKit.UICellConfigurationState {
    get { fatalError("not implemented") }
  }
  @_Concurrency.MainActor @preconcurrency public var contentConfiguration: any UIKit.UIContentConfiguration {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @_Concurrency.MainActor @preconcurrency public var backgroundConfiguration: UIKit.UIBackgroundConfiguration {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @_Concurrency.MainActor @preconcurrency public var accessories: [UIKit.UICellAccessory] {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @_Concurrency.MainActor @preconcurrency public func defaultContentConfiguration() -> UIKit.UIListContentConfiguration { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency public func defaultBackgroundConfiguration() -> UIKit.UIBackgroundConfiguration { fatalError("not implemented") }
}
@available(iOS 18.0, visionOS 2.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UITabSidebarItem.Request {
  @_Concurrency.MainActor @preconcurrency public var content: UITabSidebarItem.Content {
    get { fatalError("not implemented") }
  }
}
@available(iOS 17.0, *)
@available(tvOS, unavailable)
extension UIPopoverPresentationControllerSourceItem {
  public func frame(in referenceView: UIView) -> CoreFoundation.CGRect? { fatalError("not implemented") }
}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeScopes {
  public var uiKit: Foundation.AttributeScopes.UIKitAttributes.Type {
    get { fatalError("not implemented") }
  }
  #if compiler(>=5.3) && $TildeSendable
  public struct UIKitAttributes : Foundation.AttributeScope, ~Swift.Sendable {
    public var font: Foundation.AttributeScopes.UIKitAttributes.FontAttribute { fatalError("not implemented") }
    public var paragraphStyle: Foundation.AttributeScopes.UIKitAttributes.ParagraphStyleAttribute { fatalError("not implemented") }
    public var foregroundColor: Foundation.AttributeScopes.UIKitAttributes.ForegroundColorAttribute { fatalError("not implemented") }
    public var backgroundColor: Foundation.AttributeScopes.UIKitAttributes.BackgroundColorAttribute { fatalError("not implemented") }
    public var ligature: Foundation.AttributeScopes.UIKitAttributes.LigatureAttribute { fatalError("not implemented") }
    public var kern: Foundation.AttributeScopes.UIKitAttributes.KernAttribute { fatalError("not implemented") }
    public var tracking: Foundation.AttributeScopes.UIKitAttributes.TrackingAttribute { fatalError("not implemented") }
    public var strikethroughStyle: Foundation.AttributeScopes.UIKitAttributes.StrikethroughStyleAttribute { fatalError("not implemented") }
    public var underlineStyle: Foundation.AttributeScopes.UIKitAttributes.UnderlineStyleAttribute { fatalError("not implemented") }
    public var strokeColor: Foundation.AttributeScopes.UIKitAttributes.StrokeColorAttribute { fatalError("not implemented") }
    public var strokeWidth: Foundation.AttributeScopes.UIKitAttributes.StrokeWidthAttribute { fatalError("not implemented") }
    public var shadow: Foundation.AttributeScopes.UIKitAttributes.ShadowAttribute { fatalError("not implemented") }
    public var textEffect: Foundation.AttributeScopes.UIKitAttributes.TextEffectAttribute { fatalError("not implemented") }
    public var baselineOffset: Foundation.AttributeScopes.UIKitAttributes.BaselineOffsetAttribute { fatalError("not implemented") }
    public var underlineColor: Foundation.AttributeScopes.UIKitAttributes.UnderlineColorAttribute { fatalError("not implemented") }
    public var strikethroughColor: Foundation.AttributeScopes.UIKitAttributes.StrikethroughColorAttribute { fatalError("not implemented") }
    @available(watchOS, unavailable)
    public var attachment: Foundation.AttributeScopes.UIKitAttributes.AttachmentAttribute { fatalError("not implemented") }
    @available(iOS, introduced: 15.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
    public var obliqueness: Foundation.AttributeScopes.UIKitAttributes.ObliquenessAttribute { fatalError("not implemented") }
    @available(iOS, introduced: 15.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
    public var expansion: Foundation.AttributeScopes.UIKitAttributes.ExpansionAttribute { fatalError("not implemented") }
    @available(iOS 17.0, *)
    @available(tvOS, unavailable)
    public var textItemTag: Foundation.AttributeScopes.UIKitAttributes.TextItemTagAttribute { fatalError("not implemented") }
    @available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
    public var adaptiveImageGlyph: Foundation.AttributeScopes.UIKitAttributes.AdaptiveImageGlyphAttribute { fatalError("not implemented") }
    public var accessibility: Foundation.AttributeScopes.AccessibilityAttributes { fatalError("not implemented") }
    public var foundation: Foundation.AttributeScopes.FoundationAttributes { fatalError("not implemented") }
    @available(macOS 12, iOS 15, tvOS 15, watchOS 8, *)
    public typealias DecodingConfiguration = Foundation.AttributeScopeCodableConfiguration
    @available(macOS 12, iOS 15, tvOS 15, watchOS 8, *)
    public typealias EncodingConfiguration = Foundation.AttributeScopeCodableConfiguration
  }
  #else
  public struct UIKitAttributes : Foundation.AttributeScope {
    public var font: Foundation.AttributeScopes.UIKitAttributes.FontAttribute { fatalError("not implemented") }
    public var paragraphStyle: Foundation.AttributeScopes.UIKitAttributes.ParagraphStyleAttribute { fatalError("not implemented") }
    public var foregroundColor: Foundation.AttributeScopes.UIKitAttributes.ForegroundColorAttribute { fatalError("not implemented") }
    public var backgroundColor: Foundation.AttributeScopes.UIKitAttributes.BackgroundColorAttribute { fatalError("not implemented") }
    public var ligature: Foundation.AttributeScopes.UIKitAttributes.LigatureAttribute { fatalError("not implemented") }
    public var kern: Foundation.AttributeScopes.UIKitAttributes.KernAttribute { fatalError("not implemented") }
    public var tracking: Foundation.AttributeScopes.UIKitAttributes.TrackingAttribute { fatalError("not implemented") }
    public var strikethroughStyle: Foundation.AttributeScopes.UIKitAttributes.StrikethroughStyleAttribute { fatalError("not implemented") }
    public var underlineStyle: Foundation.AttributeScopes.UIKitAttributes.UnderlineStyleAttribute { fatalError("not implemented") }
    public var strokeColor: Foundation.AttributeScopes.UIKitAttributes.StrokeColorAttribute { fatalError("not implemented") }
    public var strokeWidth: Foundation.AttributeScopes.UIKitAttributes.StrokeWidthAttribute { fatalError("not implemented") }
    public var shadow: Foundation.AttributeScopes.UIKitAttributes.ShadowAttribute { fatalError("not implemented") }
    public var textEffect: Foundation.AttributeScopes.UIKitAttributes.TextEffectAttribute { fatalError("not implemented") }
    public var baselineOffset: Foundation.AttributeScopes.UIKitAttributes.BaselineOffsetAttribute { fatalError("not implemented") }
    public var underlineColor: Foundation.AttributeScopes.UIKitAttributes.UnderlineColorAttribute { fatalError("not implemented") }
    public var strikethroughColor: Foundation.AttributeScopes.UIKitAttributes.StrikethroughColorAttribute { fatalError("not implemented") }
    @available(watchOS, unavailable)
    public var attachment: Foundation.AttributeScopes.UIKitAttributes.AttachmentAttribute { fatalError("not implemented") }
    @available(iOS, introduced: 15.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
    public var obliqueness: Foundation.AttributeScopes.UIKitAttributes.ObliquenessAttribute { fatalError("not implemented") }
    @available(iOS, introduced: 15.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
    public var expansion: Foundation.AttributeScopes.UIKitAttributes.ExpansionAttribute { fatalError("not implemented") }
    @available(iOS 17.0, *)
    @available(tvOS, unavailable)
    public var textItemTag: Foundation.AttributeScopes.UIKitAttributes.TextItemTagAttribute { fatalError("not implemented") }
    @available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
    public var adaptiveImageGlyph: Foundation.AttributeScopes.UIKitAttributes.AdaptiveImageGlyphAttribute { fatalError("not implemented") }
    public var accessibility: Foundation.AttributeScopes.AccessibilityAttributes { fatalError("not implemented") }
    public var foundation: Foundation.AttributeScopes.FoundationAttributes { fatalError("not implemented") }
    @available(macOS 12, iOS 15, tvOS 15, watchOS 8, *)
    public typealias DecodingConfiguration = Foundation.AttributeScopeCodableConfiguration
    @available(macOS 12, iOS 15, tvOS 15, watchOS 8, *)
    public typealias EncodingConfiguration = Foundation.AttributeScopeCodableConfiguration
  }
  #endif
}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeDynamicLookup {
  @_disfavoredOverload public subscript<T>(dynamicMember keyPath: Swift.KeyPath<Foundation.AttributeScopes.UIKitAttributes, T>) -> T where T : Foundation.AttributedStringKey {
    get { fatalError("not implemented") }
  }
}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension NSUnderlineStyle : Swift.Hashable {
}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeScopes.UIKitAttributes {
  @frozen public enum FontAttribute : Foundation.CodableAttributedStringKey {
    public typealias Value = UIFont
    public static var name: Swift.String { fatalError("not implemented") }
  }
  @frozen public enum ParagraphStyleAttribute : Foundation.CodableAttributedStringKey {
    public typealias Value = NSParagraphStyle
    public static var name: Swift.String { fatalError("not implemented") }
  }
  @frozen public enum ForegroundColorAttribute : Foundation.CodableAttributedStringKey {
    public typealias Value = UIColor
    public static var name: Swift.String { fatalError("not implemented") }
  }
  @frozen public enum BackgroundColorAttribute : Foundation.CodableAttributedStringKey {
    public typealias Value = UIColor
    public static var name: Swift.String { fatalError("not implemented") }
  }
  @frozen public enum LigatureAttribute : Foundation.CodableAttributedStringKey {
    public typealias Value = Swift.Int
    public static var name: Swift.String { fatalError("not implemented") }
  }
  @frozen public enum KernAttribute : Foundation.CodableAttributedStringKey {
    public typealias Value = CoreFoundation.CGFloat
    public static var name: Swift.String { fatalError("not implemented") }
  }
  @frozen public enum TrackingAttribute : Foundation.CodableAttributedStringKey {
    public typealias Value = CoreFoundation.CGFloat
    public static var name: Swift.String { fatalError("not implemented") }
  }
  @frozen public enum StrikethroughStyleAttribute : Foundation.CodableAttributedStringKey, Foundation.ObjectiveCConvertibleAttributedStringKey {
    public typealias Value = NSUnderlineStyle
    public typealias ObjectiveCValue = Foundation.NSNumber
    public static var name: Swift.String { fatalError("not implemented") }
    public static func encode(_ value: NSUnderlineStyle, to encoder: any Swift.Encoder) throws { fatalError("not implemented") }
    public static func decode(from decoder: any Swift.Decoder) throws -> NSUnderlineStyle { fatalError("not implemented") }
  }
  @frozen public enum UnderlineStyleAttribute : Foundation.CodableAttributedStringKey, Foundation.ObjectiveCConvertibleAttributedStringKey {
    public typealias Value = NSUnderlineStyle
    public typealias ObjectiveCValue = Foundation.NSNumber
    public static var name: Swift.String { fatalError("not implemented") }
    public static func encode(_ value: NSUnderlineStyle, to encoder: any Swift.Encoder) throws { fatalError("not implemented") }
    public static func decode(from decoder: any Swift.Decoder) throws -> NSUnderlineStyle { fatalError("not implemented") }
  }
  @frozen public enum StrokeColorAttribute : Foundation.CodableAttributedStringKey {
    public typealias Value = UIColor
    public static var name: Swift.String { fatalError("not implemented") }
  }
  @frozen public enum StrokeWidthAttribute : Foundation.CodableAttributedStringKey {
    public typealias Value = CoreFoundation.CGFloat
    public static var name: Swift.String { fatalError("not implemented") }
  }
  @frozen public enum ShadowAttribute : Foundation.CodableAttributedStringKey {
    public typealias Value = NSShadow
    public static var name: Swift.String { fatalError("not implemented") }
  }
  @frozen public enum TextEffectAttribute : Foundation.CodableAttributedStringKey {
    public typealias Value = Foundation.NSAttributedString.TextEffectStyle
    public static var name: Swift.String { fatalError("not implemented") }
    public static func encode(_ value: Foundation.NSAttributedString.TextEffectStyle, to encoder: any Swift.Encoder) throws { fatalError("not implemented") }
    public static func decode(from decoder: any Swift.Decoder) throws -> Foundation.NSAttributedString.TextEffectStyle { fatalError("not implemented") }
  }
  @available(watchOS, unavailable)
  @frozen public enum AttachmentAttribute : Foundation.CodableAttributedStringKey {
    public typealias Value = NSTextAttachment
    public static var name: Swift.String { fatalError("not implemented") }
  }
  @frozen public enum BaselineOffsetAttribute : Foundation.CodableAttributedStringKey {
    public typealias Value = CoreFoundation.CGFloat
    public static var name: Swift.String { fatalError("not implemented") }
  }
  @frozen public enum UnderlineColorAttribute : Foundation.CodableAttributedStringKey {
    public typealias Value = UIColor
    public static var name: Swift.String { fatalError("not implemented") }
  }
  @frozen public enum StrikethroughColorAttribute : Foundation.CodableAttributedStringKey {
    public typealias Value = UIColor
    public static var name: Swift.String { fatalError("not implemented") }
  }
  @available(iOS, introduced: 15.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
  @frozen public enum ObliquenessAttribute : Foundation.CodableAttributedStringKey {
    public typealias Value = CoreFoundation.CGFloat
    public static var name: Swift.String { fatalError("not implemented") }
  }
  @available(iOS, introduced: 15.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
  @frozen public enum ExpansionAttribute : Foundation.CodableAttributedStringKey {
    public typealias Value = CoreFoundation.CGFloat
    public static var name: Swift.String { fatalError("not implemented") }
  }
  @available(iOS 17.0, *)
  @available(tvOS, unavailable)
  @frozen public enum TextItemTagAttribute : Foundation.CodableAttributedStringKey {
    public typealias Value = Swift.String
    public static var name: Swift.String { fatalError("not implemented") }
  }
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.FontAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.ParagraphStyleAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.ForegroundColorAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.BackgroundColorAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.LigatureAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.KernAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.TrackingAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.StrikethroughStyleAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.UnderlineStyleAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.StrokeColorAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.StrokeWidthAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.ShadowAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.TextEffectAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.AttachmentAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.BaselineOffsetAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.UnderlineColorAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.StrikethroughColorAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.ObliquenessAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.ExpansionAttribute : Swift.Sendable {
}
@available(*, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.TextItemTagAttribute : Swift.Sendable {
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
extension Foundation.AttributedString.AdaptiveImageGlyph {
  public init(_ nsAdaptiveImageGlyph: NSAdaptiveImageGlyph) { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
extension NSAdaptiveImageGlyph {
  convenience public init(_ adaptiveImageGlypth: Foundation.AttributedString.AdaptiveImageGlyph) { fatalError("not implemented") }
}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
extension Foundation.AttributeScopes.UIKitAttributes {
  @frozen public enum AdaptiveImageGlyphAttribute : Foundation.CodableAttributedStringKey, Foundation.ObjectiveCConvertibleAttributedStringKey, Swift.Sendable {
    public typealias Value = Foundation.AttributedString.AdaptiveImageGlyph
    public typealias ObjectiveCValue = NSAdaptiveImageGlyph
    public static var name: Swift.String { fatalError("not implemented") }
    public static var inheritedByAddedText: Swift.Bool {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
    public static var runBoundaries: Foundation.AttributedString.AttributeRunBoundaries? {
    get { fatalError("not implemented") }
  }
    public static func objectiveCValue(for value: Foundation.AttributedString.AdaptiveImageGlyph) throws -> NSAdaptiveImageGlyph { fatalError("not implemented") }
    public static func value(for object: NSAdaptiveImageGlyph) throws -> Foundation.AttributedString.AdaptiveImageGlyph { fatalError("not implemented") }
    public static func encode(_ value: Foundation.AttributedString.AdaptiveImageGlyph, to encoder: any Swift.Encoder) throws { fatalError("not implemented") }
    public static func decode(from decoder: any Swift.Decoder) throws -> Foundation.AttributedString.AdaptiveImageGlyph { fatalError("not implemented") }
  }
}
@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UITextView {
  @_Concurrency.MainActor @preconcurrency public var selectedRanges: [Foundation.NSRange] {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
public struct UIWindowSceneStandardPlacement : UIKit.UIWindowScenePlacement {
  public init() { fatalError("not implemented") }
  public static func == (a: UIKit.UIWindowSceneStandardPlacement, b: UIKit.UIWindowSceneStandardPlacement) -> Swift.Bool { fatalError("not implemented") }
  public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
  public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
extension UIKit.UIWindowScenePlacement where Self == UIKit.UIWindowSceneStandardPlacement {
  public static func standard() -> Self { fatalError("not implemented") }
}
@available(iOS 17.0, visionOS 1.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UIHoverStyle {
  /// The effect, as a Swift value.
  @_Concurrency.MainActor @preconcurrency public var effect: any UIKit.UIHoverEffect {
    get { _UIHoverEffectBridge.effect(from: __effect) }
    set { __effect = newValue._makeBridgedEffect() }
  }
  /// The shape the effect is drawn in.
  @_Concurrency.MainActor @preconcurrency public var shape: UIKit.UIShape? {
    get { __shape.map { UIShape(_object: $0) } }
    set { __shape = newValue?._object }
  }
  /// A style of the effect and shape.
  @_Concurrency.MainActor @preconcurrency convenience public init(effect: some UIHoverEffect, shape: UIKit.UIShape? = nil) {
    self.init(_compatTag: 0)
    styleRecord.fill(effect: effect._makeBridgedEffect(), shape: shape?._object)
  }
  /// A style of the automatic effect and the shape.
  @_Concurrency.MainActor @preconcurrency convenience public init(shape: UIKit.UIShape? = nil) {
    self.init(_compatTag: 0)
    styleRecord.fill(effect: __UIHoverAutomaticEffect.effect(), shape: shape?._object)
  }
}
@available(*, unavailable)
extension UIHoverStyle : Swift.Sendable {
}
@available(iOS 17.0, tvOS 17.0, *)
public protocol UIWindowScenePlacement : Swift.Hashable {
}
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
extension UIArrangementViewController {
  @available(anyAppleOS 27.1, *)
  @available(watchOS, unavailable)
  public struct ViewPlacement : Swift.Equatable, Swift.Hashable, Swift.Sendable {
    public static var primary: UIArrangementViewController.ViewPlacement {
    get { fatalError("not implemented") }
  }
    public static var secondary: UIArrangementViewController.ViewPlacement {
    get { fatalError("not implemented") }
  }
    public static func == (a: UIArrangementViewController.ViewPlacement, b: UIArrangementViewController.ViewPlacement) -> Swift.Bool { fatalError("not implemented") }
    public func hash(into hasher: inout Swift.Hasher) { fatalError("not implemented") }
    public var hashValue: Swift.Int {
    get { fatalError("not implemented") }
  }
  }
  @available(anyAppleOS 27.1, *)
  @available(watchOS, unavailable)
  public protocol Arrangement {
    associatedtype ViewProperties
    var defaultViewProperties: Self.ViewProperties { get }
    mutating func setViewProperties(_ properties: Self.ViewProperties, for placement: UIArrangementViewController.ViewPlacement)
  }
  #if compiler(>=5.3) && $TildeSendable
  @available(anyAppleOS 27.1, *)
  @available(watchOS, unavailable)
  public struct ViewState : ~Swift.Sendable {
    public var zIndex: Swift.Int {
    get { fatalError("not implemented") }
  }
    public var splitAxis: UIKit.UIAxis {
    get { fatalError("not implemented") }
  }
    public var isHidden: Swift.Bool {
    get { fatalError("not implemented") }
  }
  }
  #else
  @available(anyAppleOS 27.1, *)
  @available(watchOS, unavailable)
  public struct ViewState {
    public var zIndex: Swift.Int {
    get { fatalError("not implemented") }
  }
    public var splitAxis: UIKit.UIAxis {
    get { fatalError("not implemented") }
  }
    public var isHidden: Swift.Bool {
    get { fatalError("not implemented") }
  }
  }
  #endif
  @_Concurrency.MainActor @preconcurrency final public func updateArrangement<A>(_ arrangement: A, animated: Swift.Bool = false) where A : UIArrangementViewController.Arrangement { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency final public func state(for placement: UIArrangementViewController.ViewPlacement) -> UIArrangementViewController.ViewState? { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency final public func viewController(for placement: UIArrangementViewController.ViewPlacement) -> UIViewController? { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency final public func placement(for viewController: UIViewController) -> UIArrangementViewController.ViewPlacement? { fatalError("not implemented") }
  @_Concurrency.MainActor @preconcurrency final public func setViewController(_ viewController: UIViewController?, for placement: UIArrangementViewController.ViewPlacement, animated: Swift.Bool = false) { fatalError("not implemented") }
}
@available(iOS 16.0, *)
extension UIPasteControl.Configuration {
  @_Concurrency.MainActor @preconcurrency public var cornerStyle: UIButton.Configuration.CornerStyle {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
/// Whether the orientation is landscape.
@available(swift, obsoleted: 4.2, renamed: "getter:UIDeviceOrientation.isLandscape(self:)")
public func UIDeviceOrientationIsLandscape(_ orientation: UIDeviceOrientation) -> Swift.Bool { orientation == .landscapeLeft || orientation == .landscapeRight }
/// Whether the orientation is portrait.
@available(swift, obsoleted: 4.2, renamed: "getter:UIDeviceOrientation.isPortrait(self:)")
public func UIDeviceOrientationIsPortrait(_ orientation: UIDeviceOrientation) -> Swift.Bool { orientation == .portrait || orientation == .portraitUpsideDown }
/// Whether the orientation is also an interface orientation.
@available(swift, obsoleted: 4.2, renamed: "getter:UIDeviceOrientation.isValidInterfaceOrientation(self:)")
public func UIDeviceOrientationIsValidInterfaceOrientation(_ orientation: UIDeviceOrientation) -> Swift.Bool { (1...4).contains(orientation.rawValue) }
/// Whether the orientation is portrait.
@available(swift, obsoleted: 4.2, renamed: "getter:UIInterfaceOrientation.isPortrait(self:)")
public func UIInterfaceOrientationIsPortrait(_ orientation: UIInterfaceOrientation) -> Swift.Bool { orientation == .portrait || orientation == .portraitUpsideDown }
/// Whether the orientation is landscape.
@available(swift, obsoleted: 4.2, renamed: "getter:UIInterfaceOrientation.isLandscape(self:)")
public func UIInterfaceOrientationIsLandscape(_ orientation: UIInterfaceOrientation) -> Swift.Bool { orientation == .landscapeLeft || orientation == .landscapeRight }
@available(iOS, introduced: 2.0, deprecated: 8.3, message: "UIActionSheet is deprecated. Use UIAlertController with a preferredStyle of UIAlertControllerStyleActionSheet instead")
@available(visionOS, unavailable)
extension UIActionSheet {
  @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String?, delegate: (any UIActionSheetDelegate)?, cancelButtonTitle: Swift.String?, destructiveButtonTitle: Swift.String?, otherButtonTitles firstButtonTitle: Swift.String, _ moreButtonTitles: Swift.String...) { fatalError("not implemented") }
}
@available(iOS, introduced: 2.0, deprecated: 9.0, message: "UIAlertView is deprecated. Use UIAlertController with a preferredStyle of UIAlertControllerStyleAlert instead")
@available(visionOS, unavailable)
extension UIAlertView {
  @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String, message: Swift.String, delegate: (any UIAlertViewDelegate)?, cancelButtonTitle: Swift.String?, otherButtonTitles firstButtonTitle: Swift.String, _ moreButtonTitles: Swift.String...) { fatalError("not implemented") }
}
@available(iOS 7.0, *)
extension UIView : Swift.__DefaultCustomPlaygroundQuickLookable {
  @available(*, deprecated, message: "UIView._defaultCustomPlaygroundQuickLook will be removed in a future Swift version")
  @_Concurrency.MainActor @preconcurrency public var _defaultCustomPlaygroundQuickLook: Swift.PlaygroundQuickLook {
    get { fatalError("not implemented") }
  }
}
@available(iOS 7.0, *)
extension UIColor : Swift._ExpressibleByColorLiteral {
  @nonobjc required convenience public init(_colorLiteralRed red: Swift.Float, green: Swift.Float, blue: Swift.Float, alpha: Swift.Float) { fatalError("not implemented") }
}
public typealias _ColorLiteralType = UIColor
@available(iOS 17.0, tvOS 17.0, *)
extension UIColor {
  convenience public init(resource: DeveloperToolsSupport.ColorResource) { fatalError("not implemented") }
}
@available(iOS 2.0, *)
extension UIImage : Swift._ExpressibleByImageLiteral {
  required convenience public init(imageLiteralResourceName name: Swift.String) { fatalError("not implemented") }
}
public typealias _ImageLiteralType = UIImage
@available(iOS 17.0, tvOS 17.0, *)
extension UIImage {
  convenience public init(resource: DeveloperToolsSupport.ImageResource) { fatalError("not implemented") }
}
extension UIFont.TextStyle {
  @available(iOS 11.0, watchOS 4.0, tvOS 11.0, *)
  public var metrics: UIFontMetrics {
    get { fatalError("not implemented") }
  }
}
@available(iOS 11.0, *)
extension UIDragDropSession {
  @available(iOS 11.0, *)
  @_Concurrency.MainActor @preconcurrency public func canLoadObjects<T>(ofClass: T.Type) -> Swift.Bool where T : Swift._ObjectiveCBridgeable, T._ObjectiveCType : Foundation.NSItemProviderReading { fatalError("not implemented") }
}
@available(iOS 11.0, *)
extension UIDropSession {
  @available(iOS 11.0, *)
  @_Concurrency.MainActor @preconcurrency public func loadObjects<T>(ofClass: T.Type, completion: @escaping ([T]) -> Swift.Void) -> Foundation.Progress where T : Swift._ObjectiveCBridgeable, T._ObjectiveCType : Foundation.NSItemProviderReading { fatalError("not implemented") }
}
@available(iOS 11.0, *)
extension UIPasteConfiguration {
  @available(iOS 11.0, *)
  @_Concurrency.MainActor @preconcurrency convenience public init<T>(forAccepting _: T.Type) where T : Swift._ObjectiveCBridgeable, T._ObjectiveCType : Foundation.NSItemProviderReading { fatalError("not implemented") }
  @available(iOS 11.0, *)
  @_Concurrency.MainActor @preconcurrency public func addTypeIdentifiers<T>(forAccepting aClass: T.Type) where T : Swift._ObjectiveCBridgeable, T._ObjectiveCType : Foundation.NSItemProviderReading { fatalError("not implemented") }
}
extension UIPasteboard {
  @available(iOS 11.0, *)
  /// Replaces the items with the values, one item each.
  public func setObjects<T>(_ objects: [T]) where T : Swift._ObjectiveCBridgeable, T._ObjectiveCType : Foundation.NSItemProviderWriting {
    setObjects(objects.map { $0._bridgeToObjectiveC() as any Foundation.NSItemProviderWriting })
  }
  @available(iOS 11.0, *)
  /// Replaces the items with the values, until the date.
  public func setObjects<T>(_ objects: [T], localOnly: Swift.Bool, expirationDate: Foundation.Date?) where T : Swift._ObjectiveCBridgeable, T._ObjectiveCType : Foundation.NSItemProviderWriting {
    setObjects(objects.map { $0._bridgeToObjectiveC() as any Foundation.NSItemProviderWriting }, localOnly: localOnly, expirationDate: expirationDate)
  }
}
@available(swift, obsoleted: 4.2, renamed: "UIPrintError.Code.notAvailable.rawValue")
public var UIPrintingNotAvailableError: Swift.Int { fatalError("not implemented") }
@available(swift, obsoleted: 4.2, renamed: "UIPrintError.Code.noContent.rawValue")
public var UIPrintNoContentError: Swift.Int { fatalError("not implemented") }
@available(swift, obsoleted: 4.2, renamed: "UIPrintError.Code.unknownImageFormat.rawValue")
public var UIPrintUnknownImageFormatError: Swift.Int { fatalError("not implemented") }
@available(swift, obsoleted: 4.2, renamed: "UIPrintError.Code.jobFailed.rawValue")
public var UIPrintJobFailedError: Swift.Int { fatalError("not implemented") }
extension UIStoryboard {
  @available(iOS 13.0, tvOS 13.0, *)
  @_Concurrency.MainActor @preconcurrency public func instantiateInitialViewController<ViewController>(creator: ((Foundation.NSCoder) -> ViewController?)? = nil) -> ViewController? where ViewController : UIViewController { fatalError("not implemented") }
  @available(iOS 13.0, tvOS 13.0, *)
  @_Concurrency.MainActor @preconcurrency public func instantiateViewController<ViewController>(identifier: Swift.String, creator: ((Foundation.NSCoder) -> ViewController?)? = nil) -> ViewController where ViewController : UIViewController { fatalError("not implemented") }
}
@available(iOS 7.0, *)
extension UIAccessibilityTraits : Swift.OptionSet {
  @available(iOS 7.0, *)
  public typealias ArrayLiteralElement = UIAccessibilityTraits
  @available(iOS 7.0, *)
  public typealias Element = UIAccessibilityTraits
}
@available(iOS 7.0, *)
extension UITextDirection {
  public static func storage(_ direction: UITextStorageDirection) -> UITextDirection { fatalError("not implemented") }
  public static func layout(_ direction: UITextLayoutDirection) -> UITextDirection { fatalError("not implemented") }
}
@available(iOS 13.0, tvOS 13.0, watchOS 6.0, *)
extension UIImage {
  public var baselineOffsetFromBottom: CoreFoundation.CGFloat? {
    get { fatalError("not implemented") }
  }
}
@available(iOS 16.0, macCatalyst 16.0, tvOS 16.0, watchOS 9.0, *)
extension UIImage {
  convenience public init?(systemName name: Swift.String, variableValue: Swift.Double, configuration: UIImage.Configuration? = nil) { fatalError("not implemented") }
  convenience public init?(named name: Swift.String, in bundle: Foundation.Bundle? = nil, variableValue: Swift.Double, configuration: UIImage.Configuration? = nil) { fatalError("not implemented") }
}
@available(iOS 15.0, *)
extension UIWindowScene.ActivationConfiguration {
  convenience public init(userActivity: Foundation.NSUserActivity, options: UIWindowScene.ActivationRequestOptions? = nil, preview: UITargetedPreview? = nil) { fatalError("not implemented") }
}
@available(iOS 15.0, *)
extension UIWindowScene.ActivationAction {
  @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String? = nil, subtitle: Swift.String? = nil, image: UIImage? = nil, identifier: UIAction.Identifier? = nil, discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], alternate: UIAction? = nil, _ configuration: @escaping UIWindowScene.ActivationAction.ConfigurationProvider) { fatalError("not implemented") }
}
@available(iOS 13.0, tvOS 17.0, *)
extension UIContextMenuConfiguration {
  @_alwaysEmitIntoClient @_Concurrency.MainActor @preconcurrency convenience public init(identifier: (any Foundation.NSCopying)? = nil, previewProvider: UIContextMenuContentPreviewProvider? = nil, actionProvider: UIContextMenuActionProvider? = nil) { fatalError("not implemented") }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UICollectionViewCell {
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @objc(_bridgedConfigurationState) @_Concurrency.MainActor @preconcurrency dynamic open var configurationState: UIKit.UICellConfigurationState {
    @objc get { fatalError("not implemented") }
  }
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @objc(_bridgedUpdateConfigurationUsingState:) @_Concurrency.MainActor @preconcurrency dynamic open func updateConfiguration(using state: UIKit.UICellConfigurationState) { fatalError("not implemented") }
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  public typealias ConfigurationUpdateHandler = (_ cell: UICollectionViewCell, _ state: UIKit.UICellConfigurationState) -> Swift.Void
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var configurationUpdateHandler: UICollectionViewCell.ConfigurationUpdateHandler? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UITableViewCell {
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @objc(_bridgedConfigurationState) @_Concurrency.MainActor @preconcurrency dynamic open var configurationState: UIKit.UICellConfigurationState {
    @objc get { fatalError("not implemented") }
  }
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @objc(_bridgedUpdateConfigurationUsingState:) @_Concurrency.MainActor @preconcurrency dynamic open func updateConfiguration(using state: UIKit.UICellConfigurationState) { fatalError("not implemented") }
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  public typealias ConfigurationUpdateHandler = (_ cell: UITableViewCell, _ state: UIKit.UICellConfigurationState) -> Swift.Void
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var configurationUpdateHandler: UITableViewCell.ConfigurationUpdateHandler? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UITableViewHeaderFooterView {
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @objc(_bridgedConfigurationState) @_Concurrency.MainActor @preconcurrency dynamic open var configurationState: UIKit.UIViewConfigurationState {
    @objc get { fatalError("not implemented") }
  }
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @objc(_bridgedUpdateConfigurationUsingState:) @_Concurrency.MainActor @preconcurrency dynamic open func updateConfiguration(using state: UIKit.UIViewConfigurationState) { fatalError("not implemented") }
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  public typealias ConfigurationUpdateHandler = (_ headerFooterView: UITableViewHeaderFooterView, _ state: UIKit.UIViewConfigurationState) -> Swift.Void
  @available(iOS 15.0, tvOS 15.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var configurationUpdateHandler: UITableViewHeaderFooterView.ConfigurationUpdateHandler? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
public protocol UIConfigurationState {
  init(traitCollection: UITraitCollection)
  var traitCollection: UITraitCollection { get set }
  subscript(key: UIConfigurationStateCustomKey) -> Swift.AnyHashable? { get set }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UIViewConfigurationState : Swift._ObjectiveCBridgeable {
  @_semantics("convertToObjectiveC") public func _bridgeToObjectiveC() -> __UIViewConfigurationState { fatalError("not implemented") }
  public static func _forceBridgeFromObjectiveC(_ input: __UIViewConfigurationState, result: inout UIKit.UIViewConfigurationState?) { fatalError("not implemented") }
  public static func _conditionallyBridgeFromObjectiveC(_ input: __UIViewConfigurationState, result: inout UIKit.UIViewConfigurationState?) -> Swift.Bool { fatalError("not implemented") }
  @_effects(readonly) public static func _unconditionallyBridgeFromObjectiveC(_ _state: __UIViewConfigurationState?) -> UIKit.UIViewConfigurationState { fatalError("not implemented") }
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  public typealias _ObjectiveCType = __UIViewConfigurationState
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UICellConfigurationState : Swift._ObjectiveCBridgeable {
  @_semantics("convertToObjectiveC") public func _bridgeToObjectiveC() -> __UICellConfigurationState { fatalError("not implemented") }
  public static func _forceBridgeFromObjectiveC(_ input: __UICellConfigurationState, result: inout UIKit.UICellConfigurationState?) { fatalError("not implemented") }
  public static func _conditionallyBridgeFromObjectiveC(_ input: __UICellConfigurationState, result: inout UIKit.UICellConfigurationState?) -> Swift.Bool { fatalError("not implemented") }
  @_effects(readonly) public static func _unconditionallyBridgeFromObjectiveC(_ _state: __UICellConfigurationState?) -> UIKit.UICellConfigurationState { fatalError("not implemented") }
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  public typealias _ObjectiveCType = __UICellConfigurationState
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UIViewConfigurationState : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  public var description: Swift.String {
    get { fatalError("not implemented") }
  }
  public var debugDescription: Swift.String {
    get { fatalError("not implemented") }
  }
  public var customMirror: Swift.Mirror {
    get { fatalError("not implemented") }
  }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UICellConfigurationState : Swift.CustomStringConvertible, Swift.CustomDebugStringConvertible, Swift.CustomReflectable {
  public var description: Swift.String {
    get { fatalError("not implemented") }
  }
  public var debugDescription: Swift.String {
    get { fatalError("not implemented") }
  }
  public var customMirror: Swift.Mirror {
    get { fatalError("not implemented") }
  }
}
@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UISymbolContentTransition {
  public var contentTransition: any Symbols.ContentTransitionSymbolEffect & Symbols.SymbolEffect {
    get { fatalError("not implemented") }
  }
  public var options: Symbols.SymbolEffectOptions {
    get { fatalError("not implemented") }
  }
  convenience public init(_ contentTransition: any Symbols.ContentTransitionSymbolEffect & Symbols.SymbolEffect, options: Symbols.SymbolEffectOptions = .default) { fatalError("not implemented") }
}
@available(iOS 18.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(macCatalyst, unavailable)
extension UITextFormattingViewController {
  @_Concurrency.MainActor public protocol Delegate : AnyObject {
    @_Concurrency.MainActor func textFormattingViewController(_ viewController: UITextFormattingViewController, didChangeValue changeValue: UITextFormattingViewController.ChangeValue)
    @_Concurrency.MainActor func textFormattingViewController(_ viewController: UITextFormattingViewController, shouldPresentFontPicker fontPicker: UIFontPickerViewController) -> Swift.Bool
    @_Concurrency.MainActor func textFormattingViewController(_ viewController: UITextFormattingViewController, shouldPresentColorPicker colorPicker: UIColorPickerViewController) -> Swift.Bool
    @_Concurrency.MainActor func textFormattingDidFinish(_ viewController: UITextFormattingViewController)
  }
}
@available(iOS 18.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(macCatalyst, unavailable)
extension UITextFormattingViewController.Delegate {
  @_Concurrency.MainActor public func textFormattingViewController(_ viewController: UITextFormattingViewController, shouldPresentFontPicker fontPicker: UIFontPickerViewController) -> Swift.Bool { fatalError("not implemented") }
  @_Concurrency.MainActor public func textFormattingViewController(_ viewController: UITextFormattingViewController, shouldPresentColorPicker colorPicker: UIColorPickerViewController) -> Swift.Bool { fatalError("not implemented") }
  @_Concurrency.MainActor public func textFormattingDidFinish(_ viewController: UITextFormattingViewController) { fatalError("not implemented") }
  @_Concurrency.MainActor public func _disabledComponentsForTextFormattingViewController(_ viewController: UITextFormattingViewController) -> Swift.Set<UITextFormattingViewController.ComponentKey> { fatalError("not implemented") }
  @_Concurrency.MainActor public func _didFinishFontPickingForTextFormattingViewController(_ viewController: UITextFormattingViewController) { fatalError("not implemented") }
  @_Concurrency.MainActor public func _didFinishColorPickingForTextFormattingViewController(_ viewController: UITextFormattingViewController) { fatalError("not implemented") }
}
@available(iOS 18.0, visionOS 26.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
@available(macCatalyst, unavailable)
extension UITextFormattingViewController {
  @_Concurrency.MainActor @preconcurrency weak public var delegate: (any UITextFormattingViewController.Delegate)? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
}
@available(iOS 17.0, *)
@available(tvOS, unavailable)
extension UITextItem {
  public enum Content {
    case link(Foundation.URL)
    case textAttachment(NSTextAttachment)
    case tag(Swift.String)
  }
  @_Concurrency.MainActor @preconcurrency public var content: UITextItem.Content {
    get { fatalError("not implemented") }
  }
}
@available(iOS 17.0, *)
@available(tvOS, unavailable)
extension UITextItem.MenuConfiguration {
  public enum Preview {
    case `default`
    case view(UIView)
  }
  @_Concurrency.MainActor @preconcurrency convenience public init(preview: UITextItem.MenuConfiguration.Preview? = .default, menu: UIMenu) { fatalError("not implemented") }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UICollectionViewCell {
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var backgroundConfiguration: UIKit.UIBackgroundConfiguration? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(iOS 16.0, tvOS 16.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func defaultBackgroundConfiguration() -> UIKit.UIBackgroundConfiguration { fatalError("not implemented") }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UITableViewCell {
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var backgroundConfiguration: UIKit.UIBackgroundConfiguration? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(iOS 16.0, tvOS 16.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func defaultBackgroundConfiguration() -> UIKit.UIBackgroundConfiguration { fatalError("not implemented") }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UITableViewHeaderFooterView {
  @available(iOS 14.0, tvOS 14.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var backgroundConfiguration: UIKit.UIBackgroundConfiguration? {
    get { fatalError("not implemented") }
    set { fatalError("not implemented") }
  }
  @available(iOS 16.0, tvOS 16.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public func defaultBackgroundConfiguration() -> UIKit.UIBackgroundConfiguration { fatalError("not implemented") }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
/// A function that turns one color into another, as configurations apply it.
public struct UIConfigurationColorTransformer {
  /// The function.
  public let transform: (UIColor) -> UIColor
  /// A transformer that applies the function.
  public init(_ transform: @escaping (UIColor) -> UIColor) { self.transform = transform }
  /// The color the function makes of the input.
  public func callAsFunction(_ input: UIColor) -> UIColor { transform(input) }
  public static var grayscale: UIKit.UIConfigurationColorTransformer { fatalError("not implemented") }
  public static var preferredTint: UIKit.UIConfigurationColorTransformer { fatalError("not implemented") }
  public static var monochromeTint: UIKit.UIConfigurationColorTransformer { fatalError("not implemented") }
}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UICellAccessory.DisplayedState : Swift.Equatable {}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UICellAccessory.DisplayedState : Swift.Hashable {}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UICellAccessory.OutlineDisclosureOptions.Style : Swift.Equatable {}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UICellAccessory.OutlineDisclosureOptions.Style : Swift.Hashable {}
@available(iOS 15.0, tvOS 15.0, *)
@available(watchOS, unavailable)
extension UIButton.Configuration.Size : Swift.Equatable {}
@available(iOS 15.0, tvOS 15.0, *)
@available(watchOS, unavailable)
extension UIButton.Configuration.Size : Swift.Hashable {}
@available(iOS 15.0, tvOS 15.0, *)
@available(watchOS, unavailable)
extension UIButton.Configuration.TitleAlignment : Swift.Equatable {}
@available(iOS 15.0, tvOS 15.0, *)
@available(watchOS, unavailable)
extension UIButton.Configuration.TitleAlignment : Swift.Hashable {}
@available(iOS 15.0, tvOS 15.0, *)
@available(watchOS, unavailable)
extension UIButton.Configuration.CornerStyle : Swift.Equatable {}
@available(iOS 15.0, tvOS 15.0, *)
@available(watchOS, unavailable)
extension UIButton.Configuration.CornerStyle : Swift.Hashable {}
@available(iOS 15.0, tvOS 15.0, *)
@available(watchOS, unavailable)
extension UIButton.Configuration.MacIdiomStyle : Swift.Equatable {}
@available(iOS 15.0, tvOS 15.0, *)
@available(watchOS, unavailable)
extension UIButton.Configuration.MacIdiomStyle : Swift.Hashable {}
@available(iOS 16.0, tvOS 16.0, *)
@available(watchOS, unavailable)
extension UIButton.Configuration.Indicator : Swift.Equatable {}
@available(iOS 16.0, tvOS 16.0, *)
@available(watchOS, unavailable)
extension UIButton.Configuration.Indicator : Swift.Hashable {}
@available(iOS 17.0, tvOS 17.0, *)
extension UIKit.UISymbolEffectCompletionContext : Swift.Sendable {}
@available(iOS 14.0, *)
extension UIKit.UIIndirectScribbleInteraction : Swift.Sendable {}
@available(iOS 13.0, tvOS 13.0, *)
@available(watchOS, unavailable)
extension UIKit.UICollectionViewDiffableDataSource : Swift.Sendable {}
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
extension UIKit.UIOverlayArrangement : UIArrangementViewController.Arrangement {}
@available(anyAppleOS 27.1, *)
@available(watchOS, unavailable)
extension UIKit.UISplitArrangement : UIArrangementViewController.Arrangement {}
@available(iOS 13.4, *)
extension UIKit.UIPointerEffect.TintMode : Swift.Hashable {}
@available(iOS 26.0, *)
@available(visionOS, unavailable)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UIBarButtonItem.Badge : Swift.Sendable {}
@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UIView.LayoutRegion.AdaptivityAxis : Swift.Hashable {}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UICollectionLayoutListConfiguration.Appearance : Swift.Equatable {}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UICollectionLayoutListConfiguration.Appearance : Swift.Hashable {}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UICollectionLayoutListConfiguration.HeaderMode : Swift.Equatable {}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UICollectionLayoutListConfiguration.HeaderMode : Swift.Hashable {}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UICollectionLayoutListConfiguration.FooterMode : Swift.Equatable {}
@available(iOS 14.0, tvOS 14.0, *)
@available(watchOS, unavailable)
extension UIKit.UICollectionLayoutListConfiguration.FooterMode : Swift.Hashable {}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeScopes.UIKitAttributes.FontAttribute : Swift.BitwiseCopyable {}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeScopes.UIKitAttributes.ParagraphStyleAttribute : Swift.BitwiseCopyable {}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeScopes.UIKitAttributes.ForegroundColorAttribute : Swift.BitwiseCopyable {}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeScopes.UIKitAttributes.BackgroundColorAttribute : Swift.BitwiseCopyable {}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeScopes.UIKitAttributes.LigatureAttribute : Swift.BitwiseCopyable {}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeScopes.UIKitAttributes.KernAttribute : Swift.BitwiseCopyable {}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeScopes.UIKitAttributes.TrackingAttribute : Swift.BitwiseCopyable {}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeScopes.UIKitAttributes.StrikethroughStyleAttribute : Swift.BitwiseCopyable {}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeScopes.UIKitAttributes.UnderlineStyleAttribute : Swift.BitwiseCopyable {}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeScopes.UIKitAttributes.StrokeColorAttribute : Swift.BitwiseCopyable {}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeScopes.UIKitAttributes.StrokeWidthAttribute : Swift.BitwiseCopyable {}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeScopes.UIKitAttributes.ShadowAttribute : Swift.BitwiseCopyable {}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeScopes.UIKitAttributes.TextEffectAttribute : Swift.BitwiseCopyable {}
@available(iOS 15, tvOS 15, *)
@available(watchOS, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.AttachmentAttribute : Swift.BitwiseCopyable {}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeScopes.UIKitAttributes.BaselineOffsetAttribute : Swift.BitwiseCopyable {}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeScopes.UIKitAttributes.UnderlineColorAttribute : Swift.BitwiseCopyable {}
@available(iOS 15, tvOS 15, watchOS 8, *)
extension Foundation.AttributeScopes.UIKitAttributes.StrikethroughColorAttribute : Swift.BitwiseCopyable {}
@available(tvOS 15, watchOS 8, *)
@available(iOS, introduced: 15.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
extension Foundation.AttributeScopes.UIKitAttributes.ObliquenessAttribute : Swift.BitwiseCopyable {}
@available(tvOS 15, watchOS 8, *)
@available(iOS, introduced: 15.0, deprecated: 100000.0, message: "This attribute is not supported with TextKit 2")
extension Foundation.AttributeScopes.UIKitAttributes.ExpansionAttribute : Swift.BitwiseCopyable {}
@available(watchOS 8, iOS 17.0, *)
@available(tvOS, unavailable)
extension Foundation.AttributeScopes.UIKitAttributes.TextItemTagAttribute : Swift.BitwiseCopyable {}
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
extension Foundation.AttributeScopes.UIKitAttributes.AdaptiveImageGlyphAttribute : Swift.BitwiseCopyable {}
@available(iOS 13.0, tvOS 13.0, *)
@available(watchOS, unavailable)
extension UIKit.UITableViewDiffableDataSource : Swift.Sendable {}
#if !targetEnvironment(macCatalyst)
@available(iOS 18.2, *)
@available(visionOS, unavailable)
@available(macCatalyst, unavailable)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UIApplication.CategoryDefaultError {
  @available(iOS 18.2, *)
  @available(visionOS, unavailable)
  @available(macCatalyst, unavailable)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  nonisolated public static var statusLastProvidedDateErrorKey: Swift.String { fatalError("not implemented") }
  @available(iOS 18.2, *)
  @available(visionOS, unavailable)
  @available(macCatalyst, unavailable)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  nonisolated public static var retryAvailableDateErrorKey: Swift.String { fatalError("not implemented") }
}
#endif









