// The Swift face of trait collections: trait values by trait type, collections built from
// one trait or a block, and the traits that differ between two collections.
import Foundation
import UIKitPrivate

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
  /// A copy with the trait set to the value.
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition { modifyingTraits { $0[trait] = value } }
  /// A copy with the trait set to the value.
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value == CoreFoundation.CGFloat { modifyingTraits { $0[trait] = value } }
  /// A copy with the trait set to the value.
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value == CoreFoundation.CGFloat? { modifyingTraits { $0[trait] = value } }
  /// A copy with the trait set to the value.
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value == Swift.Double { modifyingTraits { $0[trait] = value } }
  /// A copy with the trait set to the value.
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value == Swift.Double? { modifyingTraits { $0[trait] = value } }
  /// A copy with the trait set to the value.
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value == Swift.Int { modifyingTraits { $0[trait] = value } }
  /// A copy with the trait set to the value.
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value == Swift.Int? { modifyingTraits { $0[trait] = value } }
  /// A copy with the trait set to the value.
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value == Swift.Bool { modifyingTraits { $0[trait] = value } }
  /// A copy with the trait set to the value.
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit._UICustomRawRepresentableTraitDefinition { modifyingTraits { $0[trait] = value } }
  /// A copy with the trait set to the value.
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == CoreFoundation.CGFloat { modifyingTraits { $0[trait] = value } }
  /// A copy with the trait set to the value.
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == Swift.Double { modifyingTraits { $0[trait] = value } }
  /// A copy with the trait set to the value.
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == Swift.Int { modifyingTraits { $0[trait] = value } }
  /// A copy with the trait set to the value.
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable { modifyingTraits { $0[trait] = value } }
  /// A copy with the trait set to the value.
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == CoreFoundation.CGFloat { modifyingTraits { $0[trait] = value } }
  /// A copy with the trait set to the value.
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == Swift.Double { modifyingTraits { $0[trait] = value } }
  /// A copy with the trait set to the value.
  public func replacing<T>(_ trait: T.Type, value: T.Value) -> UITraitCollection where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == Swift.Int { modifyingTraits { $0[trait] = value } }
  /// A collection with only the trait given, set to the value.
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition { self.init(mutations: { $0[trait] = value }) }
  /// A collection with only the trait given, set to the value.
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value == CoreFoundation.CGFloat { self.init(mutations: { $0[trait] = value }) }
  /// A collection with only the trait given, set to the value.
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value == CoreFoundation.CGFloat? { self.init(mutations: { $0[trait] = value }) }
  /// A collection with only the trait given, set to the value.
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value == Swift.Double { self.init(mutations: { $0[trait] = value }) }
  /// A collection with only the trait given, set to the value.
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value == Swift.Double? { self.init(mutations: { $0[trait] = value }) }
  /// A collection with only the trait given, set to the value.
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value == Swift.Int { self.init(mutations: { $0[trait] = value }) }
  /// A collection with only the trait given, set to the value.
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value == Swift.Int? { self.init(mutations: { $0[trait] = value }) }
  /// A collection with only the trait given, set to the value.
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value == Swift.Bool { self.init(mutations: { $0[trait] = value }) }
  /// A collection with only the trait given, set to the value.
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit._UICustomRawRepresentableTraitDefinition { self.init(mutations: { $0[trait] = value }) }
  /// A collection with only the trait given, set to the value.
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == CoreFoundation.CGFloat { self.init(mutations: { $0[trait] = value }) }
  /// A collection with only the trait given, set to the value.
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == Swift.Double { self.init(mutations: { $0[trait] = value }) }
  /// A collection with only the trait given, set to the value.
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit._UICustomRawRepresentableTraitDefinition, T._CustomRawValue == Swift.Int { self.init(mutations: { $0[trait] = value }) }
  /// A collection with only the trait given, set to the value.
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable { self.init(mutations: { $0[trait] = value }) }
  /// A collection with only the trait given, set to the value.
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == CoreFoundation.CGFloat { self.init(mutations: { $0[trait] = value }) }
  /// A collection with only the trait given, set to the value.
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == Swift.Double { self.init(mutations: { $0[trait] = value }) }
  /// A collection with only the trait given, set to the value.
  convenience public init<T>(_ trait: T.Type, value: T.Value) where T : UIKit.UITraitDefinition, T.Value : Swift.RawRepresentable, T.Value.RawValue == Swift.Int { self.init(mutations: { $0[trait] = value }) }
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
      + _UISwiftTraits.changed(in: self, from: traitCollection)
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
@available(iOS 27.1, tvOS 27.1, *)
@available(watchOS, unavailable)
extension UITraitCollection {
  /// The system traits whose changes can move a bar to a vertical edge. None here: this is
  /// iOS 27.1 API, which no installed system runs and whose documentation does not list them.
  public static var systemTraitsAffectingVerticalBarEdge: [UIKit.UITrait] {
    get { [] }
  }
}
