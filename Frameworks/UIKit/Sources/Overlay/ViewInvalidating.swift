// Views' invalidating property wrappers: a property whose changes ask the view
// to draw, lay out, update its constraints, size, configuration or
// properties again.
import Foundation

@available(swift 5.1)
@available(iOS 15, tvOS 15, *)
@available(watchOS, unavailable)
/// Something a change of a view's property makes the view do again.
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
  /// A view property whose changes invalidate part of the view.
  @propertyWrapper public struct Invalidating<Value, InvalidationType> : ~Swift.Sendable where Value : Swift.Equatable, InvalidationType : UIKit.UIViewInvalidating {
    @available(*, unavailable, message: "@UIView.Invalidating can only be used on subclasses of UIView")
    public var wrappedValue: Value {
    get { fatalError("@UIView.Invalidating can only be used on subclasses of UIView") }
    set { fatalError("@UIView.Invalidating can only be used on subclasses of UIView") }
  }
    /// The value, kept here and read and written through the enclosing view.
    var _value: Value
    /// What a change of the value invalidates.
    let _invalidation: InvalidationType
    /// A wrapper holding a value whose changes make the invalidation.
    public init(wrappedValue: Value, _ invalidation: InvalidationType) {
      _value = wrappedValue
      _invalidation = invalidation
    }
    /// A wrapper whose value's changes make each of the invalidations.
    public init<InvalidationType1, InvalidationType2>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2) where InvalidationType == UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating { self.init(wrappedValue: wrappedValue, UIView.Invalidations.Tuple(invalidation1, invalidation2)) }
    /// A wrapper whose value's changes make each of the invalidations.
    public init<InvalidationType1, InvalidationType2, InvalidationType3>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, InvalidationType3>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating { self.init(wrappedValue: wrappedValue, UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation1, invalidation2), invalidation3)) }
    /// A wrapper whose value's changes make each of the invalidations.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating { self.init(wrappedValue: wrappedValue, UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation1, invalidation2), UIView.Invalidations.Tuple(invalidation3, invalidation4))) }
    /// A wrapper whose value's changes make each of the invalidations.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, InvalidationType5>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating { self.init(wrappedValue: wrappedValue, UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation1, invalidation2), UIView.Invalidations.Tuple(invalidation3, invalidation4)), invalidation5)) }
    /// A wrapper whose value's changes make each of the invalidations.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, UIView.Invalidations.Tuple<InvalidationType5, InvalidationType6>>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating, InvalidationType6 : UIKit.UIViewInvalidating { self.init(wrappedValue: wrappedValue, UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation1, invalidation2), UIView.Invalidations.Tuple(invalidation3, invalidation4)), UIView.Invalidations.Tuple(invalidation5, invalidation6))) }
    /// A wrapper whose value's changes make each of the invalidations.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6, InvalidationType7>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6, _ invalidation7: InvalidationType7) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType5, InvalidationType6>, InvalidationType7>>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating, InvalidationType6 : UIKit.UIViewInvalidating, InvalidationType7 : UIKit.UIViewInvalidating { self.init(wrappedValue: wrappedValue, UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation1, invalidation2), UIView.Invalidations.Tuple(invalidation3, invalidation4)), UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation5, invalidation6), invalidation7))) }
    /// A wrapper whose value's changes make each of the invalidations.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6, InvalidationType7, InvalidationType8>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6, _ invalidation7: InvalidationType7, _ invalidation8: InvalidationType8) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType5, InvalidationType6>, UIView.Invalidations.Tuple<InvalidationType7, InvalidationType8>>>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating, InvalidationType6 : UIKit.UIViewInvalidating, InvalidationType7 : UIKit.UIViewInvalidating, InvalidationType8 : UIKit.UIViewInvalidating { self.init(wrappedValue: wrappedValue, UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation1, invalidation2), UIView.Invalidations.Tuple(invalidation3, invalidation4)), UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation5, invalidation6), UIView.Invalidations.Tuple(invalidation7, invalidation8)))) }
    /// A wrapper whose value's changes make each of the invalidations.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6, InvalidationType7, InvalidationType8, InvalidationType9>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6, _ invalidation7: InvalidationType7, _ invalidation8: InvalidationType8, _ invalidation9: InvalidationType9) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType5, InvalidationType6>, UIView.Invalidations.Tuple<InvalidationType7, InvalidationType8>>>, InvalidationType9>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating, InvalidationType6 : UIKit.UIViewInvalidating, InvalidationType7 : UIKit.UIViewInvalidating, InvalidationType8 : UIKit.UIViewInvalidating, InvalidationType9 : UIKit.UIViewInvalidating { self.init(wrappedValue: wrappedValue, UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation1, invalidation2), UIView.Invalidations.Tuple(invalidation3, invalidation4)), UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation5, invalidation6), UIView.Invalidations.Tuple(invalidation7, invalidation8))), invalidation9)) }
    /// A wrapper whose value's changes make each of the invalidations.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6, InvalidationType7, InvalidationType8, InvalidationType9, InvalidationType10>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6, _ invalidation7: InvalidationType7, _ invalidation8: InvalidationType8, _ invalidation9: InvalidationType9, _ invalidation10: InvalidationType10) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType5, InvalidationType6>, UIView.Invalidations.Tuple<InvalidationType7, InvalidationType8>>>, UIView.Invalidations.Tuple<InvalidationType9, InvalidationType10>>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating, InvalidationType6 : UIKit.UIViewInvalidating, InvalidationType7 : UIKit.UIViewInvalidating, InvalidationType8 : UIKit.UIViewInvalidating, InvalidationType9 : UIKit.UIViewInvalidating, InvalidationType10 : UIKit.UIViewInvalidating { self.init(wrappedValue: wrappedValue, UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation1, invalidation2), UIView.Invalidations.Tuple(invalidation3, invalidation4)), UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation5, invalidation6), UIView.Invalidations.Tuple(invalidation7, invalidation8))), UIView.Invalidations.Tuple(invalidation9, invalidation10))) }
    public static subscript<EnclosingSelf>(_enclosingInstance observed: EnclosingSelf, wrapped wrappedKeyPath: Swift.ReferenceWritableKeyPath<EnclosingSelf, Value>, storage storageKeyPath: Swift.ReferenceWritableKeyPath<EnclosingSelf, UIView.Invalidating<Value, InvalidationType>>) -> Value where EnclosingSelf : UIView {
    get { observed[keyPath: storageKeyPath]._value }
    set {
      let old = observed[keyPath: storageKeyPath]._value
      observed[keyPath: storageKeyPath]._value = newValue
      // Setting the value it already has invalidates nothing; observed with a
      // probe on Mac Catalyst 27.0, pinned by runViewOverlayTests.
      if old != newValue { observed[keyPath: storageKeyPath]._invalidation.invalidate(view: observed) }
    }
  }
  }
  #else
  @available(swift 5.1)
  @available(iOS 15, tvOS 15, *)
  @available(watchOS, unavailable)
  /// A view property whose changes invalidate part of the view.
  @propertyWrapper public struct Invalidating<Value, InvalidationType> where Value : Swift.Equatable, InvalidationType : UIKit.UIViewInvalidating {
    @available(*, unavailable, message: "@UIView.Invalidating can only be used on subclasses of UIView")
    public var wrappedValue: Value {
    get { fatalError("@UIView.Invalidating can only be used on subclasses of UIView") }
    set { fatalError("@UIView.Invalidating can only be used on subclasses of UIView") }
  }
    /// The value, kept here and read and written through the enclosing view.
    var _value: Value
    /// What a change of the value invalidates.
    let _invalidation: InvalidationType
    /// A wrapper holding a value whose changes make the invalidation.
    public init(wrappedValue: Value, _ invalidation: InvalidationType) {
      _value = wrappedValue
      _invalidation = invalidation
    }
    /// A wrapper whose value's changes make each of the invalidations.
    public init<InvalidationType1, InvalidationType2>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2) where InvalidationType == UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating { self.init(wrappedValue: wrappedValue, UIView.Invalidations.Tuple(invalidation1, invalidation2)) }
    /// A wrapper whose value's changes make each of the invalidations.
    public init<InvalidationType1, InvalidationType2, InvalidationType3>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, InvalidationType3>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating { self.init(wrappedValue: wrappedValue, UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation1, invalidation2), invalidation3)) }
    /// A wrapper whose value's changes make each of the invalidations.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating { self.init(wrappedValue: wrappedValue, UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation1, invalidation2), UIView.Invalidations.Tuple(invalidation3, invalidation4))) }
    /// A wrapper whose value's changes make each of the invalidations.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, InvalidationType5>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating { self.init(wrappedValue: wrappedValue, UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation1, invalidation2), UIView.Invalidations.Tuple(invalidation3, invalidation4)), invalidation5)) }
    /// A wrapper whose value's changes make each of the invalidations.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, UIView.Invalidations.Tuple<InvalidationType5, InvalidationType6>>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating, InvalidationType6 : UIKit.UIViewInvalidating { self.init(wrappedValue: wrappedValue, UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation1, invalidation2), UIView.Invalidations.Tuple(invalidation3, invalidation4)), UIView.Invalidations.Tuple(invalidation5, invalidation6))) }
    /// A wrapper whose value's changes make each of the invalidations.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6, InvalidationType7>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6, _ invalidation7: InvalidationType7) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType5, InvalidationType6>, InvalidationType7>>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating, InvalidationType6 : UIKit.UIViewInvalidating, InvalidationType7 : UIKit.UIViewInvalidating { self.init(wrappedValue: wrappedValue, UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation1, invalidation2), UIView.Invalidations.Tuple(invalidation3, invalidation4)), UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation5, invalidation6), invalidation7))) }
    /// A wrapper whose value's changes make each of the invalidations.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6, InvalidationType7, InvalidationType8>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6, _ invalidation7: InvalidationType7, _ invalidation8: InvalidationType8) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType5, InvalidationType6>, UIView.Invalidations.Tuple<InvalidationType7, InvalidationType8>>>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating, InvalidationType6 : UIKit.UIViewInvalidating, InvalidationType7 : UIKit.UIViewInvalidating, InvalidationType8 : UIKit.UIViewInvalidating { self.init(wrappedValue: wrappedValue, UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation1, invalidation2), UIView.Invalidations.Tuple(invalidation3, invalidation4)), UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation5, invalidation6), UIView.Invalidations.Tuple(invalidation7, invalidation8)))) }
    /// A wrapper whose value's changes make each of the invalidations.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6, InvalidationType7, InvalidationType8, InvalidationType9>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6, _ invalidation7: InvalidationType7, _ invalidation8: InvalidationType8, _ invalidation9: InvalidationType9) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType5, InvalidationType6>, UIView.Invalidations.Tuple<InvalidationType7, InvalidationType8>>>, InvalidationType9>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating, InvalidationType6 : UIKit.UIViewInvalidating, InvalidationType7 : UIKit.UIViewInvalidating, InvalidationType8 : UIKit.UIViewInvalidating, InvalidationType9 : UIKit.UIViewInvalidating { self.init(wrappedValue: wrappedValue, UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation1, invalidation2), UIView.Invalidations.Tuple(invalidation3, invalidation4)), UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation5, invalidation6), UIView.Invalidations.Tuple(invalidation7, invalidation8))), invalidation9)) }
    /// A wrapper whose value's changes make each of the invalidations.
    public init<InvalidationType1, InvalidationType2, InvalidationType3, InvalidationType4, InvalidationType5, InvalidationType6, InvalidationType7, InvalidationType8, InvalidationType9, InvalidationType10>(wrappedValue: Value, _ invalidation1: InvalidationType1, _ invalidation2: InvalidationType2, _ invalidation3: InvalidationType3, _ invalidation4: InvalidationType4, _ invalidation5: InvalidationType5, _ invalidation6: InvalidationType6, _ invalidation7: InvalidationType7, _ invalidation8: InvalidationType8, _ invalidation9: InvalidationType9, _ invalidation10: InvalidationType10) where InvalidationType == UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType1, InvalidationType2>, UIView.Invalidations.Tuple<InvalidationType3, InvalidationType4>>, UIView.Invalidations.Tuple<UIView.Invalidations.Tuple<InvalidationType5, InvalidationType6>, UIView.Invalidations.Tuple<InvalidationType7, InvalidationType8>>>, UIView.Invalidations.Tuple<InvalidationType9, InvalidationType10>>, InvalidationType1 : UIKit.UIViewInvalidating, InvalidationType2 : UIKit.UIViewInvalidating, InvalidationType3 : UIKit.UIViewInvalidating, InvalidationType4 : UIKit.UIViewInvalidating, InvalidationType5 : UIKit.UIViewInvalidating, InvalidationType6 : UIKit.UIViewInvalidating, InvalidationType7 : UIKit.UIViewInvalidating, InvalidationType8 : UIKit.UIViewInvalidating, InvalidationType9 : UIKit.UIViewInvalidating, InvalidationType10 : UIKit.UIViewInvalidating { self.init(wrappedValue: wrappedValue, UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation1, invalidation2), UIView.Invalidations.Tuple(invalidation3, invalidation4)), UIView.Invalidations.Tuple(UIView.Invalidations.Tuple(invalidation5, invalidation6), UIView.Invalidations.Tuple(invalidation7, invalidation8))), UIView.Invalidations.Tuple(invalidation9, invalidation10))) }
    public static subscript<EnclosingSelf>(_enclosingInstance observed: EnclosingSelf, wrapped wrappedKeyPath: Swift.ReferenceWritableKeyPath<EnclosingSelf, Value>, storage storageKeyPath: Swift.ReferenceWritableKeyPath<EnclosingSelf, UIView.Invalidating<Value, InvalidationType>>) -> Value where EnclosingSelf : UIView {
    get { observed[keyPath: storageKeyPath]._value }
    set {
      let old = observed[keyPath: storageKeyPath]._value
      observed[keyPath: storageKeyPath]._value = newValue
      // Setting the value it already has invalidates nothing; observed with a
      // probe on Mac Catalyst 27.0, pinned by runViewOverlayTests.
      if old != newValue { observed[keyPath: storageKeyPath]._invalidation.invalidate(view: observed) }
    }
  }
  }
  #endif
}
@available(swift 5.1)
@available(iOS 15, tvOS 15, *)
@available(watchOS, unavailable)
extension UIKit.UIViewInvalidating where Self == UIView.Invalidations.Display {
  /// The invalidation of the view's display.
  @_alwaysEmitIntoClient public static var display: UIView.Invalidations.Display {
    get { UIView.Invalidations.Display() }
  }
}
@available(swift 5.1)
@available(iOS 15, tvOS 15, *)
@available(watchOS, unavailable)
extension UIKit.UIViewInvalidating where Self == UIView.Invalidations.Layout {
  /// The invalidation of the view's layout.
  @_alwaysEmitIntoClient public static var layout: UIView.Invalidations.Layout {
    get { UIView.Invalidations.Layout() }
  }
}
@available(swift 5.1)
@available(iOS 15, tvOS 15, *)
@available(watchOS, unavailable)
extension UIKit.UIViewInvalidating where Self == UIView.Invalidations.Constraints {
  /// The invalidation of the view's constraints.
  @_alwaysEmitIntoClient public static var constraints: UIView.Invalidations.Constraints {
    get { UIView.Invalidations.Constraints() }
  }
}
@available(swift 5.1)
@available(iOS 15, tvOS 15, *)
@available(watchOS, unavailable)
extension UIKit.UIViewInvalidating where Self == UIView.Invalidations.IntrinsicContentSize {
  /// The invalidation of the view's intrinsic content size.
  @_alwaysEmitIntoClient public static var intrinsicContentSize: UIView.Invalidations.IntrinsicContentSize {
    get { UIView.Invalidations.IntrinsicContentSize() }
  }
}
@available(swift 5.1)
@available(iOS 15, tvOS 15, *)
@available(watchOS, unavailable)
extension UIKit.UIViewInvalidating where Self == UIView.Invalidations.Configuration {
  /// The invalidation of the view's configuration.
  @_alwaysEmitIntoClient public static var configuration: UIView.Invalidations.Configuration {
    get { UIView.Invalidations.Configuration() }
  }
}
@available(swift 5.1)
@available(iOS 26.0, tvOS 26.0, *)
@available(watchOS, unavailable)
extension UIKit.UIViewInvalidating where Self == UIView.Invalidations.Properties {
  /// The invalidation of the view's properties.
  @_alwaysEmitIntoClient public static var properties: UIView.Invalidations.Properties {
    get { UIView.Invalidations.Properties() }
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
  /// The parts of a view a property change can invalidate.
  public enum Invalidations : ~Swift.Sendable {
    /// Invalidates the view's drawing.
    public struct Display : UIKit.UIViewInvalidating, ~Swift.Sendable {
      /// The invalidation.
      public init() {}
      /// Asks the view to update.
      public func invalidate(view: UIView) { MainActor.assumeIsolated { view.setNeedsDisplay() } }
    }
    /// Invalidates the view's layout.
    public struct Layout : UIKit.UIViewInvalidating, ~Swift.Sendable {
      /// The invalidation.
      public init() {}
      /// Asks the view to update.
      public func invalidate(view: UIView) { MainActor.assumeIsolated { view.setNeedsLayout() } }
    }
    /// Invalidates the view's constraints.
    public struct Constraints : UIKit.UIViewInvalidating, ~Swift.Sendable {
      /// The invalidation.
      public init() {}
      /// Asks the view to update.
      public func invalidate(view: UIView) { MainActor.assumeIsolated { view.setNeedsUpdateConstraints() } }
    }
    /// Invalidates the view's intrinsic content size.
    public struct IntrinsicContentSize : UIKit.UIViewInvalidating, ~Swift.Sendable {
      /// The invalidation.
      public init() {}
      /// Asks the view to update.
      public func invalidate(view: UIView) { MainActor.assumeIsolated { view.invalidateIntrinsicContentSize() } }
    }
    /// Invalidates the configuration of a button or cell.
    public struct Configuration : UIKit.UIViewInvalidating, ~Swift.Sendable {
      /// The invalidation.
      public init() {}
      /// Asks the view to update.
      public func invalidate(view: UIView) { MainActor.assumeIsolated { _UIViewConfigurationInvalidation.invalidate(view) } }
    }
    @available(swift 5.1)
    @available(iOS 26.0, tvOS 26.0, *)
    @available(watchOS, unavailable)
    /// Invalidates the view's properties.
    public struct Properties : UIKit.UIViewInvalidating, ~Swift.Sendable {
      /// The invalidation.
      public init() {}
      /// Asks the view to update.
      public func invalidate(view: UIView) { MainActor.assumeIsolated { view.setNeedsUpdateProperties() } }
    }
    /// Two invalidations made one after the other.
    public struct Tuple<Invalidation1, Invalidation2> : UIKit.UIViewInvalidating, ~Swift.Sendable where Invalidation1 : UIKit.UIViewInvalidating, Invalidation2 : UIKit.UIViewInvalidating {
      let _first: Invalidation1
      let _second: Invalidation2
      /// The pair.
      public init(_ invalidation1: Invalidation1, _ invalidation2: Invalidation2) {
        _first = invalidation1
        _second = invalidation2
      }
      /// Makes the first invalidation, then the second.
      public func invalidate(view: UIView) {
        _first.invalidate(view: view)
        _second.invalidate(view: view)
      }
    }
  }
  #else
  @available(swift 5.1)
  @available(iOS 15, tvOS 15, *)
  @available(watchOS, unavailable)
  /// The parts of a view a property change can invalidate.
  public enum Invalidations {
    /// Invalidates the view's drawing.
    public struct Display : UIKit.UIViewInvalidating {
      /// The invalidation.
      public init() {}
      /// Asks the view to update.
      public func invalidate(view: UIView) { MainActor.assumeIsolated { view.setNeedsDisplay() } }
    }
    /// Invalidates the view's layout.
    public struct Layout : UIKit.UIViewInvalidating {
      /// The invalidation.
      public init() {}
      /// Asks the view to update.
      public func invalidate(view: UIView) { MainActor.assumeIsolated { view.setNeedsLayout() } }
    }
    /// Invalidates the view's constraints.
    public struct Constraints : UIKit.UIViewInvalidating {
      /// The invalidation.
      public init() {}
      /// Asks the view to update.
      public func invalidate(view: UIView) { MainActor.assumeIsolated { view.setNeedsUpdateConstraints() } }
    }
    /// Invalidates the view's intrinsic content size.
    public struct IntrinsicContentSize : UIKit.UIViewInvalidating {
      /// The invalidation.
      public init() {}
      /// Asks the view to update.
      public func invalidate(view: UIView) { MainActor.assumeIsolated { view.invalidateIntrinsicContentSize() } }
    }
    /// Invalidates the configuration of a button or cell.
    public struct Configuration : UIKit.UIViewInvalidating {
      /// The invalidation.
      public init() {}
      /// Asks the view to update.
      public func invalidate(view: UIView) { MainActor.assumeIsolated { _UIViewConfigurationInvalidation.invalidate(view) } }
    }
    @available(swift 5.1)
    @available(iOS 26.0, tvOS 26.0, *)
    @available(watchOS, unavailable)
    /// Invalidates the view's properties.
    public struct Properties : UIKit.UIViewInvalidating {
      /// The invalidation.
      public init() {}
      /// Asks the view to update.
      public func invalidate(view: UIView) { MainActor.assumeIsolated { view.setNeedsUpdateProperties() } }
    }
    /// Two invalidations made one after the other.
    public struct Tuple<Invalidation1, Invalidation2> : UIKit.UIViewInvalidating where Invalidation1 : UIKit.UIViewInvalidating, Invalidation2 : UIKit.UIViewInvalidating {
      let _first: Invalidation1
      let _second: Invalidation2
      /// The pair.
      public init(_ invalidation1: Invalidation1, _ invalidation2: Invalidation2) {
        _first = invalidation1
        _second = invalidation2
      }
      /// Makes the first invalidation, then the second.
      public func invalidate(view: UIView) {
        _first.invalidate(view: view)
        _second.invalidate(view: view)
      }
    }
  }
  #endif
}

/// Which views have a configuration to update.
enum _UIViewConfigurationInvalidation {
  /// Asks a button or a cell for a configuration update; other views have
  /// none.
  ///
  /// QUIRK: a plain view is left alone, even one with its own
  /// `setNeedsUpdateConfiguration` method; observed with a probe on Mac
  /// Catalyst 27.0, pinned by runViewOverlayTests.
  @MainActor static func invalidate(_ view: UIView) {
    switch view {
    case let button as UIButton: button.setNeedsUpdateConfiguration()
    case let cell as UICollectionViewCell: cell.setNeedsUpdateConfiguration()
    case let cell as UITableViewCell: cell.setNeedsUpdateConfiguration()
    case let header as UITableViewHeaderFooterView: header.setNeedsUpdateConfiguration()
    default: break
    }
  }
}
